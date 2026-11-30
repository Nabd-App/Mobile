# نبض v0.8: الرئيسية، رفق، الإعداد، الإشعارات، الدعم النفسي، الطوارئ، وأدوات الحمل

## شو الجديد
- **الرئيسية:** ترحيب، كرت الأسبوع، الأسابيع، علامات الخطر، اختصارات، موعدي الجاي، نصيحة اليوم.
- **رحلة حملي:** تفاصيل أي أسبوع من 4 لـ 40 (الوزن والطول تقديريين).
- **الخدمات:** رفق، روابط المساعدات الرسمية، علامات الخطر.
- **حسابي:** أسبوع الحمل، الموعد، تسجيل الخروج.
- **رفق:** زر عائم بكل الشاشات، بيفتح رفق المحفوظ جوا التطبيق (`assets/rafq/rafq.html`).

## الخطوات بعد ما تنزلي الملفات
```bash
flutter pub get
flutter run
```

## إعدادات أندرويد (مرة وحدة)
بملف `android/app/src/main/AndroidManifest.xml`، فوق `<application`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
<queries>
  <intent><action android:name="android.speech.RecognitionService"/></intent>
  <intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
  <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
  <intent><action android:name="android.intent.action.SENDTO"/><data android:scheme="sms"/></intent>
</queries>
```

## إعدادات آيفون (مرة وحدة)
بملف `ios/Runner/Info.plist`:
```xml
<key>LSApplicationQueriesSchemes</key>
<array><string>tel</string><string>sms</string><string>https</string></array>
<key>NSMicrophoneUsageDescription</key>
<string>عشان تحكي مع رفق بصوتك</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>عشان رفق يفهم كلامك</string>
```

وبملف `android/app/build.gradle` (أو `build.gradle.kts`) تأكدي إنه `minSdk` على الأقل 21.

## ملاحظات
- لما تحدّثي رفق، انسخي آخر `rafq_ai.html` مكان `assets/rafq/rafq.html`.
- المايك والصوت جوا التطبيق بيشتغلوا من الفلاتر (`speech_to_text` و `flutter_tts`) عبر
  `lib/features/rafq/rafq_voice_bridge.dart`. رفق بيبعت أوامر، والفلاتر بيسمع وبيحكي وبيرجّع النتيجة.
- التعرّف على الكلام بيستخدم محرّك الجوال (Google على أندرويد، Apple على آيفون)، وغالباً بدّه نت.
  على أندرويد بتقدري تنزّلي العربي للاستخدام بدون نت: الإعدادات ← Google ← الصوت ← التعرّف على الكلام بلا اتصال.
- جرّبي على جوال حقيقي، المحاكي غالباً ما فيه مايك.
- مفتاح Gemini هلأ بينحفظ على الجوال للتجربة. بالإطلاق لازم ينتقل للسيرفر (الباك إند).

## v0.6: إعداد ملف الحمل (أول مرة)
إنشاء حساب ← خلّينا نتعرف على رحلتكِ ← (احكي مع رفق **أو** معلومات الحمل ← المراجعة) ← موعد المتابعة ← جاهزين ← الرئيسية.
- بنحفظ **تاريخ أول يوم بآخر دورة**، والأسبوع وموعد الولادة بينحسبوا كل يوم (`lib/core/data/pregnancy_calc.dart`).
- مسار رفق: رفق بيسأل بالمحادثة، وبيأكّد، وبيبعت التاريخ للتطبيق عبر قناة `NabdProfile`.
- تسجيل الدخول بيروح على الإعداد إذا لسا ما خلص، وإلا على الرئيسية.
- التعديل بعدين من: حسابي ← ملف الحمل، أو من الرئيسية ← ملف حملي.

## v0.7: إشعارات أسبوعية (نصيحة وتمرين حسب الأسبوع)
- الإشعارات **محلية**: التطبيق بيجدولها على الجوال مسبقاً، فبتوصل بدون نت وبدون سيرفر.
- بكل أسبوع 3 إشعارات: نصيحة الأسبوع (أول يوم)، تمرين آمن (اليوم الثالث)، أكل أو عناية بالنفس (اليوم السادس).
  وتذكير بموعد المتابعة: مسا اليوم اللي قبله (7 المسا) والصبح بنفس اليوم (8 الصبح).
- المحتوى بملف `lib/core/data/weekly_tips.dart` (نصائح خاصة لأسابيع مهمة + نصائح وتمارين لكل ثلث). **لازم تراجعه قابلة أو طبيبة قبل الإطلاق.**
- الجدولة بـ `lib/core/services/notification_service.dart`: 8 أسابيع لقدّام، وبتنعاد كل ما يفتح التطبيق أو يتغيّر ملف الحمل أو الموعد.
- إذن الإشعارات بينطلب بشاشة "جاهزين نبلّش رحلتكِ"، وكمان لما تشغّل أي نوع من الإعدادات.
- الشاشات: جرس الرئيسية ← الإشعارات (نصايح هالأسبوع واللي قبله)، و حسابي ← الإشعارات ← الإعدادات (تشغيل/إطفاء كل نوع، ووقت الوصول).

### إعدادات أندرويد للإشعارات (مرة وحدة)
1. بـ `android/app/build.gradle`:
```gradle
android {
    compileSdk 34   // أو أعلى
    compileOptions {
        coreLibraryDesugaringEnabled true
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
}
dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'
}
```
(إذا الملف `build.gradle.kts`: `isCoreLibraryDesugaringEnabled = true` و `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")`)

