import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mozakra/app/app.dart';
import 'package:mozakra/app/app_controller.dart';
import 'package:mozakra/app/localization/app_strings.dart';
import 'package:mozakra/core/audio/focus_audio_service.dart';
import 'package:mozakra/core/database/app_database.dart';
import 'package:mozakra/features/flashcards/decks_tab.dart';
import 'package:mozakra/features/splash/splash_screen.dart';

void main() {
  Future<MozakraController> createTestController(
    WidgetTester tester, {
    String seedLocaleCode = 'ar',
  }) async {
    late MozakraController controller;
    await tester.runAsync(() async {
      final db = await AppDatabase.open(
        inMemory: true,
        seedLocaleCode: seedLocaleCode,
      );
      controller = MozakraController(
        database: db,
        audioService: FocusAudioService(disabled: true),
      );
      await controller.initialize();
    });
    addTearDown(() async {
      await tester.runAsync(() async {
        controller.dispose();
      });
    });
    return controller;
  }

  testWidgets(
    'shows splash screen cleanly then transitions into Arabic RTL tabs on iPhone SE',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 667));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = await createTestController(tester, seedLocaleCode: 'ar');
      await tester.runAsync(() => controller.setLocalePref(AppLocalePref.ar));

      await tester.pumpWidget(
        MozakraApp(controller: controller, showSplash: true),
      );
      await tester.pump();

      expect(find.byType(MozakraSplashOverlay), findsOneWidget);
      expect(find.text('مذاكرة'), findsWidgets);

      // Wait out the 1200ms splash handoff cleanly
      await tester.pump(const Duration(milliseconds: 1250));
      await tester.pumpAndSettle();

      expect(find.byType(MozakraSplashOverlay), findsNothing);
      expect(find.text('ابدأ المراجعة'), findsOneWidget);

      await tester.tap(find.text('البطاقات'));
      await tester.pumpAndSettle();
      expect(find.text('المواد وحزم البطاقات'), findsOneWidget);

      await tester.tap(find.text('التركيز'));
      await tester.pumpAndSettle();
      expect(find.text('مؤقت التركيز'), findsOneWidget);

      await tester.tap(find.text('الجدول'));
      await tester.pumpAndSettle();
      expect(find.text('الجدول والامتحانات'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'completes SM-2 flip and review flow in English LTR on iPhone 16 Pro',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(393, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = await createTestController(tester, seedLocaleCode: 'en');
      await tester.runAsync(() => controller.setLocalePref(AppLocalePref.en));

      await tester.pumpWidget(
        MozakraApp(controller: controller, showSplash: false),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start review'), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.text('Start review'));
      });
      await tester.pumpAndSettle();

      expect(find.text('Tap card to reveal answer'), findsWidgets);
      await tester.tap(
        find.widgetWithText(FilledButton, 'Tap card to reveal answer'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Good'), findsOneWidget);
      await tester.tap(find.text('Good'));
      await tester.pump();
      await tester.runAsync(() async {
        for (var i = 0; i < 40 && controller.reviewedCardsToday == 0; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
      });
      await tester.pumpAndSettle();

      expect(controller.reviewedCardsToday, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'opens Privacy Policy in Settings and deletes all starter data cleanly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 667));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = await createTestController(tester, seedLocaleCode: 'ar');
      await tester.runAsync(() => controller.setLocalePref(AppLocalePref.ar));

      await tester.pumpWidget(
        MozakraApp(controller: controller, showSplash: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(LucideIcons.settings));
      await tester.pumpAndSettle();
      expect(find.text('الإعدادات والخصوصية'), findsOneWidget);

      // Scroll down to Data Management and Privacy Policy
      await tester.scrollUntilVisible(
        find.text('حذف كل البيانات الجاهزة'),
        250,
      );
      await tester.scrollUntilVisible(
        find.text('اطلع على تفاصيل حماية بياناتك والعمل بدون إنترنت'),
        250,
      );
      await tester.pumpAndSettle();

      // Open Privacy Policy screen
      await tester.tap(
        find.text('اطلع على تفاصيل حماية بياناتك والعمل بدون إنترنت'),
      );
      await tester.pumpAndSettle();
      expect(find.text('١. لا نجمع أي بيانات شخصية'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('٥. التحكم في البيانات والحذف'),
        250,
      );
      await tester.pumpAndSettle();
      expect(find.text('٥. التحكم في البيانات والحذف'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Tap Delete Starter Data and confirm dialog
      await tester.scrollUntilVisible(
        find.text('حذف كل البيانات الجاهزة'),
        -250,
      );
      await tester.pumpAndSettle();
      expect(controller.starterItemsCount, greaterThan(0));

      await tester.tap(find.text('حذف كل البيانات الجاهزة'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('تأكيد الحذف'));
      await tester.pump();
      await tester.runAsync(() async {
        for (var i = 0; i < 40 && controller.starterItemsCount > 0; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
      });
      await tester.pumpAndSettle();

      expect(controller.starterItemsCount, 0);
      expect(controller.decks, isEmpty);

      // Re-add starter data directly from Settings button
      await tester.ensureVisible(find.text('إضافة بيانات جاهزة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إضافة بيانات جاهزة'));
      await tester.pump();
      await tester.runAsync(() async {
        for (var i = 0; i < 40 && controller.starterItemsCount == 0; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
      });
      await tester.pumpAndSettle();

      expect(controller.starterItemsCount, greaterThan(0));
      expect(controller.decks.length, 3);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'modal sheets and dialogs survive keyboard inset changes during dismissal',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 667));
      addTearDown(() async {
        tester.view.resetViewInsets();
        await tester.binding.setSurfaceSize(null);
      });

      final controller = await createTestController(tester, seedLocaleCode: 'ar');
      await tester.runAsync(() => controller.setLocalePref(AppLocalePref.ar));

      await tester.pumpWidget(
        MozakraApp(controller: controller, showSplash: false),
      );
      await tester.pumpAndSettle();

      // Jump to Decks tab ('البطاقات')
      await tester.tap(find.text('البطاقات'));
      await tester.pumpAndSettle();

      // Open New Deck sheet and simulate open soft keyboard
      await tester.tap(find.byTooltip('حزمة جديدة'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      await tester.pump();

      final sheetFields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      expect(sheetFields, findsNWidgets(2));
      await tester.enterText(sheetFields.at(0), 'حزمة ملغاة');
      await tester.enterText(sheetFields.at(1), 'ملاحظة');
      await tester.pump();

      // Cancel while IME insets retract frame-by-frame during exit animation
      await tester.tap(find.text('إلغاء'));
      await tester.pump(const Duration(milliseconds: 30));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump(const Duration(milliseconds: 40));
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Open New Deck sheet again and Save while insets animate down
      await tester.tap(find.byTooltip('حزمة جديدة'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      await tester.pump();

      final reopenedFields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      await tester.enterText(reopenedFields.at(0), 'حزمة جديدة محفوظة');
      await tester.tap(find.text('حفظ'));
      await tester.pump(const Duration(milliseconds: 30));
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.runAsync(() async {
        for (var i = 0; i < 40 && controller.decks.length < 4; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
      });
      await tester.pumpAndSettle();

      expect(controller.decks.length, 4);
      expect(
        controller.decks.any((d) => d.title == 'حزمة جديدة محفوظة'),
        isTrue,
      );

      final decksVerticalScroll = find
          .descendant(
            of: find.byType(DecksTab),
            matching: find.byType(ListView),
          )
          .first;
      await tester.dragUntilVisible(
        find.text('حزمة جديدة محفوظة'),
        decksVerticalScroll,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(find.text('حزمة جديدة محفوظة'), findsOneWidget);

      await tester.dragUntilVisible(
        find.text('كل المواد'),
        decksVerticalScroll,
        const Offset(0, 200),
      );
      await tester.pumpAndSettle();

      // Open New Subject dialog and cancel then save cleanly
      final decksChipScroll = find
          .descendant(
            of: find.byType(DecksTab),
            matching: find.byType(ListView),
          )
          .last;
      await tester.dragUntilVisible(
        find.text('+ مادة جديدة'),
        decksChipScroll,
        const Offset(120, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ مادة جديدة'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'مادة مضافة',
      );
      await tester.tap(find.text('حفظ'));
      await tester.pump();
      await tester.runAsync(() async {
        for (var i = 0; i < 40 && controller.subjects.length < 4; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
      });
      await tester.pumpAndSettle();

      expect(controller.subjects.length, 4);
      expect(tester.takeException(), isNull);
    },
  );
}

