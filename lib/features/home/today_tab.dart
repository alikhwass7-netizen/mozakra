import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../app/localization/app_strings.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/app_tokens.dart';
import '../common/mozakra_widgets.dart';
import '../flashcards/review_session_screen.dart';
import '../settings/settings_screen.dart';

/// Daily overview combining SM-2 due cards, exam countdown, focus chart, and iOS widget preview.
class TodayTab extends StatefulWidget {
  const TodayTab({
    super.key,
    required this.controller,
    required this.onJumpToTab,
  });

  final MozakraController controller;
  final ValueChanged<int> onJumpToTab;

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  Timer? _countdownTicker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _countdownTicker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _countdownTicker?.cancel();
    super.dispose();
  }

  Future<void> _openReviewAll() async {
    final dueCards = await widget.controller.getDueCards();
    if (!mounted) return;
    if (dueCards.isEmpty) {
      widget.onJumpToTab(1);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReviewSessionScreen(
          controller: widget.controller,
          initialCards: dueCards,
          deckTitle: AppStrings.of(context).dueTodayTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);

    final upcomingExams = c.exams
        .where((e) => !e.isCompleted && e.examAt.isAfter(_now))
        .toList();
    final nextExam = upcomingExams.isNotEmpty ? upcomingExams.first : null;
    final snap = c.widgetSnapshot;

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
            // Header row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.appName,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatTodayDate(strings, _now),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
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
                    size: 20,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.x4),

            // Hero due-cards prompt
            PaperCard(
              padding: const EdgeInsetsDirectional.all(AppSpace.x5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.layers,
                        size: 18,
                        color: tokens.accent,
                      ),
                      const SizedBox(width: AppSpace.x2),
                      Expanded(
                        child: Text(
                          strings.dueTodayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: tokens.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.x3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${c.dueTotalCount}',
                        style: AppTheme.mono(
                          context,
                          fontSize: 40,
                          fontWeight: FontWeight.w500,
                          color: c.dueTotalCount > 0
                              ? tokens.accent
                              : tokens.positive,
                        ),
                      ),
                      const SizedBox(width: AppSpace.x2),
                      Text(
                        strings.cardsUnit,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: tokens.textMuted,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.x4),
                  SizedBox(
                    width: double.infinity,
                    child: c.dueTotalCount > 0
                        ? FilledButton.icon(
                            onPressed: _openReviewAll,
                            icon: const Icon(LucideIcons.play, size: 17),
                            label: Text(strings.startReview),
                          )
                        : OutlinedButton.icon(
                            onPressed: () => widget.onJumpToTab(1),
                            icon: const Icon(LucideIcons.check, size: 17),
                            label: Text(strings.allCaughtUp),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.x3),

            // Three compact KPIs
            Row(
              children: [
                Expanded(
                  child: MetricTile(
                    label: strings.reviewedTodayLabel,
                    value: '${c.reviewedCardsToday}',
                  ),
                ),
                const SizedBox(width: AppSpace.x3),
                Expanded(
                  child: MetricTile(
                    label: strings.focusTodayLabel,
                    value: '${c.focusMinutesToday}',
                    unit: strings.minutesUnit,
                    highlight: c.focusMinutesToday > 0,
                  ),
                ),
                const SizedBox(width: AppSpace.x3),
                Expanded(
                  child: MetricTile(
                    label: strings.streakLabel,
                    value: '${c.streakDays}',
                    unit: strings.daysUnit,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.x4),

            // Next exam countdown
            SectionHeader(
              title: strings.nextExamTitle,
              trailingLabel:
                  nextExam == null ? strings.addExamAction : strings.navSchedule,
              onTrailingTap: () => widget.onJumpToTab(3),
            ),
            const SizedBox(height: AppSpace.x2),
            if (nextExam == null)
              EmptyStateView(
                icon: LucideIcons.calendar,
                message: strings.noUpcomingExams,
                actionLabel: strings.addExamAction,
                onAction: () => widget.onJumpToTab(3),
              )
            else
              PaperCard(
                onTap: () => widget.onJumpToTab(3),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SubjectChipTag(
                            name: nextExam.subjectName,
                            colorHex: nextExam.subjectColorHex,
                          ),
                          const SizedBox(height: AppSpace.x2),
                          Text(
                            nextExam.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (nextExam.roomNotes.isNotEmpty) ...[
                            const SizedBox(height: AppSpace.x1),
                            Text(
                              nextExam.roomNotes,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.x3),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpace.x3,
                        vertical: AppSpace.x2,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.raised,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        border: Border.all(color: tokens.hairline),
                      ),
                      child: Text(
                        _formatCountdown(nextExam.examAt.difference(_now), strings),
                        style: AppTheme.mono(
                          context,
                          fontSize: 13,
                          color: tokens.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpace.x4),

            // Single primary weekly activity chart
            if (c.weeklyStats.isNotEmpty) ...[
              WeeklyStudyChart(stats: c.weeklyStats),
              const SizedBox(height: AppSpace.x4),
            ],

            // iOS Home Screen Widget live snapshot preview
            SectionHeader(title: strings.widgetPreviewTitle),
            const SizedBox(height: AppSpace.x2),
            PaperCard(
              backgroundColor: tokens.raised,
              padding: const EdgeInsetsDirectional.all(AppSpace.x4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.smartphone,
                        size: 16,
                        color: tokens.accent,
                      ),
                      const SizedBox(width: AppSpace.x2),
                      Expanded(
                        child: Text(
                          snap?.cardDeck.isNotEmpty == true
                              ? snap!.cardDeck
                              : strings.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: tokens.accent,
                              ),
                        ),
                      ),
                      Text(
                        '${snap?.dueCount ?? c.dueTotalCount} ${strings.dueLabel}',
                        style: AppTheme.mono(
                          context,
                          fontSize: 12,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.x2),
                  Text(
                    snap?.cardFront.isNotEmpty == true
                        ? snap!.cardFront
                        : strings.allCaughtUp,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: AppSpace.x2),
                  Text(
                    strings.widgetSyncedNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTodayDate(AppStrings strings, DateTime dt) {
    final dayName = strings.weekdayName(dt.weekday);
    final y = dt.year;
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$dayName · $y-$m-$d';
  }

  String _formatCountdown(Duration diff, AppStrings strings) {
    if (diff.isNegative) return '0${strings.minutesUnit}';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    if (days > 0) {
      return strings.isArabic ? '$daysي $hoursس' : '${days}d ${hours}h';
    }
    final mins = diff.inMinutes % 60;
    return strings.isArabic ? '$hoursس $minsد' : '${hours}h ${mins}m';
  }
}
