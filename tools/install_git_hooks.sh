#!/usr/bin/env bash
# Points this clone's git hooks at tools/git-hooks/ (nothing is copied).
set -eu
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
git -C "$root" config core.hooksPath tools/git-hooks
chmod +x "$root"/tools/git-hooks/*
echo "hooks path set to tools/git-hooks (pre-push runs tools/check_baseline.sh)"
