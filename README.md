# Hotmic — Flutter (iPhone + Android بكود واحد)

تطبيق: ترددات (Frequencies) ← سيرفرات ← قنوات PTT وغرف صوتية، بتصميم Bento،
مع خزانة (أفاتارز + سكنات + تيشيرتات منها علم مصر كامل + خلفيات + سكنات ميكروفون).

## المكونات
- **Flutter** — الواجهة
- **Supabase** — تسجيل الدخول، البروفايل، جهات الاتصال، الحظر، البلاغات
- **LiveKit** — الصوت اللحظي (https://livekit.io، فيه خطة مجانية)

## التشغيل
1. **الداتا بيز**: Supabase > SQL Editor، شغّل `supabase/schema.sql` وبعده `supabase/wardrobe.sql`.
2. **LiveKit**: اعمل مشروع وخد `URL` و`API Key` و`API Secret`.
3. **الـ Edge Function**:
   ```
   npm i -g supabase
   supabase login && supabase link --project-ref YOUR_REF
   supabase secrets set LIVEKIT_URL=wss://xxx.livekit.cloud LIVEKIT_API_KEY=xxx LIVEKIT_API_SECRET=xxx
   supabase functions deploy livekit-token
   ```
4. **التطبيق**:
   - حط `supabaseUrl` و`supabaseAnonKey` في `lib/config.dart`
   - جوه المجلد: `flutter create .` (بيولّد android/ios من غير ما يمس lib) ثم `flutter pub get`
5. **صلاحيات المايك**:
   - Android: في `android/app/src/main/AndroidManifest.xml` أضف
     `RECORD_AUDIO` و`INTERNET` و`MODIFY_AUDIO_SETTINGS` و`BLUETOOTH_CONNECT`،
     وخلّي `minSdkVersion 21` على الأقل في `android/app/build.gradle`.
   - iOS: في `ios/Runner/Info.plist` أضف `NSMicrophoneUsageDescription`،
     وفي `UIBackgroundModes` أضف `audio`، واجعل iOS 13 على الأقل.
6. `flutter run` على جهازين عشان تجرّب الصوت.

## هيكل الكود (lib/)
- `main.dart` — الدخول + الثيم (فاتح/داكن)
- `theme.dart` — ألوان Bento
- `state/app_state.dart` — التردد المختار، السيرفرات المنضم لها والمفضلة، الخزانة، الإعدادات (بتتحفظ على الموبايل)
- `services/repo.dart` — Supabase | `services/voice.dart` — جلسة LiveKit (PTT وغرف)
- `data/sample.dart` — بيانات تجريبية للترددات والسيرفرات والقنوات والغرف
- `ui/avatar.dart` — الوحوش والتيشيرتات والخلفيات (مرسومة بالكود) | `ui/widgets.dart` — الميكروفون وباقي المكونات
- `screens/` — Login، Home (بحث + أيقونة الترددات)، قايمة الترددات، السيرفر، القناة، الغرفة الصوتية، Contacts، Profile

## الفصل بين المفاهيم
Frequency (لغة/اهتمام) ← Server (مجتمع مستقل) ← Channel (PTT) و Voice Room (غرفة مفتوحة).

## ملاحظات
- الترددات والسيرفرات والقنوات والغرف **بيانات تجريبية** (مفيش جداول ليها لسه).
  الصوت نفسه حقيقي: كل قناة وغرفة ليها اسم غرفة LiveKit خاص بيها.
- الأفاتار بتاعك بيظهر لباقي الناس لأن الـ Edge Function بتبعته مع التوكن.
- الأقفال والأسعار في الخزانة شكلية. الـ credits والإحصائيات أرقام صفر لحد ما تربطها.
- مفيش عربي/RTL في الواجهة لسه.
- الكود مش مجرّب على جهاز: لو ظهر أي error في `flutter run` ابعته لي.
