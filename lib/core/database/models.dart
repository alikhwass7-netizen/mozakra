import 'package:flutter/foundation.dart';

/// Academic subject / category.
@immutable
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.createdAt,
  });

  final int id;
  final String name;
  final int colorHex;
  final DateTime createdAt;

  factory Subject.fromMap(Map<String, Object?> map) {
    return Subject(
      id: map['id'] as int,
      name: map['name'] as String,
      colorHex: map['color_hex'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}

/// Flashcard deck linked to a [Subject] with aggregated review counts.
@immutable
class DeckSummary {
  const DeckSummary({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.subjectColorHex,
    required this.title,
    required this.description,
    required this.totalCards,
    required this.dueCards,
    required this.createdAt,
  });

  final int id;
  final int subjectId;
  final String subjectName;
  final int subjectColorHex;
  final String title;
  final String description;
  final int totalCards;
  final int dueCards;
  final DateTime createdAt;

  factory DeckSummary.fromMap(Map<String, Object?> map) {
    return DeckSummary(
      id: map['id'] as int,
      subjectId: map['subject_id'] as int,
      subjectName: map['subject_name'] as String? ?? '',
      subjectColorHex: map['subject_color_hex'] as int? ?? 0xFF9E4F0E,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      totalCards: map['total_cards'] as int? ?? 0,
      dueCards: map['due_cards'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}

/// Single SM-2 flashcard.
@immutable
class FlashcardItem {
  const FlashcardItem({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    required this.note,
    required this.easinessFactor,
    required this.repetitions,
    required this.intervalDays,
    required this.lapses,
    required this.dueAt,
    required this.createdAt,
    this.deckTitle,
  });

  final int id;
  final int deckId;
  final String front;
  final String back;
  final String note;
  final double easinessFactor;
  final int repetitions;
  final int intervalDays;
  final int lapses;
  final DateTime dueAt;
  final DateTime createdAt;
  final String? deckTitle;

  bool isDueAt(DateTime now) => !dueAt.isAfter(now);

  factory FlashcardItem.fromMap(Map<String, Object?> map) {
    return FlashcardItem(
      id: map['id'] as int,
      deckId: map['deck_id'] as int,
      front: map['front'] as String,
      back: map['back'] as String,
      note: map['note'] as String? ?? '',
      easinessFactor: (map['easiness_factor'] as num).toDouble(),
      repetitions: map['repetitions'] as int,
      intervalDays: map['interval_days'] as int,
      lapses: map['lapses'] as int,
      dueAt: DateTime.fromMillisecondsSinceEpoch(map['due_at'] as int),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      deckTitle: map['deck_title'] as String?,
    );
  }
}

/// Recorded Pomodoro focus or break session.
@immutable
class PomodoroSession {
  const PomodoroSession({
    required this.id,
    required this.durationMinutes,
    required this.kind,
    required this.completedAt,
    this.subjectId,
    this.subjectName,
    this.subjectColorHex,
  });

  final int id;
  final int durationMinutes;
  final String kind; // 'focus' | 'short_break' | 'long_break'
  final DateTime completedAt;
  final int? subjectId;
  final String? subjectName;
  final int? subjectColorHex;

  factory PomodoroSession.fromMap(Map<String, Object?> map) {
    return PomodoroSession(
      id: map['id'] as int,
      durationMinutes: map['duration_minutes'] as int,
      kind: map['kind'] as String,
      completedAt: DateTime.fromMillisecondsSinceEpoch(map['completed_at'] as int),
      subjectId: map['subject_id'] as int?,
      subjectName: map['subject_name'] as String?,
      subjectColorHex: map['subject_color_hex'] as int?,
    );
  }
}

/// Upcoming or completed exam with countdown support.
@immutable
class ExamItem {
  const ExamItem({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.subjectColorHex,
    required this.title,
    required this.examAt,
    required this.roomNotes,
    required this.isCompleted,
  });

  final int id;
  final int subjectId;
  final String subjectName;
  final int subjectColorHex;
  final String title;
  final DateTime examAt;
  final String roomNotes;
  final bool isCompleted;

  factory ExamItem.fromMap(Map<String, Object?> map) {
    return ExamItem(
      id: map['id'] as int,
      subjectId: map['subject_id'] as int,
      subjectName: map['subject_name'] as String? ?? '',
      subjectColorHex: map['subject_color_hex'] as int? ?? 0xFF9E4F0E,
      title: map['title'] as String,
      examAt: DateTime.fromMillisecondsSinceEpoch(map['exam_at'] as int),
      roomNotes: map['room_notes'] as String? ?? '',
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
    );
  }
}

/// Weekly recurring class slot.
@immutable
class ClassSlot {
  const ClassSlot({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.subjectColorHex,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    required this.title,
    required this.location,
  });

  final int id;
  final int subjectId;
  final String subjectName;
  final int subjectColorHex;
  final int weekday; // ISO 1=Mon .. 7=Sun
  final int startMinutes; // minutes since midnight
  final int endMinutes;
  final String title;
  final String location;

  String get formattedTimeRange =>
      '${_fmt(startMinutes)} – ${_fmt(endMinutes)}';

  static String _fmt(int mins) {
    final h = (mins ~/ 60).toString().padLeft(2, '0');
    final m = (mins % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  factory ClassSlot.fromMap(Map<String, Object?> map) {
    return ClassSlot(
      id: map['id'] as int,
      subjectId: map['subject_id'] as int,
      subjectName: map['subject_name'] as String? ?? '',
      subjectColorHex: map['subject_color_hex'] as int? ?? 0xFF9E4F0E,
      weekday: map['weekday'] as int,
      startMinutes: map['start_minutes'] as int,
      endMinutes: map['end_minutes'] as int,
      title: map['title'] as String,
      location: map['location'] as String? ?? '',
    );
  }
}

/// Single day column for the weekly focus & review chart.
@immutable
class DailyStudyStat {
  const DailyStudyStat({
    required this.day,
    required this.focusMinutes,
    required this.reviewedCards,
  });

  final DateTime day;
  final int focusMinutes;
  final int reviewedCards;
}

/// Snapshot synced natively to iOS WidgetKit (`group.com.mozakraone`).
@immutable
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.dueCount,
    required this.cardFront,
    required this.cardDeck,
    required this.examTitle,
    required this.examDaysLeft,
    required this.examDateIso,
    required this.focusMinutesToday,
    required this.updatedAt,
  });

  final int dueCount;
  final String cardFront;
  final String cardDeck;
  final String examTitle;
  final int examDaysLeft;
  final String examDateIso;
  final int focusMinutesToday;
  final DateTime updatedAt;

  Map<String, Object> toChannelArgs() {
    return {
      'dueCount': dueCount,
      'cardFront': cardFront,
      'cardDeck': cardDeck,
      'examTitle': examTitle,
      'examDaysLeft': examDaysLeft,
      'examDateIso': examDateIso,
      'focusMinutesToday': focusMinutesToday,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

