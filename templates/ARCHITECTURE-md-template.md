# ARCHITECTURE.md

This is a template. Copy it to `<path in your repo, e.g. docs/ARCHITECTURE.md>`,
replace every `<angle-bracket slot>`, and delete what does not apply. Write each
section by asking one question: what would an agent get wrong if it did not read
this? Facts an agent can recover in thirty seconds from the file tree do not
belong here. Decisions, boundaries, and traps do. Keep it current — agents treat
this document as ground truth and will not second-guess it.

## System summary

`<repo name>` is `<one paragraph: what the system does, who calls it, what it is
responsible for, and what it explicitly is not responsible for>`.

The single most misleading thing about this codebase is `<the assumption a
newcomer makes that is wrong>`. `<Correct it in one sentence.>`

## Component map

| Component | Path | Owns | Does not own |
| --- | --- | --- | --- |
| `<name>` | `<relative path>` | `<responsibility>` | `<the adjacent thing it is often confused with>` |
| `<name>` | `<relative path>` | `<responsibility>` | `<...>` |
| `<name>` | `<relative path>` | `<responsibility>` | `<...>` |

`<Name any component whose directory name does not match what it does — that
mismatch is where agents put code in the wrong place.>`

## Request and data flow

Trace one representative operation end to end:

1. `<entry point — route, handler, CLI command, or event consumer>`
2. `<validation and authorization layer — where it happens, and what is assumed
   already done by the time code runs downstream>`
3. `<business logic — which module, and what it may and may not call>`
4. `<persistence or outbound call>`
5. `<response, side effects, and what is emitted for observability>`

`<Note anything asynchronous: what happens in the request, what is deferred to a
job or queue, and what is therefore not guaranteed to have completed when the
caller gets a response.>`

## Where state lives

- Primary datastore: `<engine and what it holds>`. Schema changes go through
  `<migration mechanism>`.
- Cache: `<what is cached, keyed how, invalidated when>`. `<State the failure
  mode when the cache is stale — this is where "it works locally" comes from.>`
- Queues or background jobs: `<system, which work is deferred, retry and
  idempotency behaviour>`.
- In-memory or process-local state: `<what, and why it is safe or unsafe across
  multiple instances>`.
- Client-side state: `<what the client owns and how it is reconciled>`.

Data that exists in more than one of these is a correctness hazard. `<Name the
duplicated data and which copy is authoritative.>`

## External dependencies

| Dependency | Used for | In tests |
| --- | --- | --- |
| `<service>` | `<purpose>` | `<mocked at ... / real / suite is env-gated>` |
| `<service>` | `<purpose>` | `<...>` |

Env-gated suites fail or skip without live services or secrets loaded. That is
expected. Everything not env-gated must still be green — do not average gated
failures away, and do not add a new dependency on a live service to a suite that
CI runs without one.

`<Name any dependency whose mock diverges from real behaviour, and how.>`

## Module boundaries agents must not cross

- `<layer A>` must not import from `<layer B>`. `<Why: the dependency direction
  that keeps the system testable or deployable.>`
- `<shared/common module>` must not depend on any feature module.
- `<module>` is the only place that may `<talk to the datastore | issue outbound
  HTTP | read configuration | construct auth tokens>`. Route through it.
- Cross-boundary changes need `<the contract, schema, or type definition>`
  updated first, then both sides.

`<State how the boundary is enforced — a lint rule, a build graph, or nothing but
this document. If nothing enforces it, say so; agents will otherwise assume the
compiler is catching it.>`

## Invariants

These must hold after every change. Breaking one is a defect even if all tests
pass.

- `<invariant about identity, ownership, or tenancy>`
- `<invariant about ordering, uniqueness, or idempotency>`
- `<invariant about authorization — what must never be reachable unauthenticated>`
- `<invariant about backwards compatibility — which contracts have live clients>`

`<For each, name the test or check that would catch a violation. Where none
exists, say so plainly.>`

## Sharp edges

Each of these looks like a bug and is not. Do not "clean up" any of them without
an issue that says to.

- `<odd-looking code or config>` — `<why it exists, and what breaks if removed>`
- `<duplication that appears removable>` — `<why the copies must stay separate>`
- `<the workaround for an upstream limitation>` — `<the constraint behind it>`
- `<the slow or ugly path>` — `<the constraint that makes the obvious fix wrong>`

## Extending the system correctly

- New `<feature | endpoint | job>`: `<the sequence of files to touch, in order,
  and the existing example to copy>`.
- New datastore field: `<migration, model, contract, and consumers — in that
  order>`.
- New external dependency: `<where the client goes, how it is configured, and how
  it must be faked in tests>`.
- Changing existing behaviour: grep the whole test tree for the old expectation
  before pushing. One pinned assertion missed costs a full CI round.
- Anything that changes a user-facing number, a public contract, or a stored
  schema is decision-gated. Quantify the change and get an explicit go before
  building.

When the code and this document disagree, the code is what runs — but the
disagreement is a defect. File it, then fix one of them.
