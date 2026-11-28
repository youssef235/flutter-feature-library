# ARCHITECT_HANDOFF (SYNC 2026-11-28 15:15، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md؛ لو الحزمة اختلفت معاه، الملف يكسب وقول على الاختلاف. Phase 2 (PLATFORM_VISION.md) مقفولة لحد ما تكتب PHASE 1 CLOSED. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

> الملف ده ملخص بيتحدّث عند كل SYNC. ممنوع تغيّر أي حالة في Section 6 أو 8 بسببه. أي قيمة مش عندنا متسجلة "غير معروف".

## A. التاريخ والـ HEADs
- التاريخ: 2026-11-28 (الصبح، بتوقيت القاهرة).
- Frontend (flutter-feature-library) فرع mvp/sprint-1: HEAD المحلي والمدفوع على GitHub 2514860 (متطابقين وقت الـ SYNC). PR #5 مفتوح وما اتدمجش. main = ef28d99، ما اتلمسش. CI على 2514860: success.
- Frontend push: اتعمل push لـ mvp/sprint-1 بس. PR #5 مفتوح وما اتدمجش: https://github.com/youssef235/flutter-feature-library/pull/5
- Backend (app-builder-backend) فرع mvp/sprint-1: HEAD 3ef0e1b (متأكد من الـ backend في SYNC 15:15، الشجرة نضيفة؛ كان 41935a1 قبله)، محلي بس، من غير push ولا deploy. الـ origin عنده فيه token ميت لازم يتنضف قبل أي push.
- Deploy: ما حصلش أي deploy. R1 مقفول.
- AGENT_TASKS.md: 663 سطر، sha256 8b95f25e90e88303a88b72599537d8d00a7063c56525358dff9327e80c5cca6c (بعد إدراج قواعد ProductRequest وFEATURES_REQUIRED ونتيجة rehearsal BE-9 في T-BE6). الملف ده مدفوع على GitHub مع الفرع (2514860).

## B. جدول المهام
| id | الحالة | آخر كوميت / ملاحظة |
|---|---|---|
| D-FE0 | VERIFIED | notes مقبولة |
| FE-1 | VERIFIED | |
| FE-2 | VERIFIED | بعد "T-FE2: fix review" |
| FE-3 | VERIFIED | |
| FE-4 | VERIFIED | |
| FE-5 | VERIFIED | APK acceptance اتنقل لـ FE-6 |
| FE-6 | DONE-CLAIMED | baf4450 + 92b68cb. شرط مفتوح: الـ Architect يراجع الـ proof blocks (3 runs في AGENT_TASKS.md بعد Section 6) |
| FE-7 | VERIFIED | الـ live acceptance مؤجل لـ BE-8 local run |
| FE-8 | DONE-CLAIMED | 408f333 + 0ad42cb. على in-memory API وloopback فقط، من غير backend حي. goldens imageUrl اتحدّثت (12 OK) |
| FE-9 | DONE-CLAIMED | 2bb32a7 |
| FE-10 | DONE-CLAIMED | 8a6a763. job composition على PR #5: pass |
| D-BE0, BE-1..BE-5 | VERIFIED | |
| BE-4b | VERIFIED | ملاحظة DEFAULT 'tpl-store' |
| BE-6 | DONE-CLAIMED | d3be083, 80b714c, e0cc9e1. متابعاته الـ 4 اتنفذت. شرط مفتوح عند الـ backend |
| BE-7 | VERIFIED (code) | D18 |
| BE-8 | DONE-CLAIMED | 908ea71 + d9098c4 بعد الرفض. مستني مراجعة |
| BE-9 | DONE-CLAIMED مقترح | rehearsal A/B/C. P0 شرط R1. السبب الجذري: \copy ما بيحركش الـ sequences |
- شرط الـ backend على الـ features: FEATURES_REQUIRED (400) في af9a006 مع 3 tests. 396 test خضرا عنده.
- أعداد الـ frontend: app 380، features/admin 38، features/auth 34. analyze نضيف، check_rules OK.
- الأرشفة (نقل evidence blocks المقفولة لـ docs/evidence/ARCHIVE.md) مستنية "BE-8 VERIFIED". لسه ما اتعملتش.

