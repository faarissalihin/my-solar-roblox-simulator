# Phase 3 — P3-WP1 Performance Baseline

**Status:** OWNER ACCEPTED — 1 JANUARY 2027
**Work Package:** P3-WP1 — Performance Baseline
**Date prepared:** 1 January 2027
**Phase 2 baseline commit:** `9dbbe52c619295f8a9d43a388f08beea05991ed4`
**Branch:** `review/roblox-calculator-scope-separation-20261230`

> **Owner acceptance:** P3-WP1 — Performance Baseline was accepted by the Project Owner on 1 January 2027 with the measurement limitations stated in this document. Accepted components: direct builder baseline (10k/100k/500k), UI regeneration (9/9 trials), instance consistency and cleanup, memory observations, visual and camera responsiveness. Deferred: FPS/frame-time profiling, CPU/RAM/GPU profiling, farm-specific memory, scalability beyond 500,000 panels.
>
> **Evidence status:** Owner-reported measurements are recorded for direct `FarmBuilder.build` (9/9 trials, 0 failures), end-to-end UI regeneration `post-validation Apply-to-confirmation duration` (9/9 trials, 0 failures), memory baseline/final samples, and qualitative Owner observations. Rendered-frame/FPS timings, exact Play Test hardware/environment, farm-specific memory, ViewportFrame/ScreenGui/Workspace descendant counts and raw individual direct-builder trial timings remain **NOT MEASURED / NOT RECORDED / DEFERRED**. Code-derived expectations are labelled estimates.

## Owner Acceptance Record — 1 January 2027

| Component | Decision |
|---|---|
| Direct builder — 10k, 100k, 500k | Accepted |
| UI regeneration — 9/9 trials | Accepted |
| Instance consistency and cleanup | Accepted |
| Memory observations | Accepted |
| Visual and camera responsiveness | Accepted |
| FPS/frame-time profiling | Deferred |
| CPU/RAM/GPU profiling | Deferred |
| Farm-specific memory | Deferred |
| Scalability beyond 500,000 panels | Deferred |

Phase 3 status at acceptance: **P3-WP1 Performance Baseline — Accepted**; **P3-WP2 Stress Testing — Next**; **P3-WP3 to P3-WP7 — not started**. Acceptance with stated limitations does not authorise Phase 3 optimisation/scalability work or WP2–WP7 implementation without separate Owner direction; no maximum panel count is set by this record.

## 1. Objective and Scope

Establish an evidence-based performance baseline for the accepted Phase 2 solar-farm visualisation implementation before considering any scalability optimisation. Measure:

- Initial farm generation duration.
- Farm regeneration duration after a valid configuration change.
- Actual generated model / instance counts and total relevant client/Workspace counts.
- Memory usage using reliable Roblox Studio measurement facilities.
- UI responsiveness during generation and regeneration.
- Runtime errors, warnings, failed generation and incomplete visual output.

P3-WP1 is measurement-only. It does **not** implement chunking, streaming, LOD, pooling, parallel generation, architectural redesign, performance optimisation or new dependencies. Larger uncontrolled stress tests belong to a separately defined work package and are not included.

## 2. Implementation Under Test

Inspected current working-tree implementation (working tree clean at time of inspection):

- `src/client/FarmBuilder.luau`
  - Builds `Model "SolarFarmVisual"` containing `LandBoundary` plus grouped module Parts.
  - Current bounded visual grouping constants:
    - `VisualScale = 0.02`
    - `MaxModuleColumns = 32`
    - `MaxRowBands = 24`
    - `MinCellsPerModule = 2`
    - `VisualBandGapRatio = 0.18`
    - `VisualModuleGapRatio = 0.12`
  - Returns metadata: `layoutType`, `logicalPanelCount`, `visualRepresentationCount`, `instanceCount`, `gridCapacity`, `colsMax`, `rowsMax`, `visualScale`, `worldWidth`, `worldDepth`.
  - `instanceCount` uses the existing convention `#model:GetDescendants() + 1` where the `+1` is the `Model` container itself.
- `src/shared/LayoutMath.luau`
  - Exact rational/integer grid capacity and layout slot calculations; unchanged.
  - Decides `colsMax`/`rowsMax`, layout geometry and logical allocation. Layout math work is part of generation duration and must not be separated from the measured result unless a further decomposition measurement is explicitly recorded.
- `src/client/CameraController.luau`
  - Pure camera pose state and `apply(camera)`; no measurement hooks.
