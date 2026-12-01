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

Not done yet: `compose.dart` and `host/generated_app.dart` still pick the store preset
(`previewTabs['store']!`); that is steps 8-9 / P2-H.
