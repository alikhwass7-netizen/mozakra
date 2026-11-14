import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../app/localization/app_strings.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/database/models.dart';
import '../../core/io/deck_io_service.dart';
import '../common/mozakra_widgets.dart';
import 'deck_detail_screen.dart';
import 'review_session_screen.dart';

/// Subjects and flashcard decks manager with search, creation, and JSON/CSV import.
class DecksTab extends StatefulWidget {
  const DecksTab({super.key, required this.controller});

  final MozakraController controller;

  @override
  State<DecksTab> createState() => _DecksTabState();
}

class _DecksTabState extends State<DecksTab> {
  int? _selectedSubjectId;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateSubjectDialog() async {
    final result = await showDialog<({String name, int color})>(
      context: context,
      builder: (_) => const _CreateSubjectDialog(),
    );

    if (result != null && result.name.isNotEmpty) {
      await widget.controller.addSubject(result.name, result.color);
    }
  }

  int _resolveInitialSubjectId(List<Subject> subjects) {
    final selected = _selectedSubjectId;
    if (selected != null && subjects.any((s) => s.id == selected)) {
      return selected;
    }
    return subjects.first.id;
  }

  Future<void> _openCreateDeckSheet() async {
    final subjects = widget.controller.subjects;
    if (subjects.isEmpty) {
      await _openCreateSubjectDialog();
      return;
    }

    final result = await showModalBottomSheet<
        ({int subjectId, String title, String description})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CreateDeckSheet(
        subjects: subjects,
        initialSubjectId: _resolveInitialSubjectId(subjects),
      ),
    );