- `src/client/controllers/AppController.luau`
  - `regenerateVisualisation(config, successPrefix)` calls `FarmBuilder.build(config)` in `pcall`, then `view.setVisualisationFarm(...)`, then updates status.
  - No timing instrumentation is currently present.
- `src/client/ui/screens/VisualisationScreen.luau`
  - `ViewportFrame` + `Camera` holder; `setFarm` parents model, updates info label, resets camera and destroys previous model only after successful installation.
  - The generated model is installed under `FarmViewport` in `PlayerGui`, **not** in `Workspace`; Workspace count is therefore expected to remain unchanged, but must be measured to confirm rather than assumed.
- `src/client/ui/AppView.luau`
  - Screen/navigation and views; no measurement hooks.
- `src/client/ui/screens/ConfigurationScreen.luau`
  - Seven-field configuration UI; apply/reset actions feed `AppController`.
- Temporary measurement harness (outside Rojo mappings, non-production): `tools/p3-wp1-measurement-harness.luau`

### Existing measurement points

- `FarmBuilder.build()` returns metadata counts; it does **not** return timings.
- No `os.clock`, `Stats`, MicroProfiler or memory instrumentation exists in farm generation or visualisation UI code.
- `os.clock()` appears only in `ConfigService` for the existing operational request rate limit.
- Existing Phase 2 screenshot `docs/screenshots/solar-cal-roblox-visualization-04.png` recorded the default visual result (`500000` logical panels, `736` visual representations, `738` Roblox instances); it is visual/metadata evidence only and not a timing or memory measurement.

## 3. Environment and Hardware

- **Owner-reported Roblox Studio version:** `0.751.0.7511608 (64bit)` (from Owner; screenshot `docs/screenshots/solar-cal-roblox-visualization-05.png`).
- **Operating system / OS version:** NOT RECORDED.
- **Device CPU / RAM / GPU:** NOT RECORDED.
- **Studio graphics mode/quality, display resolution/viewport dimensions:** NOT RECORDED.
- **Play Test mode/player count/plugins/session isolation/exact Play Test environment:** NOT RECORDED.
- **Owner qualitative environment observation:** 500,000-panel visualisation remained smooth; Orbit/Zoom/Reset View remained responsive after repeated regeneration (qualitative, not quantitative FPS).

Agent inspection environment: Linux agent workspace; no Roblox Studio or Luau CLI runtime available. Agent cannot collect Studio timings, memory, Workspace counts or UI responsiveness. Use a fresh Play Test session with default configuration and no leftover generated models; record the remaining environment fields above for every measurement batch.

## 4. Measurement Methodology

Status: **EXECUTED — Owner-reported evidence recorded; methodology retained for reproducibility.**

### 4.1 Test state and configurations

For each configuration, start from accepted defaults then set only the intended test values:

- `panel_rating_wp = 550`
- `land_area_ha = 400`
- `array_spacing_m = 5.0`
- `panel_azimuth_deg = 180`
- `panel_tilt_deg = 15`
- `farm_layout = "rectangular"`
- `panel_count` per Section 5.

Use a fresh Play Test session per test batch or explicitly document reset/reload state between configurations. Do not alter `PhysicalConfig`, `Validation`, `LayoutMath`, server state or financial boundaries.

### 4.2 Repetition

- Perform at least **three runs** per configuration where practical for both initial generation and regeneration.
- Record each run individually, including outliers; report median of valid runs.
- If fewer than three runs are possible or a run fails, record why and mark remaining values `NOT MEASURED` or `FAILED`; do not exclude failures silently.

### 4.3 Timing levels (to be recorded distinctly)

