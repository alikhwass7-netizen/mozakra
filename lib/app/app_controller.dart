import 'dart:async';

import 'package:flutter/material.dart';

import '../core/audio/focus_audio_service.dart';
import '../core/database/app_database.dart';
import '../core/database/models.dart';
import '../core/io/deck_io_service.dart';
import '../core/sm2/sm2_engine.dart';
import '../core/widget_sync/widget_sync_service.dart';
import 'localization/app_strings.dart';

/// Active phase of the Pomodoro focus timer.
enum PomodoroPhase { focus, shortBreak, longBreak }

/// Central application state coordinator persisting to local SQLite and syncing iOS WidgetKit.
class MozakraController extends ChangeNotifier {
  MozakraController({
    required AppDatabase database,
    FocusAudioService? audioService,
    WidgetSyncService? widgetSync,
  })  : _db = database,
        _audio = audioService ?? FocusAudioService(),
        _widgetSync = widgetSync ?? WidgetSyncService();

  final AppDatabase _db;
  final FocusAudioService _audio;
  final WidgetSyncService _widgetSync;

  bool isInitialized = false;
  String? loadError;

  AppLocalePref localePref = AppLocalePref.system;
  ThemeMode themeMode = ThemeMode.system;

  int focusDurationMin = 25;
  int shortBreakMin = 5;
  int longBreakMin = 15;

  List<Subject> subjects = const [];
  List<DeckSummary> decks = const [];
  List<ExamItem> exams = const [];
  List<ClassSlot> classSlots = const [];
  List<PomodoroSession> recentSessions = const [];
  List<DailyStudyStat> weeklyStats = const [];

  int dueTotalCount = 0;
  int focusMinutesToday = 0;
  int reviewedCardsToday = 0;
  int streakDays = 0;
  int starterItemsCount = 0;
  bool get hasStarterData => starterItemsCount > 0;
  WidgetSnapshot? widgetSnapshot;

  // Pomodoro state (survives tab switches)
  PomodoroPhase phase = PomodoroPhase.focus;
  int remainingSeconds = 25 * 60;
  int totalPhaseSeconds = 25 * 60;
  bool isTimerRunning = false;
  int? linkedSubjectId;
  int completedCycles = 0;
  Timer? _ticker;

  FocusSoundTrack get currentSound => _audio.currentTrack;
  double get soundVolume => _audio.volume;
  bool get isAudioPlaying => _audio.isPlaying;

  Future<void> initialize() async {
    try {
      await _loadPreferences();
      await refreshAll();
      isInitialized = true;
      loadError = null;
    } catch (e) {
      loadError = e.toString();
    }
    notifyListeners();
  }

