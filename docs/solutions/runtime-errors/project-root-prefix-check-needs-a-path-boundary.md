---
title: A project-root prefix check needs a path boundary, not only a shared string prefix
date: 2026-12-19
category: runtime-errors
module: stryker-js-vitest-runner
problem_type: logic_error
component: test-runner
severity: high
symptoms:
  - "A test file under a sibling directory that shares the sandbox root's leading characters loses the first characters of its path when the runner makes the id project-relative."
  - "On Windows, a test id or prior-killer file path in module form can keep the sandbox prefix or native separators instead of matching Vitest's forward-slash module id."
root_cause: logic_error
resolution_type: code_fix
tags: [vitest-runner, path-normalization, windows, prefix-check, property-tests]
---

# A project-root prefix check needs a path boundary, not only a shared string prefix

## Problem

`stripProjectRoot` decided that a file belonged to the project by testing whether the file string started with the project-root string. A sibling directory whose name merely shares the root's leading characters therefore passed that test, and slicing the root length returned a corrupted relative path. The existing property laws generated only paths that were exact children of the root, so they could not observe that boundary failure.

The same tests also indexed the first result of `interpretVitestTestRun` without checking the result count. A returning function that duplicated or dropped results could still satisfy the assertion as long as element zero matched.

## Symptoms

- A file path in a sibling directory sharing the root's string prefix was shortened by the root length instead of left intact.
- Windows module ids for the prior-killer branch were not covered by the generated filter laws, leaving a production conversion path with no failing check.

## What Didn't Work

Generating root spellings and separators without a sibling-prefix input proved only the exact-child case. Replacing a table of fixed examples with broader generated spelling data did not cover a different path shape, and destructuring the first array element did not assert singleton cardinality.

## Solution

Require a path boundary before stripping the root: the root ends with a separator, the file ends at the root, or the character after the root is a separator. Keep the prefix comparison unchanged, but gate the slice on that boundary check.

Extract the prior-killer conversion into the same pure filter-planning path as the other test-file ids, and generate the filter properties from schemas that cover:

- Windows root and file drive-letter case, root and file separators, and nested directories;
- exact-child and sibling-prefix file paths;
- test-file filters, test-id filters, and prior-killer ids;
- singleton result cardinality for each generated result.

## Why This Works

A directory prefix is only a directory boundary when the next character is a separator or nothing remains. Checking that boundary converts the string optimisation into a path-relative operation with the same semantics as resolving the path against the root. Exposing priority planning on the filter plan lets property laws exercise the prior-killer branch through the real entry point instead of asserting only helper behaviour.

Property predicates that assert `length === 1` before reading the element reject both missing and duplicated results. Generated paths must include the competing boundary shape, because a generator over spelling variants alone cannot distinguish a correct prefix check from an exact-child implementation.

## Prevention

- For any prefix-stripping or root-relative conversion, test both an exact child and a sibling that shares the prefix, on every supported path syntax.
- In property predicates, assert the output cardinality before indexing, and make the generator cover the boundary case the implementation must reject as well as the happy path.
- Move branch-specific planning into the pure function under test so every branch has a claimable property rather than relying on a separate helper test.
