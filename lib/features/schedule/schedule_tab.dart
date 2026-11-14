import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../app/localization/app_strings.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/database/models.dart';
import '../common/mozakra_widgets.dart';
import '../settings/settings_screen.dart';

/// Combined Exam Countdown Tracker and Weekly Class Timetable.
class ScheduleTab extends StatefulWidget {
  const ScheduleTab({super.key, required this.controller});

  final MozakraController controller;

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  int _segment = 0; // 0 = Exams, 1 = Weekly Classes
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _openAddExamSheet() async {
    final subjects = widget.controller.subjects;
    if (subjects.isEmpty) return;

    final result = await showModalBottomSheet<
        ({int subjectId, String title, String roomNotes, DateTime examAt})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddExamSheet(subjects: subjects),
    );

    if (result != null && result.title.isNotEmpty) {
      await widget.controller.addExam(
        subjectId: result.subjectId,
        title: result.title,
        examAt: result.examAt,
        roomNotes: result.roomNotes,
      );
    }
  }

  Future<void> _openAddClassSheet() async {
    final subjects = widget.controller.subjects;
    if (subjects.isEmpty) return;

    final result = await showModalBottomSheet<
        ({
          int subjectId,
          int weekday,
          int startMinutes,
          int endMinutes,
          String title,
          String location,
        })>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddClassSheet(subjects: subjects),
    );

    if (result != null && result.title.isNotEmpty) {
      await widget.controller.addClassSlot(
        subjectId: result.subjectId,
        weekday: result.weekday,
        startMinutes: result.startMinutes,
        endMinutes: result.endMinutes,
        title: result.title,
        location: result.location,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);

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
                    strings.scheduleTitle,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: strings.settingsTitle,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SettingsScreen(controller: c),
                      ),
                    );
                  },
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: tokens.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      side: BorderSide(color: tokens.hairline),
                    ),
                  ),
                  icon: Icon(
                    LucideIcons.settings,
                    size: 19,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpace.x2),
                IconButton(
                  tooltip: _segment == 0
                      ? strings.addExamAction
                      : strings.addClassSlot,
                  onPressed:
                      _segment == 0 ? _openAddExamSheet : _openAddClassSheet,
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

            // Segmented switcher
            PaperCard(
              padding: const EdgeInsetsDirectional.all(AppSpace.x1),
              child: Row(
                children: [
                  _SegmentButton(
                    label: strings.examsTab,
                    selected: _segment == 0,
                    onTap: () => setState(() => _segment = 0),
                  ),
                  _SegmentButton(
                    label: strings.classesTab,
                    selected: _segment == 1,
                    onTap: () => setState(() => _segment = 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.x4),

            if (_segment == 0)
              _buildExamsList(c.exams, tokens, strings)
            else
              _buildClassesList(c.classSlots, tokens, strings),
          ],
        ),
      ),
    );
  }

  Widget _buildExamsList(
    List<ExamItem> exams,
    AppSurfaceTokens tokens,
    AppStrings strings,
  ) {
    if (exams.isEmpty) {
      return EmptyStateView(
        icon: LucideIcons.calendar,
        message: strings.noUpcomingExams,
        actionLabel: strings.addExamAction,
        onAction: _openAddExamSheet,
      );
    }

    return Column(
      children: [
        for (final exam in exams) ...[
          PaperCard(
            backgroundColor: exam.isCompleted ? tokens.raised : tokens.surface,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: exam.isCompleted,
                  activeColor: tokens.accent,
                  onChanged: (_) => widget.controller.toggleExamCompleted(exam),
                ),
                const SizedBox(width: AppSpace.x2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SubjectChipTag(
                              name: exam.subjectName,
                              colorHex: exam.subjectColorHex,
                            ),
                          ),
                          Text(
                            _countdownBadge(exam, strings),
                            style: AppTheme.mono(
                              context,
                              fontSize: 12,
                              color: exam.isCompleted
                                  ? tokens.textMuted
                                  : tokens.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.x2),
                      Text(
                        exam.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              decoration: exam.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                      const SizedBox(height: AppSpace.x1),
                      Text(
                        _formatExamDate(exam.examAt),
                        style: AppTheme.mono(
                          context,
                          fontSize: 12,
                          color: tokens.textMuted,
                        ),
                      ),
                      if (exam.roomNotes.isNotEmpty) ...[
                        const SizedBox(height: AppSpace.x1),
                        Text(
                          exam.roomNotes,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: strings.delete,
                  onPressed: () => widget.controller.deleteExam(exam.id),
                  icon: Icon(
                    LucideIcons.trash2,
                    size: 16,
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.x3),
        ],
      ],
    );
  }

  Widget _buildClassesList(
    List<ClassSlot> slots,
    AppSurfaceTokens tokens,
    AppStrings strings,
  ) {
    if (slots.isEmpty) {
      return EmptyStateView(
        icon: LucideIcons.clock,
        message: strings.noClassesToday,
        actionLabel: strings.addClassSlot,
        onAction: _openAddClassSheet,
      );
    }

    const orderedDays = [
      DateTime.saturday,
      DateTime.sunday,
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final day in orderedDays)
          if (slots.any((s) => s.weekday == day)) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: AppSpace.x2,
                bottom: AppSpace.x2,
              ),
              child: Text(
                strings.weekdayName(day),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            for (final slot in slots.where((s) => s.weekday == day)) ...[
              PaperCard(
                child: Row(
                  children: [
                    SizedBox(
                      width: 108,
                      child: Text(
                        slot.formattedTimeRange,
                        style: AppTheme.mono(
                          context,
                          fontSize: 12.5,
                          color: tokens.accent,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SubjectChipTag(
                            name: slot.subjectName,
                            colorHex: slot.subjectColorHex,
                          ),
                          const SizedBox(height: AppSpace.x1),
                          Text(
                            slot.title,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          if (slot.location.isNotEmpty)
                            Text(
                              slot.location,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: strings.delete,
                      onPressed: () =>
                          widget.controller.deleteClassSlot(slot.id),
                      icon: Icon(
                        LucideIcons.trash2,
                        size: 16,
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.x2),
            ],
            const SizedBox(height: AppSpace.x2),
          ],
      ],
    );
  }

  String _countdownBadge(ExamItem exam, AppStrings strings) {
    if (exam.isCompleted) return strings.completedLabel;
    final diff = exam.examAt.difference(_now);
    if (diff.isNegative) return '0${strings.minutesUnit}';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    if (days > 0) {
      return strings.isArabic ? '$daysي $hoursس' : '${days}d ${hours}h';
    }
    final mins = diff.inMinutes % 60;
    return strings.isArabic ? '$hoursس $minsد' : '${hours}h ${mins}m';
  }

  String _formatExamDate(DateTime dt) {
    final y = dt.year;
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d · $hh:$mm';
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return Expanded(
      child: Material(
        color: selected ? tokens.raised : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.control - 2),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.control - 2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: selected ? tokens.textPrimary : tokens.textMuted,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddExamSheet extends StatefulWidget {
  const _AddExamSheet({required this.subjects});

  final List<Subject> subjects;

  @override
  State<_AddExamSheet> createState() => _AddExamSheetState();
}

class _AddExamSheetState extends State<_AddExamSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _roomCtrl = TextEditingController();
  late int _subjectId = widget.subjects.first.id;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    _titleCtrl.dispose();
    _roomCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ModalFormSheetScaffold(
      title: strings.addExamAction,
      cancelLabel: strings.cancel,
      confirmLabel: strings.save,
      onConfirm: () {
        final title = _titleCtrl.text.trim();
        if (title.isEmpty) return;
        final examAt = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );
        Navigator.pop(context, (
          subjectId: _subjectId,
          title: title,
          roomNotes: _roomCtrl.text.trim(),
          examAt: examAt,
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
          decoration: InputDecoration(labelText: strings.examTitleField),
        ),
        const SizedBox(height: AppSpace.x3),
        TextField(
          controller: _roomCtrl,
          decoration: InputDecoration(labelText: strings.roomNotesField),
        ),
        const SizedBox(height: AppSpace.x3),
        OutlinedButton.icon(
          onPressed: () async {
            final pickedDate = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime.now().subtract(const Duration(days: 1)),
              lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
            );
            if (pickedDate == null || !context.mounted) return;
            final pickedTime = await showTimePicker(
              context: context,
              initialTime: _selectedTime,
            );
            if (!mounted) return;
            setState(() {
              _selectedDate = pickedDate;
              if (pickedTime != null) _selectedTime = pickedTime;
            });
          },
          icon: const Icon(LucideIcons.calendar, size: 17),
          label: Text(
            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')} · ${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
            style: AppTheme.mono(context),
          ),
        ),
      ],
    );
  }
}

class _AddClassSheet extends StatefulWidget {
  const _AddClassSheet({required this.subjects});

  final List<Subject> subjects;

  @override
  State<_AddClassSheet> createState() => _AddClassSheetState();
}

class _AddClassSheetState extends State<_AddClassSheet> {
  static const _orderedDays = [
    DateTime.saturday,
    DateTime.sunday,
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
  ];

  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _locCtrl = TextEditingController();
  late int _subjectId = widget.subjects.first.id;
  int _weekday = DateTime.sunday;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 30);

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ModalFormSheetScaffold(
      title: strings.addClassSlot,
      cancelLabel: strings.cancel,
      confirmLabel: strings.save,
      onConfirm: () {
        final title = _titleCtrl.text.trim();
        if (title.isEmpty) return;
        final startMins = _startTime.hour * 60 + _startTime.minute;
        final endMins = _endTime.hour * 60 + _endTime.minute;
        Navigator.pop(context, (
          subjectId: _subjectId,
          weekday: _weekday,
          startMinutes: startMins,
          endMinutes: endMins <= startMins ? startMins + 60 : endMins,
          title: title,
          location: _locCtrl.text.trim(),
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
        DropdownButtonFormField<int>(
          initialValue: _weekday,
          isExpanded: true,
          decoration: InputDecoration(labelText: strings.dayOfWeekLabel),
          items: [
            for (final d in _orderedDays)
              DropdownMenuItem(
                value: d,
                child: Text(strings.weekdayName(d)),
              ),
          ],
          onChanged: (v) {
            if (v != null) setState(() => _weekday = v);
          },
        ),
        const SizedBox(height: AppSpace.x3),
        TextField(
          controller: _titleCtrl,
          autofocus: true,
          decoration: InputDecoration(labelText: strings.classTitleField),
        ),
        const SizedBox(height: AppSpace.x3),
        TextField(
          controller: _locCtrl,
          decoration: InputDecoration(labelText: strings.roomNotesField),
        ),
        const SizedBox(height: AppSpace.x3),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: _startTime,
                  );
                  if (t != null && mounted) setState(() => _startTime = t);
                },
                child: Text(
                  '${strings.startTimeLabel} ${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
                ),
              ),
            ),
            const SizedBox(width: AppSpace.x3),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: _endTime,
                  );
                  if (t != null && mounted) setState(() => _endTime = t);
                },
                child: Text(
                  '${strings.endTimeLabel} ${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
