import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../app/localization/app_strings.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/app_tokens.dart';
import '../common/mozakra_widgets.dart';
import 'privacy_policy_screen.dart';

/// App preferences, Pomodoro intervals, data management, and Privacy Policy navigation.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final MozakraController controller;

  Future<void> _confirmAndRun({
    required BuildContext context,
    required String title,
    required String body,
    required String confirmLabel,
    required String cancelLabel,
    required String doneMessage,
    required Future<void> Function() action,
    bool destructive = true,
  }) async {
    final tokens = AppSurfaceTokens.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: tokens.negative,
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await action();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(doneMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: Text(strings.settingsTitle)),
          body: SafeArea(
            child: ReadableScaffoldBody(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpace.x4,
                  AppSpace.x3,
                  AppSpace.x4,
                  AppSpace.x8,
                ),
                children: [
                  // Language
                  Text(
                    strings.languageLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.x2),
                  PaperCard(
                    padding: const EdgeInsetsDirectional.all(AppSpace.x2),
                    child: Column(
                      children: [
                        _RadioOptionRow<AppLocalePref>(
                          label: strings.langSystem,
                          value: AppLocalePref.system,
                          groupValue: controller.localePref,
                          onChanged: controller.setLocalePref,
                        ),
                        Divider(color: tokens.hairline),
                        _RadioOptionRow<AppLocalePref>(
                          label: strings.langArabic,
                          value: AppLocalePref.ar,
                          groupValue: controller.localePref,
                          onChanged: controller.setLocalePref,
                        ),
                        Divider(color: tokens.hairline),
                        _RadioOptionRow<AppLocalePref>(
                          label: strings.langEnglish,
                          value: AppLocalePref.en,
                          groupValue: controller.localePref,
                          onChanged: controller.setLocalePref,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.x5),

                  // Theme
                  Text(
                    strings.themeLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.x2),
                  PaperCard(
                    padding: const EdgeInsetsDirectional.all(AppSpace.x2),
                    child: Column(
                      children: [
                        _RadioOptionRow<ThemeMode>(
                          label: strings.themeSystem,
                          value: ThemeMode.system,
                          groupValue: controller.themeMode,
                          onChanged: controller.setThemeMode,
                        ),
                        Divider(color: tokens.hairline),
                        _RadioOptionRow<ThemeMode>(
                          label: strings.themeLight,
                          value: ThemeMode.light,
                          groupValue: controller.themeMode,
                          onChanged: controller.setThemeMode,
                        ),
                        Divider(color: tokens.hairline),
                        _RadioOptionRow<ThemeMode>(
                          label: strings.themeDark,
                          value: ThemeMode.dark,
                          groupValue: controller.themeMode,
                          onChanged: controller.setThemeMode,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.x5),

                  // Pomodoro Durations
                  Text(
                    strings.pomodoroDurationsLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.x2),
                  PaperCard(
                    child: Column(
                      children: [
                        _DurationRow(
                          label: strings.phaseFocus,
                          minutes: controller.focusDurationMin,
                          unit: strings.minutesUnit,
                          onStep: (delta) => controller.updatePomodoroDurations(
                            focus: controller.focusDurationMin + delta,
                            shortBreak: controller.shortBreakMin,
                            longBreak: controller.longBreakMin,
                          ),
                        ),
                        const SizedBox(height: AppSpace.x3),
                        Divider(color: tokens.hairline),
                        const SizedBox(height: AppSpace.x3),
                        _DurationRow(
                          label: strings.phaseShortBreak,
                          minutes: controller.shortBreakMin,
                          unit: strings.minutesUnit,
                          onStep: (delta) => controller.updatePomodoroDurations(
                            focus: controller.focusDurationMin,
                            shortBreak: controller.shortBreakMin + delta,
                            longBreak: controller.longBreakMin,
                          ),
                        ),
                        const SizedBox(height: AppSpace.x3),
                        Divider(color: tokens.hairline),
                        const SizedBox(height: AppSpace.x3),
                        _DurationRow(
                          label: strings.phaseLongBreak,
                          minutes: controller.longBreakMin,
                          unit: strings.minutesUnit,
                          onStep: (delta) => controller.updatePomodoroDurations(
                            focus: controller.focusDurationMin,
                            shortBreak: controller.shortBreakMin,
                            longBreak: controller.longBreakMin + delta,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.x5),

                  // Data Management
                  Text(
                    strings.dataManagementLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.x2),
                  PaperCard(
                    padding: const EdgeInsetsDirectional.all(AppSpace.x2),
                    child: Column(
                      children: [
                        _ActionRow(
                          icon: LucideIcons.sparkles,
                          iconColor: tokens.accent,
                          title: strings.addStarterTitle,
                          subtitle: strings.addStarterSubtitle(
                            controller.hasStarterData,
                          ),
                          onTap: () async {
                            if (!controller.hasStarterData) {
                              await controller.restoreStarterData(
                                isArabic: strings.isArabic,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(strings.addStarterDone)),
                              );
                              return;
                            }
                            await _confirmAndRun(
                              context: context,
                              title: strings.addStarterTitle,
                              body: strings.addStarterConfirmBody,
                              confirmLabel: strings.addStarterConfirmAction,
                              cancelLabel: strings.cancel,
                              doneMessage: strings.addStarterDone,
                              destructive: false,
                              action: () => controller.restoreStarterData(
                                isArabic: strings.isArabic,
                              ),
                            );
                          },
                        ),
                        Divider(color: tokens.hairline),
                        _ActionRow(
                          icon: LucideIcons.trash2,
                          iconColor: controller.hasStarterData
                              ? tokens.accent
                              : tokens.textMuted,
                          title: strings.deleteStarterTitle,
                          subtitle: strings.deleteStarterSubtitle(
                            controller.starterItemsCount,
                          ),
                          enabled: controller.hasStarterData,
                          onTap: () => _confirmAndRun(
                            context: context,
                            title: strings.deleteStarterTitle,
                            body: strings.deleteStarterConfirmBody,
                            confirmLabel: strings.confirmDeleteAction,
                            cancelLabel: strings.cancel,
                            doneMessage: strings.deleteStarterDone,
                            action: controller.clearStarterData,
                          ),
                        ),
                        Divider(color: tokens.hairline),
                        _ActionRow(
                          icon: LucideIcons.rotateCcw,
                          iconColor: tokens.negative,
                          title: strings.deleteAllDataTitle,
                          titleColor: tokens.negative,
                          subtitle: strings.deleteAllDataSubtitle,
                          onTap: () => _confirmAndRun(
                            context: context,
                            title: strings.deleteAllDataTitle,
                            body: strings.deleteAllDataConfirmBody,
                            confirmLabel: strings.confirmDeleteAction,
                            cancelLabel: strings.cancel,
                            doneMessage: strings.deleteAllDataDone,
                            action: controller.clearAllStudyData,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.x5),

                  // Privacy Policy & Offline Guarantee
                  Text(
                    strings.privacyPolicyNavTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.x2),
                  PaperCard(
                    padding: const EdgeInsetsDirectional.all(AppSpace.x2),
                    child: _ActionRow(
                      icon: LucideIcons.shieldCheck,
                      iconColor: tokens.positive,
                      title: strings.privacyPolicyNavTitle,
                      subtitle: strings.privacyPolicyNavSubtitle,
                      trailing: Icon(
                        isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                        size: 18,
                        color: tokens.textMuted,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PrivacyPolicyScreen(),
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
      },
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.titleColor,
    this.enabled = true,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? titleColor;
  final bool enabled;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.control),
      onTap: enabled ? onTap : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.x3,
            vertical: AppSpace.x3,
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: AppSpace.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: enabled
                                ? (titleColor ?? tokens.textPrimary)
                                : tokens.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: tokens.textMuted,
                          ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpace.x2),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioOptionRow<T> extends StatelessWidget {
  const _RadioOptionRow({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final String label;
  final T value;
  final T groupValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final selected = value == groupValue;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.control),
      onTap: () => onChanged(value),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.x3,
            vertical: AppSpace.x2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                ),
              ),
              if (selected)
                Icon(LucideIcons.check, size: 18, color: tokens.accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _DurationRow extends StatelessWidget {
  const _DurationRow({
    required this.label,
    required this.minutes,
    required this.unit,
    required this.onStep,
  });

  final String label;
  final int minutes;
  final String unit;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
        IconButton(
          onPressed: () => onStep(-5),
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            backgroundColor: tokens.raised,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
              side: BorderSide(color: tokens.hairline),
            ),
          ),
          icon: const Text('−', style: TextStyle(fontSize: 18)),
        ),
        const SizedBox(width: AppSpace.x3),
        SizedBox(
          width: 56,
          child: Text(
            '$minutes $unit',
            textAlign: TextAlign.center,
            style: AppTheme.mono(context, fontSize: 15),
          ),
        ),
        const SizedBox(width: AppSpace.x3),
        IconButton(
          onPressed: () => onStep(5),
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            backgroundColor: tokens.raised,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
              side: BorderSide(color: tokens.hairline),
            ),
          ),
          icon: const Icon(LucideIcons.plus, size: 18),
        ),
      ],
    );
  }
}