1. **Direct builder timing (no production code changes required):**
   - A temporary measurement harness has been prepared at `tools/p3-wp1-measurement-harness.luau` (outside Rojo mappings; not production code).
   - Owner execution: copy the harness into a temporary non-synced `LocalScript` in Roblox Studio client/Play Test context, run it, and copy the `[P3-WP1 harness]` Output lines into Section 6; remove the temporary script afterwards.
   - The harness sets only the three test `panel_count` values on top of `PhysicalConfig.Defaults`, calls `FarmBuilder.build(config)` with `os.clock()` immediately before/after, counts `#model:GetDescendants()` and metadata fields, prints each trial and median, destroys each temporary model, and yields between trials. It does not call remotes, modify server state, modify player data, or parent models anywhere.
   - **Startup readiness check:** before any measurement trial, the harness waits up to `READINESS_TIMEOUT_SECONDS = 30` for the production client's initial visualisation to complete. The observable production evidence is the existing UI hierarchy `Players.LocalPlayer.PlayerGui.MySolarSimulatorApp.Root.Content.VisualisationScreen`: a `FarmViewport` containing a `Model` named `SolarFarmVisual` and a `FarmInfo` TextLabel whose text contains `Logical panels:`. Polling uses `FindFirstChild`/`task.wait(0.1)` and does not modify production state or trigger generation.
   - Readiness prints `readiness waiting`, then `readiness READY` (with wait seconds and observed info text) or `readiness TIMEOUT` (with missing component). On timeout the harness prints `FAIL readiness not satisfied; measurement trials not started` and runs no measurement trials. Readiness wait time is excluded from `build_seconds`.
   - No fixed delay is used. The readiness check depends on current production UI hierarchy names; if the initial UI generation fails or takes longer than 30 seconds, the harness times out rather than measuring an overlapping workload.
   - It measures Lua `LayoutMath` + model/Part creation only; it excludes UI status update, ViewportFrame parenting/rendering, camera reset and server RemoteFunction round trip. End-to-end UI regeneration timing is measured separately.
   - Also record wall-clock stopwatch/screen-recording observation if available.
   - Destroy each generated test model after measuring to keep runs independent; harness destroy time is excluded from measured `build_seconds`.
2. **End-to-end UI regeneration timing + client memory (supplementary harness; no production instrumentation):**
   - A second temporary harness is prepared at `tools/p3-wp1-supplementary-measurement-harness.luau` (outside Rojo mappings; not production code). It requires Owner interaction for each trial; it does not modify production code or call remotes directly.
   - It observes existing production UI only:
     - Readiness: same 30-second readiness wait for initial `SolarFarmVisual` in `FarmViewport` and `FarmInfo` containing `Logical panels:`.
     - Start signal: `ActionBar.StatusMessage` Text changes to `Saving configuration...` when Owner performs a valid Configuration UI field Apply. This occurs inside `handleFieldSubmit` after local validation and before the server `RemoteFunction` update call.
     - End signal: `ActionBar.StatusMessage` Text changes to a non-saving result; success requires text beginning `Configuration updated.` containing the target `logical panels: <n>`, plus `FarmInfo.Text` containing `Logical panels: <n>`, a newly installed `SolarFarmVisual` Model different from the previous model, and exactly one `SolarFarmVisual` model in `FarmViewport` (previous model destroyed by production `setFarm`).
   - **Do not treat end as rendering complete:** end means model installed, FarmInfo text updated and camera/status update completed within production `setFarm`/`regenerateVisualisation`; it does not prove viewport rendering/frame presentation completion. Signal/event dispatch also adds small latency versus production internals.
   - Trial sequence per configuration (3 trials each): Trial 1 Owner sets `panel_count` to target and clicks Apply; Trial 2 sets `panel_tilt_deg = 16` and clicks Apply; Trial 3 sets `panel_tilt_deg = 15` and clicks Apply. Each trial triggers the accepted server update and full UI regeneration path. At the end of the 500,000 sequence the configuration is back to accepted defaults (`panel_count = 500000`, `panel_tilt_deg = 15`).
   - Each trial has finite timeouts (`UI_START_TIMEOUT_SECONDS = 60`, `UI_END_TIMEOUT_SECONDS = 60`); timeout/failure is reported per trial and does not abort subsequent trials/configurations; medians use valid trials only. No fixed-delay readiness fallback is used.
   - Cleanup: production `setFarm` destroys previous model; harness verifies one model remains and previous model destroyed; harness does not destroy the production current model. Stop Play Test after completion to clear in-memory server state; delete temporary script.
   - Harness memory sampling uses verified Roblox client `Stats` APIs:
     - `Stats.MemoryTrackingEnabled` checked first; if not true/unavailable, memory points print `NOT_MEASURED` (category APIs return 0 and warn when tracking disabled).
     - `Stats:GetTotalMemoryUsageMb()` — OS-reported total memory for current game session in MB; may exclude paged-out memory and differs from sum of developer memory tags.
     - `Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Instances | LuaHeap | GraphicsParts)` — category estimates when tracking is enabled.
     - Memory is sampled baseline after readiness, after each trial and after a 1-second final settle; it reflects whole client/session memory, not farm-only usage, and is not controlled for garbage collection.
   - Supplementary harness prints `[P3-WP1 ui-harness]` lines; start/end timing excludes readiness wait and includes Configuration UI submit → server update → FarmBuilder build → setFarm install/FarmInfo/camera/status; it does not include a rendered-frame completion proof.
