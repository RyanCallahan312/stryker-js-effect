---
title: A catalog bump leaves e2e fixture locks out of sync, and the bake fails with npm's usage text
date: 2026-12-12
category: test-failures
module: stryker-e2e
problem_type: test_failure
component: e2e fixture bake
severity: high
applies_when:
  - "the E2E workflow fails with 'ExitFailure: bake every fixture in the preparation microVM: exited 1'"
  - "the bake log shows npm ci's usage text ('npm error [--install-strategy ...') instead of a dependency error"
  - "a change edited pnpm-workspace.yaml's catalog: a range that an e2e fixture names as catalog:"
retire_when: "a fast check fails when a fixture's resolved manifest no longer matches its package-lock.json"
tags: [e2e, fixtures, npm-ci, catalog, package-lock, EUSAGE]
---

# A catalog bump leaves e2e fixture locks out of sync

## Symptom

On every main run of E2E, a shard dies with `ExitFailure: bake every fixture in the preparation microVM: exited 1`.

The log then shows npm's usage text for `npm ci`, and the harness's line `[bake] <fixture>: npm ci exited 1; if package-lock.json drifted or is missing, run pnpm --filter @systemfsoftware/stryker-e2e fixtures:lock`.

The first line of npm's own error, `npm error code EUSAGE`, is cut off from the log, so the cause is not visible there.

## Cause

Fixtures name some dependencies as `catalog:`. The harness resolves each one from the workspace catalog before it bakes the fixture, but `package-lock.json` keeps the range it was written against.

`build!: move the toolchain to Node 26` (#453) moved the catalog's `@types/node` from `^24` to `^26`. Two fixtures, `enterprise-monorepo-fixture` and `typescript-checker-fixture`, still locked `^24`. `npm ci` refuses a lock that does not match `package.json`, and it reports that as a usage error (`EUSAGE`), so the bake exited 1.

E2E runs only on main, so nothing before the merge saw it, and main stayed red from 2026-11-28.

## Fix

Run `pnpm --filter @systemfsoftware/stryker-e2e fixtures:lock` and commit the changed locks. Here that moves `@types/node` to 26.6.12 and its `undici-types` to 8.9.0 in the two fixtures.

To check without a microVM:

1. Copy a fixture.
2. Replace each `catalog:` with the catalog's range.
3. Run `npm ci --dry-run --ignore-scripts`.

The old lock gives `EUSAGE`, and the relocked one installs.

## Prevention

Any change to a catalog range a fixture names needs `fixtures:lock` in the same PR. Until a fast check covers this, the PR that edits `pnpm-workspace.yaml`'s catalog carries the relocked fixtures.
