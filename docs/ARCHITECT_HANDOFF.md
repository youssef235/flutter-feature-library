# ARCHITECT_HANDOFF (SYNC 2026-11-29 01:55، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md؛ لو الحزمة اختلفت معاه، الملف يكسب وقول على الاختلاف. Phase 2 (PLATFORM_VISION.md) مقفولة لحد ما تكتب PHASE 1 CLOSED. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

> الملف ده ملخص بيتحدّث عند كل SYNC. ممنوع تغيّر أي حالة في Section 6 أو 8 بسببه. أي قيمة مش عندنا متسجلة "غير معروف".

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-11-29 (01:55 بتوقيت القاهرة). SYNC بعد 2026-11-28 20:26.
- Frontend (flutter-feature-library): main = c723e9e (دمج PR #16: فريم موبايل للمعاينة + زرار العودة جوه المعاينة)، قبله 3648c68 (PR #15 = R2-PREVIEW-2). CI خضرا: run 46198743499 (#15) و46201582131 (#16) [live].
- Backend (app-builder-backend): mvp/sprint-1 = 34c5a0d قبل commit الـ docs الجديد (sha الجديد في رد التسليم). main على origin لسه 927bf7f، ما اتدمجش.
- Deploy الـ web: Cloudflare Pages app-builder-demo، version.txt = c723e9e، main.dart.js md5 = 14678080e56c8570357bbb87605b51b2، اتأكد بـ curl من برّه 01:36 [live].
- Deploy الـ backend (تغيير عن 20:26): الـ production دلوقتي على لابتوب الـ Owner (port 8081، Neon DB)، والـ Cloudflare Worker binaa-api-proxy بيعدّي عليه عبر quick tunnel. الـ Worker health 200 [live 01:50]. الـ tunnel بيتغير عنوانه عند أي restart، ومفيش failover تلقائي (لو وقع الـ Worker بيرجّع 530). الـ Codespace احتياطي بس. حاويات SnapDeploy واقفة لحد 2026-12-23.
- AGENT_TASKS.md: 806 سطر، آخر تحديث 2026-11-28 19:25. sha256 في رد التسليم، مش هنا.

## B. جدول المهام (من Section 6 و8، الحالات كما هي)
| id | الحالة | ملاحظة |
|---|---|---|
| D-FE0، FE-1..FE-10، D-BE0، BE-1..BE-9، BE-4b | VERIFIED | زي ما هي في Section 8 |
| BE-ABI (8325615)، BE-STORENAME (ecd784e) | VERIFIED | الـ Architect 19:17 |
| LIVE-1..3 | VERIFIED | الـ Owner على جهاز حقيقي 19:23 |
| E2E-1..7 و9، E2E-8 | PASS | Section 8 / Evidence T-E2E-8 |
| E2E-10 | FAILED (19:30) | الـ Owner أعاد الاختبار بعد الـ Worker وقال "اشتغل" 01:39؛ مش مسجل في Section 8 لسه |
| R2-HON (5590924) | VERIFIED | 19:50 |
| R2-PREVIEW (a63566b) | DONE-CLAIMED | مستني مراجعة الـ Architect |
| R2-PREVIEW-2 (3648c68، PR #15) | DONE-CLAIMED | الـ frontend agent اتأكد live: 11/11 request 200 [live] |
| R2-UX فريم الموبايل + زرار العودة (c723e9e، PR #16) | DONE-CLAIMED | اتأكد live بالـ cloud browser 01:39 (فريم، snackbar جوه الفريم، العودة للرئيسية جوه المعاينة) |
| Seed صور ومنتجات tpl-store (backend، 01:48) | DONE-CLAIMED | داتا بس في Neon، مفيش تغيير كود. imageUrl لكل الفئات والمنتجات [live] |
| R1 | OPEN | مستني evidence block كامل |
| P2-K (جزء) | DONE-CLAIMED | منتقي الـ APK، باقي P2-K مفتوح |
- الأحداث بعد 19:54 (R2-PREVIEW-2، c723e9e، seed، تحويل الـ production للابتوب) مش مسجلة في Section 8 ولا 6. الملف ده بيلخصها بس.
- الاختبارات: backend 400 خضرا (آخر رقم مسجل)، frontend CI خضرا.

## C. طلبات الـ Architect اللي لسه مش مقفولة
| الطلب | المسؤول | الحالة |
|---|---|---|
| مراجعة R2-PREVIEW وإعادة E2E-10 | Architect + Owner | مستني (جديد) |
| الأرشفة (evidence blocks لـ docs/evidence/ARCHIVE.md) | backend | ما اتعملتش (متكرر) |
| pg_dump من الـ live وrestore محلي (بند BE-9) | backend + coordinator | غير منفّذ، محتاج "go" (متكرر) |
| تأكيد JWT_SECRET في env الـ live قبل أي deploy | Owner + backend | غير معروف (متكرر) |
| تنضيف origin في الـ backend (token ميت في الـ remote) | backend | الـ push بـ token مؤقت بيتحذف؛ الـ remote لسه فيه token ميت (متكرر) |
| branch protection على main | Owner | الخطة المجانية على ريبو private مش بتنفّذه |
| Codespaces secret للـ dispatch token (الحل الدايم) | Owner | مستني موافقته؛ BB_ENV قديم بعد أي stop |
| قرار الـ Owner في الـ classic token | Owner | اتحل: اتحذف، والـ fine-grained بديله |
| صور thumbnails الطلبات (productImageUrls في store-orders) | backend (كود، محتاج rebuild وrestart) | طلب جديد، لسه ما اتنفذش |
| فحص المطعم/الحجوزات (seed + preview) | backend + frontend | ما اتجرّبش |

## D. أسئلة Section 7 المستنية قرار
- E2E-10 diagnosis: الـ preview لـ tpl-store بيرجّع 200، ولتطبيق حقيقي 403 PREVIEW_NOT_ALLOWED (بالتصميم D10). السبب الأرجح للفشل الـ Codespace الواقف، مش مؤكد.
- الـ dispatch token محتاج Actions Read وWrite (الـ spec قال Read)، اتعمل Write وبُلّغ.
- Owner decisions لـ Phase 2 فقط: أوبشن البناء الحر، iOS وdesktop، لوحة تحكم لكل تطبيق.

## E. المخاطر
- الـ production على لابتوب الـ Owner بـ quick tunnel: أي restart للـ cloudflared أو نوم اللابتوب يوقع الموقع، والـ Worker محتاج redeploy بعنوان جديد (بتوكن Cloudflare مؤقت) [live].
- أي تعديل كود في الـ backend = rebuild وrestart على اللابتوب = downtime قصير للموقع الحي.
- Postgres الحي (Neon): الـ pooler والـ limits تحت حمل حقيقي ما اتجرّبوش.
- JWT_SECRET: اتولّد جديد للابتوب (في الـ vault) والتأكيد على الـ Codespace غير معروف.
- الـ dispatch tokens: اتنين fine-grained شغالين (ريبو الـ frontend بس، Actions Read+Write، بينتهوا 2026-12-28/29). الـ slots المتبقية من الـ 5: غير معروف بالظبط، ft3 وft4 اتحذفوا. الـ webhook لسه على URL SnapDeploy الميت (مش اتغير).
- الـ Codespace بينام ويحتاج relaunch يدوي؛ Codespaces secret للـ dispatch token لسه مستني قرار الـ Owner (BB_ENV قديم بعد أي stop).
- SnapDeploy واقفة لحد 2026-12-23. Cloudflare Pages هو host الـ web الوحيد.
- المنتجات في tpl-store صور Unsplash (مصدر خارجي)، ومتجر الـ Owner الحقيقي لسه فاضي.
- "تغيير" في checkout مبيعملش حاجة (ملاحظة frontend). restaurant r1/r4/r7/r8 والـ wallet PARKED. الـ dialogs الـ root-navigator والـ restaurant preview ما اتجرّبوش مع الفريم.
- cart وorders للمستخدم au_be9be227 اتزرعوا في Neon، وظهورهم في الشاشات لسه غير متحقق.

## F. الصلاحيات الحالية
- Backend agent: push لـ mvp/sprint-1 بس بـ PAT قصير العمر، بيتحذف ويتأكد إنه ميت. ممنوع push لـ main، ممنوع تعديل أي AT-/E2E- test.
- الـ dispatch token الحالي: fine-grained، ريبو الـ frontend بس، بينتهي 2026-12-28. الـ classic اتحذف. مفيش tokens دايمة تانية للـ backend.
- نشر الـ web على Cloudflare Pages بـ upload مباشر من الـ zip، من غير auto-publish.
- Live DB: كتابة أو مسح بس بـ "go" صريح من الـ Owner عن طريق الـ coordinator.
- ممنوع: أي كارت أو تكلفة، restart أو start لحاويات SnapDeploy، لمس حاوية booking-system، تفعيل signing، كود دفع أو اشتراكات أو تسعير، Phase 2، تعديل LinkedIn، سر في الريبو أو الرسايل.
- الـ agents يضعوا DONE-CLAIMED بس. VERIFIED من الـ Architect بس. الـ docs التلاتة canonical في ريبو الـ frontend.
- الـ production على اللابتوب: تغيير الـ Worker upstream بيحتاج توكن Cloudflare مؤقت (Workers Scripts Edit) بيتعمل ويتحذف في نفس العملية. Live DB: seed اتعمل بـ "go" صريح، على tpl-store بس.

## G. آخر 10 قرارات في Section 8 (2026-11-28)
1. BE-ABI وBE-STORENAME: VERIFIED، شرط الشكل، 19:17.
2. LIVE-1..3: VERIFIED، الـ Owner على جهاز حقيقي 19:23.
3. E2E-1..7 و9: PASS بتقرير الـ Owner 19:23.
4. E2E-10: FAILED، 19:30.
5. E2E-8: PASS (status codes + فحص محتوى 19:51)، الـ Architect قبله 19:50.
6. R2-HON: VERIFIED، PR #11، 19:50.
7. R2-PREVIEW: OPENED 19:50، بعدها DONE-CLAIMED (PR #13، a63566b، منشور 20:24).
8. APK type picker: ACCEPTED كاستثناء R2-UX.
9. قرارات: imageUrl بالإنجليزي من الـ backend، D8 مؤكد، FE-8 يفضل في features/admin، features=null مش مشكلة.
10. R1: يفضل OPEN لحد evidence block كامل وقرار الـ classic token (اتحذف، التسجيل في Section 8).

## H. الخطوة الجاية المقترحة بالترتيب
1. الـ Architect يراجع R2-PREVIEW وR2-PREVIEW-2 وR2-UX ويحط الحالات في Section 8.
2. الـ Owner يعيد E2E-10 على الموقع وسجّل النتيجة.
3. الـ frontend يتأكد live إن الصور والسلة والطلبات بتظهر في المعاينة.
4. الـ backend يضيف productImageUrls لـ store-orders (كود، بعد تنبيه الـ Owner قبل الـ restart).
5. الـ Owner يقرر Codespaces secret للـ dispatch token وحل ثابت لاستضافة الـ backend (tunnel ثابت بدل quick tunnel).
6. الـ backend ينفّذ pg_dump/restore بعد "go" ويأكد JWT_SECRET.
7. أرشفة الـ evidence، وإقفال R1 بعد الـ evidence block الكامل.

## I. حالة Phase 2
- PLATFORM_VISION.md (236 سطر) مرجع بس ومقفول. ما فيش شغل Phase 2 لحد ما الـ Architect يكتب PHASE 1 CLOSED في Section 8. الـ phrase دي مش موجودة لسه في Section 8.