3. **Viewport rendering/frame responsiveness:**
   - Observe camera Orbit/Zoom/Reset interaction after generation; record frame/drag responsiveness qualitatively and, where available, Studio performance statistics.
   - No automated frame-time measurement is currently exposed; this remains manual Studio observation.

### 4.4 Regeneration test

For each configuration:

1. Generate initial scene with target `panel_count`.
2. Record initial generation run results and instance counts.
3. Submit one valid configuration change (e.g., `panel_tilt_deg` 15 → 16 via Configuration UI, or another clearly recorded valid field change), allowing the accepted server-authoritative update and automatic regeneration path to complete.
4. Record regeneration duration and responsiveness.
5. Restore the original value if needed for repeat runs; record each actual change and whether it altered visual geometry.
6. Do not use invalid inputs for timing; invalid-input retention is a separate functional check.

### 4.5 Instance counting method

Record all quantities separately and never interchange them:

- **Logical panel count:** configured `panel_count`.
- **Visual representation count:** `FarmBuilder` metadata `visualRepresentationCount` (actual module Parts created in model).
- **Generated model descendants:** `#model:GetDescendants()`; include LandBoundary and module Parts.
- **Generated model instance count:** `#model:GetDescendants() + 1` per existing metadata convention (includes Model container).
- **ViewportFrame descendants:** direct count of `FarmViewport:GetDescendants()` after scene installation.
- **Relevant PlayerGui/ScreenGui descendants:** direct count of the app ScreenGui tree after installation.
- **Workspace descendant count:** `#workspace:GetDescendants()` before and after generation; report baseline, after and delta (expected farm delta 0 because farm model is mounted in ViewportFrame).
- Record actual count source/command and timestamp; do not substitute code-derived estimates for runtime counts.

### 4.6 Memory method

Verified Roblox client-side `Stats` service APIs (official Creator Hub `Stats` and `DeveloperMemoryTag` documentation):

- `Stats.MemoryTrackingEnabled` (boolean): must be checked first; when false, category memory APIs return `0` and emit warnings. The supplementary harness checks this and prints `NOT_MEASURED memory_tracking_enabled=...` if not true/unavailable.
- `Stats:GetTotalMemoryUsageMb()`: total memory for the current game session in MB as reported by the operating system; may exclude memory paged to disk and differs significantly from the sum of developer memory tags; should resemble Task Manager/Activity Monitor usage.
- `Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag)`: category estimate in MB; only valid when memory tracking is enabled. Supplementary harness samples `Instances`, `LuaHeap` and `GraphicsParts`.
- `Stats:GetMemoryCategoryNames()` / `Stats:GetMemoryUsageMbAllCategories()` require `InternalTest` capability and are NOT used by ordinary scripts/harness.
- Studio Developer Console Memory/LuauHeap panels and MicroProfiler remain valid manual Studio facilities; if MicroProfiler is enabled, memory tracking may be forced on for the next client session (per Roblox announcement).

Record:

- Exact API/panel/facility, Studio version, and whether `MemoryTrackingEnabled` was true.
- Sampling point: after readiness baseline, after each UI regeneration trial, and after a 1-second final settle.
- Values in MB; identify total OS-reported session memory versus category tag estimates.
- Limitations: whole-client/session memory not attributable solely to farm model; garbage collection/caches/editor activity affect readings; sampling granularity; category APIs return 0/warn if tracking disabled; total memory may exclude paged memory.

Do **not** use a single Lua `collectgarbage("count")` value as total memory usage. No memory value is currently measured or invented.

### 4.7 Diagnostics and Output

For every run inspect Studio Output / Developer Console for errors, warnings, failed generations and incomplete visual output. Record exact messages, timestamps and screenshots where available. Do not clear or suppress Output before recording.

## 5. Test Configurations

| Test | Logical panel count | Other fields |
|---|---:|---|
| Small | 10,000 | Accepted defaults (`land_area_ha = 400`, `array_spacing_m = 5.0`, `farm_layout = rectangular`, etc.) |
| Medium | 100,000 | Accepted defaults |
| Phase 2 accepted default | 500,000 | Accepted defaults |

No arbitrary maximum panel count is introduced and no stress/large-scale testing beyond these configurations is included.

## 6. Raw Results and Median Results

### 6.1 Direct `FarmBuilder.build` measurements (Owner-reported)

