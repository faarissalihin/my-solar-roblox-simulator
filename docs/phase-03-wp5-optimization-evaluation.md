# P3-WP5 — Optimization Evaluation

**Status:** OWNER ACCEPTED & CLOSED — EVALUATION SCOPE ONLY — 2 JANUARY 2027
**Work Package:** P3-WP5 — Optimization Evaluation
**Evaluation date:** 2 January 2027
**Owner decision date:** 2 January 2027
**Branch:** `review/roblox-calculator-scope-separation-20261230`
**P3-WP1:** Owner Accepted — 1 January 2027
**P3-WP2:** Owner Accepted & Closed — 2 January 2027
**P3-WP3:** Accepted & Closed — Evaluation Only — 2 January 2027
**P3-WP4:** Owner Accepted & Closed — Evaluation Scope Only — 2 January 2027
**P3-WP5 Owner acceptance:** OWNER ACCEPTED & CLOSED — Evaluation Scope Only — 2 January 2027

> **Owner acceptance decision (2 January 2027):** The Owner formally accepts and closes P3-WP5 for evaluation scope only. The existing visual-generation architecture is retained unchanged for V1. No approval is given for implementing chunking, streaming, LOD or automatic visual optimisation. No production code changes, Studio tests, benchmarks or additional work packages are authorised by this acceptance. V2 reconsideration requires a demonstrated need and separate Owner approval.
>
> **Scope compliance:** Documentation/evaluation only. No production code, Rojo mappings, defaults, chunking, streaming, LOD, automatic optimisation, new work packages, benchmarks, repeated stress tests, Studio tests or Git operations were performed. Existing evidence and harnesses were preserved.

## 1. Objective and Scope

Evaluate whether the current visual-generation architecture requires additional optimisation techniques for the V1 purpose: **single-user solar-farm visualisation for presentation and demonstration**.

Techniques evaluated:

- Chunking
- Streaming
- Level of Detail (LOD)
- Automatic visual optimisation
- Sufficiency of the existing grouped-module representation

The evaluation reuses P3-WP1 to P3-WP4 evidence. It does not treat the existing results as proof of unlimited scalability or quantified FPS performance.

## 2. Architecture Reviewed

Source inspection reference: `src/client/FarmBuilder.luau`, `src/client/ui/screens/VisualisationScreen.luau`, `src/shared/LayoutMath.luau`, `src/client/ui/AppView.luau`.

- `FarmBuilder` builds a local `Model` named `SolarFarmVisual` containing one `LandBoundary` Part plus grouped module `Part` instances.
- Grouping constants: `MaxModuleColumns = 32`, `MaxRowBands = 24`, `MinCellsPerModule = 2`, `VisualBandGapRatio = 0.18`, `VisualModuleGapRatio = 0.12`.
- The model is installed under a `ViewportFrame` in `PlayerGui`, not in `Workspace`.
- Visual representation is already grouped/bounded; there is no one-Part-per-logical-panel creation.
- Logical panel count is computed by `LayoutMath` independently of visual module count; metadata distinguishes `logicalPanelCount`, `visualRepresentationCount` and `instanceCount`.
- Scene replacement is atomic: new model is installed before previous model destruction; failed/rejected generation retains last valid scene.
- No chunking, streaming, LOD or adaptive/automatic visual optimisation currently exists.

## 3. Existing Evidence

### Measured / Owner-reported evidence

- **P3-WP1 (Owner Accepted):**
  - Direct `FarmBuilder.build` medians: 10k=`0.001046 s`, 100k=`0.005550 s`, 500k=`0.006158 s` (9/9 trials, 0 failures).
  - `post-validation Apply-to-confirmation duration` medians: 10k=`0.069018 s`, 100k=`0.075561 s`, 500k=`0.082255 s` (9/9 UI trials, 0 failures).
  - Verified counts: 10k=`130`, 100k=`610`, 500k=`738` metadata instances; default 500k = 736 module Parts + 1 land Part + 1 Model.
  - UI model/cleanup consistency passed; one `SolarFarmVisual` remained; previous model destroyed on all 9 trials.
  - Memory baseline→final (whole client/session, not farm-specific): total `3383.211 → 3409.648 MB` (+26.437 MB); Instances tag +0.999 MB, LuaHeap +3.589 MB, GraphicsParts +0.055 MB.
  - Owner qualitative observation: 500k visualisation smooth; Orbit/Zoom/Reset responsive after repeated regeneration.
- **P3-WP2 (Owner Accepted & Closed):**
  - ST-01 to ST-03: 39/39 execution cases PASS (20 groups), including B4 `1,000,000` panels on test-only 501 ha with real preflight, A5 capacity rejection before build, and 6 invalid-configuration rejection cases.
  - ST-04: invalid capacity configuration rejected; last valid scene retained; valid 500,000-panel configuration recovered without Studio restart.
  - ST-05: Owner-reported 30-minute session completed with 10 Generate cycles, UI/camera/idle observation; ST-05 memory comparison NOT MEASURED.
- **P3-WP4 (Owner Accepted & Closed, evaluation scope only):**
  - Core custom layout calculation/validation/distribution/visual grouping implemented for supplied block definitions; UI block authoring deferred/excluded.
  - No production visual architecture change recommended.

