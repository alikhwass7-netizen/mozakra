import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../app/localization/app_strings.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/audio/focus_audio_service.dart';
import '../common/mozakra_widgets.dart';

/// Pomodoro timer with subject logging and built-in offline ambient focus audio.
class FocusTab extends StatelessWidget {
  const FocusTab({super.key, required this.controller});

  final MozakraController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);

    final progress = c.totalPhaseSeconds == 0
        ? 0.0
        : 1.0 - (c.remainingSeconds / c.totalPhaseSeconds);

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
            Text(
              strings.focusTimerTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppSpace.x4),

            // Phase selector
            PaperCard(
              padding: const EdgeInsetsDirectional.all(AppSpace.x1),
              child: Row(
                children: [
                  _PhaseTab(
                    label: strings.phaseFocus,
                    selected: c.phase == PomodoroPhase.focus,
                    onTap: () => c.selectPhase(PomodoroPhase.focus),
                  ),
                  _PhaseTab(
                    label: strings.phaseShortBreak,
                    selected: c.phase == PomodoroPhase.shortBreak,
                    onTap: () => c.selectPhase(PomodoroPhase.shortBreak),
                  ),
                  _PhaseTab(
                    label: strings.phaseLongBreak,
                    selected: c.phase == PomodoroPhase.longBreak,
                    onTap: () => c.selectPhase(PomodoroPhase.longBreak),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.x5),

            // Tactile dial timer card
            PaperCard(
              padding: const EdgeInsetsDirectional.all(AppSpace.x6),
              child: Column(
                children: [
                  SizedBox(
                    width: 216,
                    height: 216,
                    child: CustomPaint(
                      painter: _TimerDialPainter(
                        progress: progress.clamp(0.0, 1.0),
                        trackColor: tokens.raised,
                        progressColor: c.phase == PomodoroPhase.focus
                            ? tokens.accent
                            : tokens.positive,
                        hairline: tokens.hairline,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatClock(c.remainingSeconds),
                              style: AppTheme.mono(
                                context,
                                fontSize: 42,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: AppSpace.x1),
                            Text(
                              _phaseLabel(c.phase, strings),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.x5),

                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: c.isTimerRunning ? c.pauseTimer : c.startTimer,
                          icon: Icon(
                            c.isTimerRunning
                                ? LucideIcons.pause
                                : LucideIcons.play,
                            size: 18,
                          ),
                          label: Text(
                            c.isTimerRunning ? strings.pause : strings.start,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.x3),
                      IconButton(
                        tooltip: strings.reset,
                        onPressed: c.resetTimer,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor: tokens.raised,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.control),
                            side: BorderSide(color: tokens.hairline),
                          ),
                        ),
                        icon: Icon(
                          LucideIcons.rotateCcw,
                          size: 18,
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppSpace.x2),
                      IconButton(
                        tooltip: strings.completeSessionNow,
                        onPressed: c.finishSessionEarly,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor: tokens.raised,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.control),
                            side: BorderSide(color: tokens.hairline),
                          ),
                        ),
                        icon: Icon(
                          LucideIcons.check,
                          size: 18,
                          color: tokens.positive,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.x4),

            // Linked Subject
            PaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.linkedSubject,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.x3),
                  DropdownButtonFormField<int?>(
                    initialValue: c.linkedSubjectId,
                    isExpanded: true,
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(
                          strings.generalStudy,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (final s in c.subjects)
                        DropdownMenuItem<int?>(
                          value: s.id,
                          child: SubjectChipTag(
                            name: s.name,
                            colorHex: s.colorHex,
                          ),
                        ),
                    ],
                    onChanged: c.setLinkedSubject,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.x4),

            // Built-in Local Ambient Soundscape Controls
            PaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        c.currentSound == FocusSoundTrack.none
                            ? LucideIcons.volumeX
                            : LucideIcons.volume2,
                        size: 18,
                        color: tokens.accent,
                      ),
                      const SizedBox(width: AppSpace.x2),
                      Text(
                        strings.ambientSounds,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.x3),
                  Wrap(
                    spacing: AppSpace.x2,
                    runSpacing: AppSpace.x2,
                    children: [
                      _SoundChip(
                        label: strings.soundOff,
                        icon: LucideIcons.volumeX,
                        selected: c.currentSound == FocusSoundTrack.none,
                        onTap: () => c.selectSoundTrack(FocusSoundTrack.none),
                      ),
                      _SoundChip(
                        label: strings.soundRain,
                        icon: LucideIcons.cloudRain,
                        selected: c.currentSound == FocusSoundTrack.rain,
                        onTap: () => c.selectSoundTrack(FocusSoundTrack.rain),
                      ),
                      _SoundChip(
                        label: strings.soundWhite,
                        icon: LucideIcons.wind,
                        selected: c.currentSound == FocusSoundTrack.whiteNoise,
                        onTap: () =>
                            c.selectSoundTrack(FocusSoundTrack.whiteNoise),
                      ),
                      _SoundChip(
                        label: strings.soundBrown,
                        icon: LucideIcons.waves,
                        selected: c.currentSound == FocusSoundTrack.brownNoise,
                        onTap: () =>
                            c.selectSoundTrack(FocusSoundTrack.brownNoise),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.x3),
                  Row(
                    children: [
                      Text(
                        strings.volumeLabel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Expanded(
                        child: Slider(
                          value: c.soundVolume,
                          activeColor: tokens.accent,
                          inactiveColor: tokens.raised,
                          onChanged: c.setSoundVolume,
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '${(c.soundVolume * 100).round()}%',
                          textAlign: TextAlign.end,
                          style: AppTheme.mono(context, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.x4),

            // Session History
            SectionHeader(title: strings.recentSessions),
            const SizedBox(height: AppSpace.x2),
            if (c.recentSessions.isEmpty)
              EmptyStateView(
                icon: LucideIcons.timer,
                message: strings.noSessionsYet,
              )
            else
              PaperCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < c.recentSessions.length; i++) ...[
                      if (i > 0) Divider(color: tokens.hairline),
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpace.x4,
                          vertical: AppSpace.x3,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: c.recentSessions[i].subjectName != null
                                  ? SubjectChipTag(
                                      name: c.recentSessions[i].subjectName!,
                                      colorHex:
                                          c.recentSessions[i].subjectColorHex ??
                                              0xFF9E4F0E,
                                    )
                                  : Text(
                                      strings.generalStudy,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                            ),
                            Text(
                              '${c.recentSessions[i].durationMinutes} ${strings.minutesUnit}',
                              style: AppTheme.mono(
                                context,
                                fontSize: 13,
                                color: tokens.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatClock(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _phaseLabel(PomodoroPhase phase, AppStrings strings) {
    return switch (phase) {
      PomodoroPhase.focus => strings.phaseFocus,
      PomodoroPhase.shortBreak => strings.phaseShortBreak,
      PomodoroPhase.longBreak => strings.phaseLongBreak,
    };
  }
}

class _PhaseTab extends StatelessWidget {
  const _PhaseTab({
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

class _SoundChip extends StatelessWidget {
  const _SoundChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return Material(
      color: selected ? tokens.accentSoft : tokens.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: selected ? tokens.accent : tokens.hairline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.x3,
              vertical: AppSpace.x2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? tokens.accent : tokens.textSecondary,
                ),
                const SizedBox(width: AppSpace.x2),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: selected ? tokens.accent : tokens.textSecondary,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimerDialPainter extends CustomPainter {
  _TimerDialPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.hairline,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final Color hairline;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 18) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    final borderPaint = Paint()
      ..color = hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawCircle(center, radius + 5, borderPaint);
    canvas.drawCircle(center, radius - 5, borderPaint);

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimerDialPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}