## C. طلبات الـ Architect اللي لسه مش مقفولة
| الطلب | المسؤول | الحالة |
|---|---|---|
| مراجعة FE-6 proof blocks (store + restaurant) | Architect | الأدلة جاهزة، مستني قرار |
| مراجعة BE-9 وBE-8 diff وBE-6 | Architect | مستني |
| قرار رسالة imageUrl بالعربي (واحدة ولا لكل الخدمة) | Architect | سؤال مفتوح (متكرر) |
| composed = store بس؟ | Architect | سؤال مفتوح |
| تنضيف origin الميت في الـ backend | backend | مطلوب قبل أي push (متكرر) |
| تأكيد JWT_SECRET في env الـ live قبل R1 | backend + Owner | مفتوح |
| pg_dump من الـ live وrestore محلي | backend + coordinator | غير منفّذ |
| branch protection على main | Owner | الـ ruleset اتعمل لكن GitHub مش بينفّذه على ريبو private خطة مجانية (محتاج Pro أو public) |
| Revoke للـ PAT بعد آخر push | frontend | تم: كل tokens الـ frontend (classic وr1b وr1c) اتحذفوا وما فيش token نشط |
| classic token "banna backend build dispatch (standing)" (repo+workflow، ينتهي Feb 2027) | Owner + backend | صلاحياته واسعة، يستحق قرار |
| نقل "إدارة المتجر" لـ package منفصل ولا يفضل في features/admin | Architect | سؤال FE-8 مفتوح |

## D. أسئلة Section 7 المستنية قرار
- FE-8: StoreAdminRepository جوه features/admin (الحالي) ولا package منفصل.
- imageUrl: رسالة خطأ عربي واحدة ولا لكل الخدمة.
- composed = store بس (D8)؟ الـ backend بيعرّفها template == "store".
- الـ origin الميت في الـ backend.
- مخاطرة features=null: الـ backend بيرجّع 400 للـ store؛ GitHub ممكن يرفض input بقيمة null (ما اتجرّبش).

- قرار Owner جديد (2026-11-28)، محتاج تخطيط في Phase 2 (مش دلوقتي): المنصة بتدعم أوبشنين لبناء التطبيق: (أ) بناء حر من غير نوع أو template، العميل يختار الفيتشرز بنفسه؛ (ب) العميل يختار نوع نشاط (متجر، مطعم، خدمات، حجز، صيدلية، عيادة...) والمنصة تقترح الفيتشرز المناسبة تلقائيًا، والعميل يضيف أو يشيل. الاقتراح التلقائي جزء مطلوب من الـ wizard. اتسجل في PLATFORM_VISION.md قسم 7 (Wizard) وقسم 9 (Templates). لا يغيّر أي حالة في Phase 1.

- قرار Owner جديد (2026-11-28)، محتاج تخطيط في Phase 2: iOS والديسكتوب (Windows/macOS) targets رسمية في الشكل النهائي للمنصة، مش اختياريين. الترتيب: APK، source export، AAB، web، iOS، desktop (لاحق). iOS بيحتاج جهاز macOS في الـ build pipeline وإعداد Apple signing (متطلب اتسجل في PLATFORM_VISION.md قسم 10). السؤال P2-K اتجاوب؛ المفتوح: جهاز الـ macOS وApple signing.

## E. المخاطر
- Postgres الحي (Neon 18.7): اتجرّب محليًا على نفس النسخة؛ الـ pooler والـ limits ما اتجرّبوش.
- JWT_SECRET لازم يتأكد في env الـ live قبل أي deploy.
- الـ slots الباقية من الـ 5: صفر استهلاك في الجلسة دي. العدد الكلي المتبقي: غير معروف عندنا.
- الحاويات بتنام وبتتشغّل بـ /start (حصل مرتين الليلة).
- ref=main: صالح للبنا المركّبة بعد دمج فرع المكتبة في main (قرار Owner، ما اتدمجش).
- الألوان: الـ backend ما بيبعتش primary_color وsecondary_color وtheme_mode، فالـ APK بياخد الألوان الافتراضية.
- signing_url مش متعرّف في build-apk.yml؛ signing OFF.
- Smoke كامل على الـ live الحقيقي ما اتجرّبش. ما حدّش شغّل الـ APK المبني على backend.
- الـ runs: proof-1 فشل بسبب حارس D14 (تعليق فيه BANNA_AUTH_MODE)، اتصلّح. proof-2 (restaurant) وproof-3 (store) نجحوا.
- GitHub: ريبو private على خطة مجانية، فالـ ruleset مش مفعّل فعليًا.
- compose بقى بيفشل (exit 2) لو FEATURES فاضي. ده تغيير سلوك عن الأول.

