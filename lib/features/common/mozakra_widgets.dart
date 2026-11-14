import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/localization/app_strings.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/database/models.dart';

/// Clean hairline-bordered surface card following the Warm neutral ramp.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(AppSpace.x4),
    this.backgroundColor,
    this.onTap,
    this.radius = AppRadius.card,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final double radius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? tokens.hairline),
    );

    return Material(
      color: backgroundColor ?? tokens.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              splashColor: tokens.hairline,
              highlightColor: tokens.hairline,
              child: Padding(padding: padding, child: child),
            )
          : Padding(padding: padding, child: child),
    );
  }
}

/// Constrains page content cleanly across mobile and wider screens while preserving SafeArea.
class ReadableScaffoldBody extends StatelessWidget {
  const ReadableScaffoldBody({
    super.key,
    required this.child,
    this.maxWidth = 640,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Consistent section header with optional trailing action button.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailingLabel,
    this.onTrailingTap,
  });

  final String title;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        if (trailingLabel != null && onTrailingTap != null)
          TextButton(
            onPressed: onTrailingTap,
            child: Text(trailingLabel!),
          ),
      ],
    );
  }
}

/// Compact KPI tile following `unslop-flutter`: label + large tabular number, zero sparklines.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String? unit;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return PaperCard(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpace.x4,
        vertical: AppSpace.x3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpace.x2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTheme.mono(
                  context,
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: highlight ? tokens.accent : tokens.textPrimary,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: AppSpace.x1),
                Text(
                  unit!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tokens.textMuted,
                      ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Calm empty state with muted icon, clear copy, and at most one primary CTA.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return PaperCard(
      padding: const EdgeInsetsDirectional.all(AppSpace.x6),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 36, color: tokens.textMuted),
            const SizedBox(height: AppSpace.x3),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tokens.textSecondary,
                  ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpace.x4),
              OutlinedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Single clean primary chart for weekly focus minutes (`unslop-flutter` muted grid + 1 accent).
class WeeklyStudyChart extends StatelessWidget {
  const WeeklyStudyChart({
    super.key,
    required this.stats,
  });

  final List<DailyStudyStat> stats;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);
    final maxMinutes = stats.fold<int>(
      30,
      (prev, s) => math.max(prev, s.focusMinutes),
    );
    final totalWeekMinutes =
        stats.fold<int>(0, (sum, s) => sum + s.focusMinutes);

    return PaperCard(
      padding: const EdgeInsetsDirectional.all(AppSpace.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.weeklyActivityTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '$totalWeekMinutes ${strings.minutesUnit}',
                style: AppTheme.mono(
                  context,
                  fontSize: 13,
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.x4),
          SizedBox(
            height: 148,
            child: CustomPaint(
              painter: _WeeklyBarChartPainter(
                stats: stats,
                maxMinutes: maxMinutes,
                hairline: tokens.hairline,
                barNeutral: tokens.raised,
                barHighlight: tokens.accent,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: AppSpace.x2),
          Row(
            children: [
              for (var i = 0; i < stats.length; i++)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${stats[i].focusMinutes}',
                        style: AppTheme.mono(
                          context,
                          fontSize: 11,
                          color: i == stats.length - 1
                              ? tokens.accent
                              : tokens.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.shortWeekday(stats[i].day.weekday),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: i == stats.length - 1
                                  ? tokens.textPrimary
                                  : tokens.textMuted,
                              fontWeight: i == stats.length - 1
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyBarChartPainter extends CustomPainter {
  _WeeklyBarChartPainter({
    required this.stats,
    required this.maxMinutes,
    required this.hairline,
    required this.barNeutral,
    required this.barHighlight,
  });

  final List<DailyStudyStat> stats;
  final int maxMinutes;
  final Color hairline;
  final Color barNeutral;
  final Color barHighlight;

  @override
  void paint(Canvas canvas, Size size) {
    if (stats.isEmpty) return;

    final gridPaint = Paint()
      ..color = hairline
      ..strokeWidth = 1;

    // 3 quiet horizontal guide lines
    for (var row = 0; row < 3; row++) {
      final y = size.height * (row / 2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final colWidth = size.width / stats.length;
    final barWidth = math.min(26.0, colWidth * 0.48);

    for (var i = 0; i < stats.length; i++) {
      final ratio = (stats[i].focusMinutes / maxMinutes).clamp(0.0, 1.0);
      final barHeight = math.max(4.0, ratio * (size.height - 8));
      final left = i * colWidth + (colWidth - barWidth) / 2;
      final top = size.height - barHeight;
      final isToday = i == stats.length - 1;

      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      );

      final paint = Paint()
        ..color = isToday
            ? barHighlight
            : (stats[i].focusMinutes > 0
                ? barHighlight.withValues(alpha: 0.42)
                : barNeutral);
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBarChartPainter oldDelegate) {
    return oldDelegate.stats != stats ||
        oldDelegate.maxMinutes != maxMinutes ||
        oldDelegate.barHighlight != barHighlight;
  }
}

/// Subject color dot + label tag.
class SubjectChipTag extends StatelessWidget {
  const SubjectChipTag({
    super.key,
    required this.name,
    required this.colorHex,
  });

  final String name;
  final int colorHex;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final dotColor = SubjectPalette.resolve(
      colorHex,
      Theme.of(context).brightness,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpace.x2),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                ),
          ),
        ),
      ],
    );
  }
}

/// Keyboard-aware modal bottom sheet frame keeping form spacing and actions consistent.
class ModalFormSheetScaffold extends StatelessWidget {
  const ModalFormSheetScaffold({
    super.key,
    required this.title,
    required this.children,
    required this.confirmLabel,
    required this.onConfirm,
    this.cancelLabel,
  });

  final String title;
  final List<Widget> children;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final String? cancelLabel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.x4,
          AppSpace.x5,
          AppSpace.x4,
          MediaQuery.viewInsetsOf(context).bottom + AppSpace.x5,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpace.x4),
              ...children,
              const SizedBox(height: AppSpace.x5),
              if (cancelLabel != null)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(cancelLabel!),
                      ),
                    ),
                    const SizedBox(width: AppSpace.x3),
                    Expanded(
                      child: FilledButton(
                        onPressed: onConfirm,
                        child: Text(confirmLabel),
                      ),
                    ),
                  ],
                )
              else
                FilledButton(
                  onPressed: onConfirm,
                  child: Text(confirmLabel),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable subject selector dropdown used in creation and import modal sheets.
class SubjectDropdownField extends StatelessWidget {
  const SubjectDropdownField({
    super.key,
    required this.subjects,
    required this.value,
    required this.labelText,
    required this.onChanged,
  });

  final List<Subject> subjects;
  final int value;
  final String labelText;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: labelText),
      items: [
        for (final s in subjects)
          DropdownMenuItem<int>(
            value: s.id,
            child: Text(s.name),
          ),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