  Future<void> _loadPreferences() async {
    final loc = await _db.getPref('locale');
    localePref = switch (loc) {
      'ar' => AppLocalePref.ar,
      'en' => AppLocalePref.en,
      _ => AppLocalePref.system,
    };

    final theme = await _db.getPref('theme');
    themeMode = switch (theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    focusDurationMin =
        int.tryParse(await _db.getPref('focus_min') ?? '') ?? 25;
    shortBreakMin =
        int.tryParse(await _db.getPref('short_break_min') ?? '') ?? 5;
    longBreakMin =
        int.tryParse(await _db.getPref('long_break_min') ?? '') ?? 15;

    if (!isTimerRunning) {
      totalPhaseSeconds = _phaseMinutes(phase) * 60;
      remainingSeconds = totalPhaseSeconds;
    }
  }

  Future<void> refreshAll() async {
    final nextSubjects = await _db.fetchSubjects();
    final nextDecks = await _db.fetchDecks();
    final nextExams = await _db.fetchExams();
    final nextClassSlots = await _db.fetchClassSlots();
    final nextRecentSessions = await _db.fetchRecentSessions();
    final nextWeeklyStats = await _db.fetchWeeklyStudyStats();

    final nextDueTotalCount = nextDecks.fold<int>(0, (sum, d) => sum + d.dueCards);
    final nextFocusMinutesToday = await _db.fetchFocusMinutesToday();
    final nextReviewedCardsToday = await _db.fetchReviewedCardsToday();
    final nextStreakDays = await _db.fetchStudyStreakDays();
    final nextStarterItemsCount = await _db.countStarterItems();

    final nextLinkedSubjectId = (linkedSubjectId != null &&
            !nextSubjects.any((s) => s.id == linkedSubjectId))
        ? null
        : linkedSubjectId;

    final nextWidgetSnapshot = await _db.buildWidgetSnapshot();
    await _widgetSync.syncSnapshot(nextWidgetSnapshot);

    subjects = nextSubjects;
    decks = nextDecks;
    exams = nextExams;
    classSlots = nextClassSlots;
    recentSessions = nextRecentSessions;
    weeklyStats = nextWeeklyStats;
    dueTotalCount = nextDueTotalCount;
    focusMinutesToday = nextFocusMinutesToday;
    reviewedCardsToday = nextReviewedCardsToday;
    streakDays = nextStreakDays;
    starterItemsCount = nextStarterItemsCount;
    linkedSubjectId = nextLinkedSubjectId;
    widgetSnapshot = nextWidgetSnapshot;
    notifyListeners();
  }

  // ---------- PREFERENCES ----------

  Future<void> setLocalePref(AppLocalePref pref) async {
    localePref = pref;
    await _db.setPref('locale', pref.name);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _db.setPref('theme', mode.name);
    notifyListeners();
  }

  Future<void> updatePomodoroDurations({
    required int focus,
    required int shortBreak,
    required int longBreak,
  }) async {
    focusDurationMin = focus.clamp(5, 90);
    shortBreakMin = shortBreak.clamp(1, 30);
    longBreakMin = longBreak.clamp(5, 60);
    await _db.setPref('focus_min', '$focusDurationMin');
    await _db.setPref('short_break_min', '$shortBreakMin');
    await _db.setPref('long_break_min', '$longBreakMin');

    if (!isTimerRunning) {
      totalPhaseSeconds = _phaseMinutes(phase) * 60;
      remainingSeconds = totalPhaseSeconds;
    }
    notifyListeners();
  }

  // ---------- SUBJECTS, DECKS & CARDS ----------

  Future<int> addSubject(String name, int colorHex) async {
    final id = await _db.insertSubject(name: name, colorHex: colorHex);
    await refreshAll();
    return id;
  }

  Future<void> deleteSubject(int subjectId) async {
    await _db.deleteSubject(subjectId);
    await refreshAll();
  }

  Future<int> addDeck({
    required int subjectId,
    required String title,
    String description = '',
  }) async {
    final id = await _db.insertDeck(
      subjectId: subjectId,
      title: title,
      description: description,
    );
    await refreshAll();
    return id;
  }

  Future<void> deleteDeck(int deckId) async {
    await _db.deleteDeck(deckId);
    await refreshAll();
  }

  Future<List<FlashcardItem>> getCardsForDeck(int deckId, {String? search}) {
    return _db.fetchCardsForDeck(deckId, search: search);
  }

  Future<List<FlashcardItem>> getDueCards({int? deckId}) {
    return _db.fetchDueCards(deckId: deckId);
  }

  Future<void> addCard({
    required int deckId,
    required String front,
    required String back,
    String note = '',
  }) async {
    await _db.insertCard(deckId: deckId, front: front, back: back, note: note);
    await refreshAll();
  }

  Future<void> updateCard({
    required int id,
    required String front,
    required String back,
    String note = '',
  }) async {
    await _db.updateCard(id: id, front: front, back: back, note: note);
    await refreshAll();
  }

  Future<void> deleteCard(int id) async {
    await _db.deleteCard(id);
    await refreshAll();
  }

  Future<Sm2ScheduleResult> submitReview(
    FlashcardItem card,
    Sm2Rating rating,
  ) async {
    final res = await _db.submitCardReview(card, rating);
    await refreshAll();
    return res;
  }

  Future<int> importParsedDeck({
    required int subjectId,
    required String title,
    required List<ImportedCardDraft> cards,
  }) async {
    final deckId = await _db.insertDeck(
      subjectId: subjectId,
      title: title,
    );
    await _db.insertCardsBatch(
      deckId: deckId,
      cards: cards
          .map((c) => (front: c.front, back: c.back, note: c.note))
          .toList(),
    );
    await refreshAll();
    return deckId;
  }

  // ---------- POMODORO & AUDIO ----------

  int _phaseMinutes(PomodoroPhase p) => switch (p) {
        PomodoroPhase.focus => focusDurationMin,
        PomodoroPhase.shortBreak => shortBreakMin,
        PomodoroPhase.longBreak => longBreakMin,
      };

  void selectPhase(PomodoroPhase next) {
    pauseTimer();
    phase = next;
    totalPhaseSeconds = _phaseMinutes(next) * 60;
    remainingSeconds = totalPhaseSeconds;
    notifyListeners();
  }

  void setLinkedSubject(int? subjectId) {
    linkedSubjectId = subjectId;
    notifyListeners();
  }

  Future<void> startTimer() async {
    if (isTimerRunning) return;
    isTimerRunning = true;
    await _audio.resumeIfSelected();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds > 1) {
        remainingSeconds--;
        notifyListeners();
      } else {
        unawaited(_completeCurrentPhase());
      }
    });
    notifyListeners();
  }

  Future<void> pauseTimer() async {
    _ticker?.cancel();
    _ticker = null;
    isTimerRunning = false;
    await _audio.pauseAmbient();
    notifyListeners();
  }

  Future<void> resetTimer() async {
    await pauseTimer();
    totalPhaseSeconds = _phaseMinutes(phase) * 60;
    remainingSeconds = totalPhaseSeconds;
    notifyListeners();
  }

  Future<void> finishSessionEarly() async {
    final elapsedMinutes = ((totalPhaseSeconds - remainingSeconds) / 60)
        .round()
        .clamp(1, _phaseMinutes(phase));
    await _completeCurrentPhase(overrideMinutes: elapsedMinutes);
  }

  Future<void> _completeCurrentPhase({int? overrideMinutes}) async {
    _ticker?.cancel();
    _ticker = null;
    isTimerRunning = false;
    await _audio.pauseAmbient();
    await _audio.playCompletionChime();

    final loggedMinutes = overrideMinutes ?? _phaseMinutes(phase);
    final kind = switch (phase) {
      PomodoroPhase.focus => 'focus',
      PomodoroPhase.shortBreak => 'short_break',
      PomodoroPhase.longBreak => 'long_break',
    };

    await _db.recordPomodoroSession(
      durationMinutes: loggedMinutes,
      kind: kind,
      subjectId: linkedSubjectId,
    );

    if (phase == PomodoroPhase.focus) {
      completedCycles++;
      phase = (completedCycles % 4 == 0)
          ? PomodoroPhase.longBreak
          : PomodoroPhase.shortBreak;
    } else {
      phase = PomodoroPhase.focus;
    }

    totalPhaseSeconds = _phaseMinutes(phase) * 60;
    remainingSeconds = totalPhaseSeconds;
    await refreshAll();
  }

  Future<void> selectSoundTrack(FocusSoundTrack track) async {
    await _audio.setTrack(track, playNow: isTimerRunning);
    notifyListeners();
  }

  Future<void> setSoundVolume(double value) async {
    await _audio.setVolume(value);
    notifyListeners();
  }

  // ---------- EXAMS & CLASSES ----------

  Future<void> addExam({
    required int subjectId,
    required String title,
    required DateTime examAt,
    String roomNotes = '',
  }) async {
    await _db.insertExam(
      subjectId: subjectId,
      title: title,
      examAt: examAt,
      roomNotes: roomNotes,
    );
    await refreshAll();
  }

  Future<void> toggleExamCompleted(ExamItem exam) async {
    await _db.toggleExamCompleted(exam.id, !exam.isCompleted);
    await refreshAll();
  }

  Future<void> deleteExam(int id) async {
    await _db.deleteExam(id);
    await refreshAll();
  }

  Future<void> addClassSlot({
    required int subjectId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    required String title,
    String location = '',
  }) async {
    await _db.insertClassSlot(
      subjectId: subjectId,
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      title: title,
      location: location,
    );
    await refreshAll();
  }

  Future<void> deleteClassSlot(int id) async {
    await _db.deleteClassSlot(id);
    await refreshAll();
  }

  // ---------- DATA MANAGEMENT ----------

  Future<void> clearStarterData() async {
    await _db.deleteAllStarterData();
    await refreshAll();
  }

  Future<void> restoreStarterData({required bool isArabic}) async {
    await _db.addStarterData(isArabic: isArabic);
    await refreshAll();
  }

  Future<void> clearAllStudyData() async {
    await _db.deleteAllData();
    await refreshAll();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    unawaited(_audio.dispose());
    unawaited(_db.close());
    super.dispose();
  }
}

