# Contributing

Thanks for wanting to improve oh-my-yes-claude-code. The most valuable contribution is a
skill that captures a lesson you actually paid for: a trap that cost you a session, a
misleading symptom, a ritual that exists because something burned once. Fixes to existing
skills, corrections to stale file paths or commands, and documentation clarifications are
equally welcome.

## Propose before you write

Open an issue first. Describe the lesson in one sentence and the incident it came from:
what you expected, what actually happened, and what the real cause turned out to be. That
conversation usually decides whether the lesson is a new skill, an update to an existing
one, or something better left in a commit message. Writing the SKILL.md first often wastes
the effort.

## The quality bar for a skill

A skill earns its place only if all of these hold:

- **Non-obvious.** A competent fresh agent with full repo access would plausibly get it
  wrong. If the right move is the first thing anyone would try, there is no skill here.
- **Not derivable.** The code structure, git history, and existing docs do not already
  record it. If the repo records it, link to the repo; don't duplicate it.
- **Recurring.** One-off trivia belongs in a commit message or a PR body. A skill is for
  something the next agent will hit again.
- **One lesson per skill.** A session that taught five things produces up to five skills,
  never one encyclopedia. Mega-files don't trigger and don't get read.
- **The description carries real trigger phrases.** The `description` frontmatter is the
  retrieval key - it is how the skill gets found at all. It must contain the literal
  phrases a user would type, quoted from the incident. If the session started with
  "gibberish passes as valid", that exact phrase belongs in the description.

Before writing anything new, read the descriptions of every skill already in `skills/`.
Duplicates are worse than gaps: two overlapping skills co-trigger and dilute each other.

## Anatomy of a SKILL.md

Each skill lives at `skills/<name>/SKILL.md`:

```
---
name: your-skill-name
description: What it does, then the trigger phrases a user would actually say. Use when the user says "...", "...", or "...".
allowed-tools: Bash, Read, Grep   # optional
---

# your-skill-name

The rule, stated plainly.

Then the incident that produced it: what happened, what the misleading symptom was,
what the real cause was, and what to do instead.
```

`name` must match the directory name. Keep the body tight - the rule, the anchor, and
the anti-patterns. Nothing published here may contain client, employer, or customer
specifics; scrub identifiers before you open the PR.

## Anti-patterns that get a PR rejected

- Restating what the code, the CLI help, or the existing docs already say.
- A description written as an abstract summary with no trigger phrases in it.
- Two unrelated "use when" lists in one skill - that is two skills.
- A new skill that duplicates an existing one instead of updating it.
- A skill that names files, flags, or issues that no longer exist.

## Before opening a PR

Run the same checks CI runs:

```sh
# 1. Both JSON manifests must parse
node -e "JSON.parse(require('fs').readFileSync('.claude-plugin/plugin.json','utf8'))"
node -e "JSON.parse(require('fs').readFileSync('.claude-plugin/marketplace.json','utf8'))"

# 2. Every skills/*/SKILL.md must open with '---' frontmatter containing name: and description:
head -n 5 skills/*/SKILL.md

# 3. Plugin-level validation
claude plugin validate .
```

CI validates exactly the first two: that both manifests parse as JSON, and that every
`skills/*/SKILL.md` starts with a frontmatter block containing both a `name:` and a
`description:` line. It does not judge content - the quality bar above is enforced in
review.

## PR conventions

- One skill per PR. Never batch two unrelated skills "because they're small".
- Conventional-commit style titles: `feat(skills): <name>`, `fix(skills): <name>`,
  `docs: <what>`.
- Describe the incident in the PR body, and link the proposal issue.
- Maintainers squash-merge, so the PR title becomes the commit message. Make it accurate.

## License

By contributing, you agree that your contributions are licensed under the MIT License
that covers this repository.
