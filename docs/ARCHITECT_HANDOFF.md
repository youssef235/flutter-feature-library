# ARCHITECT_HANDOFF (SYNC 2026-11-28 19:15، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md؛ لو الحزمة اختلفت معاه، الملف يكسب وقول على الاختلاف. Phase 2 (PLATFORM_VISION.md) مقفولة لحد ما تكتب PHASE 1 CLOSED. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

> الملف ده ملخص بيتحدّث عند كل SYNC. ممنوع تغيّر أي حالة في Section 6 أو 8 بسببه. أي قيمة مش عندنا متسجلة "غير معروف".

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-11-28 (19:15 بتوقيت القاهرة).
- Frontend (flutter-feature-library): main = 71ad3a0c9ae5808d02ec44e98db8e38ad5b07c41 بعد دمج PR #7 (إصلاح الرئيسية c524cf8)، PR #8 (اختيار abi 02d5a1f + تبويب "المزيد" 61c9a48)، PR #9 (الثيم a360836). حالة PR #5 (فرع mvp/sprint-1): غير معروف عندي.
- Backend (app-builder-backend): mvp/sprint-1 = ecd784e على origin (متأكد بـ ls-remote). main على origin لسه 927bf7f، ما اتدمجش.
- Deploy: الـ backend شغال على staging Codespace من mvp/sprint-1 على ecd784e. حاويات SnapDeploy واقفة (الساعات المجانية خلصت لحد 2026-12-23). الـ Home endpoint وصل 200 في حوالي 1.3 ث [live].
- AGENT_TASKS.md: 706 سطر في ريبو الـ backend. sha256 في رد التسليم، مش هنا، عشان الملف ما يشاورش على نفسه.

