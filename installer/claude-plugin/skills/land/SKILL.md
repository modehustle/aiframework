---
name: land
description: "When the human wants a branch merged, all open branches merged, or a pull request prepared: show what is open, bring the branch up to date, resolve conflicts by meaning, land one branch at a time behind the project's check, and take to the human only what the two sides truly disagree on"
metadata:
  tier: capable
  version: 0.10.0
  source: fraim
---
# /land — Bring Branches Together

Branches come from anywhere: a terminal, Orca, your harness's worktrees, a cloud session.
You do not care who made one — git is the register. The human asks in words: «merge this»,
«merge everything that is open», «make a pull request». The mechanics are the CLI's; yours
are the two things no tool can do — understanding what both sides meant, and noticing when
they contradict each other.

> The human decides **which** branches land and what wins a real contradiction. You decide
> everything else. Never force-push, never rebase a shared branch, never delete a branch you
> were not asked to delete, never send anything to the host without the human's word.

## Step 1 — See what is there

`fraim branches` — every branch with work the trunk does not have: how many commits, how far
behind, whether its checkout holds unsaved work, what would conflict.

- **The human named a branch, or stands in one and says «merge it»** → that branch. Go on.
- **«Merge all of them»** → show the list first, a line each in the human's language: what the
  branch is about and what is unfinished about it. An open branch is not always a ready one.
  Go on with the ones the human confirms.

Unsaved work in a branch's checkout belongs to whoever is working there. If it is your own,
save it (`fraim commit`). If not, say so and leave that branch out.

## Step 2 — Bring the branch up to date

In the checkout of the branch: `fraim sync`. It merges the trunk, and the branch's own copy on
the host, into the branch. Decisions and lessons merge entry by entry on their own.

A branch that `fraim branches` shows without conflicts can go straight to Step 4.

## Step 3 — Resolve by meaning

When `fraim sync` stops, it names the files. The conflict is between two intentions, not two
pieces of text — read why each side made its change (`git log`, its decisions) before you edit.

- **Compatible** — two rows added to one table of the map, two imports, two independent
  branches of a condition: keep both. Do not ask.
- **The same thing said twice** — keep one, the more complete.
- **They exclude each other** — sqlite here, Postgres there: stop and ask the human. One
  question, in plain words: what each side chose, what follows from each, what you recommend.
- **A map section rewritten on both sides** — write it anew from the code as it is after the
  merge: `fraim arch "<section>"` once the markers are gone.

Then `fraim commit merge "<trunk> into <branch>" <the resolved files>`. It refuses while a
marker is left. Too tangled to finish → `git merge --abort` puts the branch back; say so.

## Step 4 — Compare what was decided

`fraim sync` and `fraim land` print the decisions of both sides when both made some. They merge
cleanly even when they contradict each other, so read them in full (`fraim find`). A
contradiction goes to the human; the answer is recorded with
`fraim decide "…" --supersedes "<the one that fell>"`.

The watchman saying that merges brought decisions nobody compared means a merge was made outside
fraim. `fraim review` lists them; do the same, then `fraim review --done`.

## Step 5 — Land

- **Into the trunk:** `fraim land BRANCH…`, from any checkout. Each branch is merged aside, the
  project's check (`build_check`) runs on the result, and only then the trunk moves. A branch
  that conflicts or fails the check is left as it was and the next one goes on: take it back to
  Step 2, or fix what the check found on the branch.
- **As a pull request** — the human asked for one, or the host does not accept direct pushes to
  the trunk: `fraim land --pr` on the branch. It makes sure the branch already holds the trunk,
  because the host merges without our tools. Then, on the human's word, `fraim publish` and open
  the request. If the trunk moves before it is merged, sync and publish again.

No check configured → the output says the result was not checked. Tell the human, and run what
the project has by hand.

## Step 6 — Report

In the human's language, short: what landed, what was left and why, what you resolved yourself
where it matters, what you need from them. Nothing was sent to the host unless they asked. Taking
a merge back is one command, `fraim undo <merge>` — you run it.

A branch that was landed, undone and is wanted again needs `fraim sync` on it first: git
remembers the old merge and would silently leave its work out. The verbs notice this and say so.

If the `fraim` CLI is not there, do the same with plain git: merge the trunk into the branch,
resolve, run the project's tests, then merge the branch into the trunk with `--no-ff`.
