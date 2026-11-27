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
- `product_rule`: A rule Youssef stated himself (none are recorded yet; his 27 Nov examples are covered by code: purchase needs cart + catalog, booking needs specialist choice, sign-up ships with sign-in).
- `proposal`: My suggested rule. Needs Youssef's approval before the platform enforces it.

**24 requirements are proposals** and need Youssef's approval before the platform enforces them.

## Template presets

- **restaurant**: auth, catalog, cart, orders, favorites, rating, addresses, coupons, loyalty, support
- **store**: auth, store_catalog, store_cart, store_payment, store_orders, store_favorites, store_coupons, store_support
- **bookings**: auth, booking_catalog, booking_flow, my_bookings, booking_reminders, booking_rating, booking_search, booking_branches, booking_chat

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
- `theme_mode` (proposal): Settings can show a theme picker; theme_mode is what applies and saves it.

Customizable parts: `languages`, `theme_picker`, `notifications_toggle`.

### `notifications` - Notifications

Requires:
- `auth` (proposal): Notifications belong to a signed-in user.

Customizable parts: `grouping`, `mark_all_button`.

### `theme_mode` - Light / dark mode

Requires: nothing.

Customizable parts: `default_mode`, `persist_choice`.

Note: Overlaps with settings.theme_picker. If both are present the host applies theme_mode and settings only shows the choice.

### `admin` - Admin dashboard

Requires:
- `auth` (code): Admin calls use the signed-in owner's bearer token.

Customizable parts: `allow_image_url_entry`.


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
- `auth` (proposal): An order belongs to a user.

Suggests:
- `addresses` (proposal): Delivery needs an address.
- `coupons` (proposal): Lets the customer use a coupon at checkout.

Customizable parts: `pickup`, `notes`.

### `favorites` - Restaurant favorites

Requires:
- `catalog` (proposal): Favorites are dishes from the menu. The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.
- `auth` (proposal): Favorites are per user.

Suggests:
- `cart` (proposal): Add-to-cart from favorites needs the cart (FavoriteAddToCartRequested).

Customizable parts: `ratings`.

### `rating` - Order rating

Requires:
- `orders` (proposal): Rating is of a placed order (OrderRated). The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.

Customizable parts: `courier_tip`.

### `addresses` - Addresses

Requires:
- `auth` (proposal): Addresses are per user.

Customizable parts: `max_addresses`.

### `coupons` - Restaurant coupons

Requires:
- `cart` (proposal): A coupon applies to a cart.

Customizable parts: `progress_visible`.

### `loyalty` - Loyalty points

Requires:
- `auth` (proposal): Points are per user.
- `orders` (proposal): Points are earned from orders.

Customizable parts: `redeem_enabled`.

### `support` - Restaurant support chat

Requires:
- `auth` (proposal): Chat is per user.

Customizable parts: `quick_replies_enabled`.


## Store

### `store_catalog` - Store products and categories

Requires: nothing.

Customizable parts: `flash_sale_enabled`, `reviews_enabled`.

### `store_cart` - Store cart

Requires:
- `store_catalog` (code): Cart lines arrive from the product page (StoreProductAddedToCart, wired by the host).

Suggests:
- `store_payment` (proposal): Checkout leads to the payment step.

Customizable parts: `free_shipping_threshold`.

### `store_payment` - Store payment step

Requires:
- `store_cart` (proposal): Payment is for a cart that is being checked out.

Customizable parts: `installments_enabled`.

### `store_orders` - Store orders and tracking

Requires:
- `store_cart` (proposal): Orders are created by store checkout.
- `auth` (proposal): An order belongs to a user.

Customizable parts: `show_canceled_tab`.

### `store_favorites` - Store favorites

Requires:
- `store_catalog` (proposal): Favorites are store products. The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.
- `auth` (proposal): Favorites are per user.

Customizable parts: `grid_columns`.

### `store_coupons` - Store coupons

Requires:
- `store_cart` (proposal): A coupon applies to a cart.

Customizable parts: `history_enabled`.

### `store_support` - Store support chat

Requires:
- `auth` (proposal): Chat is per user.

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

### `my_bookings` - My bookings

Requires:
- `auth` (code): The list is the signed-in user's bookings.
- `booking_flow` (proposal): Without a way to book, the list is always empty.

Customizable parts: `cancel_enabled`.

### `booking_reminders` - Booking reminders

Requires:
- `my_bookings` (proposal): Upcoming bookings feed the reminders (MyBookingsLoaded). The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.

Customizable parts: `travel_alert_enabled`.

### `booking_rating` - Booking rating

Requires:
- `my_bookings` (proposal): Rating starts from a past booking (MyBookingRateRequested). The feature has its own repository and runs alone; the partner only supplies the entry point, so this is a product decision, not a code necessity.

Customizable parts: `tips_enabled`.

### `booking_search` - Booking search

Requires:
- `booking_catalog` (proposal): Search results open venues and services from the catalog.

Customizable parts: `search_sort_enabled`.

### `booking_branches` - Booking branches

Requires:
- `booking_catalog` (proposal): Branches are venues of the catalog.

Customizable parts: `directions_enabled`.

### `booking_chat` - Booking chat

Requires:
- `auth` (proposal): Chat is per user.
- `booking_catalog` (proposal): Chat is with a venue or specialist.

Customizable parts: `quick_replies_enabled`.
