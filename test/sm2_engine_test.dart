import 'package:flutter_test/flutter_test.dart';
import 'package:mozakra/core/sm2/sm2_engine.dart';

void main() {
  group('Sm2Engine', () {
    final fixedNow = DateTime(2026, 11, 14, 10, 0);

    test('schedules first good review at 1 day and second at 6 days', () {
      final r1 = Sm2Engine.schedule(
        easinessFactor: Sm2Engine.defaultEasiness,
        repetitions: 0,
        intervalDays: 0,
        lapses: 0,
        rating: Sm2Rating.good,
        now: fixedNow,
      );
      expect(r1.repetitions, 1);
      expect(r1.intervalDays, 1);
      expect(r1.isRelearning, isFalse);
      expect(r1.dueAt, fixedNow.add(const Duration(days: 1)));

      final r2 = Sm2Engine.schedule(
        easinessFactor: r1.easinessFactor,
        repetitions: r1.repetitions,
        intervalDays: r1.intervalDays,
        lapses: r1.lapses,
        rating: Sm2Rating.good,
        now: fixedNow,
      );
      expect(r2.repetitions, 2);
      expect(r2.intervalDays, 6);

      final r3 = Sm2Engine.schedule(
        easinessFactor: r2.easinessFactor,
        repetitions: r2.repetitions,
        intervalDays: r2.intervalDays,
        lapses: r2.lapses,
        rating: Sm2Rating.good,
        now: fixedNow,
      );
      expect(r3.repetitions, 3);
      expect(r3.intervalDays, greaterThan(6));
    });

    test('again resets repetitions, increments lapses, and sets 10m delay', () {
      final r = Sm2Engine.schedule(
        easinessFactor: 2.5,
        repetitions: 3,
        intervalDays: 14,
        lapses: 1,
        rating: Sm2Rating.again,
        now: fixedNow,
      );
      expect(r.repetitions, 0);
      expect(r.intervalDays, 0);
      expect(r.lapses, 2);
      expect(r.isRelearning, isTrue);
      expect(r.dueAt, fixedNow.add(const Duration(minutes: 10)));
      expect(r.easinessFactor, greaterThanOrEqualTo(Sm2Engine.minEasiness));
    });

    test('easiness factor never drops below minimum 1.3', () {
      var ef = 1.4;
      for (var i = 0; i < 6; i++) {
        final r = Sm2Engine.schedule(
          easinessFactor: ef,
          repetitions: 1,
          intervalDays: 1,
          lapses: i,
          rating: Sm2Rating.again,
          now: fixedNow,
        );
        ef = r.easinessFactor;
      }
      expect(ef, closeTo(Sm2Engine.minEasiness, 0.0001));
    });

    test('preview labels render concise Arabic and English durations', () {
      expect(
        Sm2Engine.previewLabel(
          easinessFactor: 2.5,
          repetitions: 0,
          intervalDays: 0,
          lapses: 0,
          rating: Sm2Rating.again,
          isArabic: true,
        ),
        '10 د',
      );
      expect(
        Sm2Engine.previewLabel(
          easinessFactor: 2.5,
          repetitions: 1,
          intervalDays: 1,
          lapses: 0,
          rating: Sm2Rating.good,
          isArabic: false,
        ),
        '6d',
      );
    });
  });
}

