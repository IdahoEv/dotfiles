# Which dotfiles prompts Fovea ships

Fovea ships the workflow's mechanics as **core**, and its engineering practices, stops, attention aids and style as **defaults** that a user can replace, extend or disable. Everything about the owner, their machines or their other tools stays **personal** in dotfiles. Nothing is locked. A user's explicit settings win over any Fovea default.

Decision record for #288, agreed in discussion. **Provisional** marks what later design may change. † marks a row or part classified from the criteria without being asked about individually. No prompt text is written or moved.

## Criteria

Attention is Fovea's central theme, but Fovea is also an engineering workflow: a practice that helps agents produce reliable results, such as test-driven development, saves the attention spent supervising them. A user may still turn it off, for example on a throwaway prototype.

Apply to each file, or to each part of a mixed file. The first match wins.

| Test | Question | Class |
|---|---|---|
| T1 | Is it only about the owner, their machines, employer or other tools? | Personal |
| T2 | Does a core command or session type fail without it (command steps, session roles, record updates, handoffs, output another part reads)? | Core |
| T3 | Is it an engineering practice, stop, attention aid or style that helps reliability or saves attention, where reasonable users or projects differ? | Default |
| T4 | Anything else | Personal |

- `item` in the Test column: the owner decided that item directly. This covers cases where the only argument was that another approach would also work.
- Numbers (parallel chains, review rounds, caps, thresholds) are Fovea settings with default values.
- **Retire** and **Replace** are dispositions, not classes. A row marked with one shows it in place of a class. #289 decides the form of replacements.
- **Provider** is a destination, not a class: tracker- or bot-specific text moves to a provider module, and T1 does not make it personal †. Which modules ship and how one is chosen are open for #280.
- **Core versus default:** a default has a supported way to replace, extend or disable it. Changing core means replacing the whole prompt at the user's own risk.

## Inventory and classification

