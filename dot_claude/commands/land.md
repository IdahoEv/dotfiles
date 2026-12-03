# Land the PR: merge, then finalize

The normal end of a workstream. Sequences two commands and adds no logic of its own. Run
from the PR's worktree.

If the repo's `start-ticket.conf` sets `land_mode=local`, follow **Local mode** below
instead; otherwise follow the numbered steps.

1. Follow `merge.md` in full (`merge-run.sh` and its exit-code handling), except its
   exit-0 "Stop": here a merge continues to step 2.
2. **Merged** (exit 0): follow `finalize.md` in full. It removes this worktree and ends the
   session, so relay the `merge-run.sh` line first, then run it.
3. **Not merged** (any other exit): relay the stop reason as `merge.md` directs and stop.
   Do not run `/finalize`.

## Local mode

No PR exists, so skip `/merge`. The branch must be committed and reviewed.

1. Find the base branch's worktree with `git worktree list` and use `git -C <path>` for every command on it.
   Run `git -C <path> status --porcelain`; if it prints anything, report the changed paths and stop before touching the base worktree.
2. `git -C <path> pull --ff-only`, then `git -C <path> merge --no-ff <branch>`.
   On any failure or conflict, run `git -C <path> merge --abort` if a merge is in progress, report it, and stop.
3. `git -C <path> push origin <base>`, naming the remote and base branch explicitly, with the base worktree's path rather than the feature branch's. This is the one permitted push to the default branch.
4. Follow `finalize.md` in full, from the branch's own worktree.
