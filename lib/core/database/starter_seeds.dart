/// Locale-aware starter study content seeded on first app launch.
class StarterSubjectSeed {
  const StarterSubjectSeed({
    required this.key,
    required this.name,
    required this.colorHex,
  });

  final String key;
  final String name;
  final int colorHex;
}

class StarterDeckSeed {
  const StarterDeckSeed({
    required this.key,
    required this.subjectKey,
    required this.title,
    required this.description,
  });

  final String key;
  final String subjectKey;
  final String title;
  final String description;
}

class StarterCardSeed {
  const StarterCardSeed({
    required this.deckKey,
    required this.front,
    required this.back,
    required this.note,
  });

  final String deckKey;
  final String front;
  final String back;
  final String note;
}

class StarterExamSeed {
  const StarterExamSeed({
    required this.subjectKey,
    required this.title,
    required this.daysAhead,
    required this.hoursAhead,
    required this.roomNotes,
  });

  final String subjectKey;
  final String title;
  final int daysAhead;
  final int hoursAhead;
  final String roomNotes;
}

class StarterClassSeed {
  const StarterClassSeed({
    required this.subjectKey,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    required this.title,
    required this.location,
  });

  final String subjectKey;
  final String title;
  final int weekday;
  final int startMinutes;
  final int endMinutes;
  final String location;
}

class StarterFocusSeed {
  const StarterFocusSeed({
    required this.subjectKey,
    required this.daysAgo,
    required this.minutes,
  });

  final String subjectKey;
  final int daysAgo;
  final int minutes;
}

/// Complete starter dataset tailored strictly to the device language (`ar` vs `en`).
class StarterSeedBundle {
  const StarterSeedBundle({
    required this.subjects,
    required this.decks,
    required this.cards,
    required this.exams,
    required this.classes,
    required this.focusSessions,
  });

  final List<StarterSubjectSeed> subjects;
  final List<StarterDeckSeed> decks;
  final List<StarterCardSeed> cards;
  final List<StarterExamSeed> exams;
  final List<StarterClassSeed> classes;
  final List<StarterFocusSeed> focusSessions;

  static StarterSeedBundle forLocale({required bool isArabic}) {
    return isArabic ? _arabicBundle : _englishBundle;
  }

