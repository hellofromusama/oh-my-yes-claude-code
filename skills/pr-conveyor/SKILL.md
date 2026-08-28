---
name: pr-conveyor
description: Land a queue of PRs on a protected branch one at a time without babysitting each by hand - gh auto-merge plus a shepherd loop that survives branch-freshness rules. Use when merging PRs ("merge it when green", "land these one by one"), when a PR sits OPEN with auto-merge armed and nothing happens, when gh pr merge errors with "Required status check ... is expected" or "head branch is not up to date", or when running a multi-PR campaign with agents.
allowed-tools: Bash, Agent, SendMessage
---

# The PR conveyor

Merging into a protected default branch breaks naive automation in two common ways:

- **Required checks register late.** A required check (e.g. an aggregate "CI" check) may register a beat after push, so an immediate `gh pr merge` errors with `Required status check "CI" is expected`.
- **Branch-must-be-up-to-date stalls queues.** When protection requires the head branch to be current, every merge invalidates every other open PR's freshness. Auto-merge does NOT update the branch for you - it just waits forever.

## The pattern

Arm auto-merge, then shepherd. Auto-merge only fires on green, so arming early is safe:

```bash
gh pr merge <N> --squash --delete-branch --auto
while :; do
  s=$(gh pr view <N> --json state,mergeStateStatus \
      -q '.state+":"+.mergeStateStatus')
  case $s in
    MERGED*) echo MERGED; break ;;
    *BEHIND*) gh pr update-branch <N> >/dev/null 2>&1 ;;
    *DIRTY*)  echo "DIRTY - needs a human/agent rebase"; break ;;
  esac
  sleep 40
done
```

Run the loop in the background and act on its notification instead of polling by hand.

**The DIRTY arm is not optional.**
BEHIND is mechanical - `gh pr update-branch` merges the base branch in.
DIRTY is a real conflict - `update-branch` cannot fix it, and a loop without that arm spins forever.
When parallel branches touch the same files, hand the rebase back to the agent (or human) who built that branch, resolving so ALL features coexist - never picking a side silently.

## Rules that keep a long queue clean

- **Serialize merges.** One PR lands, then the next updates. Parallel *builds* are fine; parallel *merges* just multiply BEHIND churn.
- **Someone else may be merging too.** Treat an unexpected move of the base branch as normal; the shepherd absorbs it.
- **Pin review verdicts to the head SHA.** A "reviewed" or "approved" verdict is only valid for the commit it was given on. Never trust a stale rollup or an old approval after new pushes - re-check against the current head SHA.
- **Watcher exit codes lie.** `... | grep -c fail` exits 1 when there are ZERO failures - a "failed" background watcher may be reporting success. Print the state, don't trust the exit code.
- **Timestamped artifacts collide across parallel branches.** Anything minted from a timestamp (e.g. database migration filenames) can collide when two branches mint at the same minute; the later-merging branch must rename to a later timestamp and fix any local ledger that recorded the old name.
- **CI failure on a stale assertion is signal, not noise.** When a deliberate behaviour change lands, grep the whole test tree for the old expectation - one missed pinned test costs a full CI round.
- **Read the failing run's log directly**, e.g. `gh run view <id> --log 2>/dev/null | grep -E 'FAIL|AssertionError'` - `--log-failed` alone often misses the actual assertion line.
