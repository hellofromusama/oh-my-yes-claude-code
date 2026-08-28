---
name: dev-stack-staleness
description: "Verify WHICH checkout the running dev servers actually serve before trusting any local e2e result or 'works on localhost' claim. Use before browser-verifying a branch, after any checkout/pull/rebase in a tree that servers run from, when an endpoint 404s that 'should exist', when a fix 'doesn't show up on localhost', or whenever frontend and backend could be serving different code. Guards against the stale-process trap where a dev-start script silently skips already-running services."
allowed-tools: Bash, Read
---

# Dev-stack staleness - prove what's actually running

A green localhost run proves nothing unless you know which code the servers were running.
Most dev-start scripts **skip services that are already running** and say nothing.
With multiple checkouts or worktrees active, that silently produces a mixed stack: the web server serving branch code while the API still runs from another checkout on another branch - or vice versa.

The dangerous outcome is the **near-false-pass**: an e2e run looks green (or an endpoint 404s and looks like a code bug) while one server is quietly serving different code than the branch under test.
Trusting that run ships untested code.

## The check

Before trusting any localhost e2e result, prove which checkout each dev process runs from:

```bash
# Adjust the pattern to your dev processes (vite, next, bun, node, etc.)
for pid in $(pgrep -f "vite|next dev|bun.*dev|node.*dev"); do
  echo "$pid $(readlink /proc/$pid/cwd)"
done
```

Every CWD must be the checkout you intend to test.
One process pointing at a different worktree means the run is invalid - restart before believing anything.

Then confirm the checkout itself is on the branch you think it is:

```bash
git -C <serving-checkout> branch --show-current
```

A primary checkout can be on a feature branch or a detached HEAD because an agent borrowed it or a worktree holds the default-branch ref.
Never assume the main checkout serves the default branch.

On macOS or where /proc is absent, use `lsof -p <pid> | grep cwd` instead of `readlink /proc/<pid>/cwd`.

## Port-binding verification

A bound port is not proof the right server is up - or that any server is up:

```bash
ss -ltn 'sport = :<port>'        # is ANYTHING listening on your API/web port?
lsof -iTCP:<port> -sTCP:LISTEN   # which PID owns it? Feed that PID to the cwd check.
```

Failure shapes this catches:

- **Stale process squatting the port**: an old server from a previous branch or checkout survived your stop script and keeps serving old code. Symptom: a fix "doesn't show up", or a new endpoint 404s that "should exist".
- **Dead process, not stale**: a port-conflict restart killed the old server and the new one never came up. Every backend call 502s through the frontend proxy while the web server looks healthy. Diagnose in seconds: nothing listening on the port, and the proxy log shows ECONNREFUSED. Fix is a clean restart, not code archaeology.
- **A sibling project squatting the port**: on machines running several projects, another project's stack may own "your" port. The cwd check exposes it immediately.

## Rules

- After any checkout, pull, or rebase in a serving tree: **restart the servers explicitly** - never rely on your dev-start script to notice.
- Re-verify AFTER a rebase or merge even if the pre-rebase run was green; the earlier result proved the old code.
- Run your dev-stop script, then `pgrep` your dev-process pattern to confirm nothing survived, before a clean boot.
- If your local database runs migrations, check migration parity too: local schema lagging the branch under test produces authorization or missing-column errors that masquerade as code bugs.
- Code identity is one axis; data/environment identity (which database, which tenant, which config) is another. Verify both before any e2e claim.
