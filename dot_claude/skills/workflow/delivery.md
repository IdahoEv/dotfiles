# Delivery (dotfiles repo)

Read this when `wf-context.sh` reports `dotfiles_source=dev` or `deploy`.

`dev` — this checkout is a dev/ticket worktree of the dotfiles source. Edits are
committed here and reach the machine through the ticket flow. `deploy` — you are
in the deploy clone: no edits here; skip to "Ship it" below, which is the
pull/apply step. Either way the deploy clone (`chezmoi_deploy_root`, normally
`~/.local/share/chezmoi`) is never edited or committed to. On the Mac it may track
the dogfooding branch; other machines keep `main` as the rollback source.

The sections before "Ship it" describe `dev` only.

## Before editing

A ticket worktree has no upstream, so the counts are measured against
`chezmoi_source_compare_ref` (`origin/<default>`), not the branch's own remote.

`chezmoi_source_behind_origin` > 0 — the base moved; `git fetch origin &&
git rebase origin/<default>` here before editing, or the PR will not merge
cleanly. `chezmoi_source_dirty_files` > 0 — work already in flight; say so
before adding. In `dev`, `_ahead_origin` is this branch's own commits awaiting
the PR, not a sync problem; in `deploy` it means local commits in the deploy
clone — stop and report.

`chezmoi_healthy=no` (the source state won't load) makes the chezmoi-derived
facts — `chezmoi_manages_claude`, `chezmoi_claude_md_*`,
`chezmoi_settings_*` — false negatives: do not hand-edit `~/.claude`; that is
what `srcpath` rc 3 below means. `chezmoi_source_root` and the
`chezmoi_source_*` sync counts do not depend on that state and stay valid. `chezmoi_available=no` means chezmoi is not installed: ask
before touching `~/.claude` by hand, and read `chezmoi_deploy_healthy` as empty
(unknown), not `no`. The deploy clone is probed independently, so a broken
worktree source does not make it unhealthy.

## Source naming

`dot_claude/` → `~/.claude/`, `executable_` → mode +x, `private_` → mode 600,
`.tmpl` → Go template, `modify_<name>` → the source is a **script that rewrites**
the target.

A `.tmpl` has conditional branches (`{{ if .is_work }}`). Read enough to put
your text in the right one — a work-specific rule in the shared section leaks
onto the personal machine.

## Existing file

`wf-context.sh srcpath <target>` prints the source path; in `dev` mode that is a
path in this worktree. Edit it there.

`srcpath` exit codes:

- **0** — managed; path on stdout.
- **1** — chezmoi is healthy and the target is not managed in *this* source.
  The stderr names the deploy path when the branch simply does not carry the
  file: rebase onto `origin/<default>` if it is on main, otherwise report what
  the deploy clone has — never edit that path or create a duplicate. If the
  deploy source itself cannot be read, that answer is unknown: fix it before
  assuming a new file. Without such a path it is the new-file case below. It
  also covers a path matched by `.chezmoiignore`, which `srcpath` can't
  distinguish.
- **2** — chezmoi is not installed. Ask before touching `~/.claude` by hand.
- **3** — chezmoi cannot read the source state at all: a missing source dir, or
  `.chezmoiignore` / `.chezmoidata.*` / `.chezmoiexternal.*` / `.chezmoiversion`
  won't parse. **Not** the new-file case — do not edit the target, and do not
  treat the deploy clone as broken too (`chezmoi_deploy_healthy` is separate).
  Fix the offending file in the named source root; in `dev` mode that is this
  worktree, and `chezmoi doctor` inspects only the default source.

rc 3 is narrow: a syntax error in a *content* template (`CLAUDE.md.tmpl`) still
resolves source paths and still breaks `chezmoi apply`. That is why the diff
below is a step, not an assumption.

## New file

Prefer creating `dot_claude/<path>` directly in the worktree — the naming
convention is known, and the file is tracked like any other. Use
`chezmoi -S <worktree> add <target>` only when the source name or mode is
non-obvious; it derives both, and it reads `$HOME`, not the worktree.

**Read `add`'s output — rc 0 does not mean added.** On a path matched by
`.chezmoiignore`, `chezmoi add` prints `warning: ignoring <path>` and exits 0
having done nothing. If you see it, the file stays unmanaged by design — say so
rather than reporting it added.

## `settings.json`

Its source may be a `modify_` script (`chezmoi_settings_source_kind=modify`).
The source is Python with a `MANAGED` dict merging a curated key subset. Edit
that dict — never write JSON into it.

## Try it before the PR

```bash
chezmoi -S <worktree> diff  ~/.claude/<path>    # read-only preview
chezmoi -S <worktree> apply ~/.claude/<path>    # writes to $HOME; diff first
```

**Always name the target.** A bare `apply` writes every managed file, reverting
anything on `main` that the branch lacks. Applying from a branch deploys
unmerged state; the next apply from the deploy clone reverts it.

## Ship it

Commit in the worktree, open the PR, review, merge. Then, in the deploy clone:

```bash
git pull --rebase
chezmoi apply ~/.claude/<path>
```

The deploy clone is the thing that must not be committed to; committing in the
worktree is the normal flow. Check `chezmoi_deploy_behind_origin` — after a
merge it is usually the count that needs pulling. If `chezmoi_deploy_dirty_files`
is non-zero, stop and report: someone left local state there. Its branch should
match the machine's configured base (`main` on rollback machines, the dogfooding
branch on the Mac). If `chezmoi_deploy_pull_rebase` is not `true`, plain `pull`
will make merge commits — offer `git -C <deploy> config pull.rebase true` (per
clone, so each machine needs it).

`tools/` is chezmoi-ignored and runs in place from the deploy clone, so a pull
updates the remaining bootstrap/MCP helpers and no apply is needed.

## Verify a prompt change

Personal commands, skills and the global CLAUDE.md are loaded by the session
that reads them. Verify a change in a fresh session after the pull and apply;
the editing session keeps its loaded copy (see the authoring note in `SKILL.md`
§6).
