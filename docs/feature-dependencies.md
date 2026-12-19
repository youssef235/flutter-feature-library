# Feature dependencies

Generated from `docs/feature-dependencies.json` by `tools/check_dependencies.py --write`. Do not edit by hand.
The JSON is what the platform build validator reads.

## How to read it

- **requires**: Mandatory. A build that selects the feature without all of these is invalid (FEATURE_DEPENDENCY_MISSING).
- **requires_any**: Mandatory group: at least one of the listed features. Unused so far.
- **suggests**: Recommended, never enforced. The wizard offers to add them.
- **conflicts**: Must never be selected together. Unused so far.
- **customizable**: Sub-parts the user can switch on or off at mount time (module.yaml configuration keys). These are not dependencies.
- **on_missing**: auto_add the required features when the user picked a template or a feature, and show what was added. Block only when auto_add is impossible.

**basis** says why a requirement exists:
- `code`: The code already depends on it (event wiring or a manifest entry).
- `product_rule`: A product decision approved by Youssef on 27 Nov 2026. Enforced like a code rule.
- `proposal`: Not approved yet. Not enforced. (None right now.)

**0 requirements are unapproved proposals.**

## Template presets

- **restaurant**: auth, catalog, cart, orders, favorites, rating, addresses, coupons, loyalty, support
- **store**: auth, store_catalog, store_cart, store_payment, store_orders, store_favorites, store_coupons, store_support, notifications, profile, settings, addresses
- **bookings**: auth, booking_catalog, booking_flow, booking_payment, my_bookings, booking_reminders, booking_rating, booking_search, booking_branches, booking_chat
- **blank**: auth, profile, settings, notifications (open: takes the features of any group)

## Shared

### `auth` - Accounts: sign in and sign up

Requires: nothing.

Customizable parts: `identifier_mode`, `social_login`.

Note: Login and sign-up ship together in one feature: sign-up cannot be built without sign-in. identifier_mode and social_login only change how the user identifies, they never remove sign-in.

### `profile` - Profile

Requires:
- `auth` (code): Manifest requires the user_identity capability that auth provides.

Customizable parts: `editable_fields`, `avatar`.

### `settings` - Settings

Requires: nothing.

Suggests:
- `theme_mode` (product_rule): Settings can show a theme picker; theme_mode is what applies and saves it.

Customizable parts: `languages`, `theme_picker`, `notifications_toggle`.

### `notifications` - Notifications

Requires:
- `auth` (product_rule): Notifications belong to a signed-in user.

Customizable parts: `grouping`, `mark_all_button`.

### `theme_mode` - Light / dark mode

Requires: nothing.

Customizable parts: `default_mode`, `persist_choice`.

Note: Overlaps with settings.theme_picker. If both are present the host applies theme_mode and settings only shows the choice.

### `admin` - Admin dashboard

Requires:
- `auth` (code): Admin calls use the signed-in owner's bearer token.

Customizable parts: `allow_image_url_entry`.

### `addresses` - Addresses

Requires:
- `auth` (product_rule): Addresses are per user.

Customizable parts: `max_addresses`.

### `banners` - Home banners

Requires: nothing.

Customizable parts: `auto_play`, `interval_seconds`, `max_banners`.

Note: Lands on the host's home through a named slot in app_core (FeatureSlots), so no catalog imports this package.


## Restaurant

### `catalog` - Restaurant menu and dishes

Requires: nothing.

Customizable parts: `ratings`, `calories`.

### `cart` - Restaurant cart

Requires:
- `catalog` (code): Cart lines arrive from the menu (DishAddedToCart, wired by the host).

Customizable parts: `coupons`, `service_fee`.

### `orders` - Restaurant checkout and orders

Requires:
- `cart` (code): Checkout snapshots the cart (CheckoutRequested).
- `auth` (product_rule): An order belongs to a user.

Suggests:
- `addresses` (product_rule): Delivery needs an address.
- `coupons` (product_rule): Lets the customer use a coupon at checkout.

Customizable parts: `pickup`, `notes`.

### `favorites` - Restaurant favorites

Requires:
- `catalog` (product_rule): Favorites are dishes from the menu. The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.
- `auth` (product_rule): Favorites are per user.

Suggests:
- `cart` (product_rule): Add-to-cart from favorites needs the cart (FavoriteAddToCartRequested).

