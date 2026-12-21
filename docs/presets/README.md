# Presets

One JSON file per template. `tools/gen_presets.py` turns them into
`app/lib/presets/presets.g.dart` and `app/lib/templates.g.dart` (`--check` fails on drift).

Build scripts (P2-E step 7). The template argument of `tools/gen_app.sh` and
`tools/build_web_generated.sh` is a preset id (`store`) or `@blueprint.json`
(the shape the app sends: `{"name", "settings": {"template", "features"}}`; a flat
`{"template", "features"}` also works). An unknown preset stops the build. With no
features given, `build_web_generated.sh` uses the blueprint's list, else the preset's
components. Old calls with a preset id keep working. Lookups: `tools/preset_info.py`.
Test: `tools/test_gen_scripts.sh` (part of `check_rules.sh`).

Done (steps 8-9 / P2-H), as measured 2026-12-21: `compose.dart` composes the
blueprint's own feature list and `host/generated_app.dart` takes the tabs from
`GeneratedConfig.tabsFor(widget.template)`, so a generated app shows its own
template's tabs, never the store's.

Still refused by design: mixing features from two templates in one app. With a
concrete template, `compose.dart --template store` stops with "features
booking_catalog, ... do not belong to template \"store\"" (the check is
`templateMismatch`); only an open template (`blank`) composes an arbitrary mix.
Composing the same mix without `--template` resolves and `flutter analyze` is
clean, so the refusal is the rule, not a broken build.

`previewAppId` decides whether a preset's preview signs in to a real template app
(`tpl-store`, `tpl-pharmacy`, `tpl-bookings`) or runs on the in-memory fakes
(null). A preset with an app id whose app does not exist on the server fails the
preview with 403 PREVIEW_NOT_ALLOWED.
