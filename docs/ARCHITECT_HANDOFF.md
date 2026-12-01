إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED للمهام الكبيرة. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md؛ لو الحزمة اختلفت معاهم، الملفات تكسب وقول على الاختلاف. Phase 1 اتقفل (PHASE 1 CLOSED). Phase 2 شغالة حسب PHASE2_TASKS.md، وقواعد التوازي والمراجعة (Section 0) ملزمة. الـ coordinator بيعلّم المهام الصغيرة VERIFIED (pre-approved) بالشروط، وإنت بتراجع الكبيرة بس. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.
# ARCHITECT_HANDOFF (2026-12-01 15:40، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

> ملخص بس (حزمة تسليم محدثة 2026-12-01 حوالي 15:40 بتوقيت القاهرة، بطلب الـ Architect عن طريق الـ Owner). ما غيّرتش أي حالة في Section 6 أو 8 ولا في PHASE2_TASKS.md بسببه. أي قيمة مش متسجلة مكتوبة "غير معروف". [live] = اتقاس النهارده، [src] = من الملفات أو الريبو، [relayed] = من الـ coordinator أو الـ Owner، ما اتعادش قياسه هنا.

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-12-01 ~15:40 (القاهرة). الحالة وقت الكتابة؛ أي تغيير بعدها مش هنا.
- Backend (app-builder-backend) [live 15:35]: p2d-flyway = a825c266 (docs فقط؛ src وpom نفس 932b633). main = 927bf7f4 (R1، 2026-11-28، قبل كل كود Phase 2). mvp/sprint-1 = 4ee388af [src، من 11-30، ما اتعادش قياسه]. PR #1 مش متدمج. الـ HEAD الجديد بعد كوميت الحزمة في رد التسليم.
- Frontend (flutter-feature-library، main) [live 15:35]: HEAD = 5038bbdc (docs: sync PHASE2_TASKS). الـ production web = ef2fb24 على app-builder-demo.pages.dev [relayed، ما اتعادش قياسه].
- الـ live دلوقتي [live 15:29-15:35]: الـ backend شغال على لابتوب الـ Owner (تاسك BinaaBackend، بورت 8081) ومتاح بره عن طريق Tailscale Funnel على https://desktop-0q4spj5.tail0c872d.ts.net. الـ Worker binaa-api-proxy نسخة b3c349c9 (الرول باك fa97f39d) بيشاور على العنوان ده (اتعدّل 15:28 بموافقة الـ Owner 15:25).
- تحقق من بره عن طريق الـ Worker [live 15:29]: GET /api/v1/health = 200 {"status":"up"} (3 من 3)، preflight OPTIONS من app-builder-demo.pages.dev رجّع access-control-allow-origin بنفس الدومين، وlogin ببيانات غلط رجّع 401 INVALID_CREDENTIALS. مراقبة health على الـ Worker كل 5 دقايق شغالة من 15:30.
- النسخة الشغالة على اللابتوب: الـ commit والـ sha256 بتاع الـ jar غير معروف. الـ jar القديم 373ac9e ما بيشتغلش على schema v8 (V4 بيضيف app_id NOT NULL من غير default) [src]، فلازم تتأكد إن الشغال مبني من 932b633 أو كود main بعد merge. login الـ Owner الحقيقي وpreview tpl-store وعدد الصفوف 23/10/21 على الـ live لسه ما اتأكدوش [unproven].
- Neon: Flyway V2..V8 اتطبقوا على production يوم 11-30 ~04:00 من jar مبني من 932b633 (sha256 8dc28513f4fbd697b3a3532cd6cdd8c5fc314568a140abc33ba4b3b41aaf3437)، boot 45.708s على 1 CPU، history 1..8 success، الـ 12 فحص مطابقة. rollback: Neon branch pre-v2v8-migration-2026-11-30 (br-shy-wildflower-bgku2mtl، Expires = Never)؛ restore فعلي ما اتجرّبش [unproven]؛ فوقه PITR 6 ساعات.
- أتمتة الـ deploy (اتظبطت على اللابتوب 15:18-15:24 [live]): تاسك BinaaDeploy كل 5 دقايق بيسحب artifact اسمه binaa-backend من آخر run ناجح على فرع main (مؤقت، فرع الـ deploy لسه محتاج قرارك). dry-run 15:24: آخر run ناجح = رقم 8 على 927bf7f، والـ artifact binaa-backend مش موجود. يعني مفيش deploy تلقائي حصل ولا هيحصل لحد ما backend-ci.yml يترفع.
- backend-ci.yml: متجهز عند الـ coordinator وما اترفعش. الـ Owner قال "اصبر" 15:31 على الرفع وعلى أول deploy تلقائي. الـ workflows الحالية (test.yml بيرفع surefire-reports بس، وpostgres-lane.yml) ما بتطلّعش binaa-backend، فكوميت docs مش ممكن يتعمل منه deploy.
- SnapDeploy: واقف (FREE_HOURS_EXHAUSTED، بيتجدد 2026-12-23). ما بنبدأه ولا بنعمله restart، وفحوصات keep-alive القديمة اتلغت.
- تطابق الملفات (sha256 كامل، أسطر) [live 15:35، من الريبوين مباشرة، frontend main مقابل backend p2d-flyway]: AGENT_TASKS 774 سطر 28683f884cc020490835711ab73317fea02039130d0af00d44a060a9857677c0 (متطابق)؛ PHASE2_TASKS 492 سطر a380d4291ddc8a99d6a4ff484adac9fb5e92babfb69e7ca23661653f8d157589 (متطابق، المزامنة اتعملت 11-30 04:07)؛ PLATFORM_VISION 236 سطر 21c38413ce99097bbcdce2db6f7d434a94f0597743c63637afe22a220a55c78f (متطابق). ARCHITECT_HANDOFF: الـ sha في رد التسليم.
- الريبوين PRIVATE. مفيش history rewrite.

