#!/usr/bin/env bash
# wf-context.test.sh — behavioral checks for wf-context.sh.
#
#   wf-context.test.sh
#
# Plain script, exits non-zero on failure. HOME is a temp dir so the real
# ~/.config can't leak in; chezmoi is stubbed on PATH. Run the source copy,
# never the deployed ~/.claude one (that is the version being replaced).

set -uo pipefail
SKILL_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WC="$SKILL_DIR/executable_wf-context.sh"
pass=0 fail=0

check() {  # <description> <expected> <actual>
  if [ "$2" = "$3" ]; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    printf 'FAIL %s\n  expected: [%s]\n  actual:   [%s]\n' "$1" "$2" "$3" >&2
  fi
}

has() {  # <description> <text> <fixed string>
  case "$2" in *"$3"*) r=yes ;; *) r=no ;; esac
  check "$1" yes "$r"
}

fact() { printf '%s\n' "$1" | sed -n "s/^$2=//p" | head -1; }

ROOT="$(cd -P "$(mktemp -d "${TMPDIR:-/tmp}/wf-context-test.XXXXXX")" && pwd)"
trap 'rm -rf "$ROOT"' EXIT
export HOME="$ROOT/home"; mkdir -p "$HOME"
export TMPDIR="$ROOT/tmp"; mkdir -p "$TMPDIR"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
unset CLAUDE_JOB_DIR CHEZMOI_BROKEN_SOURCE

# ---- fixtures ---------------------------------------------------------------
ORIGIN="$ROOT/origin.git"
git init -q --bare -b main "$ORIGIN"
WORK="$ROOT/work"
git clone -q "$ORIGIN" "$WORK" 2>/dev/null || {
  git init -q -b main "$WORK"; git -C "$WORK" remote add origin "$ORIGIN"; }
mkdir -p "$WORK/dot_claude/skills/workflow"
printf '# ignored\n' > "$WORK/.chezmoiignore"
printf 'global claude\n' > "$WORK/dot_claude/CLAUDE.md.tmpl"
printf '{}\n' > "$WORK/dot_claude/modify_private_settings.json.tmpl"
printf 'skill\n' > "$WORK/dot_claude/skills/workflow/SKILL.md"
git -C "$WORK" add -A
git -C "$WORK" commit -q -m init
git -C "$WORK" push -q -u origin main

# The deploy clone uses chezmoi's conventional source path.
DEPLOY="$HOME/.local/share/chezmoi"
git clone -q "$ORIGIN" "$DEPLOY"
git -C "$DEPLOY" config pull.rebase true

# Advance origin so the deploy clone is one behind it.
printf 'later\n' > "$WORK/later.txt"
git -C "$WORK" add -A
git -C "$WORK" commit -q -m later
git -C "$WORK" push -q

# A separate dev clone with a ticket worktree: two commits ahead, no upstream.
DEV="$ROOT/devsrc"
git clone -q "$ORIGIN" "$DEV"
git -C "$DEV" worktree add -q --no-track -b Is310-ticket "$ROOT/ticket" origin/main
printf 'a\n' > "$ROOT/ticket/a.txt"
git -C "$ROOT/ticket" add -A
git -C "$ROOT/ticket" commit -q -m a
printf 'b\n' > "$ROOT/ticket/b.txt"
git -C "$ROOT/ticket" add -A
git -C "$ROOT/ticket" commit -q -m b

PLAIN="$ROOT/plain"
git init -q -b main "$PLAIN"
git -C "$PLAIN" commit -q --allow-empty -m init

B="$ROOT/bare"
git clone -q --bare "$ORIGIN" "$B/.bare"
printf 'gitdir: ./.bare\n' > "$B/.git"
git -C "$B" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git -C "$B" worktree add -q "$B/main" main

# ---- chezmoi stub -----------------------------------------------------------
BIN="$ROOT/bin"; mkdir -p "$BIN"
cat > "$BIN/chezmoi" <<'SH'
#!/usr/bin/env bash
src=""; args=()
while [ $# -gt 0 ]; do
  case "$1" in
    -S|--source) src="$2"; shift 2 ;;
    *) args+=("$1"); shift ;;
  esac
