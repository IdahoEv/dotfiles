#!/usr/bin/env bash
# The review cycle runs the project's documented FAST/FULL commands. Keep those
# commands runnable: no deleted workflow suites and no missing test paths.
set -euo pipefail

tools_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo="$(dirname "$tools_dir")"
pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1" >&2; exit 1; }

fast="$(grep -E '^- \*\*FAST\*\*' "$repo/CLAUDE.md" || true)"
full="$(grep -E '^- \*\*FULL\*\*' "$repo/CLAUDE.md" || true)"

[ -n "$fast" ] || fail "CLAUDE.md documents no FAST command"
[ -n "$full" ] || fail "CLAUDE.md documents no FULL command"
pass "CLAUDE.md documents FAST and FULL"

grep -q 'tools/project-test-commands.test.sh' <<<"$fast" || fail "FAST must run tools/project-test-commands.test.sh"
pass "FAST runs the project test-commands test"

for suite in fast full; do
  names="$(grep -oE '(tools|dot_claude/skills/workflow)/[A-Za-z0-9._*-]+\.test\.sh' <<<"${!suite}" || true)"
  [ -n "$names" ] || fail "$suite names no test paths"
  for t in $names; do
    # shellcheck disable=SC2086
    compgen -G "$repo/$t" >/dev/null || fail "$suite names a missing test: $t"
  done
done
pass "every test FAST and FULL name exists"

for deleted in tools/workflow-manifest.test.sh tools/cloud-workflow-adapter.test.sh tools/cloud-workflow-bootstrap.test.sh; do
  grep -qF "$deleted" <<<"$fast$full" && fail "FAST or FULL references deleted test $deleted"
done
pass "FAST and FULL name no deleted workflow tests"
