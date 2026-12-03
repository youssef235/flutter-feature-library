# build-platforms: بناء متعدد المنصات للتركيبات الجاهزة

Workflow يدوي فقط (workflow_dispatch) يبني تركيبة جاهزة (`store` أو `bookings`) لأربع منصات في نفس الـrun، للتحقق أن السورس المولّد يبني فعلًا على كل منصة. لا يعمل تلقائيًا أبدًا (ممنوع push / pull_request / schedule) حفاظًا على الدقائق.

## التشغيل

من تبويب Actions اختر `build-platforms` ثم Run workflow:

- `composition`: التركيبة المطلوبة (`store` أو `bookings`).
- `library_ref` (اختياري): فرع أو tag أو sha من هذا الريبو. الفارغ يعني الـref الذي شُغّل عليه الـworkflow.
- `platforms` (اختياري): قائمة مفصولة بفواصل من `android,ios,windows,linux`. الافتراضي الكل. بناء iOS يعمل على macOS runner وهو الأغلى دقيقةً؛ للتجارب الرخيصة استبعده (مثلاً `android,linux,windows`) والمنصة المستبعدة تظهر skipped في التقرير من غير ما تفشل الـrun.

## ما يحدث داخليًا

1. job اسمها `prepare` تركّب السورس بنفس مسار التوليد المستخدم في `build-apk.yml` (compose.dart ثم check_rules.sh ثم gen_app.sh) بمجموعة فيتشرز الـpreset الافتراضية للتركيبة المختارة (من `tools/preset_info.py`) داخل نسخة الـcheckout المؤقتة على الـrunner، بدون أي تعديل على سورس الريبو، ثم ترفع السورس المولّد كـ artifact.
2. أربع jobs مستقلة (`android`, `ios`, `windows`, `linux`) تحمل نفس السورس وتبنيه. فشل أي منصة مستقل عن الباقي.
3. job أخيرة `summary` تكتب تقرير جدول لكل منصة ونتيجتها في ملخص الـrun، وتفشل الـrun ككل لو أي منصة لم تنجح.

## النواتج (artifacts)

كل ناتج يُرفع باسم `<platform>-<composition>`:

- `android-<composition>`: ملف `app-release.apk` (توقيع debug).
- `ios-<composition>`: أرشيف tar.gz فيه `Runner.app` مبني بـ `--no-codesign` (غير موقّع، لا يصلح للتثبيت على جهاز، الغرض إثبات البناء فقط).
- `windows-<composition>`: مجلد `Release` كامل.
- `linux-<composition>`: مجلد `bundle` كامل.

مدة الاحتفاظ بالـ artifacts: 7 أيام.

## ملاحظات

- شغّل الـworkflow عند الحاجة فقط؛ كل تشغيل يستهلك دقائق مدفوعة على الريبو الخاص.
- قيمة `API_BASE_URL` داخل البناء قيمة placeholder؛ هذه النواتج لإثبات البناء فقط وليست نسخًا تشغيلية.

## Windows laptop: APK from a source zip

`tools/build-apk.ps1 -SourceZip <zip>` unpacks an exported app source, reads
`build-metadata.json` and `blueprint.json`, writes the dart-defines as a UTF-8 JSON
file, runs `flutter pub get` and `flutter build apk --release`, and copies the APK to
the Desktop. Needs Flutter, the Android SDK and a JDK on the laptop. Not yet run in
PowerShell (logic and the Flutter build were checked on Linux). The APK is debug-signed.