### Code-derived observations (not runtime measurements)

- Current grouping bounds per occupied region at up to 24 full-row bands × 32 modules plus up to 32 partial-row modules = up to 800 module Parts per region; default 500k configuration produces 736 module Parts. This is a code-derived structural bound, not a configured user limit or runtime benchmark.
- Model is in `PlayerGui`/`ViewportFrame`; `Workspace` descendant count is expected unchanged (not re-measured in this evaluation).

### Unmeasured / not recorded

- Quantitative rendered-frame time/FPS and frame-presentation completion.
- CPU, RAM, GPU, exact Play Test hardware/environment.
- Farm-specific memory allocation; ST-05 memory comparison NOT MEASURED.
- Per-stage P3-WP2 instance-count table beyond P3-WP1 counts is not present in the closure summary.
- Multiplayer/thousands-users/unlimited-stability behaviour is not tested and outside V1 demonstration scope.

## 4. Evaluation of Each Optimization Technique

### 4.1 Chunking

| Criterion | Evaluation |
|---|---|
| Potential benefit | Partition visual content into spatial groups/chunks, potentially enabling selective rendering/updates at very large sizes. |
| Implementation/maintenance complexity | High: spatial partitioning, chunk lifecycle, coordinate/offset mapping, cleanup, deterministic ordering, preserving logical count/slot integrity, testing across layouts/custom blocks. |
| Existing evidence of real need | None. Default 500k is 736 module Parts/738 model-tree instances; P3-WP2 passed 39/39 cases up to 1M test config; P3-WP1 UI regeneration medians are 0.069–0.082 s; Owner observed smooth 500k and responsive camera; 30-minute session completed. No measured bottleneck or instance-limit failure. |
| Justified for V1 | No. Not justified by evidence for single-user presentation/demo. |
| Reconsider in V2 | Yes, only if larger/more complex scenes or target-device profiling demonstrates a measurable need (or if moving beyond current single-user demonstration assumptions), with separate Owner approval. |

### 4.2 Streaming

| Criterion | Evaluation |
|---|---|
| Potential benefit | Progressive loading/unloading of world content at large scales. |
| Implementation/maintenance complexity | High/architectural: streaming semantics/ownership, lifecycle, data persistence assumptions, cleanup, testing; current visual is ViewportFrame-local rather than Workspace world content. |
| Existing evidence of real need | None. No measured load/memory/frame issue in P3-WP1/P3-WP2 evidence; P3-WP2 39/39 execution cases passed; ST-05 memory comparison not measured but no demonstrated failure. |
| Justified for V1 | No. Adding streaming now would be architecture without evidence and could introduce scope/risk. |
| Reconsider in V2 | Only if V2 shifts to large world-space content or measurable loading/memory constraints require it; not part of V1. |

### 4.3 Level of Detail (LOD)

| Criterion | Evaluation |
|---|---|
| Potential benefit | Reduce visual complexity at distance by swapping simpler representations. |
| Implementation/maintenance complexity | High: multiple representation levels, distance thresholds/camera coupling, transition artifacts, deterministic mapping, logical-count integrity, increased test/maintenance surface. |
| Existing evidence of real need | None. Grouped-module representation already bounds Part count; Owner observed smooth 500k and responsive Orbit/Zoom/Reset; no measured frame-time/GPU bottleneck exists (FPS/frame time NOT MEASURED). |
| Justified for V1 | No. No evidence-based trigger. |
| Reconsider in V2 | Only after quantitative profiling on target devices shows a material frame-time/GPU limitation that simpler grouping changes cannot solve; requires separate proposal/approval. |

### 4.4 Automatic visual optimisation

| Criterion | Evaluation |
|---|---|
| Potential benefit | Adaptive grouping/instance reduction based on device/size/load. |
| Implementation/maintenance complexity | Medium–high: adaptive heuristics, nondeterminism risk, logical-count/integrity verification, harder reproduction/testing, potential visual inconsistency across sessions/devices. |
| Existing evidence of real need | None. Current deterministic bounded grouping satisfies tested 10k–1M configurations; P3-WP1/P3-WP2 consistency/cleanup checks passed; no measured performance defect. |
| Justified for V1 | No. A simple deterministic V1 is preferable; automatic optimisation is premature. |
| Reconsider in V2 | After measurable device/size evidence and a defined budget; must preserve exact logical panel count and be separately approved. |

### 4.5 Existing grouped-module representation sufficiency

| Criterion | Evaluation |
|---|---|
| Potential benefit | Already bounds instance count, preserves logical count independently, supports rectangular/land_fitted/custom supplied blocks, deterministic cleanup/atomic replacement, and has tested evidence at 10k–1M within documented scope. |
| Implementation/maintenance complexity | Already implemented; low incremental complexity to retain. |
| Existing evidence of real need to replace | None; P3-WP1 and P3-WP2 accepted evidence plus P3-WP4 evaluation support sufficiency for intended short single-user demonstration. |
| Justified for V1 | Yes — retain as-is. |
| Reconsider in V2 | Only if new measured evidence demonstrates a material limitation (scale/device/multi-user/frame-time) not resolved by current grouping. |