done
[ -n "$src" ] || src="${CHEZMOI_DEPLOY:-}"
printf 'src=%s args=%s\n' "$src" "${args[*]-}" >> "$CHEZMOI_LOG"
set -- ${args[@]+"${args[@]}"}
cmd="${1:-}"; shift || true
case "$cmd" in
  source-path)
    [ "${CHEZMOI_BROKEN_SOURCE:-}" = "$src" ] && [ $# -gt 0 ] && exit 1
    if [ $# -eq 0 ]; then printf '%s\n' "$src"; exit 0; fi
    [ "${1:-}" = -- ] && shift
    rel="${1:-}"; rel="${rel#"$HOME"/.claude/}"
    case "$rel" in
      CLAUDE.md)      cand="dot_claude/CLAUDE.md.tmpl" ;;
      settings.json)  cand="dot_claude/modify_private_settings.json.tmpl" ;;
      *)              cand="dot_claude/$rel" ;;
    esac
    [ -e "$src/$cand" ] && { printf '%s\n' "$src/$cand"; exit 0; }
    exit 1 ;;
  managed)
    [ "${CHEZMOI_BROKEN_SOURCE:-}" = "$src" ] && exit 1
    printf '.claude\n'; exit 0 ;;
esac
exit 1
SH
chmod +x "$BIN/chezmoi"
export CHEZMOI_DEPLOY="$DEPLOY" CHEZMOI_LOG="$ROOT/chezmoi.log"

# Counts `git fetch` calls, for the "scan each checkout once" checks.
REAL_GIT="$(command -v git)"
GW="$ROOT/gitwrap"; mkdir -p "$GW"
cat > "$GW/git" <<SH
#!/usr/bin/env bash
if [ -n "\${GIT_FETCH_LOG:-}" ]; then
  for a in "\$@"; do
    [ "\$a" = fetch ] && { echo fetch >> "\$GIT_FETCH_LOG"; break; }
  done
fi
exec "$REAL_GIT" "\$@"
SH
chmod +x "$GW/git"

run_facts()       { (cd "$1" && PATH="$BIN:$PATH" "$WC" 2>/dev/null); }
run_facts_counted() { (cd "$1" && PATH="$BIN:$GW:$PATH" "$WC" 2>/dev/null); }
run_srcpath()     { (cd "$1" && PATH="$BIN:$PATH" "$WC" srcpath "$2" 2>&1); }
run_srcpath_rc()  { (cd "$1" && PATH="$BIN:$PATH" "$WC" srcpath "$2" >/dev/null 2>&1); echo $?; }
PURE_PATH="/usr/bin:/bin:/usr/sbin:/sbin"
run_nochezmoi()      { (cd "$1" && PATH="$PURE_PATH" "$WC" 2>/dev/null); }
run_nochezmoi_rc()   { (cd "$1" && PATH="$PURE_PATH" "$WC" srcpath "$2" >/dev/null 2>&1); echo $?; }

# ---- dev worktree -----------------------------------------------------------
out="$(run_facts "$ROOT/ticket")"
check "dev: source kind"          dev             "$(fact "$out" dotfiles_source)"
check "dev: source root"          "$ROOT/ticket"  "$(fact "$out" chezmoi_source_root)"
check "dev: deploy root"          "$DEPLOY"       "$(fact "$out" chezmoi_deploy_root)"
check "dev: compare ref"          origin/main     "$(fact "$out" chezmoi_source_compare_ref)"
check "dev: ahead (no upstream)"  2               "$(fact "$out" chezmoi_source_ahead_origin)"
check "dev: behind"               0               "$(fact "$out" chezmoi_source_behind_origin)"
check "dev: deploy behind"        1               "$(fact "$out" chezmoi_deploy_behind_origin)"
check "dev: deploy branch"        main            "$(fact "$out" chezmoi_deploy_branch)"
check "dev: claude md source"     "$ROOT/ticket/dot_claude/CLAUDE.md.tmpl" \
  "$(fact "$out" chezmoi_claude_md_source)"
