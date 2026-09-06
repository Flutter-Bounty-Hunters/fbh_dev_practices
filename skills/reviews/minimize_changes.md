---
name: pr-simplifier
description: Reduce and simplify a functional PR's production and test changes while preserving its achieved behavior. Use after implementation works, not for initial feature work or ordinary code review.
---

# PR Simplifier

Use this skill after a PR is functionally complete and the user wants the final change set made smaller, clearer, and easier to review without losing what the PR accomplished.

The goal is not to redesign the feature. The goal is to make the PR look closer to the patch that would have been written if the final answer had been known from the start.

## Operating Principle

Preserve the PR's functional achievements exactly: user-visible behavior, public APIs, persistence behavior, migrations, compatibility guarantees, accessibility, error handling, observability, and regression coverage that actually protects the achievement.

Reduce everything else where it is safe to do so: exploratory code, dead branches, redundant helpers, broad abstractions, incidental formatting churn, duplicated tests, over-specified assertions, stale comments, temporary names, and config or dependency changes that are no longer needed.

## Workflow

First establish what must survive:

- Identify the PR base or comparison point from the branch, local git history, or the user's instructions.
- Inspect the diff before editing. Understand the intended behavioral achievement, including any tests, docs, migrations, generated files, or dependency changes.
- If the PR is not yet demonstrably functional, verify it enough to avoid simplifying against a broken baseline. If that is not possible, say what is uncertain before making risky reductions.

Then simplify in small, behavior-preserving passes:

- Remove changes that are now unused, unreachable, redundant, or purely remnants of abandoned attempts.
- Prefer the existing codebase's idioms over new abstractions introduced only to support the path taken during implementation.
- Inline or delete helpers whose remaining value is smaller than their indirection, but keep abstractions that clarify a real boundary or match an established local pattern.
- Collapse changes that can be expressed more directly with nearby existing functions, data structures, or test utilities.
- Revert incidental churn only when it is clearly unrelated to the PR's achievement and not user-authored work outside the PR scope.
- Keep compatibility shims, defensive handling, telemetry, docs, and tests when they encode real product requirements, even if they look larger than the happy path.

Simplify tests with the same care:

- Keep tests that prove the PR's behavior, protect regressions, or document an important edge case.
- Remove duplicated assertions, setup, mocks, fixtures, snapshots, or test-only helpers that no longer add coverage.
- Prefer tests that express observable behavior over tests that overfit to internal implementation details introduced during the messy path.
- Consolidate test cases when doing so preserves failure clarity. Do not combine tests so aggressively that a future failure becomes hard to diagnose.
- Update snapshots or generated fixtures only as a consequence of preserved behavior, not as a way to hide unrelated churn.

## Guardrails

- Do not change the PR's intended behavior in order to make the diff smaller.
- Do not use this cleanup as an excuse for broad refactors, style normalization, dependency upgrades, file moves, or architectural changes outside the PR's scope.
- Do not rewrite git history, squash commits, or discard user changes unless the user explicitly asks for history surgery.
- Do not remove a change merely because its purpose is not obvious. Trace it first; if it may be required, preserve it or call out the uncertainty.
- If generated files are involved, prefer regenerating them from the preserved source changes when the repo provides a reliable generation path.

## Verification

After simplification, run the focused tests or checks that demonstrate the preserved achievement. Broaden verification when the cleanup touched shared behavior, public contracts, migrations, generated artifacts, or cross-module test utilities.

If full verification is unavailable, run the best local subset and clearly report what remains unverified.

## Final Response

Summarize the cleanup in terms reviewers care about:

- What was removed or simplified.
- What behavior was intentionally preserved.
- What tests or checks were run.
- Any uncertainty, skipped verification, or follow-up risk.