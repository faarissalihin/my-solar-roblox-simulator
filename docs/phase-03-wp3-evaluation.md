# P3-WP3 — Instance Budget and Visual Representation Evaluation

**Status:** ACCEPTED & CLOSED — EVALUATION ONLY — 2 JANUARY 2027
**Work Package:** P3-WP3 — Instance Budget and Visual Representation Evaluation
**Evaluation date:** 2 January 2027
**Owner-approved scope:** `docs/phase-03-wp3-proposal.md` — OWNER APPROVED — LIMITED SCOPE (2 January 2027)
**Branch:** `review/roblox-calculator-scope-separation-20261230`
**P3-WP1:** Owner Accepted — 1 January 2027
**P3-WP2:** Owner Accepted & Closed — 2 January 2027
**P3-WP3 Owner acceptance:** ACCEPTED & CLOSED — EVALUATION ONLY — 2 January 2027

> **Scope compliance:** This evaluation is documentation-only, using existing P3-WP1 and P3-WP2 evidence. No new stress tests, benchmarks, multiplayer tests, production changes, Rojo mapping changes, chunking, streaming, LOD or Git operations were performed. P3-WP3 Owner acceptance is recorded as ACCEPTED & CLOSED — EVALUATION ONLY (2 January 2027).

## 1. Existing Evidence Consolidated

### 1.1 P3-WP1 accepted baseline (10k / 100k / 500k)

| Metric | 10,000 panels | 100,000 panels | 500,000 panels | Status |
|---|---:|---:|---:|---|
| Direct build median | 0.001046 s | 0.005550 s | 0.006158 s | Owner-reported measured (3/3 trials each) |
| Post-validation Apply-to-confirmation duration | 0.069018 s | 0.075561 s | 0.082255 s | Owner-reported measured (3/3 trials each) |
| Visual module Parts | 128 | 608 | 736 | Owner-reported verified |
| Model descendants (module + land) | 129 | 609 | 737 | Code-derived expectation; verified instance consistency |
| Metadata `instanceCount` (descendants + model) | 130 | 610 | 738 | Owner-reported verified |
| UI cleanup/consistency | All matched | All matched | All matched | Owner-reported 9/9 UI trials |
| Memory (whole client/session) | — | — | +26.437 MB total; tags +0.999/+3.589/+0.055 MB | Owner-reported baseline→final, not farm-specific |
| Visual/camera observation | — | — | Smooth; Orbit/Zoom/Reset responsive | Owner-observed qualitative only |

P3-WP1 deferred/not measured: quantitative FPS/frame-time, CPU/RAM/GPU profiling, farm-specific memory, scalability beyond 500,000 panels.

### 1.2 P3-WP2 accepted closure evidence

- ST-01 to ST-03: **39/39 execution cases PASS** (20 groups; all completed, zero failures/skips/cleanup failures under harness criteria):
  - ST-01: 10/10 progressive cases A0–A5, B1–B4; A5 capacity rejection before build; B4 1,000,000 panels on test-only 501 ha with real preflight.
  - ST-02: 23/23 repeated builder trials (R500×10, R750×5, R900×5, R1000×3).
  - ST-03: 6/6 invalid configuration rejection cases.
- ST-04: PASS — invalid capacity configuration rejected; last valid scene retained; valid 500,000-panel configuration recovered without Studio restart (Owner screenshots 10 and 11).
- ST-05: PASS (bounded Owner observation) — 30-minute session completed with 10 Generate cycles, UI, camera and idle observation.
- ST-05 memory comparison: **NOT MEASURED**.
- No multiplayer scalability, thousands-of-users, unlimited stability or untested-size claim.

**Evidence note:** P3-WP2 per-stage instance-count/visual-representation values beyond the supplied closure summary are **NOT RECORDED in available closure documents**; they are not estimated or invented here. P3-WP2 integrity/cleanup verification passed all 39 execution cases.

## 2. Existing Instance Budget and Visual Representation

Source inspection reference: `src/client/FarmBuilder.luau`, `src/client/FarmBuilderSelfCheck.luau`.

- One `Model` named `SolarFarmVisual` contains one direct `LandBoundary` Part and grouped module `Part` instances; the model is installed in a `ViewportFrame` in `PlayerGui`, not `Workspace`.
- Grouping constants:
  - `MaxModuleColumns = 32`
  - `MaxRowBands = 24`
  - `MinCellsPerModule = 2`
  - `VisualBandGapRatio = 0.18`
  - `VisualModuleGapRatio = 0.12`
- Module Parts represent groups of logical panels; there is no one-Part-per-logical-panel construction and no global production hard cap on instance count.
- Code-derived per-region bound from current constants (not a runtime measurement and not a configured user limit): rectangular/`land_fitted` occupied regions cap at 24 full-row bands × 32 modules plus up to 32 partial-row modules = **up to 800 module Parts per occupied region**; multi-block custom layouts consist of per-block occupied regions (custom block UI authoring remains deferred).
- Metadata:
  - `visualRepresentationCount` = module Parts created.
  - `model_descendants` = module Parts + `LandBoundary`.
  - `instanceCount` = descendants + 1 (includes Model container).
  - `logicalPanelCount` = configured `panel_count`; independent of visual count.