check "dev: settings source kind" modify          "$(fact "$out" chezmoi_settings_source_kind)"
for key in git_tools_dir tool_start-ticket tool_worktree-manager tool_open-pr tool_agent-phase; do
  if printf '%s\n' "$out" | grep -q "^${key}="; then r=present; else r=absent; fi
  check "dev: no ${key} fact" absent "$r"
done
check "dev: branch ticket" 310 "$(fact "$out" standing_ticket)"
check "dev: branch ticket provider" github "$(fact "$out" ticket_provider)"

# One probe for the deploy root, however many callers ask.
: > "$CHEZMOI_LOG"
run_facts "$ROOT/ticket" >/dev/null
check "deploy root probed once" 1 "$(grep -c 'args=source-path$' "$CHEZMOI_LOG")"

mkdir -p "$ROOT/ticket/sub"
out="$(run_facts "$ROOT/ticket/sub")"
check "subdir: still dev"   dev            "$(fact "$out" dotfiles_source)"
check "subdir: worktree root" "$ROOT/ticket" "$(fact "$out" chezmoi_source_root)"

printf 'x\n' > "$ROOT/ticket/untracked.txt"
out="$(run_facts "$ROOT/ticket")"
check "dev dirty only"      1 "$(fact "$out" chezmoi_source_dirty_files)"
check "deploy still clean"  0 "$(fact "$out" chezmoi_deploy_dirty_files)"
rm "$ROOT/ticket/untracked.txt"
printf 'y\n' > "$DEPLOY/untracked.txt"
out="$(run_facts "$ROOT/ticket")"
check "deploy dirty only"   1 "$(fact "$out" chezmoi_deploy_dirty_files)"
check "source still clean"  0 "$(fact "$out" chezmoi_source_dirty_files)"
rm "$DEPLOY/untracked.txt"

# ---- deploy, plain, bare ----------------------------------------------------
out="$(run_facts "$DEPLOY")"
check "deploy: source kind" deploy   "$(fact "$out" dotfiles_source)"
check "deploy: source root" "$DEPLOY" "$(fact "$out" chezmoi_source_root)"

out="$(run_facts "$PLAIN")"
check "plain: source kind"       none    "$(fact "$out" dotfiles_source)"
check "plain: source is deploy"  "$DEPLOY" "$(fact "$out" chezmoi_source_root)"

out="$(run_facts "$B/main")"
check "bare main: source kind" dev      "$(fact "$out" dotfiles_source)"
check "bare main: root"        "$B/main" "$(fact "$out" chezmoi_source_root)"
out="$(run_facts "$B")"
check "bare container: none"   none     "$(fact "$out" dotfiles_source)"

# Outside dev mode the source and deploy roots are the same checkout; it must
# be scanned (and fetched) once, not twice.
export GIT_FETCH_LOG="$ROOT/fetch.log"
rm -f "$GIT_FETCH_LOG"; run_facts_counted "$PLAIN" >/dev/null
check "none mode scans deploy once" 1 "$(grep -c fetch "$GIT_FETCH_LOG" 2>/dev/null)"
rm -f "$GIT_FETCH_LOG"; run_facts_counted "$DEPLOY" >/dev/null
check "deploy mode scans once"      1 "$(grep -c fetch "$GIT_FETCH_LOG" 2>/dev/null)"
rm -f "$GIT_FETCH_LOG"; run_facts_counted "$ROOT/ticket" >/dev/null
check "dev mode scans both clones"  2 "$(grep -c fetch "$GIT_FETCH_LOG" 2>/dev/null)"
unset GIT_FETCH_LOG

# A status that can't run is unknown, not clean: zero would green-light a pull.
BADDEX="$ROOT/badindex"
git init -q -b main "$BADDEX"
git -C "$BADDEX" commit -q --allow-empty -m x
printf 'garbage' > "$BADDEX/.git/index"
out="$(cd "$PLAIN" && CHEZMOI_DEPLOY="$BADDEX" PATH="$BIN:$PATH" "$WC" 2>/dev/null)"
check "failed status: dirty unknown" "" "$(fact "$out" chezmoi_deploy_dirty_files)"

