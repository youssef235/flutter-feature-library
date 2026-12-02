# إضافة فيتشر جديد

يوضح هذا الدليل خطوات تسجيل فيتشر جديد في المكتبة وربطه بتجميع التطبيق. استبدل `<feature_id>` بمعرّف الفيتشر، مثل `catalog`.

1. **أضف الفيتشر إلى الكتالوج والمصنع:** سجّل `<feature_id>` في `features` داخل `docs/feature-dependencies.json`، مع المجموعة والاعتماديات المناسبة، ثم أضف تعريفه إلى `features` في `docs/feature-factories.json` مع الحزمة والمسار والصنف والمستودع والمجموعة والوسائط اللازمة. الفيتشر `admin` استثناء مقصود؛ لا تضف له مدخلًا في `feature-factories.json`.

2. **أضف رسمة البطاقة:** أنشئ الملف `app/assets/feature_art/<feature_id>.svg`، واجعل اسم الملف مطابقًا لمعرّف الفيتشر.

3. **تحقق من الإضافة:** من جذر المستودع شغّل:

   ```bash
   python tools/verify_composition.py
   ```

   وإذا كان `tools/check_feature_art.py` موجودًا، شغّله أيضًا:

   ```bash
   python tools/check_feature_art.py
   ```