- Observed/verified counts: 10k=130, 100k=610, 500k=738 metadata instances; default 500k = 736 module Parts + 1 land Part + 1 Model = 738 model-tree instances.

## 3. Suitability for Short Single-User Demonstration Sessions

**Assessment: existing visual representation is suitable for the intended short, single-user demonstration sessions within the tested configurations; no material visual/representation problem is demonstrated by existing evidence.**

Basis:

- P3-WP1 accepted direct/UI runs completed 9/9 each at 10k/100k/500k with integrity/cleanup consistency.
- P3-WP2 accepted 39/39 execution cases through up to 1,000,000 panels on approved test-only 501 ha, with ST-04 recovery and ST-05 30-minute session evidence.
- Owner observed 500k visualisation smooth and camera controls responsive; P3-WP2 ST-05 recorded 10 Generate cycles over 30 minutes.
- Logical panel counts matched configured targets in P3-WP1/P3-WP2 checks.

Boundedness:

- No claim of multiplayer scalability, thousands of concurrent users, unlimited stability, untested panel/land sizes, or quantitative frame-rate performance.
- Default simulator remains 400 ha; tested 1,000,000-panel B4 requires 501 ha and real preflight (reference capacity margin 140).

## 4. Logical Panel Count Preservation

The existing design keeps logical panel count independent of visual representation count:

- `LayoutMath` computes exact capacity/layout and logical assignment; `FarmBuilder` consumes the validated layout without changing `panelCount`, `gridCapacity`, `cols`, `rows` or custom assignments.
- P3-WP1/WP2 integrity checks confirmed configured logical panels, visual module counts, descendants, instance metadata and cleanup consistency.
- No representative change is proposed; any future change must preserve these invariants and be separately approved.

## 5. Material Limitations and Disposition

| Limitation | Evidence status | Material to short single-user demo? | Disposition |
|---|---|---|---|
| B4 1,000,000 requires test-only 501 ha; preflight margin 140; default 400 ha | Owner-reported ST-01/B4 passed with preflight | Not for default 500k/400 ha demo; boundary for 1M test config | Documented; keep defaults unchanged; retain preflight |
| ST-05 memory comparison | NOT MEASURED | No demonstrated memory defect; evidence gap only | Record as unresolved; no leak/no-leak claim; no new benchmark per scope |
| Quantitative FPS/frame-time/CPU/RAM/GPU/farm-specific memory | P3-WP1 deferred/NOT MEASURED | Qualitative smoothness observed; no measured performance defect | Deferred; no benchmarking added |
| Custom-layout block authoring UI | Deferred feature limitation | Affects custom UI authoring, not instance budget/representation for current demo | Known limitation; no visual architecture change |
| Multiplayer/thousands-users/unlimited stability | Not tested; out of scope | Out of intended single-user demo scope | No claim; excluded by approved scope |

No material limitation requiring a change to production visual implementation was identified.

## 6. Recommendation

- **Retain existing production visual implementation unchanged.**
- **No chunking, streaming, LOD, automatic optimisation, instance-budget enforcement or visual architecture change is recommended** at this time; existing evidence does not demonstrate a material problem for the intended short single-user demonstration.
- If future Owner-supplied evidence demonstrates a material issue, prepare a separate bounded proposal and obtain explicit Owner approval before any production change.
- P3-WP3 evaluation is accepted and closed for evaluation scope only; no new tests or benchmarks were introduced.

## 7. Assumptions and Unresolved Matters

- P3-WP2 closure evidence is accepted as recorded; per-stage P3-WP2 instance counts are not present in the closure summary. If needed, they should be extracted from existing Owner Output logs, not re-run or estimated.
- P3-WP1 deferred quantitative metrics remain deferred; this evaluation does not fill them.
- ST-05 memory not measured; no conclusion on memory stability/leaks.
- Only the Project Owner can accept P3-WP3; status is ACCEPTED & CLOSED — EVALUATION ONLY — 2 January 2027.
- No production code, Rojo mapping, defaults, existing evidence/harnesses or Git state changed by this evaluation.

## 8. References

- `docs/phase-03-wp1-performance-baseline.md`
- `docs/phase-03-wp2-stress-testing.md`
- `docs/phase-03-wp2-closure-record.md`
- `docs/phase-03-wp3-proposal.md`
- `src/client/FarmBuilder.luau`
- `src/client/FarmBuilderSelfCheck.luau`
- `docs/screenshots/solar-cal-roblox-visualization-10.png`
- `docs/screenshots/solar-cal-roblox-visualization-11.png`