## B. جدول المهام
| id | الحالة | lane | آخر كوميت | شرط مفتوح |
|---|---|---|---|---|
| Phase 1 كله (FE، BE، LIVE، E2E، R2-*، R1) | VERIFIED / PASS، PHASE 1 CLOSED | الاتنين | بدون | بدون |
| P2-A Audit | VERIFIED | الاتنين | بدون كود | ملاحظات مسجلة |
| P2-B Manifest + capabilities | VERIFIED (SYNC 19) | frontend | d653e3d + 980218d | exempt list يتقلّص بس |
| P2-C Resolver | OPENED، BIG. STEP 1 vectors متجمدة (sha d5d94244، 57 vector). STEP 3 Java validator DONE-CLAIMED | backend + frontend (Dart) | 20086b5 | VERIFIED النهائي بعد CI أخضر. الـ validator "contract-tested" مش "authoritative" |
| P2-D part 1 (Flyway V1 + Postgres CI) | DONE-CLAIMED، BIG | backend | p2d-flyway | اتطبق على Neon (V1..V8)؛ مستني مراجعتك |
| P2-D step 1 (allow-list)، step 2 (V2 blueprints، V3 cascade) | DONE-CLAIMED | backend | p2d-flyway | V3 اتطبق على Neon (12 FK cascade) |
| P2-D batch 1 (app_id على 6 جداول، V4) | DONE-CLAIMED | backend | p2d-flyway | V4 اتطبق على Neon ومسح 21 صف ديمو |
| P2-D step 3 M1 (V5 app_managers) وM2 (manager login) | DONE-CLAIMED | backend | 703d1f1 | اختبار M1 اتعدّل بقرارك 17:25 (fixture بيزرع user_apps)، by-design |
| P2-D step 3 M3 (قايمة MANAGER للـ /store-admin/**) | DONE-CLAIMED | backend | p2d-flyway | بدون |
| P2-D step 4 S1 (secrets V6) | DONE-CLAIMED، PRELIMINARY | backend | p2d-flyway | تدوير المفتاح مؤجل لـ P2-L |
| P2-I1 SV1 (services V7) وSV2 (categories V8) | DONE-CLAIMED، PRELIMINARY (backend فقط) | backend | p2d-flyway | تحقق محلي مش CI |
| P2-D-ENFORCE | NOT OPENED، مطلوبة قبل أي عميل خارجي. خطة ورقية في Section 6 (PLAN ONLY) | backend | بدون | مستنية مراجعتك، تنفيذ ممنوع |
| P2-E، P2-F، P2-G، P2-H، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O | NOT OPENED | حسب Section 0c | بدون | P2-E spec عند lane الـ Flutter |
| P2-I2 (دفع) وP2-I3 وP2-I4 | NOT OPENED، ممنوع كود دفع | backend/frontend | بدون | بعد secrets store وP2-E |
| OS-* (12 بند) | NOT OPENED، BIG. OS-16 (embedded preview) اتنفّذ على الـ frontend (PR #28 إلى #31) | frontend | 83862dc | حالته الرسمية غير معروف |
| Design briefs (calendar، services، content، payments) | VERIFIED (pre-approved) | docs | PHASE2_TASKS Section 5 | بدون |
| AUTO-DEPLOY (CI artifact + سحب من اللابتوب) | مش في الملفات. شغل تشغيلي مش مهمة Phase 2 | backend + Owner | بدون (backend-ci.yml ما اترفعش) | محتاج قرارك: الموافقة على الملف وفرع الـ deploy |

## C. المفتوح في كل lane وطلبات الـ Architect
- Architect: (1) موافقتك على إضافة backend-ci.yml لريبو الـ backend وتحديد فرع الـ deploy (انظر E: main قديم). (2) تقرير ما بعد الـ boot قبل أي merge لـ PR #1: أرقام الـ Neon جاهزة (A)، وlogin الـ Owner وpreview لسه ما اتأكدوش على الـ live رغم إن الـ host رجع. (3) مراجعة المرجع C (ResolverContract + ResolverVectorsTest، 597 سطر). (4) مراجعة الـ BIG اللي DONE-CLAIMED (P2-D كله، SV1/SV2، خطة P2-D-ENFORCE، ورقة rate-limit). متكرر: (1) و(2).
- Backend lane: تحديد النسخة الشغالة على اللابتوب (sha/commit) وإثبات login وpreview على الـ live؛ مستني قرارك على (1) قبل ما يرفع الـ CI.
- Frontend lane: مستني P2-C Dart side. الـ canonical للـ 4 ملفات عندهم والمزامنة اتعملت.
- الـ Owner: (1) تأكيد merge PR #1 بعد تقرير الـ Architect. (2) قرار CI وفرع الـ deploy (قال "اصبر"). (3) أسئلة Section 15 البنود 7 و8 و9. (4) قرار الاستضافة الثابتة قبل أول عميل خارجي (P2-L). متكرر: (1) و(2).
- قيود لسه ماشية: ممنوع merge PR #1، P2-E، P2-D-ENFORCE تنفيذًا، أي BIG جديد، signing، كود دفع.

## D. الأسئلة المفتوحة (مستنية قرار الـ Owner)
- PLATFORM_VISION Section 15: 7 (نطاق الـ dashboard قبل P2-F)، 8 (الاستضافة المجانية للـ dashboard قبل P2-O)، 9 (دورة حياة حساب المدير). كمان 1 و2 و6.
- قرار CI: الريبوهات private. كوتا Actions على الحساب: غير معروف بالظبط، التأكيد بأمر الـ billing لسه ما اتعملش [unproven]. الـ Docker lane على اللابتوب هو المسار المضمون لحد كده.
- فرع الـ deploy: main (مؤقت في إعداد اللابتوب) ولا p2d-flyway ولا mvp/sprint-1. أي واحد منهم له تبعات (E).
- Section 7 في AGENT_TASKS: مفيش أسئلة من الـ backend. Section 7 في PHASE2_TASKS: مزود الـ AI المجاني (قبل OS-DESIGN-AI).
- Rate limit على app-auth وmanager-auth login: ورقة في Section 6 (DRAFT)، الأرقام النهائية في P2-L مع الـ Owner.

## E. المخاطر
- فرع الـ deploy: backend main = 927bf7f4 (11-28) ومفيهوش V2..V8 ولا كود Phase 2. لو الأتمتة بتسحب من main وrun ناجح على main عمل artifact، هتشغّل كود قديم على schema v8 وتوقّع الـ live. mvp/sprint-1 (4ee388af) كمان قديم وغير متحقق منه. الـ deploy لازم يتربط بـ p2d-flyway أو main بعد merge PR #1. ده السبب إن الـ CI مستني قرارك.
- التحقق الصحي في deploy-binaa.ps1: بيعمل health check بعد الـ restart وبيسجّل فشل [src من السكريبت]؛ rollback تلقائي للـ jar القديم: غير معروف، ما اتجرّبش.
- الاستضافة: لابتوب الـ Owner (قرار مؤقت، zero-cost، لحد P2-L). لو اللابتوب اتقفل أو الإنترنت وقع أو Funnel وقع، الموقع بيقع. العنوان الثابت = Tailscale Funnel بدل trycloudflare. قبل أول عميل خارجي لازم host مدفوع بحساب الـ Owner. Clever Cloud (11-30) و Render وKoyeb وNorthflank وalwaysdata وغيرهم: كارت أو credits مطلوبة؛ مفيش host Java مجاني من غير كارت اتأكد.
- الـ schema v8 على Neon: أي host لازم يشغّل 932b633 أو كود main بعد merge. V4 مسح 21 صف ديمو (الرجوع من branch pre-v2v8، ما اتجرّبش restore).
- الـ boot على 1 CPU أخذ 45.7s (Flyway 28s). على اللابتوب الحقيقي: غير معروف. JWT_SECRET على اللابتوب في الـ config المحلي (مش في الريبو)؛ قيمته مش معروفة لنا.
- لا CI فعلي مثبت على الكود الحالي: آخر CI أخضر على 20086b5 (public وقتها). 703d1f1 وكل بعده ما اتجرّبش على CI. الاختبارات المحلية (Docker lane) مش CI.
- Exposure: الـ deep scan لقى استراتيجية/تسعير/منافسين في docs الـ backend. الريبوين private. أي نسخة public لازم scan كامل للـ docs والـ history الأول.
- الـ tokens (أسماء وتواريخ انتهاء بس): binaa-laptop-deploy (fine-grained، ريبو app-builder-backend بس، اتعمل 2026-12-01 بمدة 90 يوم، متخزن على اللابتوب بـ DPAPI، تاريخ الانتهاء بالظبط غير معروف)؛ binaa-backend-dispatch-ft5 (2026-12-28)، binaa-laptop-dispatch (2026-12-29)، ffl-p2b-temp (2026-12-06) [relayed من قايمة الـ Owner، ما اتعادش قياسها]. Cloudflare: مفيش API token حاليًا (الـ Worker اتعدّل من الـ dashboard). باقي slots: غير معروف.
- غير مجرّب على حقيقة: login/preview بعد V8 على الـ live، restaurant/bookings preview، تعدد الأجهزة، ciphertext الـ secrets في row فعلي، restore من الـ branch، أول deploy تلقائي end-to-end.

## F. الصلاحيات الحالية
- الـ Owner: go على Neon (نُفّذ 11-30)، وافق 12-01 15:25 على تعديل upstream الـ Worker (اتنفّذ)، وقال "اصبر" 15:31 على رفع backend-ci.yml وأول deploy تلقائي. push لـ p2d-flyway بس للـ backend، والـ tokens مؤقتة (mint-use-delete، 401). push لـ mvp/sprint-1 ممنوع.
- ممنوع لحد قرار صريح: merge PR #1/#23/#25 (بعد تقرير الـ Architect وتأكيد الـ Owner بس)، رفع backend-ci.yml، أول deploy تلقائي، P2-E، P2-D-ENFORCE تنفيذًا، P2-F، BIG جديد، test hooks في production، تغيير كود production من غير حكم Architect، history rewrite، ريبو عام، أي كارت أو تكلفة (حتى $1)، لمس BB_ENV/Codespaces، role أو reset في Neon، wallet repo، تعديل PLATFORM_VISION، signing (OFF) وكود دفع.
- ممنوع دايمًا: تعديل أي AT-/E2E-، تعديل vectors d5d94244، أي secret/token في الريبو أو الرسايل، SnapDeploy start/restart، حاوية booking-system-8b270.
- الـ agents بيحطوا DONE-CLAIMED بس. VERIFIED للـ BIG من الـ Architect بس.
- SMALL (pre-approved): VERIFIED (pre-approved) بشروط Section 0 (B): Section 6 block (15 سطر max)، اختبار fails-before/passes-after أو docs، counts، من غير edits برا النطاق أو live write أو secret.
- BIG: schema، build pipeline، auth/tenancy، live deploy، P2-B..P2-I وP2-N وP2-O، وأي حاجة مش متأكد منها. كل BIG عليه خطة 15 سطر max وبلوك Evidence واحد.

## G. آخر 10 قرارات
1. 11-29 22:00 الـ Owner: zero-cost أثناء التطوير؛ من يوم الإطلاق backend مدفوع بحساب الـ Owner. [relayed]
2. 11-29 ~23:56 الـ Architect: canonical للـ 4 ملفات = ريبو الـ frontend. [relayed]
3. 11-30 03:36 الـ Owner: استثناء "Cloudflare الـ host الوحيد" لاستضافة الـ backend فقط (host مجاني من غير كارت، الريبو private). [relayed]
4. 11-30 03:47 الـ Owner: go على Neon لـ go-plan v2.5. [relayed]
5. 11-30 04:02 الـ coordinator: docs لـ p2d-flyway بس، mvp/sprint-1 ما يتلمسش، PR #1 unmerged لحد تقرير الـ Architect وتأكيد الـ Owner. [relayed]
6. 11-30 04:00 اتنفّذ go: V2..V8 على Neon، العملية اتقفلت بعد الفحص (A).
7. 11-30 ~10:09 تقرير للـ Owner: الـ migration نضيفة، الموقع واقف، مفيش host مجاني من غير كارت. [relayed]
8. 12-01 ~05:30-05:50: الـ backend يفضل على اللابتوب كسيرفر مؤقت؛ الخطة: CI على GitHub بيطلّع artifact واللابتوب يسحبه. أول سؤالين للـ Architect: الموافقة على ملف الـ CI وفرع الـ deploy. [src، محادثة الـ Owner]
9. 12-01 15:18-15:24 الـ Owner نفّذ التظبيط على اللابتوب: توكن binaa-laptop-deploy، تاسك BinaaDeploy، Tailscale Funnel. [live]
10. 12-01 15:25 الـ Owner "تمام": تعديل upstream الـ Worker على العنوان الثابت (اتنفّذ 15:28)، و15:31 "اصبر": تجميد رفع الـ CI وأول deploy. [src، محادثة الـ Owner]

## H. الخطوة الجاية المقترحة (بالترتيب)
1. Architect: قرار فرع الـ deploy (الأمان: p2d-flyway أو main بعد merge، مش main الحالي) والموافقة على backend-ci.yml.
2. Backend lane: تحديد sha النسخة الشغالة على اللابتوب، وإثبات login الـ Owner وpreview tpl-store وأرقام 23/10/21 عبر الـ Worker.
3. تقرير الـ Architect (A + الـ 12 فحص + history + إثبات login وpreview)، وبعده تأكيد الـ Owner.
4. بعد التأكيد: merge PR #1، وبعده git diff 932b633 على src وpom لازم يطلع فاضي.
5. بعد موافقة الـ Owner: رفع backend-ci.yml، وأول deploy تلقائي بتجربة كاملة والـ Owner قاعد قدام اللابتوب.
6. Architect: مراجعة المرجع C، ثم الـ BIG اللي DONE-CLAIMED (P2-D، SV1/SV2، خطة P2-D-ENFORCE، ورقة rate-limit)، وP2-C STEP 3.
7. Owner: قرار CI، أسئلة Section 15 (7 و8 و9)، مزود AI المجاني، حل ثابت للاستضافة قبل P2-L.

## I. حالة Phase 2
- اتقفل (VERIFIED): P2-A، P2-B، 4 design briefs.
- DONE-CLAIMED (مستني مراجعتك): P2-D (part 1، step 1، step 2، batch 1، M1..M3، S1 PRELIMINARY)، P2-I1 SV1 وSV2 (PRELIMINARY)، P2-C STEP 3.
- مفتوح: P2-C (STEP 1 متجمد، Dart side على الـ frontend)، P2-I (backend فقط).
- NOT OPENED: P2-E، P2-F، P2-G، P2-H، P2-I2..I4، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O، P2-D-ENFORCE، وكل OS-* (OS-16 اتنفّذ على الـ frontend، حالته الرسمية غير معروف).
- جدول PHASE2_TASKS Section 1 لسه بيقول NOT OPENED لبعض الصفوف. ما اتعدّلش؛ الحالة الفعلية في بلوكات Evidence Section 6.
- ترتيب التنفيذ: PHASE2_TASKS Section 0c. المرجع الوحيد AGENT_TASKS.md وPHASE2_TASKS.md، ولو الحزمة اختلفت معاهم الملفات تكسب.
