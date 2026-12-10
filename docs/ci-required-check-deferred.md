# The baseline gate: local hook today, required check later

`tools/check_baseline.sh` is the web work's baseline gate: the import rules,
the source-export snapshot of three demo apps (store, restaurant, bookings),
and six app goldens.

## Why it is not a required check yet

It runs in `tools/git-hooks/pre-push` on every clone that installed it
(`bash tools/install_git_hooks.sh`). Making it a required check on pull
requests needs a runner, and this repo has none of its own: every workflow in
`.github/workflows` targets GitHub-hosted runners (`ubuntu-latest`,
`macos-latest`, `windows-latest`), and GitHub-hosted minutes are blocked for
this account. Adding a job there is not allowed, so the required check is
deferred until a self-hosted runner is registered on the repo. When that
happens, the job is one step: `bash tools/check_baseline.sh`.

## Two traps this gate already hit

- The export reads `git archive HEAD`, so the snapshot refuses to run on a
  tree with uncommitted source: commit first, then run the gate. Build output
  (`app/build`, Gradle's `app/android/.kotlin/`) and `pubspec.lock` are
  ignored, because they are not part of the export.
- The library commit is stamped into `README-EXPORT.md` and
  `build-metadata.json`. The snapshot blanks `library_sha`, `source_sha256`
  and `input_sha256` before hashing, so a commit alone never moves the
  baseline.

## Correction on `check_template_branches.py`

The first diagnosis (the allow-list entry for `details_page.dart` was stale)
was wrong: that entry still matched at line 169. What was actually broken is
that six template-name branches were never listed, and the gate's own test
looked for the old `==` text of a line that had become `!=`. Fixed in the
allow-list and `tools/test_template_branches.sh`, with no change to
`apps_store.dart` or `pages/`.
