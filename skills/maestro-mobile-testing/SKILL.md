---
name: maestro-mobile-testing
description: "Maestro mobile E2E testing: YAML flows, testID selectors, auth-state handling, GraalJS scripting, and CI integration for mobile apps."
license: MIT
---

# Maestro Mobile E2E Testing

Write deterministic mobile E2E flows across React Native/Expo, Flutter, iOS, and Android using declarative YAML and `testID` selectors.

## Quick Rules
- Use explicit `testID` / semantics selectors over fragile text matching.
- Handle auth/onboarding state deterministically with `runFlow` / `when` pre-flight checks.
- Test offline/kill/restore and optimistic UI states; run `maestro test <flow.yaml>` on target simulator/device.

## Full Reference
Read [references/guide.md](references/guide.md) (targeted sections only) for YAML patterns, GraalJS scripting, mock servers, and CI setup.
