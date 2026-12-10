# Per-feature parity: preview, source, APK

His bar from 6 Dec: he goes through every feature one by one and each must work
in the APK exactly as it does in the preview. Nothing static anywhere, in any
app type.

## What a check can prove, and what it cannot

Three different claims, never merged into one:

| column | what it means | how it is established |
|---|---|---|
| in apk | the feature's library is inside the built app | `package:feature_<id>/` in `libapp.so`, all three ABIs |
| screen | the feature's own UI text is inside the built app | a distinctive literal from that feature's source, found as UTF-8 or UTF-16LE in `libapp.so` |
| runtime | a person used it on a phone and it worked | only from `--device-results`, i.e. what was seen |

A feature is never called working because its code is present. The runtime
column says `needs a device` until somebody writes down what they saw.

## Running it

```
tools/feature_parity.py --apk app.apk --source app-source.zip \
    [--device-results results.json] [--inspect-drift] [--out table.md]
```

`--device-results` is a small JSON the person doing the tap-through writes:

```json
{"store_cart": "ok", "store_orders": "crash when opening an order"}
```

## The pairing guard, and why it exists

On 10 Dec the checker was pointed at a real APK and a source zip that belonged
to a different app. It reported two features ABSENT. Both verdicts were about
the wrong app. A checker that can silently judge the wrong build is worse than
no checker, so it now refuses unless:

- the APK's package id (read from its binary manifest) equals the source
  export's own id (`blueprint.settings.packageId`, or `build-metadata.app_id`
  hashed the way `tools/gen_app.sh` does it), and
- the APK carries no feature the source zip does not know about (which would
  mean the zip is a different build). `--inspect-drift` reads the table anyway,
  for diagnosis only.

## Measured, 10 Dec 2026, on the APK sent to the client at 18:20

`app.a486002cbcadc0d8b`, 60,198,098 bytes, debug-signed.

| feature | in APK | screen marker | runtime |
|---|---|---|---|
| `auth` | yes | yes | needs a device |
| `profile` | yes | yes | needs a device |
| `settings` | yes | yes | needs a device |
| `notifications` | yes | yes | needs a device |
| `store_catalog` | yes | yes | needs a device |
| `booking_catalog` | yes | yes | needs a device |
| `booking_flow` | yes | yes | needs a device |
| `store_cart` | yes | yes | needs a device |
| `my_bookings` | yes | yes | needs a device |

The APK carries `my_bookings`. The source zip exported at 15:38 does not, which
is what made an earlier run of this check look like a missing feature: that zip
was not the build he installed. The zip for build `1a27fd13` is now held and the
run above uses it, so the table is built on the build he actually tested.

## The tap list handed to him for that APK

1. «حجوزاتي» → any booking → booking details: under the booking number, a
   «العميل» row and a «التليفون» row.
2. Sign-in screen → «نسيت كلمة المرور» → type the email → send → the dashboard
   shows the request exactly once.
3. «المتجر» → any product → add to cart → open the cart: the product with its
   name and price.

## Environment limits

There is no emulator, no system image and no `/dev/kvm` in the build
environment, and a single command is capped at about two minutes while an APK
build takes around twelve. Runtime proof therefore belongs to him, which is how
he already works: he does the final build and test himself.

The table above was regenerated against the source zip for build `1a27fd13` (the one he tested), not the older 15:38 export. The older export had no `my_bookings`, so an earlier version of this table listed 8 features and left the bookings list out; the app he has does include it.

## The source zip for the APK he tested

Retrieved 2026-12-10 21:48 from the dashboard's own source link, not rebuilt:

- build `1a27fd13-c397-4ad8-bcaf-560f2cc816c0`, app `4e0fb89c-ea4e-4df8-9582-a15220143a6e`,
  `GET /api/v1/apps/{userId}/{appId}/builds/{buildId}/download-source-link` as the QA account.
- `app-4e0fb89c-ea4e-4df8-9582-a15220143a6e-source.zip`, 3,255,605 bytes,
  sha256 `08e49c9f3d4a5537…` (local copy `/downloads/qa-source-1a27fd13.zip`).
- `build-metadata.json` inside it: `app_id` and `package_id app.a486002cbcadc0d8b` match the APK,
  `features` is the same 9, `input_sha256 9adad126…`.
- `tools/print_apk_features.py --apk qa-booking.apk --source qa-source-1a27fd13.zip`:
  pairing OK on package id, 9/9 features present, control absent.

Earlier note that this zip was "not retrievable" was about the backend's side (403 NOT_APP_OWNER,
no server key, no shell). The dashboard link path does have it. Drift closed.
