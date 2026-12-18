# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **`agent-wrapup`** - finish a delegated agent properly: harvest its lessons, have it
  clean up what it started, verify, stop it and close its pane.
- **`docs/super-harness.md`** - how one lead agent runs several worker harnesses.

## [1.0.0] - 2026-08-28

First public release.

### Added

- **`issue-campaign`** - run a backlog through a one-issue = one-agent = one-PR =
  one-merge conveyor, including the verify-before-trust checklist for agent work.
- **`pr-conveyor`** - land a queue of PRs on a protected branch with auto-merge
  plus a shepherd loop that survives branch-freshness rules.
- **`dev-stack-staleness`** - prove which checkout your dev servers actually serve
  before trusting any local end-to-end result.
- **`agent-worktree-quirks`** - the traps every fresh agent worktree hits, from
  missing dependencies and un-hoisted workspace bins to env-gated suites and
  branches that refuse deletion.
- **`fail-visible-ai-checks`** - the failure-visibility contract for LLM-backed
  checks: fail open for the user, never silently.
- **`session-skill-distillation`** - turn a session's hard-won lessons into
  reusable skills, one lesson per skill.
- `statusline/agent-statusline.sh` - agent-fleet statusline showing live subagent
  count, per-agent tokens and labels, cost, and rate-limit budget (manual install).
- `templates/CLAUDE-md-starter.md` and `templates/ARCHITECTURE-md-template.md` -
  starting points for the two documents agents read first.
- `docs/philosophy.md` - the reasoning behind harness engineering.
- CI workflow validating JSON manifests and skill frontmatter on every push and
  pull request.

[1.0.0]: https://github.com/hellofromusama/oh-my-yes-claude-code/releases/tag/v1.0.0
