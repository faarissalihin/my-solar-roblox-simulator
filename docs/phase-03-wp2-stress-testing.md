# Phase 3 — P3-WP2 Stress Testing Protocol

> **Historical-status note:** This document records the original pre-execution P3-WP2 stress-testing design/protocol. Its original draft and pending-review statements describe the historical state before execution. It is not the authoritative record of final P3-WP2 execution or Owner acceptance; the authoritative final evidence and Owner acceptance are recorded in `docs/phase-03-wp2-closure-record.md`. The original protocol, test design and historical content below are preserved unchanged.

**Status:** DRAFT — DESIGN PROPOSED / PENDING OWNER REVIEW
**Work Package:** P3-WP2 — Stress Testing
**Date prepared:** 1 January 2027
**Phase 2 implementation baseline:** `9dbbe52c619295f8a9d43a388f08beea05991ed4`
**Branch:** `review/roblox-calculator-scope-separation-20261230`
**P3-WP1 status:** Owner Accepted — 1 January 2027
**Phase 3 status:** P3-WP1 Accepted; P3-WP2 Design Proposed (this protocol); P3-WP3–P3-WP7 not started.

> **Owner decision recorded:** B4 (`panel_count = 1,000,000`) is approved for testing with `land_area_ha = 501` specifically for B4; default simulator remains `land_area_ha = 400`; B4 still requires real `LayoutMath` preflight.
>
> **No stress tests have been executed for P3-WP2.** This is a design/protocol and harness-preparation deliverable only. No production code, panel maximum, configuration default, layout algorithm, visual architecture, chunking/streaming/LOD or Git operation is authorised by this draft. Measurement records remain **NOT MEASURED** until Owner Studio execution and evidence.

## 1. Objectives and Scope

P3-WP2 has four objectives:

1. Test visual generation sizes beyond 500,000 logical panels.
2. Identify technical limits from geometric capacity, generation duration and instance usage.
3. Test stability after repeated regeneration.
4. Test recovery after invalid configuration or controlled generation failure.

Three limit types must be distinguished and never conflated:

| Limit type | What it tests |
|---|---|
| Domain/layout capacity | Whether the physical arrangement has sufficient grid capacity |
| Generation capacity | Whether `FarmBuilder` can build a model for an acceptable layout |
| Runtime stability | Whether UI, model and camera remain stable after repeated operations |

Geometric capacity rejection must not be reported as a generator performance failure. No arbitrary maximum panel count or architecture change is decided in advance.

Out of scope for P3-WP2 design/execution at this stage: chunking, streaming, LOD, pooling, parallel generation, architectural redesign, permanent production instrumentation, financial parameters/calculations, DataStore/API integration. Those remain separate Phase 3 work packages (e.g. P3-WP5 evaluation) or out of scope.

## 2. Test Configuration Matrix

All configurations use accepted `PhysicalConfig` fields; only `panel_count` and, for Path B, `land_area_ha` are changed for test setups. `array_spacing_m = 5.0`, `farm_layout = rectangular`, other fields at accepted defaults.

### Code-derived geometric capacity pre-check

Using the accepted exact `LayoutMath` conditions (`C_max = floor(sqrt(2A))`, `R_max = floor(sqrt(A/2)/s)` at `s = 5.0`, `A = land_area_ha × 10,000`):

| `land_area_ha` | `cols_max` | `rows_max` | Geometric capacity |
|---:|---:|---:|---:|
| 400 | 2828 | 282 | 797,496 |
| 500 | 3162 | 316 | 999,192 |
| 501 (Owner-approved B4 test configuration) | 3165 | 316 | 1,000,140 |

These are code-derived expectations; every test configuration must still be preflighted through the real `LayoutMath.computeGridCapacity()` before the builder runs. **Owner decision (Approved): B4 uses `panel_count = 1,000,000` with `land_area_ha = 501` specifically for the B4 test; default simulator remains `land_area_ha = 400`; no production code or default configuration change.** Reference capacity for 501 ha is 1,000,140 panels (140 slots above target), but B4 must still pass real `LayoutMath` preflight before execution. With `land_area_ha = 500`, 1,000,000 exceeds capacity 999,192 by 808 panels, so B4 must not run on 500 ha.

### Path A — Increase panel_count on base configuration (`land_area_ha = 400`, capacity 797,496)

