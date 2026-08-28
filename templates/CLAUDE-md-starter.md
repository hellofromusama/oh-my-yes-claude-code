# CLAUDE.md

This file is a starting point, not a finished document. Copy it to the root of
`<repo name>`, replace every `<angle-bracket slot>` with the real value for this
repo, delete the sections that do not apply, and add the ones your project needs.
Every line here exists to stop an agent from guessing. An agent that guesses a
build command, a port, or a module boundary burns a full review cycle before
anyone notices. Keep this file short enough that agents actually read it, and
correct enough that they can trust it — a stale CLAUDE.md is worse than none,
because agents believe it.

## What this project is

`<repo name>` is `<one sentence: what it does and who uses it>`.

The pieces that matter: `<component A — what it owns>`, `<component B — what it
owns>`, `<component C — what it owns>`.

Read `<path to architecture doc, e.g. docs/ARCHITECTURE.md>` before your first
edit. Do not infer the design from the file tree.

## Stack and package manager

- Language and runtime: `<language + version, e.g. TypeScript on Node 22>`
- Package manager: `<your package manager>` — this repo uses it exclusively.
  Never mix in another one; a stray lockfile from a different manager breaks CI
  and every other agent's worktree.
- Workspace layout: `<single package | monorepo with workspaces at ...>`
- Lockfile: `<lockfile name>` is committed. Do not regenerate it wholesale to
  resolve a conflict; rebase and re-install instead.

## Commands

Run these from the repo root unless noted.

| Purpose | Command |
| --- | --- |
| Install | `<your install command>` |
| Build | `<your build command>` |
| Test (all) | `<your test command>` |
| Test (one file) | `<your single-file test command>` |
| Typecheck | `<your typecheck command>` |
| Lint | `<your lint command>` |
| Format check | `<your format check command>` |
| Full pre-PR gate | `<the single command CI runs>` |

Everything a PR must satisfy is in the pre-PR gate. Run it before you claim
done, and paste the output — not a summary of it.

`<Note any command that needs secrets loaded, e.g. through your secrets manager,
and which suites fail or skip without them.>`

## Running the dev stack

Start: `<your dev start command>`. Stop: `<your dev stop command>`.

Services and ports: `<service — port>`, `<service — port>`.

Most dev-start scripts silently skip services that are already running. With
several worktrees active that produces a mixed stack — one service serving your
branch, another serving someone else's. Before trusting any localhost result:

1. Confirm something is listening on each port, and find the owning PID.
2. Confirm each dev process's working directory is the checkout you intend to
   test.
3. Confirm that checkout is on the branch you think it is.

If any of the three is wrong, the run is invalid. Restart cleanly and re-verify.
Re-verify after every rebase or merge — a green run before a rebase proved the
old code. `<Add the project-specific check here: your process name pattern, and
any migration-parity check if the local database needs one.>`

## Worktrees

Fresh agents work in their own `git worktree`, branched off `origin/main` — never
off another feature branch.

- A fresh worktree has no `node_modules` (or equivalent). Install at the worktree
  root before running anything.
- `<If this is a workspace monorepo: note that workspace bins may not hoist to
  the root, and give the PATH fix or the per-package command.>`
- Local config carrying ports or machine-local values is copied from the branch
  point and may be stale. Verify ports before booting.
- Do not boot a second dev stack while another worktree holds the ports.
  Coordinate, or verify statically.
- A branch checked out in a worktree cannot be deleted. Remove the worktree
  first, after checking it for uncommitted work.

## Branches and PRs

- Branch names: `<your convention, e.g. fix/<issue>-<slug>>`
- One issue, one agent, one PR, one merge. Never batch two issues into one PR
  "because they're small".
- Commits: `<your commit message convention>`
- PR body must state: what changed, what was verified and how, what was
  deliberately left out of scope, and an honest risk statement.
- Merge strategy: `<squash | merge | rebase>` into `<default branch>`.
- Builders commit and open the PR. Merging is the coordinator's job, one PR at a
  time, confirmed landed before the next starts.
- Approval is pinned to a head SHA. New pushes invalidate it.

## Verify before you trust

Agent reports are claims until they carry evidence.

- "All tests pass" needs pasted output from this worktree, not a recollection.
- "Works locally" needs a screenshot plus proof of which checkout served it.
- Read what the tests assert, not just the exit code. A run that matched zero
  files exits green.
- Check the test count. A suite that silently ran nothing is a false pass.
- Before blaming your change for a failure, run the same suite on a clean
  `<default branch>` checkout. If it fails there too, it is pre-existing — say
  so, and do not fold it into your PR.
- Format-on-commit hooks rewrite files during the commit. Re-run touched tests
  and re-read files after committing.
- Scan your own diff for leftovers: debug output, dead code, unrelated
  formatting churn.

## Out of scope

Never touch without an explicit instruction naming the file:

- `<generated files or directories>` — regenerate with `<command>` instead.
- `<lockfiles, migrations, or vendored code>`
- `<CI and release configuration>`
- `<security, auth, or billing paths>`
- Anything outside the files named in your brief. Report what you left out
  rather than expanding scope on your own judgement.

Do not commit secrets, `.env` files, or credentials of any kind.

## Where to look next

- Architecture: `<path to architecture doc>`
- Contributing and review expectations: `<path>`
- Runbooks and operational notes: `<path>`
