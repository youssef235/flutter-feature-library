إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED للمهام الكبيرة. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md؛ لو الحزمة اختلفت معاهم، الملفات تكسب وقول على الاختلاف. Phase 1 اتقفل (PHASE 1 CLOSED). Phase 2 شغالة حسب PHASE2_TASKS.md، وقواعد التوازي والمراجعة (Section 0) ملزمة. الـ coordinator بيعلّم المهام الصغيرة VERIFIED (pre-approved) بالشروط، وإنت بتراجع الكبيرة بس. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

# ARCHITECT_HANDOFF (2026-12-02 ~02:10، ملخص فقط، المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md)

> ملخص بس بطلب الـ Owner (حزمة تسليم محدثة 2026-12-02 حوالي 02:10 بتوقيت القاهرة). ما غيّرتش أي حالة في Section 6 أو 8 ولا في PHASE2_TASKS.md بسببه. أي قيمة مش متسجلة مكتوبة "غير معروف". الـ Architect role متعلّق من الـ Owner (2026-12-01 18:37)؛ قرارات الـ coordinator في Section 8 مش Architect verdict.

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-12-02 ~02:10 (القاهرة). الحالة وقت الكتابة؛ أي تغيير بعدها مش هنا.
- Backend (app-builder-backend) [live 02:09]: p2d-flyway = 058b9df3c662a599d940ad86d36db850cedabfe9 (squash PR #9: source download، أحدث من ده كوميت الـ handoff نفسه). backend-ci #10 على 058b9df أخضر (run 46768354023). mvp/sprint-1 ممنوع push. main قديم.
- Frontend (flutter-feature-library) [live 02:09]: main = 760bd5d50a2843c299af403134bc891ee50cd76f (دمج PR #51 حجوزات). CI على main: #110 (#49) و#111 (#50) و#112 (#52) و#113 (#51) كلهم أخضر.
- الـ live [live]: الـ backend على لابتوب الـ Owner (Tailscale Funnel https://desktop-0q4spj5.tail0c872d.ts.net + Worker binaa-api-proxy). health = 200 (فحص كل 5 دقايق). الويب على **https://www.benaa.site** (العنوان الرسمي؛ ومشروع Cloudflare Pages الذي يخدمه اسمه app-builder-demo، ومضيفه app-builder-demo.pages.dev يحوّل إلى النطاق الرسمي): آخر نشر مثبت = التصميم الجديد (كريستي) حوالي 01:10؛ sha النشر ده غير معروف في الملف. دمج #49 #50 #52 #51 لسه مش منشور؛ النشر الجاي بعد CI أخضر (متابَع).
- Auto-deploy للـ backend (BinaaDeploy كل 5 دقايق على اللابتوب): نشر PR #9 [unproven]، الـ health فضل 200 ومشفناش 502 flap. مثبت لايف إن /apps بترجع 401 من غير token، وده مش إثبات إن الـ jar الجديد شغال.
- PR #9 contract [src]: POST /api/v1/apps/{userId} بـ {name, settings{template, features[]}}، build بـ POST .../{appId}/build (abi اختياري)، تنزيل السورس GET .../builds/{buildId}/download-source-link بيرجع {url, fileName}. أخطاء {message, code}، APP_FEATURES_INVALID = 400 وfeature=<id> جوه message بس.
- تطابق الملفات (فحص 02:11 من الريبوين مباشرة، sha256 كامل): AGENT_TASKS 775 سطر 28683f884cc020490835711ab73317fea02039130d0af00d44a060a9857677c0 ؛ PHASE2_TASKS 693 سطر 1862b387ee5f9443f0835014f9fb3a1315536e4280ad48a83444f9f972d0456a ؛ PLATFORM_VISION 237 سطر 3168297d93cacd27826bc08facd2a37c9c924f1dab4a838c0788f497eb041d2d ؛ الثلاثة متطابقين في الريبوين. sha256 الملف ده نفسه مش ممكن يتكتب جواه؛ هو في رد الـ coordinator للـ Owner.
- الريبوين PRIVATE. مفيش history rewrite.

## B. جدول المهام (من PHASE2_TASKS Section 1 و8، والمصدر عند أي اختلاف هو الملفات)
| id | الحالة | lane | آخر كوميت/PR | شرط مفتوح |
|---|---|---|---|---|
| Phase 1 كله | VERIFIED، PHASE 1 CLOSED | الاتنين | بدون | بدون |
| P2-A، P2-B | VERIFIED | frontend | PR #20/#21 | exempt list يتقلّص بس |
| P2-C Resolver | STEP 3 (Java) وSTEP 4 (Dart) VERIFIED بقرار coordinator | الاتنين | b4ff0e6، PR #25 | vectors متجمدة d5d94244 |
| P2-D | VERIFIED بقرارات (part 1، step 1-4، M1-M4، batch 1، batch 2 B2-1..B2-5 كلها) | backend | PRs #5..#8 | Postgres/Flyway "local, not CI" |
| P2-D-ENFORCE | MERGED وVERIFIED coordinator | backend | PR #2، 44e585b | بدون |
| P2-E Composer v2 | VERIFIED PRELIMINARY | frontend | PR #43، c3f7b7b | EMBED live checks ما اتعملتش |
| P2-H | مطعم: VERIFIED (PR #44). حجوزات: اتدمج PR #51 (760bd5d) CI أخضر، ما اتسجلش في PHASE2_TASKS | frontend | 950df3c، 760bd5d | تسجيل الحجوزات في الملف مستني قرار |
| P2-I1 SV1/SV2 | VERIFIED PRELIMINARY | backend | p2d-flyway | بدون manifest/admin لحد P2-E |
| P2-G Wizard v2 | جزئي (frontend): PR #52 رسائل أخطاء بالعربي اتدمج | frontend | PR #52 | الـ wizard wiring على /apps لسه |
| platform foundation | اتدمج PR #49 (تعدد المنصات) | frontend | PR #49 | بدون |
| P2-F، P2-J، P2-N، P2-K، P2-O، P2-M | NOT OPENED (حسب الجدول) | حسب 0c | بدون | بدون |
| P2-L | NOT OPENED، release branch + secrets key rotation قبل أي عميل خارجي | backend/Owner | بدون | بدون كود |
| P2-I2 (دفع) وI3 وI4 | NOT OPENED، ممنوع كود دفع | الاتنين | بدون | بعد secrets وP2-E |
| source download | backend (PR #9) + frontend (PR #50) اتدمجوا | الاتنين | 058b9df، 9793379 | ما اتجربش لايف ضد backend حي |

## C. المفتوح في كل lane وطلبات الـ Architect
- Backend lane: قالب الحجوزات (الجانب Flutter خلص)، خط تسليم الويب (تخطيط تقني، مفيش قرار كبير اتاخد)، متابعة auto-deploy لـ PR #9.
- Frontend lane [relayed من الـ frontend agent 02:07]: تغيير الـ IA (الرئيسية للإمكانيات + تبويب "تطبيقاتي")، تحليل APP_FEATURES_INVALID بالـ regex (feature=/ref=)، تخطيط كتالوج CRM/ERP.
- طلبات معطلة من الـ Architect: مفيش عنده [relayed من الـ frontend]. الـ Architect role متعلّق.
- Owner: تجربة rollback للـ deploy وقرارات Section 15 (انظر D). تجربة rollback ما اتعملتش.
- قيود لسه ماشية: ممنوع merge على p2d-flyway إلا بقرار الـ coordinator الصريح، ممنوع كود دفع وsigning، ممنوع Neon production write، ممنوع push على mvp/sprint-1.

## D. الأسئلة المفتوحة (مستنية قرار الـ Owner)
- PLATFORM_VISION Section 15: 1 (أفكار أول تطبيقات بعد store/restaurant/bookings)، 2 (الفيتشر الثالث بعد calendar وservices)، 6 (backend للمنتجات المصدّرة قبل P2-O)، 8 (host مجاني للـ dashboard قبل P2-O)، 9 (دورة حياة حساب المدير). السؤال 7 اتجاوب 2026-12-01.
- PHASE2_TASKS Section 7: مزود الـ AI المجاني (قبل OS-DESIGN-AI). AGENT_TASKS Section 7: مفيش أسئلة مفتوحة من الـ backend.
- أرقام rate limit على login (ورقة DRAFT)، واستضافة ثابتة قبل أول عميل خارجي (P2-L).

## E. المخاطر
- الاستضافة: لابتوب الـ Owner (مؤقت، zero-cost). لو اللابتوب أو النت أو Funnel وقع، الموقع بيقع. مفيش host Java مجاني من غير كارت اتأكد. قبل أول عميل خارجي لازم host بحساب الـ Owner.
- Postgres الحي (Neon): الـ schema مطبقة، كل claim عن Postgres/Flyway "local, not CI" لحد ما postgres-lane يشتغل أخضر على HEAD الحالي. CI العادي بيشتغل على H2.
- فرع الـ deploy = p2d-flyway: أي push أخضر عليه بيتنشر خلال ~5 دقايق (P2-L بيفصل release branch). PR #9 نشره [unproven].
- JWT_SECRET: قيمته مش في أي ملف. حالة تدويره غير معروف. secrets key rotation مؤجل لـ P2-L.
- الـ tokens (أسماء وتواريخ بس): ffl-p2b-temp (GitHub، frontend repo فقط) ينتهي 2026-12-06 01:35 UTC ويتمسح عند الانتهاء. باقي tokens (binaa-laptop-deploy وdispatch) مسجلة في الحزمة السابقة، وحالتها دلوقتي غير معروف.
- الـ slots المتبقية (استضافة/Actions): غير معروف. billing الـ Actions رفض run قديم، الحالة الحالية غير معروفة؛ آخر runs اشتغلت عادي.
- غير مجرّب على حقيقة: زر "كود المصدر" ضد backend حي (والبيلدات القديمة مفيهاش zip)، الصفحات الداخلية مختبرة widget فقط، مفيش تجربة على جهاز حقيقي، بناء APK عبر Actions، إن job الـ plan في CI بيجرّب الحزم المتغيرة بس، rollback للـ deploy، restore من Neon branch.
- Exposure: docs الـ backend فيها استراتيجية/تسعير؛ الريبوين private، وأي نسخة public تحتاج scan كامل للـ docs والـ history.

## F. الصلاحيات الحالية
- الـ coordinator بيدمج PRs لـ main (frontend) وp2d-flyway (backend) بقرار صريح من الـ Owner بس. push على mvp/sprint-1 ممنوع. الـ auto-deploy من اللابتوب مسموح.
- ممنوع دايمًا: تعديل أي AT-/E2E-، تعديل vectors d5d94244، تعديل الـ 30 manifest (catalog_sha 883be152)، أي secret/token في الريبو أو الرسايل، SnapDeploy start/restart، history rewrite، ريبو عام، أي كارت أو تكلفة، كود دفع أو signing، Neon production write.
- الـ agents بيحطوا DONE-CLAIMED بس. VERIFIED من الـ coordinator بعد قرار الـ Owner. ملفات ps1 عند الـ Owner UTF-8 مع BOM.
- SMALL (pre-approved) بشروط Section 0 (B): Section 6 block (15 سطر max)، fails-before/passes-after أو docs، counts، من غير edits برا النطاق أو live write أو secret. BIG: schema، build pipeline، auth/tenancy، live deploy، وأي حاجة مش متأكد منها.

## G. آخر 10 قرارات (بالتاريخ، من review log في PHASE2_TASKS و8 في AGENT_TASKS ورسايل الـ Owner)
1. 2026-12-01 18:37 الـ Owner: Architect role متعلّق، الـ coordinator يمشّي Phase 2. [relayed]
2. 12-01 18:39-19:09 coordinator: VERIFIED لـ M4 وSTEP 4 وP2-D-ENFORCE (merge 44e585b).
3. 12-01 ~19:47 coordinator: P2-E VERIFIED PRELIMINARY (PR #43، c3f7b7b).
4. 12-01 coordinator: settings/build format = HYBRID (mapping داخلي {template, features} إلى blueprint).
5. 12-01 coordinator: P2-H مطعم VERIFIED (PR #44، 950df3c).
6. 12-01 20:54-23:42 coordinator: p2-dispatch-guard (PR #4) وP2-H batch 2 (PRs #5..#8) اتدمجوا في p2d-flyway.
7. 12-02 01:15 الـ Owner/parent: دمج PR #9 (backend، 058b9df) وPR #48 (flutter) وPR #47 (ui-platform-v2 إلى main). [relayed]
8. 12-02 01:08 الـ Owner: Firebase واحد على مستوى المنصة للـ notifications، ودفع كل عميل على حسابه هو (يتدخل مرة ويتخزن مشفّر). للتصميم المستقبلي فقط. [relayed]
9. 12-02 01:28 الـ parent: واجهة زر المصدر شغل الـ frontend، والتحقق اللايف مؤجل لأول build حقيقي جديد.
10. 12-02 02:02-02:05 الـ parent: دمج #49 ثم #50 ثم #52 ثم #51 بعد CI أخضر على main (النتائج في A).

## H. الخطوة الجاية المقترحة (بالترتيب)
1. نشر bundle ويب جديد من main (760bd5d) على app-builder-demo.pages.dev والتحقق من version.txt وmd5.
2. تسجيل قالب الحجوزات (PR #51) وخط المصدر في PHASE2_TASKS (بعد قرار الـ coordinator)، بنفس البايتات في الريبوين.
3. تغيير الـ IA في الـ frontend، وتحليل APP_FEATURES_INVALID.
4. خط تسليم الويب: تخطيط وتنفيذ الجزء اللي مش محتاج قرار كبير.
5. أول build حقيقي جديد للتحقق اللايف من زر المصدر وأن jar PR #9 شغال.
6. Owner: قرارات Section 15 (1 و2 و6 و8 و9)، ومزود الـ AI، وتجربة rollback.

## I. حالة Phase 2
- اتقفل (VERIFIED، بعضها بقرار coordinator مش Architect): P2-A، P2-B، P2-C (STEP 1/3/4)، P2-D كله، P2-D-ENFORCE، P2-H مطعم، design briefs.
- VERIFIED PRELIMINARY: P2-E، P2-I1 (SV1/SV2).
- اتدمج ومنتظر تسجيل رسمي: قالب الحجوزات (PR #51)، تعدد المنصات (PR #49)، زر المصدر (PR #50 + PR #9)، رسائل الأخطاء (PR #52).
- مفتوح: P2-G، P2-I (backend فقط).
- NOT OPENED: P2-F، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O، P2-I2..I4، وكل OS-* ما عدا اللي اتنفّذ جزئيًا (OS-16 حالته الرسمية غير معروف).
- ترتيب التنفيذ: PHASE2_TASKS Section 0c. لو الحزمة اختلفت مع الملفات، الملفات تكسب.