Customizable parts: `ratings`.

### `rating` - Order rating

Requires:
- `orders` (product_rule): Rating is of a placed order (OrderRated). The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.

Customizable parts: `courier_tip`.

### `coupons` - Restaurant coupons

Requires:
- `cart` (product_rule): A coupon applies to a cart.

Customizable parts: `progress_visible`.

### `loyalty` - Loyalty points

Requires:
- `auth` (product_rule): Points are per user.
- `orders` (product_rule): Points are earned from orders.

Customizable parts: `redeem_enabled`.

### `support` - Restaurant support chat

Requires:
- `auth` (product_rule): Chat is per user.

Customizable parts: `quick_replies_enabled`.


## Store

### `store_catalog` - Store products and categories

Requires: nothing.

Customizable parts: `flash_sale_enabled`, `reviews_enabled`.

### `store_cart` - Store cart

Requires:
- `store_catalog` (code): Cart lines arrive from the product page (StoreProductAddedToCart, wired by the host).

Suggests:
- `store_payment` (product_rule): Checkout leads to the payment step.

Customizable parts: `free_shipping_threshold`.

### `store_payment` - Store payment step

Requires:
- `store_cart` (product_rule): Payment is for a cart that is being checked out.

Customizable parts: `installments_enabled`.

### `store_orders` - Store orders and tracking

Requires:
- `store_cart` (product_rule): Orders are created by store checkout.
- `auth` (product_rule): An order belongs to a user.

Customizable parts: `show_canceled_tab`.

### `prescription` - Prescription photo

Requires:
- `store_orders` (product_rule): A prescription belongs to a placed order: the photo is uploaded against the order number the customer already has.
- `auth` (product_rule): The upload is made as the signed-in customer, on that customer own order.

Customizable parts: none.

### `store_favorites` - Store favorites

Requires:
- `store_catalog` (product_rule): Favorites are store products. The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.
- `auth` (product_rule): Favorites are per user.

Customizable parts: `grid_columns`.

### `store_coupons` - Store coupons

Requires:
- `store_cart` (product_rule): A coupon applies to a cart.

Customizable parts: `history_enabled`.

### `store_support` - Store support chat

Requires:
- `auth` (product_rule): Chat is per user.

Customizable parts: `quick_replies_enabled`.


## Bookings

### `booking_catalog` - Booking: specialties, specialists, venues, services

Requires: nothing.

Customizable parts: `promo_enabled`.

Note: Provides specialist and service choice, which booking_flow needs.

### `booking_flow` - Booking: pick a time and confirm

Requires:
- `booking_catalog` (code): The flow starts from a chosen service and specialist (BookingSlotSelectionRequested, wired by the host).
- `auth` (code): The booking is saved for the signed-in user (userId).

Customizable parts: `deposit_option_enabled`.

### `booking_payment` - Appointment deposit

Requires:
- `booking_flow` (product_rule): The deposit is the payment side of a booking the flow has already confirmed; without that booking there is nothing to pay.
- `auth` (code): A payment intent belongs to the signed-in customer's account.

Customizable parts: none.

### `my_bookings` - My bookings

Requires:
- `auth` (code): The list is the signed-in user's bookings.
- `booking_flow` (product_rule): Without a way to book, the list is always empty.

Customizable parts: `cancel_enabled`.

### `booking_reminders` - Booking reminders

Requires:
- `my_bookings` (product_rule): Upcoming bookings feed the reminders (MyBookingsLoaded). The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.

Customizable parts: `travel_alert_enabled`.

### `booking_rating` - Booking rating

Requires:
- `my_bookings` (product_rule): Rating starts from a past booking (MyBookingRateRequested). The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.

Customizable parts: `tips_enabled`.

### `booking_search` - Booking search

Requires:
- `booking_catalog` (product_rule): Search results open venues and services from the catalog.

Customizable parts: `search_sort_enabled`.

### `booking_branches` - Booking branches

Requires:
- `booking_catalog` (product_rule): Branches are venues of the catalog.

Customizable parts: `directions_enabled`.

### `booking_chat` - Booking chat

Requires:
- `auth` (product_rule): Chat is per user.
- `booking_catalog` (product_rule): Chat is with a venue or specialist.

Customizable parts: `quick_replies_enabled`.
