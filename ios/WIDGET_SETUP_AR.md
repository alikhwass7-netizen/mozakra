# دليل التجهيز النهائي لـ App Store (Mac / Xcode) — تطبيق «مذاكرة»

تم تجهيز المشروع مسبقاً على معرّف الحزمة `com.mozakraone` ولأجهزة **iPhone فقط** (`TARGETED_DEVICE_FAMILY = "1"`) بدون أي أذونات خصوصية عند التشغيل.

## 1. تفعيل iOS Home Screen Widget (`MozakraWidget`) في Xcode
الكود جاهز بالكامل داخل `ios/MozakraWidget/` وجسر المزامنة جاهز في `ios/Runner/AppDelegate.swift`.
عند فتح `ios/Runner.xcworkspace` في Xcode على macOS:
1. من القائمة: **File → New → Target → Widget Extension**
   - Product Name: `MozakraWidget`
   - Bundle Identifier: `com.mozakraone.MozakraWidget`
   - ألغِ تحديد `Include Live Activity` و`Include Configuration App Intent` (نستخدم StaticConfiguration بدون أذونات أو intents معقدة).
2. استبدل الملف الافتراضي `MozakraWidget.swift` بالملف الجاهز `ios/MozakraWidget/MozakraWidget.swift` (أو ادمجه في Target `MozakraWidget`) وأضف `ios/MozakraWidget/PrivacyInfo.xcprivacy` إلى Target `MozakraWidget` (Resources)، وتأكد أن Deployment Target للـ Widget متوافق (15.0+).
3. لكلٍ من **Runner** و**MozakraWidget**:
   - تأكد أن Entitlements مضبوطة (`Runner/Runner.entitlements` مربوطة تلقائياً في مشروع `Runner`، وللـ Widget استخدم `MozakraWidget/MozakraWidget.entitlements`).
   - ادخل على **Signing & Capabilities** → اضغط **+ Capability** → أضف **App Groups**.
   - فعّل المجموعة: `group.com.mozakraone`.
   - تأكد من اختيار فريق التوقيع (**Team**) في حساب Apple Developer الجديد.

## 2. بيانات App Store Connect المقترحة للقبول السريع
- **Category:** Education
- **App Privacy (Nutrition Label):** `Data Not Collected` (كل البيانات مخزنة محلياً في SQLite فقط).
- **Encryption:** مضبوط مسبقاً في `Info.plist` عبر `ITSAppUsesNonExemptEncryption = NO`.
- **Supported Devices:** iPhone Only (`1`).
- **Demo / Review Notes للمراجع:**
  > "Mozakra is a 100% offline study companion featuring SM-2 spaced-repetition flashcards, a Pomodoro focus timer with built-in ambient audio, exam countdowns, and JSON/CSV deck import/export. No account, login, internet connection, or device permissions are required."