## F. الصلاحيات الحالية
- مسموح للـ frontend: push لـ mvp/sprint-1 في ريبو الـ frontend بس، فتح PR من غير دمج، dispatch لـ build-apk.yml، بتفويض الـ Owner (رسالة 3:24 ص).
- ما فيش GitHub token نشط عند الـ frontend دلوقتي. أي push جديد بيحتاج fine-grained PAT جديد (ريبو الـ frontend بس، Actions + Contents + Pull requests، Metadata للقراءة) بموافقة الـ Owner، ويتحذف بعد الـ push.
- ممنوع: push لـ main في أي ريبو، أي push في الـ backend، أي deploy، دمج فرع المكتبة، كتابة على الـ live، restart، Phase 2، لمس تطبيقات الـ Owner، نسخ أو تغيير credential الـ Neon.
- الـ backend ممنوع عليه كمان: تعديل AGENT_TASKS.md أو وضع VERIFIED.
- الـ frontend يضع DONE-CLAIMED بس. VERIFIED من الـ Architect بس.
- R1 مقفول لحد ما الـ Architect يفتحه.

## G. آخر 10 قرارات (Section 8، 2026-11-28)
1. FE-7: VERIFIED.
2. BE-7: VERIFIED للكود (متطابق مع D18).
3. BE-4b: VERIFIED مع ملاحظة DEFAULT 'tpl-store'.
4. BE-8: REJECTED، hardening commit مطلوب (اتنفذ، DONE-CLAIMED).
5. BE-6: يفضل DONE-CLAIMED، فيه open items عند الـ backend.
6. PLATFORM_VISION: RECORDED، البوابة PHASE 1 CLOSED.
7. FE-9: ON HOLD لحد ما الـ evidence يكمل (اتكمّل).
8. FE-7: golden files من الـ backend مطلوبة (اتعملت).
9. FE-6: READY لـ dispatch (مش VERIFIED). دلوقتي فيه 3 runs.
10. OWNER DECISION: بيانات المتجر والكوبونات على الـ live demo، كوبونات الـ restaurant ما بتتهاجرش.
(جولة الـ Architect الأخيرة اللي وصلتني بالنص: compose يفشل لو FEATURES فاضي، imageUrl، وبند 6 والأمان؛ كلها اتنفذت أو اتبلّغ عنها. ما اتكتبتش في Section 8 لأنها بتاعتك.)

## H. الخطوة الجاية المقترحة بالترتيب
1. الـ Architect يراجع FE-6 (proof blocks) وFE-8 goldens الجديدة ويقرر VERIFIED أو REJECTED.
2. الـ Architect يراجع BE-8 وBE-6 وBE-9.
3. الـ backend ينضّف الـ origin ويأكد JWT_SECRET.
4. الـ Owner يقرر branch protection (Pro أو غيره) ويتعامل مع الـ classic token الواسع.
5. بعد BE-8 VERIFIED: أرشفة الـ evidence.
6. الـ Architect يفتح R1 بقرار صريح. بعدها: دمج فرع المكتبة، push الـ backend، deploy، smoke على الـ live.
7. لو الـ Architect عايز APK للتجربة: dispatch جديد بالـ api_base_url الحي بعد القرار.

## I. حالة Phase 2
- PLATFORM_VISION.md موجود كمرجع بس. مقفول. اتضاف فيه قرار Owner 2026-11-28 (أوبشن البناء الحر + اقتراح الفيتشرز حسب نوع النشاط، وiOS وdesktop كـ targets رسمية). ما فيش شغل Phase 2 لحد ما الـ Architect يكتب PHASE 1 CLOSED.
