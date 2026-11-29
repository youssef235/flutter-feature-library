# ARCHITECT_HANDOFF (2026-11-30 00:45، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED للمهام الكبيرة. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md؛ لو الحزمة اختلفت معاهم، الملفات تكسب وقول على الاختلاف. Phase 1 اتقفل (PHASE 1 CLOSED). Phase 2 شغالة حسب PHASE2_TASKS.md، وقواعد التوازي والمراجعة (Section 0) ملزمة. الـ coordinator بيعلّم المهام الصغيرة VERIFIED (pre-approved) بالشروط، وإنت بتراجع الكبيرة بس. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

> ملخص بس (حزمة تسليم محدثة 2026-11-30 حوالي 00:45 بتوقيت القاهرة، بطلب الـ Owner). ما غيّرتش أي حالة في Section 6 أو 8 ولا في PHASE2_TASKS.md بسببه. أي قيمة مش متسجلة مكتوبة "غير معروف". [live] = اتقاس النهارده، [src] = من الملفات، [relayed] = من الـ coordinator أو lane تانية أو الـ Owner، ما اتعادش قياسه هنا.

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-11-30 ~00:45 (القاهرة).
- Frontend (flutter-feature-library، main): HEAD قبل كوميت الحزمة = a42193de (PR #41، docs فقط) [live 00:34]. آخر كود: PR #29 (fix OS-16 embed route) و#28. docs اتدمجت بعدها: PR #32 (zero-cost + paid hosting)، #33 (handoff)، #34 (v4 local)، #35 (R1 six-point)، #36 (3 أسطر قديمة)، #38 (أرشفة Phase 1 في docs/evidence/ARCHIVE.md)، #39 (بلوكات الأرشفة وخطة P2-D-ENFORCE وورقة rate-limit)، #40 (verification row)، #41 (بروفة PG 18). الـ production web = ef2fb24 على app-builder-demo.pages.dev (آخر deploy، OS-16).
- Backend (app-builder-backend) [relayed]: فرع p2d-flyway. الـ Owner بنى jar البروفة من clone نضيف عند 932b633b9dc323637055f39b19944e5642db6934، وفرقه عن 5e65466 ملفين docs فقط (حكم الـ Architect 00:39 [relayed]). آخر كوميت docs للـ backend بعد مزامنة الملفات: غير معروف (آخر مؤكد 7ff61605 وقت مزامنة الـ handoff). remote main = 927bf7f (R1)؛ PR #1 مش متدمج، DO NOT MERGE.
- الريبوين الاتنين PRIVATE (اتحوّلوا لـ public حوالي 10 دقايق ورجعوا private 15:32 بعد ما الـ deep scan لقى استراتيجية/تسعير داخلي؛ 0 stars/watchers). مفيش history rewrite ولا repo عام منفصل من غير قرار Owner صريح.
- الـ live: الـ backend بيشتغل من jar مبني من 373ac9e على لابتوب الـ Owner (port 8081، Neon PostgreSQL، غالبًا 18.7 [src قديم]) ورا Worker binaa-api-proxy بـ quick tunnel (بيتغيّر مع كل restart لـ cloudflared). الـ sha الفعلي الجاري ما اتعادش قياسه دلوقتي [unproven]. SnapDeploy مش مستخدمة ومفيش restart. أي deploy جديد ممنوع لحد go الـ Owner بعد pg_dump rehearsal على Neon. جزء الـ web: Pages بيخدم الـ build بتاع OS-16 (ef2fb24). بروفة PG 18 على نسخة مؤقتة (port 8082) ما لمستش الـ live ولا Neon بكتابة [relayed].
- تطابق الملفات: الـ canonical للـ 4 ملفات = ريبو الـ frontend (حكم الـ Architect، relayed). آخر نسخ مؤكدة متطابقة بين الريبوين (حساب الـ backend من clone نضيف [relayed]): AGENT_TASKS 43ca39c8... (763 سطر)، PHASE2_TASKS f049bcf1... (481)، PLATFORM_VISION 21c38413... (236)، ARCHITECT_HANDOFF 8f02108a... (98). بعد كده الـ frontend ضاف بلوك PG 18 فبقى AGENT_TASKS عنده 774 سطر sha 28683f88...؛ مزامنة الـ backend لده: غير معروف. الـ shas الكاملة للحزمة دي في رد التسليم.

## B. جدول المهام
| id | الحالة | lane | آخر كوميت | شرط مفتوح |
|---|---|---|---|---|
| Phase 1 كله (FE، BE، LIVE، E2E، R2-*، R1) | VERIFIED / PASS، PHASE 1 CLOSED | الاتنين | بدون | بدون |
| P2-A Audit | VERIFIED | الاتنين | بدون كود | ملاحظات مسجلة |
| P2-B Manifest + capabilities | VERIFIED (SYNC 19) | frontend | d653e3d + 980218d | exempt list يتقلّص بس |
| P2-C Resolver | OPENED، BIG. STEP 1 vectors متجمدة (sha d5d94244، 57 vector). STEP 3 Java validator DONE-CLAIMED (قبله Architect محليًا 15:04، VERIFIED النهائي بعد CI أخضر) | backend + frontend (Dart) | 20086b5 | CI ما اتجرّبش على الـ push ده. الـ validator "contract-tested" مش "authoritative" |
| P2-D part 1 (Flyway V1 + Postgres CI) | DONE-CLAIMED، BIG | backend | p2d-flyway | Flyway على الـ live بعد pg_dump rehearsal + go |
| P2-D step 1 (allow-list)، step 2 (V2 blueprints، V3 cascade) | DONE-CLAIMED | backend | p2d-flyway | V3 يغيّر FK على 12 جدول child |
| P2-D batch 1 (app_id على 6 جداول، V4) | DONE-CLAIMED | backend | p2d-flyway | V4 بتمسح صفوف ديمو لما تتطبق على live |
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
- Backend lane [relayed]: (1) بروفة PG 18 اتعملت (Section 6، Owner-run): restore سليم، V2..V8 success. لسه: أعداد الجداول الستة اللي V4 بيمسحها قبل/بعد V4، وفحوص الـ 12 FK cascade على نسخة PG 18. (2) ملف أوامر v2 (PREPARED-NOT-EXECUTED) عند الـ Architect للمراجعة؛ التنفيذ على نسخة مؤقتة قرار الـ Owner ومش محتاج go (قرار الـ Architect 00:39). (3) P2-D-ENFORCE ثم P2-F: NOT OPENED. P2-E ممنوع. (4) اسم/خطة/region الـ Neon: غير معروف. (5) هوية ريبو "florida": غير مؤكدة. مفيش طلبات Architect تانية معلّقة على الـ backend.
- Frontend lane: اتنفّذ: الأرشفة (PR #38)، بلوكات Section 6 (PR #39)، بلوك PG 18 (PR #41). مستني: P2-C Dart side. الـ Architect بدأ مراجعة P2-C STEP 3 (BIG) وطلب حزمة evidence (الـ shas الكاملة لـ ResolverVectorsTest وResolverContract وresolver-vectors.json وreal-catalog.json وSHA256SUMS، نتيجة الـ 62 test، تأكيد الـ vectors d5d94244، نتيجة drift-guard الفاشلة قبل الإصلاح) [المسؤول: backend، عن طريق الـ coordinator]. OS-16: DONE-CLAIMED، VERIFIED النهائي بعد CI أو قبول الـ local proof.
- الـ Owner: (1) go على Neon (V2..V8 ثم أي restart): ما اتعطاش. (2) merge PR #1/#23/#25 بعد الـ go بس. (3) قرار CI. (4) أسئلة Section 15 البنود 7 و8 و9. (5) سؤال JWT_SECRET على الـ Codespace. (6) تنفيذ أوامر v2 على النسخة المؤقتة بعد ما الـ Architect يراجعها (مش محتاجة go).
- قيد الـ Architect (relayed 17:22): لحد رجوع الـ Owner، SMALL + prep بس. ممنوع: لمس اللابتوب، deploy، تغيير Neon، merge، فتح P2-E، test hooks في production، BIG جديد.
- طلبات متكررة لسه ما اتنفذتش (متعلّمة): الأرشفة evidence/ARCHIVE.md (متكرر)، تنضيف origin الميت في الـ backend (متكرر)، جدولة BinaaBackend scheduled task بتبدأ java (متكرر، Owner/backend). اتنفّذ: v4 على لابتوب الـ Owner (23:15) وتسجيله في Section 6.

## D. الأسئلة المفتوحة (مستنية قرار الـ Owner)
- PLATFORM_VISION Section 15: 7 (نطاق الـ dashboard قبل P2-F)، 8 (الاستضافة المجانية للـ dashboard قبل P2-O)، 9 (دورة حياة حساب المدير: مين بيعمله، إزاي أول password يوصل للعميل، reset). كمان 1 و2 و6 (أفكار تطبيقات، ثالث feature، backend للمنتجات المصدّرة).
- قرار CI: الريبوهات private وملهاش دقايق Actions مجانية؛ الـ Docker lane على لابتوب الـ Owner هو المسار الحالي. أي مسار عام (history rewrite أو repo كود فقط) محتاج قرار صريح.
- أنهي ريبو canonical للـ 4 ملفات: اتحسم (frontend، relayed) واتزامن الـ backend. مفيش سؤال مفتوح هنا.
- Section 7 في AGENT_TASKS: مفيش أسئلة من الـ backend. Section 7 في PHASE2_TASKS: مزود الـ AI المجاني (قبل OS-DESIGN-AI).
- اتجاوبوا: تكلفة AI (مجاني)، credentials المتاجر (إرشاد بس)، iOS (على جهاز العميل)، التسعير (لاحقًا)، التحصيل (يدوي + أونلاين)، أسئلة M3 وتدوير المفتاح وSV وservices/catalog (14:32).
- Rate limit على app-auth وmanager-auth login: ورقة one-pager مسجّلة في Section 6 (DRAFT). أجاب الـ Architect: الأرقام مقترحة والنهائي في P2-L مع الـ Owner؛ CF-Connecting-IP غير مؤكد ويتقاس في P2-L. لسه BIG ومش مفتوح.

## E. المخاطر
- لا CI فعلي: الـ private repos ملهاش Actions minutes. آخر CI أخضر كان على 20086b5 وهو public: postgres-lane run 46266248626 attempt 2 (49s) وbackend-tests 46266248608 attempt 2 (1m25s). كوميت 703d1f1 وكل بعده: ما اتجرّبش على CI. frontend ci.yml PR #25 (run 46265556523) وقف عند 31/32 وPR #23 ما اتعادش.
- الـ Docker lane المحلي (مش CI): v1 12/12 migration checks. v2 فشل CRLF (اتصلّح بـ .gitattributes). v3: H2 527/527، PG isolation 31/33. v4 على لابتوب الـ Owner 23:15 EET على HEAD 5d1037cc: H2 528/528 (93 classes)، PG 16.16 isolation 33/33 (6 classes)، CRLF 0، boot up، migration checks 12/12، SQL proof PASS، pg_dump rehearsal محلي نجح (مش Neon). مسجّل في AGENT_TASKS Section 6 كـ local not CI، والأرقام منقولة من تشغيل الـ Owner. بعدها بروفة PG 18 (Owner-run، 00:30، [relayed]): restore 55 جدول users=23 user_apps=10، V2..V8 success=t على jar من 932b633 (validate، port 8082).
- سبب الـ 2 errors [reproduced]: الـ fixture كان بيحفظ app_managers لـ app ids ملهاش صف في user_apps، فـ FK fk_app_managers_app (V5) رفض على PG. H2 كان مخبّي المشكلة. دلوقتي PG lane فيه SQL proof بيشيّك الـ FK والـ cascade.
- الاستضافة المحلية: الـ production على لابتوب الـ Owner بـ quick tunnel. نوم اللابتوب أو restart لـ cloudflared بيوقع الموقع والـ URL بيتغيّر والـ Worker بيحتاج تحديث. أي تغيير كود = rebuild وrestart = downtime. الـ jar الحالي 373ac9e. مراقبة health كل ساعتين، والـ outages بتتسجّل.
- Neon الحية (PG 18.7): تحت حمل حقيقي ما اتجرّبش. ddl-auto=update، Flyway مش شغال. V2..V8 ما اتطبقوش. V3 بيغيّر FK على 12 جدول، V4 بيمسح صفوف من profiles وuser_settings وnotifications وfavorite_items وpayment_methods وsupport_messages. pg_dump rehearsal ما اتعملتش. بروفة PG 18 على نسخة بتثبت إن V2..V8 بتنجح على restore، بس أعداد V4 وفحوص الـ 12 FK لسه ما اتسجلتش.
- PR #1: merge بيفعّل Flyway على mvp/sprint-1 وأول restart للـ jar بعده بيختم الـ DB الحية. ممنوع قبل رجوع الـ Owner.
- JWT_SECRET على الـ Codespace: غير معروف. الـ Owner بيتابعه.
- Exposure: الـ deep scan لقى استراتيجية/تسعير/منافسين في docs الـ backend وPROJECT_CONTEXT/README/PROGRESS في الـ frontend. الريبوين private. أي نسخة public لازم scan كامل للـ docs والـ history الأول. رقم تليفون الـ Owner موجود في كود اختبار الـ backend.
- الـ tokens القايمة (أسماء وتواريخ بس): ffl-p2b-temp (frontend، ينتهي 2026-12-06)، binaa-backend-dispatch-ft5 (2026-12-28)، binaa-laptop-dispatch (2026-12-29) [التواريخ من قائمة الـ Owner، relayed]. اتمسحوا/انتهوا: banna-apk-pipeline (الـ Owner مسحه 23:49)، banna-sprint-r1d/r1e (revoked)، ECtoken (منتهي)، token Cloudflare Pages المؤقت (اتمسح). الـ backend ما فيهوش token دايم (mint-use-delete). باقي SnapDeploy slots: غير معروف (4 من 5 يوم 28 نوفمبر).
- SnapDeploy واقفة لحد 2026-12-23، ما نبدأهاش ولا نعمل restart. Cloudflare هو الـ host الوحيد للـ web.
- غير مجرّب على حقيقة: restaurant/bookings preview، profile tab في preview، تعدد الأجهزة، V1..V8 على PG 18، ciphertext الـ secrets في row فعلي.

## F. الصلاحيات الحالية
- Owner (04:31): يكمّل Phase 2 بالترتيب بدون موافقة كل خطوة. push للفرع الجانبي p2d-flyway ودفع docs للريبوين مسموح (03:44). الـ tokens بتتعمل مؤقتة (mint-use-delete)، مفيش token دايم.
- ممنوع لحد go الـ Owner [relayed]: لمس لابتوبه، deploy، تغيير Neon، merge PR #1/#23/#25، فتح P2-E أو P2-D-ENFORCE أو P2-F، test hooks في production، BIG جديد، أي تغيير في كود production من غير حكم Architect، history rewrite، ريبو عام، أي كارت أو تكلفة، لمس BB_ENV/Codespaces، تغيير web base URL، إنشاء wallet repo، تعديل PLATFORM_VISION. أي restart/rebuild للـ backend على اللابتوب يتبلّغ قبلها. ملحوظة (Architect 00:39): الـ "go" معناه Neon بس؛ الأوامر على نسخة مؤقتة على اللابتوب مش محتاجة go.
- ممنوع دايمًا: تعديل أي اختبار AT-/E2E-، تعديل vectors d5d94244، أي secret/token في الريبو أو الرسايل، أي كارت أو تكلفة (حتى $1)، SnapDeploy start/restart، حاوية booking-system-8b270، كود دفع أو اشتراكات أو تسعير أو قانوني (signing OFF)، تعديل PLATFORM_VISION.md، إنشاء repo للمحفظة، تعديل Codespaces أو BB_ENV، Codespace جديد، role في Neon، تغيير web base URL، LinkedIn بدون yes. لازم أبلّغ قبل أي restart/rebuild/redeploy للابتوب.
- الـ agents بيحطوا DONE-CLAIMED بس. VERIFIED للمهام الكبيرة (BIG) من الـ Architect بس.
- SMALL (pre-approved): الـ coordinator يعلّم VERIFIED (pre-approved) بشروط Section 0 (B): Section 6 block (15 سطر max)، اختبار fails-before/passes-after أو تغيير docs، counts، بدون edits برا النطاق أو AT-/E2E-، بدون live write أو secret.
- BIG: أي schema أو build pipeline أو auth/tenancy أو live deploy، وP2-B..P2-I وP2-N وP2-O، وأي حاجة مش متأكد منها. كل BIG عليه خطة 15 سطر max وبلوك Evidence واحد.

## G. آخر 10 قرارات (2026-11-29 إلى 2026-11-30، [relayed])
1. 11-29 22:00 الـ Owner: zero-cost أثناء التطوير بس؛ من يوم الإطلاق backend على سيرفر مدفوع يشتريه الـ Owner بنفسه (PHASE2_TASKS 0(F)).
2. 11-29 ~23:50 الـ Owner: دمج PR #32 وPR #33 (اتنفّذ).
3. 11-29 ~23:56 الـ Architect: الـ canonical للـ 4 ملفات = ريبو الـ frontend؛ الـ backend يزامن بايت بايت.
4. 11-29 23:15 الـ Owner شغّل Docker lane v4 على لابتوبه؛ اتسجّل كـ local، not CI (H2 528/528، PG 33/33، SQL proof PASS).
5. 11-30 00:06 الـ Architect: قطع الأرشفة مقبول بشرط سطر Archived لكل بلوك؛ الـ frontend علّم (a) VERIFIED (pre-approved) وما علّمش (b) و(c) لأنهم خطط BIG.
6. 11-30 00:06 الـ Architect: أرقام rate-limit مقترحة والنهائي في P2-L؛ CF-Connecting-IP غير مؤكد يتقاس في P2-L؛ ابدأ مراجعة P2-C STEP 3 بعد حزمة evidence؛ ممنوع P2-E وP2-D-ENFORCE تنفيذًا وأي BIG جديد.
7. 11-30 ~00:30 الـ Owner شغّل بروفة pg_dump/Flyway على PG 18 من نسخة Neon (قراءة فقط)؛ اتسجّلت في Section 6 كـ [relayed].
8. 11-30 00:39 الـ Architect: 932b633 يختلف عن 5e65466 بملفين docs فقط (مقبول)؛ بلوك البروفة مقبول [relayed]، وهيراجعه لما تفتح المراجعة.
9. 11-30 00:39 الـ Architect: أوامر النسخة المؤقتة مش محتاجة go (الـ go = Neon بس)؛ الـ handoff يتحدّث لما الـ Owner يطلب حزمة بس.
10. 11-30 00:40 الـ Architect: شروط ملف الأوامر v2: restore جديد من neon-rehearsal.dump والعدّ قبل أي migration، بدون binaa.env أو NEON_URL، jar على 8082 وDB على 5434 بس، والمخرج أرقام بس.

## H. الخطوة الجاية المقترحة (بالترتيب)
1. Architect: يراجع ملف أوامر v2 (عند الـ coordinator). بعدها الـ Owner ينفّذه على النسخة المؤقتة ويرجّع أرقام: أعداد الجداول الستة قبل/بعد V4، و12 FK، وفحوص الـ postgres-lane.
2. Architect: مراجعة P2-C STEP 3 بعد حزمة الـ evidence المطلوبة (backend).
3. Architect: يراجع الـ BIG اللي DONE-CLAIMED: P2-D (part 1، step 1، step 2، batch 1، M1..M3، S1)، SV1/SV2، وخطة P2-D-ENFORCE وورقة rate-limit.
4. Owner: الـ go على Neon بعد ما الـ Architect يقول إن إثبات V4 والـ 12 FK كفاية؛ بعده merge PR #1 وrestart مخطط (بعد ما الـ Owner يتبلّغ).
5. Owner: قرار CI، وأسئلة Section 15 (7 و8 و9)، وJWT_SECRET على الـ Codespace.
6. Architect: يفتح P2-D-ENFORCE بعد مراجعة الخطة، وبعده P2-F؛ rate-limit يتحدد في P2-L.
7. frontend: P2-C Dart، بعدها P2-E وP2-J (بعد ما يتفتحوا). Owner: مزود الـ AI المجاني قبل OS-DESIGN-AI، وحل استضافة ثابت للـ backend قبل P2-L.

## I. حالة Phase 2
- اتقفل (VERIFIED): P2-A، P2-B، 4 design briefs.
- DONE-CLAIMED (مستني مراجعتك): P2-D (part 1، step 1، step 2، batch 1، M1..M3، S1 PRELIMINARY)، P2-I1 SV1 وSV2 (PRELIMINARY)، P2-C STEP 3 (قبلته محليًا، VERIFIED النهائي بعد CI).
- مفتوح: P2-C (STEP 1 متجمد، Dart side على الـ frontend)، P2-I (backend فقط).
- NOT OPENED: P2-E (spec عند lane الـ Flutter)، P2-F، P2-G، P2-H، P2-I2..I4، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O، P2-D-ENFORCE، وكل OS-* (OS-16 اتنفّذ على الـ frontend، حالته الرسمية غير معروف).
- جدول PHASE2_TASKS Section 1 لسه بيقول NOT OPENED لبعض الصفوف (P2-F وغيره). ما اتعدّلش؛ الحالة الفعلية في بلوكات Evidence Section 6.
- ترتيب التنفيذ: PHASE2_TASKS Section 0c. المرجع الوحيد AGENT_TASKS.md وPHASE2_TASKS.md، ولو الحزمة اختلفت معاهم الملفات تكسب.
