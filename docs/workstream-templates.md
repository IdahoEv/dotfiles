# Display templates: choosing what each screen shows

**Every attribute can go in any name, statusline or Fovea pane, in several formats, through one small template language.** The goal is to let you dial in what focuses your attention with as little searching as possible. Missing values are handled predictably, and each screen has a default.

This is the target design; none of it is built. It belongs to the [UI design](workstream-ui.md). Item and format names, and the list row layout, are starting points; the syntax and the other default templates are agreed.

## Attributes

The library is meant to grow. Whether an agent can supply an item is [declared by its adapter](#where-values-come-from).

| Group | Items |
| --- | --- |
| Work | Project or repo; ticket numbers, chain and URLs; ticket title; slug or goal; [summary](#summary); full title; branch; working directory |
| Session | [Entry kind](#entry-kind); agent; host; session type and role; session count; group |
| Progress | Workstream phase; tags; review rounds and acceptance for each reviewer (local, bot, human); review finding counts |
| PR | Name, number, URL, state, review decision, check state, merge conflicts. Only the current PR shows; a history command is later |
| Tree | Dirty, ahead, behind; changed and untracked file counts |
| Model | Model; effort; context tokens, percent and progress bar |
| Limits and cost | 5-hour and 7-day quota use; cost; memory use; running subagents; background tasks |
| Activity | [Status](#status); current action; last output text; turn count; permission or plan mode; sandbox state |
| Time | Last output clock time; time since your last prompt; time waiting on you; time idle; current turn length; workstream age and launch time |
| Attention | Needs-you flag; request; cause; effort estimate; what it holds up |
| Data quality | Age; stale, estimated, partial or unavailable |

The time signals answer different questions: when the agent last spoke, whether it has run away since your last prompt, how long it has waited on you, and whether old work is forgotten.

Cost is there to spot expensive sessions and runaway loops, to judge what a setting such as a lower autocompact threshold does, and to see when you'll need another agent.

### Summary

A one-line description of what a session or workstream is for and aims to do. The slug is three or four words; the summary may use up to a full line when that is clearer.

- A workstream's summary defaults to its ticket title when all three are true: it has exactly one ticket, the title describes the work properly, and the title is short enough.
- Otherwise Fovea asks an agent to write one of the right length. An agent also writes the summary of a session with no ticket.
- You can override it with a command, and nothing automatic overwrites your text.
- A lead shows its workstream's summary; helpers and standalone sessions have their own.
- It is separate from the full title, which also names the PR.
- Possible uses are an optional third statusline line, for anyone who finds it worth the space, and the [urgent-item header](workstream-ui.md#surfaces). The default statusline stays at two lines.

### Entry kind

Says what a line stands for. Tags often imply it, but a template can state it, in one glyph or a word. These glyphs are milestone 1 starting points; their appearance in terminal fonts and herdr is unchecked.

| Kind | `{kind}` | ASCII | `{kind.long}` |
| --- | --- | --- | --- |
| Workstream | `≋` | `~` | `workstream` |
| Session outside any workstream | `◇` | `.` | `standalone` |
| Helper inside a workstream | `↳` | `>` | `helper` |
| Worktree with no record | `○` | `o` | `worktree` |

`{kind.helper}` shows the glyph for helpers only, and is hidden otherwise.

### Status

`{status}` says what a session is doing. A workstream shows its lead's.

| Value | Source |
| --- | --- |
| `working`, `waiting`, `idle` | Live herdr status or the record's [activity](workstream-schema.md#provisional-session-objects) (**provisional**). When they disagree, [current herdr status wins](workstream-ui.md#urgency-and-status) |
| `ended` | The session record's [state](workstream-lifecycle.md#states) |
| `unknown` | Current status can't be told, including when the last report is [only history](workstream-ui.md#stale-and-remote-information). Never shown as `idle` |

How herdr's [reported states](herdr-cross-host.md#what-herdr-already-tracks) map to these values is not yet designed, and signals [differ by agent](workstream-ui.md#unresolved-dependencies) **[D2]**.

### Several sessions in one workstream

Each item has a default, and a template can override it. Cost totals every agent; model, effort and context come from the lead. Detail shows the per-session values.

### Formats

An item can have short, long and number-only forms. The set includes today's formats and the obvious others:

| Item | Examples |
| --- | --- |
| Attention | `[!]` |
| Reviews | `[L4 G1]` for names; `reviews: 4 local, 1 copilot` where there's room; `[L2✓ G1]` |
| Context | Tokens; percent; progress bar |
| PR and ticket | Number alone, or with state or title; clickable |
| Path | Full or shortened |
| Cost | `$4.10`; `.number` omits the currency |

Git sync uses common glyphs instead of a "sync" label. Glyphs combine, such as `*↑2`. Their conventions haven't been checked against each tool. Counts compare with the PR head when there is a PR, otherwise with the upstream branch, and Detail says which.

| State | Default | ASCII |
| --- | --- | --- |
| Clean and in sync | `≡` | `=` |
| Uncommitted changes | `*` | `*` |
| Ahead 2 | `↑2` | `+2` |
| Behind 1 | `↓1` | `-1` |
| Diverged | `↓1↑2` | `-1+2` |
| Unreadable | `git NA` | `git NA` |

### Uncertain values

| Case | Shown |
| --- | --- |
| Reported | `$4.10` |
| Estimated | `~$4.10` |
| A partial total that can only be too low | `≥$4.10`, and marked incomplete. Not used if the error could go either way |
| Unavailable | `NA`, in the item's own form such as `$NA`, with an option to hide it |
| Old | Its age or a stale mark |

## Where values come from

Each agent adapter declares what it supplies in each environment, including sandbox limits. When a direct source is missing it uses another source, a calculation, or an estimate, and says which; otherwise the value is unavailable. A template preview explains why a value is missing.

| Source | Supplies | Evidence and limits |
| --- | --- | --- |
| Records | Work, role, purpose, reviews, PRs, alerts, start times | [Schema](workstream-schema.md), not built |
| git | Branch and tree state | Used today |
| GitHub refresh | PR, checks, approvals | Periodic; shows its age |
| Claude Code statusline input | Folder, name, model, effort, context, PR, 5-hour and 7-day use | Used by today's statusline; cost is in its input per the [docs](https://code.claude.com/docs/en/statusline) but not shown today |
| agy statusline input | Model, context, agent state, subagents, tasks, confirmation pending, cost, quota | [Documented](https://antigravity.google/docs/cli/statusline); today's script uses part |
| Codex and OpenCode | Not surveyed value by value | **Unverified** |
| herdr | Live status and its duration, title, turn count, folder | herdr terminals only |
| Memory guard | Per-session memory | [Measures it today](memory-guard.md) |

- Model, effort, context, limits and similar values change often. They are kept as latest readings apart from the two records, shown with their age, and collected across hosts. The storage is not yet designed.
- Quota is reported for a whole account, so one session's share would be an estimate.
- Cost needs readings while a session runs; which agents allow that is unchecked.
- Comparing the effect of settings needs saved history, which is a [later feature](#future-possibilities).

## Template syntax

| Syntax | Meaning |
| --- | --- |
| `{item}` | The default format |
| `{item.format}` | A named format |
| `{item\|text}` | `text` when unavailable |
| `{item\|}` | `NA` when unavailable |
| `( … )` | A group that hides when it has nothing to show |
| `?` | The item may be dropped for space |
| `<` | The item may be shortened, keeping its beginning: `{goal<}` gives `design the workfl…` |
| `>` | The item may be shortened, keeping its end: `{path>}` gives `…/dotfiles/Is281-ui` |

Parts come in the order `{item.format<?|text}`, with flags after the name. Each arrow points to the part kept.

- **Missing values:** without `|`, each item's own default applies. An item that doesn't apply, such as a PR before one exists, hides with its label and separator, and `[!]` simply disappears. One that applies but can't be read may show that: cost shows `$NA`, which is itself useful to know.
- **Currency:** `{cost}` includes the currency, including in `$NA` (in your chosen currency), so default templates need no "cost" label.
- **Lists:** a line is a string, or a list with a `separator`. Each entry is a group, so empty entries vanish with their labels and separators. Parentheses are only needed for smaller groups inside an entry.
- **Fitting:** shorten arrow items, then drop `?` items from right to left, then cut off the end. This works only where the width is known or measurable; you can set a width for places that don't report one. Many don't, and herdr panels use proportional fonts and resize live.

## Default templates

**In milestone 1 the defaults match today's dotfiles workflow, except where this design changes it.** That includes how tickets and slugs are written in names, project color, and the context and quota color thresholds.

| Default | Lines | Used for |
| --- | --- | --- |
| Rich statusline | 2 | Claude's statusline, and the herdr footer that gives other agents one |
| Rich list title | 1 | One-line list entries that can show color and links |
| Plain title (`simple_list`) | 1, one color | Places like `claude agents`, where the title is all we can set for a session |
| List row | Columns | The herdr list pane and the tmux view. Not final |

### Rich statusline

```yaml
claude_statusline:        # also the default non-Claude herdr footer
  separator: " | "
  lines:
    - ["{attention}", "{project}", "{goal<}", "{tags?}", "{pr?}", "{git.sync?}", "{reviews.long?}"]
    - ["{model}", "effort {effort?}", "{context.bar} {context}", "{cost}",
       "5h {quota_5h}", "7d {quota_7d}", "last {last_output.clock?}", "turn {turn.duration?}"]
```

### One-line titles

```text
rich_title:
  {kind.helper}{attention}{tags} {project?} {ticket?} {goal<} {pr?} {git.sync?}

simple_list:
  {kind.helper}{attention}{tags} {ticket?} {goal<}
```

`rich_title` draws on today's first statusline line, with color and links. `simple_list` carries `[!]`, the phase and review tags, and the ticket and slug. Both mark helpers, because another tool's list may not nest them under their lead.

`simple_list` is also the lowest common denominator. It fills a row where capabilities are poor or unknown and you haven't written a template. In a richer place without your template, Fovea uses its best default for that place. To suit a limited place, write a different template for it.

### List row

The starting point is the `agy-tmux` dashboard's columns. The herdr pane and tmux view share a row design; a second variant, such as a narrow one, is possible. The layout will be designed once we know herdr pane development.

| `agy-tmux` column | Item |
| --- | --- |
| `#` | Row number, supplied by the view |
| Ticket | `{ticket}` |
| Tags | `{attention}{tags}` |
| Status | `{status}` |
| Mem | `{memory}` |
| Title | `{goal<}` |
| Last output | `{last_output.text<}` |

Project color applies to the ticket and title, and status is colored by whether it needs you, as in that dashboard. These columns don't yet include cost or time since your last prompt, which the [list should be able to answer](workstream-ui.md#the-triage-list). Seven columns may also be too many for a narrow pane.

## Where you set templates

You template each of these separately:

- plain agent titles;
- Claude's statusline, line by line;
- herdr header and footer panes;
- the [list row](#list-row) in Fovea's herdr pane and tmux view;
- other agent lists where supported, such as OpenCode tabs or the Codex agent view.

Each screen has one default, which you can override by agent or by session type (talk, governor, ticket work) in user or project [settings](workstream-config.md). These need to fit with the naming templates already planned there. Detail shows everything and has no template in the first version.

Names change only when something rewrites them, so default names leave out fast-changing values such as cost and elapsed time. Each place's refresh behavior needs checking.

### herdr header and footer

These give agents without a statusline something like one. The footer is off by default when Claude's own statusline is showing, and you can turn it on. The header is supported and empty by default; the [urgent-item header](workstream-ui.md#surfaces) is a separate milestone 2 feature.

herdr-app 0.1.18 documents per-pane header and footer mods. They are **untested**, apply to herdr-app only (not `hc attach` or the phone), and need each pane [matched to a session](workstream-ui.md#unresolved-dependencies).

## Links and color

- PR and ticket numbers are clickable where supported, otherwise plain text.
- Use all the color a place allows. Our herdr panels can use any color and SVG graphics; Claude's agent view has a fixed palette, and setting a row's color from a script is unverified.
- Templates state a meaning, such as project, warning or accepted review, and each screen renders it. Every item has a text form, so color is never the only signal.
- Today's thresholds (context at 70% and 90%, quota at 80% and 95%) change appearance only. They are separate from the [quota warning](workstream-ui.md#urgency-and-status) you set.

## Future possibilities

| Feature | Note |
| --- | --- |
| Variations by host and screen width | Agreed as possibilities, not planned |
| Numbered drop priority (`?N`) | The syntax is reserved |
| Alerts when a value leaves its usual range | Treated like operations alerting, with rising responses: color the value, play a sound, pause the session, block with a dialog |
| Saved usage history and reports comparing settings | `wf-report.sh --usage` is a starting point |
| PR history on request | Such as a `/prs` command |
