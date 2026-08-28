# Philosophy: harness engineering

The models keep getting better, and the same question keeps coming back: what is actually stopping you from shipping more software through agents?

Not the model.
A competent agent will read your codebase, write a plausible patch, and run the tests.
The failure mode is not that it cannot do the work.
It is that you cannot tell, cheaply and reliably, whether the work it just reported is real.

That gap is the harness: the issue that scopes the work, the worktree it runs in, the checks that gate it, the review that reads the diff, the merge discipline that lands it, and the skills that carry each lesson forward.
The harness is the part you build, and it is the part that decides whether agent output is trustworthy.
Harness engineering is the practice of treating that scaffolding as the product.

## The core claim

**Agent output is only as trustworthy as the harness that verifies it.**

Two setups, same task.
In the first, an excellent model works in a shared checkout, reports "all tests pass", and you merge.
In the second, an average model works in an isolated worktree against a scoped brief, and a coordinator re-runs the tests, reads the assertions, reviews the diff in fresh context, and merges one PR at a time.

The second ships less per hour and more per week, because almost nothing it ships has to be reverted.
The first produces changes whose correctness is unknown, and those accumulate into a codebase nobody trusts.
Throughput measured before verification is not throughput; it is work-in-progress with a good transcript.

Capability raises the ceiling on what an agent can attempt.
The harness sets the floor on what you can safely accept.
Most teams are floor-limited.

## Verify before trust

An agent report is a claim about the world, produced by the same process that produced the change.
It is not independent evidence.
Treating it as evidence is the most expensive mistake in agent-driven development, because it is cheap, it feels efficient, and it is wrong only sometimes.

The rule is blunt: **agent reports are claims, not facts.** In practice, a small non-negotiable checklist before anything merges.

- "All green" with no pasted output gets re-verified or sent back.
- A live-app claim with no screenshot gets re-verified or sent back.
- You run the tests yourself, in the agent's worktree, and read what they assert rather than checking the exit code.
- You read the diff for leftovers: debug output, dead code, unrelated formatting churn.
- If the issue said "measure X before merge", you measure X and put the real figure in the PR body.

None of this is distrust of the model; it is the same reason a build server exists even though developers say their code compiles.
The second-order effect matters more than the first: once verification is routine, the brief changes shape: you write acceptance criteria that can be checked, and stop writing ones that can only be asserted.

## Parallel builds, serialized merges

Agents want to run in parallel.
Merges refuse to.

Building is genuinely parallel.
Five agents in five worktrees, each branched off the default branch, each on its own issue, touching mostly disjoint files, is a real speedup and the main reason to use agents at all.
Isolation is what makes it safe: separate checkouts, separate dependencies, separate ports.

Merging is genuinely serial, and pretending otherwise is how "zero broken merges" stops being true.
When the default branch requires the head branch to be current, every merge invalidates the freshness of every other open PR, and auto-merge waits rather than updating the branch for you.
Land one, update the next, repeat.

The deeper reason is semantic.
Two PRs that pass independently can fail together: one renames what the other calls, one changes a default the other's test pins, both mint an artefact from the current timestamp and collide.
Green on a stale base proves the change was correct against a codebase that no longer exists.
Only serialized merges give each change a true base.

So the shape of the work is a wide fan-out and a narrow gate.
Parallelism belongs where state is isolated; serialization belongs where state is shared.
Almost every scaling question in an agent harness reduces to classifying which one you are looking at.

The corollary is that a verdict has a scope.
A review approval is valid for the commit it was given on and no other.
Re-check against the current head SHA rather than trusting a stale rollup, or you have serialized the merges and parallelized the lying.

## What a green signal actually proves

The failure that costs the most time and attracts the least suspicion is a check that passes without exercising the thing it claims to cover.
Four ordinary shapes, all indistinguishable from real success.

**The stale process.** Dev-start scripts commonly skip services that are already running, and say nothing.
With two checkouts active, the web server can serve your branch while the API runs from another one, and the run goes green against a stack that exists nowhere in version control.

**The mocked dependency.** Unit tests around a model-backed check pass with the provider mocked.
The mock proves the handling logic and says nothing about whether the real call is wired up, whether the key is present, or whether a provider error is being swallowed.
The tests are green precisely because the part that breaks in production was replaced.

**The env-gated suite.** A suite needing secrets fails or skips without them, and skips report as not-failed.
A pipeline lacking the environment quietly stops testing an entire subsystem while the badge stays green for months.