2. بـ `AndroidManifest.xml` فوق `<application`:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```
وجوا `<application>`:
```xml
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
  <intent-filter>
    <action android:name="android.intent.action.BOOT_COMPLETED"/>
    <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
    <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
    <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
  </intent-filter>
</receiver>
```
(الـ Boot receiver عشان الإشعارات ترجع لو الجوال انطفى وفتح.)

### آيفون
ما في إشي زيادة بـ Info.plist. بس بـ `ios/Runner/AppDelegate.swift` زيدي جوا `didFinishLaunchingWithOptions` قبل `GeneratedPluginRegistrant`:
```swift
if #available(iOS 10.0, *) {
  UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
}
```

### تجربة سريعة
- غيّري "وقت وصول النصايح" لساعة قريبة، أو عدّلي ملف الحمل لأسبوع جديد، والإشعار بيوصل بأول يوم من الأسبوع.
- على أندرويد، بعض الجوالات (شاومي، هواوي…) بتوقف الإشعارات لتوفير البطارية: الإعدادات ← التطبيقات ← نبض ← البطارية ← بلا قيود.

## v0.8: الدعم النفسي، الطوارئ بهز الجوال، وأدوات الحمل
**جديد بناءً على اللي طلبوه الحوامل:**
- **"وينك؟ طمنينا عليكِ":** إذا ما فتحت التطبيق 3 أيام، بيوصلها إشعار. لما تضغط عليه، بيفتح رفق وبيسألها "كيفك اليوم؟". كل ما تفتح التطبيق بيتأجّل من جديد.
- **الدعم النفسي برفق:** تمرين تهدئة للخوف (5-4-3-2-1)، وفحص مزاج سريع (4 أسئلة PHQ-2 و GAD-2، مش تشخيص).
  إذا النتيجة عالية بيقترح حجز أخصائية أو خط دعم. أي كلام عن إيذاء النفس بيعطي **دايماً** رد ثابت فيه 101 وأرقام الدعم (حتى لو الذكاء شغّال).
- **شاشة الدعم النفسي:** احكي مع رفق، احجزي أخصائية نفسية، أو اتصلي بخط دعم.
- **الحجوزات:** طبيبة، قابلة، أو أخصائية نفسية (`lib/features/tools/booking_screen.dart`).
  ⚠️ هلأ الطلب بينحفظ على الجوال بس (`bookingBackendReady = false`). دانا أبو العيش بتربطه بالسيرفر بمكان `TODO(backend)`.
- **الطوارئ:** هز الجوال 3 مرات قوية ← شاشة طوارئ فيها: اتصال بالإسعاف 101، ورسالة لشخص الطوارئ، واتصال فيه.
  ما بنتصل لحالنا عشان الهزة الغلط ما تعمل اتصال غلط بالإسعاف. بتشتغل والتطبيق مفتوح بس، وبتنطفي من حسابي.
- **شخص للطوارئ:** من حسابي، أو من شاشة الطوارئ.
- **تمارين الحمل:** 9 تمارين حسب الثلث، مع خطوات، وزر "احكيلي وعدّي معي" بالصوت.
- **مؤقّت الطلق** و**شنطة الولادة**. (شلنا عدّاد حركة البيبي عشان ما يخوّف الحوامل.)
- **الرئيسية:** الاختصارات صاروا 8، واللي بالآخر بيتغيّروا حسب الأسبوع (مؤقّت الطلق من 37).

### ⚠️ قبل الإطلاق
- اتصلوا بالأرقام وتأكدوا إنها شغالة وبتستقبل من غزة: برنامج غزة للصحة النفسية 1800 222 333، وسوا 164.
  الأرقام بمكانين: `lib/core/data/support_data.dart` و `HELP` جوا رفق.
- قابلة أو أخصائية علاج طبيعي تراجع التمارين (`lib/core/data/exercises.dart`)، وأخصائية نفسية تراجع ردود رفق النفسية.

### رسومات التمارين (دانا حمادة)
حطيها بـ `assets/exercises/` بهالأسماء (PNG مربعة، خلفية شفافة): `kegel` `breathing` `walk` `shoulders` `cat_cow` `pelvic_tilt` `side_leg` `squat` `labor_breath`.
لحد ما تجهز، بيطلع أيقونة مكانها.

### الصوت بالتمارين بدون نت
بيستخدم صوت الجوال. على أندرويد نزّلي صوت العربي: الإعدادات ← تحويل النص إلى كلام ← محرك Google ← تثبيت بيانات الصوت ← العربية.

### نصيحة للحوامل (بتنحط بالتوعية)
أغلب الجوالات فيها طوارئ من زر التشغيل: على أندرويد اضغطي زر التشغيل 5 مرات بسرعة (Emergency SOS)، وعلى آيفون اضغطي زر الجنب مع زر الصوت. هاد بيشتغل حتى والجوال مقفول.


## الخط
- **التطبيق:** ملفات Tajawal صارت جوا التطبيق بـ `assets/google_fonts/`. باكج `google_fonts` بيستخدمهم تلقائياً بدل ما ينزّلهم من النت، فالخط بيطلع صح من أول مرة حتى بدون نت.
- **رفق:** الخط مضمّن جوا `rafq.html` نفسه، كمان بدون نت.
- الخط مرخّص بـ SIL Open Font License (`OFL.txt`)، يعني مسموح نضمّنه بالتطبيق.

## الحجوزات (v0.10)
**الواجهات** (`lib/features/booking/` و `lib/features/tools/booking_screen.dart`):
1. احجزي جلسة: مع مين (طبيبة، قابلة، أخصائية نفسية)، وكيف بدك تختاري (أول أخصائية متاحة، أو اختاري بنفسك).
2. أول أخصائية متاحة: نوع الجلسة، اليوم، الفترة (صبح، ظهر، مسا)، الرقم، ملاحظة.
3. قائمة الأخصائيات: بحث، ومنطقة، ونوع الجلسة.
4. صفحة الأخصائية: نبذة، المكان، أنواع الجلسات، زر احجزي موعد.
5. اختيار الموعد: الأيام، والمواعيد الفاضية، الرقم، ملاحظة.
6. تأكيد الحجز.
7. تمّ الحجز.
8. حجوزاتي: الجاية والسابقة (من حسابي، أو من زر حجوزاتي فوق باحجزي جلسة).
9. تفاصيل الحجز: الحالة، تغيير الموعد، إلغاء (مع السبب)، اتصال بالعيادة.

**هلأ تجريبي** (`LocalBookingService`): 7 أسماء "نموذج"، والحجز بينحفظ على الجوال، وبعد 8 ثواني بيصير "مؤكد" لحاله عشان العرض.
لما يتأكد حجز بموعد محدد، بيصير هو "موعدي الجاي"، وبيوصل تذكير مسا اليوم اللي قبله والصبح.

### ⚠️ لدانا أبو العيش (الباك إند)
اعملي كلاس جديد `ApiBookingService extends BookingService` بنفس الدوال، وغيّري سطر واحد بـ `booking_service.dart`:
`static BookingService instance = ApiBookingService();`

| الدالة | شو بترجّع |
|---|---|
| `doctors(specialty, area, type, query)` | قائمة `Doctor` |
| `doctor(id)` | `Doctor` أو null |
| `freeSlots(doctorId, day)` | المواعيد الفاضية بهاليوم |
| `create(...)` | `Booking` جديد بحالة `pending` (وارفضي إذا الموعد انحجز) |
| `myBookings()` | حجوزات الحامل |
| `cancel(id, reason)` | بتلغي |
| `reschedule(id, at / preferredDay+preferredPart)` | بترجّع الحجز `pending` |
| `savedPhone()` | آخر رقم استخدمته |

- الحقول بالزبط بـ `lib/core/data/booking_models.dart` (`toJson` / `fromJson`).
- `isSample` خليها `false`، فبيختفي تنبيه "نسخة تجريبية".
- لما العيادة تأكد أو تلغي، ابعتي إشعار (FCM) ونادي `notifyListeners()` عشان الشاشات تتحدّث.
- حجوزات `psych` ما بيشوفها إلا الأخصائية نفسها.

## الحساب (v0.11)
- **حسابي** صار مقسّم: حملي، الأمان، التطبيق. وبتضغطي على الاسم فوق عشان تعدّليه.
- **تعديل الحساب:** الاسم والرقم. الإيميل بيبيّن بس، ما بيتعدّل.
- **الخصوصية:** ملخص شو بنحفظ ووين. ⚠️ لازم نكتب سياسة خصوصية كاملة على رابط قبل النشر، جوجل بلاي بيطلبها.
- **عن نبض والمساعدة:** نبذة، وأسئلة بتتكرر، وفريق نبض، ورقم النسخة.
- **حذف الحساب:** بيوضح شو رح ينحذف، ولازم تأكّد بخانة "فهمت". بيمسح كل إشي عن الجوال (كمان محادثات رفق).
  TODO(backend): لازم ينحذف الحساب وحجوزاته من السيرفر كمان. جوجل بلاي بيطلب كمان رابط ويب لطلب حذف الحساب.
- **الجلسة صارت تنحفظ:** إذا دخلتي مرة، التطبيق بيفتح على الرئيسية مباشرة، وما بيرجع على صفحة الدخول.
- **صفحة الأخصائية:** زدنا أيام وساعات الدوام، وزر "الاتجاهات" اللي بيفتح الخريطة. للعيادات النموذج بيطلع تنبيه بدل الخريطة.

## v0.12: التوعية، أماكن الرعاية، وحالة "ما في نت"
- **التوعية الصحية** (الخدمات): سرطان الثدي (شاشة كاملة)، ووصفات من طرد المساعدات (شاشة كاملة)، وصحة الجنين (رفق)، وعلامات الخطر، والصحة النفسية.
- **أماكن الرعاية القريبة** رجعت (من الخدمات، ومن شاشة الطوارئ). البيانات نموذج عن طريق `CareService`.
- **"ما في نت"**: قائمة الأخصائيات، والمواعيد، وحجوزاتي، وأماكن الرعاية بيطلع فيهم "ما في نت هلأ" مع زر "جربي كمان مرة" بدل ما يعلقوا.
- **مهام الباك إند** مكتوبة كاملة بمستند "مهام الباك إند لتطبيق نبض".