Sizes are lines / words. Scripts have no row, except hooks and the kickoff text listed under [Kickoffs and templates](#kickoffs-and-templates-tools). Statusline files, sounds, plugin and tool config, `workflow/manifest.txt`, reference docs under `docs/` (including `cloud-workflow.md` †) and stray task files are not prompts and have no row.

### Commands (`dot_claude/commands/`)

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `discuss.md` | Open a discussion session | 27 / 175 | Talk | Mixed | split | Mechanics plus a retired label rule |
| `finalize.md` | Clean up a merged branch | 75 / 650 | `/finalize` | Mixed | split | Includes tracker and deploy text |
| `generate_prd.md` | Write a PRD | 402 / 1557 | none | Retire | item | The `/start` plan gate replaces it |
| `github-review-comments.md` | Control PR review rounds | 116 / 1285 | Implement, `/github-review-comments` | Mixed | split | Control loop plus provider and stop rules |
| `governor.md` | Govern a project's tickets | 111 / 914 | Governor | Mixed | split | Role plus conduct preferences |
| `groom.md` | Complete under-specified tickets | 75 / 523 | Governor, `/groom` | Mixed | split | Walk plus thresholds |
| `implement.md` | Implement a written plan | 360 / 1534 | none | Retire | item | `/implement` becomes an alias of `/start` |
| `land.md` | Merge, then finalize | 11 / 93 | `/land` | Core | T2 | Delivery step |
| `literal_create_plan.md` | `/create_plan`: write a plan | 545 / 2429 | none | Retire | item | The `/start` plan gate replaces it |
| `local-review-cycle.md` | Launch the local review manager | 43 / 362 | Implement, Review manager | Core | T2 | Review handoff |
| `merge.md` | Merge the PR | 33 / 227 | `/merge` | Core | T2 | Delivery step |
| `open-pr.md` | Push and open the PR | 178 / 1279 | `/open-pr` | Mixed | split | Delivery plus PR preferences |
| `pick.md` | Choose parallel-safe tickets | 83 / 704 | Governor, `/pick` | Mixed | split | Selection plus ranking and limits |
| `project-review-apply.md` | Review the project, then act | 15 / 105 | Project review | Core | T2 | Command entry point |
| `project-review.md` | Launch the project review | 36 / 233 | Project review | Core | T2 | Command entry point |
| `prompt-audit.md` | Audit committed prompts | 84 / 599 | `/prompt-audit` | Default | T3 | Keeps agents reliable |
| `remind.md` | Re-orient after time away | 19 / 181 | `/remind` | Default | T3 | Saves attention |
| `research_codebase.md` | Research a codebase | 205 / 1415 | `/research_codebase` | Personal | item | Owner's tool; update tracked in #290 |
| `start.md` | Start ticket sessions | 176 / 1655 | Implement, `/start` | Mixed | split | Setup plus tracker and naming text |
| `sync.md` | Merge base into the branch | 47 / 304 | `/sync` | Mixed | split | Sync plus a test-skipping rule |

### Agents (`dot_claude/agents/`)

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `local-review-cycle-manager.md` | Run the local review cycle | 26 / 288 | Review manager | Core | T2 | Session role |
| `github-review-repair-agent.md` | One round of PR fixes | 29 / 338 | `/github-review-comments` | Core | T2 | Fresh-context role |
| `project-review-manager.md` | Orchestrate a project review | 22 / 207 | Project review | Core | T2 | Session role |
| `pr-reviewers/pr-reviewer-architecture.md` | Review design fit | 22 / 217 | Review manager | Default | T3 | Replaceable review practice |
| `pr-reviewers/pr-reviewer-correctness.md` | Review behavior and tests | 19 / 140 | Review manager | Default | T3 | Replaceable review practice |
| `pr-reviewers/pr-reviewer-prompt.md` | Review prompt changes | 33 / 345 | Review manager, `/prompt-audit` | Default | T3 | Replaceable review practice |
| `pr-reviewers/pr-reviewer-robustness.md` | Review failure handling | 23 / 289 | Review manager | Default | T3 | Replaceable review practice |
| `pr-reviewers/pr-reviewer-security.md` | Review app security | 22 / 190 | Review manager | Default | T3 | Replaceable review practice |
| `pr-reviewers/pr-reviewer-supply-chain.md` | Review build and config security | 21 / 158 | Review manager | Default | T3 | Replaceable review practice |
| `project-lenses/project-lens-architecture.md` | Lens: architecture | 22 / 229 | Project review | Default | T3 | Replaceable review practice |
| `project-lenses/project-lens-docs.md` | Lens: documents | 25 / 355 | Project review | Default | T3 | Replaceable review practice |
| `project-lenses/project-lens-plan.md` | Lens: plan fit | 22 / 247 | Project review | Default | T3 | Replaceable review practice |
| `project-lenses/project-lens-quality.md` | Lens: code quality | 23 / 279 | Project review | Default | T3 | Replaceable review practice |
| `project-lenses/project-lens-triage.md` | Lens: ticket triage | 32 / 333 | Project review | Default | T3 | Replaceable review practice |
| `codebase-analyzer.md` | Explain implementation | 143 / 815 | `/generate_prd`, `/create_plan` | Retire | item | Research set retired |
| `codebase-locator.md` | Find files | 122 / 746 | `/generate_prd` | Retire | item | Research set retired |
| `codebase-pattern-finder.md` | Find similar code | 192 / 914 | `/generate_prd`, `/create_plan` | Retire | item | Research set retired |
| `web-search-researcher.md` | Research on the web | 123 / 814 | none by name | Retire | item | Research set retired |
| `codebase-introducer.md` | Introduce a new codebase | 128 / 1110 | none | Personal | item | Not part of the workflow |
| `productivity-coach.md` | Coach on the owner's productivity plan | 58 / 559 | none | Personal | T1 | About the owner |
| `test-generator.md` | Write tests in the owner's stacks | 148 / 755 | none | Personal | item | Not part of the workflow |

### Skills (`dot_claude/skills/`)

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `github-review-procedure/SKILL.md` | Work through PR comments | 514 / 3869 | `/github-review-comments` | Mixed | split | Procedure plus bot-specific text |
| `local-review-cycle-procedure/SKILL.md` | Bounded review-and-fix cycle | 101 / 2322 | Review manager | Mixed | split | Cycle plus triage and test practice |
| `project-review-procedure/SKILL.md` | Run a project review | 106 / 987 | Project review | Core | T2 | Command steps |
| `project-review-apply-procedure/SKILL.md` | Act on a review report | 67 / 718 | Project review | Core | T2 | Command steps |
| `reviewer-contract/SKILL.md` | Reviewer inputs and output | 55 / 1008 | Review manager | Mixed | split | I/O contract plus review practice and a budget |
| `review-lens-contract/SKILL.md` | Lens inputs and output | 58 / 673 | Project review | Core | T2 | The manager reads the output |
| `security-review-rubric/SKILL.md` | Security criteria | 30 / 287 | Security reviewers | Default | T3 | Replaceable review practice |
| `prompt-review/SKILL.md` | Prompt review criteria | 156 / 1147 | `/prompt-audit`, prompt reviewer | Default | T3 | Keeps agents reliable |
| `terse-docs/SKILL.md` | Documentation style | 228 / 1802 | any session that writes docs | Mixed | split | Style plus personal budgets |
| `tighten/SKILL.md` | Cut comment and doc bloat | 177 / 1154 | `/tighten` | Default | T3 | Optional style aid |
| `workflow/SKILL.md` | Improve the workflow itself | 196 / 1652 | `/workflow` | Mixed | split | Mostly predates the ticket flow |
| `workflow/delivery.md` | Ship dotfiles changes | 129 / 940 | `/workflow` | Personal | T1 | `chezmoi` deploy |

### Global instructions, voice and hooks

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `dot_claude/CLAUDE.md.tmpl` | Global instructions | 162 / 1839 | every Claude session | Mixed | split | Split by section below |
| `dot_claude/user_writing_voice.md` | Owner's writing voice | 82 / 570 | none in repo | Personal | T1 | Voice |
| `dot_claude/hooks/executable_no-cd-write.py` | Deny `cd` plus write | 81 / 393 | every Claude session | Default | item | Ships with the Claude Code integration |
| `dot_claude/modify_private_settings.json.tmpl` | Hooks, permissions, plugins | 362 / 898 | every Claude session | Mixed | split | Workflow and machine hooks together |
| `dot_gemini/config/AGENTS.md.tmpl` | AGY global instructions | 10 / 122 | every AGY session | Mixed | split | Shell rules plus adapter imports |
| `dot_gemini/antigravity-cli/modify_private_settings.json.tmpl` | AGY settings | 94 / 213 | every AGY session | Personal | T1 | Machine settings |

### This repo's own config

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `CLAUDE.md` | This repo's instructions | 34 / 320 | dotfiles sessions | Personal | T1 | This repo only |
| `AGENTS.md` | This repo's entry point for other agents | 5 / 49 | non-Claude sessions | Personal † | T1 | This repo only |
| `.claude/governor.md` | This repo's planning facts | 42 / 389 | Governor | Personal | T1 | This repo only |
| `.claude/kickoff-preamble.md` | This repo's working agreement | 5 / 54 | Implement, Talk | Personal | T1 | This repo only |
| `.claude/project-review.md` | This repo's review config | 67 / 279 | Project review | Personal | T1 | This repo only |
| `.claude/agents/pr-reviewers/pr-reviewer-dotfiles-safety.md` | Block private references | 44 / 318 | Review manager | Personal | T1 | This repo only |
| `.codex/agents/dotfiles-safety-reviewer.toml` | Codex copy of the safety reviewer | 37 / 278 | none by name | Personal † | T1 | This repo only |
| `.claude/agents/project-lenses/project-lens-dotfiles-safety.md` | Lens: private references | 31 / 310 | Project review | Personal | T1 | This repo only |
| `.claude/agents/project-lenses/project-lens-prompts.md` | Lens: prompt files | 33 / 287 | Project review | Personal | T1 | This repo only |

### Kickoffs and templates (`tools/`)

The `/open-pr` sibling-session kickoff is inside `open-pr.md`.

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `session-kickoff.md` | Discussion session rules | 15 / 198 | Talk | Mixed | split | Talk-to-ticket handoff plus conduct rules and a retired label rule |
| `project-config-templates/governor.md` | Blank planning-facts file | 20 / 74 | Governor | Core | T2 | Commands read it |
| `project-config-templates/project-review.md` | Blank review config | 49 / 239 | Project review | Core | T2 | Commands read it |
| `start-ticket.sh` `personal_assets_block` | List the user's project assets | 9 / 102 | Implement, Talk | Core | T2 | Extension discovery |
| `start-ticket.sh` `run_session` | Build the discussion kickoff | 26 / 117 | Talk | Core | T2 | Session setup |
| `start-ticket.sh` `chain_block` | Chain working agreement | 14 / 172 | Implement | Mixed | split | Chain mechanics plus caps and stops |
| `start-ticket.sh` `sequence_block` | Plan gate and delivery order | 15 / 206 | Implement | Mixed | split | Order plus stops and providers |
| `start-ticket.sh` `unattended_block` | Unattended review rules | 12 / 148 | Implement | Mixed | split | Handoff plus caps and bot names |
| `start-ticket.sh` kickoff assembly | Assemble the ticket kickoff | 29 / 156 | Implement | Core | T2 | Session setup |
| `workflow-session.sh` kickoff | Kickoff for `/workflow` sessions | 16 / 155 | `/workflow` | Retire | item | Session script retired |
| `lib/codex_workflow.py` `context` | Prefix the kickoff for local Codex sessions | 8 / 51 | Implement, Talk | Replace † | — | Loads the Codex adapter, so follows it |

### Codex wrappers (`dot_codex/skills/`)

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `discuss/SKILL.md.tmpl` | Codex wrapper for `/discuss` | 10 / 47 | `/discuss` | Replace | item | #289 decides the delivery form |
| `finalize/SKILL.md.tmpl` | Codex wrapper for `/finalize` | 10 / 46 | `/finalize` | Replace | item | #289 decides the delivery form |
| `github-review-comments/SKILL.md.tmpl` | Codex wrapper for `/github-review-comments` | 10 / 47 | `/github-review-comments` | Replace | item | #289 decides the delivery form |
| `governor/SKILL.md.tmpl` | Codex wrapper for `/governor` | 10 / 48 | `/governor` | Replace | item | #289 decides the delivery form |
| `groom/SKILL.md.tmpl` | Codex wrapper for `/groom` | 10 / 47 | `/groom` | Replace | item | #289 decides the delivery form |
| `land/SKILL.md.tmpl` | Codex wrapper for `/land` | 9 / 46 | `/land` | Replace | item | #289 decides the delivery form |
| `local-review-cycle/SKILL.md.tmpl` | Codex wrapper for `/local-review-cycle` | 10 / 48 | `/local-review-cycle` | Replace | item | #289 decides the delivery form |
| `merge/SKILL.md.tmpl` | Codex wrapper for `/merge` | 9 / 47 | `/merge` | Replace | item | #289 decides the delivery form |
| `open-pr/SKILL.md.tmpl` | Codex wrapper for `/open-pr` | 10 / 49 | `/open-pr` | Replace | item | #289 decides the delivery form |
| `pick/SKILL.md.tmpl` | Codex wrapper for `/pick` | 10 / 45 | `/pick` | Replace | item | #289 decides the delivery form |
| `start/SKILL.md.tmpl` | Codex wrapper for `/start` | 10 / 48 | `/start` | Replace | item | #289 decides the delivery form |
| `sync/SKILL.md.tmpl` | Codex wrapper for `/sync` | 9 / 49 | `/sync` | Replace | item | #289 decides the delivery form |

### OpenCode wrappers (`dot_config/opencode/commands/`)

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `discuss.md.tmpl` | OpenCode wrapper for `/discuss` | 7 / 36 | `/discuss` | Replace | item | #289 decides the delivery form |
| `finalize.md.tmpl` | OpenCode wrapper for `/finalize` | 7 / 36 | `/finalize` | Replace | item | #289 decides the delivery form |
| `github-review-comments.md.tmpl` | OpenCode wrapper for `/github-review-comments` | 7 / 36 | `/github-review-comments` | Replace | item | #289 decides the delivery form |
| `governor.md.tmpl` | OpenCode wrapper for `/governor` | 7 / 36 | `/governor` | Replace | item | #289 decides the delivery form |
| `groom.md.tmpl` | OpenCode wrapper for `/groom` | 7 / 33 | `/groom` | Replace | item | #289 decides the delivery form |
| `land.md.tmpl` | OpenCode wrapper for `/land` | 7 / 29 | `/land` | Replace | item | #289 decides the delivery form |
| `local-review-cycle.md.tmpl` | OpenCode wrapper for `/local-review-cycle` | 7 / 32 | `/local-review-cycle` | Replace | item | #289 decides the delivery form |
| `merge.md.tmpl` | OpenCode wrapper for `/merge` | 7 / 34 | `/merge` | Replace | item | #289 decides the delivery form |
| `open-pr.md.tmpl` | OpenCode wrapper for `/open-pr` | 7 / 33 | `/open-pr` | Replace | item | #289 decides the delivery form |
| `pick.md.tmpl` | OpenCode wrapper for `/pick` | 7 / 41 | `/pick` | Replace | item | #289 decides the delivery form |
| `start.md.tmpl` | OpenCode wrapper for `/start` | 7 / 32 | `/start` | Replace | item | #289 decides the delivery form |
| `sync.md.tmpl` | OpenCode wrapper for `/sync` | 7 / 28 | `/sync` | Replace | item | #289 decides the delivery form |

### AGY wrappers (`dot_gemini/config/skills/`)

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `discuss/SKILL.md.tmpl` | AGY wrapper for `/discuss` | 8 / 43 | `/discuss` | Replace | item | #289 decides the delivery form |
| `finalize/SKILL.md.tmpl` | AGY wrapper for `/finalize` | 8 / 46 | `/finalize` | Replace | item | #289 decides the delivery form |
| `github-review-comments/SKILL.md.tmpl` | AGY wrapper for `/github-review-comments` | 8 / 40 | `/github-review-comments` | Replace | item | #289 decides the delivery form |
| `governor/SKILL.md.tmpl` | AGY wrapper for `/governor` | 8 / 43 | `/governor` | Replace | item | #289 decides the delivery form |
| `land/SKILL.md.tmpl` | AGY wrapper for `/land` | 8 / 47 | `/land` | Replace | item | #289 decides the delivery form |
| `local-review-cycle/SKILL.md.tmpl` | AGY wrapper for `/local-review-cycle` | 8 / 43 | `/local-review-cycle` | Replace | item | #289 decides the delivery form |
| `merge/SKILL.md.tmpl` | AGY wrapper for `/merge` | 8 / 47 | `/merge` | Replace | item | #289 decides the delivery form |
| `open-pr/SKILL.md.tmpl` | AGY wrapper for `/open-pr` | 8 / 41 | `/open-pr` | Replace | item | #289 decides the delivery form |
| `pick/SKILL.md.tmpl` | AGY wrapper for `/pick` | 8 / 48 | `/pick` | Replace | item | #289 decides the delivery form |
| `remind/SKILL.md.tmpl` | AGY wrapper for `/remind` | 8 / 42 | `/remind` | Replace | item | #289 decides the delivery form |
| `start/SKILL.md.tmpl` | AGY wrapper for `/start` | 8 / 43 | `/start` | Replace | item | #289 decides the delivery form |

### Host adapters (`workflow/adapters/`)

| Path | Role | Lines / words | Used by | Class or disposition | Test | Reason |
|---|---|---|---|---|---|---|
| `agy.md` | AGY adapter | 74 / 1825 | covered commands | Replace | item | #289 decides the delivery form |
| `claude-cloud.md` | Claude cloud adapter | 62 / 1611 | covered commands | Replace | item | #289 decides the delivery form |
| `codex-local.md` | Codex CLI adapter | 66 / 1507 | covered commands | Replace | item | #289 decides the delivery form |
| `codex.md` | Codex Cloud adapter | 48 / 681 | covered commands | Replace | item | #289 decides the delivery form |
| `opencode-local.md` | OpenCode adapter | 68 / 1924 | covered commands | Replace | item | #289 decides the delivery form |

## Mixed files

Shortcut, CodeRabbit and Copilot text leaves every command prompt for **provider** modules (layout: #280).

| File | Core | Default | Elsewhere |
|---|---|---|---|
| `discuss.md` | Open a Talk session | Discussion happens outside the current session | Retire: short label rule |
| `finalize.md` | Verify merge, close ticket, clean up, handoffs | — | Provider: Shortcut. Personal hook: dotfiles deploy |
| `github-review-comments.md` | Controller, fresh repair agent, record verdicts, poll | Commit approval, unattended mode, re-review choice | Settings: round cap, poll timing. Provider: bots |
| `governor.md` | Planning role, no code, primary worktree, project context file, user's project assets | Quiet startup, ask for missing directories, discussion elsewhere, ticket-writing rules, ranking order, planning-doc discipline † | Retire: `standing_ticket` line |
| `groom.md` | Find under-specified tickets, walk them, apply edits | Sibling session for large passes, confirm each edit | Setting: sibling threshold (3). Provider: Shortcut |
| `open-pr.md` | Draft inputs, ship, relay result, sibling kickoff | Capped body, AI disclosure, sibling-repo fan-out, lean handoff | Settings: caps. Provider: bots, trackers. Personal: milestone and board step |
| `pick.md` | Gather tickets and in-flight work, report a start line | Collision rules, ranking order | Setting: max chains. Provider: Shortcut limits |
| `start.md` | Create worktree and session, repair ticket state, report | Lean enrichment | Provider: tracker repair. Retire: short label rule |
| `sync.md` | Merge base, resolve conflicts, finish | Run tests only if a resolution touched logic | — |
| `github-review-procedure` | Fetch, judge, fix, reply, resolve | Quick and Slow modes, approval before commit, AI disclosure | Provider: CodeRabbit and Copilot handling |
| `local-review-cycle-procedure` | Reviewer discovery, rounds, verdicts, report | Triage bar, failing test first, never disable tests, design gate † | Settings: round cap. Retire: legacy reviewer migration † |
| `reviewer-contract` | Reviewer inputs, read-only rule, output | Retrieval checks, evidence bar † | Setting: retrieval budget |
| `terse-docs` | — | Structure, human voice, code comments; other general drafting sections † | Personal: word budgets, Notion rules |
| `workflow/SKILL.md` | — | Prompt-writing guidance, as an optional skill | Personal derivative: parts still useful in dotfiles. Retire: the rest and the session script |
| `session-kickoff.md` | No ticket or edits during discussion, move onto a ticket | Wait before researching, ticket-draft approval, plan gate † | Retire: short label rule † |
| `chain_block` | One worktree and PR, links in order | Light review per link, stop on a stall | Settings: rounds, attempt limit |
| `sequence_block` | Delivery order | Plan gate, user merges, stuck means stop; design gate as a project setting † | Provider and personal: home and work review text |
| `unattended_block` | Review wait and handoff | Unattended mode, wait for PR approval | Setting: round cap. Provider: Copilot |
| `modify_private_settings.json.tmpl` | Needs-you clearing and telemetry hooks | `cd`-write hook | Personal: terminal tab hooks, permissions, environment, plugins, statusline |
| `AGENTS.md.tmpl` | — | — | Personal: shell rules. Replace: imports |

`CLAUDE.md.tmpl` by section:

| Section | Class or disposition | Note |
|---|---|---|
| Bio, load greeting, explainer-subagent rule | Personal | |
| Test-driven development, design style, build only what's asked, comment rules | Default | |
| Tone, reply style, self-contained asks | Default | Fovea's style section |
| Lean handoffs | Default | |
| `cd` rule | Default | Ships with its hook |
| Commit pause outside ticket work | Default | On |
| Ticket implementation: no commit pause, stop when stuck, never weaken tests | Default | Attempt limit is a setting |
| Worktree creation, already-started kickoff, phases, needs-you, Talk marker | Core | Except the kickoff's plan gate, stop before merge, and ban on force-pushing or pushing the default branch: Default † ([Defaults and stops](#defaults-and-stops)) |
| Branch naming | Default † | Tracker text goes to a provider module; ticket identity becomes settings |
| Documentation errors, env files | Personal | |
| "Use `terse-docs`" | Default † | Follows the skill |
| Search-year rule, git-tools-on-PATH note | Retire | |

## Defaults and stops

The style section (reply style, self-contained asks, code style, the document-style subset) is a softer layer than the commands and review agents: useful recommendations.

These ship on, and each can be turned off:

- **Stops:** plan, then go; the user merges; stuck means stop. Security-sensitive projects may want more stops, and others fewer.
- **Safety rules:** never weaken tests, independent review, no force-push or default-branch push †, honest reporting.
- **AI disclosure:** recommended, and worded for any agent, not only Claude. The owner treats it as mandatory in their own settings.

### What a user must be able to do

**Provisional; mechanism belongs to #282.** This builds on the layers and merge rules in [workstream-config](workstream-config.md).

| Need | Required behavior | Example |
|---|---|---|
| Switch or tune | On/off and numbers are settings keys | `review.independent: false`, `pick.max_chains: 4` |
| Replace | A same-named prose file in a higher layer wins | `prompts/reply-style.md` |
| Extend | An append file adds to the lower layer | `prompts/reply-style.append.md` |
| Disable | A settings key drops the fragment | |
| Escape hatch | Replace a whole prompt; it stops receiving Fovea fixes | `commands/pick.md` |
| Inspect | Show the effective value and its source | `config explain <key>` |

So each default's prose must be a small named file, separate from core prompts.

### Weakening a check

This builds on the rule in [workstream-concept](workstream-concept.md). The last bullet gives notice without asking approval. Whether that satisfies [workstream-config](workstream-config.md), where weakening a required check through any layer needs the user's approval, is open for #282.

- Fovea's defaults declare no enforced blocks. Default stops are workflow steps, and the user's explicit instruction can waive them.
- The user's own edit to their settings counts as approval.
- An agent needs explicit approval of the exact change before it adds, tightens, weakens or disables a check in any layer. This includes a rule written into a prompt.
- A committed project file outranks the user layer. It may weaken the user's check, but Fovea says which file did so before relying on it.

## Respecting a user's existing setup

People trying Fovea already have their own `CLAUDE.md`, `AGENTS.md`, settings and commands.

**Agreed:**

- A user's explicit settings win when they conflict with a Fovea default. This includes their own agent instructions and settings.
- Fovea ships a script that warns the user when their Claude or other agent settings would conflict significantly with Fovea.

**Provisional:** these rules were proposed alongside and not separately confirmed.

| Topic | Rule |
|---|---|
| Precedence | The user's words in the session, then their Fovea settings, then their and the project's agent instructions, then Fovea defaults |
| Core | Records, handoffs and parsed output apply inside Fovea commands; an unclear conflict over a stop means stop and ask |
| Instruction files | Fovea never edits them |
| Reach | Defaults load only in Fovea sessions and commands |
| Settings | Changes are additive, shown, approved and reversed by uninstall |
| Hooks | A global hook is opt-in and limited to Fovea sessions where the agent allows |
| Name clashes | Never overwrite a command, agent or skill; report the clash |

- **Open for #282:** where project, overlay and workstream settings rank in the precedence rule; whether the user's or the project's agent instructions win; whether instructions that weaken a stop or safety rule need approval.
- **Limit:** scripts obey only Fovea settings. Precedence between pieces of prose depends on the agent's judgment.
- **Unverified:** whether each agent can load instructions for Fovea sessions only (#289).

## Where personal prompts attach

Mechanism belongs to #282 and layout to #280.

| Extension point | Carries | Status |
|---|---|---|
| User-layer prose files that append to or replace defaults | Writing voice, extra reply rules, document budgets | Layers designed in workstream-config; fragments are new |
| User or project-overlay commands, agents, skills, reviewers, lenses | `/research_codebase`, test generator, introducer, coach | Extends today's reviewer discovery |
| A project's own agents and context files | This repo's reviewer, lenses, planning facts, kickoff preamble, review config; finalize notes | Exists |
| Before and after hooks on commands | `chezmoi` deploy after `/finalize`, milestone and board step after `/open-pr` | **Gap** |
| The agent's own global file and settings | Bio, explainer rule, env notes, terminal hooks, permissions | Outside Fovea |

## Gaps and changes

### Fovea needs, dotfiles lacks

| Gap | Note |
|---|---|
| `/iterate` | Below |
| `/handoff`, takeover, drop, dismiss, list, record editing | Planned in [workstream-lifecycle](workstream-lifecycle.md) and [workstream-ui](workstream-ui.md) |
| Workstream naming prompt | Replaces the 3–4-word label rule while the slug is redesigned |
| Command hooks | Above |
| Default fragments and `config explain` | Needed for replace, extend and disable |
| Style section | Home for the soft defaults |
| Agent-neutral AI disclosure | Covers commits, PRs and comments |
| Settings conflict warning script | Above |
| Optional prompt-writing skill | Taken from `/workflow` |

### `/iterate` (provisional)

It is modeled on a `/tune` command in one of the owner's other projects.

| Part | Behavior |
|---|---|
| Core | A long-lived workstream with no ticket; one change per round trip; verify, then hand back with a blocking question; keep a running record; one PR at the end, shipped only on request |
| Default | No commits during a pass |
| Default | A queue of labeled issues, one at a time, all closed by the final PR |
| Default | Unattended only on request, using the project's verification harness |
| Option, off by default | Automatic light review: turning it on commits each accepted change, then reviews that commit without blocking the next change |
| Project settings | Build and test commands, verification harness, labels |

### Aliases

Fovea declares its aliases (`/talk` for `/discuss`, `/implement` for `/start`) once, in a command registry. Users add their own in settings. Wrappers do not define aliases.

### Retired or replaced

| Item | Replacement |
|---|---|
| `/generate_prd`, `/create_plan`, old `/implement` | `/start` plan gate and delivery order |
| Four research agents | None; `/research_codebase` stays personal (#290) |
| `/workflow` session script and most of the skill | Optional prompt-writing skill; personal derivative |
| 3–4-word label rule | New naming prompt |
| Search-year rule, tools-on-PATH note, `standing_ticket` line | None |
| Host adapters and Codex, OpenCode and AGY wrappers | Form decided by #289 |

## Effects on other issues

None of these issues is edited here.

| Issue | Effect |
|---|---|
| #280 modules | Needs provider modules for trackers and review bots, with a decision on which ship and how one is chosen; default fragments apart from core prompts; a command registry with aliases; command hooks; the conflict script; a home for the style section |
| #282 settings | Needs on/off and numeric keys; fragment replace, append and disable; user aliases; hook declarations; source inspection; the approval and project-weakening notices; precedence against agent instructions and settings, including its open cases; whether notice is enough when a committed file weakens a check; `/iterate` project keys and light review |
| #289 prompt format | Must support fragment composition, loading defaults only in Fovea sessions, and non-destructive install; decides what replaces adapters and wrappers and how the Claude Code `cd`-write hook maps to other agents; its feature inventory can start from the tables above |
