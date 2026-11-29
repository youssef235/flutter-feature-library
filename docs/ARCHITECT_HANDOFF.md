إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED للمهام الكبيرة. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md؛ لو الحزمة اختلفت معاهم، الملفات تكسب وقول على الاختلاف. Phase 1 اتقفل (PHASE 1 CLOSED). Phase 2 شغالة حسب PHASE2_TASKS.md، وقواعد التوازي والمراجعة (Section 0) ملزمة. الـ coordinator بيعلّم المهام الصغيرة VERIFIED (pre-approved) بالشروط، وإنت بتراجع الكبيرة بس. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

> ملخص بس (حزمة تسليم 2026-11-29 حوالي 14:30 بتوقيت القاهرة). ما غيّرتش أي حالة في Section 6 أو 8 ولا في PHASE2_TASKS.md بسببه. أي قيمة مش متسجلة مكتوبة "غير معروف". [live] = اتقاس النهارده، [src] = من الملفات، [relayed] = من الـ coordinator.

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-11-29 ~14:30 (القاهرة).
- Frontend (flutter-feature-library، main): آخر كوميتات على الصفحة الأولى كلها docs (آخرها 80abd6e، docs: SV2 evidence). آخر كود معروف: 980218d (PR #21)، قبله d653e3d (PR #20). كوميتات كود أحدث لشغل الواجهة (الشاشات الكبيرة): غير معروف.
- Backend (app-builder-backend): mvp/sprint-1 HEAD = 159c18a (docs). آخر كوميت كود/اختبار عليه: cd39577 (StoreBannerTest) [src]. فرع جانبي p2d-flyway HEAD = 08800aa [live 14:26]، PR #1 مفتوح من غير merge (عنوانه DO NOT MERGE): https://github.com/youssef235/app-builder-backend/pull/1
- الـ live: الـ backend بيشتغل من jar مبني من 373ac9e على لابتوب الـ Owner (port 8081، Neon PostgreSQL 18.7) ورا Worker binaa-api-proxy.ynader2017.workers.dev. Health = {"status":"up"} 200 [live 13:47]. الـ jar ما اتغيّرش من Phase 2 (ولا كود p2d-flyway اتنشر).
- الـ push: كل شغل الـ backend الجديد على p2d-flyway بس، مفيش merge ولا deploy ولا restart ولا لمس Neon الحية.
- الـ 4 ملفات (AGENT_TASKS وPHASE2_TASKS وPLATFORM_VISION وARCHITECT_HANDOFF) متطابقين في الريبوين بنفس الـ sha، والـ frontend هو canonical. الـ sha في رد التسليم.

## B. جدول المهام
| id | الحالة | lane | آخر كوميت | شرط مفتوح |
|---|---|---|---|---|
| Phase 1 كله (FE، BE، LIVE، E2E-1..10، R2-*، R1) | VERIFIED / PASS، PHASE 1 CLOSED | الاتنين | بدون | بدون |
| P2-A Audit | VERIFIED | backend+frontend | بدون كود | ملاحظات مسجلة |
| P2-B Manifest + capabilities | VERIFIED (SYNC 19) | frontend | d653e3d + 980218d | exempt list في feature-dod-baseline.json يتقلّص بس |
| P2-C Resolver | NOT OPENED (الجدول)؛ حالة التنفيذ غير معروف | frontend | غير معروف | vectors لـ schema_version 1 لسه |
| P2-D part 1 (Flyway V1 + Postgres CI) | DONE-CLAIMED، BIG، مستني Architect (صف الجدول لسه NOT OPENED، ما اتعدّلش) | backend | p2d-flyway | Flyway على الـ live بعد pg_dump rehearsal + go |
| P2-D part 2 step 1 (allow-list، 4 CHILD) | DONE-CLAIMED | backend | p2d-flyway | بدون |
| P2-D step 2 (blueprints V2، cascade V3) | DONE-CLAIMED | backend | p2d-flyway | schema_version 1 مش متجمّد لحد vectors P2-C |
| P2-D batch 1 (app_id على 6 جداول، V4) | DONE-CLAIMED | backend | p2d-flyway | V4 بتمسح صفوف ديمو لما تتطبق على live (بعد رجوع Owner)؛ batch 2 مؤجل لـ P2-H |
| P2-D step 3 M1 وM2 (app_managers V5، manager login) | DONE-CLAIMED (M1 وM2 بس) | backend | p2d-flyway | M3 مستني قرارك |
| P2-D step 3 M3 (قايمة MANAGER routes) | NOT STARTED (مستني Architect) | backend | بدون | سؤال 1 تحت |
| P2-D step 4 S1 (secrets store V6) | DONE-CLAIMED، PRELIMINARY | backend | p2d-flyway | سؤال 2 تحت |
| P2-I1 SV1 (services V7) وSV2 (categories V8) | DONE-CLAIMED، PRELIMINARY، تحقق محلي مش CI | backend | p2d-flyway | سؤالين 3 و4 |
| P2-E، P2-F، P2-J، P2-N، P2-G، P2-H، P2-K، P2-O، P2-L، P2-M | NOT OPENED | حسب Section 0c | بدون | P2-F مسارات المدير مستنية M3 |
| P2-I2 (دفع) | NOT OPENED، ممنوع كود دفع | backend | بدون | بعد secrets store وقرارك |
| P2-I3 (calendar) وP2-I4 (content) | NOT OPENED | backend+frontend | بدون | بعد P2-E |
| OS-* (12 بند، منها usability المنصة) | NOT OPENED، BIG | بدون | بدون | Section 0b |
| Design briefs (calendar، services، content، payments) | VERIFIED (pre-approved) | docs | PHASE2_TASKS Section 5 | بدون |

## C. المفتوح في كل lane وطلبات الـ Architect
- Backend lane: مفيش بند مسجل غير متوقف. الباقي كله مستني قراراتك (قسم D). ما بدأتش SV3 بتوجيه الـ coordinator (10:43).
- Frontend lane: شغل الشاشات الكبيرة (usability المنصة على الويب) شغال حسب الـ coordinator [relayed]. تفاصيله وحالة P2-C: غير معروف.
- الـ Owner: (1) فوترة GitHub Actions (CI واقف من 10:09، قسم E)، (2) رجوعه عشان merge PR #1 وpg_dump rehearsal وgo على Neon، (3) رد على 4 أسئلتك، (4) سؤال التوكن الكلاسيك القديم (28 نوفمبر) والتوكن الأخرى.
- طلبات متكررة لسه ما اتنفذتش (متعلّمة): الأرشفة evidence/ARCHIVE.md (متكرر)، تنضيف origin الميت في الـ backend (متكرر)، جدولة BinaaBackend scheduled task بتبدأ java (متكرر، المسؤول Owner/backend).
- طلب جديد: لما CI يرجع، backend يشغّل الـ lane على آخر push ويبلّغ (المسؤول backend).

## D. الأسئلة المفتوحة (مستنية قرار)
- أسئلتك الأربعة (واصلة للـ Owner، مش معطّلة للشغل):
  1. M3: قاعدة تفويض /store-admin/** للمدير. المقترح: requireAccess (platform token = owns() زي ما هو، manager token = appId التوكن = appId الـ path) أو نسيب قايمة MANAGER فاضية لحد P2-N.
  2. سياسة تدوير مفتاح الـ secrets (key_version محجوز، التدوير مش مبني).
  3. P2-I معتمد رسميًا على P2-E والموديول backend مش محتاجه: نوقف ولا نكمل؟ (كملنا SV1/SV2 تحت تصريح الـ Owner).
  4. services وcatalog على item model واحد؟ (المأخوذ: جداول منفصلة).
- PLATFORM_VISION Section 15: 1 (أفكار تطبيقات أولى بعد store/restaurant/bookings)، 2 (ثالث feature neutral)، 3 جزئيًا (جهاز macOS وApple signing)، 5 (التسعير والحدود قبل P2-L)، 6 (backend للمنتجات المصدّرة قبل P2-O)، 7 (نطاق الـ dashboard قبل P2-F)، 8 (الاستضافة المجانية للـ dashboard قبل P2-O)، 9 (دورة حياة حساب المدير: مين بيعمله وإزاي الباسورد يوصل للعميل، وreset).
- Section 7 في AGENT_TASKS: مفيش أسئلة مفتوحة من الـ backend. Section 7 في PHASE2_TASKS: مزود الـ AI المجاني (قبل OS-DESIGN-AI)، وما فوق.
- اتجاوبوا: تكلفة AI (مجاني)، credentials المتاجر (إرشاد بس)، iOS (على جهاز العميل)، التسعير (لاحقًا، المنصة مجانية)، التحصيل (يدوي + أونلاين على حسابات المنصة)، Q1/Q2/Q3 (updates 24)، P2-D1 وP2-D2.
- مفتوح من غير سؤال رسمي: إزاي أول password للمدير يوصل للعميل (مفيش handover ولا reset)، ومفيش rate limit على manager login وapp-auth.

## E. المخاطر
- GitHub Actions واقف: الـ jobs بتفشل في ثانيتين برسالة فوترة/حد صرف (postgres-lane #98، backend-tests #106). آخر نجاح #87 وبعده #95 (10:09). مفيش كارت ولا دفع (zero cost). SV1 وSV2 (وكل شغل بعد 10:09) متحقق منه محليًا بس: H2 وPG 16.16 boot وشيكات psql. CI على آخر push: غير مجرّب.
- الاستضافة المحلية: الـ production على لابتوب الـ Owner بـ quick tunnel. نوم اللابتوب أو restart لـ cloudflared بيوقع الموقع. أي تغيير كود = rebuild وrestart = downtime. الـ scheduled task BinaaBackend ما بيبدأش java (run.ps1 يدوي).
- Neon الحية (PG 18.7): تحت حمل حقيقي ما اتجرّبش. لسه ddl-auto=update على الـ live، Flyway مش شغال عليها. V2..V8 ما اتطبقوش على الـ live. V4 بتمسح صفوف ديمو. pg_dump rehearsal على snapshot متسترد ما اتعملتش (بتلمس live، فجوة إثبات).
- PR #1: merge بيفعّل Flyway على mvp/sprint-1، وأول restart للـ jar بعده بيختم الـ DB الحية. ممنوع قبل رجوع الـ Owner.
- JWT_SECRET على الـ Codespace: غير معروف. الـ Codespace fallback بس.
- الـ tokens القايمة (أسماء وتواريخ بس، من PHASE2_TASKS Section 0d وAGENT_TASKS Section 8): ffl-p2b-temp (frontend repo بس، ينتهي 2026-12-06 03:35 القاهرة)، binaa-backend-dispatch-ft (frontend repo بس، ينتهي 2026-12-28). الـ backend مفيهوش token دايم (mint-use-delete). الـ slots المتبقية وباقي التواريخ: غير معروف.
- SnapDeploy واقفة لحد 2026-12-23، ممنوع أبدأها أو أعمل restart. Cloudflare هو الـ host الوحيد للـ web.
- فجوات إثبات: ciphertext الـ secrets في row فعلي اتثبت بـ unit test مش بقراءة الـ row. SV1/SV2 على PG مجرّبين بـ boot وcurl على قاعدة throwaway بس. غير مجرّب على حقيقة: restaurant/bookings preview، profile tab في preview، تعدد الأجهزة، V1 على PG 18.
- اكتشاف أمان اتصلّح (M1): أي token مش APP كان مسموح له على كل المسارات، دلوقتي manager token مقفول إلا الـ OPEN.

## F. الصلاحيات الحالية
- Owner voice note 04:31 (اتنقل 04:32 [relayed]): يمشي في Phase 2 بالترتيب المسجل بدون موافقة كل خطوة (مسافر). push كود الـ backend وإنشاء .github/workflows مسموحين جوه Phase 2 والتقارير بتقول كده.
- استثناءات باقية: مفيش تغيير على Neon الحية، مفيش deploy ولا restart للـ backend الحي، مفيش merge لـ mvp/sprint-1 أو main، PR #1 يفضل مفتوح، pg_dump rehearsal بعد رجوع الـ Owner. الـ push للفرع الجانبي p2d-flyway مسموح. أي restart للابتوب: أبلّغ قبلها.
- Docs: دفع AGENT_TASKS وPHASE2_TASKS وARCHITECT_HANDOFF للريبوين بدون سؤال (Owner 03:44).
- Frontend: token fine-grained لريبو الـ frontend بس، شغل على branches وPR وCI أخضر، ممنوع push مباشر لـ main للكود.
- ممنوع: تعديل أي اختبار AT-/E2E-، أي secret أو token في الريبو أو الرسايل، أي كارت أو تكلفة (حتى $1 تفويض مؤقت)، SnapDeploy start/restart، حاوية booking-system-8b270 المحددة، كود دفع أو اشتراكات أو تسعير أو قانوني، تعديل PLATFORM_VISION.md، إنشاء repo للمحفظة، تعديل Codespaces أو BB_ENV، إنشاء role في Neon، LinkedIn بدون yes.
- الـ agents بيحطوا DONE-CLAIMED بس. VERIFIED للمهام الكبيرة (BIG) من الـ Architect بس.
- SMALL (pre-approved): الـ coordinator يعلّم VERIFIED (pre-approved) بشروط Section 0 (B) كلها: Section 6 block (15 سطر max)، اختبار fails-before/passes-after أو تغيير docs، counts، analyze 0 وcheck_rules OK، بدون edits برا النطاق أو AT-/E2E-، بدون live write أو secret.
- BIG: أي schema أو build pipeline أو auth/tenancy أو live deploy، وP2-B..P2-I وP2-N وP2-O، وأي حاجة مش متأكد منها. كل BIG عليه خطة 15 سطر max قبل البداية وبلوك Evidence واحد.

## G. آخر 10 قرارات (بالتاريخ، 2026-11-29، [relayed] ما لم يُذكر)
1. 03:44 الـ Owner: docs الـ backend تتدفع بدون سؤال.
2. 04:01 SYNC 15 وSYNC 16: Section 0b (OS-* NOT OPENED) وترتيب التنفيذ 0c (FIRM لحد P2-I، P2-I اتقسم 4).
3. 04:16 SYNC 19: P2-B VERIFIED (PR #20 + #21 كحزمة واحدة، من غير reopen).
4. 04:31 الـ Owner: يكمّل Phase 2 بالترتيب بدون موافقة كل خطوة.
5. 05:02 SYNC 22، قرار Owner 1: كل الصفوف ديمو، مفيش backfill، app_id NOT NULL من غير DEFAULT.
6. 05:06 SYNC 23، P2-D1: جدول CHILD من غير app_id بشرط FK cascade + load من الأب + allow-list.
7. 05:52 update 24: كل جداول اليوزر تاخد app_id (batch 1 دلوقتي، batch 2 لـ P2-H)، cascade بـ migration V3 مش @OnDelete، وschema_version للمانيفست.
8. 05:54 update 25، P2-D2 Option C: الـ scope من التوكن في مكان واحد (TenantContext)، "_platform" لـ platform token، الـ ids اللي بتبدأ بـ "_" محجوزة، legacy builds PENDING لحد P2-H.
9. 10:11 الـ coordinator: كمّل أول بند غير متوقف في الترتيب (SV1 بعد S1)، وسجّل التخطي.
10. 10:30 و10:43 الـ coordinator: التحقق محلي (H2 + PG16 boot) لحد ما CI يرجع، SV2 كمّل، ما تبدأش SV3 من عندك.

## H. الخطوة الجاية المقترحة (بالترتيب)
1. Architect: جاوب الأسئلة الأربعة في قسم D (الأول M3).
2. Architect: راجع الـ BIG اللي DONE-CLAIMED في Phase 2: P2-D part 1، step 1، step 2، batch 1، M1 وM2، S1 (PRELIMINARY)، SV1 وSV2 (PRELIMINARY).
3. Owner: يصلّح فوترة GitHub Actions أو يقرر البديل (صفر تكلفة). بعدها backend يشغّل الـ lane على آخر push.
4. backend: لما M3 يتقرر يكمّل M3 (route list + اختبارات allow/deny + عزل بين تطبيقين)، وبعدها P2-F يتفتح.
5. Owner لما يرجع: merge PR #1، pg_dump rehearsal على snapshot، go صريح لتطبيق V2..V8 على Neon، وبعدها redeploy للابتوب بخبر مسبق.
6. frontend: P2-C resolver (بـ vectors لـ schema_version 1)، بعدها P2-E وP2-J.
7. Owner: مزود الـ AI المجاني قبل OS-DESIGN-AI، وحل استضافة ثابت للـ backend قبل P2-L.

## I. حالة Phase 2
- اتقفل (VERIFIED): P2-A، P2-B، 4 design briefs.
- DONE-CLAIMED (مستني مراجعتك): P2-D part 1، P2-D part 2 steps 1..2، batch 1، step 3 M1 وM2، step 4 S1 (PRELIMINARY)، P2-I1 SV1 وSV2 (PRELIMINARY).
- مفتوح ومتوقف: P2-D M3 (قرارك)، P2-F (M3).
- NOT OPENED: P2-C (تنفيذه غير معروف)، P2-E، P2-G، P2-H، P2-I2..I4، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O، وكل OS-*.
- نسبة التقدم: ~45% من شغل Phase 2 منفذ ومختبر [relayed من الـ coordinator، تقدير مش قياس].
- الجدول في PHASE2_TASKS Section 1 لسه بيقول NOT OPENED لـ P2-C/D/E/F وغيرهم: ما اتعدّلش، والحالة الفعلية في بلوكات Evidence Section 6.
