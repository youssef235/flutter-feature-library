# Feature composition verification

Produced by `python3 tools/verify_composition.py` (Linux, Flutter 3.50.1, Dart ^3.14). Each case uses `tools/compose.dart` (`--target web`) in a temporary copy, checks the registry and the pubspec feature block against the selected features plus their mandatory requirements (and auth), prunes the unreachable app source, and can build web with `flutter build web --release -t lib/main_generated.dart`.

Cases: 34 (29 catalog features one by one, 5 combinations). `admin` is exempt, see below.

## Results

| Case | Selected features | Compose | Isolation | Web build | Findings |
|---|---|---:|---:|---:|---|
| `feature:addresses` | `addresses` | PASS | PASS | not run | — |
| `feature:auth` | `auth` | PASS | PASS | not run | — |
| `feature:booking_branches` | `booking_branches` | PASS | PASS | not run | — |
| `feature:booking_catalog` | `booking_catalog` | PASS | PASS | not run | — |
| `feature:booking_chat` | `booking_chat` | PASS | PASS | not run | — |
| `feature:booking_flow` | `booking_flow` | PASS | PASS | not run | — |
| `feature:booking_rating` | `booking_rating` | PASS | PASS | not run | — |
| `feature:booking_reminders` | `booking_reminders` | PASS | PASS | not run | — |
| `feature:booking_search` | `booking_search` | PASS | PASS | not run | — |
| `feature:cart` | `cart` | PASS | PASS | not run | — |
| `feature:catalog` | `catalog` | PASS | PASS | not run | — |
| `feature:coupons` | `coupons` | PASS | PASS | not run | — |
| `feature:favorites` | `favorites` | PASS | PASS | not run | — |
| `feature:loyalty` | `loyalty` | PASS | PASS | not run | — |
| `feature:my_bookings` | `my_bookings` | PASS | PASS | not run | — |
| `feature:notifications` | `notifications` | PASS | PASS | not run | — |
| `feature:orders` | `orders` | PASS | PASS | not run | — |
| `feature:profile` | `profile` | PASS | PASS | not run | — |
| `feature:rating` | `rating` | PASS | PASS | not run | — |
| `feature:settings` | `settings` | PASS | PASS | not run | — |
| `feature:store_cart` | `store_cart` | PASS | PASS | not run | — |
| `feature:store_catalog` | `store_catalog` | PASS | PASS | not run | — |
| `feature:store_coupons` | `store_coupons` | PASS | PASS | not run | — |
| `feature:store_favorites` | `store_favorites` | PASS | PASS | not run | — |
| `feature:store_orders` | `store_orders` | PASS | PASS | not run | — |
| `feature:store_payment` | `store_payment` | PASS | PASS | not run | — |
| `feature:store_support` | `store_support` | PASS | PASS | not run | — |
| `feature:support` | `support` | PASS | PASS | not run | — |
| `feature:theme_mode` | `theme_mode` | PASS | PASS | PASS | — |
| `store-core` | `store_catalog`, `store_cart`, `store_payment`, `store_orders` | PASS | PASS | PASS | — |
| `restaurant-core` | `catalog`, `cart`, `orders`, `addresses` | PASS | PASS | PASS | — |
| `booking-core` | `booking_catalog`, `booking_flow`, `my_bookings`, `booking_rating` | PASS | PASS | PASS | — |
| `cross-domain` | `store_catalog`, `booking_catalog`, `notifications`, `theme_mode` | PASS | PASS | PASS | — |
| `shared-settings` | `profile`, `settings`, `theme_mode`, `notifications` | PASS | PASS | PASS | — |

## Totals (this run)

- Compose: 34/34 passed.
- Isolation: 34/34 passed.
- Web build: 6/6 executed passed. The remaining 28 cases were run with `--skip-web` (not built) to keep the run short: the 5 combinations and `feature:theme_mode` were built, the other single-feature cases were not. Run without `--skip-web` (about 45 s per case) to build all of them.

## Exempt

- `admin`: the platform's own store-admin module. It is imported by the builder app only, appears in no template preset and not in `AppTemplate.core`, so it has no entry in `feature-factories.json` by design and is never composed into a generated app. The verifier skips it explicitly instead of reporting a failure. Caveat: the open "blank" template could list it in the wizard, but "blank" is not in `composition-supported.json` and cannot be exported.

## What this verifier does not cover

- It composes with `tools/compose.dart`, not with `tools/export_source.py` (the path a user's export takes) and not through the wizard, so it does not prove wizard = preview = exported source.
- It prunes unreachable files itself before building, so "no unselected source" is checked for feature packages and by the compiler, not by scanning the exported tree.
- No rule 11 (cross-feature import) scan, and no per-template full-preset case; it uses only single features and 5 hand-picked combinations.
- No APK. An APK check needs the Android SDK/NDK and Gradle, `flutter build apk --release -t lib/main_generated.dart` per case, and inspection of the DEX and merged manifest for unselected features.

## Verdict

Compose and isolation hold for every composable feature and all tested combinations, and the 6 built cases compile. This is evidence for the web composition path only. Readiness for new features still needs the export path and the wizard/preview match checks above.
