---
name: game-development
description: "Cross-engine game architecture, game loops, ECS, frame budgets, and workflows for Godot, Unity, Unreal, and Web."
---

# Game Development — Frame Budgets & Architecture

Cross-engine game engineering (Godot, Unity, Unreal, Web) built for deterministic simulation and stable frame budgets.

## Quick Rules
- Separate deterministic simulation from rendering; avoid per-frame allocations (use object pools).
- Keep balance data-driven (JSON/ScriptableObjects/resources) and version save files with forward migrations.
- Profile frame time on target mid-range hardware; treat store submissions as proposals.

## Full Reference
Read [references/guide.md](references/guide.md) (targeted sections only) for detailed commands, examples, and edge cases.
