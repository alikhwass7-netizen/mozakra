import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/models.dart';

/// Parsed card row returned from JSON/CSV import before database insertion.
class ImportedCardDraft {
  const ImportedCardDraft({
    required this.front,
    required this.back,
    this.note = '',
  });

  final String front;
  final String back;
  final String note;
}

/// Result of parsing an imported deck file.
class ParsedDeckImport {
  const ParsedDeckImport({
    required this.suggestedTitle,
    required this.cards,
    required this.skippedRows,
  });

  final String suggestedTitle;
  final List<ImportedCardDraft> cards;
  final int skippedRows;
}

/// Pure Dart RFC-4180 CSV & JSON deck serializer/deserializer with UTF-8 BOM support.
abstract final class DeckIoService {
  /// Serializes a deck and its cards into human-readable formatted JSON.
  static String encodeJson({
    required DeckSummary deck,
    required List<FlashcardItem> cards,
  }) {
    final payload = {
      'app': 'Mozakra',
      'schema': 1,
      'deckTitle': deck.title,
      'subject': deck.subjectName,
      'description': deck.description,
      'exportedAt': DateTime.now().toIso8601String(),
      'cards': cards
          .map(
            (c) => {
              'front': c.front,
              'back': c.back,
              if (c.note.isNotEmpty) 'note': c.note,
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Serializes cards into RFC-4180 CSV prefixed with UTF-8 BOM for Arabic Excel/Numbers compatibility.
  static String encodeCsv({
    required List<FlashcardItem> cards,
  }) {
    final buffer = StringBuffer('\uFEFFfront,back,note\r\n');
    for (final c in cards) {
      buffer
        ..write(_csvEscape(c.front))
        ..write(',')
        ..write(_csvEscape(c.back))
        ..write(',')
        ..write(_csvEscape(c.note))
        ..write('\r\n');
    }
    return buffer.toString();
  }

  /// Parses either JSON or CSV content into validated [ImportedCardDraft] items.
  static ParsedDeckImport parseContent({
    required String content,
    required String fileName,
  }) {
    final clean = _stripBom(content).trim();
    final fallbackTitle = p.basenameWithoutExtension(fileName).trim().isEmpty
        ? 'Imported Deck'
        : p.basenameWithoutExtension(fileName).trim();

    if (clean.isEmpty) {
      return ParsedDeckImport(
        suggestedTitle: fallbackTitle,
        cards: const [],
        skippedRows: 0,
      );
    }

    if (clean.startsWith('{') || clean.startsWith('[')) {
      return _parseJson(clean, fallbackTitle);
    }
    return _parseCsv(clean, fallbackTitle);
  }

  /// Writes exported deck file to temporary directory and invokes the native share sheet.
  static Future<void> shareExportedDeck({
    required DeckSummary deck,
    required List<FlashcardItem> cards,
    required bool asCsv,
  }) async {
    final dir = await getTemporaryDirectory();
    final safeName = deck.title
        .replaceAll(RegExp(r'[^\w\u0600-\u06FF\- ]+'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    final baseName = safeName.isEmpty ? 'mozakra_deck' : safeName;
    final ext = asCsv ? 'csv' : 'json';
    final file = File(p.join(dir.path, '$baseName.$ext'));

    final content = asCsv
        ? encodeCsv(cards: cards)
        : encodeJson(deck: deck, cards: cards);
    await file.writeAsString(content, encoding: utf8);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: deck.title,
      ),
    );
  }

  static ParsedDeckImport _parseJson(String clean, String fallbackTitle) {
    final decoded = jsonDecode(clean);
    String title = fallbackTitle;
    List<dynamic> rawList;

    if (decoded is Map<String, dynamic>) {
      final t = (decoded['deckTitle'] ?? decoded['title'] ?? '').toString().trim();
      if (t.isNotEmpty) title = t;
      final cardsField = decoded['cards'] ?? decoded['items'];
      if (cardsField is! List) {
        throw const FormatException('Missing cards array');
      }
      rawList = cardsField;
    } else if (decoded is List) {
      rawList = decoded;
    } else {
      throw const FormatException('Unsupported JSON structure');
    }

    final valid = <ImportedCardDraft>[];
    var skipped = 0;

    for (final item in rawList) {
      if (item is Map) {
        final front = (item['front'] ?? item['question'] ?? '').toString().trim();
        final back = (item['back'] ?? item['answer'] ?? '').toString().trim();
        final note = (item['note'] ?? item['hint'] ?? '').toString().trim();
        if (front.isNotEmpty && back.isNotEmpty) {
          valid.add(ImportedCardDraft(front: front, back: back, note: note));
        } else {
          skipped++;
        }
      } else {
        skipped++;
      }
    }

    return ParsedDeckImport(
      suggestedTitle: title,
      cards: valid,
      skippedRows: skipped,
    );
  }

  static ParsedDeckImport _parseCsv(String clean, String fallbackTitle) {
    final rows = _parseRfc4180Csv(clean);
    if (rows.isEmpty) {
      return ParsedDeckImport(
        suggestedTitle: fallbackTitle,
        cards: const [],
        skippedRows: 0,
      );
    }

    var startIndex = 0;
    var frontCol = 0;
    var backCol = 1;
    var noteCol = 2;

    final header = rows.first.map((e) => e.trim().toLowerCase()).toList();
    final hasHeader = header.any(
      (h) =>
          h == 'front' ||
          h == 'question' ||
          h == 'back' ||
          h == 'answer' ||
          h == 'السؤال' ||
          h == 'الإجابة',
    );

    if (hasHeader) {
      startIndex = 1;
      final fIdx = header.indexWhere((h) => h == 'front' || h == 'question' || h == 'السؤال');
      final bIdx = header.indexWhere((h) => h == 'back' || h == 'answer' || h == 'الإجابة');
      final nIdx = header.indexWhere((h) => h == 'note' || h == 'hint' || h == 'ملاحظة');
      if (fIdx >= 0) frontCol = fIdx;
      if (bIdx >= 0) backCol = bIdx;
      noteCol = nIdx;
    }

    final valid = <ImportedCardDraft>[];
    var skipped = 0;

    for (var i = startIndex; i < rows.length; i++) {
      final row = rows[i];
      final front = frontCol >= 0 && frontCol < row.length ? row[frontCol].trim() : '';
      final back = backCol >= 0 && backCol < row.length ? row[backCol].trim() : '';
      final note = noteCol >= 0 && noteCol < row.length ? row[noteCol].trim() : '';

      if (front.isEmpty && back.isEmpty) continue;
      if (front.isNotEmpty && back.isNotEmpty) {
        valid.add(ImportedCardDraft(front: front, back: back, note: note));
      } else {
        skipped++;
      }
    }

    return ParsedDeckImport(
      suggestedTitle: fallbackTitle,
      cards: valid,
      skippedRows: skipped,
    );
  }

  static List<List<String>> _parseRfc4180Csv(String input) {
    final rows = <List<String>>[];
    var currentRow = <String>[];
    final field = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          currentRow.add(field.toString());
          field.clear();
        } else if (ch == '\r' || ch == '\n') {
          if (ch == '\r' && i + 1 < input.length && input[i + 1] == '\n') {
            i++;
          }
          currentRow.add(field.toString());
          field.clear();
          rows.add(currentRow);
          currentRow = <String>[];
        } else {
          field.write(ch);
        }
      }
    }

    if (field.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(field.toString());
      rows.add(currentRow);
    }

    return rows;
  }

  static String _csvEscape(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n') || value.contains('\r');
    if (!needsQuotes) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  static String _stripBom(String s) {
    if (s.startsWith('\uFEFF')) return s.substring(1);
    return s;
  }
}