    if (result != null && result.title.isNotEmpty) {
      await widget.controller.addDeck(
        subjectId: result.subjectId,
        title: result.title,
        description: result.description,
      );
    }
  }

  Future<void> _importFromFile() async {
    final strings = AppStrings.of(context);
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['json', 'csv'],
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final rawContent = utf8.decode(bytes, allowMalformed: true);

      final parsed = DeckIoService.parseContent(
        content: rawContent,
        fileName: picked.name,
      );

      if (!mounted) return;
      if (parsed.cards.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.importInvalid)),
        );
        return;
      }

      final subjects = widget.controller.subjects;
      if (subjects.isEmpty) return;

      final result =
          await showModalBottomSheet<({int subjectId, String title})>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _ImportDeckSheet(
          subjects: subjects,
          initialSubjectId: _resolveInitialSubjectId(subjects),
          parsed: parsed,
        ),
      );

      if (result != null && result.title.isNotEmpty) {
        await widget.controller.importParsedDeck(
          subjectId: result.subjectId,
          title: result.title,
          cards: parsed.cards,
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.importInvalid)),
      );
    }
  }

  Future<void> _studyDeck(DeckSummary deck) async {
    final due = await widget.controller.getDueCards(deckId: deck.id);
    final cards = due.isNotEmpty
        ? due
        : await widget.controller.getCardsForDeck(deck.id);
    if (!mounted) return;
    if (cards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.of(context).noCardsYet)),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReviewSessionScreen(
          controller: widget.controller,
          initialCards: cards,
          deckTitle: deck.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);

    final filteredDecks = c.decks.where((d) {
      final matchesSubject =
          _selectedSubjectId == null || d.subjectId == _selectedSubjectId;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          d.title.toLowerCase().contains(q) ||
          d.subjectName.toLowerCase().contains(q);
      return matchesSubject && matchesQuery;
    }).toList();

    return SafeArea(
      child: ReadableScaffoldBody(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpace.x4,
            AppSpace.x3,
            AppSpace.x4,
            AppSpace.x8,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.subjectsAndDecks,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: strings.importDeck,
                  onPressed: _importFromFile,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: tokens.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      side: BorderSide(color: tokens.hairline),
                    ),
                  ),
                  icon: Icon(
                    LucideIcons.upload,
                    size: 19,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpace.x2),
                IconButton(
                  tooltip: strings.newDeck,
                  onPressed: _openCreateDeckSheet,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: tokens.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                    ),
                  ),
                  icon: Icon(
                    LucideIcons.plus,
                    size: 20,
                    color: tokens.onAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.x3),

            // Search
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: strings.search,
                prefixIcon: Icon(
                  LucideIcons.search,
                  size: 18,
                  color: tokens.textMuted,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: Icon(
                          LucideIcons.x,
                          size: 17,
                          color: tokens.textMuted,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: AppSpace.x3),

            // Subject filter chips
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChipButton(
                    label: strings.allSubjects,
                    selected: _selectedSubjectId == null,
                    onTap: () => setState(() => _selectedSubjectId = null),
                  ),
                  for (final s in c.subjects) ...[
                    const SizedBox(width: AppSpace.x2),
                    _FilterChipButton(
                      label: s.name,
                      dotColor: SubjectPalette.resolve(
                        s.colorHex,
                        Theme.of(context).brightness,
                      ),
                      selected: _selectedSubjectId == s.id,
                      onTap: () => setState(() => _selectedSubjectId = s.id),
                    ),
                  ],
                  const SizedBox(width: AppSpace.x2),
                  _FilterChipButton(
                    label: '+ ${strings.newSubject}',
                    selected: false,
                    onTap: _openCreateSubjectDialog,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.x4),

            if (filteredDecks.isEmpty)
              EmptyStateView(
                icon: LucideIcons.bookOpen,
                message: strings.noDecksYet,
                actionLabel: strings.newDeck,
                onAction: _openCreateDeckSheet,
              )
            else
              for (final deck in filteredDecks) ...[
                PaperCard(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DeckDetailScreen(
                          controller: c,
                          deck: deck,
                        ),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SubjectChipTag(
                              name: deck.subjectName,
                              colorHex: deck.subjectColorHex,
                            ),
                          ),
                          Text(
                            '${deck.dueCards} ${strings.dueLabel} · ${deck.totalCards} ${strings.totalLabel}',
                            style: AppTheme.mono(
                              context,
                              fontSize: 12,
                              color: deck.dueCards > 0
                                  ? tokens.accent
                                  : tokens.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.x2),
                      Text(
                        deck.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (deck.description.isNotEmpty) ...[
                        const SizedBox(height: AppSpace.x1),
                        Text(
                          deck.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      const SizedBox(height: AppSpace.x3),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _studyDeck(deck),
                              icon: const Icon(LucideIcons.play, size: 16),
                              label: Text(strings.studyDeck),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.x3),
              ],
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return Material(
      color: selected ? tokens.accentSoft : tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(
          color: selected ? tokens.accent : tokens.hairline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.x3,
            vertical: AppSpace.x2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpace.x2),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: selected ? tokens.accent : tokens.textSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateSubjectDialog extends StatefulWidget {
  const _CreateSubjectDialog();

  @override
  State<_CreateSubjectDialog> createState() => _CreateSubjectDialogState();
}

class _CreateSubjectDialogState extends State<_CreateSubjectDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  int _chosenColor = SubjectPalette.colorValues.first;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final tokens = AppSurfaceTokens.of(context);
    return AlertDialog(
      title: Text(strings.newSubject),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            decoration: InputDecoration(labelText: strings.subjectNameLabel),
          ),
          const SizedBox(height: AppSpace.x4),
          Wrap(
            spacing: AppSpace.x3,
            runSpacing: AppSpace.x2,
            children: [
              for (final hex in SubjectPalette.colorValues)
                GestureDetector(
                  onTap: () => setState(() => _chosenColor = hex),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: SubjectPalette.resolve(
                        hex,
                        Theme.of(context).brightness,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _chosenColor == hex
                            ? tokens.textPrimary
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(context, (name: name, color: _chosenColor));
          },
          child: Text(strings.save),
        ),
      ],
    );
  }
}

class _CreateDeckSheet extends StatefulWidget {
  const _CreateDeckSheet({
    required this.subjects,
    required this.initialSubjectId,
  });

  final List<Subject> subjects;
  final int initialSubjectId;

  @override
  State<_CreateDeckSheet> createState() => _CreateDeckSheetState();
}

class _CreateDeckSheetState extends State<_CreateDeckSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  late int _subjectId = widget.initialSubjectId;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ModalFormSheetScaffold(
      title: strings.newDeck,
      cancelLabel: strings.cancel,
      confirmLabel: strings.save,
      onConfirm: () {
        final title = _titleCtrl.text.trim();
        if (title.isEmpty) return;
        Navigator.pop(context, (
          subjectId: _subjectId,
          title: title,
          description: _descCtrl.text.trim(),
        ));
      },
      children: [
        SubjectDropdownField(
          subjects: widget.subjects,
          value: _subjectId,
          labelText: strings.subjectLabel,
          onChanged: (v) => setState(() => _subjectId = v),
        ),
        const SizedBox(height: AppSpace.x3),
        TextField(
          controller: _titleCtrl,
          autofocus: true,
          decoration: InputDecoration(labelText: strings.deckTitleLabel),
        ),
        const SizedBox(height: AppSpace.x3),
        TextField(
          controller: _descCtrl,
          maxLines: 2,
          decoration: InputDecoration(labelText: strings.noteLabel),
        ),
      ],
    );
  }
}

class _ImportDeckSheet extends StatefulWidget {
  const _ImportDeckSheet({
    required this.subjects,
    required this.initialSubjectId,
    required this.parsed,
  });

  final List<Subject> subjects;
  final int initialSubjectId;
  final ParsedDeckImport parsed;

  @override
  State<_ImportDeckSheet> createState() => _ImportDeckSheetState();
}

class _ImportDeckSheetState extends State<_ImportDeckSheet> {
  late final TextEditingController _titleCtrl = TextEditingController(
    text: widget.parsed.suggestedTitle,
  );
  late int _subjectId = widget.initialSubjectId;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final tokens = AppSurfaceTokens.of(context);
    return ModalFormSheetScaffold(
      title: strings.importPreviewTitle,
      confirmLabel: strings.importConfirm,
      onConfirm: () {
        final title = _titleCtrl.text.trim();
        if (title.isEmpty) return;
        Navigator.pop(context, (subjectId: _subjectId, title: title));
      },
      children: [
        Text(
          '${widget.parsed.cards.length} ${strings.cardsUnit}'
          '${widget.parsed.skippedRows > 0 ? ' (${widget.parsed.skippedRows} skipped)' : ''}',
          style: AppTheme.mono(context, color: tokens.accent),
        ),
        const SizedBox(height: AppSpace.x4),
        SubjectDropdownField(
          subjects: widget.subjects,
          value: _subjectId,
          labelText: strings.subjectLabel,
          onChanged: (v) => setState(() => _subjectId = v),
        ),
        const SizedBox(height: AppSpace.x3),
        TextField(
          controller: _titleCtrl,
          decoration: InputDecoration(labelText: strings.deckTitleLabel),
        ),
      ],
    );
  }
}
