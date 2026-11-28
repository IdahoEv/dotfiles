# Monitoring and managing sessions and workstreams

**All data and actions live in the session and workstream records and the commands over them; every screen is a view of those.** The workflow works inside one agent's own session list with no herdr or tmux. A terminal list adds one view of a host, and a herdr panel adds one view across hosts. The first milestone is finding who needs you, seeing what a session is for, and jumping to it, for all four agents under herdr.

This is the target design; none of it is built. It builds on the [concept](workstream-concept.md), [record lifecycles](workstream-lifecycle.md), [record schemas](workstream-schema.md) and [herdr findings](herdr-cross-host.md). Command names here are placeholders. The dotfiles features for finding who needs you and, in Claude Code, remembering context are the minimum to match.

Marks: **Tested** (in the herdr findings), **Seen** (observed on this host), **Help** (local `--help` or command listing, behavior not run), **Repo** (what current code or an adapter does or states), **Doc** (vendor documentation), **3P** (third party), **Unverified**, **Gap** (no known way). **[D*n*]** points to an [unresolved dependency](#unresolved-dependencies).

## Layers

| Layer | Provides | Needs herdr or tmux |
| --- | --- | --- |
| 1. Records and workstream commands | All stored state and every action, run from a shell or by asking in any agent session | No |
| 2. Native displays | Names, tags and statuslines generated from the records inside each agent's own UI, as far as it allows | No |
| 3. Cross-session views | A terminal list for one host; a herdr panel fed by a collector for several hosts. A tmux dashboard can be added later on the same commands | Panel and collector only |

A view never holds state of its own or reads another display back. The collector's last-seen copy is derived and disposable.

## Surfaces

| Surface | Entry points | Displays |
| --- | --- | --- |
| Overview | `list` in a shell or asked for in a session; the herdr panel | One row per thing to triage |
| Detail | Selecting a row; `show <id>`; "show this workstream" in a session | One session, its workstream and the other linked sessions |
| Native name and statusline | The agent's own UI | The current session only |
| Native session list | `claude agents`, `codex agents`, OpenCode tabs; agy has none known | That agent's sessions, with its own status |
| herdr app, desktop and phone | herdr's own lists | Terminals and agent status, with no workstream records of its own |

Two surfaces exist today beside these. This design doesn't change either.

| Existing surface | Shows | Source | Status here |
| --- | --- | --- | --- |
| [`agy-tmux` dashboard](agy-tmux.md) (**Repo**) | agy tmux windows as waiting, working, idle or exited; grouping, jump to window, memory | tmux pane text and activity, `.workstream.json`, optional memory command | Whether it is part of the minimum to match, and how it relates to the later tmux dashboard and the [roadmap's `ws-tmux`](workstream-roadmap.md#phases), is undecided |
| iTerm tab color (**Repo**) | An alert on one terminal tab | Agent hooks | An alert only; holds no request or context |

### Overview

Rows:

- every session record;
- a workstream that needs you and has no lead row to carry it: its lead is ended or confirmed not running (marked "no running lead"), or it has no lead record ("lead unknown");
- a listed workstream that is gone or can't be read, as below;
- under herdr, an agent that reports status but has no matching record, marked "untracked" **[D1]**.

One layer 1 derivation produces the rows, groups and marks. It runs on the viewing host, for both `list` and the panel. Each host's [read command](#unresolved-dependencies) supplies its versioned records, and the result and time of each session's running check, run on that host **[D2]** **[D5]**. The other inputs are agent-reported and herdr status, host state and the collector's last-seen copy, where available. A missing live signal gives unknown; a missing check result means it can't be checked.

A workstream needs you when it has an attention entry or is [ready to merge](workstream-schema.md#attention). Exactly one row carries that: the lead's row while its record is open and the lead isn't confirmed not running, marked "lead unknown" if it can't be checked; otherwise the workstream's own row.

An open workstream that doesn't need you may have no row. `list --workstreams`, and the same filter in the panel, shows every one in this host's [open-workstream list](workstream-schema.md#open-workstream-list), with or without sessions; other hosts' need the collector **[D5]**.

A row goes in the first group that matches. Some ended sessions' entries [don't count](workstream-schema.md#attention); Detail still shows them.

| Group | A row is here when |
| --- | --- |
| Needs you | It has an attention entry that counts, it carries a workstream that needs you, or the agent or herdr reports it blocked |
| Working | A current source says it is working |
| Idle | A current source says it is idle or finished its turn |
| Ended or unknown | Its record is ended, or no current source says what it is doing. The row says which |

- **Unknown is never shown as Idle.** A missing signal, a failed read and an unreachable host are all unknown.
- **Stale applies to a source, not a whole row:** an unreachable host, a failed or timed-out record read, or herdr status that disappears from an open record with no exit seen. With the collector's last-seen copy, that source's last values show, marked with the time last read; without it they are unknown. Other sources keep updating.
- A stale value can keep a row in Needs you, so a blocked row doesn't disappear, but never places it in Working or Idle. Current sources still place the row, including a newly read attention entry. After herdr status is lost this way, the record's `activity` counts only if updated after the loss.
- A host can say `connected` while herdr silently drops its rows, for about 43 s in a hang, and herdr's app can keep showing old ones (**Tested**). A stale mark clears when the missing value is read again; for herdr status, an ended record or finished terminal also clears it and overrides the old status. How long to keep an untracked row that disappears is not yet decided.
- A successful record or list read removes any row those sources no longer produce, such as after a dismiss or a cleared workstream entry. This doesn't cover untracked rows. A session record's row stays while the record exists.
- The read command reports what it can't read **[D5]**. A listed workstream whose record is missing, unreadable or newer has a row shown as unknown; one that is [gone](workstream-schema.md#open-workstream-list) is marked gone instead. How a gone workstream's row and list entry are cleared is not yet designed.
- Needs you sorts oldest first. Ready to merge has no `since`, so it uses the latest review `updated_at`. Effort and what it holds up are shown, not scored. Whether to compute urgency stays [open](workstream-concept.md#open).
- You can filter or group by project and host.

| Column | Source |
| --- | --- |
| Needs-you mark, request, waiting time | Attention entries `request`, `since`; herdr `status` and `status_ms` **[D2]** |
| Effort, holds up | Attention `effort`, `holds_up`. Records only |
| Tags | [Generated displays](workstream-schema.md#generated-displays) |
| Name or goal | Workstream `slug` for a lead; else session `goal`, then herdr or agent title |
| Agent, role, purpose, project | Session `tool`, `role`, `purpose`, `repo` |
| Activity | herdr status while current, else `activity` if it counts **[D2]** |
| Host, data age | Collector's host and read time; `updated_at` **[D3]** |

When herdr and a record disagree about live status, herdr wins while its status is current. An attention entry still shows until it is cleared.

### Detail

| Block | Shows |
| --- | --- |
| Session | Goal, agent, purpose, role, state and end reason, activity, attention, folder, host, transcript path, earlier session, data age |
| Workstream | Title, tickets, branch, PRs, stage and its age, each reviewer's status, round and age, attention, setting overrides, group |
| Linked sessions | Agent, role, state and activity of each; which is lead |

It works with no agent running. Record fields come from the two records, and the linked sessions from a query by `workstream_id`. PR state is the record's last copy and is labelled as such; GitHub stays authoritative. A workstream with no readable record shows as unknown, not finished.

### Native displays

The baseline is a short name carrying the [tags](workstream-schema.md#generated-displays) and slug, such as `[!][L2✓ G1][PR] workstream ui design`. A helper's name adds a helper mark, and its goal if it has one, to tell it from the lead. An unlinked session uses its goal. Whichever command changes a record regenerates the name. Where a name can't be set, the statusline carries the context; where neither works, you ask the session to `show` it.

| Agent | Setting the name | Statusline | Gap or risk |
| --- | --- | --- | --- |
| Claude Code | `--name` at launch, `/rename`; today `agent-phase.sh` rewrites it for background sessions (**Repo**) | Custom script, shows the record today (**Repo**) | The rewrite uses `state.json`, which the [docs](https://code.claude.com/docs/en/agent-view) call unstable. No other way to rename from a script is known **[D4]** |
| Codex | `thread/name/set`, used today at launch and by hand (**Repo**) | Built-in fields only (**3P**); showing record fields is **Unverified** | Names aren't updated on record changes today. herdr showed a name with `\| work` appended (**Tested**) |
| OpenCode | `--title` at launch (**Help**); rename tool inside a session (**Repo**) | **Gap** without a plugin | Renaming from outside the session is **Unverified** **[D4]** |
| agy | **Gap**: it set no title (**Tested**) | Custom script (**Repo**); gets the session title, read-only ([**Doc**](https://antigravity.google/docs/cli/statusline)) | Today's script doesn't read the record. Context depends on adding that |

## Actions

All actions are commands. A view offers an action by calling the command, and you can ask any agent session to run it. Confirmations come from the command, so they are the same everywhere.

| Action | Milestone | Offered from | Confirms or refuses |
| --- | --- | --- | --- |
| Show detail | 1 | Overview, shell, session | None |
| Jump to session | 1 | Overview, Detail, shell | See [jump](#jump) |
| Switch lead | 2 | Workstream row or Detail, shell, governor, a new session in the worktree | [Lead check and takeover](workstream-lifecycle.md#lead-check-and-takeover) |
| Dismiss session | 2 | Session row or Detail, shell, session | None; [destroys the record at once](workstream-lifecycle.md#end-and-destroy) |
| Finish workstream | 2 | Detail, shell, session | [Finish rules](workstream-lifecycle.md#workstream-record) |
| Drop workstream | 2 | Detail, shell, session | Asks [separately about each thing](workstream-lifecycle.md#workstream-record) it would close or delete |
| Edit title, slug, tickets, group, settings, purpose or goal | 2 | Detail, shell, plain words in a session | Weakening a required check needs your approval |

- An action on an untracked row is limited to jumping to its herdr terminal. On a workstream row, jump is absent.
- Jump runs on the viewing host, using the record's data. Every other action runs on the host that holds the record. From another host the collector would call it there with `hc exec`; remote writes are **Unverified** **[D5]**. Until proven, the view shows the host and the command to run.
- A remote action that times out [may have run](herdr-cross-host.md#a-real-network-cut): its result is unknown until the record is read again.
- How a view or agent with no terminal prompt answers a command's confirmation is not yet designed.
- An action that changes a record is refused until that record can be read. Show detail and jump use last-read values where there are any, marked stale.
- Native session lists keep their own attach and remove actions. Adding our columns, panels or row actions to `claude agents` isn't [documented](https://code.claude.com/docs/en/agent-view), and none is known for the others. Their remove actions follow the [lifecycle rules](workstream-lifecycle.md#end-and-destroy), which detect only some of them.

**Later, not ruled out:** replying from a row and push notifications. Attention entries already keep the request and its start time, and a collector can see a row enter Needs you. Neither is designed here.

## Flows

### Find a session that needs you

1. You notice an alert, such as a tab color, or open the overview.
2. The Needs you group shows the oldest wait first, with the request, effort and what it holds up.
3. You jump. For a workstream with no running lead, you open Detail and start or switch a lead.
4. You answer in the session. A reply clears the [session's entry](workstream-schema.md#attention); detecting replies is **Unverified**.

With only one agent's own list, its needs-input state and the `!` in the session name lead you there. That list doesn't show other agents or other hosts, or a workstream with no session. Run `list` in a shell for this host.

### Inspect context

1. Read the name and statusline, if the agent has them.
2. Open Detail from a row, run `show <id>`, or ask the session to show its session or workstream.
3. Follow the ticket and PR links. For earlier discussion, open the transcript path.

### Switch the lead agent

1. Start from a workstream row or Detail, `takeover <workstream> --to <agent>` in a shell, a request to a governor, or a new session you start in the worktree. The last launches nothing: the new session runs the [lead check](workstream-lifecycle.md#lead-check-and-takeover). It takes the role from a lead that is ended or confirmed not running, asks if there is no lead record or it can't tell, and leaves a running lead unless you ask to replace it. If it takes the role it gets the old transcript path; otherwise it stays a helper. Steps 2–6 cover the other entry points.
2. Pick the agent. The view shows the old lead's agent, state and whether there is a transcript path.
3. If the old lead is running or can't be checked, confirm that you want to replace it. An unattended caller does not replace it.
4. The command runs [takeover](workstream-lifecycle.md#agent-handoff), which works when the old agent can't respond, and launches the new lead with the record, ticket, code and old transcript.
5. The view jumps to the new session, or shows how to reach it. It is absent from records until its first hook.
6. If the launch fails, the command says so. The old record is `ended` but still holds the lead, so you can retry.

Switching on another host is **provisional** **[D5]**.

### Jump

A jump uses the first of these that applies:

1. the herdr terminal in the session record, when it matches a live terminal **[D1]**;
2. `claude attach`, for a session on this host known to be a Claude Code background session **[D9]**. The other agents' [resume commands](#by-agent) aren't known to be safe on a running session, so they appear only in step 3;
3. otherwise, the fallback: show the host, folder, agent and session ID, plus the resume command where one is known.

For a session that is running or can't be checked, the fallback warns that resuming may open a second copy of it. A view never runs that command itself.

## Parity

**Common baseline**, for every agent with no herdr: a record per session **[D6]**; `list` and `show` for this host **[D5]**; needs-you entries that the agent writes itself before asking **[D7]**; some way to see context (name, statusline or asking); and the jump fallback. Hooks and herdr add what an agent can't report itself, such as permission prompts.

### By agent

| Capability | Claude Code | Codex | OpenCode | agy |
| --- | --- | --- | --- | --- |
| Needs-you in the native UI | Agent view "Needs input" ([**Doc**](https://code.claude.com/docs/en/agent-view)); `claude agents --json` fields (**Seen**) | `codex agents`; what it marks is **Unverified** | **Unverified** | No cross-session list known. The statusline gets a pending-confirmation flag (**Doc**) |
| Needs-you through herdr (**Tested**) | Permission and question, with the question text | Permission without its text; question **Unverified**; silent during startup dialogs | Permission and question (question seen on Linux; Mac not reported), generic text. One terminal reported another's question | Permission with the command, and question |
| Activity through herdr (**Tested**) | Working, done | Working, done, idle | Working, idle; no done | Working, done, idle |
| Context in the native UI | Name and statusline | Name | Name | Statusline, once it reads the record |
| herdr title (**Tested**) | Session title | Title | Title | None |
| Native attach or resume | `claude attach <id>` for background sessions (**Help**); an interactive terminal can't be focused (**Gap**) | `codex resume <id>` (**Repo**, adapter); with the TUI already open **Unverified** | `opencode --session <id>` or a tab (**Help**); tabs are per client (**Repo**) | `agy --conversation <id>` (**Help**); on a running session **Unverified** |
| Launch as new lead | `claude --bg` (**Repo**) | `codex-workflow.sh launch`, starts in plan mode; reuses a worktree's recorded thread without sending the kickoff, which a takeover must not (**Repo**) | `opencode run` (**Repo**) | `agy --prompt-interactive`, in tmux today (**Repo**) |
| Session record hooks **[D6]** | Signals mostly seen | Documented, local config only | None here | None configured |

The launch row shows how each agent is started today. Declaring link and role through that launch, and finding the old transcript, are [**Unverified**](workstream-lifecycle.md#triggers-by-agent). Without a transcript, handoff proceeds from the record, ticket and code.

### By environment

| Environment | Find who needs you | Context | Jump | Switch lead | Fallback |
| --- | --- | --- | --- | --- | --- |
| One agent's own UI | Its list, plus `!` in names | Name, statusline, asking | Its own attach | Command asked in a session | `list` and `show` in a shell |
| This host, no herdr | Terminal list **[D5]** | `show` | `claude attach` for Claude background sessions **[D9]** | Command | Jump fallback |
| This host under herdr | Overview with live herdr status | Detail; panel | herdr terminal: `hc attach` or the app's `agent.focus` (**Help**) **[D1]** | Command; launching into an `hc` terminal is **Unverified** | `claude attach` where it applies **[D9]**, else jump fallback |
| Another host through herdr | Overview via collector **[D5]**; hosts without our read command are unknown | Detail from that host's records | `hc attach machine/terminal` (**Help**) **[D1]** | **Provisional** | Stale rows; host, folder and command |
| Sessions not reporting through an `hc` terminal, any host | Records only; herdr reported nothing for the `claude agents` view, or for Claude in tmux even inside `hc` (**Tested**) | Detail | `claude attach` for Claude background sessions on this host **[D9]** | As above | Jump fallback |
| Phone | herdr app, by status | The name or title it shows **[D8]** | Opens the real terminal | Type the request to an agent | See below |

### Phone

The requirement is status, the live terminal, and enough in the name to tell sessions apart. You manage workstreams by asking an agent. Full workstream detail on the phone is not required.

- The [herdr phone app](https://herdr.dev/mobile/) (**Doc**, not tested) lists agents on connected machines by status and opens their terminals. Its page mentions no labels, add-on panels or push, so don't count on our panel or labels there.
- Don't expect sessions run outside `hc` terminals: herdr reported nothing for `claude agents` (**Tested**, not on the phone), and the app's page excludes the older herdr terminal UI.
- For Claude Code only, [Remote Control](https://code.claude.com/docs/en/remote-control) (**Doc**) offers a named session list and push notifications. agy has a remote-control mode (**Help**); its phone use, and any Codex or OpenCode equivalent, are **Unverified**.

Cloud sessions and moving a workstream between hosts are out of scope.

## Data sources

| Source | Gives | Used by | Limit |
| --- | --- | --- | --- |
| Session records | Identity, role, purpose, link, state, activity, attention, transcript | Every view | Not built **[D6]**; activity and attention provisional **[D2]** |
| Workstream records and open list | Work context, reviews, PRs, failures | Overview, Detail, names, statusline | List location tentative; its age is unknown **[D3]** |
| herdr terminal list and events | Live status, title, host state | Overview, jump | Only `hc` terminals; clears on exit; unreachable rows vanish (**Tested**) |
| Collector | Records, running-check results and herdr rows from each host, read times, last-seen copy | Overview and Detail in the herdr panel | Not built **[D5]** |
| Agent's own list or status | Live state for one agent | Native lists; running check | Differs per agent; only `claude agents --json` was seen here |
| GitHub | PR truth | Sync, merge | Views show the record's copy and make no call to render |

The terminal list reads this host's records and works without herdr. Where herdr runs locally, it may add live status. The collector must put its own deadline on every call, treat a failed or timed-out read as unknown, and treat a newer record version as unknown; the [herdr findings](herdr-cross-host.md#what-the-collector-and-records-need) give the evidence.

## Unresolved dependencies

| ID | Depends on | Until resolved |
| --- | --- | --- |
| D1 | Matching a record to its herdr terminal. Only Claude's start hook was shown to get the address; Codex's shell on the Mac had none (**Tested**) | One session can show as an untracked herdr row and a record row; jump uses the fallback order |
| D2 | Activity and attention signals and the running check, per agent | Rows show unknown; self-written attention still works |
| D3 | Data age: workstream records have no general update time, list entries none | Show the stage and review times, and the collector's read time |
| D4 | Renaming a session from a script, by agent | Names can lag the record; statusline or `show` is current |
| D5 | The host read command that returns records and running-check results (none is defined), which `list` also needs; the collector; remote writes through `hc exec` | No view has record rows without the read command. Without the collector, cross-host views show live herdr data only. Without remote writes, manage on the owning host |
| D6 | Session record hooks, and writing records from agent sandboxes | A session without a record appears only in herdr or its native list |
| D7 | Whether each agent reliably writes its own attention entry, including from a sandbox | Rely on herdr or the native list for that agent |
| D8 | What name or title the phone app shows for each agent | Phone context is unconfirmed; agy has no title to show |
| D9 | Telling a Claude Code background session from an interactive one outside the session. No record field holds it; whether `claude agents --json` shows it is **Unverified** | Jump skips `claude attach` and uses the fallback |

## Milestones

| Milestone | Contents |
| --- | --- |
| 1 | Records and hooks needed for all four agents; terminal list, collector and herdr panel with Needs you, Detail and jump, locally and across hosts; native names and statuslines where supported. Done under herdr; a gap an agent can't close is named in the view or its docs |
| 2 | Switch lead, dismiss, finish, drop, edit. Existing finish and cleanup commands keep working meanwhile; how they treat session records and open-list entries is not yet designed |
| Later | Reply from a row, notifications, tmux dashboard |

Milestone 1 should start by testing D1, D6 and D8, because a failure there changes what the panel and phone can show.
