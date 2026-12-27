# Platform assumption audit — #12

Repo sweep (2026-10-26, branch `12-audit-dotfiles-for-platform-assumptions`). Windows scope, per #12: **both native PowerShell and WSL are first-class targets.** No `.chezmoi.os` template branching exists anywhere; `.is_work` is the only branch (machine role). WSL columns ≈ Linux except where noted (Windows-side clipboard/terminal, `wslpath`).

**Headline findings:**
- ~24 hard-coded `/Users/evan` paths — breaks Linux, WSL, and any other username on macOS. Prereq for everything else.
- Linux/WSL: 90% works. Breakers: `~/Library` writes, the `/Users/evan` paths, one broken `readlink -f` fallback.
- Native PowerShell: 100% of scripts, hooks, statusline, and shell modules fail — all POSIX shell; zero PowerShell variants exist. Symlink/exec-bit tool delivery (`run_after_link-tools.sh`) has no Windows mechanism.

OS key: **L** = Linux, **W** = WSL, **PS** = native PowerShell. "L" without W means WSL inherits the same fix.

## Shell config

| File | Assumption | Breaks on | Proposed fix |
| --- | --- | --- | --- |
| `dot_zshrc.tmpl:1` | `/opt/homebrew/bin/brew` (Apple-Silicon brew path) | L, PS | Template on `.chezmoi.os`; guard with `command -v brew` |
| `dot_zshrc.tmpl:5` | `/usr/libexec/path_helper` | L, PS | Guard: `[[ -x /usr/libexec/path_helper ]] && eval "$(...)"` |
| `dot_zshrc.tmpl:16` | Literal `/Users/evan/.local/bin` (redundant with `$HOME` on L4) | L, PS | Fixed in #65 — duplicate line deleted |
| `dot_shell_modules/directories:1` | `DEV=/Users/evan/Documents/Development` | L, PS | Fixed in #65 — `$HOME/Documents/Development` |
| `dot_shell_modules/development:1–2` | `export DEV="~/Documents/…"` — quoted tilde never expands (bug); duplicates `directories` | all | Fixed in #65 — merged into `directories`, module deleted |
| `dot_shell_modules/zz-fzf:9–10` | `source $(brew --prefix)/opt/fzf/...` — Homebrew layout only | L, PS | Per-OS completion paths (Linux: `/usr/share/doc/fzf/examples/`); guard |
| `dot_shell_modules/zz-fzf:4`, `git-fzf.sh:25`, `git:41,251`, `chezmoi:1`, `direnv:4` | `brew install …` hints | L, PS | Per-OS hint (apt/dnf/winget) or drop to "install X" |
| `dot_shell_modules/git-fzf.sh:198` | `readlink -f` with a `/usr/bin/ruby` macOS fallback that's absent on Linux | L | Portable `realpath`/loop fallback |
| `dot_shell_modules/git-fzf.sh:147–164` | — | — | Already handles `open`/`start`/`xdg-open`/`powershell.exe` via `$OSTYPE`; the model to copy |
| `dot_shell_modules/workflow-tools-freshness:19` | `stat -f %m` BSD before `stat -c %Y` GNU (`-f` is `--file-system` on GNU and writes to stdout) | L | Fixed — try `stat -c %Y` first |
| `dot_shell_modules/00-utils:44` | `~/.ssh/id_*` glob errors in zsh when no match | all | `(N)` qualifier or null_glob |
| `dot_config/iterm2/symlink_AppSupport` | Hard-coded `/Users/evan/Library/Application Support/iTerm2` | L, PS, macOS-other-user | Home dir templated in #65 (`symlink_AppSupport.tmpl`); per-OS ignore still open (sub-issue 3) |
| All zsh modules (`claude.tmpl`, `chezmoi`, `workflow-tools-freshness`, `git-fzf.sh`) | `compdef`, `${1:A}`, `${(f)}`, `$~pattern`, `(N)`, `setopt`, `print -P`, `&!` | PS | Not portable command-by-command — requires a PS profile rewrite (sub-issue 4) |

## tools/

| File | Assumption | Breaks on | Proposed fix |
| --- | --- | --- | --- |
| all `tools/*.sh` | `#!/usr/bin/env bash`, `set -euo pipefail`, `sed -n` help extraction, symlink-resolution `readlink` loops | PS | `*.ps1` siblings per script (sub-issue 6) |
| `run_after_link-tools.sh` | `ln -sfn` symlinks + exec bits into `~/.local/bin` | PS | Windows: copy/shim strategy (`run_after_` PS script, or winget-style shim dir on PATH) |
| `tools/*.test.sh` | bash + jq + fake gh + mktemp | PS | PS-native test harness or run under git-for-windows in CI |
| `tools/bootstrap-*.sh` | `curl`, `tar`, `python3` for JSON parsing | PS (usually fine L) | Guard + install hints; native package/bootstrap paths on Windows |

