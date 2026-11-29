# ARCHITECT_HANDOFF (2026-11-29 23:59، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED للمهام الكبيرة. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md؛ لو الحزمة اختلفت معاهم، الملفات تكسب وقول على الاختلاف. Phase 1 اتقفل (PHASE 1 CLOSED). Phase 2 شغالة حسب PHASE2_TASKS.md، وقواعد التوازي والمراجعة (Section 0) ملزمة. الـ coordinator بيعلّم المهام الصغيرة VERIFIED (pre-approved) بالشروط، وإنت بتراجع الكبيرة بس. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

> ملخص بس (حزمة تسليم محدثة 2026-11-29 حوالي 23:59 بتوقيت القاهرة). ما غيّرتش أي حالة في Section 6 أو 8 ولا في PHASE2_TASKS.md بسببه. أي قيمة مش متسجلة مكتوبة "غير معروف". [live] = اتقاس النهارده، [src] = من الملفات، [relayed] = من الـ coordinator أو lane تانية، ما اتعادش قياسه هنا.

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-11-29 ~23:59 (القاهرة).
- Frontend (flutter-feature-library، main): HEAD قبل كوميت الحزمة = f40a7aa1 (PR #36، docs فقط) [live 23:56]. آخر كود: PR #29 (fix OS-16 embed route) و#28. اتدمج docs بعدها: PR #32 (قاعدة zero-cost + paid hosting من أول يوم، PHASE2_TASKS 0(F))، #33 (ARCHITECT_HANDOFF)، #34 (دليل Docker lane v4)، #35 (R1 six-point)، #36 (تصحيح 3 سطور قديمة). الـ production web = ef2fb24 على app-builder-demo.pages.dev (آخر deploy، OS-16).
- Backend (app-builder-backend) [relayed 23:59]: فرع p2d-flyway HEAD = 5e65466 (docs فقط فوق 5d1037c، وده كوميت الكود/الاختبار اللي اتشغّل عليه v4)؛ remote main = 927bf7f (R1، 28 نوفمبر)؛ PR #1 مش متدمج، DO NOT MERGE. mvp/sprint-1 وmain ما اتدمجوش.
- الريبوين الاتنين PRIVATE (اتحوّلوا لـ public حوالي 10 دقايق ورجعوا private 15:32 بعد ما الـ deep scan لقى استراتيجية/تسعير داخلي؛ 0 stars/watchers). مفيش history rewrite ولا repo عام منفصل من غير قرار Owner صريح.
- الـ live: الـ backend بيشتغل من jar مبني من 373ac9e على لابتوب الـ Owner (port 8081، Neon PostgreSQL، غالبًا 18.7 [src قديم]) ورا Worker binaa-api-proxy بـ quick tunnel (بيتغيّر مع كل restart لـ cloudflared). الـ sha الفعلي الجاري ما اتعادش قياسه دلوقتي [unproven]. SnapDeploy مش مستخدمة ومفيش restart. أي deploy جديد ممنوع لحد go الـ Owner بعد pg_dump rehearsal على Neon. جزء الـ web: Pages بيخدم الـ build بتاع OS-16 (ef2fb24).
- تطابق الملفات: الـ canonical للـ 4 ملفات = ريبو الـ frontend (حكم الـ Architect، relayed عن طريق الـ Owner). AGENT_TASKS.md اتزامن في p2d-flyway (كوميت 5e65466) وبايت بايت = cf6c5dcd... [relayed]. PHASE2_TASKS.md على الـ backend = f049bcf1... [relayed، نفس sha الـ frontend]. PLATFORM_VISION.md متطابق (21c38413... ، 236 سطر). الـ shas الكاملة وعدد الأسطر في رد التسليم، محسوبة على الملفات المرفقة.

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
| P2-D-ENFORCE | NOT OPENED، مسمّاة (Backlog)، مطلوبة قبل أي عميل خارجي | backend | بدون | الـ plan (15 سطر) مطلوب |
| P2-E، P2-F، P2-G، P2-H، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O | NOT OPENED | حسب Section 0c | بدون | P2-E spec اتحوّلت لـ lane الـ Flutter |
| P2-I2 (دفع) وP2-I3 وP2-I4 | NOT OPENED، ممنوع كود دفع | backend/frontend | بدون | بعد secrets store وP2-E |
| OS-* (12 بند) | NOT OPENED، BIG. OS-16 (embedded preview) اتنفّذ على الـ frontend (PR #28 إلى #31) | frontend | 83862dc | حالته الرسمية: غير معروف (مش في PHASE2_TASKS الـ backend) |
| Design briefs (calendar، services، content، payments) | VERIFIED (pre-approved) | docs | PHASE2_TASKS Section 5 | بدون |

## C. المفتوح في كل lane وطلبات الـ Architect
- Backend lane [relayed 23:59]: (1) بروفة pg_dump/restore نجحت محليًا بين حاويتين مؤقتتين (مش Neon)؛ بروفة dump الحية على Neon لسه، ولسه معروفش أنهي آلية target اشتغلت (SPRING_FLYWAY_TARGET ولا CLI -target) [Owner/backend]. (2) P2-D-ENFORCE ثم P2-F: NOT OPENED، بعد go [backend]. (3) P2-E ممنوع. (4) اسم/خطة/region الـ Neon: غير معروف. (5) هوية ريبو "florida": غير مؤكدة. (6) خطط مسودات (مش specs معتمدة): تسلسل V2..V8 مع rollback، runbooks، P2-I2، جدول الاستضافة، rate-limit one-pager. مفيش طلبات Architect تانية معلّقة على الـ backend.
- Frontend lane: OS-16 (usability المنصة على الويب)، P2-C Dart side، P2-E spec [المسؤول: frontend agent]. التفاصيل: غير معروف.
- الـ Owner: (1) رجوعه الليلة: merge PR #1/#23/#25، pg_dump rehearsal (بـ client v18)، go على Neon [Owner]. (2) قرار CI (قسم D). (3) أسئلة Section 15 البنود 7 و8 و9. (4) سؤال JWT_SECRET على الـ Codespace.
- قيد الـ Architect (relayed 17:22): لحد رجوع الـ Owner، SMALL + prep بس. ممنوع: لمس اللابتوب، deploy، تغيير Neon، merge، فتح P2-E، test hooks في production، BIG جديد.
- طلبات متكررة لسه ما اتنفذتش (متعلّمة): الأرشفة evidence/ARCHIVE.md (متكرر)، تنضيف origin الميت في الـ backend (متكرر)، جدولة BinaaBackend scheduled task بتبدأ java (متكرر، Owner/backend). اتنفّذ: v4 على لابتوب الـ Owner (23:15) وتسجيله في Section 6.

## D. الأسئلة المفتوحة (مستنية قرار الـ Owner)
- PLATFORM_VISION Section 15: 7 (نطاق الـ dashboard قبل P2-F)، 8 (الاستضافة المجانية للـ dashboard قبل P2-O)، 9 (دورة حياة حساب المدير: مين بيعمله، إزاي أول password يوصل للعميل، reset). كمان 1 و2 و6 (أفكار تطبيقات، ثالث feature، backend للمنتجات المصدّرة).
- قرار CI: الريبوهات private وملهاش دقايق Actions مجانية؛ الـ Docker lane على لابتوب الـ Owner هو المسار الحالي. أي مسار عام (history rewrite أو repo كود فقط) محتاج قرار صريح.
- أنهي ريبو canonical للـ 4 ملفات: اتحسم (frontend، relayed) واتزامن الـ backend. مفيش سؤال مفتوح هنا.
- Section 7 في AGENT_TASKS: مفيش أسئلة من الـ backend. Section 7 في PHASE2_TASKS: مزود الـ AI المجاني (قبل OS-DESIGN-AI).
- اتجاوبوا: تكلفة AI (مجاني)، credentials المتاجر (إرشاد بس)، iOS (على جهاز العميل)، التسعير (لاحقًا)، التحصيل (يدوي + أونلاين)، أسئلة M3 وتدوير المفتاح وSV وservices/catalog (14:32).
- مفتوح من غير سؤال رسمي: مفيش rate limit على app-auth وmanager-auth login (one-pager مطلوب).

## E. المخاطر
- لا CI فعلي: الـ private repos ملهاش Actions minutes. آخر CI أخضر كان على 20086b5 وهو public: postgres-lane run 46266248626 attempt 2 (49s) وbackend-tests 46266248608 attempt 2 (1m25s). كوميت 703d1f1 وكل بعده: ما اتجرّبش على CI. frontend ci.yml PR #25 (run 46265556523) وقف عند 31/32 وPR #23 ما اتعادش.
- الـ Docker lane المحلي (مش CI): v1 12/12 migration checks. v2 فشل CRLF (اتصلّح بـ .gitattributes). v3: H2 527/527، PG isolation 31/33. v4 على لابتوب الـ Owner 23:15 EET على HEAD 5d1037cc: H2 528/528 (93 classes)، PG 16.16 isolation 33/33 (6 classes)، CRLF 0، boot up، migration checks 12/12، SQL proof PASS، pg_dump rehearsal محلي نجح (مش Neon). مسجّل في AGENT_TASKS Section 6 كـ local not CI، والأرقام منقولة من تشغيل الـ Owner.
- سبب الـ 2 errors [reproduced]: الـ fixture كان بيحفظ app_managers لـ app ids ملهاش صف في user_apps، فـ FK fk_app_managers_app (V5) رفض على PG. H2 كان مخبّي المشكلة. دلوقتي PG lane فيه SQL proof بيشيّك الـ FK والـ cascade.
- الاستضافة المحلية: الـ production على لابتوب الـ Owner بـ quick tunnel. نوم اللابتوب أو restart لـ cloudflared بيوقع الموقع والـ URL بيتغيّر والـ Worker بيحتاج تحديث. أي تغيير كود = rebuild وrestart = downtime. الـ jar الحالي 373ac9e. مراقبة health كل ساعتين، والـ outages بتتسجّل.
- Neon الحية (PG 18.7): تحت حمل حقيقي ما اتجرّبش. ddl-auto=update، Flyway مش شغال. V2..V8 ما اتطبقوش. V3 بيغيّر FK على 12 جدول، V4 بيمسح صفوف من profiles وuser_settings وnotifications وfavorite_items وpayment_methods وsupport_messages. pg_dump rehearsal ما اتعملتش.
- PR #1: merge بيفعّل Flyway على mvp/sprint-1 وأول restart للـ jar بعده بيختم الـ DB الحية. ممنوع قبل رجوع الـ Owner.
- JWT_SECRET على الـ Codespace: غير معروف. الـ Owner بيتابعه.
- Exposure: الـ deep scan لقى استراتيجية/تسعير/منافسين في docs الـ backend وPROJECT_CONTEXT/README/PROGRESS في الـ frontend. الريبوين private. أي نسخة public لازم scan كامل للـ docs والـ history الأول. رقم تليفون الـ Owner موجود في كود اختبار الـ backend.
- الـ tokens القايمة (أسماء وتواريخ بس): ffl-p2b-temp (frontend، ينتهي 2026-12-06)، binaa-backend-dispatch-ft5 (2026-12-28)، binaa-laptop-dispatch (2026-12-29) [التواريخ من قائمة الـ Owner، relayed]. اتمسحوا/انتهوا: banna-apk-pipeline (الـ Owner مسحه 23:49)، banna-sprint-r1d/r1e (revoked)، ECtoken (منتهي)، token Cloudflare Pages المؤقت (اتمسح). الـ backend ما فيهوش token دايم (mint-use-delete). باقي SnapDeploy slots: غير معروف (4 من 5 يوم 28 نوفمبر).
- SnapDeploy واقفة لحد 2026-12-23، ما نبدأهاش ولا نعمل restart. Cloudflare هو الـ host الوحيد للـ web.
- غير مجرّب على حقيقة: restaurant/bookings preview، profile tab في preview، تعدد الأجهزة، V1..V8 على PG 18، ciphertext الـ secrets في row فعلي.

## F. الصلاحيات الحالية
- Owner (04:31): يكمّل Phase 2 بالترتيب بدون موافقة كل خطوة. push للفرع الجانبي p2d-flyway ودفع docs للريبوين مسموح (03:44). الـ tokens بتتعمل مؤقتة (mint-use-delete)، مفيش token دايم.
- ممنوع لحد go الـ Owner [relayed]: لمس لابتوبه، deploy، تغيير Neon، merge PR #1/#23/#25، فتح P2-E أو P2-D-ENFORCE أو P2-F، test hooks في production، BIG جديد، أي تغيير في كود production من غير حكم Architect، history rewrite، ريبو عام، أي كارت أو تكلفة، لمس BB_ENV/Codespaces، تغيير web base URL، إنشاء wallet repo، تعديل PLATFORM_VISION. أي restart/rebuild للـ backend على اللابتوب يتبلّغ قبلها.
- ممنوع دايمًا: تعديل أي اختبار AT-/E2E-، تعديل vectors d5d94244، أي secret/token في الريبو أو الرسايل، أي كارت أو تكلفة (حتى $1)، SnapDeploy start/restart، حاوية booking-system-8b270، كود دفع أو اشتراكات أو تسعير أو قانوني (signing OFF)، تعديل PLATFORM_VISION.md، إنشاء repo للمحفظة، تعديل Codespaces أو BB_ENV، Codespace جديد، role في Neon، تغيير web base URL، LinkedIn بدون yes. لازم أبلّغ قبل أي restart/rebuild/redeploy للابتوب.
- الـ agents بيحطوا DONE-CLAIMED بس. VERIFIED للمهام الكبيرة (BIG) من الـ Architect بس.
- SMALL (pre-approved): الـ coordinator يعلّم VERIFIED (pre-approved) بشروط Section 0 (B): Section 6 block (15 سطر max)، اختبار fails-before/passes-after أو تغيير docs، counts، بدون edits برا النطاق أو AT-/E2E-، بدون live write أو secret.
- BIG: أي schema أو build pipeline أو auth/tenancy أو live deploy، وP2-B..P2-I وP2-N وP2-O، وأي حاجة مش متأكد منها. كل BIG عليه خطة 15 سطر max وبلوك Evidence واحد.

## G. آخر 10 قرارات (2026-11-29، [relayed])
1. 05:52 update 24: كل جداول اليوزر تاخد app_id، cascade بـ Flyway V3، وschema_version.
2. 05:54 update 25، P2-D2 Option C: الـ scope من التوكن في TenantContext، "_platform"، الـ ids بـ "_" محجوزة.
3. 14:32 الـ Architect: M3 approved، تدوير المفتاح لـ P2-L، SV1/SV2 backend-only PRELIMINARY، services وcatalog جداول منفصلة، re-run الـ lane قبل أي merge، pg_dump rehearsal (V3 وV4) + go صريح قبل Flyway على live.
4. 14:32 الـ Architect: P2-C اتفتح (BIG).
5. 14:52 vectors متجمدة (57، sha d5d94244).
6. 15:04 و15:07: P2-C STEP 3 مقبول محليًا؛ الـ validator يتسمّى "contract-tested" لحد P2-D-ENFORCE، وP2-D-ENFORCE مسمّاة ومطلوبة قبل أي عميل خارجي.
7. قبل 15:32 قرار الـ Owner: الريبوين public مؤقتًا؛ 15:32 رجعوا private بعد الـ deep scan.
8. 15:59 الـ Worker اتحدّث للـ tunnel الجديد (version fa97f39d)، الـ health up.
9. 17:22 الـ Architect: لحد رجوع الـ Owner SMALL + prep بس (قيود قسم F)؛ مفيش history rewrite ولا ريبو عام من غير قراره.
10. 17:25 الـ Architect: تشخيص ManagerIdentityTest مقبول؛ (b) fix الـ fixture ثم (a) SQL proof في الـ lane، بدون لمس الـ assertions أو production code.

## H. الخطوة الجاية المقترحة (بالترتيب)
1. اتعمل: v4 على لابتوب الـ Owner (23:15) واتسجّل في Section 6 كـ local not CI. الباقي: Architect يراجع الـ evidence ويقرر VERIFIED للـ BIG المتوقفة على CI أو قبول الـ local proof.
2. اتعمل: الـ canonical = frontend وAGENT_TASKS اتزامن (5e65466). متبقي: sync الـ ARCHITECT_HANDOFF الجديد للـ backend بنفس الـ sha.
3. Architect: يراجع الـ BIG اللي DONE-CLAIMED: P2-D (part 1، step 1، step 2، batch 1، M1..M3، S1)، SV1/SV2، P2-C STEP 3.
4. Owner لما يرجع: pg_dump rehearsal بـ client v18 على snapshot (V3/V4 قبل أي حاجة)، بعدها go صريح على تسلسل V2..V8 على Neon (مسودة التسلسل جاهزة، مش spec معتمد)، وبعدها merge PR #1 وredeploy للابتوب بخبر مسبق.
5. Owner: قرار CI (Actions على ريبو private، أو استمرار الـ Docker lane)، وأسئلة Section 15 (7 و8 و9)، وJWT_SECRET.
6. Architect: يفتح P2-D-ENFORCE بعد plan من 15 سطر، وrate-limit للـ login (app-auth وmanager-auth).
7. frontend: P2-C Dart، بعدها P2-E وP2-J. Owner: مزود الـ AI المجاني قبل OS-DESIGN-AI، وحل استضافة ثابت للـ backend قبل P2-L.

## I. حالة Phase 2
- اتقفل (VERIFIED): P2-A، P2-B، 4 design briefs.
- DONE-CLAIMED (مستني مراجعتك): P2-D (part 1، step 1، step 2، batch 1، M1..M3، S1 PRELIMINARY)، P2-I1 SV1 وSV2 (PRELIMINARY)، P2-C STEP 3 (قبلته محليًا، VERIFIED النهائي بعد CI).
- مفتوح: P2-C (STEP 1 متجمد، Dart side على الـ frontend)، P2-I (backend فقط).
- NOT OPENED: P2-E (spec عند lane الـ Flutter)، P2-F، P2-G، P2-H، P2-I2..I4، P2-J، P2-K، P2-L، P2-M، P2-N، P2-O، P2-D-ENFORCE، وكل OS-* (OS-16 اتنفّذ على الـ frontend، حالته الرسمية غير معروف).
- جدول PHASE2_TASKS Section 1 لسه بيقول NOT OPENED لبعض الصفوف (P2-F وغيره). ما اتعدّلش؛ الحالة الفعلية في بلوكات Evidence Section 6.
- ترتيب التنفيذ: PHASE2_TASKS Section 0c. المرجع الوحيد AGENT_TASKS.md وPHASE2_TASKS.md، ولو الحزمة اختلفت معاهم الملفات تكسب.
