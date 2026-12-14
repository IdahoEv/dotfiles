---
description: Explain a PR, ticket, or document step by step, pausing after each step
argument-hint: "[target] [--pr N] [--local] [--audience \"<text>\"] [--from <step>]"
---

# Walkthrough

Read-only explanation of a PR file by file, or a document step by step, one step per turn.
`next` advances; questions are answered in place. Not a review — no findings, no suggested
changes, no `gh` writes.

```text
/walkthrough                                   # this branch's PR
/walkthrough --pr 297                          # any PR in this repo
/walkthrough --local                           # no PR yet: origin/<default>...HEAD
/walkthrough the description text of ticket 1234
/walkthrough docs/workflow-architecture.md
/walkthrough --pr 297 --audience "Ruby dev, new to Rust and this repo" --from src/api.rs
```

## 1. Resolve the target

Exactly one of: freeform target, `--pr <N>`, `--local`. Two or more → stop and say which.
None → the current branch's PR. For the `gh api` calls below, resolve
`{owner}/{repo}` once with `gh repo view --json owner,name -q '"\(.owner.login)/\(.name)"'`.

**PR** (`--pr`, or the default): `gh pr view [<N>] --json number,title,body,baseRefName,headRefName,baseRefOid,headRefOid,url,closingIssuesReferences`.
No PR on the branch → stop and name `--pr <N>` and `--local`.

**Local** (`--local`): base = `git symbolic-ref --short refs/remotes/origin/HEAD` with
`origin/` stripped, else `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`.
Files from `git diff --name-status origin/<base>...HEAD`, diffs from
`git diff origin/<base>...HEAD -- <path>`. `origin/<base>` missing → stop. Do not fetch.

**Freeform target**, first match wins:

- A PR URL or "PR \<n\>" → PR mode.
- `ticket <n>`, `issue <n>`, `#<n>` → `gh api "repos/{owner}/{repo}/issues/<n>" --jq '{title,body,html_url}'`.
  The body only, not comments. A tracker ref with no numeric form (`sc-…`) has no read
  verb here — ask for the text.
- A path in the working tree → read it.
- A URL or other document → read it with the available read-only tools; unreadable → stop
  and name what was tried.

## 2. Build the steps

**PR and local mode — file order.** GitHub's API sorts by full path; the Files-changed UI
shows tree order. Re-sort: at every level, subdirectories alphabetically before files, each
alphabetically, so root-level files come last. Never trust API order.

```bash
gh api "repos/<owner>/<repo>/pulls/<n>/files" --paginate --slurp | python3 -I -c '
import json, sys
def key(r):
    s = r["filename"].split("/")
    return tuple((0, x.casefold(), x) for x in s[:-1]) + ((1, s[-1].casefold(), s[-1]),)
for r in sorted((r for p in json.load(sys.stdin) for r in p), key=key):
    print(json.dumps({k: r.get(k) for k in ("filename","status","additions","deletions","previous_filename","patch") if k in r}))
'
```

Local mode: apply the same key to the `--name-status` paths and pair line counts from
`git diff --numstat origin/<base>...HEAD`.

Mechanical files: lockfiles (`package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`,
`Gemfile.lock`, `poetry.lock`, `uv.lock`, `Cargo.lock`, `go.sum`), generated or vendored
output, minified bundles, formatting-only diffs. A run of two or more is one batched step.

**Document mode — chunks.** Headings define sections. One step per paragraph; a substantive
bullet list is one step per bullet (group only trivially short ones); one step per code
block or table. Never split mid-sentence; split an overlong paragraph at sentence
boundaries. A single source file is walked by its sections or functions.

## 3. Audience

`--audience` text is used verbatim. Otherwise infer once from the repo's manifests —
`package.json`/`tsconfig`, `pyproject.toml`, `go.mod`, `Gemfile`, `pom.xml`/`build.gradle`,
`Cargo.toml`, `Dockerfile`/compose, `*.tf`, migrations, `*.sql`, `.github/workflows/` — and
print one profile line ending "tell me where this is wrong". A later correction is
acknowledged once and applies for the rest of the run; don't reprint the profile.

## 4. Opening turn

Print the plan block, then step 1 of N, then stop. Do not preview other steps.

```text
PR #<n> — <title>                    # Ticket #<n> — <title> · or <path> (local file)
<url>
<base> ← <head> · N files · M steps  # N steps · sections: <names>
Audience: <verbatim | inferred>
Controls: next · skip · back · summary · stop
```

## 5. Each step

PR and local (about 150 words; longer only for a large or intricate file, or when asked;
cite `path:line`):

```text
### i/n — <path> (<added|modified|deleted|renamed>, +A/−D)
What changed — 2–4 sentences grounded in the diff; deletions and renames said as such.
Why here — how it advances the PR's goal, from the PR body/title and its closing issue; in `--local` mode from `git log origin/<base>..HEAD` messages, else omit.
Worth knowing — at most 3 bullets, only for syntax or concepts the profile flags.
```

Batched: `### i–j/n — mechanical files (k)`, list them and one sentence on why. A batch is
one step, and `n` in `i/n` counts steps: `skip` and `back` move over the whole batch.

Document:

```text
### i/n — <section> · <step label>
What it says — 2–4 sentences, quoting or citing where it helps.
How it fits — what it asks for, or its place in the document.
Worth knowing — at most 3 bullets, only for concepts the profile flags.
```

Omit `Worth knowing` when nothing there is new to the profile. End with one short reminder
to say `next`. Answer questions in place; the index does not move.

## 6. Navigation

| Word | Result |
|---|---|
| `next` | Explain the next step. Past the last: "That was step N of N — walkthrough complete." and stop. |
| `skip` | Move one step without explaining it: `Skipped i/n — <label>.` and the `next` reminder. |
| `back` | Re-explain the previous step; at step 1, say you are at the first. |
| `summary` | One screen: steps covered, then the remaining paths or headings. Index unchanged. |
| `stop` | End. Say how many steps remain and the `--from` value to resume. |

## 7. Rules

No file edits; no `gh` writes (`pr comment`, `pr review`, any `api -X POST/PATCH/PUT/DELETE`);
no tracker writes; no `git` commands that write (fetch, checkout, stash). The tree is clean
when the run ends. Use one hop of callers or imports when a changed public symbol needs
context; never preload the branch. Absent or truncated patches — GitHub omits `patch` for
large and binary files, and a +/− line count below `additions+deletions` means truncated —
come from `git show HEAD:<path>` / `git show $(git merge-base origin/<base> HEAD):<path>` in `--local` mode. In PR
mode use `git show <headRefOid>:<path>` / `git show <baseRefOid>:<path>` when
`git cat-file -e <oid>` succeeds, else
`gh api -H "Accept: application/vnd.github.raw" "repos/{owner}/{repo}/contents/<path>?ref=<oid>"`.
Numstat `-` counts mean binary; a rename path `{old => new}` is the new path. `--from` takes an exact
path in PR and local mode, or a step number, heading, or leading text in document mode; no match → stop and
list the closest candidates. After a context compaction, rebuild the step list from the same
source.

$ARGUMENTS
