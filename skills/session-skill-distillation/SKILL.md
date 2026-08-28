---
name: session-skill-distillation
description: Distill a long working session into separate reusable skills - one skill per hard-won lesson, never one mega-file. Use when the user says "make this a skill", "capture what we learned", "distill this session", "save this so we don't relearn it", "put this in project memory", or at the end of any session that debugged something non-obvious, hit the same trap twice, or established a pattern the team should reuse. Also covers updating existing skills when reality changes and auditing for duplicates before creating new ones.
---

# session-skill-distillation

Turn the expensive lessons of a session into skills the next agent finds and follows.
The unit of value is one lesson per skill - a session that taught ten things produces up to ten skills, not one encyclopedia.

## Why forking matters

The agent that writes the skills must have seen the session.
Summaries lose exactly the detail that made the lesson expensive - the wrong turn, the misleading symptom, the fix that looked right but wasn't.
If your harness supports forking (a subagent that inherits the full conversation context), delegate distillation to a fork.
If it doesn't, distill in the main session before context is compacted away.

## The quality bar

A skill earns its place only if all of these hold:

- The lesson is non-obvious - a fresh agent with full repo access would plausibly get it wrong.
- It is not derivable from the code - code structure, git history, and existing docs don't already record it. If the repo records it, link, don't duplicate.
- It will recur - one-off trivia goes in a commit message or PR body, not a skill.

If a candidate fails the bar, drop it.
Fewer, sharper skills beat a large catalog that agents skim past.

## Procedure

1. Sweep the session start to end and list every distinct hard-won lesson.
   Look for: bugs whose symptom pointed away from the cause, environment traps that produced false passes or false failures, contracts established after an incident, rituals that exist because something burned once.
2. Apply the quality bar to each candidate. Keep the survivors.
3. Audit existing skills BEFORE writing anything new.
   Read every existing skill description; for each survivor decide: covered already (drop), partially covered (update that skill), or new (create).
   Duplicates are worse than gaps - two overlapping skills co-trigger and dilute each other.
4. Write one skill per surviving lesson.
5. Ship each skill (or the batch) through your normal review pipeline - skills are code for agents and deserve the same review.

## Writing the skill

**Description is the retrieval key.**
It must contain the phrases a user would actually say - quote them.
Derive triggers from the incident itself: if the session started with "gibberish passes as valid", that exact phrase belongs in the description of the skill that prevents it.
A skill nobody triggers is a skill that doesn't exist.

**Body carries the incident.**
State the lesson as a rule, then anchor it: what happened, what the misleading symptom was, what the real cause was.
"Two near-false-passes came from stale dev servers" convinces a future agent in a way a bare rule never will.
Keep identifiers appropriate to the audience - internal skills cite real PRs and incidents; anything published externally must be scrubbed of client specifics.

**One thing per skill.**
If the body needs two unrelated "Use when" lists, it is two skills.

## Keeping skills current

A skill is a claim about reality; reality moves.
Update triggers:

- A referenced issue or PR merges - replace "check X merged before assuming Y" with the settled fact.
- A pending prerequisite lands (a token provisioned, a workflow merged) - remove the "still needed" caveat.
- The mechanism the skill describes is refactored - re-verify every file path and command it names.

At the end of a later session that touched a skill's territory, re-read it and reconcile.
A skill that names files, flags, or issues that no longer exist costs trust in the whole catalog - fix or delete it.

## Anti-patterns

- One mega-file holding everything learned - nothing triggers, nothing is findable.
- Skills that restate what the code or docs already say.
- Descriptions written as abstract summaries instead of user trigger phrases.
- Creating a new skill without reading the existing catalog first.
- Leaving a skill stale after the world it describes changed.
