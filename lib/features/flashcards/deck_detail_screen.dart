import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../app/localization/app_strings.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/database/models.dart';
import '../../core/io/deck_io_service.dart';
import '../common/mozakra_widgets.dart';
import 'review_session_screen.dart';

/// Detailed deck view supporting card CRUD, search, JSON/CSV export, and SM-2 study launch.
class DeckDetailScreen extends StatefulWidget {
  const DeckDetailScreen({
    super.key,
    required this.controller,
    required this.deck,
  });

  final MozakraController controller;
  final DeckSummary deck;

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  List<FlashcardItem> _cards = const [];
  String _search = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reloadCards();
  }

  Future<void> _reloadCards() async {
    final cards = await widget.controller.getCardsForDeck(
      widget.deck.id,
      search: _search,
    );
    if (mounted) {
      setState(() {
        _cards = cards;
        _loading = false;
      });
    }
  }

  Future<void> _openCardEditor({FlashcardItem? existing}) async {
    final result =
        await showModalBottomSheet<({String front, String back, String note})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CardEditorSheet(existing: existing),
    );

    if (result != null && result.front.isNotEmpty && result.back.isNotEmpty) {
      if (existing == null) {
        await widget.controller.addCard(
          deckId: widget.deck.id,
          front: result.front,
          back: result.back,
          note: result.note,
        );
      } else {
        await widget.controller.updateCard(
          id: existing.id,
          front: result.front,
          back: result.back,
          note: result.note,
        );
      }
      await _reloadCards();
    }
  }

  Future<void> _exportDeck({required bool asCsv}) async {
    final strings = AppStrings.of(context);
    final allCards = await widget.controller.getCardsForDeck(widget.deck.id);
    if (allCards.isEmpty) return;
    try {
      await DeckIoService.shareExportedDeck(
        deck: widget.deck,
        cards: allCards,
        asCsv: asCsv,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.exportSuccess)),
      );
    }
  }

  Future<void> _startStudy() async {
    final due = await widget.controller.getDueCards(deckId: widget.deck.id);
    final list = due.isNotEmpty ? due : _cards;
    if (!mounted || list.isEmpty) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReviewSessionScreen(
          controller: widget.controller,
          initialCards: list,
          deckTitle: widget.deck.title,
        ),
      ),
    );
    await _reloadCards();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck.title),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(LucideIcons.share, size: 20, color: tokens.textSecondary),
            onSelected: (value) async {
              if (value == 'json') {
                await _exportDeck(asCsv: false);
              } else if (value == 'csv') {
                await _exportDeck(asCsv: true);
              } else if (value == 'delete') {
                await widget.controller.deleteDeck(widget.deck.id);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'json', child: Text(strings.exportJson)),
              PopupMenuItem(value: 'csv', child: Text(strings.exportCsv)),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  strings.delete,
                  style: TextStyle(color: tokens.negative),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ReadableScaffoldBody(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpace.x4,
                  AppSpace.x2,
                  AppSpace.x4,
                  AppSpace.x3,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _cards.isEmpty ? null : _startStudy,
                            icon: const Icon(LucideIcons.play, size: 17),
                            label: Text(strings.studyDeck),
                          ),
                        ),
                        const SizedBox(width: AppSpace.x3),
                        OutlinedButton.icon(
                          onPressed: () => _openCardEditor(),
                          icon: const Icon(LucideIcons.plus, size: 17),
                          label: Text(strings.newCard),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.x3),
                    TextField(
                      onChanged: (v) {
                        _search = v;
                        _reloadCards();
                      },
                      decoration: InputDecoration(
                        hintText: strings.search,
                        prefixIcon: Icon(
                          LucideIcons.search,
                          size: 18,
                          color: tokens.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _cards.isEmpty
                        ? Padding(
                            padding: const EdgeInsetsDirectional.all(AppSpace.x4),
                            child: EmptyStateView(
                              icon: LucideIcons.layers,
                              message: strings.noCardsYet,
                              actionLabel: strings.newCard,
                              onAction: () => _openCardEditor(),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              AppSpace.x4,
                              0,
                              AppSpace.x4,
                              AppSpace.x8,
                            ),
                            itemCount: _cards.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpace.x3),
                            itemBuilder: (ctx, idx) {
                              final card = _cards[idx];
                              final isDue = card.isDueAt(now);
                              return PaperCard(
                                onTap: () => _openCardEditor(existing: card),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            card.front,
                                            style: Theme.of(ctx)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsetsDirectional
                                              .symmetric(
                                            horizontal: AppSpace.x2,
                                            vertical: AppSpace.x1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDue
                                                ? tokens.accentSoft
                                                : tokens.raised,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.chip,
                                            ),
                                          ),
                                          child: Text(
                                            isDue
                                                ? strings.dueLabel
                                                : '${card.intervalDays}${strings.daysUnit}',
                                            style: AppTheme.mono(
                                              ctx,
                                              fontSize: 11,
                                              color: isDue
                                                  ? tokens.accent
                                                  : tokens.textMuted,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpace.x2),
                                    Text(
                                      card.back,
                                      style: Theme.of(ctx).textTheme.bodyMedium,
                                    ),
                                    if (card.note.isNotEmpty) ...[
                                      const SizedBox(height: AppSpace.x2),
                                      Text(
                                        card.note,
                                        style: Theme.of(ctx).textTheme.bodySmall,
                                      ),
                                    ],
                                    const SizedBox(height: AppSpace.x2),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          tooltip: strings.edit,
                                          onPressed: () =>
                                              _openCardEditor(existing: card),
                                          icon: Icon(
                                            LucideIcons.pencil,
                                            size: 16,
                                            color: tokens.textMuted,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: strings.delete,
                                          onPressed: () async {
                                            await widget.controller
                                                .deleteCard(card.id);
                                            await _reloadCards();
                                          },
                                          icon: Icon(
                                            LucideIcons.trash2,
                                            size: 16,
                                            color: tokens.negative,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardEditorSheet extends StatefulWidget {
  const _CardEditorSheet({this.existing});

  final FlashcardItem? existing;

  @override
  State<_CardEditorSheet> createState() => _CardEditorSheetState();
}

class _CardEditorSheetState extends State<_CardEditorSheet> {
  late final TextEditingController _frontCtrl = TextEditingController(
    text: widget.existing?.front ?? '',
  );
  late final TextEditingController _backCtrl = TextEditingController(
    text: widget.existing?.back ?? '',
  );
  late final TextEditingController _noteCtrl = TextEditingController(
    text: widget.existing?.note ?? '',
  );

  @override
  void dispose() {
    _frontCtrl.dispose();
    _backCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ModalFormSheetScaffold(
      title: widget.existing == null ? strings.newCard : strings.edit,
      cancelLabel: strings.cancel,
      confirmLabel: strings.save,
      onConfirm: () {
        final front = _frontCtrl.text.trim();
        final back = _backCtrl.text.trim();
        if (front.isEmpty || back.isEmpty) return;
        Navigator.pop(context, (
          front: front,
          back: back,
          note: _noteCtrl.text.trim(),
        ));
      },
      children: [
        TextField(
          controller: _frontCtrl,
          autofocus: widget.existing == null,
          maxLines: 2,
          decoration: InputDecoration(labelText: strings.frontLabel),
        ),
        const SizedBox(height: AppSpace.x3),
        TextField(
          controller: _backCtrl,
          maxLines: 3,
          decoration: InputDecoration(labelText: strings.backLabel),
        ),
        const SizedBox(height: AppSpace.x3),
        TextField(
          controller: _noteCtrl,
          maxLines: 2,
          decoration: InputDecoration(labelText: strings.noteLabel),
        ),
      ],
    );
  }
}

