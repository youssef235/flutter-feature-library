# ARCHITECT_HANDOFF (2026-11-30 04:05، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED للمهام الكبيرة. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md؛ لو الحزمة اختلفت معاهم، الملفات تكسب وقول على الاختلاف. Phase 1 اتقفل (PHASE 1 CLOSED). Phase 2 شغالة حسب PHASE2_TASKS.md، وقواعد التوازي والمراجعة (Section 0) ملزمة. الـ coordinator بيعلّم المهام الصغيرة VERIFIED (pre-approved) بالشروط، وإنت بتراجع الكبيرة بس. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

> ملخص بس (حزمة تسليم محدثة 2026-11-30 حوالي 04:05 بتوقيت القاهرة، بطلب الـ Architect عن طريق الـ Owner). ما غيّرتش أي حالة في Section 6 أو 8 ولا في PHASE2_TASKS.md بسببه. أي قيمة مش متسجلة مكتوبة "غير معروف". [live] = اتقاس الليلة، [src] = من الملفات، [relayed] = من الـ coordinator أو lane تانية أو الـ Owner، ما اتعادش قياسه هنا.

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-11-30 ~04:05 (القاهرة). حزمة بطلب الـ Owner/Architect (03:49). الحالة وقت الكتابة؛ أي تغيير بعدها مش هنا.
- Frontend (flutter-feature-library، main): HEAD = b26a9783 [live 04:04]. آخر كوميتات الكود زي ما هي في AGENT_TASKS؛ الـ production web = ef2fb24 على app-builder-demo.pages.dev (آخر deploy، OS-16) [relayed، ما اتعادش قياسه].
- Backend (app-builder-backend) [live 04:04]: p2d-flyway = 892e2b07 (docs فقط؛ src وpom نفس 932b633). main = 927bf7f4 (R1). mvp/sprint-1 = 4ee388af. PR #1 مش متدمج.
- نتيجة go الـ Neon (نُفّذ 04:00-04:01 من sandbox مش من اللابتوب): Flyway طبّق V2..V8 على Neon الـ production من jar مبني من 932b633 (sha256 8dc28513f4fbd697b3a3532cd6cdd8c5fc314568a140abc33ba4b3b41aaf3437، غير jar البروفة لأن البناء مش reproducible). الـ boot "Started in 45.708 seconds" (تعدّى checkpoint الـ 45s بـ 0.7s على sandbox بـ 1 CPU، تحت حد الـ 120s). الستة جداول قبل = (10,3,1,1,0,6) مطابق للبروفة، بعد V4 = 0 كلهم؛ users 23 / user_apps 10 / app_builds 21 / app_keystores 0 بدون تغيير؛ history 1..8 كلها success=t؛ الـ 12 فحص = 12,0,"1,2,3,4,5,6,7,8",1,1,1,3,2,1,1,1,6 مطابقة. بعدها العملية اتقتلت. السجل: /downloads/mig-boot-932b633.log (workspace).
- Rollback artifact قبل البوت: Neon branch pre-v2v8-migration-2026-11-30 (id br-shy-wildflower-bgku2mtl، من production، Expires = Never، اتعمل 03:53). الـ counts عليه = production قبل البوت. restore فعلي ما اتجرّبش [unproven]. فوقه PITR 6 ساعات.
- الـ live دلوقتي: مفيش backend شغال. اللابتوب مقفول والـ jar القديم 373ac9e واقف؛ الموقع واقف. Worker binaa-api-proxy لسه على upstream القديم (ما اتلمسش). health عبر الـ Worker، login الـ Owner، preview tpl-store: مؤجلة لحد ما يتوفر host عام (مش متخطّاة).
- الريبوين PRIVATE. مفيش history rewrite.
- تطابق الملفات (sha256 كامل، أسطر) [live 04:03، من الريبوين مباشرة، frontend main مقابل backend p2d-flyway]:
  AGENT_TASKS 774 سطر 28683f884cc020490835711ab73317fea02039130d0af00d44a060a9857677c0 (متطابق)؛ PLATFORM_VISION 236 سطر 21c38413ce99097bbcdce2db6f7d434a94f0597743c63637afe22a220a55c78f (متطابق)؛ PHASE2_TASKS مختلف: frontend 481 سطر f049bcf1a13e7a9fd51dc833ce074f0c0de44ca20a2d52380dd26263c5933fdb، backend 492 سطر a380d4291ddc8a99d6a4ff484adac9fb5e92babfb69e7ca23661653f8d157589 (الـ backend فيه 11 سطر زيادة: بلوك بروفة PG 18 v5؛ مزامنته للـ frontend الـ canonical لسه). ARCHITECT_HANDOFF: sha الملف ده في رد التسليم.

