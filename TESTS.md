# TESTS.md - living test record

Read this at the start of every session. Update it in the same commit as any
change that affects tests. Nothing is marked passed unless it was run and
the output was read.

## Where we stopped (27 Nov, ~18:00)

- Last counts run locally: core 24, store_catalog 26, store_cart 16, catalog
  19, favorites 8, orders 11, booking_catalog 26, booking_search 6, admin 19,
  app 318 (wizard now auto-adds all 32 requirements; adds dependencies_test: transitive add, presets satisfied, wizard auto-add notice). Analyzer clean on every package checked. `tools/check_rules.sh`
  (rules plus dependency map) passes.
- Live on origin/main d261808 (confirmed 27 Nov, phone viewport): wizard
  components step with search, filters and the filter chip row. Search for
  "سلة" shows only the store cart; "not selected" filter lists 4; API calls
  200. Partner hints were not exercised in that pass.
- Local only, not live-verified: 401 handling (core 27 tests, was 24),  backend icon/image fields, admin package,
  dependency map.
- The older 5f7dc9f and J1-J4 entries below are history for those builds.

## Live checks log (build 5f7dc9f on app-builder-demo.pages.dev, phone viewport, real taps)

| Date | What | Result |
|---|---|---|
| 27 Nov | 24 routes after sign-in (c862916 build) | PASS, all 200 |
| 27 Nov | Restaurant order flow: menu, dish, cart, checkout, confirm | PASS, POST orders 201, cart 204, order persisted |
| 27 Nov | Checkout content | FAIL on c862916. PASS on 5f7dc9f: no address disables confirm; address added in the address book reaches the open checkout; order placed (POST orders 201, cart 204, order #3), payment shows cash on delivery |
| 27 Nov | Order tracking | FAIL: map is a static drawing, courier status is local simulation |
| 27 Nov | View-cart bar after add-to-cart | FAIL on c862916. PASS on 5f7dc9f: bar shows "عرض السلة — ١ صنف" with total, opens the cart, total matches the cart screen |
| 27 Nov | Startup calls before session | FAIL on c862916. PASS on 5f7dc9f: 23 API calls after reload, all 200, none with guest-user |
| 27 Nov | Booking: home, service detail | PASS (renders) |
| 27 Nov | Booking wizard on 7ca0d0b: day, slot, confirm screen, deposit step, confirmation | PASS end to end (availability 200, booking saved 200). Fix for the wizard route confirmed live |
| 27 Nov | After booking confirm: refresh of my bookings | FAIL on 7ca0d0b (401 with guest-user). PASS on c875002: no 401, list shows both bookings |
| 27 Nov | Booking wizard, full package (٢٠٠ ج) with full payment option | PASS: confirm and list update. Duration shows 45 min for the 75 min package (hardcoded) |
| 27 Nov | Booked slot (مححوز) | PASS: not selectable. DOUBT: a slot I had just booked still shows متاح (availability does not exclude it) |
| 27 Nov | Confirmation screen تمام | FAIL on c875002: only goes back one screen to the slots page, with the same slot still selected. Fix local (host closes the flow to booking home), unverified live |
| 27 Nov | My bookings: open details, cancel | PASS: cancel persists (PATCH 200, list refreshed). DOUBT: message says the deposit was refunded, but no real payment exists |
| 27 Nov | My bookings: إعادة جدولة, احجز تاني, الاتجاهات | FAIL: dead buttons. The events are emitted but the host handles none of them; directions has no action. Reschedule needs a backend endpoint first, not fixed |
| 27 Nov | Booking home greeting | FAIL: shows a hardcoded name (يوسف) instead of the signed-in user; wizard also hardcodes specialist, venue and duration (not fixed) |
| 27 Nov | Theme-mode screen | DOUBT: shows light selected on the dark platform |

## CI

- ci.yml: rule-11 check with negative fixture, per-package analyze and test
  with path filters, Flutter pinned 3.50.1. First runs failed (empty matrix,
  analyzer infos), fixed. 45927320972 green 33/33.
- Nightly cron has not run yet. Dependabot pub update: PRs not reviewed.

## Not done yet (tap-tests and checks)

- Booking: back navigation inside the wizard, past and canceled tabs, rating after a booking, chat and reminders screens.
- Component editing tap-test.
- App rename and delete tap-test.
- Playwright nightly scripts, OpenAPI contract check, composition matrix.
- Light theme of generated apps on a real device.
- Real device test of the APK flow after the latest changes.

## Doubtful items that could cause problems

1. Hardcoded booking data: greeting name, specialist, venue, duration.
2. Theme-mode default shows light while the platform is dark.
3. Platform apps list is stored on the device only.
4. Platform preview does not apply an app's theme.
5. Template and component lists are hardcoded in the platform app.
6. Tests with the Fake repositories hid the 401 and guest-user bugs. Only
   live checks reading backend statuses caught them.
7. Heavy parallel `flutter test` can fail loading; passes when run alone.

## Rules for adding entries

Date, what was run, exact result, and where the evidence is. A fix is listed
as verified only after a live re-check on the deployed build.

| 27 Nov | Dead buttons (reschedule, rebook, directions) and refund wording | FIXED locally: buttons hidden until wired (parent decision 06:00), refund claims removed from cancel note, policy text and confirm screen. Unverified live. Reschedule endpoint queued on backend |
| 27 Nov | Backend unreachable during the booking flow (cold boot) | FOUND: spinner never ended. FIXED locally: any load error shows a message and a retry button (حاول تاني); test network_failure_test. Unverified live |
| 27 Nov | Calls per page load | FAIL (standing criterion): 23 startup calls. Live checks hit the SnapDeploy 100 req/min per IP limit at 06:05 and every call failed with status 0. Target at most 8. See ROADMAP.md |
| 27 Nov | LIVE on 551ec7d (phone viewport, real taps, 30 API calls, all 200) | PASS: تمام returns to booking home. PASS: حجوزاتي shows only إلغاء (no dead buttons). PASS: no refund wording on confirm screen, details or cancel (cancel shows "تم إلغاء الحجز", the booking leaves the active list). FAIL (honesty): details page still shows "العربون المدفوع ٣٠ ج" though no real payment happened. Greeting "يوسف" still hardcoded |
| 27 Nov | Honest wording and real data in booking | FIXED locally (unverified live): no paid wording (العربون المطلوب, أكّد الحجز), greeting and avatar from the signed-in name (generic when missing), venue and duration come from the service and package (BookingSlotSelectionRequested carries them; specialist shows أي أخصائي متاح since service data has none). Tests: greeting with name, flow strings |
| 27 Nov | LIVE on 57a9cd9 (phone viewport, 30 calls, all 200) | PASS: greeting from session (E2E), avatar letter E; full package shows 75 min and venue from data; specialist shows أي أخصائي متاح; no paid wording on confirm (أكّد الحجز — العربون المطلوب ٥٠ ج, المطلوب, عربون / المبلغ كامل). Not tapped: confirm (avoid extra test bookings) |
| 27 Nov | Lazy per-template loading (host _ensureGroup) | LOCAL, unverified live: sign-in loads only profile, settings, notifications. Restaurant, store and booking data load once per session on the first route of that template. Needs live check: startup call count (expect about 3), each template opens with data, no 401, sign out and in as another user reloads. No host-level test exists for this (BannaApp is not unit-tested), so it is live-only coverage |
| 27 Nov | LIVE on 087596d: lazy loading | PASS: startup 5 calls (profiles, settings x2, notifications x2) all 200, was 25. booking-home loads 5 booking calls, catalog/menu loads 8 restaurant calls, /store loads 7 store calls, all 200, data shown. NOT verified: sign-out then sign-in resets (no sign-out button on the profile screen). FAIL (design): profile screen is English, Material white style, not the Midnight design, no sign-out. settings and notifications fetched twice at startup |
| 27 Nov | LOCAL, unverified live: profile screen Arabic + sign-out; startup dedupe | profile strings Arabic, sign-out button (ProfileSignOutRequested mapped by the host to auth signOut), removed the eager settings/notifications loadFor (core group already loads them once). Tests: profile 10, app 310 green, analyze clean. Needs live check: 5 -> 3 startup calls, sign-out then sign-in as another user resets groups |
| 27 Nov | LIVE on 8607b59: booking-chat, booking-reminders | PASS: both open with data from the backend (chat history, 3 reminder toggles, upcoming booking), all 200. FAIL: #/booking-rating opened a BLANK screen (no target set; nothing in the app calls startReview, so rating is unreachable from the UI). |
| 27 Nov | LOCAL, unverified live: booking-rating empty state | Arabic message instead of blank screen, widget test added (booking_rating 9 tests). Still open: nothing links a past booking to the rating screen |
| 27 Nov | LIVE on 8607b59: platform wizard, rename, delete, APK sheet | PASS: wizard (empty-name validation, template, component toggles, review), app details, rename persists after reload, delete asks confirmation, APK sheet states honestly that the build service is not connected. FAIL: ONE tap on "ابدأ البناء" created TWO apps with the SAME id (same millisecond), so rename and delete hit both. NOT REAL: apps, builds and the "جاهز للتحميل" status are local (browser storage, simulated progress), not backend |
| 27 Nov | LOCAL, unverified live: wizard double-create guard | page guard + unique ids; test added (app 311 tests) |
| 27 Nov | LOCAL, unverified live: honest draft wording | "جاهز للتحميل"/"قيد البناء" replaced by "مسودة جاهزة للمراجعة"/"جاري تجهيز المسودة" on the dashboard, details and activity (no real build exists) |

### Live check: edit components (8607b59 deployed, mobile viewport, 2026-11-27 09:19)
- Wizard (blank template, 5 components) -> details -> "تعديل المكوّنات": added 2 components, saved. Details list showed 7, persisted after reload. Activity log recorded the change. Delete confirm dialog works; test app removed.
- Known gap: the screen count stays "6 شاشات" after adding components (not recomputed).
| 27 Nov | LOCAL, unverified live (backend J1-J4 not deployed yet): reschedule, rate, package errors, specialist | core: patchJson + ApiException.code (2 tests). booking_flow: reschedule repo (PATCH bookings/{user}/{id}), Arabic messages for SLOT_TAKEN / DAY_CLOSED / NOT_RESCHEDULABLE / PACKAGE_NOT_FOUND / 401 / 403, availability reload after a conflict, reschedule mode in the cubit (reschedule_test.dart, 8 tests). my_bookings: "إعادة جدولة" on upcoming cards and detail, "قيّم" on past bookings without a review line, events carry the booking (4 tests). catalog: specialistName from service detail goes into the booking (1 test). Host wiring in main.dart (reschedule -> flow in reschedule mode, rate -> rating screen, refresh list on BookingRescheduled) has NO automated test, live check needed after backend deploy. App 311, core 15 green, analyze clean |
| 27 Nov | LOCAL, unverified live: my_bookings error mapping | NOT_CANCELABLE / BOOKING_NOT_FOUND / 401 give Arabic messages (1 test); needs the backend "code" field live |
| 27 Nov | LIVE (J1-J6 backend e3c5583 + zip of 7925dd2/d034dac), mobile viewport | PASS: reschedule button, calendar + slots in reschedule mode (availability 200), booked slots disabled with "محجوز", summary shows package/specialist/price/duration from the booking, specialist "أ. كريم عادل" comes from the catalog on a new booking, new "مسودات" wording on the dashboard. FAIL: confirming a reschedule sends PATCH and the browser blocks it (status 0): backend CORS does not allow PATCH (PUT gets a normal 401, PATCH "Failed to fetch"). The app shows "مش قادر أوصل للسيرفر" with no stuck spinner. NOT VERIFIED live: قيّم (the test user has no past bookings), 409 reschedule error messages (blocked by the same CORS issue) |
| 27 Nov | LIVE audit of the preview (13:00, before the fix) | The preview opens only the first catalog screen of the template, with no app shell. Bookings home: bottom tabs (حجوزاتي/حسابي), avatar, search bar, promo CTA, specialty tiles were drawn but dead; "الكل" labels dead. Store home: bell had no handler, search bar onTap was empty. Restaurant menu: nothing reaches orders/favorites/profile (no shell). Platform theme (dark) is inherited because the theme config is applied only by BuildConfig in generated APKs |
| 27 Nov | LOCAL, unverified live: preview dead-control cleanup (step 1) | Bookings home: tabs/avatar/search/specialties emit BookingNavRequested (host opens /my-bookings, /profile, /booking-search), promo CTA opens the service, dead "الكل" removed (booking_catalog 18 tests incl. home_navigation_test). Store home: search bar opens the search screen, dead bell removed (store_catalog 24). Host wiring in main.dart has no automated test |
| 27 Nov | LOCAL, unverified live: preview theme wrapper (step 2) | "معاينة التطبيق" runs the preview under the light template look (template colour) and restores the dark platform theme on return (app/test/preview_theme_test.dart). Needs a live visual check per template; ~136 hardcoded colours may still look wrong in light mode |
| 27 Nov | LOCAL, unverified live: preview tab shells (step 3) | "معاينة التطبيق" for bookings/store/restaurant opens /preview/<template>: bottom tabs over the real screens (bookings: الرئيسية/حجوزاتي/حسابي; store: +السلة/طلباتي; restaurant: المنيو/طلباتي/المفضلة/حسابي). app/test/preview_shell_test.dart covers lazy tab switching only. Needs live check that each tab loads data, no double app bars, back buttons behave |
| 27 Nov | LIVE (mobile viewport, prod dd25c59, test user E2E Demo) | Reschedule PATCH: 200 then list refresh 200, success toast shown (CORS fixed). Bookings preview: light theme + shell, الرئيسية/حجوزاتي/حسابي load data (200), no 401. Store preview: light purple theme, الرئيسية/السلة/طلباتي load (200; orders are backend-seeded demo data). Restaurant preview: menu loads, tabs shown. Found: (1) shell tab order reversed (LTR) , (2) bookings home drew a second bottom bar, (3) finishing a reschedule ("تمام") popped out of the preview back to the dashboard, (4) wording "تأجيل" for a reschedule. All four fixed locally, NOT yet live-verified. APK download not applicable: platform builds are a local simulation, the APK button stays disabled |
| 27 Nov | LOCAL, unverified live: network failures show an error instead of an endless spinner | core HttpApiClient: transport failures (no network, CORS block, 503 wake page, timeout 30s) and non-JSON 200 bodies become ApiException with a null status and an Arabic message, so every repository and cubit reaches its failure state with retry. Found live when the backend was down: the store cart spun forever. Tests: core 17 (2 new). App 313 green, analyze clean. Needs live check with the backend down and up |
| 27 Nov | LOCAL, unverified live: retry button on every failed load | core ErrorRetry widget (message + إعادة المحاولة, 1 widget test). Each loading cubit remembers its last load and exposes retry() (booking_branches, booking_catalog, booking_chat, booking_reminders, booking_search, catalog, my_bookings, store_cart, store_catalog, store_reviews, store_coupons, store_favorites, store_orders, store_payment, store_support, support). 22 full-screen failure branches now render ErrorRetry. Inline action errors (addresses, coupons, loyalty) keep plain text on purpose: they follow an action, not a load. booking_flow already had its own retry. Tests: store_cart retry cubit test (fail, then retry recovers); core 18; app 313; all feature packages green, analyze clean. Needs live check with the backend blocked: tap retry, then unblock and tap retry |
| 27 Nov | LOCAL, design approved by the user 27 Nov 15:24, unverified live: wizard component step redesign | Component cards with icon, plain-Arabic description, "بيضيف:" screens list, check toggle (app/lib/component_info.dart). Rendered via test/shots/wizard_shots_test.dart (SHOTS=1). Awaiting the user's design approval before any deploy; no live check yet |
| 27 Nov | LOCAL, unverified live: components step search, filters, partner hints | Search field, filter chips (الكل/المحدد/غير المحدد with counts) and a "يشتغل أحسن مع: X / ضيفه" hint in the wizard picker (componentPartners in component_info.dart). Suggestions only, not dependencies: features stay independent (Rule 11). test/wizard_picker_test.dart 2 tests. App 315 green, analyze clean. Needs live check after deploy |
| 27 Nov | LOCAL, unverified live: store catalog icons and images come from backend fields | core contentIcon/ContentImage (key table, neutral placeholder when null). store_catalog: nullable iconKey/imageUrl on StoreProduct and StoreCategory, parsed from the DTO; product card, product screen, categories screen and home chips no longer infer icons from category ids or names. Until the backend returns the fields the live app shows the neutral placeholder. Still hardcoded: store_cart, store_favorites, store_orders, restaurant catalog dishIcon. Tests: core 21, store_catalog 26 (2 new), app 315, analyze clean. Needs backend fields live, then phone check |
| 27 Nov | LOCAL, unverified live: cart, favorites, orders and restaurant dishes use backend iconKey/imageUrl | StoreCartEntry, StoreFavoriteProduct, StoreOrderLine and MenuItem carry nullable iconKey/imageUrl (DTO parsed); _itemIcon, favorites _icon, _lineIcon and dishIcon (name/id guessing) removed; ContentImage shows image, key icon, or neutral placeholder. Tests: store_cart 16, catalog 19, store_favorites 8, store_orders 11, app 315, analyze clean. Needs backend fields live (cart/order lines/favorites/menu items), then phone check |
| 27 Nov | LOCAL, unverified live: booking icons and photos from backend fields | BookingSpecialty (iconKey/imageUrl), SpecialistCard (imageUrl photo, initial as fallback), SearchVenue (iconKey/imageUrl) parsed from the DTOs; name-based icon switches in booking home and booking search removed; contentIcons gained barber/dental/spa/fitness. Tests: booking_catalog 19 (1 new), booking_search 6, app 315, analyze clean. Needs backend fields live, then phone check |
| 27 Nov | LOCAL, unverified live, not wired into the app: admin dashboard feature package | features/admin: AdminFeature, config (collections and field keys per backend admin contract draft v1), AdminCubit, AdminFormCubit, screens (collections, records, form with icon grid, toggle, reference dropdown, image URL/upload), FakeAdminRepository, SpringBootAdminRepository (paged list, POST/PUT/DELETE, read-only fields stripped, multipart media, 401/403/404/413 messages). core: MultipartApiClient + HttpApiClient.postMultipart. Tests: admin 19, core 23, app 315, analyze clean. Backend admin endpoints do not exist yet, so nothing is checked against a real server; content is still shared by all apps until the appId migration |
| 27 Nov | LOCAL, unverified live: بَنّاء web wired to backend apps/builds | app/lib/apps_api.dart (HttpAppsApi: list/create/update/delete, startBuild, build status, downloadApk with the Bearer header), core getJsonAny/getBytes, save_file (web blob download). Wizard creates the app on the server and uses the returned id; the app page shows the real build status (QUEUED..SUCCESS/FAILURE/TIMED_OUT), polled every 10 s; تحميل APK appears only on SUCCESS; old device-only apps upload once and are then removed locally; the static notice, timer-based fake progress and stale FAQ lines are gone. Tests: app 327 (apps_server_test: create, failed create, build lifecycle, failed build, rename/delete, upload-local, failed upload keeps the copy), core 27, analyze clean. Needs live check: wizard POST 200, build to SUCCESS on real GitHub Actions, APK download |
| 27 Nov | LOCAL, unverified live: APK download via signed link | The client no longer proxies the APK through the backend (it crashed the container). On click it asks GET .../builds/{id}/download-link (fresh each click, never cached) and hands the signed https URL to the browser by navigation (anchor, no fetch: the file host has no CORS). Progress: honest indeterminate state «جاري تجهيز التحميل» while the link is fetched, then the browser shows its own download bar; a toast says so. A real percentage bar is not possible without CORS on the file host. core getBytes removed. Tests: app 327 (fresh link per click), core 27, analyze clean. Needs live check after publish |
| 27 Nov | LOCAL, unverified live: no double upload of device apps | Reproduced in a test: two pages loading at once uploaded each device app twice (live account showed ttffft, jdhdi, دد twice). Fix: each device app is claimed in-process before the POST, storage is re-read right before sending, and a claimed app is left alone by the second run until the first removes it. Tests: app 328 (new: two stores bound at once upload once), core 27, analyze clean. Server-side dedupe not done: needs a backend change (name+settings hash), asked via parent |
| 28 Nov | LOCAL, unverified live: build progress, Arabic API errors, stale-version guard | (1) BuildProgressView: Arabic step label, step x of y, elapsed, bar marked as an estimate; indeterminate and number-free when the backend sends no progress; polling 4 s. (2) friendlyApiMessage maps DOWNLOAD_MOVED, BUILD_NOT_READY, BUILD_ALREADY_RUNNING, APP_NOT_FOUND and 401/403/404/409/410/429/5xx to Arabic; raw English backend text is never shown. (3) VersionGuard: bundle carries APP_VERSION (git sha), tools/build_web.sh writes version.txt beside it, the page reads it every 3 min with no-store and shows a reload banner when it differs. Build script refuses a host with /api/v1 (cause of the doubled-path incident). Tests: app 336, core 27, analyze clean. Needs live check after publish and a real build for the progress view |
| 28 Nov | LOCAL, unverified on a device: Android release manifest INTERNET permission | Found after the owner installed the APK of «متجري»: sign-in said «تعذر الاتصال بالسيرفر». Cause: app/android/app/src/main/AndroidManifest.xml had no INTERNET permission (only the debug and profile manifests do), so a release APK has no network at all. Fixed and guarded by a test. Needs a rebuilt APK installed on a phone to confirm. Related open issue: the sign-in screen of a generated app still says «جديد على بَنّاء؟» (platform wording) |
