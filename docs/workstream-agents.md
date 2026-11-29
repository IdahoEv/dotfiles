# Fovea prompts on more than one agent

**Decision:** in M1, Fovea's prompts stay in Claude format. Claude reads them directly. OpenCode, Codex and agy get a short wrapper that points to the same file and to an adapter that translates it at run time. `fovea build`, which would compile native prompts ahead of time, is [deferred](fovea-roadmap.md#deferred-to-later-milestones), and so is the choice between Claude-format and agent-neutral source for it.

This is the target design for `IdahoEv/Fovea`; nothing here is built. It rests on the repo at `4bc2cc6` and on agent docs and local CLIs checked 2026-11-29 (Claude Code 2.1.332, Codex 0.172.0, OpenCode 2.3.2, agy 1.5.18). It assumes the [code layout](workstream-code-layout.md), [settings](workstream-config.md) and [prompt list](workstream-prompts.md). [Open questions](#open) are at the end.

## Why staged

- The [early priorities](fovea-roadmap.md#scope-rule) are visibility, alerts and basic command parity.
- Compiling native prompts needs a source format, and I want prior art researched before choosing one.
- Today's adapters make other agents slower, enforce less, guarantee less, or refuse. I'll accept that for M1 and revisit it soon after.
- The extra cost comes from translating at run time, whichever format the source is in.

| Tokens loaded per run, estimated | Claude | Codex | OpenCode | agy |
|---|---|---|---|---|
| `/finalize` | 1.1k | 3.8k | 4.6k | 4.4k |
| `/local-review-cycle`, 4 reviewers | 15k | 31k | 35k | 22k+ |

These are file sizes divided by four. I didn't measure speed or how closely each agent follows its adapter. Codex and OpenCode load the adapter in all six contexts of that review.

## Layout

| Kind | In Fovea | Notes |
|---|---|---|
| Command | `assets/commands/<name>.md` | |
| Agent | `assets/agents/` | May use subfolders such as `pr-reviewers/` |
| Skill | `assets/skills/<name>/SKILL.md` | With its supporting files |
| Adapter | `assets/prompts/backends/<agent>.md` | One per agent other than Claude |
| Session rules | `assets/prompts/session-rules.md` | Loaded by commands and launch prompts |
| Kickoff, governor and project-review prompts | `assets/prompts/` | As in the [code layout](workstream-code-layout.md#repository-layout); [authoring rules are open](#open) |
| Template | `assets/templates/` | As in the code layout; [authoring rules are open](#open) |
| Command list | `assets/data/commands.yaml` | The [command registry](workstream-prompts.md#fovea-needs-dotfiles-lacks): aliases, agents, needed features |
| Hook | code in `src/fovea/`; registration in `assets/data/hooks.yaml` | The installer writes each agent's hook config |
| Wrapper | not stored | Written by `src/fovea/install/` |
| `cd` guard | outside Fovea | [Stays standalone](workstream-code-layout.md#runtime-and-distribution) |
| Global instructions | not shipped | Fovea never edits or hides a user's `CLAUDE.md` or `AGENTS.md` |
| Project instructions | not shipped | The user's repo owns them; each agent loads its own |

Fovea's core rules reach a session through `session-rules.md`. It is ordinary prompt text, so no agent needs a way to load instructions for Fovea sessions only.

## Delivery

| Agent | What the installer writes | You type | Translation |
|---|---|---|---|
| Claude | a link per command, agent and skill file in the Claude config folder | `/name` | none |
| OpenCode | `~/.config/opencode/commands/<name>.md` wrapper | `/name` | `backends/opencode.md` |
| Codex | `~/.codex/skills/<name>/SKILL.md` wrapper | `$name` | `backends/codex.md` |
| agy | `~/.gemini/config/skills/<name>/SKILL.md` wrapper | `/name` | `backends/agy.md` |

The wrapper paths are today's. Codex's [skill docs](https://learn.chatgpt.com/docs/build-skills) list `~/.agents/skills` and not `~/.codex/skills`, so the Fovea ticket should check which to use.

- A wrapper fills in absolute paths, names its source file and its adapter, and passes arguments through. It translates nothing.
- The installer never overwrites a clashing file. It reports the clash.
- An edit to a linked or pointed-to file takes effect without reinstalling. A new file, or a changed wrapper, needs another install.
- **Overrides:** a user's file with the same name replaces the whole Fovea file, and the installer links or points to the winner. Adding or removing one needs another install. Commands, agents and skills can be replaced from the user layer only, because they are installed once per machine; prompt files Fovea reads while running keep [every layer](workstream-config.md#layers). M1 has no `.append.md` and no per-prompt off switch.
- **OpenCode review setup:** the installer adds `subagent_depth` and an agent allowed to delegate to OpenCode's config. Under the [settings-change rule](workstream-prompts.md#respecting-a-users-existing-setup), it shows the change, waits for your approval, and removes it on uninstall.
- **Traceability:** a Claude link leads to its source and a wrapper names it. Every Fovea command run reports the install checkout's commit and whether it has local changes.
- **Before you switch from dotfiles:** develop with a separate `CLAUDE_CONFIG_DIR`, so same-named commands don't clash. The [docs say](https://code.claude.com/docs/en/claude-directory) user files move with it; I haven't tested that.

## Missing features

The command list says where each command runs and what it needs:

```yaml
local-review-cycle:
  agents: [claude, opencode, codex, agy]
  required: [subagent, nested-subagent]
  optional: [parallel-subagents]
```

| Case | What happens |
|---|---|
| Agent not listed for a command | The installer writes no wrapper or link |
| Required feature missing | The command stops and names it. It never does the work inline instead |
| Optional feature missing | The command prints a notice, uses the fallback and continues |

Claude's links are per file, so a Claude-only command is simply one that other agents get no wrapper for.

| Feature | Meaning | Fallback if optional |
|---|---|---|
| `subagent` | Start an agent with fresh context | none for review or repair |
| `nested-subagent` | That agent starts its own | none for review |
| `parallel-subagents` | Run several at once | one at a time |
| `ask-user` | Ask a blocking question | print the full question and end the turn; never assume approval |
| `background-wait` | Resume when a script ends | say that you must rerun the command |
| `session-launch` | Start a separate session | print the worktree and kickoff paths |
| `session-list` | See other sessions | use worktrees and PRs, and say sessions weren't checked |
| `session-close` | Close its own session | print how to close it |
| `phase-display` | Show phase and needs-you in the agent's own UI | Fovea records still update |

| Command | Required | Optional |
|---|---|---|
| `/governor` | | `session-list`, `phase-display` |
| `/pick` | | `session-list` |
| `/groom` | | `ask-user`, `session-launch` |
| `/start`, `/discuss` | | `session-launch`, `phase-display` |
| `/open-pr` | | `background-wait`, `session-launch`, `phase-display` |
| `/local-review-cycle` | `subagent`, `nested-subagent` | `parallel-subagents`, `ask-user`, `phase-display` |
| `/github-review-comments` | `subagent` in automatic mode | `ask-user`, `background-wait`, `phase-display` |
| `/finalize`, `/land` | | `session-close`, `phase-display`, `ask-user` |
| `/remind` | | `session-list` |
| `/merge`, `/sync` | | |
| `/iterate` | set when it is [designed](workstream-prompts.md#iterate-provisional) | |
| `/project-review`, `/project-review-apply` | `subagent`, `nested-subagent` | `parallel-subagents` |
| `/prompt-audit` | `subagent` | |

This table covers agent features. Tools such as `git`, `gh` or a Shortcut connection are checked where a command uses them. [Which agents get which command in M1](fovea-roadmap.md#commands) is in the roadmap.

**Limit:** unless a script or hook enforces a stop, it depends on the agent following written instructions.

## Checks for a prompt change

Static checks, in CI:

- every command in the command list has a source file, and each listed agent gets a wrapper or link;
- every agent and skill a command refers to exists, followed all the way down;
- each Claude-only construct they use has a row in each listed agent's adapter, and no row is unused;
- each wrapper names a source and adapter that exist;
- metadata has the required fields and no unknown ones;
- a file over its line limit gets a warning.

The construct check only finds names on a list someone maintains. It doesn't check behavior, so through M1 a prompt change is also tried by hand on Claude and OpenCode, and the PR says what ran.

## Authoring rules

Every prompt is Markdown, with YAML frontmatter where the table asks for it. Names are kebab-case and match the file name; a skill's name matches its folder.

| Kind | Required metadata | Optional metadata | Required content | Lines |
|---|---|---|---|---|
| Command | `description`; `argument-hint` if it takes arguments | | purpose, steps, stop and failure cases, report | 150 |
| Agent | `name`, `description`, `tools`, `model` | `skills`, `use_when` (required for reviewers and lenses), `color` | role, inputs, limits on actions, output | 40 |
| Skill | `name`, `description` | `user-invocable: false` if only preloaded | when it applies, procedure or criteria, output if any | 200 |
| Hook | in `hooks.yaml`: event, tool match, agents | | script, tests, behavior when the hook fails | |
| Session rules | none | | only rules every Fovea session needs | 100 |
| Instruction files | Fovea ships none | | | |

- Shared prompts hold no personal text, no tracker- or bot-specific text, and no translations for other agents. Provider text goes in [provider modules](workstream-prompts.md#mixed-files).
- Fixed, repeatable steps go in scripts.
- A subagent doesn't ask the user. It ends its report with the full question; the session that started it asks, then resumes it.
- The line limits warn and never fail. Some current prompts are over them, such as `start.md` at 176 lines.

## Walkthrough: `/local-review-cycle`

The command starts a manager agent, which picks reviewers, starts them, fixes findings, runs tests and commits. None of this was run for this doc.

| Agent | How it runs | Gets | Loses |
|---|---|---|---|
| Claude | linked command; manager with its skill preloaded | fresh, parallel reviewers; lowest cost | per the docs, the manager can't ask the user, so its questions go through the launching session |
| OpenCode | wrapper and adapter; manager must be a custom agent allowed to delegate, with [`subagent_depth`](https://opencode.ai/docs/config/) 2 or more | fresh reviewers in the background; stops if the setup is missing | about 2.3 times Claude's tokens; Claude model choices; skill preload; per-reviewer tool limits as the adapter is written; direct questions from the manager |
| Codex | `$local-review-cycle`; manager and reviewers are default agents with no inherited history | fresh reviewers if nesting works (unverified); otherwise it stops | about twice the tokens; model choices; skill preload; per-agent sandbox, so read-only rests on written rules; automatic phase display |
| agy | wrapper and adapter; agents defined at run time, reviewers without write tools | fresh reviewers without write tools; nesting is documented | at least 1.4 times the tokens; model choices; Claude's phase display |

## Walkthrough: `/finalize`

One script does the clean path on every agent: verify the merge, close a GitHub ticket, pull the base, remove the worktree and branch. The agent acts only on its exit code. Today's [dotfiles deploy step is a deferred command hook](fovea-roadmap.md#deferred-to-later-milestones), so no agent gets it from Fovea in M1.

| Agent | Gets | Loses |
|---|---|---|
| Claude | everything; a background session also closes itself; Shortcut closure when the connection is available | in an interactive session, you close it |
| OpenCode | the same cleanup | you close or delete the session; phase shows only in its title; Shortcut needs its tools, otherwise closure stops; about 3.5k more tokens |
| Codex | the same cleanup | you run `codex archive <id>`; no automatic phase display; Shortcut needs its tools, otherwise you set the state; about 2.7k more tokens |
| agy | the same cleanup, in local interactive sessions only | you close the session and tmux window; no Shortcut closure; about 3.3k more tokens |

## Feature inventory

What the M1 commands use today. Each cell is marked **T** (seen on this machine, in CLI output or a recorded run), **D** (agent docs), **S** (read in this repo, not rechecked: the [commands](../dot_claude/commands/) and [`start-ticket.sh`](../tools/start-ticket.sh) for Claude, and each other agent's [adapter](../workflow/adapters/): `opencode-local.md`, `codex-local.md`, `agy.md`) or **U** (unverified).

| Feature | Claude Code | Codex | OpenCode | agy |
|---|---|---|---|---|
| Custom command | commands and skills ([D][c-skill]) | skills; custom prompts are deprecated ([D][x-prompt]) | commands ([D][o-cmd]) | skills become slash commands ([D][a-skill]) |
| Arguments (`$ARGUMENTS`) | substituted ([D][c-skill]) | U for skills; adapter reads the invocation text (S) | substituted ([D][o-cmd]) | U |
| Command description and argument hint | both ([D][c-skill]) | description ([D][x-skill]); hint U | description ([D][o-cmd]); hint U | description ([D][a-skill]); hint U |
| Fresh subagent | yes ([D][c-sub]) | yes ([D][x-sub]) | yes ([D][o-tool]) | yes ([D][a-sub]) |
| Subagent starts subagents | 3 levels by default ([D][c-sub]) | U | off by default ([D][o-conf]); the built-in `general` agent can't (T, [note](friction/local-opencode.md)) | up to 10 levels ([D][a-sub]) |
| Parallel subagents | yes, 20 by default ([D][c-sub]) | yes, with a settable cap ([D][x-sub]) | background ([D][o-agent]) | yes ([D][a-sub]) |
| Per-agent tool limits | allow and deny lists ([D][c-sub]) | no per-agent sandbox; some features can be turned off ([D][x-sub]) | permission rules ([D][o-agent]) | allow list ([D][a-sub]) |
| Per-agent model | Claude aliases or IDs ([D][c-sub]) | Codex IDs ([D][x-sub]) | `provider/model` ([D][o-agent]) | `inherit`, `flash`, `pro` ([D][a-sub]) |
| Skill preloaded into an agent | `skills` ([D][c-sub]) | none documented ([D][x-sub]) | none documented ([D][o-skill]) | `skills` field; whether it preloads is U ([D][a-sub]) |
| Blocking question, main session | `AskUserQuestion` (T) | off by default outside plan mode; flag still in development (T, [D][x-ask]) | `question` ([D][o-tool]) | `ask_question` (S) |
| Question from a subagent | none ([D][c-sub]) | U | none (T, [note](friction/local-opencode.md)) | U; permission requests do reach you ([D][a-sub]) |
| Resume when a background script ends | yes (S) | when available (S) | U | interactive sessions (S) |
| Start a separate session | background session (S) | daemon thread (T, [record](codex-cli-smoke.md)) | `opencode run` (S) | tmux window (S) |
| List sessions | yes (S) | `codex agents` (T) | `opencode session list` (S) | none (S) |
| Command closes its own session | background session only (S) | no (S) | no (S) | no (S) |
| Plan-mode gate for a launched session | `--permission-mode plan`, the background default (S) | kickoff submitted in plan mode (S) | none; approval is asked as a question (S) | `agy --mode plan` (S) |
| Add a directory (`/add-dir`) | `/add-dir` (S) | none mapped; the adapter asks you (S) | none mapped; the adapter asks you (S) | none; the adapter asks you (S) |
| Leave a worktree (`ExitWorktree`, which `/governor` forbids itself) | `ExitWorktree` (S) | none mapped (S) | `session_move` (S) | none (S) |
| Phase and needs-you display | agent view (S) | thread name only (S) | session title only (S) | none in the agent (S) |
| Hook blocks a tool call | yes ([D][c-hook]) | yes, after you trust the hook ([D][x-hook]) | a plugin can deny a permission check ([D][o-plug]) | yes ([D][a-hook]) |
| Hook when the agent needs you | notification and permission events ([D][c-hook]) | permission requests only ([D][x-hook]) | U | no notification event ([D][a-hook]) |
| Shortcut and GitHub connector tool names | as written (S) | needs equivalents, else `gh` or stop (S) | needs equivalents, else `gh` or stop (S) | no Shortcut (S) |
| Global instructions | `~/.claude/CLAUDE.md` ([D][c-mem]) | `~/.codex/AGENTS.md`; not `CLAUDE.md` by default ([D][x-md]) | own `AGENTS.md`, else `~/.claude/CLAUDE.md` ([D][o-rule]) | its `AGENTS.md`; imports with `@[label](path)` ([D][a-rule]) |
| Project instructions | `CLAUDE.md`, can use `AGENTS.md` ([D][c-mem]) | `AGENTS.md`; other names by setting ([D][x-md]) | `AGENTS.md`, else `CLAUDE.md` ([D][o-rule]) | `AGENTS.md` or `GEMINI.md` ([D][a-rule]) |
| Reads `~/.claude/skills` itself | yes ([D][c-skill]) | not listed ([D][x-skill]) | yes ([D][o-skill]) | through `skills.json` (S) |

OpenCode reads `~/.claude/CLAUDE.md` only while it has no global `AGENTS.md` of its own. agy truncates large rule files ([D][a-rule]); I didn't check that the imported files load in full.

[c-skill]: https://code.claude.com/docs/en/slash-commands
[c-sub]: https://code.claude.com/docs/en/sub-agents
[c-hook]: https://code.claude.com/docs/en/hooks
[c-mem]: https://code.claude.com/docs/en/memory
[x-skill]: https://learn.chatgpt.com/docs/build-skills
[x-prompt]: https://learn.chatgpt.com/docs/custom-prompts
[x-sub]: https://learn.chatgpt.com/docs/agent-configuration/subagents.md
[x-hook]: https://learn.chatgpt.com/docs/hooks.md
[x-md]: https://learn.chatgpt.com/docs/agent-configuration/agents-md.md
[x-ask]: https://github.com/openai/codex/issues/29104
[o-cmd]: https://opencode.ai/docs/commands/
[o-agent]: https://opencode.ai/docs/agents/
[o-skill]: https://opencode.ai/docs/skills/
[o-tool]: https://opencode.ai/docs/tools/
[o-rule]: https://opencode.ai/docs/rules/
[o-conf]: https://opencode.ai/docs/config/
[o-plug]: https://opencode.ai/docs/build/plugins/server
[a-sub]: https://antigravity.google/docs/subagents?tab=cli
[a-skill]: https://antigravity.google/docs/skills/
[a-hook]: https://antigravity.google/docs/hooks/
[a-rule]: https://antigravity.google/docs/rules/

## Effects on other issues

Their docs are unchanged.

| Issue | Effect |
|---|---|
| [#280 layout](workstream-code-layout.md) | Layout followed; adds `session-rules.md`, `commands.yaml` and `hooks.yaml` |
| #280 | Claude files are linked, not rendered |
| #280 | `/remind` moves into Fovea as a basic M1 command; its [entry-point table](workstream-code-layout.md#what-each-current-entry-point-becomes) leaves it in dotfiles. `/tighten` stays in dotfiles, as it says |
| #280 | That table's wrapper row omits `dot_codex/skills/` and `dot_gemini/config/skills/`, and it moves `implement.md`, which #288 retires |
| #280 | Phase 7's override test is met by whole-file replacement. The distribution choice is still open and must give wrappers a stable path |
| [#282 settings](workstream-config.md#merging-and-validation) | `.append.md`, its ordering rule and `prompts.<name>.enabled` move out of M1; same-name replacement stays, limited to the user layer for commands, agents and skills |
| [#288 prompts](workstream-prompts.md#what-a-user-must-be-able-to-do) | Extending and disabling default fragments move out of M1 |
| #288 | `/tighten` stays in dotfiles, not shipped as a default |
| #288 | The `cd` guard stays outside Fovea, not shipped with the Claude integration |
| #288 | Its local wrapper and adapter rows are settled by [Delivery](#delivery). The cloud adapters (`claude-cloud.md`, `codex.md`) and the Codex kickoff prefix (`lib/codex_workflow.py context`) are not |
| #288 | It requires this design to support [fragment composition](workstream-prompts.md#effects-on-other-issues); that is [still open](#open) |
| #288 | Its unverified point about loading instructions for Fovea sessions only no longer matters: `session-rules.md` is loaded as prompt text |

## Open

The rows marked **Owner** are gaps found in review. Until they are settled, an implementer can't write every M1 prompt without further design decisions.

| Question | Settled by |
|---|---|
| How does a linked or wrapped command find Fovea's files, including `session-rules.md`? The authoring rules and static checks don't yet require loading it or reporting the commit. A packaged install may have no commit to report ([distribution is open](workstream-code-layout.md#open)) | Owner |
| How do overrides reach agents, skills and nested commands on OpenCode, Codex and agy? They get command wrappers only, today's Codex and OpenCode adapters resolve those references inside the source checkout, and some prompts name `~/.claude/` paths. One proposal: the installer builds a resolved tree of winning files that every link, wrapper and adapter uses | Owner |
| How does a running command read its `required` and `optional` features, and which of them its agent has? | Owner |
| Can a repo or personal-project layer replace `session-rules.md` or an adapter? "Every layer" would allow it, although an adapter's path is fixed at install | Owner |
| Do repo and personal reviewers and lenses, found at run time, still replace same-named ones, given the user-layer limit on agents? | Owner |
| Where do default fragments and provider modules live, how are they composed and switched by settings, and what are the authoring rules for them, kickoff, governor and project-review prompts, and templates? | Owner |
| How are command aliases, including a user's own, installed and checked? [Wrappers don't define them](workstream-prompts.md#aliases) | Owner |
| `CLAUDE_CONFIG_DIR` separates only Claude. How do you test Fovea's OpenCode wrappers while dotfiles owns the same file names? I found no OpenCode setting that moves its folder, and haven't checked agy | The first Fovea delivery ticket |
| What does `/iterate` need and contain? | Its design ticket |
| Does the [review manager](workstream-prompts.md#inventory-and-classification), written to ask the user directly, fail to on Claude today as the docs imply? | A test when it's ported, under the subagent question rule above |