## 5. Complexity versus Demonstrated Benefit

| Technique | Complexity | Demonstrated V1 benefit | Evidence of need | V1 decision |
|---|---|---|---|---|
| Chunking | High | None demonstrated | None | Do not implement |
| Streaming | High | None demonstrated | None | Do not implement |
| LOD | High | None demonstrated | None | Do not implement |
| Automatic visual optimisation | Medium–high | None demonstrated | None | Do not implement |
| Retain grouped-module representation | Low (already existing) | Proven bounded grouping/integrity/cleanup in tested scope | Positive evidence of sufficiency | Retain unchanged |

## 6. V1 Recommendation

**Retain the existing visual-generation architecture and grouped-module representation without additional optimisation.**

- Existing evidence supports sufficiency for the intended single-user presentation/demonstration V1 within tested configurations (10k–500k detailed baseline; P3-WP2 accepted 39/39 stress execution cases up to B4 1,000,000 on test-only 501 ha; ST-04 recovery; ST-05 30-minute session; Owner qualitative smoothness/camera responsiveness).
- No chunking, streaming, LOD or automatic optimisation should be implemented for V1; none is justified by demonstrated need, and added complexity would not improve a proven-sufficient demo scope.
- No new Studio test or benchmark is proposed: no material evidence gap blocks the V1 recommendation; unmeasured quantitative performance metrics are explicitly deferred rather than invented.

## 7. V2 Considerations

Reconsider optimisation only if future Owner-approved evidence demonstrates a material need:

- V2 expands beyond single-user demonstration or beyond tested configurations/custom UI authoring.
- Target-device quantitative profiling shows frame-time/GPU/instance limits not solved by current grouping.
- Multi-user/world-space or persistence/streaming requirements emerge.
- Any V2 optimisation must be a separate bounded proposal with measurement plan, explicit Owner approval, and logical panel count/slot integrity verification. No V1 code change is justified now.

## 8. Unmeasured Areas and Limitations

- Quantitative FPS/frame-time, rendered-frame completion, CPU/RAM/GPU profiling, exact Play Test environment/hardware: NOT MEASURED / NOT RECORDED (P3-WP1 deferred).
- Farm-specific memory and ST-05 memory comparison: NOT MEASURED; whole-session memory samples do not establish leak/no-leak or farm-only allocation.
- P3-WP2 exact per-stage instance counts beyond P3-WP1 counts: NOT RECORDED in closure summary; do not estimate/invent.
- P3-WP3 evaluation acceptance was pending at the time of this evaluation; it is now recorded as Accepted & Closed — Evaluation Only — 2 January 2027.
- P3-WP4 custom block authoring UI remains deferred/excluded; custom layout is programmatic-only in current UI.
- No multiplayer scalability, thousands-users or unlimited-stability evidence; outside V1 demonstration scope.
- Owner qualitative smoothness/camera observations are not quantified FPS.

## 9. Conclusion

Based on existing P3-WP1 to P3-WP4 evidence and current implementation inspection, the current bounded grouped-module visual architecture is sufficient for the V1 single-user presentation/demonstration purpose within the documented tested scope. **Recommendation: retain the existing architecture unchanged; do not implement chunking, streaming, LOD or automatic optimisation for V1.** No material evidence gap requires a new Studio test or benchmark.

This evaluation is **OWNER ACCEPTED & CLOSED — Evaluation Scope Only — 2 January 2027**. The existing visual-generation architecture is retained unchanged for V1; no chunking, streaming, LOD or automatic optimisation implementation is approved. No production code, settings, defaults or architecture were modified.

## 10. Unresolved Matters

- P3-WP5 Owner acceptance recorded: **OWNER ACCEPTED & CLOSED — Evaluation Scope Only — 2 January 2027**; existing visual-generation architecture retained unchanged for V1, and no chunking/streaming/LOD/automatic optimisation is approved.
- P3-WP3 evaluation status is now Accepted & Closed — Evaluation Only — 2 January 2027 (evidence used without re-running).
- Quantitative performance metrics and farm-specific memory remain deferred/not measured; V2 triggers are not yet defined/approved.
- Any decision to expand scope (custom editor, multiplayer, larger scales, V2 optimisation) requires separate explicit Owner approval and must not be inferred from this evaluation.

## References

- `docs/phase-03-wp1-performance-baseline.md`
- `docs/phase-03-wp2-stress-testing.md`
- `docs/phase-03-wp2-closure-record.md`
- `docs/phase-03-wp3-proposal.md`
- `docs/phase-03-wp3-evaluation.md`
- `docs/phase-03-wp4-custom-layout-evaluation.md`
- `src/client/FarmBuilder.luau`
- `src/shared/LayoutMath.luau`
- `src/client/ui/screens/VisualisationScreen.luau`
- `src/client/ui/AppView.luau`
- `docs/screenshots/solar-cal-roblox-visualization-04.png`
- `docs/screenshots/solar-cal-roblox-visualization-10.png`
- `docs/screenshots/solar-cal-roblox-visualization-11.png`
