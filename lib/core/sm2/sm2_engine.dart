import 'dart:math' as math;

/// Recall difficulty ratings used by SuperMemo SM-2.
enum Sm2Rating { again, hard, good, easy }

/// Immutable scheduling state produced by [Sm2Engine.schedule].
class Sm2ScheduleResult {
  const Sm2ScheduleResult({
    required this.easinessFactor,
    required this.repetitions,
    required this.intervalDays,
    required this.lapses,
    required this.dueAt,
    required this.isRelearning,
  });

  final double easinessFactor;
  final int repetitions;
  final int intervalDays;
  final int lapses;
  final DateTime dueAt;
  final bool isRelearning;
}

/// Pure, deterministic SuperMemo SM-2 spaced-repetition scheduler.
abstract final class Sm2Engine {
  static const double defaultEasiness = 2.5;
  static const double minEasiness = 1.3;
  static const double maxEasiness = 3.0;
  static const Duration relearnDelay = Duration(minutes: 10);

  /// Computes the next review schedule given the card's current SM-2 state and [rating].
  static Sm2ScheduleResult schedule({
    required double easinessFactor,
    required int repetitions,
    required int intervalDays,
    required int lapses,
    required Sm2Rating rating,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final quality = switch (rating) {
      Sm2Rating.again => 1,
      Sm2Rating.hard => 3,
      Sm2Rating.good => 4,
      Sm2Rating.easy => 5,
    };

    var nextEf = easinessFactor +
        (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
    nextEf = nextEf.clamp(minEasiness, maxEasiness);

    if (rating == Sm2Rating.again) {
      return Sm2ScheduleResult(
        easinessFactor: nextEf,
        repetitions: 0,
        intervalDays: 0,
        lapses: lapses + 1,
        dueAt: current.add(relearnDelay),
        isRelearning: true,
      );
    }

    int nextReps = repetitions + 1;
    int nextInterval;

    if (repetitions == 0) {
      nextInterval = switch (rating) {
        Sm2Rating.again => 0,
        Sm2Rating.hard => 1,
        Sm2Rating.good => 1,
        Sm2Rating.easy => 4,
      };
    } else if (repetitions == 1) {
      nextInterval = switch (rating) {
        Sm2Rating.again => 0,
        Sm2Rating.hard => math.max(1, (intervalDays * 1.2).round()),
        Sm2Rating.good => 6,
        Sm2Rating.easy => 8,
      };
    } else {
      final multiplier = switch (rating) {
        Sm2Rating.again => 0.0,
        Sm2Rating.hard => 1.2,
        Sm2Rating.good => nextEf,
        Sm2Rating.easy => nextEf * 1.3,
      };
      nextInterval = math.max(intervalDays + 1, (intervalDays * multiplier).round());
    }

    return Sm2ScheduleResult(
      easinessFactor: nextEf,
      repetitions: nextReps,
      intervalDays: nextInterval,
      lapses: lapses,
      dueAt: current.add(Duration(days: nextInterval)),
      isRelearning: false,
    );
  }

  /// Human-readable preview label shown beneath each SM-2 rating button.
  static String previewLabel({
    required double easinessFactor,
    required int repetitions,
    required int intervalDays,
    required int lapses,
    required Sm2Rating rating,
    required bool isArabic,
  }) {
    final res = schedule(
      easinessFactor: easinessFactor,
      repetitions: repetitions,
      intervalDays: intervalDays,
      lapses: lapses,
      rating: rating,
    );
    if (res.isRelearning) {
      return isArabic ? '10 د' : '10m';
    }
    if (res.intervalDays < 30) {
      return isArabic ? '${res.intervalDays} ي' : '${res.intervalDays}d';
    }
    final months = (res.intervalDays / 30).round();
    return isArabic ? '$months ش' : '${months}mo';
  }
}

