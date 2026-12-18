---
name: agent-wrapup
description: Finish a delegated agent properly - harvest its lessons, have it clean up after itself, verify, stop it, close its pane. Use whenever a worker, builder, reviewer or babysitting agent (Claude, Codex, OpenCode) reports done, READY-FOR-REVIEW, MERGED or stops, and when an agent is told "wrap up". Also the worker-side contract for an agent asked to wrap up, and for an agent working alone finishing its own task.
---

# Agent wrap-up

A delegated agent is not finished when it says "done".
It is finished when its lessons are captured, everything it started is stopped, someone else has verified that, the agent has exited, and its pane is closed.
Do the steps in this order.
Never skip step 1 to save time: the lessons are the reason the next agent does better.

## Orchestrator: the five steps

### 1. Harvest lessons (before any cleanup)

Send the agent this, in its own pane:

```
Before you clean up: what did this task teach you that the next agent should know?
Think about the build, the tests, CI, review findings, babysitting the PR (conflicts, flaky or slow checks, guards that blocked you), and anything in the brief that was wrong or missing.
For each lesson give: the lesson in one line, the evidence (command, error text, file:line), and where it belongs (project skill or rule file path, or "global").
First grep that skill for the key phrase: report only lessons not already written there, and say if existing text is now wrong.
Do not edit files. Print them between lines LESSONS-START and LESSONS-END. If there is nothing new, print "LESSONS: none" and say why.
```

Then decide where each lesson goes:

- Project-specific (a repo's CI trap, a test helper, a registry to update): batch into that repo's skill or rule file and ship them together in one small skills PR, not one PR per lesson.
- About how the user wants work done: the memory directory (feedback type).
- Cross-project agent behaviour: the relevant global skill.
- Duplicates of what is already written down: drop, but fix the existing text if the agent was misled by it.
- When a batch of lessons goes to one agent to fold into skills, close the lessons file first (start a new file for later ones), so the fold is one commit and one CI run.

### 2. Ask the agent to clean up after itself

```
Now clean up everything you started in this task: scratch stacks or containers, dev servers, workers, watchers, monitors, browsers and Playwright runs, background shells, temp files you created outside the worktree.
List each one with its PID, port or container name, stop it, then prove it is gone (pgrep, ss -ltnp, docker ps -a). Do not touch anything you did not start.
Print CLEANUP-START, the list and proof, then CLEANUP-END.
```

### 3. Verify independently

Do not take the agent's word.
Check the PIDs, ports and containers it named, plus anything carrying its worktree path or project id:

```
pgrep -af '<worktree path>|<project id>'
ss -ltnp | grep -E ':(<its ports>)\b'
docker ps -a --format '{{.Names}}' | grep '<project id>'
git -C <worktree> status --porcelain
```

If something is still running and is clearly the agent's, stop it the same scoped way (its stack-down script, its PID).
If ownership is unclear, inspect it first and never broad-kill (`pkill`, `killall`).

### 4. Stop the agent

- Claude Code: send `/exit`, then Enter.
- Codex: send `/quit`, then Enter.
- OpenCode: Ctrl+C twice.

Confirm the pane shows a bare shell prompt.

### 5. Close the pane

Close only that agent's pane (for example `herdr pane close <pane_id>`).
Never close the orchestrator's pane, the user's pane, another session's pane, or a pane whose agent is still working.
An empty shell pane has no value: close it.

Keep the agent's report (copy it somewhere outside the worktree) before removing a merged worktree and its branch.

## Worker: when told to wrap up

1. Lessons first, in the format above, with evidence. Write down what surprised you, what cost you a retry, and what the brief got wrong.
2. Then clean up only what you started, and prove each item is gone.
3. Then stop. Do not start new work, push, or open PRs during wrap-up.

An agent working alone, with no orchestrator, runs these worker steps on itself before saying it is done.

A babysitting agent keeps fixing until the PR is merged, logs a lesson after every CI result (failure or success), and turns them into project-skill updates before wrap-up.

## Notify the orchestrator, do not only print

A worker that reaches a milestone tells its orchestrator directly.
Printing a marker in its own pane is not enough, because the orchestrator would have to poll for it.

Milestones: READY-FOR-REVIEW, READY-TO-MERGE `<pr> <head sha>` (all checks green, none pending, base merged in, mergeable for the current head), wrap-up done, and being blocked.

- Claude Code: SendMessage to the orchestrator's session name (the brief names it), with the marker, the ticket, and one line on what changed.
- A tool without SendMessage: print the marker on its own line and say in the pane that you could not notify.

Always also print the marker in the pane, so a watcher can still catch it.

## Traps

- Text sitting after the prompt character in a pane may be the user's own: never submit it.
- Reading a working agent's scrollback can fail; read the visible screen instead.

## Concurrency

Run as few agents as the work needs.
Keep to the limit the user set for the machine (a common safe limit is three at once, reviewers included).
Start the next agent only after the previous one has finished all five steps.