| Stage | `panel_count` | Purpose | Preflight expectation |
|---|---:|---|---|
| A0 | 500,000 | Baseline comparison | Valid (`<= 797,496`) |
| A1 | 600,000 | First increase | Valid |
| A2 | 700,000 | Moderate-high load | Valid |
| A3 | 750,000 | Approaching capacity | Valid |
| A4 | 790,000 | Near geometric limit | Valid |
| A5 | 800,000 | Capacity rejection test | Expected invalid (`> 797,496`); not a generator performance test |

A5 must confirm safe rejection without partial model or damage to previous valid scene.

### Path B — Beyond base geometric capacity

| Stage | `panel_count` | `land_area_ha` | Purpose | Preflight expectation |
|---|---:|---:|---|---|
| B1 | 850,000 | 500 | Beyond base capacity | Valid (`<= 999,192`) |
| B2 | 900,000 | 500 | Increased load | Valid |
| B3 | 950,000 | 500 | Approaching one million | Valid |
| B4 | 1,000,000 | 501 (Owner Approved for B4 only) | One-million target | Must pass real `LayoutMath` preflight; reference capacity 1,000,140 (140 slots above target) |

Path B executes only after Path A stages pass and only if preflight capacity is confirmed. B4 uses 501 ha specifically for the test; default simulator remains 400 ha.

## 3. Progressive Stress Methodology

### ST-01 — Progressive generation (builder level)

For each valid stage:

- Run `FarmBuilder.build(config)` with `os.clock()` directly around the build.
- Record logical panel count, visual representation count, model descendants, computed instance count (`descendants + 1`), metadata instance count, grid capacity/cols/rows, duration, integrity/cleanup result.
- Verify model contains `LandBoundary` and module Parts; actual descendants match `visualRepresentationCount + 1`; metadata matches actual count; logical count equals target.
- Destroy each temporary model after measurement; record any cleanup failure.
- Do not parent temporary models to Workspace or PlayerGui.

### ST-02 — Repeated regeneration

Builder-level repeated builds (temporary models destroyed per trial):

- 10 sequential builds at 500,000 (base config).
- 5 sequential builds at 750,000 (base config).
- 5 sequential builds at 900,000 (500 ha) if Path B preflight/earlier stability allows.
- 3 sequential builds at 1,000,000 using the Owner-approved B4 test configuration (`land_area_ha = 501`), only if preflighted valid and prior B4 stage stability conditions allow.

Record every trial duration, validity, counts, cleanup; report median and failures; do not stop remaining trial records on a single failed trial. Observe trend/outliers and memory points if available.

UI-level repeated regeneration is a separate Owner Studio procedure using actual Configuration UI Apply actions (WP1 supplementary technique) and must verify one `SolarFarmVisual` remains, previous model destroyed, FarmInfo updated, UI/camera responsive. Builder harness must not be represented as UI regeneration testing.

### ST-03 — Configuration rejection

Builder harness invalid tests (expected rejection, no model/metadata, errors present):

- `panel_count = 0`.
- Non-integer `panel_count` (`100.5`).
- `panel_count` above capacity (`800000` on 400 ha).
- `farm_layout = custom` without block definitions.
- Non-finite numeric value (`land_area_ha = math.huge`).
- NaN `panel_count` (`math.huge - math.huge`).

Owner Studio UI procedure additionally verifies server-confirmed configuration unchanged, error message identifies issue, and last valid scene remains displayed.

### ST-04 — Generation failure recovery (Owner Studio / UI level)

Controlled scenarios, without crashing Studio or uncontrolled load:

1. Builder/layout rejection before new model exists (invalid/capacity config) — last valid scene retained.
2. New model installation failure / incomplete model — last valid scene retained, partial model destroyed; may be exercised with WP6 atomic scene replacement self-check/controlled UI observation.
3. Configuration update failure due invalid value — server state and last valid visual unchanged; user can correct and retry.

Expected: previous valid model remains or is restored, no partial model left behind, user can retry after fixing config. If a scenario cannot be induced safely without production test hooks, record it as NOT TESTED/DEFERRED rather than inducing crash.

### ST-05 — Session stability (Owner Studio / UI level)

After heavier tests:

- Inspect Studio Output for warnings/errors.
- Verify number of `SolarFarmVisual` instances in viewport (exactly one valid model).
- Sample session memory and memory tags using `Stats` APIs if `MemoryTrackingEnabled` is true; record whole-client/session limitations.
- Test Orbit, Zoom and Reset View (qualitative; quantitative FPS/frame time only if measured).
- Perform one normal regeneration after stress tests and confirm app remains usable.
- Verify recovery/no crash.

## 4. Failure and Recovery Scenarios