# Same for the project's own working tree.
BADPROJ="$ROOT/badproj"
git init -q -b main "$BADPROJ"
git -C "$BADPROJ" commit -q --allow-empty -m x
printf 'garbage' > "$BADPROJ/.git/index"
out="$(run_facts "$BADPROJ")"
check "failed project status: dirty unknown" "" "$(fact "$out" working_tree_dirty_files)"

# ---- srcpath ----------------------------------------------------------------
check "srcpath rc 0"   0 "$(run_srcpath_rc "$ROOT/ticket" "$HOME/.claude/CLAUDE.md")"

# Outside dev mode rc 0 names a deploy-clone path; say so rather than implying
# it is editable.
out="$(run_srcpath "$PLAIN" "$HOME/.claude/CLAUDE.md")"
has "rc 0 outside dev flags the deploy clone" "$out" "deploy clone"
check "srcpath worktree path" "$ROOT/ticket/dot_claude/CLAUDE.md.tmpl" \
  "$(run_srcpath "$ROOT/ticket" "$HOME/.claude/CLAUDE.md")"
check "srcpath settings" "$ROOT/ticket/dot_claude/modify_private_settings.json.tmpl" \
  "$(run_srcpath "$ROOT/ticket" "$HOME/.claude/settings.json")"

# Outside dev mode, `chezmoi add` would write into the deploy clone.
out="$(run_srcpath "$PLAIN" "$HOME/.claude/agents/nope.md")"
case "$out" in *"use: chezmoi add"*) r=yes ;; *) r=no ;; esac
check "rc 1 outside dev never advises chezmoi add" no "$r"
has "rc 1 outside dev points at intake" "$out" "intake"
out="$(run_srcpath "$DEPLOY" "$HOME/.claude/agents/nope.md")"
has "rc 1 in deploy points at a dev checkout" "$out" "dev checkout"

printf 'deploy only\n' > "$DEPLOY/dot_claude/deploy-only.md"
check "srcpath rc 1 elsewhere" 1 "$(run_srcpath_rc "$ROOT/ticket" "$HOME/.claude/deploy-only.md")"
out="$(run_srcpath "$ROOT/ticket" "$HOME/.claude/deploy-only.md")"
has "rc 1 names the deploy path" "$out" "$DEPLOY/dot_claude/deploy-only.md"
rm "$DEPLOY/dot_claude/deploy-only.md"

export CHEZMOI_BROKEN_SOURCE="$ROOT/ticket"
out="$(run_facts "$ROOT/ticket")"
check "broken worktree: unhealthy"      no  "$(fact "$out" chezmoi_healthy)"
check "broken worktree: deploy healthy" yes "$(fact "$out" chezmoi_deploy_healthy)"
check "broken worktree: srcpath rc 3"   3 "$(run_srcpath_rc "$ROOT/ticket" "$HOME/.claude/CLAUDE.md")"
out="$(run_srcpath "$ROOT/ticket" "$HOME/.claude/CLAUDE.md")"
has "rc 3 warns doctor checks only the default" "$out" "only inspects the default source"
unset CHEZMOI_BROKEN_SOURCE

# The inverse: the deploy source is broken, this worktree is fine.
export CHEZMOI_BROKEN_SOURCE="$DEPLOY"
out="$(run_facts "$ROOT/ticket")"
check "broken deploy: worktree healthy" yes "$(fact "$out" chezmoi_healthy)"
check "broken deploy: deploy unhealthy" no  "$(fact "$out" chezmoi_deploy_healthy)"
# An unreadable deploy source cannot answer "is this file on main?" — do not
# let that read as the new-file case.
printf 'x\n' > "$DEPLOY/dot_claude/deploy-only2.md"
out="$(run_srcpath "$ROOT/ticket" "$HOME/.claude/deploy-only2.md")"
has "rc 1 with unreadable deploy says unknown" "$out" "unknown"
case "$out" in *"New file: create"*) r=yes ;; *) r=no ;; esac
check "rc 1 with unreadable deploy gives no new-file advice" no "$r"
rm "$DEPLOY/dot_claude/deploy-only2.md"
unset CHEZMOI_BROKEN_SOURCE

