import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../sm2/sm2_engine.dart';
import 'models.dart';
import 'starter_seeds.dart';

/// Local-only SQLite persistence layer powering flashcards, Pomodoro logs, and schedules.
class AppDatabase {
  AppDatabase._(this._db);

  final Database _db;

  static const String _dbFileName = 'mozakra_v1.db';
  static const int _schemaVersion = 2;
  static const List<String> _starterTrackedTables = [
    'subjects',
    'decks',
    'flashcards',
    'pomodoro_sessions',
    'exams',
    'class_slots',
  ];

  static OpenDatabaseOptions _openOptions({
    required bool singleInstance,
    required bool seedArabic,
  }) {
    return OpenDatabaseOptions(
      version: _schemaVersion,
      singleInstance: singleInstance,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (database, version) async {
        await _createSchema(database);
        await _seedInitialData(database, isArabic: seedArabic);
      },
      onUpgrade: _upgradeSchema,
    );
  }

  /// Opens the persistent on-device SQLite database (auto-seeding by device language on first launch).
  static Future<AppDatabase> open({
    bool inMemory = false,
    String? seedLocaleCode,
  }) async {
    final resolvedLang =
        (seedLocaleCode ?? PlatformDispatcher.instance.locale.languageCode)
            .toLowerCase();
    final seedArabic = resolvedLang.startsWith('ar');

    if (inMemory) {
      sqfliteFfiInit();
      final db = await databaseFactoryFfiNoIsolate.openDatabase(
        inMemoryDatabasePath,
        options: _openOptions(singleInstance: false, seedArabic: seedArabic),
      );
      return AppDatabase._(db);
    }

    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = p.join(await getDatabasesPath(), _dbFileName);
    final db = await databaseFactory.openDatabase(
      dbPath,
      options: _openOptions(singleInstance: true, seedArabic: seedArabic),
    );
    return AppDatabase._(db);
  }

  Future<void> close() => _db.close();

  static Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color_hex INTEGER NOT NULL,
        is_starter INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE decks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        is_starter INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE flashcards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        deck_id INTEGER NOT NULL,
        front TEXT NOT NULL,
        back TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        easiness_factor REAL NOT NULL DEFAULT 2.5,
        repetitions INTEGER NOT NULL DEFAULT 0,
        interval_days INTEGER NOT NULL DEFAULT 0,
        lapses INTEGER NOT NULL DEFAULT 0,
        is_starter INTEGER NOT NULL DEFAULT 0,
        due_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (deck_id) REFERENCES decks(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_flashcards_due ON flashcards(deck_id, due_at)',
    );

