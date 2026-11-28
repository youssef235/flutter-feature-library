# ARCHITECT_HANDOFF (SYNC 2026-11-28 20:26، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md؛ لو الحزمة اختلفت معاه، الملف يكسب وقول على الاختلاف. Phase 2 (PLATFORM_VISION.md) مقفولة لحد ما تكتب PHASE 1 CLOSED. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

> الملف ده ملخص بيتحدّث عند كل SYNC. ممنوع تغيّر أي حالة في Section 6 أو 8 بسببه. أي قيمة مش عندنا متسجلة "غير معروف".

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-11-28 (20:26 بتوقيت القاهرة).
- Frontend (flutter-feature-library): main = a63566b45799c432c18fae4d6dec0369e7667b0a بعد دمج PR #13 (R2-PREVIEW)، قبله PR #11 (R2-HON، 5590924) وPR #12 (sync الـ docs d89b2fda). CI run 46174675465 خضرا [live].
- Backend (app-builder-backend): mvp/sprint-1 = 5671dd2 قبل commit الـ docs الجديد (sha الجديد في رد التسليم، مش هنا). main على origin لسه 927bf7f، ما اتدمجش، ومفيش deploy جديد للـ backend.
- Deploy الـ web: Cloudflare Pages app-builder-demo، version.txt = a63566b، main.dart.js md5 = 6aed43c5…، اتأكد بـ curl 20:24 [live].
- Deploy الـ backend: staging Codespace على mvp/sprint-1. حاويات SnapDeploy واقفة (الساعات المجانية خلصت لحد 2026-12-23). الـ Owner أكد الـ health الخارجي 19:42 (status up).
- AGENT_TASKS.md: 806 سطر. sha256 في رد التسليم، مش هنا، عشان الملف ما يشاورش على نفسه.

## B. جدول المهام (من Section 6 و8، الحالات كما هي)
| id | الحالة | ملاحظة |
|---|---|---|
| D-FE0، FE-1..FE-10، D-BE0، BE-1..BE-9، BE-4b | VERIFIED | زي ما هي في Section 8 |
| BE-ABI (8325615)، BE-STORENAME (ecd784e) | VERIFIED | الـ Architect 19:17، شرط الشكل اتنفّذ |
| LIVE-1، LIVE-2، LIVE-3 | VERIFIED | الـ Owner على جهاز حقيقي 19:23 |
| E2E-1..7 و9 | PASS (تقرير الـ Owner 19:23) | |
| E2E-8 | PASS (live، status codes + فحص محتوى 19:51) | Evidence T-E2E-8 |
| E2E-10 | FAILED (19:30) | السبب الأرجح: الـ Codespace كان واقف، مش مؤكد 100% |
| R2-HON (5590924) | VERIFIED | 19:50 |
| R2-PREVIEW (a63566b) | DONE-CLAIMED | منشور live، مستني مراجعة الـ Architect |
| R1 | OPEN | مستني evidence block كامل وقرار الـ Owner في الـ classic token |
| P2-K (جزء) | DONE-CLAIMED | منتقي الـ APK (02d5a1f)، باقي P2-K مفتوح |
- الاختبارات: backend 400 خضرا، frontend CI خضرا (run 46174675465). E2E-10 لسه محتاج إعادة تجربة على جهاز الـ Owner بعد نشر a63566b.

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

## D. أسئلة Section 7 المستنية قرار
- E2E-10 diagnosis: الـ preview لـ tpl-store بيرجّع 200، ولتطبيق حقيقي 403 PREVIEW_NOT_ALLOWED (بالتصميم D10). السبب الأرجح للفشل الـ Codespace الواقف، مش مؤكد.
- الـ dispatch token محتاج Actions Read وWrite (الـ spec قال Read)، اتعمل Write وبُلّغ.
- Owner decisions لـ Phase 2 فقط: أوبشن البناء الحر، iOS وdesktop، لوحة تحكم لكل تطبيق.

## E. المخاطر
- Postgres الحي (Neon): الـ pooler والـ limits تحت حمل حقيقي ما اتجرّبوش.
- JWT_SECRET: التأكيد في الـ env الحي غير معروف.
- الـ Codespace بينام ويحتاج relaunch يدوي (java وport 8080 Public) وإعادة set للـ token؛ الـ backend ممكن يقع من غير ما حد يلاحظ.
- SnapDeploy واقفة لحد 2026-12-23. Cloudflare Pages هو host الـ web الوحيد.
- متجر الـ Owner فاضي، فالرئيسية هتبان فاضية.
- شاشة "تم الدفع بنجاح" يتيمة (Section 9).
- الـ preview ما بيعرضش "المزيد"؛ restaurant وbookings وadmin مش في الـ generated apps (D8).
- إصلاحات LIVE اتأكدت على جهاز الـ Owner؛ R2-PREVIEW لسه ما اتجرّبش على جهاز.

## F. الصلاحيات الحالية
- Backend agent: push لـ mvp/sprint-1 بس بـ PAT قصير العمر، بيتحذف ويتأكد إنه ميت. ممنوع push لـ main، ممنوع تعديل أي AT-/E2E- test.
- الـ dispatch token الحالي: fine-grained، ريبو الـ frontend بس، بينتهي 2026-12-28. الـ classic اتحذف. مفيش tokens دايمة تانية للـ backend.
- نشر الـ web على Cloudflare Pages بـ upload مباشر من الـ zip، من غير auto-publish.
- Live DB: كتابة أو مسح بس بـ "go" صريح من الـ Owner عن طريق الـ coordinator.
- ممنوع: أي كارت أو تكلفة، restart أو start لحاويات SnapDeploy، لمس حاوية booking-system، تفعيل signing، كود دفع أو اشتراكات أو تسعير، Phase 2، تعديل LinkedIn، سر في الريبو أو الرسايل.
- الـ agents يضعوا DONE-CLAIMED بس. VERIFIED من الـ Architect بس. الـ docs التلاتة canonical في ريبو الـ frontend.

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
1. الـ Architect يراجع R2-PREVIEW ويحط الحالة.
2. الـ Owner يعيد E2E-10 على الموقع بعد نشر a63566b.
3. الـ Owner يقرر Codespaces secret للـ dispatch token.
4. الـ Owner يضيف منتجات لمتجره.
5. الـ backend ينفّذ pg_dump/restore بعد "go" ويأكد JWT_SECRET.
6. أرشفة الـ evidence بعد قرار الـ Architect.
7. إقفال R1 بعد الـ evidence block الكامل.

## I. حالة Phase 2
- PLATFORM_VISION.md (236 سطر) مرجع بس ومقفول. ما فيش شغل Phase 2 لحد ما الـ Architect يكتب PHASE 1 CLOSED في Section 8. الـ phrase دي مش موجودة لسه في Section 8.
