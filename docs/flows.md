# User flows

What happens from picking components to a running app, per template. States
what is real today. "Local" means stored on the device only.

## Common platform flow (all templates)

1. **Sign in or register** on the platform (backend auth, session kept across
   reloads). A new account starts with no apps.
2. **New app** opens the wizard, four steps: template, name, components,
   review.
   - Template: restaurant, store or bookings (blank also exists).
   - Name: at least two characters.
   - Components: the template's preset comes pre-selected. A search box and
     filters (all / selected / not selected) help find a component; each card
     says what it adds, and a hint suggests recommended partners that are not
     selected. At least one component is required. Requirements marked `code` in
     `docs/feature-dependencies.md` are added automatically when you press Next, and
     the review step lists what was added. Proposal rules are not enforced yet.
   - Review, then "ابدأ البناء".
3. **Details page**: the app is saved as a draft (local, per user, not on the
   backend yet). The progress bar is time-based and labelled "draft ready for
   review". No real build is connected: the APK button is disabled and says
   so. Rename, edit components and delete work.
4. **Preview** ("معاينة التطبيق") opens the template's real screens with real
   backend data inside a bottom-tab shell. It shows the whole template, not
   only the selected components.

## Restaurant

Preset: auth, catalog, cart, orders, favorites, rating, addresses, coupons,
loyalty, support. Preview tabs: menu, my orders, favorites, my account.
Customer flow in the preview: browse menu, open a dish and customize it, add
to cart (a view-cart bar appears), checkout (needs a saved address; cash on
delivery), order is created on the backend, tracking and history, rating.
Tracking is a static map with simulated courier status. Parked: some
restaurant items are paused by decision.

## Store

Preset: auth, store_catalog, store_cart, store_payment, store_orders,
store_favorites, store_coupons, store_support. Preview tabs: home, cart,
my orders, my account. Flow: browse products, add to cart, apply a coupon,
checkout, orders list. Seeded demo orders come from the backend; the
checkout copy must not claim real card payment.

## Bookings

Preset: auth, booking_catalog, booking_flow, my_bookings, booking_reminders,
booking_rating, booking_search, booking_branches, booking_chat. Preview tabs:
home, my bookings, my account. Flow: pick a service, pick a specialist,
choose a day and slot, confirm, deposit or full payment choice, confirmation,
then the booking appears in my bookings. From there the customer can
reschedule (PATCH, verified live) or rate a past booking. Open issue seen
live: a just-booked slot may still show as available.

## Not built yet

Real APK build tied to the apps list, apps stored on the backend, the admin
dashboard wired to a generated app, preview limited to the selected
components, enforcement of the proposal dependency rules.