## B. جدول المهام (من Section 6 و8، الحالات كما هي)
| id | الحالة | ملاحظة |
|---|---|---|
| D-FE0، FE-1..FE-5 | VERIFIED | |
| FE-6، FE-7، FE-8، FE-9، FE-10 | VERIFIED | relay من الـ Owner 15:17، النص الأصلي مش في الملف |
| D-BE0، BE-1..BE-5، BE-4b | VERIFIED | ملاحظة DEFAULT 'tpl-store' |
| BE-6، BE-7، BE-8، BE-9 | VERIFIED | نفس الـ relay (BE-7 للكود) |
| R1 | OPEN | بقرار 15:17 |
| BE-ABI (8325615) | DONE-CLAIMED | abi اختياري في build، اتجرّب live (ABI=emulator وuniversal) |
| BE-STORENAME (ecd784e) | DONE-CLAIMED | /store/home بيرجع اسم التطبيق، 400 test خضرا |
| LIVE-1 | DONE-CLAIMED | الرئيسية ما كانتش بتتحمل (c524cf8)، test فشل قبل ونجح بعد |
| LIVE-2 | DONE-CLAIMED | تبويب "المزيد" لـ 7 features بلا مدخل (61c9a48) |
| LIVE-3 | DONE-CLAIMED | الثيم: announce ناقصة ومنتقي الإعدادات بلا أثر (a360836) |
| P2-K (جزء) | DONE-CLAIMED | منتقي نوع الـ APK في الموقع (02d5a1f) |
- أعداد الاختبارات: backend 400 خضرا. frontend 392 خضرا (PR #9). كلها local وwidget tests؛ مفيش تجربة APK حقيقية بعد الإصلاحات.

## C. طلبات الـ Architect اللي لسه مش مقفولة
| الطلب | المسؤول | الحالة |
|---|---|---|
| مراجعة BE-ABI وBE-STORENAME وLIVE-1..3 وP2-K | Architect | مستني (جديد) |
| الأرشفة (evidence blocks المقفولة لـ docs/evidence/ARCHIVE.md) | backend | مرتبطة بـ BE-8 VERIFIED، ما اتعملتش (متكرر) |
| pg_dump من الـ live وrestore محلي (بند BE-9) | backend + coordinator | غير منفّذ (متكرر) |
| تأكيد JWT_SECRET في env الـ live قبل أي deploy | Owner + backend | غير معروف حالته (متكرر) |
| تنضيف origin في الـ backend (token ميت في الـ remote) | backend | الـ push بيتم بـ token مؤقت ويتحذف؛ الـ remote لسه فيه token ميت (متكرر) |
| branch protection على main | Owner | الخطة المجانية على ريبو private مش بتنفّذه |
| classic token "banna backend build dispatch (standing)" واسع الصلاحيات | Owner | يستحق قرار |
| Rebuild للـ APK من الموقع للتأكد من إصلاحات LIVE | Owner | مستني |

## D. أسئلة Section 7 المستنية قرار
- FE-8: StoreAdminRepository جوه features/admin ولا package منفصل (سؤال قديم، ما لقيتش إجابة في Section 8).
- imageUrl: رسالة خطأ عربي واحدة ولا لكل الخدمة.
- composed = store بس (D8)؟
- features=null: GitHub ممكن يرفض input بقيمة null (ما اتجرّبش). الـ backend بيرجّع 400 للـ store.
- Owner decisions محتاجة تخطيط في Phase 2 فقط: أوبشن البناء الحر + اقتراح features حسب النشاط، iOS وdesktop كـ targets، لوحة تحكم لكل تطبيق.

## E. المخاطر
- Postgres الحي (Neon): اتجرّب محليًا على نفس النسخة (PG 18.7)؛ الـ pooler والـ limits تحت حمل حقيقي ما اتجرّبوش.
- JWT_SECRET: التأكيد في الـ env الحي غير معروف.
- الـ slots الباقية من الـ 5 deploys: غير معروف عندي.
- الحاويات: SnapDeploy واقفة لحد 2026-12-23. الـ staging دلوقتي Codespace (بينام لو مفيش نشاط، فيه keep-alive). Cloudflare Pages هو host الـ web الوحيد.
- ref=main: بيبني من main في ريبو الـ frontend بعد الدمج.
- الألوان: الـ backend ما بيبعتش primary_color وsecondary_color وtheme_mode (غير معروف إن ده اتغيّر).
- شاشات "المزيد": تحميل بياناتها من الـ backend ما اتأكدش live. شاشة طرق الدفع بتتحمل بـ total=0.
- متجر الـ Owner فاضي (كاتيجوري واحدة بدون منتجات)، فالرئيسية هتبان فاضية حتى بعد الإصلاح.
- الـ preview في main.dart ما بيعرضش "المزيد" (مؤجل). restaurant وbookings وadmin مش مركبين في الـ generated apps (D8).
- إصلاحات LIVE متأكدة بـ widget tests بس، مش على جهاز.

## F. الصلاحيات الحالية
- Backend agent: push لـ mvp/sprint-1 في ريبو الـ backend بـ PAT قصير العمر بيتعمل من جلسة المتصفح المحفوظة، بعد الـ push بيتحذف ويتأكد إنه ميت. ممنوع push لـ main، ممنوع تعديل أي AT-/E2E- test.
- الـ tokens الدايمة: ممنوعة. الموجود بس classic dispatch token للـ build (standing، repo+workflow) عند الـ Owner.
- Live DB: كتابة أو مسح بس بـ "go" صريح من الـ Owner عن طريق الـ coordinator.
- ممنوع: أي كارت أو تكلفة (zero cost)، restart أو start لحاويات SnapDeploy، لمس حاوية booking-system، تفعيل signing، كود دفع أو اشتراكات أو تسعير، Phase 2، تعديل LinkedIn، سر في الريبو أو الرسايل.
- الـ agents يضعوا DONE-CLAIMED بس. VERIFIED من الـ Architect بس. الـ docs التلاتة canonical في ريبو الـ frontend.

## G. آخر 10 قرارات في Section 8 (2026-11-28)
1. 2026-11-28 | BE-8: REJECTED: One hardening commit required; the backend is working on it.
2. 2026-11-28 | BE-6: stays DONE-CLAIMED: Open items at the backend.
3. 2026-11-28 | FE-6: VERIFIED: Recorded by the frontend agent as relayed by the Owner in his message of 15:17 (the Architect's original text is not in this file). Evidence
4. 2026-11-28 | FE-8: VERIFIED: Same relay, 15:17.
5. 2026-11-28 | FE-9: VERIFIED: Same relay, 15:17.
6. 2026-11-28 | FE-10: VERIFIED: Same relay, 15:17.
7. 2026-11-28 | BE-6: VERIFIED: Same relay, 15:17.
8. 2026-11-28 | BE-8: VERIFIED: Same relay, 15:17.
9. 2026-11-28 | BE-9: VERIFIED: Same relay, 15:17.
10. 2026-11-28 | R1: R1 OPEN: Same relay, 15:17. Order given: backend origin cleanup, JWT_SECRET confirmed by the Owner, R1 runbook, new fine-grained PAT from the Owner, b

## H. الخطوة الجاية المقترحة بالترتيب
1. الـ Architect يراجع BE-ABI وBE-STORENAME وLIVE-1..3 وP2-K ويحط الحالة.
2. الـ Owner يعمل rebuild للـ APK من الموقع ويجرّب الرئيسية وتبويب "المزيد" والثيم على الجهاز.
3. الـ Owner يضيف منتجات لمتجره عشان الرئيسية تتأكد بمحتوى.
4. الـ backend ينفّذ pg_dump/restore (بعد "go" الـ Owner) ويأكد JWT_SECRET.
5. أرشفة الـ evidence بعد قرار الـ Architect.
6. قرار الـ Architect في أسئلة القسم D.
7. قرار الـ Owner في branch protection والـ classic token.

## I. حالة Phase 2
- PLATFORM_VISION.md (236 سطر) مرجع بس ومقفول. ما فيش شغل Phase 2 لحد ما الـ Architect يكتب PHASE 1 CLOSED في Section 8. الـ phrase دي مش موجودة لسه في Section 8.
