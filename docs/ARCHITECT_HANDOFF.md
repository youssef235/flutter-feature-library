إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED للمهام الكبيرة. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md؛ لو الحزمة اختلفت معاهم، الملفات تكسب وقول على الاختلاف. Phase 1 اتقفل (PHASE 1 CLOSED). Phase 2 شغالة حسب PHASE2_TASKS.md، وقواعد التوازي والمراجعة (Section 0) ملزمة. الـ coordinator بيعلّم المهام الصغيرة VERIFIED (pre-approved) بالشروط، وإنت بتراجع الكبيرة بس. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.
# ARCHITECT_HANDOFF (2026-12-01 18:05، ملخص فقط، المرجع الوحيد AGENT_TASKS.md)

> ملخص بس (حزمة تسليم محدثة 2026-12-01 حوالي 18:05 بتوقيت القاهرة، بطلب الـ Owner بعد حزمة 15:40). ما غيّرتش أي حالة في Section 6 أو 8 ولا في PHASE2_TASKS.md بسببه (إلا بند P2-L في Section 9 اللي اتسجل 17:32 بكوميت 3ff967b). أي قيمة مش متسجلة مكتوبة "غير معروف". [live] = اتقاس النهارده، [src] = من الملفات أو الريبو، [relayed] = من الـ coordinator أو الـ Owner، ما اتعادش قياسه هنا.