Owner-reported result (1 January 2027): `tools/p3-wp1-measurement-harness.luau` executed in Roblox Studio `0.751.0.7511608 (64bit)`: **9/9 trials, 0 failures**. Individual per-trial seconds were not supplied to the agent; only medians and verified counts are recorded below. Agent did not independently execute the harness.

| Test | Logical panels | Valid trials | Failures | Median direct build (s) | Verified instance count |
|---|---:|---:|---:|---:|---:|
| Small | 10,000 | 3/3 | 0 | 0.001046 | 130 |
| Medium | 100,000 | 3/3 | 0 | 0.005550 | 610 |
| Phase 2 default | 500,000 | 3/3 | 0 | 0.006158 | 738 |

- Raw individual trial values: **NOT RECORDED in this document** (Owner median summary only).
- Direct build timing excludes registration/readiness wait, UI status update, ViewportFrame install, camera reset, rendering and server RemoteFunction round trip.

### 6.2 End-to-end UI regeneration measurements (Owner-reported)

Owner-reported supplementary test result (Roblox Studio `0.751.0.7511608 (64bit)`): **9/9 trials passed, 0 failures**. All model counts and `FarmInfo` values matched; exactly one `SolarFarmVisual` remained after each regeneration; previous model destruction was verified on all trials.

Metric name: **`post-validation Apply-to-confirmation duration`**. This is the observed duration from the `Saving configuration...` status set after local validation/before RemoteFunction invocation to the `Configuration updated.` confirmation status after `setFarm` completed (model installed, `FarmInfo` updated, camera applied). It is **not** total user interaction time, local validation time, readiness wait or rendered-frame completion time.

| Test | Logical panels | Valid trials | Failures | Median `post-validation Apply-to-confirmation duration` (s) |
|---|---:|---:|---:|---:|
| Small | 10,000 | 3/3 | 0 | 0.069018 |
| Medium | 100,000 | 3/3 | 0 | 0.075561 |
| Phase 2 default | 500,000 | 3/3 | 0 | 0.082255 |

- Raw per-trial UI regeneration values: **NOT RECORDED in this document** (Owner median summary only).
- Interpretation (limited to the tested environment/configurations): observed medians are `0.069–0.082 s`; the direct builder medians (`0.001046–0.006158 s`) are a small fraction of the observed UI regeneration duration, and observed medians rise by about `0.013 s` from 10k to 500k. These are descriptive observations only from one environment with three trials per configuration; they do not establish general scalability, rendered-frame rate or multi-device performance.

## 7. Instance-Count Breakdown

**Code-derived expectation only — NOT a Studio runtime measurement.** Derived from current `FarmBuilder` algorithm for defaults (`land_area_ha = 400`, `array_spacing_m = 5.0`, rectangular, `colsMax = 2828`) and confirmed by static inspection; actual values must be collected in Studio.

| Test | Logical panels | Full rows | Partial-row cells | Visual row bands (incl. partial) | Expected visual module Parts | Expected model descendants (`module + land`) | Expected metadata `instanceCount` (`descendants + model`) | Owner-reported verified count |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| Small | 10,000 | 3 | 1,516 | 4 | 128 | 129 | 130 | 130 |
| Medium | 100,000 | 35 | 1,020 | 19 | 608 | 609 | 610 | 610 |
| Phase 2 default | 500,000 | 176 | 2,272 | 23 | 736 | 737 | 738 | 738 |

Owner-reported verified counts match code-derived expectations for the direct harness run. UI regeneration Owner report confirms all model counts and `FarmInfo` values matched, exactly one `SolarFarmVisual` remained and previous model destruction was verified on all 9 trials. Still NOT MEASURED / NOT RECORDED: ViewportFrame descendants, ScreenGui descendants, Workspace baseline/after/delta, per-trial intermediate memory points.

## 8. Memory Observations and Limitations

Owner-reported supplementary `Stats` measurements (baseline after readiness → final after 1-second settle):

| Metric | Baseline (MB) | Final after settle (MB) | Change (MB) |
|---|---:|---:|---:|
| Total session memory (`Stats:GetTotalMemoryUsageMb`) | 3383.211 | 3409.648 | +26.437 |
| Instances tag (`Enum.DeveloperMemoryTag.Instances`) | 109.090 | 110.089 | +0.999 |
| LuaHeap tag (`Enum.DeveloperMemoryTag.LuaHeap`) | 884.117 | 887.706 | +3.589 |
| GraphicsParts tag (`Enum.DeveloperMemoryTag.GraphicsParts`) | 0.454 | 0.509 | +0.055 |

