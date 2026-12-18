# oh-my-yes-claude-code

**Run multi-agent development like a production line: one issue, one agent, one PR, one merge.**

[![ci](https://github.com/hellofromusama/oh-my-yes-claude-code/actions/workflows/ci.yml/badge.svg)](https://github.com/hellofromusama/oh-my-yes-claude-code/actions/workflows/ci.yml)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![version](https://img.shields.io/badge/version-1.0.0-green)](CHANGELOG.md)

A set of Claude Code skills that package a working methodology for running
development through AI agents - how to break a goal into agent-sized issues,
push them through a review conveyor, keep worktrees and dev stacks honest,
make AI-backed checks fail visibly, and distil each session's lessons into
skills the next agent inherits.

## Why

When you run development through agents, the bottleneck stops being the model
and becomes the harness around it: the issues, the worktrees, the checks, the
review gates. A capable agent on a weak harness produces work you cannot trust
and have to re-verify by hand, which costs more than doing it yourself.

These skills encode the harness. Each one exists because something went wrong
without it - a green test run that proved nothing because a stale dev server
was serving another branch, a suite that only passed with secrets loaded, an
LLM check that silently passed every input after its API key went missing.
The rules are specific because the failures were.

See [`docs/philosophy.md`](docs/philosophy.md) for the reasoning.

## Install

```
/plugin marketplace add hellofromusama/oh-my-yes-claude-code
/plugin install oh-my-yes-claude-code@oh-my-yes-claude-code
```

Skills load automatically and trigger on the phrases in their descriptions -
there is nothing to configure. Restart Claude Code after installing.

## Skills

| Skill | Purpose |
| --- | --- |
| [`issue-campaign`](skills/issue-campaign/SKILL.md) | Break a goal into agent-sized issues and run them through the conveyor, with the verify-before-trust checklist |
| [`pr-conveyor`](skills/pr-conveyor/SKILL.md) | Land a queue of PRs on a protected branch without babysitting each merge |
| [`dev-stack-staleness`](skills/dev-stack-staleness/SKILL.md) | Prove which checkout your dev servers actually serve before trusting a local result |
| [`agent-worktree-quirks`](skills/agent-worktree-quirks/SKILL.md) | Neutralise the traps every fresh agent worktree hits |
| [`fail-visible-ai-checks`](skills/fail-visible-ai-checks/SKILL.md) | Make LLM-backed checks fail open for users but never silently |
| [`session-skill-distillation`](skills/session-skill-distillation/SKILL.md) | Turn a session's hard-won lessons into reusable skills, one lesson each |
| [`agent-wrapup`](skills/agent-wrapup/SKILL.md) | Finish a delegated agent properly: harvest lessons, clean up, verify, stop, close its pane |

## Super harness

How one lead agent runs several worker agents, with the person approving anything that cannot be undone: [`docs/super-harness.md`](docs/super-harness.md).

## Agent-fleet statusline

An optional extra: a statusline showing your whole agent fleet at a glance -
live subagent count, per-agent tokens and labels, cost, and rate-limit budget.

```
Opus | effort:high | $3.41 | ctx:37% | 5h:22% | spawned:4(sonnet-x3,haiku-x1) | my-repo
  ↳ sonnet✓ 812k "fix login flow" | sonnet▶ 145k "add API tests" | haiku▶ 12k "rename module"
```

<!-- Screenshot: docs/statusline.png -->

Claude Code plugins have no native statusline component, so this installs
manually:

```bash
mkdir -p ~/.claude/scripts
cp statusline/agent-statusline.sh ~/.claude/scripts/
chmod +x ~/.claude/scripts/agent-statusline.sh
```

Then point Claude Code at it in `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/scripts/agent-statusline.sh"
  }
}
```

Every field comes from real data - the statusline payload Claude Code pipes in
on stdin, plus a scan of the session's `subagents/` directory. Purely local, no
network calls. Fields are omitted when the data is not present. Full notes in
[`statusline/README.md`](statusline/README.md).

## Templates

- [`templates/CLAUDE-md-starter.md`](templates/CLAUDE-md-starter.md) - a project
  `CLAUDE.md` tuned for multi-agent conveyor development.
- [`templates/ARCHITECTURE-md-template.md`](templates/ARCHITECTURE-md-template.md) -
  the architecture document agents should read before touching a repo.

## Requirements

- Claude Code with plugin support.
- The statusline extra additionally needs `bash` and `python3` (no other
  dependencies). On Windows, run it under Git Bash and make sure `python3`
  resolves to your real Python install.
- Several skills assume `git` and the GitHub CLI (`gh`) for issue and PR work.

## Contributing

Contributions are welcome - especially new skills drawn from real incidents.
Read [`CONTRIBUTING.md`](CONTRIBUTING.md) first: it states the quality bar a
skill has to clear. Security policy is in [`SECURITY.md`](SECURITY.md).

## Not affiliated

This project is unaffiliated with oh-my-claudecode, or any similarly named
project.

## License

MIT - see [`LICENSE`](LICENSE).
