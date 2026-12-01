#!/usr/bin/env bash
# P2-E step 8: check_design_layer.py must fail for each way a design file can
# escape the allow-list, and pass for the real tree. Works on a throw-away copy.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
bad=0
fresh() { rm -rf "$tmp/t"; mkdir -p "$tmp/t/docs" "$tmp/t/app/lib" "$tmp/t/app/assets"; cp "$here/docs/design-layer.json" "$tmp/t/docs/"; cp -r "$here/app/lib/design" "$tmp/t/app/lib/"; cp -r "$here/app/assets/design" "$tmp/t/app/assets/"; mkdir -p "$tmp/t/app/lib/shell"; }
expect() { # name want(0|1)
  python3 "$here/tools/check_design_layer.py" "$tmp/t" >/dev/null 2>&1; got=$?
  if [ "$got" != "$2" ]; then echo "FAIL $1: rc=$got want $2"; bad=1; fi; }
fresh; expect clean 0
fresh; echo '// DESIGN-LAYER' > "$tmp/t/app/lib/design/secrets.dart"; expect file-in-layer-root-not-allowed 1
fresh; echo '// DESIGN-LAYER' > "$tmp/t/app/lib/design/tokens/sub_dir_ok.dart"; expect allowed-path 0
fresh; mkdir "$tmp/t/app/lib/design/domain"; echo '// DESIGN-LAYER' > "$tmp/t/app/lib/design/domain/orders.dart"; expect unlisted-subdir 1
fresh; printf '// DESIGN-LAYER\nimport "../../apps_store.dart";\n' > "$tmp/t/app/lib/design/theme/x.dart"; expect imports-builder-code 1
fresh; printf '// DESIGN-LAYER\nimport "package:app_core/app_core.dart";\n' > "$tmp/t/app/lib/design/theme/x.dart"; expect imports-core-whole 1
fresh; printf '// DESIGN-LAYER\nimport "package:app_core/app_core.dart" show ApiClient;\n' > "$tmp/t/app/lib/design/theme/x.dart"; expect imports-core-api-client 1
fresh; printf '// DESIGN-LAYER\nimport "package:app_core/app_core.dart" show AppColors, Midnight;\n' > "$tmp/t/app/lib/design/theme/x.dart"; expect imports-core-theme-names 0
fresh; printf 'import "package:material_ui/material_ui.dart";\n' > "$tmp/t/app/lib/design/theme/x.dart"; expect missing-marker 1
fresh; printf '// DESIGN-LAYER\n' > "$tmp/t/app/lib/shell/new_look.dart"; expect marker-outside-layer 1
fresh; mkdir -p "$tmp/t/app/lib/shell/design"; echo x > "$tmp/t/app/lib/shell/design/a.dart"; expect design-dir-outside 1
fresh; sed -i 's#"app/assets/design/\*\*"#"app/**"#' "$tmp/t/docs/design-layer.json"; expect widened-allow-list 1
fresh; sed -i 's#"app/lib/design/theme/\*.dart"#"app/lib/main.dart"#' "$tmp/t/docs/design-layer.json"; expect allow-outside-roots 1
python3 "$here/tools/check_design_layer.py" "$here" >/dev/null 2>&1 || { echo "FAIL real tree"; bad=1; }
[ $bad = 0 ] && echo "design layer rule tests OK"
exit $bad
