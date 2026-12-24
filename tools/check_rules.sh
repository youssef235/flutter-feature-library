#!/usr/bin/env bash
# Rule 11: a feature never imports another feature package.
# Usage: tools/check_rules.sh [features_dir]   (default: features)
set -u
root="${1:-features}"
bad=0
for dir in "$root"/*/; do
  name=$(basename "$dir")
  own="feature_${name}"
  hits=$(grep -rnE "import ['\"]package:feature_[a-z_]+/" "$dir/lib" 2>/dev/null | grep -v "package:${own}/" || true)
  if [ -n "$hits" ]; then
    echo "RULE 11 VIOLATION in $name:"; echo "$hits"; bad=1
  fi
done
# P2-B: manifests are valid and every generated file matches them.
if ! python3 "$(dirname "$0")/manifests.py"; then bad=1; fi
# P2-B: tampered manifest inputs must be rejected (real tree only).
if [ "$root" = "features" ] && ! bash "$(dirname "$0")/test_manifests.sh" >/dev/null; then echo "manifest negative scenarios FAILED"; bad=1; fi
# The dashboard's copy of every feature's settings matches the manifests.
if ! python3 "$(dirname "$0")/gen_feature_settings.py" --check; then bad=1; fi
if [ "$root" = "features" ] && ! python3 "$(dirname "$0")/test_gen_feature_settings.py" >/dev/null; then echo "feature settings generator tests FAILED"; bad=1; fi
# Feature dependency map must match the features on disk and the templates.
if ! python3 "$(dirname "$0")/check_dependencies.py"; then bad=1; fi
# Multi-platform foundation: per-feature output targets (manifest targets + docs/platform_support.json) are current and consistent.
if ! python3 "$(dirname "$0")/platform_targets.py"; then bad=1; fi
if [ "$root" = "features" ] && ! python3 "$(dirname "$0")/test_platform_targets.py" >/dev/null 2>&1; then echo "platform targets tests FAILED"; bad=1; fi
# D9: the generated app and the neutral shell never reach builder code.
if ! python3 "$(dirname "$0")/check_generated_imports.py"; then bad=1; fi
# P2-C: vector file is well formed and current; no template-name branching.
if [ "$root" = "features" ] && ! python3 "$(dirname "$0")/check_resolver_vectors.py"; then bad=1; fi
# P2-E step 7: build scripts take a preset id or a blueprint.
if [ "$root" = "features" ] && ! bash "$(dirname "$0")/test_gen_scripts.sh"; then bad=1; fi
# P2-E step 10: presets JSON and the generated Dart agree; no template-name branch outside the allow-list.
if [ "$root" = "features" ]; then
  if ! python3 "$(dirname "$0")/gen_presets.py" --check; then bad=1; fi
  if ! python3 "$(dirname "$0")/check_template_branches.py"; then bad=1; fi
  if ! bash "$(dirname "$0")/test_template_branches.sh"; then bad=1; fi
fi
# P2-E step 9: the source export is reproducible (needs git and dart; skipped without them).
if [ "$root" = "features" ] && command -v dart >/dev/null && git rev-parse HEAD >/dev/null 2>&1; then
  if ! bash "$(dirname "$0")/test_export_source.sh"; then bad=1; fi
  if ! bash "$(dirname "$0")/test_check_web_version.sh"; then bad=1; fi
  if ! python3 "$(dirname "$0")/test_verify_triple_match.py"; then bad=1; fi
  if ! python3 "$(dirname "$0")/test_source_baseline.py"; then bad=1; fi
fi
# Source = APK = selection gate used by build-apk.yml: its own tests must pass.
if [ "$root" = "features" ] && ! python3 "$(dirname "$0")/test_verify_artifacts.py"; then bad=1; fi
# Card art: every catalog feature has a valid SVG (and the check itself is tested).
if [ "$root" = "features" ]; then
  python3 "$(dirname "$0")/test_check_feature_art.py" || bad=1
  python3 "$(dirname "$0")/check_feature_art.py" || bad=1
fi
# Connector wiring report (read-only tool used to plan the connector split).
if [ "$root" = "features" ] && ! python3 "$(dirname "$0")/test_connector_wiring_report.py" >/dev/null 2>&1; then echo "connector wiring report test FAILED"; bad=1; fi
# The dead-button gate's own checks: its parsing, its verdict and the rule that
# a control is only silenced with a written reason. No device needed.
if [ "$root" = "features" ] && ! python3 "$(dirname "$0")/dead_button_gate.py" --self-test >/dev/null; then echo "dead button gate self-test FAILED"; bad=1; fi
# P2-E step 8: design files stay inside the allow-list (docs/design-layer.json).
if [ "$root" = "features" ]; then
  if ! python3 "$(dirname "$0")/check_design_layer.py"; then bad=1; fi
  if ! bash "$(dirname "$0")/test_design_layer.sh"; then bad=1; fi
fi
exit $bad
