# إضافة فيتشر جديد

استبدل `<id>` بمعرّف الفيتشر (مثال: `store_cart`). مصدر الحقيقة لكل فيتشر هو `features/<id>/feature.manifest.json`. الملفات المولّدة (مثل `docs/feature-dependencies.json` و`module.yaml` و`docs/platform-targets.json`) لا تُعدَّل بيدك: تُولَّد بالأوامر أدناه، وبوابة `tools/check_rules.sh` تفشل لو اختلفت عن المانيفست.

1. **أنشئ الحزمة:** مجلد `features/<id>/` فيه `pubspec.yaml` (الاسم `feature_<id>`)، و`lib/feature_<id>.dart`، و`feature.manifest.json`. المفاتيح المطلوبة في `docs/feature.manifest.schema.json` (من بينها `id` و`group` و`requires` و`provides` و`targets`). أسهل طريق: انسخ مانيفست فيتشر قريب (مثل `features/store_cart/feature.manifest.json`) وعدّله.

2. **رتّب الفيتشر:** أضف `<id>` إلى `order` في `docs/feature-dependencies.base.json` (القائمة لازم تطابق معرّفات المانيفستات بالظبط)، وإلى `template_presets` في نفس الملف لو الفيتشر جزء من قالب.

3. **سجّله في المصنع** (لو الفيتشر يُركَّب في التطبيقات المولّدة): أضف مدخلًا تحت `features` في `docs/feature-factories.json` فيه `package` و`path` و`class` و`repository` و`group` و`args` و`repository_args`، على شكل مدخل `store_cart`. الفيتشر `admin` استثناء مقصود (وحدة داخلية للمنصة)، ولا مدخل له هناك.

4. **ولّد الملفات** من جذر المستودع:

   ```bash
   python3 tools/manifests.py --write
   python3 tools/platform_targets.py --write
   python3 tools/check_dependencies.py --write
   python3 tools/gen_feature_groups.py
   python3 tools/gen_presets.py
   python3 tools/gen_connectors.py
   ```

5. **أضف رسمة البطاقة:** الملف `app/assets/feature_art/<id>.svg` (الاسم يطابق المعرّف) وسطر `'<id>': 'assets/feature_art/<id>.svg'` في `app/lib/feature_art_paths.dart`.

6. **تحقق:** شغّل البوابة الكاملة، ولا تلتزم بالتغيير قبل أن تخرج بـ 0:

   ```bash
   bash tools/check_rules.sh
   ```
