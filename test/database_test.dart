import 'package:flutter_test/flutter_test.dart';
import 'package:mozakra/core/database/app_database.dart';
import 'package:mozakra/core/sm2/sm2_engine.dart';

void main() {
  group('AppDatabase', () {
    late AppDatabase db;

    setUp(() async {
      db = await AppDatabase.open(inMemory: true);
    });

    tearDown(() async {
      await db.close();
    });

    test('seeds starter subjects, decks, due flashcards, exams, and classes', () async {
      final subjects = await db.fetchSubjects();
      final decks = await db.fetchDecks();
      final due = await db.fetchDueCards();
      final exams = await db.fetchExams();
      final classes = await db.fetchClassSlots();

      expect(subjects.length, 3);
      expect(decks.length, 3);
      expect(due.length, 13);
      expect(exams.length, 2);
      expect(classes.length, 3);
    });

    test('submitting SM-2 Good rating advances due date and logs review', () async {
      final dueBefore = await db.fetchDueCards();
      final card = dueBefore.first;

      await db.submitCardReview(card, Sm2Rating.good);

      final dueAfter = await db.fetchDueCards();
      final reviewedToday = await db.fetchReviewedCardsToday();
      expect(dueAfter.length, dueBefore.length - 1);
      expect(reviewedToday, 1);
    });

    test('recording Pomodoro focus session updates today focus and widget snapshot', () async {
      final subjects = await db.fetchSubjects();
      await db.recordPomodoroSession(
        durationMinutes: 25,
        kind: 'focus',
        subjectId: subjects.first.id,
      );

      final focusToday = await db.fetchFocusMinutesToday();
      final snap = await db.buildWidgetSnapshot();

      expect(focusToday, 25);
      expect(snap.focusMinutesToday, 25);
      expect(snap.dueCount, 13);
      expect(snap.examTitle, isNotEmpty);
      expect(snap.examDaysLeft, greaterThanOrEqualTo(0));
    });

    test('seeds purely Arabic starter data for ar locale and English for en locale', () async {
      final arDb = await AppDatabase.open(inMemory: true, seedLocaleCode: 'ar');
      addTearDown(arDb.close);
      final enDb = await AppDatabase.open(inMemory: true, seedLocaleCode: 'en');
      addTearDown(enDb.close);

      final arSubjects = await arDb.fetchSubjects();
      final enSubjects = await enDb.fetchSubjects();
      final arDue = await arDb.fetchDueCards();
      final enDue = await enDb.fetchDueCards();

      expect(arSubjects.length, 3);
      expect(enSubjects.length, 3);
      expect(arSubjects.first.name, 'اللغة العربية والبلاغة');
      expect(enSubjects.first.name, 'Academic Vocabulary');
      expect(arDue.length, 13);
      expect(enDue.length, 13);
      expect(enDue.every((c) => !RegExp(r'[\u0600-\u06FF]').hasMatch(c.front)), isTrue);
    });

    test('deleteAllStarterData removes starter rows while keeping user subjects and cards', () async {
      final userSubjId = await db.insertSubject(
        name: 'Custom Math',
        colorHex: 0xFF9E4F0E,
      );
      final userDeckId = await db.insertDeck(
        subjectId: userSubjId,
        title: 'Calculus Formulas',
      );
      await db.insertCard(
        deckId: userDeckId,
        front: 'd/dx(x²)',
        back: '2x',
      );

      expect(await db.countStarterItems(), greaterThan(0));

      await db.deleteAllStarterData();

      expect(await db.countStarterItems(), 0);
      final subjectsAfter = await db.fetchSubjects();
      final decksAfter = await db.fetchDecks();
      final dueAfter = await db.fetchDueCards();
      expect(subjectsAfter.length, 1);
      expect(subjectsAfter.first.name, 'Custom Math');
      expect(decksAfter.length, 1);
      expect(dueAfter.length, 1);
      expect(await db.getPref('starter_cleared'), '1');

      // Re-adding starter data restores sample rows in requested language without touching Custom Math
      await db.addStarterData(isArabic: false);
      expect(await db.countStarterItems(), greaterThan(0));
      final subjectsRestored = await db.fetchSubjects();
      expect(subjectsRestored.length, 4);
      expect(subjectsRestored.any((s) => s.name == 'Custom Math'), isTrue);
      expect(subjectsRestored.any((s) => s.name == 'Physics'), isTrue);
      expect(await db.getPref('starter_cleared'), '0');
    });
  });
}