- Invalid configuration/capacity rejection: reject update/layout, keep previous config and scene, show clear error.
- Builder failure before model complete: no partial model returned; temporary model destroyed.
- Installation failure: previous model retained until replacement accepted; incomplete/new model cleaned up.
- Repeated operation: no leaked/accumulated `SolarFarmVisual`; one current model only.
- Recovery: after correcting configuration, normal regeneration succeeds and camera/UI remain usable.
- Any critical failure (UI unresponsive, lost previous model, partial model displayed as complete, non-recovering state) stops escalation and is recorded as blocker.

## 5. Stop Conditions and Thresholds

Stop increasing load/test level if any of the following occurs:

- Roblox Studio becomes unresponsive.
- Generation fails unexpectedly or takes an abnormally long time.
- Previous valid model disappears before new model successfully installs.
- Instance count grows without cleanup.
- Logical panel count mismatches target.
- Memory increases significantly and does not stabilise.
- Partial/incomplete visual is shown as complete.
- Runtime crash or critical error.

**Per-stage maximum duration thresholds are NOT SET — OWNER APPROVAL REQUIRED BEFORE EXECUTION.** No arbitrary time threshold is invented here. Owner must record approved thresholds in an amended protocol before Studio execution; record actual duration even if no numeric threshold is approved.

## 6. Measurement and Evidence Records

| Measurement | Source | Current P3-WP2 status |
|---|---|---|
| Builder duration | `os.clock()` around `FarmBuilder.build` | NOT MEASURED |
| UI regeneration duration (`post-validation Apply-to-confirmation duration`) | Actual Owner Apply UI action observation | NOT MEASURED |
| Logical panels | Metadata and `FarmInfo` | NOT MEASURED |
| Visual representations | `FarmBuilder` metadata | NOT MEASURED |
| Model descendants | `#model:GetDescendants()` | NOT MEASURED |
| Instance count | Actual model count (`descendants + 1`) | NOT MEASURED |
| Memory | Roblox `Stats` APIs if `MemoryTrackingEnabled` true | NOT MEASURED |
| Output warnings/errors | Roblox Studio Output | NOT MEASURED |
| Recovery result | Scene/model observation before/after failure | NOT MEASURED |

Quantitative measurements must remain separate from qualitative visual observations. If FPS/frame time is not measured, do not claim frame-rate PASS. Every result record must include configuration, trial, duration, counts, cleanup/failure, memory point where available and raw vs median distinction.

## 7. Temporary Harness

Prepared outside Rojo mappings (not production code):

`tools/p3-wp2-stress-test-harness.luau`

- Builder-only stress preparation harness (ST-01 progressive, ST-02 repeated builder builds, ST-03 builder rejection, memory sampling if available, readiness wait and cleanup).
- Preflight uses real `LayoutMath.computeGridCapacity` and logs `grid_capacity`, `capacity_margin`, cols/rows and capacity validity; skipped stages (including failed B4 preflight) are not treated as PASS and set final `all_passed=false`.
- Does not call remote APIs, modify server/player config, parent models or modify production code.
- Run via temporary non-synced `LocalScript` under `StarterGui` (or disconnect Rojo before using StarterPlayerScripts) in Owner Studio Play Test; copy `[P3-WP2 harness]` Output lines into the results record.
- UI regeneration, recovery and session tests (ST-02 UI portion, ST-04, ST-05) remain separate Owner Studio procedures; do not treat builder harness results as UI evidence.
- Harness has **NOT BEEN EXECUTED** by agent; no stress result exists yet.

## 8. Owner Acceptance Criteria

P3-WP2 can be presented for Owner review only when:

- Protocol/thresholds are Owner-reviewed before execution.
- Every executed stage records actual evidence (durations, counts, cleanup, failures, recovery, Output, memory if available).
- Logical count/integrity/instance consistency/cleanup/recovery/UI/runtime criteria from Section 5 are recorded per stage.
- Geometric capacity rejection is not misreported as generator performance failure.
- Dependencies between Path A and Path B/1M target are respected; B4 uses Owner-approved 501 ha test configuration and passes real `LayoutMath` preflight before execution.
- Missing measurements are explicit `NOT MEASURED`/`DEFERRED`; no unsupported scalability/frame-rate claims.
- No production code/ownership boundary change; no financial parameters/calculations; no chunking/streaming/LOD implemented.

Only the Project Owner can accept P3-WP2; status remains `DRAFT — DESIGN PROPOSED / PENDING OWNER REVIEW`. No production code change or Git staging/commit/push/merge/rebase/branch operation is authorised by this draft.
