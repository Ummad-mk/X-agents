---
name: apple-design
description: "Apple HIG interface design and fluid spring/gesture motion translated for the web, including depth, type, and reduced-motion."
---

# Apple Design — Fluid Motion & HIG Craft

Apple-inspired physical motion, optical typography, translucent depth, and gesture-driven UI translated for the web.

## Quick Rules
- Use critically damped springs by default; reserve bounce strictly for momentum/playful gestures.
- Make every transition interruptible, respond on pointer-down, and animate transform/opacity only.
- Always honor `prefers-reduced-motion` and verify optical alignment + touch targets (`>=44px`).

## Full Reference
Read [references/guide.md](references/guide.md) (targeted sections only) for detailed commands, examples, and edge cases.