These are **whole-client/session measurements**, not farm-specific allocations. They include the entire Roblox client/session/runtime/UI and are affected by garbage collection timing, caches and runtime activity. **No claim of a memory leak or absence of a memory leak is made from these two samples.**

API limitations (verified from official Roblox documentation): `Stats.MemoryTrackingEnabled` must be true for category APIs to return values (otherwise 0 + warning); total memory is OS-reported session memory, may exclude paged-out memory and differs from the sum of developer tags; intermediate per-trial memory samples were not supplied to this record (**NOT RECORDED**); Studio Developer Console Memory/LuauHeap and MicroProfiler manual observations were not collected (**NOT MEASURED**).

## 9. UI Responsiveness Observations

Owner-observed qualitative results (not quantitative FPS/frame-time measurements):

- The 500,000-panel visualisation remained smooth during Owner observation.
- Orbit, Zoom and Reset View remained responsive after repeated regeneration.

These are subjective Owner observations only. Quantitative FPS, frame-time, rendered-frame completion, multi-device behaviour and camera latency measurements remain **NOT MEASURED**.

## 10. Runtime Errors and Anomalies

- Direct harness Owner report: 9/9 trials, 0 failures.
- Supplementary UI trials Owner report: 9/9 trials, 0 failures; no additional warnings or errors observed during the nine UI trials.
- Full Studio Output/Developer Console screenshot/text capture for UI trials: **NOT RECORDED** in this document. Existing accepted Phase 2/WP6 visual records are prior functional acceptance evidence, not P3-WP1 performance diagnostics.

## 11. Known Measurement Limitations

- No Roblox Studio runtime, Luau CLI or performance profiler is available in the agent environment; all actual measurements require Owner interaction with Studio.
- Code-derived instance counts are deterministic estimates, not measured runtime counts; they must not be reported as measured results.
- Direct `FarmBuilder.build` timing excludes server RemoteFunction round trip, UI rendering/ViewportFrame installation and camera HUD update unless separately measured.
- The generated farm model is mounted in `PlayerGui`/ViewportFrame, not `Workspace`; Workspace instance delta is expected to be zero but must be verified.
- Memory measurements in Studio can be affected by garbage collection, caches, editor background work and sampling method; source and sampling point must be recorded.
- UI responsiveness observation is subjective Owner observation; qualitative observation and screen recordings must be labelled as such. No quantitative FPS/frame-time measurement exists.
- One Studio environment/device does not establish multi-device or scalability acceptance; performance/scalability remain unverified. CPU/RAM/GPU and exact Play Test environment are NOT RECORDED.
- Startup readiness depends on existing production UI hierarchy names (`MySolarSimulatorApp.Root.Content.VisualisationScreen.FarmViewport.SolarFarmVisual` and `FarmInfo` containing `Logical panels:`). Renaming those objects would break the harness; a 30-second finite timeout aborts measurement rather than using a fixed-delay fallback.
- Readiness confirms initial model installation and info label update only; it does not prove rendering completion, GC completion or UI responsiveness.
- `post-validation Apply-to-confirmation duration` uses `ActionBar.StatusMessage` property-change observation: start is the `Saving configuration...` status set after local validation and before RemoteFunction invocation; end is the success status set after `setFarm` completes (model installed, FarmInfo updated, camera applied). It excludes local validation before start and does not prove presented-frame/rendering completion; property signal dispatch adds small latency. Trials require Owner manual UI actions and are not automatically triggered. Raw per-trial UI timing values were not supplied (medians only).
- Memory measurements are whole-client/session-only samples at baseline and final-after-settle; total OS memory and tags cannot isolate farm-specific allocations or force GC. No memory-leak or no-leak conclusion is supported by these two samples.
- Remaining NOT MEASURED / NOT RECORDED: rendered-frame completion, quantitative FPS/frame-time, CPU/RAM/GPU/exact Play Test environment, farm-specific memory allocation, ViewportFrame/ScreenGui/Workspace descendant counts, raw individual direct-builder trial timings, intermediate per-trial memory points and full Studio Output screenshot/text evidence.

## 12. Evidence References

- Current implementation inspected in working tree at Phase 2 baseline commit `9dbbe52c619295f8a9d43a388f08beea05991ed4`:
  - `src/client/FarmBuilder.luau`
  - `src/client/FarmBuilderSelfCheck.luau`
  - `src/shared/LayoutMath.luau`
  - `src/client/CameraController.luau`
  - `src/client/controllers/AppController.luau`
  - `src/client/ui/screens/VisualisationScreen.luau`
  - `src/client/ui/AppView.luau`
  - `src/client/ui/screens/ConfigurationScreen.luau`