## B. جدول المهام
| id | الحالة | lane | آخر كوميت | شرط مفتوح |
|---|---|---|---|---|
| Phase 1 كله (FE، BE، LIVE، E2E، R2-*، R1) | VERIFIED / PASS، PHASE 1 CLOSED | الاتنين | بدون | بدون |
| P2-A Audit | VERIFIED | الاتنين | بدون كود | ملاحظات مسجلة |
| P2-B Manifest + capabilities | VERIFIED (SYNC 19) | frontend | d653e3d + 980218d | exempt list يتقلّص بس |
| P2-C Resolver | OPENED، BIG. STEP 1 vectors متجمدة (sha d5d94244، 57 vector). STEP 3 Java validator DONE-CLAIMED (قبله Architect محليًا 15:04، VERIFIED النهائي بعد CI أخضر) | backend + frontend (Dart) | 20086b5 | CI ما اتجرّبش على الـ push ده. الـ validator "contract-tested" مش "authoritative" |
| P2-D part 1 (Flyway V1 + Postgres CI) | DONE-CLAIMED، BIG | backend | p2d-flyway | اتطبق على Neon 04:01 (V1..V8، شوف A)؛ مستني مراجعتك |
| P2-D step 1 (allow-list)، step 2 (V2 blueprints، V3 cascade) | DONE-CLAIMED | backend | p2d-flyway | V3 اتطبق على Neon (12 FK cascade مطابقة) |
| P2-D batch 1 (app_id على 6 جداول، V4) | DONE-CLAIMED | backend | p2d-flyway | V4 اتطبق على Neon ومسح 21 صف ديمو (بروفة مطابقة) |
| P2-D step 3 M1 (V5 app_managers) وM2 (manager login) | DONE-CLAIMED | backend | 703d1f1 | اختبار M1 اتعدّل بقرارك 17:25 (fixture بيزرع user_apps)، by-design، مش AT-/E2E- |
| P2-D step 3 M3 (قايمة MANAGER للـ /store-admin/**) | DONE-CLAIMED (approved 14:32 [relayed]) | backend | p2d-flyway | بدون |
| P2-D step 4 S1 (secrets V6) | DONE-CLAIMED، PRELIMINARY | backend | p2d-flyway | تدوير المفتاح مؤجل لـ P2-L |
| P2-I1 SV1 (services V7) وSV2 (categories V8) | DONE-CLAIMED، PRELIMINARY (backend فقط، مفيش SV3) | backend | p2d-flyway | تحقق محلي مش CI |
| P2-D-ENFORCE | NOT OPENED، مطلوبة قبل أي عميل خارجي. خطة ورقية مسجّلة في Section 6 (PLAN ONLY، ما اتعلّمتش VERIFIED) | backend | بدون | مستنية مراجعتك، تنفيذ ممنوع |
| P2-E، P2-F، P2-G، P2-H، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O | NOT OPENED | حسب Section 0c | بدون | P2-E spec اتحوّلت لـ lane الـ Flutter |
| P2-I2 (دفع) وP2-I3 وP2-I4 | NOT OPENED، ممنوع كود دفع | backend/frontend | بدون | بعد secrets store وP2-E |
| OS-* (12 بند) | NOT OPENED، BIG. OS-16 (embedded preview) اتنفّذ على الـ frontend (PR #28 إلى #31) | frontend | 83862dc | حالته الرسمية: غير معروف (مش في PHASE2_TASKS الـ backend) |
| Design briefs (calendar، services، content، payments) | VERIFIED (pre-approved) | docs | PHASE2_TASKS Section 5 | بدون |

## C. المفتوح في كل lane وطلبات الـ Architect
- Architect: (1) تقرير ما بعد الـ boot (قبل أي merge لـ PR #1): أرقام الخطوة 4، الـ 12 فحص، حالة history، وإثبات login وpreview. الأرقام الأولى جاهزة في A؛ login وpreview مؤجلين لحد host عام. (2) مراجعة المرجع C (ResolverContract + ResolverVectorsTest، 597 سطر): جاهز عند الـ coordinator، مش شرط go، بيتبعت بعد المراجعة الحالية. A (migrations V1..V8) وB (RouteClassPolicy) اتبعتوا؛ B نضيف بدون finding بيمنع go (ملاحظة P2-L: مفيش revocation لـ admin token بعد حذف الصف). (3) مراجعة الـ BIG اللي DONE-CLAIMED (P2-D كله، SV1/SV2، خطة P2-D-ENFORCE، ورقة rate-limit).
- Backend lane: نفّذ go-plan v2.5 (ملخص في A). مستني: استضافة عامة للكود عشان الـ login/preview/Worker يتأكدوا. الـ migration اتطبقت فالـ jar القديم 373ac9e ما بيشتغلش على الـ schema (V4 بيضيف app_id NOT NULL من غير default).
- Frontend lane: مستني P2-C Dart side. الـ canonical للـ 4 ملفات عندهم؛ مزامنة PHASE2_TASKS من الـ backend لسه (بلوك PG 18 v5).
- الـ Owner: (1) قرار الاستضافة (كوبون Clever Cloud أو دفع أو بديل: مفيش مضيف Java مجاني من غير كارت اتأكد). (2) تأكيد merge PR #1 بعد تقرير الـ Architect. (3) قرار CI. (4) أسئلة Section 15 البنود 7 و8 و9. (5) JWT_SECRET على الـ Codespace (مش مستخدم دلوقتي).
- قيود لسه ماشية: ممنوع merge PR #1، P2-E، P2-D-ENFORCE تنفيذًا، أي BIG جديد، signing، كود دفع. الأرشفة وتنضيف origin القديم: متكرر ولسه.

## D. الأسئلة المفتوحة (مستنية قرار الـ Owner)
- PLATFORM_VISION Section 15: 7 (نطاق الـ dashboard قبل P2-F)، 8 (الاستضافة المجانية للـ dashboard قبل P2-O)، 9 (دورة حياة حساب المدير: مين بيعمله، إزاي أول password يوصل للعميل، reset). كمان 1 و2 و6 (أفكار تطبيقات، ثالث feature، backend للمنتجات المصدّرة).
- قرار CI: الريبوهات private وملهاش دقايق Actions مجانية؛ الـ Docker lane على لابتوب الـ Owner هو المسار الحالي. أي مسار عام (history rewrite أو repo كود فقط) محتاج قرار صريح.
- أنهي ريبو canonical للـ 4 ملفات: اتحسم (frontend، relayed) واتزامن الـ backend. مفيش سؤال مفتوح هنا.
- Section 7 في AGENT_TASKS: مفيش أسئلة من الـ backend. Section 7 في PHASE2_TASKS: مزود الـ AI المجاني (قبل OS-DESIGN-AI).
- اتجاوبوا: تكلفة AI (مجاني)، credentials المتاجر (إرشاد بس)، iOS (على جهاز العميل)، التسعير (لاحقًا)، التحصيل (يدوي + أونلاين)، أسئلة M3 وتدوير المفتاح وSV وservices/catalog (14:32).
- Rate limit على app-auth وmanager-auth login: ورقة one-pager مسجّلة في Section 6 (DRAFT). أجاب الـ Architect: الأرقام مقترحة والنهائي في P2-L مع الـ Owner؛ CF-Connecting-IP غير مؤكد ويتقاس في P2-L. لسه BIG ومش مفتوح.

## E. المخاطر
- مفيش host للـ backend: الموقع واقف. اللابتوب مقفول. Clever Cloud اتجرّب 03:48: الحساب بـ €0.00 free credits وبدون payment method (تحذير suspension)، فاتمسح الـ app app-builder-backend بعد حوالي 3 دقايق (التكلفة أقل من سنت، غير معروف بالظبط). Zeabur بتقفل، Render وKoyeb وNorthflank وalwaysdata بتطلب كارت أو hold، Fly/Railway/Back4app مش مناسبين [src: مصادر في تقرير الـ coordinator]. SnapDeploy واقفة لحد 2026-12-23، ما نبدأهاش.
- الـ schema v8 على Neon: أي host لازم يشغّل 932b633 أو كود main بعد merge، مش 373ac9e. mvp/sprint-1 (HEAD 4ee388af) الكود عليه غير متحقق منه الليلة، فما يتشغّلش على الـ schema الحالي قبل مراجعة. ممنوع تشغيل اللابتوب بالـ jar القديم. أي auto-deploy من webhook على mvp/sprint-1 لو اتوصل بـ host جديد هيشغّل كود قديم على schema جديد، فلازم الـ deploy يتربط بـ p2d-flyway أو main بعد merge.
- V4 مسح 21 صف ديمو (6 جداول). الرجوع: branch pre-v2v8-migration-2026-11-30 (ما اتجرّبش restore). الـ rollback ما فيهوش pg_dump لأن الـ pg_dump 18 مش متاح في الـ sandbox (عنده 14.24).
- الـ boot على 1 CPU أخذ 45.7s (Flyway 28s). على host حقيقي: غير معروف. JWT_SECRET: البوت استخدم secret عشوائي مؤقت اتمسح؛ الـ vault فيه JWT_SECRET بتاع اللابتوب (write-only). متغيرات تانية للـ host الجديد: DB_URL/DB_USER/DB_PASSWORD (من Neon console)، ALLOWED_ORIGINS وAPI_BASE_URL (القيم المقترحة [unproven])، GITHUB_DISPATCH_TOKEN وGITHUB_WEBHOOK_SECRET (في الـ vault).
- الـ Worker binaa-api-proxy: تغيير الـ upstream لسه بيحتاج موافقة الـ Owner وتوكن Cloudflare مؤقت (مش اتطلب).
- لا CI فعلي: الـ private repos ملهاش Actions minutes. آخر CI أخضر على 20086b5 (public وقتها). 703d1f1 وكل بعده ما اتجرّبش على CI. الاختبارات المحلية (Docker lane) مش CI.
- Exposure: الـ deep scan لقى استراتيجية/تسعير/منافسين في docs الـ backend. الريبوين private. أي نسخة public لازم scan كامل للـ docs والـ history الأول.
- الـ tokens (أسماء وتواريخ بس): binaa-backend-dispatch-ft5 (2026-12-28)، binaa-laptop-dispatch (2026-12-29)، ffl-p2b-temp (2026-12-06) [relayed من قائمة الـ Owner]. tmp-mig-read9 اتعمل واتحذف الليلة، 401 متأكد. الـ backend lane ما فيهوش token دايم. باقي slots: غير معروف.
- غير مجرّب على حقيقة: login/preview بعد V8 على Neon، restaurant/bookings preview، تعدد الأجهزة، ciphertext الـ secrets في row فعلي، restore من الـ branch.

## F. الصلاحيات الحالية
- الـ Owner أعطى go على Neon لنطاق go-plan v2.5 (رسالته 03:47، relayed عن طريق الـ coordinator) وعدّل إنه مش هيقعد على اللابتوب: التنفيذ كله من sandbox وhost أونلاين مجاني لحد deploy الإنتاج. اتنفّذ (A). push لـ p2d-flyway بس، والـ tokens مؤقتة (mint-use-delete، 401). push لـ mvp/sprint-1 ممنوع من غير قرار.
- ممنوع لحد قرار صريح: merge PR #1/#23/#25 (بعد تقرير الـ Architect وتأكيد الـ Owner بس)، P2-E، P2-D-ENFORCE تنفيذًا، P2-F، BIG جديد، test hooks في production، تغيير كود production من غير حكم Architect، history rewrite، ريبو عام، أي كارت أو تكلفة (حتى $1) أو ADD PAYMENT METHOD، لمس BB_ENV/Codespaces أو Codespace جديد، role أو reset في Neon، تغيير web base URL، wallet repo، تعديل PLATFORM_VISION، signing (OFF) وكود دفع.
- ممنوع دايمًا: تعديل أي AT-/E2E-، تعديل vectors d5d94244، أي secret/token في الريبو أو الرسايل، SnapDeploy start/restart، حاوية booking-system-8b270، LinkedIn بدون yes.
- الـ agents بيحطوا DONE-CLAIMED بس. VERIFIED للـ BIG من الـ Architect بس.
- SMALL (pre-approved): VERIFIED (pre-approved) بشروط Section 0 (B): Section 6 block (15 سطر max)، اختبار fails-before/passes-after أو docs، counts، من غير edits برا النطاق أو live write أو secret.
- BIG: schema، build pipeline، auth/tenancy، live deploy، P2-B..P2-I وP2-N وP2-O، وأي حاجة مش متأكد منها. كل BIG عليه خطة 15 سطر max وبلوك Evidence واحد.

## G. آخر 10 قرارات (2026-11-29 إلى 2026-11-30، [relayed])
1. 11-29 22:00 الـ Owner: zero-cost أثناء التطوير؛ من يوم الإطلاق backend مدفوع يشتريه الـ Owner بنفسه.
2. 11-29 ~23:56 الـ Architect: canonical للـ 4 ملفات = ريبو الـ frontend.
3. 11-30 00:39 الـ Architect: 932b633 يختلف عن 5e65466 بملفين docs فقط (مقبول)؛ أوامر النسخة المؤقتة مش محتاجة go (الـ go = Neon).
4. 11-30 ~03:15 الـ Owner شغّل بروفة Docker v5 على PG 18: V2..V8 success، boot 22.5s، الستة جداول 10>0 و3>0 و1>0 و1>0 و0>0 و6>0، الـ 12 فحص مطابقة (بلوك Evidence في PHASE2_TASKS Section 6).
5. 11-30 03:36 الـ Owner (voice note): استثناء من "Cloudflare الـ host الوحيد" لاستضافة الـ backend فقط، host مجاني من غير كارت، الريبو يفضل private.
6. 11-30 03:47 الـ Owner: go على Neon لـ go-plan v2.5 + مفيش حاجة تشتغل من اللابتوب، والـ Architect يتبلّغ بالانتقال لـ host أونلاين مجاني.
7. 11-30 03:48 الـ Architect: مرجع B (RouteClassPolicy) نضيف؛ كل شروط ما قبل الـ go اتقفلت؛ تقرير ما بعد الـ boot مطلوب قبل أي merge لـ PR #1.
8. 11-30 03:50 الـ coordinator (محمي، قابل للعكس): حذف app Clever Cloud (حساب بـ €0 credits)، وموافقة على Neon branch كـ rollback بديل للـ dump (مفيش laptop).
9. 11-30 04:00 اتنفّذ go: Flyway V2..V8 اتطبقوا على Neon (تفاصيل A)، والعملية اتقتلت بعد الفحص.
10. 11-30 04:02 الـ coordinator: docs لـ p2d-flyway بس، mvp/sprint-1 ما يتلمسش، PR #1 يفضل unmerged لحد تقرير الـ Architect وتأكيد الـ Owner.

## H. الخطوة الجاية المقترحة (بالترتيب)
1. الـ Owner: قرار استضافة الـ backend (كوبون Clever Cloud، أو دفع بإرادته، أو بديل). من غيرها الموقع واقف والـ login/preview مش هيتأكدوا.
2. بعد host: deploy من p2d-flyway (932b633 أو 892e2b0، نفس src)، ضبط env (قايمة في E)، health، تغيير upstream الـ Worker بموافقة الـ Owner وتوكن Cloudflare مؤقت، health عبر الـ Worker.
3. login الـ Owner الحقيقي + preview tpl-store عبر الـ Worker + users/user_apps/app_builds = 23/10/21، وبعدها تقرير الـ Architect (A + الـ 12 فحص + history + الإثبات).
4. بعد تقرير الـ Architect وتأكيد الـ Owner: merge PR #1، وبعده git diff 932b633 على src وpom لازم يطلع فاضي.
5. Architect: مراجعة المرجع C، ثم الـ BIG اللي DONE-CLAIMED (P2-D، SV1/SV2، خطة P2-D-ENFORCE، ورقة rate-limit)، وP2-C STEP 3.
6. مزامنة PHASE2_TASKS بين الريبوين (بلوك v5). الأرشفة وتنضيف origin القديم.
7. Owner: قرار CI، أسئلة Section 15 (7 و8 و9)، مزود AI المجاني، حل ثابت للاستضافة قبل P2-L.

## I. حالة Phase 2
- اتقفل (VERIFIED): P2-A، P2-B، 4 design briefs.
- DONE-CLAIMED (مستني مراجعتك): P2-D (part 1، step 1، step 2، batch 1، M1..M3، S1 PRELIMINARY)، P2-I1 SV1 وSV2 (PRELIMINARY)، P2-C STEP 3 (قبلته محليًا، VERIFIED النهائي بعد CI).
- مفتوح: P2-C (STEP 1 متجمد، Dart side على الـ frontend)، P2-I (backend فقط).
- NOT OPENED: P2-E (spec عند lane الـ Flutter)، P2-F، P2-G، P2-H، P2-I2..I4، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O، P2-D-ENFORCE، وكل OS-* (OS-16 اتنفّذ على الـ frontend، حالته الرسمية غير معروف).
- جدول PHASE2_TASKS Section 1 لسه بيقول NOT OPENED لبعض الصفوف (P2-F وغيره). ما اتعدّلش؛ الحالة الفعلية في بلوكات Evidence Section 6.
- ترتيب التنفيذ: PHASE2_TASKS Section 0c. المرجع الوحيد AGENT_TASKS.md وPHASE2_TASKS.md، ولو الحزمة اختلفت معاهم الملفات تكسب.
