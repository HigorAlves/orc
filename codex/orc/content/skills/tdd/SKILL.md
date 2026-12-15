---
name: tdd
description: Test-driven development with the red-green-refactor loop
when_to_use: Use when building features or fixing bugs via TDD, requesting integration tests, or asking for test-first development.
license: MIT
metadata:
  source: Derived from https://github.com/mattpocock/skills (audit pin 5beb35b)
---

# Test-Driven Development

TDD is the red → green → refactor loop. This skill says what a good test is, where tests go, the anti-patterns and the rules of the loop. Orc iron rule #2: the failing test comes before the production code, every cycle.

Use the domain words of the project (`GLOSSARY.md` when it exists) in test names and interfaces. Respect the ADRs of the area that you change.

## What a good test is

A test checks behavior through a public interface, not an implementation detail. The code can change completely and the test stays the same. A good test reads like a specification ("user can checkout with valid cart") and survives a refactor.

See [references/tests.md](references/tests.md) for good/bad examples and [references/mocking.md](references/mocking.md) for mocking guidelines.

## Seams — where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside.

**Test only at agreed seams.** Before you write a test, write down the seams under test. You cannot test everything: agree the seams first, so that tests land on critical paths and complex logic.

- When scenarios exist (`orc-test-designer` output), take each seam from a scenario's given, when and then.
- Write no test at a seam that no scenario implies.
- Otherwise, confirm the seams with the user: "What does the public interface look like, and which seams do we test?"
- For each seam, write one line on what it catches and what it misses. Put the lines in your summary.

When the shape of the interface is itself in question — how deep the module is, where the seam belongs — consult `orc-codebase-design` for the module/interface/depth/seam vocabulary, plus [references/deep-modules.md](references/deep-modules.md) (small interface, deep implementation) and [references/interface-design.md](references/interface-design.md) (designing for testability).

## Anti-patterns

- **Implementation-coupled** — mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of using the interface). The tell: the test breaks when you refactor but behavior hasn't changed.
- **Tautological** — the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`, a snapshot derived by hand the same way, a constant asserted equal to itself), so it passes by construction and can never disagree with the code. Expected values must come from an independent source of truth — a known-good literal, a worked example, the spec.
- **Horizontal slicing** — writing all tests first, then all implementation. Bulk tests verify _imagined_ behavior: you test the _shape_ of things rather than user-facing behavior, the tests go insensitive to real changes, and you commit to test structure before understanding the implementation. Work in **vertical slices** instead — one test → one implementation → repeat, each test a **tracer bullet** that responds to what the last cycle taught you.

```
WRONG (horizontal):          RIGHT (vertical):
  RED:   test1..test5          RED→GREEN: test1→impl1
  GREEN: impl1..impl5          RED→GREEN: test2→impl2
                               ...
```

## Workflow

### 1. Plan

Before writing any code:

- [ ] Confirm the interface changes with the user
- [ ] Take the seams from the scenarios, or confirm them with the user
- [ ] List the behaviors to test (not implementation steps)
- [ ] Get user approval on the plan

### 2. Tracer bullet

Write ONE test that confirms ONE thing about the system. RED: it fails. GREEN: minimal code to pass. This proves the path end-to-end.

A valid red fails for the right reason: the missing behavior. Read the failure. A typo, an import error or a setup crash is not a red; correct it and run again.

### 3. Incremental loop

For each remaining behavior: write the next test → watch it fail → minimal code to pass. Rules:

- **Red before green.** Write the failing test first, then only enough code to pass it.
- **One slice at a time.** One seam, one test, one minimal implementation per cycle.
- Write no code for a future test, and no speculative feature.

### 4. Refactor

After the suite is green, look for [refactor candidates](references/refactoring.md) in the code that this slice added or changed. Change no other code. Report a problem that you see in other code; do not fix it. Run the tests after each refactor step. **Never refactor while RED.**

## Checklist per cycle

```
[ ] Test at an agreed seam (from a scenario, or confirmed)
[ ] Red failed for the missing behavior, not a typo or import
[ ] Test describes behavior, not implementation
[ ] Test uses public interface only
[ ] Test would survive internal refactor
[ ] Expected values from an independent source of truth
[ ] Code is minimal for this test
[ ] No speculative features added
```

## Rejected framings

- **"Refactoring is not part of the loop"** (upstream mattpocock/skills tdd): REJECTED. Orc keeps it as step 4: the `orc-implementer` slice loop refactors against a green suite before the per-slice commit. Do not propose removing it again.