## dot_claude/ (settings, hooks, statusline, commands)

| File | Assumption | Breaks on | Proposed fix |
| --- | --- | --- | --- |
| `modify_private_settings.json.tmpl:61` | Permission allowlist entry with literal `/Users/evan/.claude/skills/...` | L, W, PS | Fixed in #65 — `{{ .chezmoi.homeDir }}` |
| `modify_private_settings.json.tmpl:87–274` (~18 hook commands) | Literal `/Users/evan/.config/iterm2/cc-status` paths; iTerm OSC-6 `\033]6;1;bg;…` sequences via `/dev/tty` | L, W, PS | homeDir templated in #65; OSC-6 TERM_PROGRAM guard and per-OS hook swap still open |
| Fovea statusline | Agent statusline is supplied by Fovea, not this repo | PS | Track platform support in Fovea |
| `hooks/executable_no-cd-write.py` | `#!/usr/bin/env python3` shebang; invoked by path in settings | PS | Invoked via `python3 <path>` with guard; PS hooks need a wrapper |
| `commands/research_codebase.md`, `commands/walkthrough.md` | Personal research/walkthrough commands use shell, `gh`, and `git` | PS | Per-OS command selection in the command bodies |
| `skills/workflow`, `tighten` | bash executables, `python3`, `gh` | PS | Same as commands; `wf-context.sh` already guards `timeout` — copy that pattern |
| `CLAUDE.md.tmpl`, `claude.tmpl` | `.is_work` branching | — | Machine-role, not OS — no change needed, but document that it's orthogonal to `.chezmoi.os` |

## chezmoi mechanics

| Item | Assumption | Breaks on | Proposed fix |
| --- | --- | --- | --- |
| No `.chezmoi.os` usage anywhere | Templates assume macOS target implicitly | L, W, PS | Introduce `.chezmoi.os`/`.chezmoi.arch` branching; per-OS `.chezmoiignore` |
| Exec bits on `tools/*.sh`, `executable_*` | POSIX exec-bit delivery | PS | On Windows chezmoi can't set exec bits; needs the shim strategy + `.ps1` naming |
| `.chezmoiignore` | No OS logic; target-path patterns only | — | Add per-OS ignores (iterm2 config, shell modules) |
| No `.chezmoi.toml.tmpl` in repo | Config template lives outside (unmanaged) | — | **Fixed (#83)** — `.chezmoi.toml.tmpl` prompts for `email`, `is_work`, and `op_shell_plugins`; OS vars still read from `.chezmoi.os` |

Confirmed absences (don't re-investigate): no `sed -i ''`, `date -j`, or `stat -f` unguarded in the remaining tools/; no `open` (Finder) calls or `osascript`; no `pbcopy`; agents/*.md prompts shell out to nothing.

## Recommended order → sub-issues for epic #11

| # | Sub-issue | Scope | Why this order |
| --- | --- | --- | --- |
| 1 | De-hardcode paths | `/Users/evan` → `{{ .chezmoi.homeDir }}`/`$HOME` across zshrc, shell modules, settings template, iterm2 symlink; fix quoted-tilde `DEV` bug | Breaks Linux today; prereq for every port. **Done — #65** |
| 2 | Linux/WSL cleanup | `~/Library` write guards, `readlink -f` portable fallback, per-OS install hints, fzf sourcing paths | Cheap wins; makes WSL near-fully working |
| 3 | chezmoi OS branching + Windows delivery | `.chezmoi.os` logic, per-OS `.chezmoiignore`, Windows script-install mechanism replacing symlink/exec-bit delivery | Foundation for any Windows content |
| 4 | PowerShell profile | `Microsoft.PowerShell_profile.ps1` equivalent: oh-my-posh prompt, fzf, aliases, directory/`DEV` conventions | First real PS artifact; validates #3 |
| 5 | Claude config Windows surface | PS statusline, hooks per-OS in settings template, command bodies with platform branches, PS-native poll-pr/review-state | Builds on #3–4 |
| 6 | tools/ PowerShell port | Remaining bootstrap/MCP helper `.ps1` siblings; `gh`/`ConvertFrom-Json` | Largest effort; depends on #3 |
| 7 | Docs / support matrix | README + CLAUDE.md cross-platform notes, per-OS install instructions | Last; reflects the finished state |