  static const StarterSeedBundle _arabicBundle = StarterSeedBundle(
    subjects: [
      StarterSubjectSeed(
        key: 'lang',
        name: 'اللغة العربية والبلاغة',
        colorHex: 0xFF9E4F0E,
      ),
      StarterSubjectSeed(
        key: 'phys',
        name: 'الفيزياء',
        colorHex: 0xFF2B5B78,
      ),
      StarterSubjectSeed(
        key: 'bio',
        name: 'الأحياء',
        colorHex: 0xFF2F6F4E,
      ),
    ],
    decks: [
      StarterDeckSeed(
        key: 'lang_deck',
        subjectKey: 'lang',
        title: 'المفردات والبلاغة الأساسية',
        description: 'مفاهيم نحوية وبلاغية شائعة في الاختبارات التحريرية.',
      ),
      StarterDeckSeed(
        key: 'phys_deck',
        subjectKey: 'phys',
        title: 'الميكانيكا والطاقة',
        description: 'القوانين الأساسية والوحدات القياسية في الفيزياء.',
      ),
      StarterDeckSeed(
        key: 'bio_deck',
        subjectKey: 'bio',
        title: 'بيولوجيا الخلية',
        description: 'وظائف العضيات والعمليات الحيوية داخل الخلية.',
      ),
    ],
    cards: [
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'ما المقصود بالتشبيه البليغ؟',
        back: 'تشبيه يُحذف فيه أداة التشبيه ووجه الشبه، ويبقى المشبه والمشبه به فقط.',
        note: 'مثال: العلم نورٌ.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'ما الفرق بين الطباق والمقابلة في علم البديع؟',
        back: 'الطباق جمع بين كلمتين متضادتين، بينما المقابلة جمع بين معنيين أو أكثر ثم ما يقابلهما بالترتيب.',
        note: 'كلاهما يبرز المعنى ويوضحه بالتضاد.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'ما إعراب الاسم الواقع بعد «لولا» غالباً؟',
        back: 'مبتدأ مرفوع خبره محذوف وجوباً تقديره (موجود).',
        note: 'مثال: لولا الاجتهادُ ما تحقق النجاح.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'متى تُنصب علامة جمع المؤنث السالم بالكسرة؟',
        back: 'يُنصب جمع المؤنث السالم بالكسرة نيابة عن الفتحة في كل حالاته.',
        note: 'مثال: كرّم المعلمُ الطالباتِ المتفوقاتِ.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'ما المقصود بالاستعارة المكنية؟',
        back: 'تشبيه حُذف فيه المشبه به وبقي شيء من لوازمه يدل عليه.',
        note: 'مثال: ابتسم الأمل في وجوهنا.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'ما وظيفة التوكيد المعنوي بألفاظ (نفس، عين، كل، جميع)؟',
        back: 'تثبيت المعنى وإزالة الشك عن المتبوع بشرط اتصاله بضمير يعود على المؤكَّد.',
        note: 'مثال: قرأتُ الكتابَ كلَّه.',
      ),
      StarterCardSeed(
        deckKey: 'phys_deck',
        front: 'ما صيغة قانون نيوتن الثاني ووحدة القوة؟',
        back: 'القوة = الكتلة × التسارع (F = m · a)، وتُقاس بالنيوتن (N).',
        note: '١ نيوتن = ١ كجم · م / ث².',
      ),
      StarterCardSeed(
        deckKey: 'phys_deck',
        front: 'ما قانون طاقة الحركة؟',
        back: 'طاقة الحركة = نصف × الكتلة × مربع السرعة (KE = ½ · m · v²).',
        note: 'تُقاس بالجول، ومضاعفة السرعة ترفع طاقة الحركة أربعة أضعاف.',
      ),
      StarterCardSeed(
        deckKey: 'phys_deck',
        front: 'ما نص قانون أوم للتيار الكهربائي؟',
        back: 'فرق الجهد = شدة التيار × المقاومة (V = I · R).',
        note: 'ينطبق على الموصلات الأومية عند ثبات درجة الحرارة.',
      ),
      StarterCardSeed(
        deckKey: 'phys_deck',
        front: 'ما وحدة قياس الشغل الفيزيائي والطاقة؟',
        back: 'الجول (J) ويكافئ نيوتن × متر (N·m).',
        note: 'الشغل = القوة × الإزاحة × جتا الزاوية.',
      ),
      StarterCardSeed(
        deckKey: 'bio_deck',
        front: 'ما الوظيفة الأساسية للميتوكوندريا؟',
        back: 'توليد جزيئات الطاقة (ATP) عبر عملية التنفس الخلوي الهوائي.',
        note: 'تُعرف بمركز إنتاج الطاقة في الخلية حقيقية النواة.',
      ),
      StarterCardSeed(
        deckKey: 'bio_deck',
        front: 'ما المقصود بالخاصية الأسموزية؟',
        back: 'انتقال جزيئات الماء عبر غشاء شبه منفذ من التركيز الأعلى للماء إلى التركيز الأقل.',
        note: 'تُعد نقلاً سلبياً لا يستهلك طاقة.',
      ),
      StarterCardSeed(
        deckKey: 'bio_deck',
        front: 'كيف تتزاوج القواعد النيتروجينية في شريط DNA؟',
        back: 'الأدينين (A) مع الثايمين (T)، والجوانين (G) مع السايتوسين (C).',
        note: 'يرتبط A وT برابطتين هيدروجينيتين، بينما يرتبط G وC بثلاث روابط.',
      ),
    ],
    exams: [
      StarterExamSeed(
        subjectKey: 'phys',
        title: 'اختبار منتصف الفصل · الفيزياء',
        daysAhead: 5,
        hoursAhead: 3,
        roomNotes: 'المدرج الرئيسي — مراجعة الفصول ١ إلى ٣',
      ),
      StarterExamSeed(
        subjectKey: 'lang',
        title: 'تقييم القواعد والبلاغة',
        daysAhead: 11,
        hoursAhead: 1,
        roomNotes: 'قاعة ٢٠٤ — التركيز على البطاقات المستحقة',
      ),
    ],
    classes: [
      StarterClassSeed(
        subjectKey: 'phys',
        weekday: DateTime.sunday,
        startMinutes: 9 * 60,
        endMinutes: 10 * 60 + 30,
        title: 'محاضرة الميكانيكا',
        location: 'مدرج ب',
      ),
      StarterClassSeed(
        subjectKey: 'lang',
        weekday: DateTime.monday,
        startMinutes: 11 * 60,
        endMinutes: 12 * 60 + 15,
        title: 'نصوص وتطبيقات بلاغية',
        location: 'قاعة ١٠٨',
      ),
      StarterClassSeed(
        subjectKey: 'bio',
        weekday: DateTime.wednesday,
        startMinutes: 10 * 60,
        endMinutes: 11 * 60 + 30,
        title: 'مختبر بيولوجيا الخلية',
        location: 'معمل ٣',
      ),
    ],
    focusSessions: [
      StarterFocusSeed(subjectKey: 'lang', daysAgo: 4, minutes: 25),
      StarterFocusSeed(subjectKey: 'phys', daysAgo: 3, minutes: 50),
      StarterFocusSeed(subjectKey: 'bio', daysAgo: 2, minutes: 25),
      StarterFocusSeed(subjectKey: 'lang', daysAgo: 1, minutes: 50),
    ],
  );

  static const StarterSeedBundle _englishBundle = StarterSeedBundle(
    subjects: [
      StarterSubjectSeed(
        key: 'lang',
        name: 'Academic Vocabulary',
        colorHex: 0xFF9E4F0E,
      ),
      StarterSubjectSeed(
        key: 'phys',
        name: 'Physics',
        colorHex: 0xFF2B5B78,
      ),
      StarterSubjectSeed(
        key: 'bio',
        name: 'Biology',
        colorHex: 0xFF2F6F4E,
      ),
    ],
    decks: [
      StarterDeckSeed(
        key: 'lang_deck',
        subjectKey: 'lang',
        title: 'Core Academic Lexicon',
        description: 'High-frequency terms for academic reading and essays.',
      ),
      StarterDeckSeed(
        key: 'phys_deck',
        subjectKey: 'phys',
        title: 'Mechanics & Energy',
        description: 'Fundamental equations and SI units in classical physics.',
      ),
      StarterDeckSeed(
        key: 'bio_deck',
        subjectKey: 'bio',
        title: 'Cell Biology',
        description: 'Key organelles, transport, and molecular foundations.',
      ),
    ],
    cards: [
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'Ephemeral',
        back: 'Lasting for a very short time; transitory.',
        note: 'Ephemeral notes vanish once the review finishes.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'Ubiquitous',
        back: 'Present, appearing, or found everywhere.',
        note: 'Digital flashcards have become ubiquitous on campus.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'Pragmatic',
        back: 'Dealing with things sensibly and realistically.',
        note: 'A pragmatic study plan fits your actual free hours.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'Resilient',
        back: 'Able to recover quickly from difficult conditions.',
        note: 'Spaced repetition builds resilient long-term recall.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'Synthesize',
        back: 'Combine distinct ideas into a coherent whole.',
        note: 'Synthesize lecture notes ahead of exam week.',
      ),
      StarterCardSeed(
        deckKey: 'lang_deck',
        front: 'Eloquent',
        back: 'Fluent, persuasive, and clear in speech or writing.',
        note: 'An eloquent explanation simplifies complex physics.',
      ),
      StarterCardSeed(
        deckKey: 'phys_deck',
        front: "State Newton's Second Law and the SI unit of force.",
        back: 'F = m · a — Force equals mass times acceleration, measured in Newtons (N).',
        note: '1 N = 1 kg·m/s²',
      ),
      StarterCardSeed(
        deckKey: 'phys_deck',
        front: 'What is the formula for Kinetic Energy?',
        back: 'KE = ½ · m · v² (measured in Joules, J).',
        note: 'Doubling velocity increases kinetic energy fourfold.',
      ),
      StarterCardSeed(
        deckKey: 'phys_deck',
        front: "State Ohm's Law for electric circuits.",
        back: 'V = I · R (Voltage = Current × Resistance).',
        note: 'Holds for ohmic conductors at constant temperature.',
      ),
      StarterCardSeed(
        deckKey: 'phys_deck',
        front: 'What is the SI unit of mechanical work and energy?',
        back: 'Joule (J) = Newton · meter (N·m).',
        note: 'W = F · d · cos(θ)',
      ),
      StarterCardSeed(
        deckKey: 'bio_deck',
        front: 'What is the primary role of mitochondria?',
        back: 'Generating cellular ATP through aerobic respiration.',
        note: 'Known as the powerhouse of eukaryotic cells.',
      ),
      StarterCardSeed(
        deckKey: 'bio_deck',
        front: 'Define osmosis in cell biology.',
        back: 'Passive movement of water across a semipermeable membrane toward higher solute concentration.',
        note: 'Requires zero ATP expenditure.',
      ),
      StarterCardSeed(
        deckKey: 'bio_deck',
        front: 'How do nitrogenous bases pair in DNA?',
        back: 'Adenine (A) pairs with Thymine (T); Guanine (G) pairs with Cytosine (C).',
        note: 'A–T uses 2 hydrogen bonds; G–C uses 3.',
      ),
    ],
    exams: [
      StarterExamSeed(
        subjectKey: 'phys',
        title: 'Physics Midterm Exam',
        daysAhead: 5,
        hoursAhead: 3,
        roomNotes: 'Main Hall — Chapters 1 to 3',
      ),
      StarterExamSeed(
        subjectKey: 'lang',
        title: 'Academic Vocabulary Quiz',
        daysAhead: 11,
        hoursAhead: 1,
        roomNotes: 'Room 204 — Focus on due flashcards',
      ),
    ],
    classes: [
      StarterClassSeed(
        subjectKey: 'phys',
        weekday: DateTime.sunday,
        startMinutes: 9 * 60,
        endMinutes: 10 * 60 + 30,
        title: 'Mechanics Lecture',
        location: 'Hall B',
      ),
      StarterClassSeed(
        subjectKey: 'lang',
        weekday: DateTime.monday,
        startMinutes: 11 * 60,
        endMinutes: 12 * 60 + 15,
        title: 'Academic Reading Lab',
        location: 'Room 108',
      ),
      StarterClassSeed(
        subjectKey: 'bio',
        weekday: DateTime.wednesday,
        startMinutes: 10 * 60,
        endMinutes: 11 * 60 + 30,
        title: 'Cell Biology Lab',
        location: 'Lab 3',
      ),
    ],
    focusSessions: [
      StarterFocusSeed(subjectKey: 'lang', daysAgo: 4, minutes: 25),
      StarterFocusSeed(subjectKey: 'phys', daysAgo: 3, minutes: 50),
      StarterFocusSeed(subjectKey: 'bio', daysAgo: 2, minutes: 25),
      StarterFocusSeed(subjectKey: 'lang', daysAgo: 1, minutes: 50),
    ],
  );
}