## A. التاريخ والـ HEADs والـ deploy
- التاريخ: 2026-12-01 ~18:05 (القاهرة). الحالة وقت الكتابة؛ أي تغيير بعدها مش هنا.
- Backend (app-builder-backend) [live 17:59]: p2d-flyway = 3ff967b (docs فقط). التسلسل: 31fbcab (حزمة 15:40) ثم b4ff0e6 (backend-ci.yml، 15:58) ثم 021bcba (docs/evidence/SMOKE.md، 17:31) ثم 3ff967b (بند P2-L، 17:32). src وpom نفس 932b633 [src، git diff فاضي]. main = 927bf7f4 (قديم). mvp/sprint-1 = 4ee388af [src، ما اتعادش قياسه]. PR #1 مش متدمج، ما اتلمسش.
- Frontend (flutter-feature-library، main) [live 17:59]: HEAD = 338e566 (docs: update ARCHITECT_HANDOFF، 15:38). P2-C Dart على branch p2c-resolver-dart، PR #25 مفتوح (ce10d46).
- الـ live دلوقتي [live]: الـ backend على لابتوب الـ Owner (بورت 8081) عن طريق Tailscale Funnel https://desktop-0q4spj5.tail0c872d.ts.net والـ Worker binaa-api-proxy. الـ jar الشغال مبني من b4ff0e6: sha256 759fb1041e00381fd59defbb5872cdbd4af1c9d25a95f6f6e4b833d586b7b466، اتحمّل من artifact binaa-backend (id 15495346559). بقى لايف حوالي 16:56. توقف الخدمة حوالي 12 ثانية (health 502 الساعة 16:56:20 ثم 200 الساعة 16:56:32). Flyway V1..V8 بدون تغيير على Neon بعد الـ deploy. health على الـ Worker = 200 {"status":"up"} في آخر فحص 17:59، ومراقبة كل 5 دقايق شغالة.
- Smoke بعد الـ deploy [live]: نجح، والقايمة في docs/evidence/SMOKE.md (25 سطر، 15 صف، commit 021bcba). store-orders/{userId} بتوكن الـ Owner = 403 by design (APP-ONLY، D16، AT-3) [relayed قرارك].
- CI [live]: run 46662145410 على b4ff0e6: 528 اختبار، 0 failures، 0 errors، BUILD SUCCESS (https://github.com/youssef235/app-builder-backend/actions/runs/46662145410). ده أول CI على الكود الحالي: بيغطي ResolverVectorsTest 62، ManagerAuth/ManagerStoreAdmin/ManagerIdentity، Services/ServiceCategories، Secrets، Blueprint، Tenancy.
- postgres-lane [live]: آخر run = #129 فشل بسبب billing/quota ("job was not started because recent account payments have failed...") على 703d1f1 مش على b4ff0e6؛ #128 نجح قبله. الـlane ما اشتغلش على b4ff0e6. يعني إثبات boot على Postgres 16 فاضي بـCI على b4ff0e6 ناقص [unproven]. الباكدج الكبير اتصحح بسطر بالموضوع ده.
- أتمتة الـ deploy: تاسك BinaaDeploy كل 5 دقايق على اللابتوب، Enabled من حوالي 17:22 (الـ Owner). بيسحب artifact binaa-backend من آخر run ناجح على p2d-flyway (فرع الـ deploy الحالي). deploy-binaa.ps1 على اللابتوب اتصلح فيه curl.exe [live]. أول deploy تلقائي end-to-end بالتاسك: غير مثبت بالتاسك نفسه [unproven]؛ deploy 16:56 اتعمل قبل تفعيله.
- ثغرة اتلقت وإصلاحها لسه ما اتنسخش [live/src]: استعلام الـ runs في السكريبت الحالي (actions/runs?branch=p2d-flyway&status=success) ما بيفلترش workflow ولا event، وPR #1 مفتوح، فممكن يلتقط run بتاع pull_request ملوش artifact فيقول "artifact missing" ويخرج من غير deploy. آمن (يفشل من غير ما ينشر artifact غلط) بس بيعطّل الـ auto-deploy. النسخة المحسّنة: workflows/backend-ci.yml/runs?branch&event=push&status=success، ورفض صريح بلوج (REFUSED) لو conclusion مش success أو head_branch مش الفرع أو event مش push. sha256 d5dada5ba85ca7145006119cd29e59de5de39df8c59c7df31896c19cdb7c6957. مجرّب على ردود مصطنعة بس، مش على الـ API الحقيقي [unproven]. التنسيخ على C:\binaa\deploy-binaa.ps1 معلق على رجوع الـ Owner للابتوب.
- سبب الـ stale jar [live]: تاسك BinaaBackend كان بيشغّل run.ps1 اللي بيبدأ jar قديم من target\؛ الـ Owner صلّحه.
- SnapDeploy: واقف (FREE_HOURS_EXHAUSTED). ما بنبدأه ولا بنعمله restart.
- تطابق الملفات (sha256 كامل، أسطر) [live 17:59، من الريبوين مباشرة]: AGENT_TASKS 774 سطر 28683f884cc020490835711ab73317fea02039130d0af00d44a060a9857677c0 (متطابق في الريبوين)؛ PLATFORM_VISION 236 سطر 21c38413ce99097bbcdce2db6f7d434a94f0597743c63637afe22a220a55c78f (متطابق). PHASE2_TASKS: backend p2d-flyway 493 سطر 392632ec69cf0c90203982d57b90d462b94f01dcd62540fb5a4954b23c281c92 (فيه بند P2-L)، frontend main 492 سطر a380d4291ddc8a99d6a4ff484adac9fb5e92babfb69e7ca23661653f8d157589. يعني PHASE2_TASKS مختلف بين الريبوين بسطر واحد لحد ما يتزامن (الـ canonical عندك للـ frontend). ARCHITECT_HANDOFF: الـ sha في رد التسليم.
- الريبوين PRIVATE. مفيش history rewrite.

## B. جدول المهام
| id | الحالة | lane | آخر كوميت | شرط مفتوح |
|---|---|---|---|---|
| Phase 1 كله (FE، BE، LIVE، E2E، R2-*، R1) | VERIFIED / PASS، PHASE 1 CLOSED | الاتنين | بدون | بدون |
| P2-A Audit | VERIFIED | الاتنين | بدون كود | ملاحظات مسجلة |
| P2-B Manifest + capabilities | VERIFIED (SYNC 19) | frontend | d653e3d + 980218d | exempt list يتقلّص بس |
| P2-C Resolver | OPENED، BIG. STEP 1 vectors متجمدة (sha d5d94244، 57 vector). STEP 3 Java validator DONE-CLAIMED، CI ✔ (ResolverVectorsTest 62). STEP 4 Dart DONE-CLAIMED، محلي مش CI | backend + frontend | b4ff0e6 (backend)، ce10d46 (Dart، PR #25) | VERIFIED النهائي عندك. CI على PR #25 وقف عند 31 من 32 ومتعادش. الـ validator "contract-tested" مش "authoritative" |
| P2-D part 1 (Flyway V1 + Postgres CI) | DONE-CLAIMED، BIG | backend | p2d-flyway | اتطبق على Neon (V1..V8)، شغال لايف؛ مستني مراجعتك. إثبات PG lane على b4ff0e6 ناقص |
| P2-D step 1 (allow-list)، step 2 (V2 blueprints، V3 cascade) | DONE-CLAIMED، CI ✔ على b4ff0e6 | backend | p2d-flyway | V3 على Neon (12 FK cascade). ثغرة معروفة: كتابتين متزامنتين لنفس الـ app |
| P2-D batch 1 (app_id على 6 جداول، V4) | DONE-CLAIMED، CI ✔ | backend | p2d-flyway | V4 على Neon ومسح 21 صف ديمو |
| P2-D step 3 M1 (V5) وM2 وM3 (قايمة MANAGER للـ /store-admin/**) | DONE-CLAIMED، CI ✔ (ManagerAuth 6، ManagerStoreAdmin 5، ManagerIdentity 6) | backend | b4ff0e6 | بدون rate limit على login المدير، وبدون reset للباسورد الأول |
| P2-D step 4 S1 (secrets V6) | DONE-CLAIMED، PRELIMINARY، CI ✔ (Secrets 5+4+1) | backend | p2d-flyway | تدوير المفتاح مؤجل لـ P2-L، ciphertext في صف PG ما اتقراش |
| P2-I1 SV1 (services V7) وSV2 (categories V8) | DONE-CLAIMED، PRELIMINARY، CI ✔ (ServicesApi 5، ServiceCategories 3) | backend | p2d-flyway | بدون |
| P2-D-ENFORCE | NOT OPENED، مطلوبة قبل أي عميل خارجي. خطة ورقية (13 نقطة، PLAN ONLY) | backend | بدون | مستنية قرارك بالفتح، تنفيذ ممنوع. catalog_sha المقترح = 883be152e82c7cfa4858970673418bcc67df7b9fb8952f5568de814d52a5fd69 (frontend ce10d46) |
| P2-E، P2-F، P2-G، P2-H، P2-J، P2-K، P2-M، P2-N، P2-O | NOT OPENED | حسب Section 0c | بدون | P2-E spec عند lane الـ Flutter |
| P2-L | NOT OPENED. اتسجل 17:32: split deploy branch (release branch) قبل أي عميل خارجي (3ff967b)، ومعاه تدوير مفتاح secrets | backend/Owner | 3ff967b | بدون كود دلوقتي |
| P2-I2 (دفع) وP2-I3 وP2-I4 | NOT OPENED، ممنوع كود دفع | backend/frontend | بدون | بعد secrets store وP2-E |
| OS-* (12 بند) | NOT OPENED، BIG. OS-16 (embedded preview) اتنفّذ على الـ frontend (PR #28 إلى #31) | frontend | 83862dc | حالته الرسمية غير معروف |
| Design briefs (calendar، services، content، payments) | VERIFIED (pre-approved) | docs | PHASE2_TASKS Section 5 | بدون |
| AUTO-DEPLOY (CI artifact + سحب من اللابتوب) | شغال، تشغيلي مش مهمة Phase 2. الـ jar الحالي نزل منه، قبول deploy من الـ Architect متسجل [relayed] | backend + Owner | b4ff0e6 | نسخ السكريبت المحسّن، أول deploy تلقائي بالتاسك، فرع release (P2-L) |

## C. المفتوح في كل lane وطلبات الـ Architect
- Architect (الباكدج الكبير اتبعت 17:35 [relayed]): (1) فتح P2-D-ENFORCE؟ (2) تأكيد catalog_sha = الـ combined sha فوق (والـ blueprint المخزّن يسجّله). (3) postgres-lane: فشل #129 سببه billing، والـlane ما اتشغلش على b4ff0e6، محتاج قرار هل يتفحص قبل الفتح. (4) دمج PR #25 (المنع لسه ماشي لحد ما ترفعه). (5) STEP 4 Dart مكتمل بالأرقام دي ولا شرط تاني؟ (6) مراجعة المرجع C وباقي الـ BIG DONE-CLAIMED. رده على الباكدج: غير معروف لحد دلوقتي.
- Backend lane: ملتزم بقيود Section 0. شغال على اللي اتطلب، ومفيش مهمة جديدة اتفتحت.
- Frontend lane: مستني قرارك على PR #25. الـ canonical للـ 4 ملفات عندهم؛ PHASE2_TASKS محتاج مزامنة بند P2-L.
- الـ Owner (معلق على رجوعه للابتوب): 1c تجربة rollback، ونسخ deploy-binaa.ps1 المحسّن في نفس الجلسة (الموافقة على النسخ اتنقلت 17:33 [relayed]، النسخ نفسه ما حصلش). الـ rollback rehearsal ما اتعملتش ومحدش هيعملها قبل الـ Owner.
- قيود لسه ماشية: ممنوع merge PR #1/#25، P2-E، P2-D-ENFORCE تنفيذًا، أي BIG جديد، signing، كود دفع.

## D. الأسئلة المفتوحة (مستنية قرار الـ Owner)
- PLATFORM_VISION Section 15: 7 (نطاق الـ dashboard قبل P2-F)، 8 (الاستضافة المجانية للـ dashboard قبل P2-O)، 9 (دورة حياة حساب المدير). كمان 1 و2 و6.
- Section 7 في AGENT_TASKS: مفيش أسئلة من الـ backend. Section 7 في PHASE2_TASKS: مزود الـ AI المجاني (قبل OS-DESIGN-AI).
- Rate limit على app-auth وmanager-auth login: ورقة في Section 6 (DRAFT)، الأرقام النهائية في P2-L مع الـ Owner.
- الاستضافة الثابتة قبل أول عميل خارجي (P2-L). كوتا/billing الـ Actions: جزء من run #129 اترفض بسببها، الحالة الحالية غير معروفة بالظبط (run 46662145410 اشتغل 15:58 عادي).

## E. المخاطر
- إثبات PG lane على b4ff0e6 ناقص (انظر A). الـ boot على Postgres 16 فاضي لسه [unproven] على الكود الحالي بـCI.
- فرع الـ deploy = p2d-flyway: أي push أخضر عليه بيتنشر خلال 5 دقايق. P2-L بيفصل release branch قبل أي عميل خارجي. لحد وقتها كل push على p2d-flyway يوصل للـ live.
- ثغرة runs بتاعة PR #1 (انظر A): auto-deploy ممكن يتعطل بعد push، من غير deploy غلط. الإصلاح جاهز ومش مركّب.
- rollback للـ deploy: ما اتجرّبش. rollback تلقائي للـ jar القديم: غير معروف. تجربة rollback (1c) معلقة على الـ Owner.
- الاستضافة: لابتوب الـ Owner (مؤقت، zero-cost). لو اللابتوب أو الإنترنت أو Funnel وقع، الموقع بيقع. قبل أول عميل خارجي لازم host مدفوع بحساب الـ Owner؛ مفيش host Java مجاني من غير كارت اتأكد.
- الـ schema v8 على Neon: أي host لازم يشغّل jar مبني من الكود الحالي. rollback للـ DB: Neon branch pre-v2v8-migration-2026-11-30، restore فعلي ما اتجرّبش [unproven]، فوقه PITR 6 ساعات.
- لا اختبار Docker-only بيتحسب CI: الأرقام الجديدة CI فعلي على b4ff0e6 (528). المحلي القديم اتغطى، ما عدا PG lane.
- Exposure: الـ deep scan لقى استراتيجية/تسعير/منافسين في docs الـ backend. الريبوين private. أي نسخة public لازم scan كامل للـ docs والـ history.
- الـ tokens (أسماء وتواريخ انتهاء بس): binaa-laptop-deploy (fine-grained، ريبو app-builder-backend بس، 90 يوم من 2026-12-01، متخزن على اللابتوب بـ DPAPI)؛ binaa-backend-dispatch-ft5 (2026-12-28)، binaa-laptop-dispatch (2026-12-29)، ffl-p2b-temp (2026-12-06) [relayed]. tokens الوكلاء مؤقتة: mint واستعمل واحذف وتأكد 401.
- غير مجرّب على حقيقة: restaurant/bookings preview، تعدد الأجهزة، ciphertext الـ secrets في row فعلي، restore من branch، أول deploy تلقائي end-to-end بالتاسك.

## F. الصلاحيات الحالية
- الـ Owner: go على Neon (نُفّذ 11-30)، رفع backend-ci.yml وأول deploy اتنفذوا 12-01 (b4ff0e6 لايف)، فعّل BinaaDeploy ~17:22. push لـ p2d-flyway للـ backend بس (docs وبعد قرار Architect كود)، والـ tokens مؤقتة. push لـ mvp/sprint-1 ممنوع.
- ممنوع لحد قرار صريح: merge PR #1/#25 (بعد تقرير الـ Architect وتأكيد الـ Owner)، P2-E، P2-D-ENFORCE تنفيذًا، P2-F، BIG جديد، test hooks في production، تغيير كود production من غير حكم Architect، history rewrite، ريبو عام، أي كارت أو تكلفة (حتى $1)، لمس BB_ENV/Codespaces، role أو reset أو كتابة في Neon، wallet repo، تعديل PLATFORM_VISION، signing (OFF) وكود دفع، أي تغيير في upstream الـ Worker من غير موافقة صاحب المشروع.
- ممنوع دايمًا: تعديل أي AT-/E2E-، تعديل vectors d5d94244، أي secret/token في الريبو أو الرسايل، SnapDeploy start/restart، حاوية booking-system-8b270 (dc1a9ba7).
- الـ agents بيحطوا DONE-CLAIMED بس. VERIFIED للـ BIG من الـ Architect بس. ملفات ps1 عند الـ Owner UTF-8 مع BOM.
- SMALL (pre-approved): VERIFIED (pre-approved) بشروط Section 0 (B): Section 6 block (15 سطر max)، اختبار fails-before/passes-after أو docs، counts، من غير edits برا النطاق أو live write أو secret.
- BIG: schema، build pipeline، auth/tenancy، live deploy، P2-B..P2-I وP2-N وP2-O، وأي حاجة مش متأكد منها. كل BIG عليه خطة 15 سطر max وبلوك Evidence واحد.

## G. آخر 10 قرارات
1. 11-29 22:00 الـ Owner: zero-cost أثناء التطوير؛ من يوم الإطلاق backend مدفوع بحساب الـ Owner. [relayed]
2. 11-29 ~23:56 الـ Architect: canonical للـ 4 ملفات = ريبو الـ frontend. [relayed]
3. 11-30 03:36 الـ Owner: استثناء "Cloudflare الـ host الوحيد" لاستضافة الـ backend فقط. [relayed]
4. 11-30 04:00 اتنفّذ go: V2..V8 على Neon، العملية اتقفلت بعد الفحص.
5. 12-01 15:25 الـ Owner: تعديل upstream الـ Worker على العنوان الثابت (اتنفّذ 15:28). [relayed]
6. 12-01 ~16:00 الـ coordinator: step C دفع b4ff0e6 (backend-ci.yml)، CI run 46662145410 أخضر، وإصلاح curl.exe في deploy-binaa.ps1. [live]
7. 12-01 ~16:56 الـ Owner صلّح تاسك BinaaBackend (run.ps1 كان بيشغّل jar قديم من target\)؛ b4ff0e6 لايف والـ smoke نجح. [live]
8. 12-01 ~17:22 الـ Owner فعّل BinaaDeploy (كل 5 دقايق). [relayed]
9. 12-01 17:25-17:28 الـ Architect: قبل الـ deploy، store-orders بتوكن الـ Owner = 403 by design (D16/AT-3)، وقايمة NEXT (SMOKE.md، فحص السكريبت، P2-L، باكدج المراجعة). [relayed]
10. 12-01 17:33 اتعتمد نسخ deploy-binaa.ps1 المحسّن في جلسة الـ rollback مع الـ Owner. [relayed]

## H. الخطوة الجاية المقترحة (بالترتيب)
1. Architect: رد على الباكدج الكبير (17:35): فتح P2-D-ENFORCE، catalog_sha، postgres-lane، دمج PR #25، اكتمال STEP 4.
2. Owner (قدام اللابتوب): تجربة rollback (1c) ونسخ deploy-binaa.ps1 المحسّن (sha d5dada5b...) في جلسة واحدة.
3. بعد ما postgres-lane يشتغل على الكود الحالي: تحديث إثبات PG lane على p2d-flyway (قراءة أولًا، من غير تعديل).
4. Architect: مراجعة المرجع C، ثم الـ BIG اللي DONE-CLAIMED (P2-D كله، SV1/SV2، خطة P2-D-ENFORCE، ورقة rate-limit)، وP2-C STEP 3 وSTEP 4.
5. مزامنة PHASE2_TASKS بين الريبوين (بند P2-L) بعد موافقتك.
6. بعد تأكيد الـ Owner وتقريرك: قرار merge PR #1 (git diff 932b633 على src وpom طلع فاضي، src نفسه عند b4ff0e6). بعده Owner: قرار CI، أسئلة Section 15 (7 و8 و9)، مزود AI، حل استضافة ثابت قبل P2-L.

## I. حالة Phase 2
- اتقفل (VERIFIED): P2-A، P2-B، 4 design briefs.
- DONE-CLAIMED (مستني مراجعتك): P2-D (part 1، step 1، step 2، batch 1، M1..M3، S1 PRELIMINARY)، P2-I1 SV1 وSV2 (PRELIMINARY)، P2-C STEP 3 وSTEP 4. CI ✔ على b4ff0e6 (528 اختبار) ما عدا PG lane.
- مفتوح: P2-C (STEP 1 متجمد، Dart على PR #25)، P2-I (backend فقط).
- NOT OPENED: P2-E، P2-F، P2-G، P2-H، P2-I2..I4، P2-J، P2-K، P2-L (اتسجل، ما اتبنيش)، P2-M، P2-N، P2-O، P2-D-ENFORCE، وكل OS-* (OS-16 اتنفّذ على الـ frontend، حالته الرسمية غير معروف).
- جدول PHASE2_TASKS Section 1 لسه بيقول NOT OPENED لبعض الصفوف. ما اتعدّلش؛ الحالة الفعلية في بلوكات Evidence Section 6.
- ترتيب التنفيذ: PHASE2_TASKS Section 0c. المرجع الوحيد AGENT_TASKS.md وPHASE2_TASKS.md، ولو الحزمة اختلفت معاهم الملفات تكسب.
