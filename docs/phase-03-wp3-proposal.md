# P3-WP3 — Instance Budget and Visual Representation Evaluation Proposal

**Status:** OWNER APPROVED — LIMITED SCOPE (2 JANUARY 2027)
**Work Package:** P3-WP3 — Instance Budget and Visual Representation Evaluation
**Date prepared:** 2 January 2027
**Owner approval date:** 2 January 2027
**Branch:** `review/roblox-calculator-scope-separation-20261230`
**Phase 3 status:** P3-WP1 Owner Accepted; P3-WP2 OWNER ACCEPTED & CLOSED (2 January 2027); P3-WP3 Owner Approved — Limited Scope (2 January 2027).

> **Owner approval:** P3-WP3 is approved for the limited scope in this proposal. Review and consolidate existing P3-WP1/P3-WP2 evidence, document existing instance budget/representation, assess short single-user demonstration suitability, preserve exact logical panel counts, document material limitations without inventing measurements, and retain the existing production visual implementation unless evidence demonstrates a material problem requiring separate Owner approval. No additional stress tests, unnecessary benchmarks, multiplayer testing, automatic optimisation, chunking, streaming or LOD are authorised.
>
> This remains a bounded documentation/evaluation deliverable. It does not change production code, Rojo mappings, visual architecture, configuration defaults, instance budgets or prior Owner decisions. Git staging, commit, push, merge, rebase or branch switching requires separate Owner authorisation.

## 1. Objective

Evaluate existing visual representation and instance usage for the **intended short, single-user demonstration sessions**, using existing P3-WP1 and P3-WP2 evidence first. Preserve exact logical panel counts independently of visual representation counts. Identify only material limitations affecting the intended demonstration and recommend changes only where existing evidence demonstrates a real need.

## 2. Existing Evidence Base

### P3-WP1 — Performance Baseline (Owner Accepted, 1 January 2027)

| Evidence | Recorded result |
|---|---|
| Direct `FarmBuilder.build` medians | 10k: `0.001046 s`; 100k: `0.005550 s`; 500k: `0.006158 s` (9/9 trials pass, 0 failures) |
| Verified instance counts | 10k: `130`; 100k: `610`; 500k: `738` |
| End-to-end UI regeneration `post-validation Apply-to-confirmation duration` | 10k: `0.069018 s`; 100k: `0.075561 s`; 500k: `0.082255 s` (9/9 pass, 0 failures) |
| UI model/cleanup consistency | All model counts/FarmInfo matched; one `SolarFarmVisual` remained; previous model destroyed on all 9 trials |
| Memory observations (whole client/session, not farm-specific) | Total `3383.211 → 3409.648 MB` (+26.437 MB); Instances tag `109.090 → 110.089 MB` (+0.999 MB); LuaHeap `884.117 → 887.706 MB` (+3.589 MB); GraphicsParts `0.454 → 0.509 MB` (+0.055 MB) |
| Owner visual/camera observation | 500k visualisation remained smooth; Orbit/Zoom/Reset responsive after repeated regeneration (qualitative, not FPS) |
| Deferred / not measured | Quantitative FPS/frame-time, CPU/RAM/GPU profiling, farm-specific memory, scalability beyond 500k |

### P3-WP2 — Stress Testing closure evidence (Owner-reported; Owner Accepted & Closed 2 January 2027)

- ST-01 to ST-03: **39/39 execution cases PASS** across 20 groups:
  - ST-01: 10/10 cases (A0–A5, B1–B4; A5 capacity rejection before build; B4 1,000,000 panels / 501 ha test-only with real preflight; reference margin 140).
  - ST-02: 23/23 repeated builder trials (R500 ×10, R750 ×5, R900 ×5, R1000 ×3 at 501 ha).
  - ST-03: 6/6 invalid configuration rejection cases.
- ST-04: invalid capacity configuration rejected; last valid scene retained; valid 500,000-panel configuration recovered without Studio restart.
- ST-05: Owner-reported 30-minute session completed successfully with 10 Generate cycles, UI, camera and idle observation.
- ST-05 memory comparison: **NOT MEASURED**.
- No multiplayer scalability or unlimited-stability claim is made.

**Evidence gap note:** the P3-WP2 per-stage instance-count/visual-representation table is not included in the supplied closure summary; P3-WP1 verified counts above and P3-WP2 harness integrity/cleanup PASS results are the available evidence. If a full P3-WP2 per-case count table is required, it should be extracted from the existing Owner Output logs rather than estimated or invented.

## 3. Current Visual Representation Architecture (Inspection Reference)

From `src/client/FarmBuilder.luau` and `src/client/FarmBuilderSelfCheck.luau`:

- One visual `Model` named `SolarFarmVisual` contains one `LandBoundary` Part plus grouped module Parts.
- Bounded module grid: `MaxModuleColumns = 32`, `MaxRowBands = 24`, `MinCellsPerModule = 2`.
- Module Parts are grouped representations (each can represent many logical panels); logical panel count is never derived from Part count.
- `metadata.visualRepresentationCount` counts module Parts; `metadata.instanceCount = descendants + 1` (includes Model container).
- The visual model is mounted under `ViewportFrame` in `PlayerGui`, not `Workspace`.
- Default 500,000-panel count: 736 module Parts, 738 model-tree instances (code-derived and Owner-verified in P3-WP1).

