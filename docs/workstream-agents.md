# Fovea prompts on more than one agent

**Decision:** in M1, Fovea's prompts stay in Claude format. Claude loads them as a plugin straight from a Fovea clone, with each command written as a skill. OpenCode, Codex and agy get a short wrapper that points to the same file and to an adapter that translates it at run time. `fovea build`, which would compile native prompts ahead of time, is [deferred](https://github.com/IdahoEv/Fovea/blob/main/docs/fovea-roadmap.md#deferred-to-later-milestones), and so is the choice between Claude-format and agent-neutral source for it.

This is the target design for `IdahoEv/Fovea`; nothing here is built. It rests on the repo at `4bc2cc6` and on agent docs and local CLIs checked 2026-11-29 (Claude Code 2.1.332, Codex 0.172.0, OpenCode 2.3.2, agy 1.5.18). It assumes the [code layout](workstream-code-layout.md), [settings](workstream-config.md) and [prompt list](workstream-prompts.md). [Open questions](#open) are at the end.

## Why staged

- The [early priorities](https://github.com/IdahoEv/Fovea/blob/main/docs/fovea-roadmap.md#scope-rule) are visibility, alerts and basic command parity.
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
| Plugin manifest | `.claude-plugin/plugin.json` | Makes the clone a Claude plugin named `fovea`; whether it can point at `assets/` folders is [open](#open) |
| Command | `assets/skills/<name>/SKILL.md` | A skill, because plugin commands can't be typed without the `fovea:` prefix |
| Agent | `assets/agents/` | Subfolders such as `pr-reviewers/` become part of a plugin agent's name unless the manifest lists the files |
| Skill | `assets/skills/<name>/SKILL.md` | With its supporting files |
| Adapter | `assets/prompts/backends/<agent>.md` | One per agent other than Claude |
| Session rules | `assets/prompts/session-rules.md` | Printed by [`fovea prompt`](#how-a-command-gets-its-extra-text) |
| Kickoff, governor and project-review prompts | `assets/prompts/` | As in the [code layout](workstream-code-layout.md#repository-layout) |
| Template | `assets/templates/` | As in the code layout |
| Default fragment | `assets/prompts/defaults/<name>.md` | Only default text that two or more prompts share; other default text stays in its command until amendments arrive. Same-name replacement is dropped, as under [Delivery](#delivery) |
| Provider module | `assets/prompts/providers/<kind>/<name>.md`, such as `providers/tracker/shortcut.md` | Holds [tracker- and bot-specific text](workstream-prompts.md#mixed-files). Settings such as `tracker.provider` name the provider |
| Command list | `assets/data/commands.yaml` | The [command registry](workstream-prompts.md#fovea-needs-dotfiles-lacks): agents and needed features |
| Hook | code in `src/fovea/`; registration in `assets/data/hooks.yaml` | Claude gets the plugin's hook file; the [pointer script](#delivery) points other agents at Fovea's hooks |
| Wrapper | not stored | Written by the pointer script in `src/fovea/install/` |
| `cd` guard | outside Fovea | [Stays standalone](workstream-code-layout.md#runtime-and-distribution) |
| Global instructions | not shipped | Fovea never edits or hides a user's `CLAUDE.md` or `AGENTS.md` |
| Project instructions | not shipped | The user's repo owns them; each agent loads its own |

### How a command gets its extra text

Each command's first step runs `fovea prompt <command>`. It prints, in one go, the session rules, the provider modules its settings choose, any shared fragments, and the settings values the command uses. It works the same on every agent and needs no file paths in the prompt. Later amendments slot in here without changing any command; merging the text ahead of time is [`fovea build`](https://github.com/IdahoEv/Fovea/blob/main/docs/fovea-roadmap.md#deferred-to-later-milestones).

The cost is one extra tool call per run, and a command stops if `fovea` isn't on the PATH. Because the session rules are ordinary prompt text, no agent needs a way to load instructions for Fovea sessions only. For other files, a Claude skill uses `${CLAUDE_PLUGIN_ROOT}`, which Claude replaces with the clone's path; other agents get the path from their wrapper.

## Delivery

**Nothing is copied into an agent's config folder.** Claude loads Fovea as a [plugin](https://code.claude.com/docs/en/plugins-reference) straight from a Fovea clone. For the other agents, a pointer script adds entries and short wrappers that point at the clone.

| Agent | What points at the clone | You type | Translation |
|---|---|---|---|
| Claude | the clone's path in [`CLAUDE_CODE_PLUGIN_DIRS`](https://code.claude.com/docs/en/plugins/cli-reference), set in `~/.claude/settings.json` under `env` | `/name`, shown as `/fovea:name` | none |
| OpenCode | a `skills` entry in its config, plus a wrapper per command in `~/.config/opencode/commands/` | `/name` | `backends/opencode.md` |
| Codex | a wrapper per command in `~/.agents/skills/` | `$name` | `backends/codex.md` |
| agy | an entry in `~/.gemini/config/skills.json`, plus a wrapper per command | `/name` | `backends/agy.md` |

Tested 2026-11-29 on Claude Code 2.1.332 with a throwaway plugin:

| Test | Result |
|---|---|
| Bare `/fp-probe 123` in an interactive session, with and without an argument | Ran the plugin's skill; Claude rewrote it to `/probe:fp-probe` |
| A `~/.claude/commands/` file with the same name | It won the bare name; `/probe:fp-probe` still reached the plugin |
| `${CLAUDE_PLUGIN_ROOT}` in the skill | Replaced with the plugin's path |
| Variable set in a settings file's `env`; new, resumed and background sessions | Loaded every time |
| Resumed session without the variable | Not loaded. Claude then faked the expected line from the earlier output in that session |

A reported Claude Code issue says plugin commands, as opposed to skills, keep the prefix. I didn't test that, so Fovea's commands are skills.

**Your setup:**
- Dotfiles sets the variable to your clone. An edit there takes effect in the next session, and pointing the variable at a Fovea worktree tests a branch.
- While you develop Fovea, bare names reach your dotfiles commands and `/fovea:name` reaches Fovea, so you need no separate `CLAUDE_CONFIG_DIR`. At cutover, delete the dotfiles copies.
- Your global `CLAUDE.md`, permission rules, personal hooks and statusline stay in dotfiles. A plugin can't ship a `CLAUDE.md` or set a statusline or permission rules.

**Others:** they try Fovea for one session with `claude --plugin-dir=<clone>`, which writes nothing, and install it with `claude plugin marketplace add`. A command of theirs with the same name keeps the bare name, and Fovea's is `/fovea:name`. Fovea prints the statusline and permission settings for them to paste.

**Plugin limits:**
- Plugin agents always carry the prefix, so every reference, including `subagent_type`, becomes `fovea:<name>`.
- Plugin agents ignore `permissionMode`, `hooks` and `mcpServers`.
- The plugin's `bin/` folder is on the PATH of Claude's Bash tool only, not your shell's.

**Pointer script:**
- It writes only entries and wrappers that Fovea owns. It never copies prompt text, and it never overwrites a file it didn't write; it reports the clash instead.
- It records what it wrote, so uninstall removes exactly that. A new command, or a changed wrapper, needs another run.
- **OpenCode review setup:** it adds `subagent_depth` and an agent allowed to delegate to OpenCode's config. Under the [settings-change rule](workstream-prompts.md#respecting-a-users-existing-setup), it shows the change, waits for your approval, and removes it on uninstall.
- A wrapper fills in absolute paths, names its source file and its adapter, and passes arguments through. It translates nothing.

**Customizing:** use settings and, once they exist, amendments. For bigger changes, fork Fovea; to rewrite a command, add one with a different name, such as `/my-start`. Fovea has no same-name replacement. Claude's own precedence lets a user's same-named command win, but Fovea neither relies on that nor checks it.

**Reviewers and lenses:** a repo adds its own in its `.claude/agents/`, such as this repo's `dotfiles-safety` reviewer, and discovery reads them alongside Fovea's. A same-named one doesn't replace Fovea's; to change one, add it under another name. Turning off one of Fovea's waits for the [deferred](https://github.com/IdahoEv/Fovea/blob/main/docs/fovea-roadmap.md#deferred-to-later-milestones) `prompts.<name>.enabled` setting.

**Fallback:** if bare names stop working, `fovea claude-shims` writes a short `~/.claude/skills/<name>/SKILL.md` per command, each calling `fovea:<name>`. It marks the files it writes and skips, with a warning, any file it didn't write.

- **`/talk` and `/implement`:** two fixed commands, each a few lines that run `fovea:discuss` or `fovea:start` with the same arguments. There is no alias setting. During development, bare `/implement` reaches the dotfiles `implement` skill, which retires at cutover.
- **Traceability:** every Fovea command run reports the clone's commit and whether it has local changes.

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
| Agent not listed for a command | The pointer script writes no wrapper |
| Required feature missing | The command stops and names it. It never does the work inline instead |
| Optional feature missing | The command prints a notice, uses the fallback and continues |

Claude loads every skill in the plugin, so a Claude-only command is simply one that other agents get no wrapper for.

| Feature | Meaning | Fallback if optional |
|---|---|---|
| `subagent` | Start an agent with fresh context | none for review or repair |
| `nested-subagent` | That agent starts its own | none for review |
| `parallel-subagents` | Run several at once | one at a time |
| `ask-user` | Ask a blocking question | print the full question and end the turn; never assume approval |
| `background-wait` | Resume when a script ends | say that you must rerun the command |
| `session-launch` | Start a separate session | print the worktree and kickoff paths |
| `plan-gate` | A launched session starts in plan mode and can't edit before you approve | the kickoff asks for approval as a blocking question, with a notice that the gate rests on written rules |
| `session-list` | See other sessions | use worktrees and PRs, and say sessions weren't checked |
| `session-close` | Close its own session | print how to close it |
| `phase-display` | Show phase and needs-you in the agent's own UI | Fovea records still update |

| Command | Required | Optional |
|---|---|---|
| `/governor` | | `session-list`, `phase-display` |
| `/pick` | | `session-list` |
| `/groom` | | `ask-user`, `session-launch` |
| `/start`, `/discuss` | | `session-launch`, `plan-gate`, `phase-display` |
| `/open-pr` | | `background-wait`, `session-launch`, `phase-display` |
| `/local-review-cycle` | `subagent`, `nested-subagent` | `parallel-subagents`, `ask-user`, `phase-display` |
| `/github-review-comments` | `subagent` in automatic mode | `ask-user`, `background-wait`, `phase-display` |
| `/finalize`, `/land` | | `session-close`, `phase-display`, `ask-user` |
| `/remind` | | `session-list` |
| `/merge`, `/sync` | | |
| `/talk`, `/implement` | as `/discuss` and `/start` | |
| `/iterate` | set when it is [designed](workstream-prompts.md#iterate-provisional) | |
| `/project-review`, `/project-review-apply` | `subagent`, `nested-subagent` | `parallel-subagents` |
| `/prompt-audit` | `subagent` | |

This table covers agent features. Tools such as `git`, `gh` or a Shortcut connection are checked where a command uses them. [Which agents get which command in M1](https://github.com/IdahoEv/Fovea/blob/main/docs/fovea-roadmap.md#commands) is in the roadmap.

Adding a directory and leaving a worktree get no entry: the adapters ask you to add a directory, and `/governor` only forbids itself from leaving.

**Limit:** unless a script or hook enforces a stop, it depends on the agent following written instructions.

## Checks for a prompt change

Static checks, in CI:

- every command in the command list has a source file, and each listed agent other than Claude gets a wrapper;
- `claude plugin validate` passes;
- every agent and skill a command refers to exists, followed all the way down;
- each Claude-only construct they use has a row in each listed agent's adapter, and no row is unused;
- each wrapper names a source and adapter that exist;
- every provider module of one kind has the same headings;
- metadata has the required fields and no unknown ones;
- a file over its line limit gets a warning.

The construct check only finds names on a list someone maintains. It doesn't check behavior, so through M1 a prompt change is also tried by hand on Claude and OpenCode, and the PR says what ran.

## Authoring rules

Every prompt is Markdown, with YAML frontmatter where the table asks for it. Names are kebab-case and match the file name; a skill's name matches its folder.

| Kind | Required metadata | Optional metadata | Required content | Lines |
|---|---|---|---|---|
| Command (a skill) | `name`, `description`; `argument-hint` if it takes arguments | | purpose, steps, stop and failure cases, report | 150 |
| Agent | `name`, `description`, `tools`, `model` | `skills`, `use_when` (required for reviewers and lenses), `color` | role, inputs, limits on actions, output | 40 |
| Skill | `name`, `description` | `user-invocable: false` if only preloaded | when it applies, procedure or criteria, output if any | 200 |
| Hook | in `hooks.yaml`: event, tool match, agents | | script, tests, behavior when the hook fails | |
| Session rules | none | | only rules every Fovea session needs | 100 |
| Default fragment | none | | one topic; reads correctly on its own | 40 |
| Provider module | none | | the headings every module of its kind uses | 80 |
| Kickoff, governor and project-review prompts | as for a command | | as for a command | 150 |
| Template | per the [templates doc](workstream-templates.md) | | | |
| Instruction files | Fovea ships none | | | |

- Shared prompts hold no personal text, no tracker- or bot-specific text, and no translations for other agents. Provider text goes in [provider modules](workstream-prompts.md#mixed-files).
- Fixed, repeatable steps go in scripts.
- A prompt names an agent as `fovea:<name>`, and reaches Fovea's files through `${CLAUDE_PLUGIN_ROOT}` on Claude or the wrapper's path elsewhere. It never hard-codes `~/.claude` or a dotfiles path. An agent doesn't rely on `permissionMode`, `hooks` or `mcpServers`.
- The [`safety` and `workflow` settings](workstream-config.md#workflow-checks-and-review) reach a prompt as values printed by `fovea prompt`. Nothing enforces them.
- Every provider module of one kind uses the same headings, such as fetch ticket, set state and close. A command names the action, never the provider.
- A subagent doesn't ask the user. It ends its report with the full question; the session that started it asks, then resumes it.
- The line limits warn and never fail. Some current prompts are over them, such as `start.md` at 176 lines.

## Walkthrough: `/local-review-cycle`

The command starts a manager agent, which picks reviewers, starts them, fixes findings, runs tests and commits. None of this was run for this doc.

| Agent | How it runs | Gets | Loses |
|---|---|---|---|
| Claude | plugin skill; manager with its skill preloaded | fresh, parallel reviewers; lowest cost | per the docs, the manager can't ask the user, so its questions go through the launching session |
| OpenCode | wrapper and adapter; manager must be a custom agent allowed to delegate, with [`subagent_depth`](https://opencode.ai/docs/config/) 2 or more | fresh reviewers in the background; stops if the setup is missing | about 2.3 times Claude's tokens; Claude model choices; skill preload; per-reviewer tool limits as the adapter is written; direct questions from the manager |
| Codex | `$local-review-cycle`; manager and reviewers are default agents with no inherited history | fresh reviewers if nesting works (unverified); otherwise it stops | about twice the tokens; model choices; skill preload; per-agent sandbox, so read-only rests on written rules; automatic phase display |
| agy | wrapper and adapter; agents defined at run time, reviewers without write tools | fresh reviewers without write tools; nesting is documented | at least 1.4 times the tokens; model choices; Claude's phase display |

## Walkthrough: `/finalize`

One script does the clean path on every agent: verify the merge, close a GitHub ticket, pull the base, remove the worktree and branch. The agent acts only on its exit code. Today's [dotfiles deploy step is a deferred command hook](https://github.com/IdahoEv/Fovea/blob/main/docs/fovea-roadmap.md#deferred-to-later-milestones), so no agent gets it from Fovea in M1.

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
| Add a directory (`/add-dir`) | `/add-dir` (S) | none; the adapter asks you (S) | none; the adapter asks you (S) | none; the adapter asks you (S) |
| Leave a worktree (`ExitWorktree`, which `/governor` forbids itself) | `ExitWorktree` (S) | none; the adapter keeps `/governor` in place (S) | `session_move` (S) | none (S) |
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
| [#280 layout](workstream-code-layout.md) | Layout followed; adds `session-rules.md`, `commands.yaml`, `hooks.yaml` and the plugin manifest, and commands move from `assets/commands/` to skills |
| #280 | Its per-agent rendering step is replaced by [Delivery](#delivery): Claude loads the clone as a plugin, and other agents get pointers and wrappers. You run Fovea from a clone, not a release archive; how its shell tools reach your PATH is [open](#open) |
| #280 | `/remind` moves into Fovea as a basic M1 command; its [entry-point table](workstream-code-layout.md#what-each-current-entry-point-becomes) leaves it in dotfiles. `/tighten` stays in dotfiles, as it says |
| #280 | That table's wrapper row omits `dot_codex/skills/` and `dot_gemini/config/skills/`, and it moves `implement.md`, which #288 retires |
| #280 | Phase 7's override test is dropped, because Fovea has no same-name replacement. Wrappers get a stable path: the clone |
| [#282 settings](workstream-config.md#merging-and-validation) | Same-name replacement of prompt files is dropped. `.append.md`, its ordering rule and `prompts.<name>.enabled` move out of M1 |
| #282 | Its `aliases` key is dropped; `/talk` and `/implement` are fixed commands |
| [#288 prompts](workstream-prompts.md#what-a-user-must-be-able-to-do) | Extending and disabling default fragments move out of M1 |
| #288 | Its "replaceable review practice" rows lose same-name replacement: a repo adds reviewers and lenses under new names. #280's "override one file" goes the same way |
| #288 | `/tighten` stays in dotfiles, not shipped as a default |
| #288 | The `cd` guard stays outside Fovea, not shipped with the Claude integration |
| #288 | Its local wrapper and adapter rows are settled by [Delivery](#delivery). The cloud adapters (`claude-cloud.md`, `codex.md`) and the Codex kickoff prefix (`lib/codex_workflow.py context`) are not |
| #288 | Its [fragment composition](workstream-prompts.md#effects-on-other-issues) requirement is met by [`fovea prompt`](#how-a-command-gets-its-extra-text) |
| #288 | Its unverified point about loading instructions for Fovea sessions only no longer matters: `session-rules.md` is loaded as prompt text |

## Open

| Question | Settled by |
|---|---|
| How do you test Fovea's OpenCode and agy wrappers while dotfiles owns the same file names? | The first Fovea delivery ticket |
| Can the plugin manifest point at `assets/skills/` and `assets/agents/`, or must they sit at the clone's top level? | The first Fovea delivery ticket |
| How do `fovea` and user-run tools such as `wm` reach your shell PATH: `uv tool install` from the clone, or links? | The first Fovea delivery ticket |
| Can cloud sessions load the plugin through a repo's `.claude/settings.json`? | Past M1 |
| What does `/iterate` need and contain? | Its design ticket |
| Does the [review manager](workstream-prompts.md#inventory-and-classification), written to ask the user directly, fail to on Claude today as the docs imply? | A test when it's ported, under the subagent question rule above |