- Temporary measurement harnesses (non-production, outside Rojo mappings; not executed by agent):
  - `tools/p3-wp1-measurement-harness.luau` — direct builder; Owner-reported 9/9 trials valid.
  - `tools/p3-wp1-supplementary-measurement-harness.luau` — end-to-end UI regeneration and memory sampling; NOT RUN.
- Prior visual evidence (not P3-WP1 timing/memory evidence):
  - `docs/screenshots/solar-cal-roblox-visualization-01.png`
  - `docs/screenshots/solar-cal-roblox-visualization-02.png`
  - `docs/screenshots/solar-cal-roblox-visualization-03.png`
  - `docs/screenshots/solar-cal-roblox-visualization-04.png`
  - `docs/screenshots/solar-cal-roblox-visualization-05.png` (Studio environment screenshot, `0.751.0.7511608 (64bit)`)
- Roblox API references verified for memory method:
  - `https://create.roblox.com/docs/reference/engine/classes/Stats`
  - `https://create.roblox.com/docs/reference/engine/enums/DeveloperMemoryTag`
  - `https://create.roblox.com/docs/studio/optimization/memory-usage`
- Phase 2 records:
  - `docs/phase-02-verification-record.md`
  - `docs/phase-02-final-closure-review.md`
  - `docs/phase-02-post-closure-status-report.md` (still DRAFT — PENDING OWNER REVIEW; not represented as accepted)
  - `docs/wp6-targeted-visual-correction-acceptance.md`
- Direct-builder Studio evidence: Owner-reported 9/9 trials, medians 0.001046 s / 0.005550 s / 0.006158 s and verified counts 130 / 610 / 738. Raw individual trial logs not supplied to agent (**NOT RECORDED**).
- Supplementary UI/memory Studio evidence: Owner-reported 9/9 trials passed, 0 failures; medians `post-validation Apply-to-confirmation duration` 0.069018 s / 0.075561 s / 0.082255 s; all model counts and FarmInfo values matched; one SolarFarmVisual remained; previous model destruction verified all trials; memory baseline/final samples recorded in Section 8; qualitative Owner responsiveness/error observations recorded in Sections 9–10. Raw per-trial UI timings and Output screenshot/text: **NOT RECORDED**.

## 13. Findings and Recommendations

### Findings to date

- Current default 500,000-panel visual representation is a bounded grouped-module grid (736 module Parts; 738 model-tree instances by convention), not one Part per logical panel.
- No timing or memory instrumentation exists in production `FarmBuilder`, `AppController`, `VisualisationScreen`, `CameraController` or `LayoutMath`.
- Direct `FarmBuilder.build` baseline is Owner-reported complete: 9/9 trials valid, 0 failures; medians `0.001046 s` (10k), `0.005550 s` (100k), `0.006158 s` (500k); verified counts 130/610/738. This is builder work only, not UI/rendering performance.
- A non-production direct-builder harness is at `tools/p3-wp1-measurement-harness.luau`; readiness wait works via existing UI state and has been executed by Owner.
- A non-production supplementary harness is prepared at `tools/p3-wp1-supplementary-measurement-harness.luau` for end-to-end UI regeneration and `Stats` memory sampling; Owner-reported completed 9/9 UI trials with 0 failures.
- Owner-reported `post-validation Apply-to-confirmation duration` medians are `0.069018 s` (10k), `0.075561 s` (100k), `0.082255 s` (500k); direct builder medians are much smaller (`0.001046–0.006158 s`). These are descriptive observations in one environment, not scalability or rendered-frame performance proof.
- Owner-reported memory baseline→final changes are small in whole-session terms (+26.437 MB total; tags +0.999/+3.589/+0.055 MB), but measurements are not farm-specific and cannot establish presence/absence of leaks.
- Owner-observed qualitative results: 500k visualisation smooth; Orbit/Zoom/Reset responsive after repeated regeneration; no additional warnings/errors during nine UI trials. Not quantitative FPS.
- Agent environment cannot collect actual Studio measurements; a reproducible Owner-run measurement plan is documented above.
- P3-WP1 is **OWNER ACCEPTED — 1 January 2027** with the limitations stated in Sections 6–11 and the Owner Acceptance Record; FPS/frame-time profiling, CPU/RAM/GPU profiling, farm-specific memory and scalability beyond 500,000 panels remain Deferred.

### Recommended next steps

