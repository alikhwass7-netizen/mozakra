import 'package:flutter_test/flutter_test.dart';
import 'package:mozakra/core/database/models.dart';
import 'package:mozakra/core/io/deck_io_service.dart';

void main() {
  group('DeckIoService', () {
    final deck = DeckSummary(
      id: 1,
      subjectId: 1,
      subjectName: 'Physics',
      subjectColorHex: 0xFF2B5B78,
      title: 'مراجعة الفيزياء',
      description: 'اختبار عملي',
      totalCards: 2,
      dueCards: 2,
      createdAt: DateTime(2026, 11, 14),
    );

    final cards = [
      FlashcardItem(
        id: 1,
        deckId: 1,
        front: 'قانون أوم',
        back: 'V = I · R, measured in Volts',
        note: 'ملاحظة "مهمة"',
        easinessFactor: 2.5,
        repetitions: 0,
        intervalDays: 0,
        lapses: 0,
        dueAt: DateTime(2026, 11, 14),
        createdAt: DateTime(2026, 11, 14),
      ),
      FlashcardItem(
        id: 2,
        deckId: 1,
        front: 'Energy unit',
        back: 'Joule (J)',
        note: '',
        easinessFactor: 2.5,
        repetitions: 0,
        intervalDays: 0,
        lapses: 0,
        dueAt: DateTime(2026, 11, 14),
        createdAt: DateTime(2026, 11, 14),
      ),
    ];

    test('roundtrips JSON cleanly preserving Arabic text and notes', () {
      final jsonText = DeckIoService.encodeJson(deck: deck, cards: cards);
      final parsed = DeckIoService.parseContent(
        content: jsonText,
        fileName: 'physics.json',
      );
      expect(parsed.suggestedTitle, 'مراجعة الفيزياء');
      expect(parsed.cards.length, 2);
      expect(parsed.cards.first.front, 'قانون أوم');
      expect(parsed.cards.first.note, 'ملاحظة "مهمة"');
      expect(parsed.skippedRows, 0);
    });

    test('roundtrips RFC-4180 CSV with UTF-8 BOM, commas, and quotes', () {
      final csvText = DeckIoService.encodeCsv(cards: cards);
      expect(csvText.startsWith('\uFEFF'), isTrue);

      final parsed = DeckIoService.parseContent(
        content: csvText,
        fileName: 'exported.csv',
      );
      expect(parsed.suggestedTitle, 'exported');
      expect(parsed.cards.length, 2);
      expect(parsed.cards.first.back, 'V = I · R, measured in Volts');
      expect(parsed.cards.first.note, 'ملاحظة "مهمة"');
    });

    test('skips incomplete rows in CSV import cleanly', () {
      const rawCsv = 'السؤال,الإجابة\nسؤال 1,جواب 1\nسؤال ناقص,\nسؤال 2,جواب 2\n';
      final parsed = DeckIoService.parseContent(
        content: rawCsv,
        fileName: 'arabic_cards.csv',
      );
      expect(parsed.cards.length, 2);
      expect(parsed.skippedRows, 1);
    });
  });
}

