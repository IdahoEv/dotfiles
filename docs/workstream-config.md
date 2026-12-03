# Workstream configuration

**Decision:** Fovea reads one `config.yaml` per layer: defaults, user, repo, personal project, then workstream. A required check blocks `fovea merge` and names the file that required it. M1 has no setting overrides from the environment and no runtime reading of dotfiles settings.

This is the target design for `IdahoEv/Fovea`; nothing here is built, and it does not describe dotfiles' current settings. [Module layout](workstream-code-layout.md) and [prompt ownership](workstream-prompts.md) are designed separately.

## Layers

| Layer (weakest first) | Location | Code |
|---|---|---|
| Defaults | shipped with Fovea | D |
| User | `~/.config/fovea/config.yaml` | U |
| Repo | `<repo>/.fovea/config.yaml` | R |
| Personal project | `~/.config/fovea/projects/<owner>/<repo>/config.yaml` | P |
| Workstream | `settings` object in the workstream record (JSON) | W |

- The repo file is read from the current worktree, plus the base-branch rule under [Required checks](#required-checks).
- `<owner>/<repo>` comes from the `origin` remote. A repo without one has no personal project layer.
- U, R and P may hold `prompts/`, `agents/`, `commands/` and `skills/` beside `config.yaml`.
- Fovea never writes U, R or P while running.

## Merging and validation

| Case | Rule |
|---|---|
| Single value | stronger layer wins |
| Map | merged by key |
| List | replaced |
| Prompt file | same name replaces; `.append.md` extends; a setting disables |
| Appends | apply in layer order, starting at the strongest replacement's layer |
| Unknown key, wrong type, or a layer the key doesn't allow | error naming file, line and key |
| Renamed key | error: `KEY is no longer supported in vN; use OTHER_KEY` |
| Removed key | warning: `KEY was removed in vN and has no effect` |
| Missing required key | error: `KEY is missing` |

There is no version field. A key never changes meaning under the same name. Fovea keeps a list of renamed and removed keys for these messages.

**Environment:** no `FOVEA_*` variable overrides a setting in M1; the prefix is reserved. When added, it cannot override required-check keys. `XDG_CONFIG_HOME` moves the U and P root.

**Command flags:** a flag such as `--launcher` applies to one run and outranks all layers. No flag turns off a required check.

## Inspection

| Command | Shows |
|---|---|
| `fovea config explain <key>` | effective value, winning layer, file and line, and each overridden value |
| `fovea config explain --checks` | every required check, its source, and any waiver |
| `fovea config validate` | all errors and warnings in all layers |

```
$ fovea config explain reviews.audit.required
true
  from  repo  .fovea/config.yaml:12 (base branch)
  over  defaults: false
```

M1 files are edited by hand or by an agent. `config set` and a published schema file for editors come later. Agents run `config validate` after editing.

## Required checks

```yaml
reviews:
  audit:
    source: local
    reviewer: security-audit
    required: true
merge:
  conditions:
    checks: {required: true}
```

- **No check is required by default.**
- Defaults declare `reviews.local` and `reviews.github`, neither with a `reviewer`.
- A `reviews` entry with a `reviewer` covers the record's review entry with the same `source` and `reviewer`. One without covers every other record entry of its `source`, including the unnamed one.
- Two `reviews` entries with the same `source` and `reviewer`, or two for one `source` with no `reviewer`, are an error in the merged config.
- A review is `accepted` when it covers at least one record entry and all it covers are `accepted`. To use only named reviews for a source, set its review without a `reviewer` to `enabled: false`.
- `required: true` with `enabled: false` is an error. To waive a check, set `required: false`.
- `fovea merge` refuses while a required review isn't `accepted` or a required condition fails or is unknown.
- A PR is ready to merge when it is open, every enabled review is `accepted`, so is every record entry not covered by a disabled review, and every required condition passes. Only required checks block `fovea merge`.
- A check required by the base branch's repo file stays required if the worktree's copy removes or changes it. The whole `reviews.<name>` or `merge.conditions.<name>` entry comes from the base copy. A base review also replaces any worktree repo review with the same `source` and `reviewer`. P and W can still waive either kind.
- **Waiver:** at your instruction, the agent writes `required: false` into the workstream's settings. Nothing else is recorded.
- Agents need your approval of the exact change before changing a check in any layer or prompt. A repo file that weakens a user-level check produces a [warning](#weakened-check-warning).

```
fovea merge: blocked by reviews.audit
  required by  .fovea/config.yaml:12 (base branch)
  state        planned, round 0
  to waive     tell your agent: "skip the audit for this workstream"
```

**Limits**

- A push after acceptance leaves a review `accepted`, because the record stores no reviewed commit. Only the record's stage-reset and after-merge rules make it count as not done. The commit can be added later.
- Running `gh pr merge` directly, or editing settings or records, bypasses the check.
- The base-branch rule covers settings only. A branch can still edit the audit's reviewer prompt.
- **Required reviews are not a security boundary.** They guard against agents drifting or taking shortcuts. Security policy belongs in the repo's merge procedures.

### Weakened-check warning

- Before relying on a repo file that weakens a user-level check, Fovea warns you and names the file.
- The warning offers "don't show this warning again for this case". The same case means the same repo, setting, user value and repo value, so a change to either value shows it again.
- The dismissal is stored in your personal project settings, written by the agent at your instruction. A repo without a personal project layer can't store one.

```yaml
warnings:
  dismissed_checks:
    - {setting: reviews.audit.required, user: true, repo: false}
```

## Sensitive values

No file holds a secret. A setting holds a reference (environment variable name or `op://` path). References and private values such as hostnames are accepted only in U and P. The schema marks those keys. No M1 key below is marked; trackers use their own CLI login.

## Inventory

Every key may also come from D. "Later" keys are not accepted in M1; the name shown is not final.

### Workflow, checks and review

| Key | Type | Default | Layers | Example |
|---|---|---|---|---|
| `reviews.<name>.source` | `local`, `github`, `human` | `local`, `github` for the entries of those names | URPW | `local` |
| `reviews.<name>.reviewer` | string | unset | URPW | `security-audit` |
| `reviews.<name>.enabled` | bool | true | URPW | `false` |
| `reviews.<name>.required` | bool | false | URPW | `true` |
| `reviews.<name>.max_rounds` | int ≥ 1 | 5 | URPW | `2` |
| `reviews.<name>.request` | bool; false waits for bots that review unasked | true | URPW | `false` |
| `review.independent` | bool | true | URPW | `false` |
| `warnings.dismissed_checks` | list of `{setting, user, repo}` | empty | P | see [warning](#weakened-check-warning) |
| `merge.conditions.checks.required` | bool | false | URPW | `true` |
| `merge.conditions.approval.required` | bool | false | URPW | `true` |
| `merge.conditions.clean.required` | bool; no conflicts, uncommitted or unpushed work | false | URPW | `true` |
| `workflow.plan_approval` | bool | true | URPW | `false` |
| `workflow.user_merges` | bool | true | URPW | `false` |
| `workflow.design_gate` | string, criteria for a design pause | unset | URPW | `"new visuals"` |
| `workflow.attempt_limit` | int | 3 | URPW | `5` |
| `commits.pause_outside_ticket` | bool | true | URPW | `false` |
| `safety.keep_tests` | bool | true | URPW | `false` |
| `safety.protect_default_branch` | bool | true | URPW | `false` |
| `safety.honest_reporting` | bool | true | URPW | `false` |
| `attribution.ai_disclosure` | bool | true | URPW | `false` |
| `tests.fast`, `tests.full` | command string | unset | URPW | `"pytest -q"` |
| `tests.file_pattern` | regex | built-in | URP | `"_test\\.py$"` |
| `pick.max_chains` | int | 4 | URP | `2` |
| `groom.sibling_threshold` | int | 3 | URP | `5` |
| `pr.risk.high`, `pr.risk.low` | list of globs | shipped lists, minus dotfiles paths | URP | `["migrations/*"]` |

The `safety` and `workflow` booleans shape prompts. Nothing enforces them.

**Known gap:** the repo layer outranks the user layer, so a committed file can turn off a `safety.*` setting or `workflow.user_merges` that you left on or set yourself. No warning appears, because the [weakened-check warning](#weakened-check-warning) covers only checks, and these settings rank above agent instructions. An agent could then weaken tests, push to the default branch, report less honestly or merge without you. The fix is [to be investigated](#later).

### Providers, git, launch and naming

| Key | Type | Default | Layers | Example |
|---|---|---|---|---|
| `tracker.provider` | `github`, `shortcut`, `github-mcp` | detected from installed CLIs | URPW | `shortcut` |
| `tracker.shortcut.in_progress_state` | string | provider's choice | URP | `"In Dev"` |
| `forge.provider` | string | `github` | URP | `github` |
| `launch.launcher` | string | `bg` on macOS, else `none` | UPW | `agy-tmux` |
| `git.sync_method` | `merge`, `rebase` | `merge` | URPW | `rebase` |
| `git.merge_method` | `merge`, `squash`, `rebase` | repo's allowed method | URPW | `squash` |
| `git.prune_force_delete` | bool | false | UP | `true` |
| `git.land_mode` | `pr`, `local` | `pr` | P | `local` |
| `worktree.sync` | map of path to `link`, `copy`, `off`, or `{copy, exclude}` | [built-in links](#built-in-worktree-links) | URP | `{".env": link}` |
| `project.color` | one of 8 colors | unset | URP | `green` |
| `naming.base` | template | `"{key} {desc}"` | URPW | `"{key}: {desc}"` |
| `naming.<surface>.form` | form name | per surface | URPW | `kebab` |
| `naming.<surface>.template` | template | per surface | URPW | `"{key}-{desc}"` |
| `naming.key.template` | template | `"{provider}{chain}"` | URPW | `"[{chain}]"` |
| `naming.key.ticket_separator` | string | `+` | URPW | `-` |
| `naming.<surface>.key.*` | as the two above | inherit | URPW | `ticket_separator: ","` |
| `naming.chain.mode` | `all`, `first`, `last` | `all` | URPW | `first` |
| `naming.provider.<id>.brief`, `.full` | string | per provider | URP | `Is` |
| `prompts.<name>.enabled` | bool | true | URP | `false` |
| `aliases` | map of name to command | `talk: discuss`, `implement: start` | URP | `{go: start}` |

- Surfaces: `branch`, `worktree`, `session`, `pr`, `commit`.
- `launch.launcher` excludes R because it depends on the machine.

#### Built-in worktree links

- `docs/local/`
- gitignored `.env*` files at any depth
- `.claude/` if untracked, otherwise an untracked `.claude/settings.local.json`

### UI and telemetry

| Key | Type | Default | Layers | Example |
|---|---|---|---|---|
| `ui.templates.<screen>` | [template](workstream-templates.md#where-you-set-templates), with `by_agent` and `by_session_type` maps | shipped | URP | `["{ticket?}", "{goal<}"]` |
| `ui.width.<screen>` | int | measured where possible | UP | `120` |
| `ui.currency` | currency code | `USD` | UP | `EUR` |
| `ui.quota_warning.<agent>` | percent | unset | UPW | `85` |
| `ui.herdr.footer` | bool | on unless Claude's statusline shows | UP | `true` |
| `telemetry.enabled` | bool | true | URP | `false` |
| `telemetry.log_path` | path | XDG state directory | UP | `~/logs/fovea.jsonl` |

### Later

| Area | Settings |
|---|---|
| Models | model and agent per role or reviewer |
| Unattended | unattended review; today you ask in the prompt |
| Launch | background permission mode; memory guard |
| Hooks | `hooks.<command>.before` and `.after`; never from R |
| Workflow | custom steps, `/iterate` project keys and light review, reviewer retrieval budget |
| Project review | settings in `project-review.md`, which stays a prose file in M1 |
| Telemetry | classifier model and account, typing speed, retention, ticket-type mapping |
| Tooling | `config set`, environment overrides, editor schema |
| Safety (later milestone) | Investigate the [`safety.*` and `workflow.user_merges` gap](#workflow-checks-and-review), and how to protect a required reviewer's prompt from branch edits, in depth before choosing a design. First idea, not agreed: warn when a critical safety setting differs between the repo and user layers, and let a personal project override silence it |

## Migration from current settings

Fovea reads no dotfiles settings at runtime. You convert your files once. Dotfiles keeps reading its own until it is retired, so both sets exist during that time. There is no legacy fallback layer.

| Today | Target |
|---|---|
| `.start-ticket.conf` and its user, overlay and machine copies | `config.yaml` in R, U, P; machine files merge into U |
| `provider`, `openpr_provider` | `tracker.provider`, `forge.provider` |
| `shortcut_in_progress_state` | `tracker.shortcut.in_progress_state` |
| `launcher`, `START_TICKET_LAUNCHER` | `launch.launcher` |
| `sync_method`, `merge_method`, `land_mode`, `prune_force_delete` | `git.*` |
| `design_gate` | `workflow.design_gate` |
| `color`, `tools/project-colors`, `SESSION_LABEL_COLORS_FILE` | `project.color`; the other two retire |
| `review_max_rounds`, `REVIEW_UNATTENDED_MAX` | `reviews.<name>.max_rounds`; variable retires |
| `~/.config/local-review-only` | in U: `reviews.github.request: false` where bots review unasked, otherwise `reviews.github.enabled: false` |
| `~/.config/github-review-unattended` | prompt instruction; setting later |
| `label_noise`, `GT_LABEL_NOISE`, `_WORDS`, `_SLUG_WORDS`, `_MAX_CHARS` | retire if the new naming prompt replaces title shortening, including the length limit; otherwise they return as `naming.*` keys |
| `GT_LABEL_OVERRIDE`, `GT_LABEL_SLUG_OVERRIDE` | command flags |
| `base` | `naming.base` |
| `<surface>.form`, `<surface>.template` | `naming.<surface>.*`; the `row` surface becomes `session` |
| `provider.brief`, `provider.full` | `naming.provider.<id>.brief`, `.full`, once per provider |
| `provider.form` | retires; write `{provider:brief}` or `{provider:full}` in `naming.key.template` |
| `chain.mode`, `chain.sep` | `naming.chain.mode`, `naming.key.ticket_separator` |
| `commit.key_prefix` | retires; `true` becomes `naming.commit.template: "{key}: {desc}"` |
| `desc.source`, `desc.form` | retire |
| PR #262 `key.template`, `key.ticket_separator` | `naming.key.*` |
| PR #262 `<surface>.key_template`, `<surface>.ticket_separator` | `naming.<surface>.key.template`, `.ticket_separator`; `row` becomes `session` |
| PR #262 `base.key_template`, `base.ticket_separator` | no per-base target; use `naming.key.*` or per-surface keys |
| PR #262 JSON files and main-checkout fallback | not carried over |
| `.worktree-sync` | `worktree.sync` |
| `lib/pr-risk.json` | `pr.risk` |
| FAST/FULL in `CLAUDE.md`, `WF_TEST_RE` | `tests.*` |
| `WF_TELEMETRY`, `WF_TELEMETRY_LOG` | `telemetry.enabled`, `telemetry.log_path` |
| `WF_CLAUDE_PROJECTS` | Claude adapter; no M1 key |
| `PROJECT_OVERLAYS_DIR`, `GIT_TOOLS_PROJECTS_DIR` | fixed P location |
| `governor.md`, `kickoff-preamble.md`, `project-review.md` | files under `.fovea/prompts/` or P |
| `reviewer-model.sh` | later model settings |
| `START_TICKET_MCP_DIR` | `tracker.provider: github-mcp`; the directory is per-run adapter input |
| `START_TICKET_BG_MAXLEN` | launcher adapter limit |
| `MEM_GUARD_OVERRIDE` | command flag |
| `mem_*` and the other `MEM_GUARD_*` thresholds and switches | no M1 key; later launch settings |
| `bg_permission_mode`, `START_TICKET_BG_PERMISSION_MODE` | no M1 key; later launch settings. The default stays `plan` |
| `*_BIN`, `*_PROVIDER_DIR`, `*_FIXTURE`, poll and delay variables, tmux socket | internal or test hooks; not settings |
| `lib/model-pricing.json` | reference data; not a setting |

## Effects on other issues

| Issue | Effect |
|---|---|
| #280 modules | its doc now drops environment overrides and the legacy settings fallback; YAML parsing must report line numbers |
| #288 prompts | its doc now points here for precedence and the weakened-check warning; command hooks are deferred |
| #236, #238 | dotfiles work, unaffected; only the naming keys carry over |
| PR #262 | its `workstream-config.md` edit conflicts with this file; drop it when rebasing. Its supersession note doesn't apply to this design |

## Instruction precedence

Your words in the session, then Fovea settings in layer order, then agent instructions, then Fovea defaults. Each agent resolves its own user and project instructions. Agent instructions can therefore change a stop or safety rule only where no Fovea setting sets it, and loading them needs no approval. Scripts obey only Fovea settings, and prose cannot override a required check.
