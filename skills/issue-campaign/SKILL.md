---
name: issue-campaign
description: "Run a backlog of GitHub issues or decision records through a one-issue = one-agent = one-PR = one-merge conveyor. Use when the user says \"fix these issues one by one\", \"one PR per issue\", \"work through the backlog with agents\", \"start fixing the gaps\", or hands over a list of issues/decision records to implement. Also the checklist for verifying agent work before trusting it."
allowed-tools: Bash, Agent, SendMessage, Read, Grep
---

# The issue campaign loop

One issue in, one merged and verified PR out, strictly serialized at the merge step.
You are the coordinator.
Builders build; you brief, verify, ship, and merge.

## The loop, per item

1. **Read the source in full** (`gh issue view <N> --comments`, or the decision record) and write the builder a precise brief:
   scope, files, the recommended approach if the source states one, explicit out-of-scope lines, and any file conflicts with concurrently running agents.
2. **One builder agent, own worktree, branch off origin/main** - never off another feature branch.
   Point it at any repo-specific worktree-setup skill or docs so it does not rediscover known pitfalls.
   The builder ends at a commit, or opens the PR but never merges.
   Merging is always the coordinator's job.
3. **Independently verify before trusting** - the non-negotiable step.
   Re-run the agent's key test files yourself in its worktree and read what the tests actually assert.
   This class of check catches: tests green only under env vars the CI lacks, dead code left behind by a deletion, and an "all checks green" claim that hid pre-existing failures the builder never isolated.
4. **Ship**: review the diff in a fresh context (a code-review skill or pipeline if one exists), attach evidence, open one PR with an honest risk statement.
   Findings from review get fixed and re-reviewed, not waved through.
5. **Merge strictly one PR at a time** (a merge-shepherd skill if one exists, otherwise `gh pr merge --auto` plus watching CI), and confirm the merge landed before starting the next.
6. **Close the issue only after verifying the merge** - check the merge commit exists on the default branch, then `gh issue close <N>` with a comment linking the PR.
   Auto-close keywords are fine, but confirm they fired; a closed issue with an unmerged PR is a lie in the tracker.
7. **File what you find** - every real defect discovered mid-campaign becomes its own issue immediately (`gh issue create`) and joins the queue.
   Untracked follow-ups are lost follow-ups.

## Briefing a builder

- One issue per agent. Never batch two issues into one brief "because they're small".
- Quote the acceptance criteria from the issue; do not paraphrase them looser.
- State what is out of scope in writing. Builders must report what they deliberately left out; relay that instead of letting scope silently grow.
- Warn agents whose PRs touch the same files about each other, sequence those merges, and expect one post-merge rebase.

## Verify-before-trust checklist

Agent reports are claims, not facts.

- "All green" without pasted output gets re-verified or sent back.
- A live-app claim without a screenshot gets re-verified or sent back.
- Run the tests yourself in the agent's worktree; read the assertions, not just the exit code.
- Check the diff for leftovers: debug output, dead code, unrelated formatting churn.
- If the issue says "measure X before merge", measure it (read-only) and put the real figures in the PR body.

## Stalled or expired agents

- An agent silent past its expected runtime: message it once for status.
  No useful answer means treat its worktree as the source of truth - inspect the branch state directly.
- An expired agent with a clean committed branch: take over from the commit; verify as usual.
- An expired agent with uncommitted or half-done work: prefer restarting fresh from origin/main with a tighter brief over salvaging a mystery state.
- A resumed or replacement agent handles its own rebase when the PR goes DIRTY after a sibling merge.

## Judgement calls

- **Decision-gated items stay parked.**
  Anything that changes user-facing numbers or needs the owner's answer gets built only after an explicit go, and the PR body quantifies the change against production first.
- Serialize merges even when PRs look independent; parallel merges are how "zero broken merges" stops being true.
- A campaign is done when the queue is empty and every closed issue links a merged, verified PR - not when the agents report done.

## Example

Backlog: issues #101-#115 in `acme/widgets`.

- Brief a builder on #101 with scope + out-of-scope; it commits on `fix/101-...` in its own worktree.
- Re-run its tests, review, open PR #120, auto-merge, watch it land.
- Verify the merge commit on main, close #101 linking #120.
- A defect found while verifying becomes #116 and joins the queue.
- Repeat for #102.