## 4. Bounded Suitability Assessment

Based on available single-user evidence:

- The current representation completed P3-WP1 direct/UI trials at 10k/100k/500k and P3-WP2 39/39 stress cases up to B4 1,000,000 panels with bounded module counts and successful logical/integrity/cleanup checks.
- Owner observed the 500k visualisation as smooth and camera controls responsive, and a 30-minute session completed with 10 Generate cycles.
- **Bounded conclusion:** existing evidence supports suitability of the current grouped visual representation for short, single-user demonstration sessions within the tested configurations. This does not establish multiplayer scalability, thousands of users, unlimited stability, or untested sizes/land configurations.
- No existing evidence demonstrates a material need for chunking, streaming, LOD or other visual architecture redesign for the intended demonstration. Therefore no implementation change is recommended at proposal stage.

## 5. Logical Panel Count Integrity

P3-WP3 must preserve:

- Exact configured `panel_count` independent of visual representation count.
- Existing `LayoutMath` capacity/slot rules and `FarmBuilder` integrity checks.
- No silent reduction of logical panels; no one-Part-per-logical-panel requirement/implementation.
- `visualRepresentationCount` and `instanceCount` remain reported as distinct quantities.

Any future representation change must prove logical count/integrity preservation before consideration.

## 6. Material Limitations to Track

Only limitations potentially material to the intended short single-user demonstration:

1. **B4 1,000,000 panels depends on 501 ha test-only configuration and preflight margin 140**; default simulator remains 400 ha / 500,000 panels. This is documented test scope, not a production default change.
2. **Quantitative FPS/frame-time, CPU/RAM/GPU and farm-specific memory are not measured**; P3-WP1 visual smoothness is qualitative Owner observation only.
3. **ST-05 memory comparison is NOT MEASURED**; no leak/no-leak inference is available.
4. **Custom-layout block-authoring UI remains deferred**; this is a feature limitation, not evidence of an instance-budget problem.
5. No multiplayer/thousands-users/unlimited-stability evidence exists.

No other material limitation affecting the intended demonstration is established by current evidence.

## 7. Proposed Bounded P3-WP3 Scope

- **P3-WP3-A — Evidence consolidation:** assemble an instance/visual-representation table from existing P3-WP1/P3-WP2 evidence (logical panels, visual representations, model descendants, metadata instance count, layout, measured duration where available). Do not invent missing values; mark gaps NOT RECORDED/NOT MEASURED.
- **P3-WP3-B — Short single-user demonstration suitability assessment:** evaluate the recorded representation/instance data against the intended demo session scope; confirm whether any material limitation exists.
- **P3-WP3-C — Recommendation gate:** if evidence shows no material limitation, recommend no production visual/instance change; if a material limitation is demonstrated, prepare a separate bounded proposal for Owner approval before any implementation. Do not implement chunking/streaming/LOD or other architecture changes automatically.
- **P3-WP3-D — Documentation/closure:** record findings, assumptions, unresolved gaps and Owner review status.

## 8. Explicit Exclusions

- Multiplayer scalability testing.
- Thousands-of-users testing.
- Repetitive stress testing (P3-WP2 evidence already covers bounded stress; do not repeat unnecessarily).
- Unnecessary performance benchmarking where existing evidence suffices.
- Automatic implementation of chunking, streaming, LOD, pooling, parallel generation or visual architecture redesign.
- Production code, Rojo mapping, configuration default or financial-boundary changes.
- Git staging, commit, push, merge, rebase or branch switching without separate Owner authorisation.

## 9. Deliverables and Acceptance Criteria

Proposed deliverables:

1. Updated evidence table using only recorded/verified P3-WP1/P3-WP2 values.
2. Bounded suitability assessment for short single-user demonstration.
3. Evidence-based recommendation (including explicit “no material change needed” if supported).
4. Recorded assumptions, unresolved matters and Owner acceptance section.

P3-WP3 may be submitted for Owner acceptance only when:

- Evidence sources are referenced and measured vs estimated/not-measured values are distinguished.
- Logical panel count independence is preserved/verified.
- Material limitations are identified without overstating scalability or multiplayer suitability.
- No out-of-scope implementation or benchmarking is introduced.
- Owner reviews and explicitly accepts the recommendation.

## 10. Assumptions and Open Matters

- P3-WP2 closure evidence is Owner-reported and Owner Accepted & Closed (2 January 2027); P3-WP3 uses that evidence as provided without re-running stress tests.
- Per-case P3-WP2 instance counts beyond P3-WP1 are not supplied in the closure summary; whether to extract them from existing Output logs is an Owner decision.
- Whether any additional single-user measurement is needed to close a material evidence gap is an Owner decision; no new benchmarking is assumed.
- Any visual/instance change, if later justified, requires separate Owner scope approval and must preserve exact logical panel allocation.
