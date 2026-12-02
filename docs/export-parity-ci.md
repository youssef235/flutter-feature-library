# Export parity CI contract

The planned `verify-export-parity.yml` workflow is `workflow_dispatch` only and
accepts one `features` input: a comma-separated list of selected feature IDs.
It builds the exported source, web output, and APK, then compares each output's
feature list with that selection. Any missing or additional feature fails the
workflow. The run summary reports a separate result for `source`, `web`, and
`apk`. The workflow file is added separately.