out="$(run_nochezmoi "$ROOT/ticket")"
check "no chezmoi: available"   no  "$(fact "$out" chezmoi_available)"
check "no chezmoi: markers say dev" dev "$(fact "$out" dotfiles_source)"
check "no chezmoi: dev source root" "$ROOT/ticket" "$(fact "$out" chezmoi_source_root)"
check "no chezmoi: dev sync counts survive" 0 "$(fact "$out" chezmoi_source_behind_origin)"
check "no chezmoi: srcpath rc 2" 2 "$(run_nochezmoi_rc "$ROOT/ticket" "$HOME/.claude/CLAUDE.md")"

# The deploy clone also carries the dev markers, so without chezmoi only its
# conventional path keeps it from being labelled editable.
out="$(run_nochezmoi "$DEPLOY")"
check "no chezmoi: deploy clone stays deploy" deploy "$(fact "$out" dotfiles_source)"
check "no chezmoi: deploy root known"  "$DEPLOY" "$(fact "$out" chezmoi_deploy_root)"
check "no chezmoi: deploy branch known" main     "$(fact "$out" chezmoi_deploy_branch)"
check "no chezmoi: deploy behind reported" 1     "$(fact "$out" chezmoi_deploy_behind_origin)"
check "no chezmoi: source mirrors deploy"  1     "$(fact "$out" chezmoi_source_behind_origin)"
if printf '%s\n' "$out" | grep -qx 'chezmoi_deploy_healthy='; then r=yes; else r=no; fi
check "no chezmoi: deploy health unknown, not no" yes "$r"

# Dev-mode checkout with no origin: the source itself has nothing to compare to
# (in `none` mode the source is the deploy clone, which does have one).
NOORIG="$ROOT/no-origin-dotfiles"
git init -q -b main "$NOORIG"
mkdir -p "$NOORIG/dot_claude"
printf '# x\n' > "$NOORIG/.chezmoiignore"
printf 'x\n' > "$NOORIG/dot_claude/CLAUDE.md.tmpl"
git -C "$NOORIG" add -A
git -C "$NOORIG" commit -q -m x
out="$(run_facts "$NOORIG")"
check "no origin: source kind" dev "$(fact "$out" dotfiles_source)"
check "no origin: default branch empty" "" "$(fact "$out" default_branch)"
check "no origin: default branch source" none "$(fact "$out" default_branch_source)"
case "$out" in *"chezmoi_source_ahead_origin="*) r=yes ;; *) r=no ;; esac
check "no origin: counts absent, not zero" no "$r"
check "no origin: pull.rebase still reported" unset "$(fact "$out" chezmoi_source_pull_rebase)"

# ---- default-branch probe ---------------------------------------------------
# With origin/HEAD gone, the fixed-order probe must find main and strip the
# `origin/` prefix, or every count silently disappears.
git -C "$ROOT/ticket" symbolic-ref -d refs/remotes/origin/HEAD
out="$(run_facts "$ROOT/ticket")"
check "probe: branch"       main        "$(fact "$out" default_branch)"
check "probe: source"       probe       "$(fact "$out" default_branch_source)"
check "probe: compare ref"  origin/main "$(fact "$out" chezmoi_source_compare_ref)"

# ---- branch ticket parsing --------------------------------------------------
git -C "$DEV" worktree add -q --no-track -b feature/Is123-ticket "$ROOT/prefixed" origin/main
out="$(run_facts "$ROOT/prefixed")"
check "prefixed branch ticket" 123 "$(fact "$out" standing_ticket)"
check "prefixed branch ticket provider" github "$(fact "$out" ticket_provider)"

git -C "$DEV" worktree add -q --no-track -b 1-ticket "$ROOT/one-digit" origin/main
out="$(run_facts "$ROOT/one-digit")"
check "one-digit branch ticket" 1 "$(fact "$out" standing_ticket)"
check "one-digit branch ticket provider" github "$(fact "$out" ticket_provider)"

# ---- help and read-only -----------------------------------------------------
has "help documents srcpath" "$("$WC" --help)" "srcpath"
before="$(git -C "$DEPLOY" status --porcelain)"
run_facts "$ROOT/ticket" >/dev/null
check "facts run leaves deploy worktree clean" "$before" "$(git -C "$DEPLOY" status --porcelain)"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
