# Governor context

**Project:** dotfiles — personal config, applied via chezmoi on home and work machines
**People:** Evan (sole contributor)
**Primary worktree:** the main checkout (first entry of `git worktree list`)

## Key documents
- GitHub issues on this repo — the tracker. **Repo is public: never put sensitive information in issues, PRs, or commits.**
- Intake issues filed from other repos by `/workflow` land in this tracker and are triaged with the rest; their evidence is subject to the public-repo rule above.
- `docs/platform-audit.md` — cross-platform support audit.
- Fovea's repository — ticket/worktree workflow, its agents, commands and tools.

## Repositories
- **dotfiles** (this repo) — source of truth
- **chezmoi checkout** (`~/.local/share/chezmoi`) — deploy clone; the only universal sibling. Other nearby repos are examined only when Evan says so.

## Adjacent systems
- **chezmoi** — applies this repo to each machine

## Issue labels

| Label | Meaning |
| --- | --- |
| `workflow` | Personal preferences, machine config and coordination with Fovea's workflow ownership |

## Standing responsibilities
- Keep dotfiles free of project- or repo-specific information, especially work repos.
- Keep them fast and efficient (shell startup, hooks, scripts).
- Where they contain Claude or other AI prompts, keep them terse and minimal-token.
- Changes must transfer and apply cleanly machine to machine (home and work); flag anything machine-specific.
- Tickets must not contain sensitive or work-identifying details.

Friction from any environment is logged in `docs/friction/<environment>.md`; sessions in other repos file an intake issue titled `[<environment>] <friction>`, which you fold into the matching file during triage.
