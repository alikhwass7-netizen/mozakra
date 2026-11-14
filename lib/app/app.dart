import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../features/common/mozakra_widgets.dart';
import '../features/flashcards/decks_tab.dart';
import '../features/home/today_tab.dart';
import '../features/pomodoro/focus_tab.dart';
import '../features/schedule/schedule_tab.dart';
import '../features/splash/splash_screen.dart';
import 'app_controller.dart';
import 'localization/app_strings.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';

/// Root MaterialApp configured with Warm Paper & Ink light/dark themes and Arabic/English localization.
class MozakraApp extends StatefulWidget {
  const MozakraApp({
    super.key,
    required this.controller,
    this.showSplash = true,
  });

  final MozakraController controller;
  final bool showSplash;

  @override
  State<MozakraApp> createState() => _MozakraAppState();
}

class _MozakraAppState extends State<MozakraApp> {
  late bool _showingSplash = widget.showSplash;
  late final ThemeData _lightTheme = AppTheme.light();
  late final ThemeData _darkTheme = AppTheme.dark();
  late ThemeMode _themeMode = widget.controller.themeMode;
  late AppLocalePref _localePref = widget.controller.localePref;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onAppShellPrefsChanged);
    if (_showingSplash) {
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _showingSplash = false);
      });
    }
  }

  @override
  void didUpdateWidget(covariant MozakraApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onAppShellPrefsChanged);
      widget.controller.addListener(_onAppShellPrefsChanged);
      _themeMode = widget.controller.themeMode;
      _localePref = widget.controller.localePref;
    }
  }

  void _onAppShellPrefsChanged() {
    final c = widget.controller;
    if (c.themeMode != _themeMode || c.localePref != _localePref) {
      setState(() {
        _themeMode = c.themeMode;
        _localePref = c.localePref;
      });
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onAppShellPrefsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final forcedLocale = switch (_localePref) {
      AppLocalePref.system => null,
      AppLocalePref.ar => const Locale('ar'),
      AppLocalePref.en => const Locale('en'),
    };

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مذاكرة',
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: _themeMode,
      locale: forcedLocale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final c = widget.controller;
          return AnimatedSwitcher(
            duration: AppMotion.medium,
            switchInCurve: AppMotion.curve,
            switchOutCurve: AppMotion.curve,
            child: _showingSplash || (!c.isInitialized && c.loadError == null)
                ? const MozakraSplashOverlay(key: ValueKey('splash'))
                : _MainShell(
                    key: const ValueKey('shell'),
                    controller: c,
                  ),
          );
        },
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell({super.key, required this.controller});

  final MozakraController controller;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tabIndex = 0;

  void _setTab(int index) {
    setState(() => _tabIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);

    if (c.loadError != null && !c.isInitialized) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpace.x5),
              child: EmptyStateView(
                icon: LucideIcons.bookOpen,
                message: c.loadError!,
                actionLabel: strings.retry,
                onAction: c.initialize,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          TodayTab(controller: c, onJumpToTab: _setTab),
          DecksTab(controller: c),
          FocusTab(controller: c),
          ScheduleTab(controller: c),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: tokens.hairline)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: _setTab,
          destinations: [
            NavigationDestination(
              icon: const Icon(LucideIcons.bookOpen),
              label: strings.navToday,
            ),
            NavigationDestination(
              icon: const Icon(LucideIcons.layers),
              label: strings.navDecks,
            ),
            NavigationDestination(
              icon: const Icon(LucideIcons.timer),
              label: strings.navFocus,
            ),
            NavigationDestination(
              icon: const Icon(LucideIcons.calendar),
              label: strings.navSchedule,
            ),
          ],
        ),
      ),
    );
  }
}

