---
title: Windows Vitest Paths - Plan
type: fix
date: 2026-12-19
topic: windows-vitest-paths
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan
execution: code
---

# Windows Vitest Paths - Plan

## Goal Capsule

- **Objective:** A Windows sandbox's test paths and filter ids match the project-relative ids and forward-slash module ids Vitest uses, so dry-run coverage attribution and kill-first ordering agree with the runner.
- **Means:** Normalize the Windows project-root prefix and module-id separators, strip a project root only at a path boundary, and expose each filter path through generated properties that include sibling-prefix and trailing-separator root shapes.
- **Product authority:** The PR #495 requirement: a covered mutant must not be reported as `NoCoverage` or lose its killer ordering because the runner and Vitest spell the same path differently.
- **Execution profile:** One PR against `main`; local verification is the Vitest runner's property and ordering integration tests, package typecheck, lint and format, plus the PR's CI suite. No mutation run locally.
- **Open blockers:** none.

## Product Contract

### Summary

For a Windows sandbox, a test file can be reported by Vitest with forward slashes or a different drive-letter case than the sandbox root. The runner normalizes the comparison prefix and makes the resulting test id project-relative. Test-id and file filters, and the prior-killer priority converted from recorded ids, use forward-slash module ids; explicit file filters keep precedence over prior-killer priority.

### Requirements

- R1. `stripProjectRoot` removes the project root only when the file is the root itself or continues at a path separator; a sibling path that merely shares the string prefix stays intact.
- R2. Windows roots compare with separators normalized and drive-letter case folded without changing the prefix length. POSIX roots keep literal prefix behavior.
- R3. `testModuleIds` and explicit `testFiles` filters produce forward-slash module ids for the supplied path service, and `runFilterPlan` retains explicit filter files ahead of prior-killer priority.
- R4. Generated property tests cover Windows and POSIX root spellings, trailing root separators, sibling-prefix paths, test-file filters, test-id filters and prior-killer ids, and reject results containing zero or multiple entries.
- R5. The solved problem is recorded as a solution learning in an allowed `docs/solutions/` category.

### Acceptance Examples

- AE1. A Windows file under a sibling directory that shares the sandbox prefix is not shortened.
- AE2. A Windows test id filter and a file filter both produce the forward-slash module id Vitest expects.
- AE3. A prior-killer id produces the same forward-slash module id as the main filter path, while explicit filter files keep empty priority.
- AE4. A POSIX root and a Windows root with a trailing separator both yield the project-relative test id.

## Planning Contract

### Key Decisions

- **Bound the prefix strip at a separator.** Prefix comparison alone cannot distinguish a directory from a sibling with the same leading characters; the boundary check is part of the path contract.
- **Plan priorities with the filters.** Keeping prior-killer conversion in the filter plan makes the branch reachable from the same pure entry point as the other module-id paths.
- **Generate the path shapes.** The property domains include drive-letter case, separators, nested directories, trailing root separators and sibling prefixes; each result assertion checks singleton cardinality.

## Implementation Units

- **U1 — Bound project-root stripping.** Update `stripProjectRoot` and its prefix helpers so the root slice requires a path boundary while preserving POSIX matching.
- **U2 — Share module-id planning.** Centralize test-file priority conversion with `testModuleIds` and carry it through `runFilterPlan`.
- **U3 — Generate and verify path properties.** Replace fixed path tables with schema-generated Windows and POSIX properties, including sibling-prefix and trailing-separator cases, and assert singleton results.
- **U4 — Record the learning.** Add the solution record under the allowed runtime-errors category with frontmatter and citations validated.

## Verification Contract

- Targeted property files pass with the new generated cases.
- The kill-first ordering integration suite passes.
- Package `tsc -b`, package lint and formatting pass.
- The PR's CI check suite passes at the delivered head.

## Definition of Done

The runner's path normalization and filter-priority behavior are covered by generated properties, the documented learning is present, the change is committed and pushed to the PR branch, and CI is green.
