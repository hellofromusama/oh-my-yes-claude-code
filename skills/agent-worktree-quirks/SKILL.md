---
name: agent-worktree-quirks
description: "The traps every fresh agent git worktree hits: missing node_modules and un-hoisted workspace bins (tsc/prettier ENOENT), env-gated test suites that fail-or-skip without secrets loaded, lint-staged reformatting files after your last edit, branches that refuse deletion because a worktree holds them, and port collisions between parallel worktrees. Read BEFORE running tests or the repo's check script in any fresh worktree checkout, when tests pass for one agent and fail for another, when \"tsc: command not found\" appears, or when a suite that always passed suddenly demands an env var."
allowed-tools: Bash, Read, Grep
---

# Agent-worktree survival notes

A `git worktree` checkout shares the repo's history but nothing else.
Each trap below has cost an agent real time at least once.
Read this before running anything in a fresh worktree.

## Setup

- A fresh worktree has **no node_modules**.
  Run your package manager's install (`bun install` / `pnpm install` / `npm install`) at the worktree root before anything else.
- In workspace monorepos (bun, pnpm, npm workspaces), workspace linking may **not hoist package bins** to the root `node_modules/.bin`.
  Symptoms: `tsc: command not found`, `prettier: not found`, or a root script that works in the main checkout failing here.
  Fix: prepend the per-package bin dirs, e.g. `PATH="$PWD/apps/*/node_modules/.bin:$PATH"` (expand the glob per package), or run scripts from inside the package that owns the tool.
- Check what the repo's typecheck/lint scripts cover **on your branch point**, not what you remember.
  A worktree cut before a CI change behaves like the old CI; one cut after behaves like the new.
  If a gate fails on files it "never used to check", diff the script and CI config against main before calling it a flake.
- Config files with machine-local or environment-local values (dev-server ports, local DB ports) are copied from the branch point and can be stale.
  A worktree carrying a stale port block silently targets another project's or agent's stack.
  Verify ports before booting anything.
- Do not boot a second dev stack while another agent's worktree holds the ports.
  Coordinate, or verify statically instead of booting.

## Tests

- Some suites are **env-gated**: they need live services or secrets (loaded via your secrets manager - doppler, direnv, .env, vault, whatever the repo uses).
  Without the env they fail or skip.
  Before blaming your change, run the same suite on a clean main checkout without the env - if it fails there too, it is pre-existing.
  Everything NOT env-gated must still be green; do not average the gated failures away.
- A test that only passes when the secrets manager wraps the run is a latent CI break.
  If your test framework clears stubbed env between tests (e.g. vitest `unstubEnvs: true`, which wipes even setup-file stubs), each test must stub the env vars it needs itself.
  Verify with the env explicitly removed: `env -u SOME_REQUIRED_VAR <test command> <file>`.
- Test runners with multiple configs (unit vs integration) can silently apply the wrong include patterns.
  A bare run against an integration path may match nothing under the unit config and report green while running zero tests.
  Check the reported test count, and pass the intended config explicitly.

## Committing

- lint-staged / format-on-commit hooks (`prettier --write`, `eslint --fix`) rewrite files during the commit.
  The file on disk after committing may differ from your last edit.
  Re-run touched tests AFTER the hook, and re-read files before further edits.
- New docs or evidence files must pass the formatter too - one unformatted README fails a `format:check` gate just as hard as code.
- Parallel worktrees minting timestamped migration files collide.
  Whoever merges later renames to a later timestamp and fixes any local migration ledger.

## Cleanup and coordination

- A branch checked out in a worktree **cannot be deleted** - git refuses with "used by worktree".
  Remove the worktree first: `git worktree remove --force <path>` (after checking `git status` there for uncommitted work, and `git worktree unlock` if locked), then delete the branch.
- Squash-merged branches need `git branch -D`, not `-d` - git cannot see the squash commit as a merge.
- Agent transcripts expire, but the work survives in the worktree.
  A fresh agent (or you) can pick up the branch directly, or `gh pr checkout <N>`.
