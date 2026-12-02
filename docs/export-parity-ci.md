# Export parity CI contract

The `verify-export-parity.yml` workflow is `workflow_dispatch` only (never
push / pull_request / schedule) and accepts one `features` input: a
comma-separated list of selected feature IDs, exactly as the wizard selected
them, plus a `template` choice (`store` or `bookings`) and an optional
`library_ref`.

Three jobs run independently:

- `source`: exports the source zip through the wizard path
  (`tools/export_source.py`) and compares the feature list in its
  `build-metadata.json` with the resolved selection (the input plus `auth`
  and any `requires`, resolved by `tools/compose.dart --print`).
- `web` and `apk`: export the same source, verify the composed
  `app/lib/generated/registry.g.dart` inside the export lists exactly the
  resolved features (the registry is what the build compiles in), then build
  the real output from that export.

Any missing or additional feature fails the job. The final `summary` job
writes a per-output table (`source`, `web`, `apk`) to the run summary and
fails the run if any output did not pass. All jobs run on ubuntu runners.

Run it from the Actions tab: `verify-export-parity` > Run workflow > enter
the wizard's feature selection.
