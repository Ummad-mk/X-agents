---
name: c4-architecture
description: "C4 Model architecture diagramming (Context, Container, Component) in Mermaid with explicit trust boundaries, protocols, and data ownership."
---

# C4 Architecture Diagramming

Every architecture design ships with unambiguous, code-adjacent diagrams at the right zoom level—never a single messy box-and-arrow soup.

## The 3 levels to produce
1. **Level 1 — System Context:** Users/actors + external systems + the system being designed as one box. Show trust boundaries and business intent on arrows.
2. **Level 2 — Container (mandatory for Thor):** Deployable/runnable units (web app, API service, worker, database, queue, cache). Every container states its **runtime/tech** and **owned data**. Every arrow states **protocol + sync/async** (e.g., `HTTPS/JSON`, `AMQP event`, `SQL`).
3. **Level 3 — Component (only for complex/changed containers):** Internal modules inside a single container—hand off code structure to Iron Man (`modular-coder`).

## Mermaid rules
- Use `flowchart TB` / `flowchart LR` with `subgraph` for system/trust boundaries (`External`, `VPC / App Boundary`, `Data Tier`).
- Quote node labels containing parentheses or slashes: `api["API Server (Node/TS)"]`, `db[("Postgres DB — Orders")]`.
- Mark **one owner per datastore**; shared writes from two containers to one table must be flagged as a boundary smell.
- Separate **sync request paths** (`-->`) from **async events/jobs** (`-.->`).
