import 'package:flutter/material.dart';

/// Supported interface localization modes.
enum AppLocalePref { system, ar, en }

/// Clean bilingual string table (Arabic RTL + English LTR) with zero hype words or exclamation clutter.
class AppStrings {
  const AppStrings(this.isArabic);

  final bool isArabic;

  static AppStrings of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return AppStrings(code == 'ar');
  }

  String get appName => isArabic ? 'مذاكرة' : 'Mozakra';
  String get appTagline => isArabic
      ? 'مراجعة ذكية أوفلاين بالبطاقات والتركيز'
      : 'Offline flashcards, focus timer & exam planner';

  // Navigation
  String get navToday => isArabic ? 'اليوم' : 'Today';
  String get navDecks => isArabic ? 'البطاقات' : 'Decks';
  String get navFocus => isArabic ? 'التركيز' : 'Focus';
  String get navSchedule => isArabic ? 'الجدول' : 'Schedule';

  // Today / Home
  String get dueTodayTitle => isArabic ? 'مستحق للمراجعة اليوم' : 'Due for review';
  String get startReview => isArabic ? 'ابدأ المراجعة' : 'Start review';
  String get allCaughtUp => isArabic ? 'لا توجد بطاقات مستحقة الآن' : 'All cards caught up';
  String get focusTodayLabel => isArabic ? 'تركيز اليوم' : 'Focus today';
  String get reviewedTodayLabel => isArabic ? 'بطاقات اليوم' : 'Reviewed today';
  String get streakLabel => isArabic ? 'سلسلة الأيام' : 'Day streak';
  String get weeklyActivityTitle => isArabic ? 'ساعات المذاكرة هذا الأسبوع' : 'Weekly study activity';
  String get minutesUnit => isArabic ? 'د' : 'm';
  String get cardsUnit => isArabic ? 'بطاقة' : 'cards';
  String get daysUnit => isArabic ? 'يوم' : 'd';
  String get nextExamTitle => isArabic ? 'الامتحان القادم' : 'Next exam';
  String get noUpcomingExams => isArabic ? 'لا توجد امتحانات مجدولة' : 'No upcoming exams';
  String get addExamAction => isArabic ? 'إضافة امتحان' : 'Add exam';
  String get widgetPreviewTitle => isArabic ? 'معاينة ويدجت الشاشة الرئيسية' : 'Home widget snapshot';
  String get widgetSyncedNote => isArabic
      ? 'يتحدّث تلقائياً للعرض في ويدجت iOS'
      : 'Synced locally for iOS Home Widget';

  // Decks & Flashcards
  String get subjectsAndDecks => isArabic ? 'المواد وحزم البطاقات' : 'Subjects & Decks';
  String get search => isArabic ? 'بحث' : 'Search';
  String get newDeck => isArabic ? 'حزمة جديدة' : 'New deck';
  String get newSubject => isArabic ? 'مادة جديدة' : 'New subject';
  String get newCard => isArabic ? 'بطاقة جديدة' : 'Add card';
  String get importDeck => isArabic ? 'استيراد JSON / CSV' : 'Import JSON / CSV';
  String get exportJson => isArabic ? 'تصدير JSON' : 'Export JSON';
  String get exportCsv => isArabic ? 'تصدير CSV' : 'Export CSV';
  String get allSubjects => isArabic ? 'كل المواد' : 'All subjects';
  String get dueLabel => isArabic ? 'مستحقة' : 'due';
  String get totalLabel => isArabic ? 'إجمالي' : 'total';
  String get studyDeck => isArabic ? 'مراجعة الحزمة' : 'Study deck';
  String get reviewAllDue => isArabic ? 'مراجعة كل المستحق' : 'Review all due';
  String get noDecksYet => isArabic ? 'لا توجد حزم بعد' : 'No decks yet';
  String get noCardsYet => isArabic ? 'هذه الحزمة فارغة' : 'This deck has no cards';
  String get delete => isArabic ? 'حذف' : 'Delete';
  String get edit => isArabic ? 'تعديل' : 'Edit';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get frontLabel => isArabic ? 'السؤال أو المصطلح (الوجه الأمامي)' : 'Prompt / Front';
  String get backLabel => isArabic ? 'الإجابة أو الترجمة (الوجه الخلفي)' : 'Answer / Back';
  String get noteLabel => isArabic ? 'ملاحظة أو مثال (اختياري)' : 'Note or example (optional)';
  String get deckTitleLabel => isArabic ? 'اسم الحزمة' : 'Deck title';
  String get subjectLabel => isArabic ? 'المادة' : 'Subject';
  String get subjectNameLabel => isArabic ? 'اسم المادة' : 'Subject name';

  // Review session (SM-2)
  String get tapToFlip => isArabic ? 'اضغط لقلب البطاقة' : 'Tap card to reveal answer';
  String get questionSide => isArabic ? 'السؤال' : 'Question';
  String get answerSide => isArabic ? 'الإجابة' : 'Answer';
  String get rateAgain => isArabic ? 'أعد' : 'Again';
  String get rateHard => isArabic ? 'صعب' : 'Hard';
  String get rateGood => isArabic ? 'جيد' : 'Good';
  String get rateEasy => isArabic ? 'سهل' : 'Easy';
  String get sessionComplete => isArabic ? 'اكتملت جلسة المراجعة' : 'Review session complete';
  String get sessionCompleteSub => isArabic
      ? 'تم تحديث مواعيد التكرار المتباعد حسب خوارزمية SM-2'
      : 'Next review intervals updated via SM-2';
  String get backToDecks => isArabic ? 'العودة للحزم' : 'Done';

  // Pomodoro & Audio
  String get focusTimerTitle => isArabic ? 'مؤقت التركيز' : 'Focus timer';
  String get phaseFocus => isArabic ? 'تركيز' : 'Focus';
  String get phaseShortBreak => isArabic ? 'استراحة قصيرة' : 'Short break';
  String get phaseLongBreak => isArabic ? 'استراحة طويلة' : 'Long break';
  String get start => isArabic ? 'ابدأ' : 'Start';
  String get pause => isArabic ? 'إيقاف مؤقت' : 'Pause';
  String get reset => isArabic ? 'إعادة ضبط' : 'Reset';
  String get completeSessionNow => isArabic ? 'إنهاء وحفظ' : 'Finish & log';
  String get linkedSubject => isArabic ? 'ربط الجلسة بمادة' : 'Linked subject';
  String get generalStudy => isArabic ? 'مذاكرة عامة' : 'General study';
  String get ambientSounds => isArabic ? 'أصوات تركيز محلية' : 'Local ambient audio';
  String get soundOff => isArabic ? 'بدون صوت' : 'Muted';
  String get soundRain => isArabic ? 'مطر هادئ' : 'Soft rain';
  String get soundWhite => isArabic ? 'ضوضاء بيضاء' : 'White noise';
  String get soundBrown => isArabic ? 'ضوضاء دافئة' : 'Brown noise';
  String get volumeLabel => isArabic ? 'مستوى الصوت' : 'Volume';
  String get recentSessions => isArabic ? 'آخر جلسات التركيز' : 'Recent focus sessions';
  String get noSessionsYet => isArabic ? 'لم تُسجّل جلسات تركيز بعد' : 'No focus sessions recorded yet';

  // Schedule & Exams
  String get scheduleTitle => isArabic ? 'الجدول والامتحانات' : 'Schedule & Exams';
  String get examsTab => isArabic ? 'الامتحانات' : 'Exams';
  String get classesTab => isArabic ? 'جدول الحصص' : 'Classes';
  String get examTitleField => isArabic ? 'اسم الامتحان' : 'Exam title';
  String get roomNotesField => isArabic ? 'القاعة أو ملاحظات' : 'Room or notes';
  String get examDateField => isArabic ? 'تاريخ ووقت الامتحان' : 'Exam date & time';
  String get completedLabel => isArabic ? 'مكتمل' : 'Completed';
  String get addClassSlot => isArabic ? 'إضافة حصة' : 'Add class';
  String get dayOfWeekLabel => isArabic ? 'اليوم' : 'Day';
  String get startTimeLabel => isArabic ? 'من' : 'Start';
  String get endTimeLabel => isArabic ? 'إلى' : 'End';
  String get classTitleField => isArabic ? 'عنوان المحاضرة / الحصة' : 'Class title';
  String get noClassesToday => isArabic ? 'لا توجد حصص مسجلة' : 'No classes scheduled';

  // Import / Export
  String get importPreviewTitle => isArabic ? 'معاينة الاستيراد' : 'Import preview';
  String get importConfirm => isArabic ? 'استيراد الحزمة' : 'Import deck';
  String get importInvalid => isArabic
      ? 'تعذر قراءة ملف JSON أو CSV صالح'
      : 'Could not parse a valid JSON or CSV deck';
  String get exportSuccess => isArabic ? 'تم تجهيز ملف الحزمة للمشاركة' : 'Deck file ready to share';

  // Settings & Privacy
  String get settingsTitle => isArabic ? 'الإعدادات والخصوصية' : 'Settings & Privacy';
  String get languageLabel => isArabic ? 'لغة الواجهة' : 'Language';
  String get langSystem => isArabic ? 'تلقائي (حسب الجهاز)' : 'System default';
  String get langArabic => isArabic ? 'العربية' : 'Arabic';
  String get langEnglish => isArabic ? 'الإنجليزية' : 'English';
  String get themeLabel => isArabic ? 'المظهر' : 'Appearance';
  String get themeSystem => isArabic ? 'تلقائي' : 'System';
  String get themeLight => isArabic ? 'ورقي فاتح' : 'Warm Light';
  String get themeDark => isArabic ? 'ليلي دافئ' : 'Warm Dark';
  String get pomodoroDurationsLabel => isArabic ? 'مدد البومودورو (دقيقة)' : 'Pomodoro durations (min)';
  String get privacyTitle => isArabic ? 'الخصوصية والعمل أوفلاين' : 'Offline Privacy Guarantee';
  String get privacyBody => isArabic
      ? 'يعمل تطبيق مذاكرة بالكامل دون اتصال بالإنترنت. جميع بطاقاتك وجلساتك وجدول امتحاناتك محفوظة محلياً على جهازك فقط. لا يتم جمع أي بيانات أو تتبع أو مشاركتها مع أي طرف ثالث، ولا يطلب التطبيق أي أذونات غير ضرورية.'
      : 'Mozakra works 100% offline. All flashcards, study logs, and schedules remain strictly in local storage on your device. Zero analytics, zero tracking, zero accounts, and zero unnecessary permissions.';
  String get privacyPolicyNavTitle => isArabic ? 'سياسة الخصوصية' : 'Privacy Policy';
  String get privacyPolicyNavSubtitle => isArabic
      ? 'اطلع على تفاصيل حماية بياناتك والعمل بدون إنترنت'
      : 'Read how your study data stays strictly on your device';
  String get privacyPolicyScreenTitle => isArabic ? 'سياسة الخصوصية' : 'Privacy Policy';
  String get privacyPolicyUpdated => isArabic
      ? 'آخر تحديث: نوفمبر ٢٠٢٦ • حزمة com.mozakraone'
      : 'Last updated: November 2026 • Bundle com.mozakraone';
  String get privacySummaryBadge => isArabic
      ? 'لا يتم جمع أي بيانات • أوفلاين بالكامل'
      : 'Data Not Collected • 100% Offline';

  List<({String title, String body})> get privacySections => isArabic
      ? const [
          (
            title: '١. لا نجمع أي بيانات شخصية',
            body:
                'تطبيق «مذاكرة» لا يحتوي على خوادم خارجية ولا حسابات مستخدمين ولا أدوات تحليل أو إعلانات أو تتبع. كل ما تنشئه داخل التطبيق يبقى ملكك وعلى جهازك فقط.',
          ),
          (
            title: '٢. التخزين المحلي في قاعدة البيانات',
            body:
                'جميع المواد، حزم البطاقات، سجل مراجعات خوارزمية SM-2، جلسات مؤقت التركيز، وجدول الحصص والامتحانات تُخزَّن محلياً في قاعدة بيانات SQLite داخل مساحة التطبيق الآمنة.',
          ),
          (
            title: '٣. عدم طلب أذونات حساسة',
            body:
                'لا يطلب التطبيق أذونات الكاميرا أو الميكروفون أو الموقع الجغرافي أو الصور أو جهات الاتصال أو التقويم أو معرّف الإعلانات (IDFA).',
          ),
          (
            title: '٤. الملفات والأصوات المدمجة',
            body:
                'أصوات التركيز الهادئة (المطر والضوضاء البيضاء والدافئة) مدمجة محلياً داخل التطبيق ولا تتطلب اتصالاً بالشبكة. عند استيراد أو تصدير حزمة JSON أو CSV، يتم الوصول فقط للملف الذي تختاره بنفسك عبر منتقي ملفات النظام أو نافذة المشاركة.',
          ),
          (
            title: '٥. ويدجت الشاشة الرئيسية على iOS',
            body:
                'تتم مشاركة ملخص البطاقة المستحقة والامتحان القادم محلياً بين التطبيق والويدجت عبر حاوية App Group المحلية (group.com.mozakraone) دون إرسال أي معلومات عبر الإنترنت.',
          ),
          (
            title: '٦. التحكم في البيانات والحذف',
            body:
                'يمكنك في أي وقت حذف جميع البيانات الجاهزة الافتراضية أو مسح كل بيانات التطبيق نهائياً من شاشة الإعدادات، كما يؤدي حذف التطبيق من الجهاز إلى إزالة قاعدة البيانات المحلية بالكامل.',
          ),
        ]
      : const [
          (
            title: '1. Zero Data Collection',
            body:
                'Mozakra runs without external servers, user accounts, analytics SDKs, advertising networks, or cross-app tracking. Nothing leaves your device.',
          ),
          (
            title: '2. On-Device Local Storage',
            body:
                'All subjects, flashcard decks, SM-2 review history, Pomodoro focus logs, and exam schedules are stored strictly inside a local SQLite database within your app sandbox.',
          ),
          (
            title: '3. Minimal System Permissions',
            body:
                'Mozakra does not request access to your camera, microphone, location, photo library, contacts, calendars, or advertising identifier (IDFA).',
          ),
          (
            title: '4. Local Audio & User-Selected Files',
            body:
                'All ambient focus audio tracks are bundled locally inside the app. When importing or exporting JSON/CSV study decks, Mozakra only reads or shares the specific file you explicitly choose through the system picker or share sheet.',
          ),
          (
            title: '5. iOS Home Screen Widget',
            body:
                'Due card counts and the next exam countdown are synced strictly on-device with the iOS WidgetKit extension via the local App Group container (group.com.mozakraone).',
          ),
          (
            title: '6. Data Control & Deletion',
            body:
                'You can delete all preloaded starter examples or clear your entire local database at any time from Settings. Uninstalling the app permanently removes all stored records.',
          ),
        ];

  // Data Management
  String get dataManagementLabel => isArabic ? 'إدارة البيانات' : 'Data Management';
  String get addStarterTitle =>
      isArabic ? 'إضافة بيانات جاهزة' : 'Add starter examples';
  String addStarterSubtitle(bool hasStarter) => isArabic
      ? (hasStarter
          ? 'إعادة تحميل الأمثلة الجاهزة بلغة التطبيق الحالية دون المساس ببياناتك'
          : 'إضافة ٣ مواد و١٣ بطاقة وامتحانات تجريبية للبدء والمراجعة فوراً')
      : (hasStarter
          ? 'Reload starter subjects & flashcards in the current language without touching yours'
          : 'Load 3 starter subjects, 13 flashcards, and sample exams right away');
  String get addStarterConfirmBody => isArabic
      ? 'سيتم تحديث الأمثلة الجاهزة وإعادتها إلى وضع البداية باللغة الحالية مع الإبقاء التام على كل المواد والبطاقات التي أضفتها بنفسك.'
      : 'Existing starter examples will be refreshed in the current language while keeping every subject, deck, and card you created untouched.';
  String get addStarterConfirmAction =>
      isArabic ? 'إضافة الآن' : 'Add examples';
  String get addStarterDone =>
      isArabic ? 'تمت إضافة البيانات الجاهزة بنجاح' : 'Starter examples added';
  String get deleteStarterTitle =>
      isArabic ? 'حذف كل البيانات الجاهزة' : 'Delete starter examples';
  String deleteStarterSubtitle(int count) => isArabic
      ? (count > 0
          ? 'حذف المواد والبطاقات والامتحانات الافتراضية الجاهزة مع إبقاء ما أضفته بنفسك ($count عنصر)'
          : 'تم حذف جميع البيانات الجاهزة بالفعل')
      : (count > 0
          ? 'Remove preloaded sample subjects, decks, cards, and exams while keeping your own ($count items)'
          : 'All starter sample data has been removed');
  String get deleteStarterConfirmBody => isArabic
      ? 'سيتم حذف جميع المواد والحزم والبطاقات والامتحانات والحصص وجلسات التركيز الجاهزة الافتراضية. لن تتأثر أي مواد أو حزم أنشأتها أو استوردتها بنفسك.'
      : 'All preloaded starter subjects, decks, cards, exams, classes, and sample focus sessions will be permanently deleted. Your own created or imported subjects remain untouched.';
  String get deleteStarterDone =>
      isArabic ? 'تم حذف جميع البيانات الجاهزة' : 'Starter examples deleted';
  String get deleteAllDataTitle =>
      isArabic ? 'مسح جميع بيانات التطبيق' : 'Clear all study data';
  String get deleteAllDataSubtitle => isArabic
      ? 'حذف كافة المواد والبطاقات والجلسات والامتحانات والبدء من الصفر'
      : 'Remove every subject, deck, session, and exam to start fresh';
  String get deleteAllDataConfirmBody => isArabic
      ? 'تحذير: سيتم مسح كل البيانات الدراسية بالكامل بما في ذلك البطاقات والامتحانات وساعات التركيز التي أضفتها بنفسك. لا يمكن التراجع عن هذه الخطوة.'
      : 'Warning: This permanently erases all study records including cards, exams, and focus logs you created. This cannot be undone.';
  String get deleteAllDataDone =>
      isArabic ? 'تم مسح جميع بيانات التطبيق' : 'All study data cleared';
  String get confirmDeleteAction => isArabic ? 'تأكيد الحذف' : 'Delete';

  String get splashOfflineNote =>
      isArabic ? 'أوفلاين بالكامل • بدون إعلانات أو تتبع' : '100% Offline • Zero Tracking';
  String get retry => isArabic ? 'إعادة المحاولة' : 'Retry';

  String weekdayName(int isoWeekday) {
    // 1 = Monday ... 7 = Sunday; in Arab student weeks Saturday/Sunday start naturally
    const ar = {
      6: 'السبت',
      7: 'الأحد',
      1: 'الإثنين',
      2: 'الثلاثاء',
      3: 'الأربعاء',
      4: 'الخميس',
      5: 'الجمعة',
    };
    const en = {
      6: 'Saturday',
      7: 'Sunday',
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
    };
    return (isArabic ? ar[isoWeekday] : en[isoWeekday]) ?? '';
  }

  String shortWeekday(int isoWeekday) {
    const ar = {
      1: 'إث',
      2: 'ث',
      3: 'أر',
      4: 'خ',
      5: 'ج',
      6: 'س',
      7: 'ح',
    };
    const en = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };
    return (isArabic ? ar[isoWeekday] : en[isoWeekday]) ?? '';
  }
}

