# Feature depth map

An honest per-feature picture, written because the owner's impression is that
features feel like ready-made templates, not deeply built market features.
Columns: lines of Dart in `lib`, test files, Spring Boot repository present,
number of customizable options (module.yaml), and what is known. "not audited"
means nobody has checked the depth. Nothing here is a grade.

What the numbers say: every customer feature has real screens, a backend
module and tests, but each exposes only 1 to 3 customizable options, there is
no payment gateway, no push notifications, no real-time tracking, and the
content is seeded backend data without a dashboard to manage it yet. Those are
the gaps between "template" and "market feature".

| Feature | Dart lines | Test files | Backend repo | Options | Known state |
|---|---|---|---|---|---|
| `auth` | 1411 | 7 | yes | 2 | Email/password against the backend, session saved. Social login shows "coming soon". No password reset, no email/phone verification (not checked in code). |
| `profile` | 724 | 3 | yes | 2 | Real: name, phone, bio saved on the backend. No avatar upload, no stats, plain older style. Sign-out is shared with the platform session (point 3). |
| `settings` | 760 | 4 | yes | 3 | Language/notification preferences stored on the backend. |
| `notifications` | 852 | 5 | yes | 2 | In-app inbox only. No push notifications (no FCM). |
| `theme_mode` | 188 | 1 | no | 2 | Light/dark/system choice; not backend-driven; screen looks light on the dark platform. |
| `admin` | 1553 | 3 | yes | 1 | Dashboard package against the contract draft; not wired to the app. |
| `catalog` | 1709 | 7 | yes | 2 | Menu from the backend; icons/images move to backend fields (local commits, waiting for the backend). |
| `cart` | 1094 | 4 | yes | 2 | Verified live with order flow. |
| `orders` | 2369 | 5 | yes | 2 | Orders persisted (verified live). Tracking map is static and courier status is a local simulation. |
| `favorites` | 675 | 4 | yes | 1 | Backend list; verified in previews only. |
| `rating` | 840 | 4 | yes | 1 | Order/courier rating with tags and tip, backend. |
| `addresses` | 1109 | 4 | yes | 1 | Address book on the backend; no map picker. |
| `coupons` | 792 | 4 | yes | 1 | Backend coupons; no dashboard to create them yet (admin package not wired). |
| `loyalty` | 993 | 4 | yes | 1 | Backend points; no rules editor yet. |
| `support` | 794 | 4 | yes | 1 | Backend tickets/FAQ; no agent-side console. |
| `store_catalog` | 3313 | 7 | yes | 2 | Products from the backend; search runs on the backend. |
| `store_cart` | 1696 | 5 | yes | 1 | Verified in the store preview. |
| `store_payment` | 980 | 4 | yes | 1 | Stores payment-method records and installment plans. No payment gateway: nothing is charged. |
| `store_orders` | 1485 | 4 | yes | 1 | Backend orders; seeded data in the preview. |
| `store_favorites` | 671 | 4 | yes | 1 | Backend list. |
| `store_coupons` | 767 | 4 | yes | 1 | Backend coupons. |
| `store_support` | 838 | 4 | yes | 1 | Backend tickets/FAQ. |
| `booking_catalog` | 2460 | 5 | yes | 1 | Home, service detail, specialists from the backend. Venue cards emit an event the host does not handle (dead tap). One venue id is hardcoded in the home screen. |
| `booking_flow` | 2503 | 8 | yes | 1 | Verified live end to end (slot, deposit step, confirmation). Package duration shown wrongly in one case; booked slot may still show available. |
| `my_bookings` | 1320 | 7 | yes | 1 | Verified live: list, reschedule, rate. |
| `booking_reminders` | 664 | 1 | yes | 1 | Reminder preferences on the backend; no actual reminder is sent (no push). |
| `booking_rating` | 650 | 2 | yes | 1 | Backend reviews. |
| `booking_search` | 644 | 1 | yes | 1 | Backend search, but it runs only when Enter is pressed, not while typing. Results list is a fixed set on the backend. Selecting a result emits an event the host does not handle. |
| `booking_branches` | 598 | 1 | yes | 1 | Branch list from the backend; map not interactive (not checked in code). |
| `booking_chat` | 647 | 1 | yes | 1 | Thread load/send on the backend; no real-time delivery verified. |