    await db.execute('''
      CREATE TABLE review_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_id INTEGER NOT NULL,
        rating INTEGER NOT NULL,
        reviewed_at INTEGER NOT NULL,
        FOREIGN KEY (card_id) REFERENCES flashcards(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE pomodoro_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER,
        duration_minutes INTEGER NOT NULL,
        kind TEXT NOT NULL,
        is_starter INTEGER NOT NULL DEFAULT 0,
        completed_at INTEGER NOT NULL,
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        exam_at INTEGER NOT NULL,
        room_notes TEXT NOT NULL DEFAULT '',
        is_completed INTEGER NOT NULL DEFAULT 0,
        is_starter INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE class_slots (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER NOT NULL,
        weekday INTEGER NOT NULL,
        start_minutes INTEGER NOT NULL,
        end_minutes INTEGER NOT NULL,
        title TEXT NOT NULL,
        location TEXT NOT NULL DEFAULT '',
        is_starter INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE app_prefs (
        pref_key TEXT PRIMARY KEY,
        pref_value TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      for (final table in _starterTrackedTables) {
        final cols = await db.rawQuery('PRAGMA table_info($table)');
        final hasCol = cols.any((c) => c['name'] == 'is_starter');
        if (!hasCol) {
          await db.execute(
            'ALTER TABLE $table ADD COLUMN is_starter INTEGER NOT NULL DEFAULT 0',
          );
        }
      }
    }
  }

  static Future<void> _seedInitialData(
    DatabaseExecutor db, {
    required bool isArabic,
  }) async {
    final now = DateTime.now();
    final nowMs = now.millisecondsSinceEpoch;
    final bundle = StarterSeedBundle.forLocale(isArabic: isArabic);

    final subjectIds = <String, int>{};
    for (final s in bundle.subjects) {
      subjectIds[s.key] = await db.insert('subjects', {
        'name': s.name,
        'color_hex': s.colorHex,
        'is_starter': 1,
        'created_at': nowMs,
      });
    }

    final deckIds = <String, int>{};
    for (final d in bundle.decks) {
      final subjectId = subjectIds[d.subjectKey]!;
      deckIds[d.key] = await db.insert('decks', {
        'subject_id': subjectId,
        'title': d.title,
        'description': d.description,
        'is_starter': 1,
        'created_at': nowMs,
      });
    }

    for (var i = 0; i < bundle.cards.length; i++) {
      final card = bundle.cards[i];
      await db.insert('flashcards', {
        'deck_id': deckIds[card.deckKey]!,
        'front': card.front,
        'back': card.back,
        'note': card.note,
        'easiness_factor': Sm2Engine.defaultEasiness,
        'repetitions': 0,
        'interval_days': 0,
        'lapses': 0,
        'is_starter': 1,
        'due_at': nowMs - (bundle.cards.length - i) * 1000,
        'created_at': nowMs,
      });
    }

    for (final exam in bundle.exams) {
      await db.insert('exams', {
        'subject_id': subjectIds[exam.subjectKey]!,
        'title': exam.title,
        'exam_at': now
            .add(Duration(days: exam.daysAhead, hours: exam.hoursAhead))
            .millisecondsSinceEpoch,
        'room_notes': exam.roomNotes,
        'is_completed': 0,
        'is_starter': 1,
      });
    }

    for (final slot in bundle.classes) {
      await db.insert('class_slots', {
        'subject_id': subjectIds[slot.subjectKey]!,
        'weekday': slot.weekday,
        'start_minutes': slot.startMinutes,
        'end_minutes': slot.endMinutes,
        'title': slot.title,
        'location': slot.location,
        'is_starter': 1,
      });
    }

    for (final session in bundle.focusSessions) {
      await db.insert('pomodoro_sessions', {
        'subject_id': subjectIds[session.subjectKey],
        'duration_minutes': session.minutes,
        'kind': 'focus',
        'is_starter': 1,
        'completed_at': now
            .subtract(Duration(days: session.daysAgo))
            .millisecondsSinceEpoch,
      });
    }
  }

  // ---------- SUBJECTS ----------

  Future<List<Subject>> fetchSubjects() async {
    final rows = await _db.query('subjects', orderBy: 'created_at ASC');
    return rows.map(Subject.fromMap).toList();
  }

  Future<int> insertSubject({required String name, required int colorHex}) {
    return _db.insert('subjects', {
      'name': name.trim(),
      'color_hex': colorHex,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> deleteSubject(int id) async {
    await _db.delete('subjects', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- DECKS ----------

  Future<List<DeckSummary>> fetchDecks({int? subjectId, String? query}) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final whereClauses = <String>[];
    final args = <Object?>[nowMs];

    if (subjectId != null) {
      whereClauses.add('d.subject_id = ?');
      args.add(subjectId);
    }
    if (query != null && query.trim().isNotEmpty) {
      whereClauses.add('(d.title LIKE ? OR s.name LIKE ?)');
      final pattern = '%${query.trim()}%';
      args.addAll([pattern, pattern]);
    }

    final whereSql =
        whereClauses.isEmpty ? '' : 'WHERE ${whereClauses.join(' AND ')}';

    final rows = await _db.rawQuery('''
      SELECT
        d.id,
        d.subject_id,
        s.name AS subject_name,
        s.color_hex AS subject_color_hex,
        d.title,
        d.description,
        d.created_at,
        COUNT(f.id) AS total_cards,
        SUM(CASE WHEN f.id IS NOT NULL AND f.due_at <= ? THEN 1 ELSE 0 END) AS due_cards
      FROM decks d
      INNER JOIN subjects s ON s.id = d.subject_id
      LEFT JOIN flashcards f ON f.deck_id = d.id
      $whereSql
      GROUP BY d.id
      ORDER BY due_cards DESC, d.created_at DESC
    ''', args);

    return rows.map(DeckSummary.fromMap).toList();
  }

  Future<int> insertDeck({
    required int subjectId,
    required String title,
    String description = '',
  }) {
    return _db.insert('decks', {
      'subject_id': subjectId,
      'title': title.trim(),
      'description': description.trim(),
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> updateDeck({
    required int id,
    required int subjectId,
    required String title,
    String description = '',
  }) async {
    await _db.update(
      'decks',
      {
        'subject_id': subjectId,
        'title': title.trim(),
        'description': description.trim(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteDeck(int deckId) async {
    await _db.delete('decks', where: 'id = ?', whereArgs: [deckId]);
  }

  // ---------- FLASHCARDS & SM-2 REVIEWS ----------

  Future<List<FlashcardItem>> fetchCardsForDeck(
    int deckId, {
    String? search,
  }) async {
    final hasSearch = search != null && search.trim().isNotEmpty;
    final pattern = hasSearch ? '%${search.trim()}%' : null;
    final rows = await _db.rawQuery(
      '''
      SELECT f.*, d.title AS deck_title
      FROM flashcards f
      INNER JOIN decks d ON d.id = f.deck_id
      WHERE f.deck_id = ?
      ${hasSearch ? 'AND (f.front LIKE ? OR f.back LIKE ? OR f.note LIKE ?)' : ''}
      ORDER BY f.due_at ASC, f.id ASC
      ''',
      hasSearch ? [deckId, pattern, pattern, pattern] : [deckId],
    );
    return rows.map(FlashcardItem.fromMap).toList();
  }

  Future<List<FlashcardItem>> fetchDueCards({int? deckId, int? limit}) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final deckFilter = deckId != null ? 'AND f.deck_id = ?' : '';
    final limitSql = limit != null ? 'LIMIT $limit' : '';
    final args = <Object?>[nowMs, ?deckId];
    final rows = await _db.rawQuery('''
      SELECT f.*, d.title AS deck_title
      FROM flashcards f
      INNER JOIN decks d ON d.id = f.deck_id
      WHERE f.due_at <= ? $deckFilter
      ORDER BY f.due_at ASC, f.id ASC
      $limitSql
    ''', args);
    return rows.map(FlashcardItem.fromMap).toList();
  }

  Future<int> insertCard({
    required int deckId,
    required String front,
    required String back,
    String note = '',
  }) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    return _db.insert('flashcards', {
      'deck_id': deckId,
      'front': front.trim(),
      'back': back.trim(),
      'note': note.trim(),
      'easiness_factor': Sm2Engine.defaultEasiness,
      'repetitions': 0,
      'interval_days': 0,
      'lapses': 0,
      'due_at': nowMs,
      'created_at': nowMs,
    });
  }

  Future<int> insertCardsBatch({
    required int deckId,
    required List<({String front, String back, String note})> cards,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    var inserted = 0;
    await _db.transaction((txn) async {
      for (var i = 0; i < cards.length; i++) {
        final c = cards[i];
        await txn.insert('flashcards', {
          'deck_id': deckId,
          'front': c.front.trim(),
          'back': c.back.trim(),
          'note': c.note.trim(),
          'easiness_factor': Sm2Engine.defaultEasiness,
          'repetitions': 0,
          'interval_days': 0,
          'lapses': 0,
          'due_at': nowMs + i,
          'created_at': nowMs,
        });
        inserted++;
      }
    });
    return inserted;
  }

  Future<void> updateCard({
    required int id,
    required String front,
    required String back,
    String note = '',
  }) async {
    await _db.update(
      'flashcards',
      {
        'front': front.trim(),
        'back': back.trim(),
        'note': note.trim(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteCard(int id) async {
    await _db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }

  Future<Sm2ScheduleResult> submitCardReview(
    FlashcardItem card,
    Sm2Rating rating,
  ) async {
    final now = DateTime.now();
    final next = Sm2Engine.schedule(
      easinessFactor: card.easinessFactor,
      repetitions: card.repetitions,
      intervalDays: card.intervalDays,
      lapses: card.lapses,
      rating: rating,
      now: now,
    );

    await _db.transaction((txn) async {
      await txn.update(
        'flashcards',
        {
          'easiness_factor': next.easinessFactor,
          'repetitions': next.repetitions,
          'interval_days': next.intervalDays,
          'lapses': next.lapses,
          'due_at': next.dueAt.millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [card.id],
      );
      await txn.insert('review_logs', {
        'card_id': card.id,
        'rating': rating.index,
        'reviewed_at': now.millisecondsSinceEpoch,
      });
    });

    return next;
  }

  // ---------- POMODORO SESSIONS & ANALYTICS ----------

  Future<int> recordPomodoroSession({
    required int durationMinutes,
    required String kind,
    int? subjectId,
  }) {
    return _db.insert('pomodoro_sessions', {
      'subject_id': subjectId,
      'duration_minutes': durationMinutes,
      'kind': kind,
      'completed_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<PomodoroSession>> fetchRecentSessions({int limit = 20}) async {
    final rows = await _db.rawQuery('''
      SELECT p.*, s.name AS subject_name, s.color_hex AS subject_color_hex
      FROM pomodoro_sessions p
      LEFT JOIN subjects s ON s.id = p.subject_id
      ORDER BY p.completed_at DESC
      LIMIT ?
    ''', [limit]);
    return rows.map(PomodoroSession.fromMap).toList();
  }

  Future<int> fetchFocusMinutesToday() async {
    final startOfDay = _startOfDay(DateTime.now()).millisecondsSinceEpoch;
    final rows = await _db.rawQuery('''
      SELECT COALESCE(SUM(duration_minutes), 0) AS mins
      FROM pomodoro_sessions
      WHERE kind = 'focus' AND completed_at >= ?
    ''', [startOfDay]);
    return (rows.first['mins'] as num?)?.toInt() ?? 0;
  }

  Future<int> fetchReviewedCardsToday() async {
    final startOfDay = _startOfDay(DateTime.now()).millisecondsSinceEpoch;
    final rows = await _db.rawQuery('''
      SELECT COUNT(*) AS cnt
      FROM review_logs
      WHERE reviewed_at >= ?
    ''', [startOfDay]);
    return (rows.first['cnt'] as num?)?.toInt() ?? 0;
  }

  Future<int> fetchStudyStreakDays() async {
    final reviewRows = await _db.rawQuery(
      'SELECT reviewed_at AS ts FROM review_logs',
    );
    final sessionRows = await _db.rawQuery(
      "SELECT completed_at AS ts FROM pomodoro_sessions WHERE kind = 'focus'",
    );

    final activeDays = <String>{};
    for (final r in [...reviewRows, ...sessionRows]) {
      final dt = DateTime.fromMillisecondsSinceEpoch(r['ts'] as int);
      activeDays.add('${dt.year}-${dt.month}-${dt.day}');
    }

    if (activeDays.isEmpty) return 0;

    var day = _startOfDay(DateTime.now());
    String key(DateTime d) => '${d.year}-${d.month}-${d.day}';
    // Allow streak to stay alive if today hasn't been logged yet but yesterday was active.
    if (!activeDays.contains(key(day))) {
      day = day.subtract(const Duration(days: 1));
      if (!activeDays.contains(key(day))) return 0;
    }

    var streak = 0;
    while (activeDays.contains(key(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<List<DailyStudyStat>> fetchWeeklyStudyStats() async {
    final today = _startOfDay(DateTime.now());
    final weekStart = today.subtract(const Duration(days: 6));
    final startMs = weekStart.millisecondsSinceEpoch;

    final sessions = await _db.rawQuery(
      "SELECT duration_minutes, completed_at FROM pomodoro_sessions WHERE kind = 'focus' AND completed_at >= ?",
      [startMs],
    );
    final reviews = await _db.rawQuery(
      'SELECT reviewed_at FROM review_logs WHERE reviewed_at >= ?',
      [startMs],
    );

    final minsByDay = <String, int>{};
    final cardsByDay = <String, int>{};
    String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

    for (final s in sessions) {
      final d = DateTime.fromMillisecondsSinceEpoch(s['completed_at'] as int);
      final k = dayKey(d);
      minsByDay[k] = (minsByDay[k] ?? 0) + (s['duration_minutes'] as int);
    }
    for (final r in reviews) {
      final d = DateTime.fromMillisecondsSinceEpoch(r['reviewed_at'] as int);
      final k = dayKey(d);
      cardsByDay[k] = (cardsByDay[k] ?? 0) + 1;
    }

    return List<DailyStudyStat>.generate(7, (idx) {
      final d = weekStart.add(Duration(days: idx));
      final k = dayKey(d);
      return DailyStudyStat(
        day: d,
        focusMinutes: minsByDay[k] ?? 0,
        reviewedCards: cardsByDay[k] ?? 0,
      );
    });
  }

  // ---------- EXAMS & CLASS SCHEDULE ----------

  Future<List<ExamItem>> fetchExams() async {
    final rows = await _db.rawQuery('''
      SELECT e.*, s.name AS subject_name, s.color_hex AS subject_color_hex
      FROM exams e
      INNER JOIN subjects s ON s.id = e.subject_id
      ORDER BY e.is_completed ASC, e.exam_at ASC
    ''');
    return rows.map(ExamItem.fromMap).toList();
  }

  Future<int> insertExam({
    required int subjectId,
    required String title,
    required DateTime examAt,
    String roomNotes = '',
  }) {
    return _db.insert('exams', {
      'subject_id': subjectId,
      'title': title.trim(),
      'exam_at': examAt.millisecondsSinceEpoch,
      'room_notes': roomNotes.trim(),
      'is_completed': 0,
    });
  }

  Future<void> toggleExamCompleted(int id, bool isCompleted) async {
    await _db.update(
      'exams',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteExam(int id) async {
    await _db.delete('exams', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ClassSlot>> fetchClassSlots() async {
    final rows = await _db.rawQuery('''
      SELECT c.*, s.name AS subject_name, s.color_hex AS subject_color_hex
      FROM class_slots c
      INNER JOIN subjects s ON s.id = c.subject_id
      ORDER BY c.weekday ASC, c.start_minutes ASC
    ''');
    return rows.map(ClassSlot.fromMap).toList();
  }

  Future<int> insertClassSlot({
    required int subjectId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    required String title,
    String location = '',
  }) {
    return _db.insert('class_slots', {
      'subject_id': subjectId,
      'weekday': weekday,
      'start_minutes': startMinutes,
      'end_minutes': endMinutes,
      'title': title.trim(),
      'location': location.trim(),
    });
  }

  Future<void> deleteClassSlot(int id) async {
    await _db.delete('class_slots', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- PREFERENCES & WIDGET SNAPSHOT ----------

  Future<String?> getPref(String key) async {
    final rows = await _db.query(
      'app_prefs',
      where: 'pref_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['pref_value'] as String?;
  }

  Future<void> setPref(String key, String value) async {
    await _db.insert(
      'app_prefs',
      {'pref_key': key, 'pref_value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Counts all remaining seeded starter items across study tables.
  Future<int> countStarterItems() async {
    var total = 0;
    for (final table in _starterTrackedTables) {
      final rows = await _db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM $table WHERE is_starter = 1',
      );
      total += (rows.first['cnt'] as num?)?.toInt() ?? 0;
    }
    return total;
  }

  static Future<void> _deleteStarterRows(DatabaseExecutor exec) async {
    for (final table in const [
      'flashcards',
      'decks',
      'exams',
      'class_slots',
      'pomodoro_sessions',
      'subjects',
    ]) {
      await exec.delete(table, where: 'is_starter = 1');
    }
  }

  /// Removes every seeded starter item while preserving records created by the user.
  Future<void> deleteAllStarterData() async {
    await _db.transaction((txn) async {
      await _deleteStarterRows(txn);
      await txn.insert(
        'app_prefs',
        {'pref_key': 'starter_cleared', 'pref_value': '1'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  /// Inserts (or refreshes without duplicates) starter study examples in the requested language.
  Future<void> addStarterData({bool? isArabic}) async {
    final useArabic = isArabic ??
        PlatformDispatcher.instance.locale.languageCode
            .toLowerCase()
            .startsWith('ar');
    await _db.transaction((txn) async {
      await _deleteStarterRows(txn);
      await _seedInitialData(txn, isArabic: useArabic);
      await txn.insert(
        'app_prefs',
        {'pref_key': 'starter_cleared', 'pref_value': '0'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  /// Clears all user and starter study records completely.
  Future<void> deleteAllData() async {
    await _db.transaction((txn) async {
      for (final table in const [
        'review_logs',
        'flashcards',
        'decks',
        'exams',
        'class_slots',
        'pomodoro_sessions',
        'subjects',
      ]) {
        await txn.delete(table);
      }
      await txn.insert(
        'app_prefs',
        {'pref_key': 'starter_cleared', 'pref_value': '1'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<WidgetSnapshot> buildWidgetSnapshot() async {
    final now = DateTime.now();
    final dueCards = await fetchDueCards(limit: 1);
    final dueCountRows = await _db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM flashcards WHERE due_at <= ?',
      [now.millisecondsSinceEpoch],
    );
    final dueCount = (dueCountRows.first['cnt'] as num?)?.toInt() ?? 0;

    final exams = await fetchExams();
    final upcoming = exams
        .where((e) => !e.isCompleted && e.examAt.isAfter(now))
        .toList();
    final nextExam = upcoming.isNotEmpty ? upcoming.first : null;

    final examDaysLeft = nextExam == null
        ? -1
        : _startOfDay(nextExam.examAt)
            .difference(_startOfDay(now))
            .inDays
            .clamp(0, 999);

    final focusMinutes = await fetchFocusMinutesToday();

    return WidgetSnapshot(
      dueCount: dueCount,
      cardFront: dueCards.isNotEmpty ? dueCards.first.front : '',
      cardDeck: dueCards.isNotEmpty ? (dueCards.first.deckTitle ?? '') : '',
      examTitle: nextExam?.title ?? '',
      examDaysLeft: examDaysLeft,
      examDateIso: nextExam?.examAt.toIso8601String() ?? '',
      focusMinutesToday: focusMinutes,
      updatedAt: now,
    );
  }

  static DateTime _startOfDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);
}