1. Preserve the accepted P3-WP1 baseline and stated limitations; do not reinterpret deferred items as measured or accepted.
2. P3-WP2 Stress Testing is recorded as Next; it requires its own approved plan/authorisation before implementation. Deferred FPS/frame-time, CPU/RAM/GPU profiling, farm-specific memory and >500k scalability remain subject to separate Owner direction.
3. Do not set an arbitrary maximum panel count; any practical limit must be derived from Owner-approved tests. Do not treat current whole-session memory or qualitative responsiveness as complete performance/scalability validation.
4. Do not begin Phase 3 optimisation/scalability work packages without separate Owner authorisation.

## 14. Collection Method Matrix

### Can be collected without production code changes (still requires Owner Studio run)

- Direct `FarmBuilder.build` generation duration using `tools/p3-wp1-measurement-harness.luau` — Owner-reported complete (9/9 trials, 0 failures).
- End-to-end UI regeneration `post-validation Apply-to-confirmation duration` and model/FarmInfo/cleanup observation using `tools/p3-wp1-supplementary-measurement-harness.luau` with Owner UI actions — Owner-reported 9/9 trials, 0 failures.
- Client memory baseline/final samples using verified `Stats.MemoryTrackingEnabled`, `Stats:GetTotalMemoryUsageMb()` and `Stats:GetMemoryUsageMbForTag(Instances | LuaHeap | GraphicsParts)` — Owner-reported in Section 8; intermediate per-trial points NOT RECORDED. Studio Developer Console Memory/LuauHeap or MicroProfiler manual observations still NOT MEASURED.
- `logicalPanelCount`, `visualRepresentationCount`, `instanceCount` metadata and model counts — Owner-reported matched on all UI trials.
- Actual model tree count via `GetDescendants()`, ViewportFrame/ScreenGui/Workspace counts via scripts/Explorer — model/cleanup checks reported; ViewportFrame/ScreenGui/Workspace descendant counts NOT MEASURED.
- Manual UI responsiveness/frame observations and Studio Output/Developer Console capture — qualitative Owner observations recorded; quantitative FPS/frame time and full Output screenshot/text NOT MEASURED/NOT RECORDED.
- Studio version recorded; OS/hardware and exact environment still NOT RECORDED.

### Requires temporary instrumentation or deeper Owner study

- Breakdown of direct build time between `LayoutMath` and Part creation (would require temporary timing split; not prepared).
- Viewport rendering/frame-time timing during camera interaction or scene replacement (Studio profiling/MicroProfiler or temporary instrumentation); manual Studio observation only.
- Frame-presentation completion proof beyond status/model info; harness end event does not guarantee rendered frame.
- Server-side internal timing/rate limiting or server memory measurements (client Stats methods report client game session context; server context would need separate Studio/script observation).

The two prepared harnesses are standalone non-production scripts outside Rojo project mappings; no production code instrumentation has been added. Any further temporary instrumentation must be minimal, separately approved/reviewed, clearly temporary, not change generation behaviour, and removed after measurement.

## 15. Acceptance Boundary Check

| Boundary | Status |
|---|---|
| Measurement methodology documented and reproducible | MET — both direct and supplementary methodologies documented and Owner-executed |
| Available test configurations have actual evidence | MET for recorded direct/UI/memory/qualitative evidence; remaining limitations explicitly listed as NOT MEASURED / NOT RECORDED in Section 11 |
| Measured values separated from estimates | MET — Owner-reported measurements, Owner-observed qualitative results and code-derived estimates are labelled separately |
| Missing measurements marked NOT MEASURED | MET |
| No unsupported performance/scalability claims | MET — none claimed |
| Phase 2 ownership boundaries unchanged | MET — no production source changed in this step |
| No financial calculations/financial-model parameters in Roblox | MET — no source changed; boundaries unchanged |
| Owner Accepted | MET — OWNER ACCEPTED — 1 January 2027 with limitations recorded |

## 16. Phase 3 Governance Note

P3-WP1 — Performance Baseline is **OWNER ACCEPTED — 1 January 2027** with the stated measurement limitations and deferred items. P3-WP2 Stress Testing is recorded as Next; P3-WP3 to P3-WP7 have not started. Acceptance does not authorise Phase 3 optimisation/scalability implementation, an arbitrary panel maximum, or Git staging/commit/push/merge/rebase/branch operations without separate Owner direction. The deferred items (FPS/frame-time profiling, CPU/RAM/GPU profiling, farm-specific memory, scalability beyond 500,000 panels) remain Deferred.
