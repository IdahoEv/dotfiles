# dotfiles

Chezmoi source for Evan's machines. The repo is also the source of personal parts of `~/.claude`, so editing it edits Claude's own config. Fovea owns the ticket/worktree workflow, its commands, agents, procedure skills, wrappers, statuslines and tools; dotfiles keeps personal preferences and machine config.

## Layout

| Path | Deploys to |
| --- | --- |
| `dot_claude/` | `~/.claude` (personal commands, skills, agents, hooks, settings, global CLAUDE.md) |
| `dot_gemini/` | `~/.gemini` (Antigravity CLI settings and global `AGENTS.md`) |
| `dot_config/` | `$HOME/.config` personal configuration (iTerm2, oh-my-posh) |
| `dot_*`, `*.tmpl` | `$HOME` dotfiles (templates branch on `is_work`) |
| `tools/` | Not deployed; bootstrap, MCP and package helpers, with their tests. `*.sh` are symlinked into `~/.local/bin` by `run_after_link-tools.sh` and run in place from the deploy clone |
| `.claude/` | Project config, not deployed. `kickoff-preamble.md` and `governor.md` are tracked; the rest is local and gitignored |
| `docs/`, `CLAUDE.md` | Not deployed |

## Tests

- **FAST**: `for t in tools/project-test-commands.test.sh dot_claude/skills/workflow/executable_wf-context.test.sh; do bash "$t" || exit 1; done`
- **FULL**: `for t in tools/*.test.sh dot_claude/skills/workflow/executable_wf-context.test.sh; do bash "$t" || exit 1; done`

## Two checkouts

- **Dev copy**: `~/Documents/Development/dotfiles` (bare repo). Ticket worktrees live here; all edits and commits happen in a worktree.
- **Deploy clone**: `~/.local/share/chezmoi`. Never edit or commit there. Merged work reaches the machine by pulling it and running `chezmoi apply`.

Changes go ticket → branch → PR. `main` keeps the pre-Fovea workflow for other machines and as rollback. The Mac dogfooding base tracks the `Is310-trim-dotfiles-fovea-overlap` branch, not `main`.

Delivery mechanics — source naming, `chezmoi -S <worktree> diff|apply`, the merge/pull/apply flow — are in `/workflow`'s `delivery.md`.