**The zero-match run.** A runner with multiple configs, pointed at a path the active config does not include, matches no test files and exits zero.
Nothing ran, nothing failed, and nothing shows it but the reported test count.

Generalize all four:

> A green result proves exactly one thing - that some specific process, in some specific environment, on some specific code, produced no failure.
> Each of those three is an assumption until you check it, and the green tells you nothing about the ones you did not.

So the useful question about a check is never "did it pass?"
It is "what would have made it fail?"
If you cannot name a realistic input that turns it red, it is decoration.
Read the count of tests that ran, prove which checkout each server process is serving, and confirm the suite fails when you remove the dependency it exists to exercise.

A harness that reports only pass or fail is under-built.
A harness reports what it ran.

## Fail visible, never silent

The stale-stack trap and the swallowed-provider-error bug are the same bug in different clothes.
In both, a component that could not do its job returned an answer indistinguishable from having done it.
That generalizes into a design principle for every automated check in the system, model-backed or not:

> Never let "could not run" render as "ran and passed".
> Fail open for the user where you must; fail visible to the operator always.

Three parts. Degrade rather than block, so a provider outage does not wedge a user's submission.
Record every failure in a distinct state with a timestamp and a message, so a pass-by-outage leaves a trace.
And surface that state where a human looks, visibly different from never-checked, so a misconfiguration cannot survive behind a screen that looks the same either way.

The third part is the one teams skip and the one that matters.
If failed and never-checked look identical, nobody discovers the check has been dead since a key rotated.
A blanket catch around a call you depend on is not error handling; it is a decision to stop knowing.

The same instinct applies to your own tooling.
A watcher piping into a counting grep exits non-zero when there are zero failures, so a "failed" background job may be reporting perfect success.
Print the state; never infer it from an exit code not designed to carry it.

## The harness compounds

Verification is a tax.
What makes the tax worth paying is that the harness gets better while the tax stays flat.

Every session that debugs something non-obvious produces a lesson: a symptom that pointed away from its cause, an environment trap that manufactured a false pass, a contract adopted after something broke.
Left in the transcript, it expires with the context window and the next agent pays for it again.
Written as a skill, it is retrieved by the agent that needs it, and the next run starts smarter than the last.

**One lesson per skill, never a mega-file.** A single document holding everything you learned triggers on nothing and gets skimmed past.
Ten lessons make up to ten skills; if a body needs two unrelated "use when" lists, it is two skills.

**The description is the retrieval key.** It must contain the phrases someone would actually type when they hit the problem, quoted from the incident rather than paraphrased into abstraction.
A skill nobody triggers does not exist.

**Distill while the detail is still there.** Summaries lose exactly what made the lesson expensive: the wrong turn, the misleading symptom, the fix that looked right and was not.

Then keep them honest.
A skill is a claim about reality, and reality moves.
When a referenced issue merges or the mechanism it describes gets refactored, update it or delete it.
One skill naming files that no longer exist costs trust in the whole catalogue, and a catalogue nobody trusts is a catalogue nobody reads.
Audit before you add, too: two overlapping skills co-trigger and dilute each other, and duplicates are worse than gaps.

## What this deliberately does not do

An honest methodology names its costs.

**It is slower per change.** Verification, serialized merges, and one PR per issue all add latency.
If you need a throwaway script by lunchtime, this is overhead with no return; use it where the code has to survive.

**It does not scale down.** A solo prototype with no protected branch, no CI, and no reviewers gets very little from a merge shepherd.
The harness earns its keep when a change can break something someone else depends on.

**It does not make agents autonomous.** The coordinator role is real work and does not disappear: briefs get written, diffs get read, merges get watched.
This buys reliability by keeping a human accountable at the gate, not by removing them from it.

**It does not replace tests, types, or CI.** It assumes them.
Everything here addresses the gap between "the checks passed" and "the change is correct", which only exists once you have checks worth passing.

**It cannot rescue an unscoped brief.** One issue, one agent, one PR, one merge depends on issues that are actually one issue.
Batching two problems into a brief because both look small reintroduces every ambiguity the harness exists to remove, and no downstream verification recovers it.

**It adds artefacts you must maintain.** Skills go stale, and shepherd loops need updating when protection rules change.
A harness is code, and code has upkeep.

## The short version

Build in parallel, merge in series.
Treat every agent report as a claim until you have re-run it yourself.
Ask what would have made a check fail before you believe it passed.
Make anything that could not run say so, loudly, where someone will see it.
And when a session teaches you something expensive, write it down as one small retrievable skill.

The model will keep improving on its own.
The harness only improves if you build it.
