# Monitoring and managing sessions and workstreams

**One of Fovea's primary products is the Triage List (working name): data describing all your agent work, ordered so you can decide what needs attention without opening each session.** It combines workstreams, worktrees and sessions across Claude Code, Codex, OpenCode and agy, on both your hosts. Fovea's terminal, herdr and later tmux lists are views of it, and more views may follow. The first milestone is a step up from today's dotfiles when it can show who needs you and what each piece of work is for, across all four agents under herdr.

This is the target design; none of it is built. Today's ways of finding who needs you, and of keeping context visible in Claude Code, are the minimum to match. The design stays here until its replacement, the Fovea repository, matches dotfiles. [Display templates](workstream-templates.md) covers what each screen shows and how you format it. The [concept](workstream-concept.md), [record lifecycles](workstream-lifecycle.md), [record schemas](workstream-schema.md) and [herdr findings](herdr-cross-host.md) sit underneath. Command names are placeholders.

Marks: **Tested** (herdr findings), **Seen** (observed on this host), **Help** (local `--help`, behavior not run), **Repo** (what current code does), **Doc** (vendor documentation), **3P** (third party), **Unverified**, **Gap** (no known way). **[D*n*]** points to an [unresolved dependency](#unresolved-dependencies).

## Layers

| Layer | Provides | Needs herdr or tmux |
| --- | --- | --- |
| 1. Records, the Triage List and Fovea commands | Stored state; the list built from it; every action, from a shell or by asking an agent | No |
| 2. Names and annotations in other tools | Names, tags and statuslines inside each agent's own UI, as far as it allows | No |
| 3. Fovea views of the list | A terminal view for one host, a herdr panel across hosts, later a tmux view | Only the panel and tmux view |

- herdr is an experiment, not part of the core. Naming, visibility and attention must also work with one agent alone or with tmux.
- A view holds no state of its own and never reads another display back. Its saved copy of another host's data is disposable.
- The list carries each entry's status, order and name, so every Fovea view uses the same logic unless otherwise specified.
- Where Fovea controls a view, it composes it from the list. Where another tool does, Fovea can't choose what's listed or how it's arranged; it adds names and annotations that help direct your attention.

**Assumptions to revisit for team use:** one person owns all records and alerts, drives every lead, and decides what to drop. Teammates appear only through [merge readiness](#merge-readiness).

## Surfaces

| Surface | Entry points | Displays | Actions |
| --- | --- | --- | --- |
| Terminal view | `list`, typed or asked of an agent | The [Triage List](#the-triage-list) for this host | Commands; shows IDs to act on |
| herdr panel | A herdr pane | The Triage List across hosts, narrow enough to sit beside a conversation | Jump, filter, group, expand helpers, and the [actions](#actions) |
| Detail | Select an entry; `show <id>`; ask the session | Everything about one entry | Jump and the actions for that entry |
| Native name and statusline | The agent's own UI | The current session | Ask the agent |
| Another tool's list view | `claude agents`, `codex agents`, OpenCode tabs | That tool's choice of sessions and layout, with Fovea names and annotations | The tool's own. Fovea can change names, and other things only where a CLI supports it |
| herdr's own lists and phone app | herdr | Terminals and agent status, without our records | Open a terminal |
| herdr header (early milestone 2) | A pane above the main window | The most urgent `[!]` item in one or two wide lines, with room for its summary | Jump |

When Enter is pressed in a Fovea herdr panel or tmux view, you [go to the session](#jump). A tool's own list navigates its own way.

Dotfiles surfaces today, for comparison:

| Existing surface (**Repo**) | Shows | Gap against this design |
| --- | --- | --- |
| Claude statusline | Project, name, tags, PR, sync, reviews, model, effort, context, limits | Claude only; fixed layout; no cost |
| agy statusline | Git state, agent state, PR, review rounds, model, context, sandbox, tasks | Doesn't read the workstream record |
| Claude agent view names | Tags and ticket label, rewritten by scripts | Claude background sessions only |
| Codex thread names | A label set at launch, or later by command | Not kept in step with the record |
| OpenCode session titles | A label set at launch; the agent adds phase prefixes | No automatic phase sync |
| `agy-tmux` dashboard (retired from dotfiles) | agy windows with status, tags, memory, last output; grouping and jump | agy in tmux only; reads status from screen text |
| iTerm tab color | An alert on a tab | No request or context |

## The Triage List

**The list is data, not a screen.** Fovea builds it from the records and other [sources](#data-sources), and every Fovea view reads it. The records remain the only stored session and workstream state; the list is derived from them. "Triage List" is a working name; "Priority List" is the other candidate. Its data format, and whether it is stored or built on demand, are not yet designed **[D13]**.

**An entry is a piece of work, not a session.**

| Entry | When |
| --- | --- |
| Workstream | Every open one, with or without an agent or a worktree |
| Worktree with no record | Every worktree of a known project, so forgotten work shows. Main and deploy checkouts are excluded **[D12]** |
| Standalone session | A session outside any workstream that Fovea detects running, or that has an unresolved alert. Talk, iterate, governor and project review sessions keep their purpose tag |

The list holds:

- each workstream's lead and helpers, and every line's [kind](workstream-templates.md#entry-kind);
- each entry's status, [urgency](#urgency-and-status) order and name;
- a note on a worktree entry about any unlinked session in its folder;
- grouping of sessions on the same ticket;
- the [attributes](workstream-templates.md#attributes) that answer these questions:

| Question | Attributes |
| --- | --- |
| What can I quickly unblock? | `[!]`, with the cause and waiting time |
| What do I want to work on? | A recognizable slug or goal; [summary](workstream-templates.md#summary); project |
| What has gone off the rails? | Cost, time since your last prompt, current action, last output |
| What can I land soonest? | [What remains](#merge-readiness). No time estimate |

Explicit dependencies between workstreams are left out of the early milestones.

### How Fovea views show it

- A workstream entry shows its lead. Helpers are collapsed behind a disclosure control and show when they need you or you expand them.
- The agent icon is blank when no agent is running, and `?` when Fovea can't tell. Reusing herdr's icons in our pane is **Unverified**.
- `[!]` entries come first, and the questions above can be answered from the entry itself.
- You can filter and group by project and host.

### Names

- Names come from the records through your [templates](workstream-templates.md), including in other tools' views. There, a helper's name carries the [helper glyph](workstream-templates.md#entry-kind), since the tool may not nest it under its lead.
- Fovea keeps agent and herdr names in step where it can **[D4]** and marks mismatches.
- Each entry also has a longer one-line [summary](workstream-templates.md#summary), taken from a suitable ticket title or written by an agent, and open to your override.
- A **slug rename** command changes the displayed name. The branch and folder keep theirs. A plain slug such as "outside workflow research" is what makes an entry recognizable.

## Urgency and status

In milestone 1, `[!]` entries sort by these groups, then oldest first:

| Order | Group |
| --- | --- |
| 1 | Permission requests and questions |
| 2 | Other requests and failures, such as plan approval, a stalled review or failed cleanup. Requests of unknown type go here |
| 3 | Ready to merge |
| 4 | Quota warnings, so they don't bury the rest |

Below them come waiting, working, idle, and ended or unknown entries, then the [stale section](#stale-and-remote-information). **Unknown is never shown as idle.** When herdr and a record disagree about live activity, current herdr status wins; an uncleared alert still shows.

**This order is a starting point. Fovea intends to improve on it, eventually with ML or agentic prioritization.** The ordering belongs to the list, so a better one reaches every Fovea view without changing the views. Neither method is designed here.

**Quota:** nearing a limit you set raises `[!]` on all of that agent's affected sessions, because after the limit the agent may be unable to prepare a handoff **[D10]**. In milestone 1 you can't clear this warning by hand. It disappears when a fresh reading falls below your threshold, and you can change the threshold. Other [alerting on unusual values](workstream-templates.md#future-possibilities) is later.

## Merge readiness

"Ready to merge" raises `[!]` even with no agent running. It means every enabled review is accepted and every condition your settings require has passed, and the work is waiting for you. [Only required checks block a merge](workstream-config.md#required-checks). Settings choose from built-in conditions at any [layer](workstream-config.md#layers), including for a single workstream, and weakening a required one needs your approval:

| Condition | Example: solo project | Example: team project |
| --- | --- | --- |
| Enabled reviews accepted | Your chosen cycles | Bot cycles may be turned off |
| Tests or checks pass | Yes | Per project |
| Another person approves | No | Yes |
| No conflicts; nothing uncommitted or unpushed | Yes | Yes |

- An open PR is always required. Your own approval is not a condition.
- An unknown or outdated result never counts as passed. The entry shows what remains.
- Work waiting on a teammate says so without `[!]`.
- Writing your own conditions is later.
- **Fovea refreshes PR, check and approval state periodically while a view of the list is open, or when a command refreshes it.** Without that it can't notice results or merges that happen on GitHub. What runs the refresh and where results are stored are unresolved **[D14]**, so a name or statusline can miss a new `[!]` while no view is open.
- A merged workstream awaiting cleanup turns gray with `[DONE]`.

## Stale and remote information

**Every report from another host is a guide that could be wrong,** whether it came through herdr or Fovea. It shows right away. Before connecting to, stopping, dropping or replacing a remote session, Fovea confirms the session is what it believes it to be, and shows an error if not.

| Situation | Shown |
| --- | --- |
| A report can't be substantiated, such as when a host is down | The entry moves to the **stale section** with its last report, including any `[!]`, and when it was read |
| Fresh data arrives, or the host returns | It replaces the matching stale entry; current entries repopulate |
| Only one source fails | The entry stays in the main list while another source substantiates it. Only the old values are marked stale |
| Never reported | Unknown |

- A last report of working or idle is only history; current status is unknown.
- Older values from another source never pass as current.
- **Clear stale** removes the stale entries from the list, and so from its views. It changes no work or records, and cleared items return if their host does.
- A herdr session with no record that disappears follows the same rules.
- A host can say `connected` while herdr silently drops its rows, for about 43 s in a hang, and herdr's app can keep showing old ones (**Tested**).
- An unreadable record blocks ordinary edits but not [drop](#drop).

## Attention

| Event | The session's own alerts |
| --- | --- |
| You reply to that session | Clear |
| You exit it, run `/clear`, or remove it from the agent's list | Clear |
| It stops unexpectedly, such as a crash or host restart | Stay until you resolve them, marked "ended while asking" |
| Fovea can't tell how it ended | Stay until you resolve them |
| You switch the lead | Earlier requests clear; you repeat any you still need. New ones from an old agent that is running, or may be, still show under the entry |

Alerts about the work itself, such as a stalled review or ready to merge, survive any session ending.

Fovea can't always recognize your exit: Codex gives one [end reason](workstream-lifecycle.md#codex-end-events) for several endings, and no clean-exit signal is known for OpenCode or agy **[D2]**.

To resolve a kept alert:

- **Resume and answer,** where possible. In milestone 1 Fovea shows the resume command; one-step resume is milestone 2.
- **Clear alert:** removes the flag and keeps the session, the work and the record of the question. A new request raises `[!]` again.
- **[Drop](#drop)** the work.

Rarer situations need no predefined recovery; work them through with an agent or by hand.

## Drop

**Drop throws work out so you can start clean.** When resuming and saying "continue" doesn't quickly work, investigating usually costs more than starting over.

| You drop | What happens |
| --- | --- |
| A workstream, or a worktree with no record | Stops its sessions; clears alerts; removes the worktree, local and remote branches, and the records; closes any open PR without merging |
| A session outside a workstream | Stops and dismisses it; leaves its folder alone |
| A helper | Stops and dismisses only the helper |

- One summary, one confirmation. The summary lists what will be removed, including uncommitted and untracked files, unpushed commits, and every session in the folder that is running or can't be checked, linked or not. Deleted local work may be unrecoverable.
- The ticket stays open.
- Before removing anything, Fovea saves a temporary copy of the records outside the worktree. It deletes the copy only when the whole drop succeeds, so removing the worktree can't lose what a retry needs.
- Where Fovea can't stop a session **[D15]**, you stop it. Fovea checks again, or warns that it can't verify it.
- If something can't be stopped or removed, Fovea reports what is left and what you must do, keeps the entry, and reports no success. It never deletes a worktree where a session may still be running without saying so in the confirmed summary.
- For broken or unreadable work, it shows what it could and couldn't verify, and removes only what it can positively identify.
- Until remote control is proven **[D5]**, a drop on another host gives you the command to run there.
- There is no feature for keeping partial work. Handle that by hand, or use clear alert if you only want the flag gone.

## Confirmations

| Where the action starts | How you approve |
| --- | --- |
| A terminal | At its prompt |
| A Fovea panel or view | Inside the view |
| Asking an agent, including from your phone | The agent shows the summary and waits for your reply |
| An unattended process | It can't ask, so Fovea refuses and changes nothing |

- If what would be affected changes before you approve, such as a new uncommitted file or a session starting, Fovea shows a new summary and asks again.
- "Drop this workstream" starts the action; it doesn't approve a summary you haven't seen.
- **Limit:** when an agent relays your answer, Fovea may not be able to prove it came from you. The agent's instructions require it to wait, which is not a technical guarantee.

## Sessions and workstreams

### Identity

| You | Result |
| --- | --- |
| Start through Fovea for a workstream | The session gets the workstream and role you asked for |
| Start an agent yourself, then tell it to take over a workstream | It uses the takeover steps |
| Start an agent yourself and say nothing | No link, lead check or role change, even inside a worktree |
| Resume, compact or `/clear` a session Fovea knows | It keeps its identity when Fovea can match it; otherwise it is standalone until you tell it where it belongs |

### Jump

1. If there is a known safe way to connect, Enter uses it: the matching herdr terminal **[D1]**, the tmux window in a later tmux view, or `claude attach` for a Claude Code background session on this host **[D9]**.
2. Otherwise it shows the host, folder, agent, session ID and any known resume command.
3. For a session that is running or can't be checked, it warns that resuming may open a second copy, and doesn't run the command.

### Finishing

`/finalize` finishes a workstream, and `/land` merges first.

| Result | Records and list |
| --- | --- |
| Cleanup succeeds | The entry, its record and its stopped sessions' records are removed |
| A session is running or can't be checked | It is unlinked; if detected running, it shows as standalone |
| Cleanup fails after a merge | The gray `[DONE]` entry gains `[!]` and names what blocked it, such as uncommitted or untracked files |
| `/land` can't merge | The workstream stays active, with `[!]` and the reason |
| You merge on GitHub | A refresh turns the entry gray `[DONE]` |

A successful retry clears the alert and removes the entry. In milestone 2, finishing gets faster, checks for blockers first, and closes the session.

## Flows

### Find a session that needs you

1. You notice an alert, or the panel beside your current conversation.
2. The top entry is the oldest in the most urgent group, with its request and waiting time. Effort and what it holds up show where the agent gave them.
3. Press Enter, answer in the session, and return. Detecting a reply is **Unverified** on every agent.

With only one agent's own list, its needs-input state and the `!` in names lead you there. That list doesn't show other agents, other hosts, or work with no session; `list` does for this host.

### Inspect context

1. Read the entry: slug, tags, current action and last output.
2. If that isn't enough, open Detail from the entry, run `show <id>`, or ask the session.
3. Follow the ticket and PR links. For earlier discussion, open the transcript path.

Detail works with no agent running and shows every attribute in one fixed layout: the session, the workstream with each review and alert, and the linked sessions with which one leads. A workstream with no readable record shows as unknown, not finished.

### Switch the lead agent

The usual reason is an agent running out of quota.

**By takeover** (from an entry, `takeover <workstream> --to <agent>`, a governor, or a session you started and told to take over):

1. Fovea warns you if the old lead is running or can't be checked. Your request authorizes replacing it. An unattended caller doesn't replace such a lead.
2. [Takeover](workstream-lifecycle.md#agent-handoff) works even when the old agent can't respond. The new lead gets the record, ticket, code and old transcript path.
3. If the launch fails, you're told, and you can retry.

**By `/handoff <agent>`** (milestone 2), run in the old session while it still has quota:

1. Finish current writes and reach a stable state.
2. Commit if possible.
3. Write a summary of where it stopped.
4. Launch the other agent with the ticket and summary locations.
5. Once Fovea validates the new session, it takes the lead and the old session closes. No lead check is needed, because the command states the switch.

If quota has already run out, `/handoff` can't run. The fallback builds a rougher handoff from the records, git state and any saved transcript. Switching on another host is provisional **[D5]**.

## Actions

| Action | Milestone | Confirms |
| --- | --- | --- |
| Show detail, jump, filter, group, expand helpers | 1 | No |
| Slug rename; set summary; clear alert; clear stale | 1 | No |
| Preview a template with sample or live data, including a narrow width, and explain a missing value | 1 | No |
| Drop a workstream or worktree; dismiss a session | 1 | [One summary](#drop) |
| Finish (`/finalize`, `/land`) | 1 updates records and list; 2 is faster and closes sessions | As today, [by any route](#confirmations) |
| Takeover from a Fovea view; `/handoff` | 2, `/handoff` first | Warns about a running lead |
| Park with a reason, such as "after another ticket"; edit title, tickets, settings or purpose; retitle and clean up sessions | 2 | Weakening a required check needs approval |
| Resume a session; start ticket work, a talk or a governor from Fovea | 2 | No |

Until the milestone 2 commands exist, you start and switch agents with today's commands or by asking one.

## Names and annotations in other tools

These direct your attention in views Fovea doesn't compose. The baseline is a short name built by the [simple template](workstream-templates.md#default-templates). Where a name can't be set, the statusline carries context; where neither works, ask the session to `show` it.

| Agent | Setting the name | Statusline | Gap or risk |
| --- | --- | --- | --- |
| Claude Code | `--name`, `/rename`; today a script rewrites background session names (**Repo**) | Custom script showing the record (**Repo**) | The rewrite uses a file the [docs](https://code.claude.com/docs/en/agent-view) call unstable **[D4]** |
| Codex | `thread/name/set` (**Repo**) | Built-in fields only (**3P**); record fields **Unverified** | herdr showed a name with `\| work` appended (**Tested**) |
| OpenCode | `--title` (**Help**); rename tool inside a session (**Repo**) | **Gap** without a plugin | Renaming from outside is **Unverified** **[D4]** |
| agy | **Gap**: it set no title (**Tested**) | Custom script that doesn't read the record yet (**Repo**) | Its input has a read-only title ([**Doc**](https://antigravity.google/docs/cli/statusline)) |

For agents without a usable statusline, a herdr footer pane can stand in; see [templates](workstream-templates.md#herdr-header-and-footer).

## Parity

**Common baseline**, for every agent without herdr: a record per session **[D6]**; `list` and `show` for this host **[D5]**; needs-you entries the agent writes before asking **[D7]**; context through a name, statusline or asking; and the jump fallback. Hooks and herdr add what an agent can't report itself.

### By agent

| Capability | Claude Code | Codex | OpenCode | agy |
| --- | --- | --- | --- | --- |
| Discover its sessions outside herdr **[D11]** | `claude agents --json` (**Seen**) | `thread/list` (**Repo**) | **Unverified** | **Unverified** |
| Needs-you in its own UI | Agent view "Needs input" ([**Doc**](https://code.claude.com/docs/en/agent-view)) | **Unverified** | **Unverified** | No cross-session list known; its statusline gets a confirmation flag (**Doc**) |
| Needs-you through herdr (**Tested**) | Permission and question, with text | Permission without text; question **Unverified**; silent during startup dialogs | Permission and question (question seen on Linux only), generic text; one terminal reported another's question | Permission with command, and question |
| Activity through herdr (**Tested**) | Working, done | Working, done, idle | Working, idle | Working, done, idle |
| herdr title (**Tested**) | Session title | Title | Title | None |
| Attach or resume | `claude attach <id>`, background only (**Help**); an interactive terminal can't be focused (**Gap**) | `codex resume <id>` (**Repo**) | `opencode --session <id>` (**Help**) | `agy --conversation <id>` (**Help**) |
| Launch as new lead | `claude --bg` (**Repo**) | `codex-workflow.sh launch`; today it reuses a recorded thread without a kickoff, which a takeover must not do (**Repo**) | `opencode run` (**Repo**) | `agy --prompt-interactive` in tmux (**Repo**) |
| Running check **[D2]** | Per-process files matched live processes (**Seen**, one look) | Lock files and shared server (**Unverified**) | **Gap** | `presence/` lock files (**Unverified**) |
| Stop a session from outside **[D15]** | **Unverified** | **Unverified** | **Unverified** | **Unverified** |
| Record hooks **[D6]** | Signals mostly seen | Documented, local config only | None | None |

Resuming any of these while it is already running is **Unverified**.

### By environment

| Environment | Find who needs you | Context | Jump | Switch lead | Fallback |
| --- | --- | --- | --- | --- | --- |
| One agent's own UI | Its list, plus `!` in names | Name, statusline, asking | Its own | Ask a session | `list`, `show` |
| One host, no herdr | Terminal view; a tmux view later | `show` | Claude attach **[D9]** | Command | Jump fallback |
| One host under herdr | Panel with live status | Panel, Detail | herdr terminal **[D1]** | Command; launching into a herdr terminal is **Unverified** | Jump fallback |
| Another host through herdr | Panel through a collector **[D5]** | Detail from that host | `hc attach machine/terminal` (**Help**) **[D1]** | Provisional | Stale section; host, folder, command |
| Outside herdr terminals | Records and agent discovery. herdr reported nothing for `claude agents`, or Claude in tmux (**Tested**) | Detail | Claude attach **[D9]** | As above | Jump fallback |
| Phone | herdr app, by status | The name it shows **[D8]** | Opens the terminal | Ask an agent | See below |

### Phone

The phone needs status, the live terminal, and recognizable names; you manage work by asking an agent. The [herdr phone app](https://herdr.dev/mobile/) (**Doc**, untested) lists agents on connected machines by status and opens their terminals. Its page mentions no labels, add-on panels or push, and it excludes herdr's older terminal UI. Don't expect sessions outside herdr terminals there. [Remote Control](https://code.claude.com/docs/en/remote-control) (**Doc**) adds a named list and push for Claude Code only.

Cloud sessions are out of scope for now.

## Data sources

| Source | Gives | Limit |
| --- | --- | --- |
| Session records | Identity, purpose, link, state, activity, alerts, transcript | Not built **[D6]** |
| Workstream records and open list | Slug, tickets, branch, PRs, reviews, failures | Not built |
| Agent discovery and statuslines | Running sessions; [usage values](workstream-templates.md#where-values-come-from) | Differs by agent **[D10]** **[D11]** |
| git and worktree scan | Worktrees, tree state | Needs the project set **[D12]** |
| GitHub refresh | PR state, checks, approvals, merges | Views show the last refresh, with its age |
| herdr terminals and events | Live status, title, host state | herdr terminals only; cleared on exit; unreachable rows vanish (**Tested**) |
| Collector | Each host's records, running checks, herdr rows, read times and last copy | Not built **[D5]** |

The collector puts its own deadline on every call and treats a timeout or a newer record version as unknown ([evidence](herdr-cross-host.md#what-the-collector-and-records-need)). One shared piece of code builds the Triage List from these sources. A list can only cover the hosts whose data reaches it, so without a collector it covers one host.

## Unresolved dependencies

| ID | Depends on | Until resolved |
| --- | --- | --- |
| D1 | Matching a record to its herdr terminal. Only Claude's start hook was shown to get the address (**Tested**) | One session can show twice; jump falls back |
| D2 | Activity, alert, exit and running-check signals per agent | Values show unknown; self-written alerts still work |
| D3 | Data age: workstream records and list entries have no general update time | Show stage, review and read times |
| D4 | Renaming a session from a script, per agent | Names can lag; mismatches are marked |
| D5 | A host read command, the collector, and remote writes through `hc exec` | Cross-host views show only live herdr data; manage on the owning host |
| D6 | Record hooks, and record writes from agent sandboxes | A session without a record appears only through discovery or herdr |
| D7 | Whether each agent reliably writes its own alert | Rely on herdr or the tool's own list |
| D8 | The name the phone app shows | Phone context unconfirmed |
| D9 | Telling a Claude background session from an interactive one from outside | Jump uses the fallback |
| D10 | Quota, cost and other usage values per agent | Show `NA`; no quota warning for that agent |
| D11 | Finding each agent's sessions outside herdr | "Every session" is incomplete for that agent |
| D12 | How Fovea learns which projects and folders to scan | Only projects with records are scanned |
| D13 | The Triage List's data format, and whether it is stored or built on demand | No other view can rely on it |
| D14 | What refreshes GitHub status, and where results and their read times are stored | Updates only while a list view is open or when a command refreshes; names can miss a new `[!]` |
| D15 | Stopping a session from outside it, per agent | You stop it; Fovea rechecks or warns |

## Milestones

| Milestone | Contents |
| --- | --- |
| 1 | Records and discovery for all four agents on both hosts; the Triage List and its first urgency order; terminal view, collector and herdr panel, with Detail and jump; attributes including the summary, templates, [defaults matching today's](workstream-templates.md#default-templates), statuslines, and herdr footers where feasible; filtering, grouping, slug rename and set summary; readiness with GitHub refresh; stale and quota handling; clear alert, drop and dismiss; finishing that updates records. Done under herdr, with each agent's gaps named in the view or its docs |
| 2 | herdr header early, if herdr works out; `/handoff` first, with takeover from Fovea; faster finishing that closes sessions; parking, editing and cleanup; resume and starting work |
| 3 | A tmux view of all sessions and workstreams on one host, any agent, with the herdr panel's logic and format, grown from the retired `agy-tmux` dashboard. Earlier if herdr proves inadequate |
| Later | Better prioritization, eventually ML or agentic; replies from a view, notifications, [future display features](workstream-templates.md#future-possibilities), custom readiness checks, PR history |

**Milestone 1 is large, so it starts by testing D11, D5 and D1.** A failure there changes what one list can show.

The existing `agy-tmux` dashboard needs no other work before milestone 3. Its memory and last-output values are [attributes](workstream-templates.md#attributes) here. The roadmap's [`ws-tmux`](workstream-roadmap.md#phases) is not designed here.
