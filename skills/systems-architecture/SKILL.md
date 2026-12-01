---
name: systems-architecture
description: Architecture decision discipline for systems engineers — turning goals into measurable non-functional requirements, choosing the smallest architecture that meets them, defining component boundaries and integration contracts, and recording irreversible choices as ADRs with tradeoffs and revisit triggers. Use when designing a system or service, choosing a technology, splitting a monolith, defining component boundaries or data ownership, reviewing an architecture for failure modes, or writing an ADR or a technical risk register.
---

# Systems Architecture

The job is a decision package, not a diagram: requirements → shape → boundaries → contracts → decisions on record. A design that cannot say what it costs, what it assumes, and what would make it wrong is not a design.

## When to use
- New system, service, or feature that crosses more than one component or team.
- A technology choice that is expensive to reverse (database, queue, framework, cloud service, auth model).
- A proposed split, rewrite, or migration.
- Reviewing someone else's architecture for failure modes and hidden coupling.
- Writing or challenging an ADR.

## Step 1 — Requirements become numbers
Every requirement is either a number or explicitly an assumption:

| Dimension | Question | Typical target |
| --- | --- | --- |
| Load | peak requests/sec, concurrent users, jobs/day | p95 at 10x today |
| Latency | budget per user-visible operation | p95 < 300 ms API |
| Availability | acceptable downtime and blast radius | 99.9% monthly |
| Data | volume, growth, retention, PII/compliance | GB/month, 24 months |
| Consistency | what must be strongly consistent vs eventual | per entity |
| Operability | deploy frequency, rollback window, on-call skill | deploy/day, < 5 min rollback |
| Constraints | budget, hosting, team size, existing contracts | fixed |

Unvalidated numbers are labeled `assumption` in the report. Guessing silently is how a design fails its first review.

## Step 2 — Choose the smallest shape
Ladder, in order — stop at the first rung that meets the numbers:

1. **Single deployable, single datastore** — a modular monolith. Default answer.
2. **Single deployable + one specialized store** (search, cache, object storage, queue).
3. **Two or three services split along a demonstrated boundary** (different scaling profile, ownership, or release cadence).
4. **Distributed system** — only when a boundary is proven, and only with the operational kit (tracing, idempotency, retries, DLQ) budgeted.

Prefer the boring stack: a well-understood tool with known failure modes beats a fashionable one with unknown ones.

## Step 3 — Boundaries by change, not by symmetry
Split where the change rate, data ownership, or failure isolation genuinely differs.
- One owner per data set. Shared writes to one table are a boundary smell.
- Cross-boundary calls are contracts; in-process calls are not.
- Count the failure modes a split adds: partial failure, retries, idempotency, consistency, versioning. If that list is longer than the benefit, do not split.

## Step 4 — Contracts before code
For each component: responsibility (one sentence), owned data, published interface (sync API / async event / shared store), failure behaviour, and who calls it.
- Interface shape and error taxonomy → hand to the API designer.
- Schema and data ownership → hand to the data engineer.
- Deployment topology, secrets, scaling → hand to DevOps.

## Step 5 — Decisions on record (ADR)
One page per irreversible or expensive-to-reverse decision, stored next to the code:

```
# ADR-NNN: <decision title>
Status: proposed | accepted | superseded by ADR-MMM
Context: the forces and requirements in play (link the numbers)
Options: option — what it buys — what it costs — exit cost
Decision: what we chose and why
Consequences: what becomes easy, what becomes hard, what we accept
Revisit trigger: the measurable event that reopens this
```

No ADR, no irreversible decision.

## Failure-mode review
- **Single point of failure** — every component's death has a named outcome.
- **Coupling** — what else breaks when one part changes its interface or schema?
- **Data loss** — backups exist *and* a restore has been exercised.
- **Retry storms** — retries are bounded, jittered, and idempotent.
- **Clock/order assumptions** — nothing depends on wall-clock ordering across machines.
- **Capacity cliff** — the first bottleneck is named, with its number.
- **Exit cost** — vendor or technology lock-in is stated in hours/dollars, not vibes.
- **Operability** — can this be deployed, observed, rolled back and scaled from a runbook?

## Report checklist
- [ ] Requirements table with numbers or labeled assumptions
- [ ] Context + container view (Mermaid), boundaries and owned data marked
- [ ] Decision table: decision — options — choice — tradeoff — revisit trigger
- [ ] ADR files written
- [ ] Risks with owners
- [ ] Handoff table to the builders/infra/release agents
- [ ] Open questions listed as open, not silently resolved

## Anti-patterns
- Microservices by default; "we might need to scale" as the only justification.
- Diagram with no numbers, no data ownership, no failure behaviour.
- A technology choice justified by popularity.
- Architecture decided in code review, undocumented.
- A "temporary" shared database between services.
