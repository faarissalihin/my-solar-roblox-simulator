# P3-WP4 — Custom Layout Capability & Demo Readiness Evaluation

**Status:** OWNER ACCEPTED & CLOSED — EVALUATION SCOPE ONLY — 2 JANUARY 2027
**Work Package:** P3-WP4 — Custom Layout Capability & Demo Readiness Evaluation
**Evaluation date:** 2 January 2027
**Owner decision date:** 2 January 2027
**Branch:** `review/roblox-calculator-scope-separation-20261230`
**P3-WP1:** Owner Accepted — 1 January 2027
**P3-WP2:** Owner Accepted & Closed — 2 January 2027
**P3-WP3:** Accepted & Closed — Evaluation Only — 2 January 2027
**P3-WP4 Owner acceptance:** OWNER ACCEPTED & CLOSED — Evaluation Scope Only — 2 January 2027

> **Owner acceptance decision (2 January 2027):** P3-WP4 is formally accepted and closed for the **evaluation scope only**. Acceptance records the custom layout capability/demo-readiness evaluation and its stated limitations; it does not approve a custom block visual editor, UI custom block authoring, production changes, or any excluded scope (multiplayer/testing/benchmarks/chunking/streaming/LOD/optimisation). The existing production custom layout implementation is retained unchanged.
>
> **Scope compliance:** Documentation/evaluation only within the Owner's strictly limited scope. No production code, Rojo mappings, defaults, custom visual editor, panel-by-panel UI, multiplayer testing, stress tests, benchmarks, chunking, streaming, LOD, automatic optimisation or Git operations were performed. No existing evidence or harnesses were deleted.

## 1. Objective

Evaluate whether the existing custom layout implementation is sufficient for the intended short, single-user demonstration sessions, using existing implementation and evidence. Identify only material limitations; recommend retaining current implementation where sufficient.

## 2. How Custom Blocks Are Configured

Existing custom layout configuration is a **programmatic block list** passed with a config object:

- `LayoutMath.buildLayout(config, customBlocks)` accepts an optional `customBlocks` list (`src/shared/LayoutMath.luau:582`).
- Each block is a table with integer fields:
  - `a` — non-negative integer logical column origin;
  - `b` — non-negative integer logical row origin;
  - `cols` — positive integer block column count;
  - `rows` — positive integer block row count.
- Block list is a dense array; block indices follow submitted list order `0 ... B-1` (`src/shared/LayoutMath.luau:450–506`, `496–505`).
- `FarmBuilder.build(config, customBlocks)` forwards the block list to `LayoutMath.buildLayout` (`src/client/FarmBuilder.luau:171–175`).
- `PhysicalConfig` includes `custom` in the closed `farm_layout` list (`src/shared/PhysicalConfig.luau:21–27`, `96–105`).

**Current UI:** `ConfigurationScreen` renders only `farm_layout` selection buttons (`src/client/ui/screens/ConfigurationScreen.luau:186–205`); there is no block-list authoring UI. `AppController` calls `FarmBuilder.build(config)` without custom blocks (`src/client/controllers/AppController.luau:85–88`). Selecting `custom` in the UI therefore rejects with `MissingCustomBlocks` and retains the last valid scene/config.

## 3. Logical Panel Distribution and Slot Mapping

`LayoutMath.validateCustomBlocks` (`src/shared/LayoutMath.luau:422–580`):

- Validates dense block array, block count `B >= 1`, integer origins/sizes, safe integer range, bounds within `colsMax`/`rowsMax`, and no overlapping cells; touching boundaries with disjoint ranges are allowed (`514–529`).
- Authoritative block capacity is `capacity_i = cols_i × rows_i` (`492`).
- Even/remainder distribution (`534–566`):
  - `base = floor(panel_count / B)`;
  - first `panel_count mod B` blocks in ascending block-index order receive one extra panel;
  - block assignment preserved in `block.assigned` and `block.startPanelIndex`.
- `B > panel_count` permits valid zero-assigned empty blocks (`534–565`; accepted by capacity checks and skipped in visual generation).
- Per-block and aggregate capacity/overflow checks reject insufficient/overflowing arrangements (`546–565`).
- `getPanelSlot` maps assigned panels row-major within each block:
  - `localIndex = panelIndex - startPanelIndex`;
  - `localColumn = localIndex % block.cols`;
  - `localRow = floor(localIndex / block.cols)`;
  - `column = block.a + localColumn`, `row = block.b + localRow` (`src/shared/LayoutMath.luau:720–752`).

## 4. Visual Generation for Custom Blocks

`FarmBuilder.build` handles `layout.layoutType == "custom"` (`src/client/FarmBuilder.luau:205–222`):

- For each block with `assigned > 0`, calls `addOccupiedRegion` with `startColumn = block.a`, `rowOffset = block.b`, `cols = block.cols`, `panelCells = block.assigned`.
- Module Part names use `Block_<index>_Band_<n>_Module_<m>` / `Block_<index>_Row_<n>_Module_<m>` (`FarmBuilder.luau:208–211`, 139–157, 101–107).
- Block offsets/order are preserved; zero-assigned blocks produce no Parts (`207`).
- Logical panel count remains configured `panelCount`; visual modules are grouped representations only; no one-Part-per-logical-panel construction.

## 5. Logical Panel Count Preservation

Existing implementation preserves logical count:

- `totalAssigned` accumulates assigned counts and checks `totalAssigned == panelCount`, else `InconsistentPanelCount` (`src/shared/LayoutMath.luau:556–569`).
- `getPanelSlot` accepts only indexes `0 .. panelCount-1` (`679–692`).
- `FarmBuilderSelfCheck.luau:170–203` includes assertions for custom-without-blocks rejection, 3+2 assignment over two blocks, 3 grouped modules, block module panel sums, and block X/Z offsets.
- `LayoutMathSelfCheck.luau:186–322` includes custom allocation/remainder, zero-assigned blocks (`B > panel_count`), per-block rejection, overlap rejection, touching-boundary acceptance, fractional/origin/bounds/overflow/missing-block rejection.

**Evidence status note:** self-check modules define these cases; P3-WP1/P3-WP2 Owner Studio evidence did not include a valid custom-block generation scenario (P3-WP2 ST-03 included `custom_without_blocks` rejection only). No separate Studio runtime result for valid custom blocks is recorded in P3-WP1/P3-WP2 evidence; custom logic is covered by source review and existing self-check definitions. No new Studio test was run for this evaluation.

## 6. Validation and Rejection Behaviour

| Condition | Existing behaviour | Source reference |
|---|---|---|
| `farm_layout = custom` with no block list | Rejected `MissingCustomBlocks`; UI reports rejection and retains previous valid scene/config | `LayoutMath.luau:651–655`; `AppController.luau:85–104`; P3-WP2 ST-03 `custom_without_blocks` PASS |
| Empty/non-table/non-dense block list | Rejected `MissingCustomBlocks`/`InvalidBlock` | `LayoutMath.luau:445–466` |
| Non-integer/negative origins or invalid cols/rows | Rejected `InvalidBlock` | `LayoutMath.luau:474–486` |
| Unsafe integer origins/dimensions | Rejected `CapacityOverflow` | `LayoutMath.luau:487–488` |
| Block outside logical grid bounds | Rejected `BlockOutOfBounds` | `LayoutMath.luau:489–490` |
| Overlapping block cells | Rejected `BlockOverlap`; touching boundaries allowed | `LayoutMath.luau:514–529`; self-check touching case |
| Per-block capacity insufficient | Rejected `InsufficientCapacity` | `LayoutMath.luau:558–565` |
| Aggregate capacity/assigned overflow | Rejected `CapacityOverflow` | `LayoutMath.luau:546–556` |
| Total assigned count mismatch | Defensive `InconsistentPanelCount` | `LayoutMath.luau:567–569` |
| `panel_count` exceeds grid capacity | Rejected before custom processing `InsufficientCapacity` | `LayoutMath.luau:610–613` |
| Invalid blocks / rejection during visual build | No partial layout; previous scene retained | `AppController.luau:89–116`; `VisualisationScreen.luau:126–163` |

Existing P3-WP2 ST-03 rejected invalid configurations with zero failures; `custom_without_blocks` was one of the six accepted rejection cases.

## 7. Suitability Assessment for Intended Short Single-User Demo

**Core custom layout calculation, validation, distribution and visual generation are implemented and internally consistent for supplied block definitions.** With valid block lists, deterministic assignment/slot mapping and logical count preservation are enforced by the implementation.

**Material limitation:** current **UI does not provide custom block authoring**. A short single-user demo operated solely through the existing UI cannot enter custom block definitions; selecting `custom` rejects safely with `MissingCustomBlocks` and leaves the previous valid visual intact. This is a known, documented limitation (`docs/phase-02-verification-record.md` §6; `docs/phase-02-handoff-record.md` WP7-D7) and **custom block visual editor is explicitly excluded from P3-WP4 scope**.

Bounded conclusion:

- For programmatic/custom-block-supplied scenarios, existing custom layout implementation is sufficient for intended deterministic logical layout and visual grouping behaviour; no material algorithm defect was identified by inspection.
- For pure UI demonstration, custom blocks are not authorable; custom layout is not a finished UI feature. Because the custom block visual editor is explicitly excluded, this is recorded as a known demo boundary rather than a reason to change production code in this work package.
- If the Owner intends a live UI demonstration of custom blocks without code-supplied block definitions, that requires separate scope approval for block authoring UI; it is not included or implemented here.

## 8. Recommendation

- **Retain existing custom layout implementation unchanged** within the current approved scope.
- Do not add a custom block visual editor, manual panel allocation, multiplayer/stress testing, chunking/streaming/LOD, automatic optimisation or unrelated production changes.
- Document the UI custom authoring limitation clearly for demonstration planning. If a future live custom-layout UI demo is required, raise a separate bounded proposal and obtain Owner approval.
- No additional Studio test is proposed by this evaluation: existing code/self-check definitions and P3-WP2 rejection evidence cover the reviewed behaviour; a new test would be needed only if Owner requires runtime confirmation of valid custom blocks specifically, which would require a separately approved test plan because current UI cannot supply block definitions.

## 9. Assumptions and Unresolved Matters

- P3-WP2 closure evidence is Owner-accepted; exact custom-block runtime output evidence beyond `custom_without_blocks` rejection is not present in P3-WP1/P3-WP2 closure records.
- Valid custom block visual generation is covered by implementation inspection and existing self-check definitions, not by a recorded P3-WP1/P3-WP2 Studio run.
- UI block authoring is deferred/excluded; custom layout is programmatic-only in the current demo UI.
- No production code, Rojo mapping, default configuration, existing evidence or harness was modified.
- P3-WP4 Owner acceptance: **OWNER ACCEPTED & CLOSED — Evaluation Scope Only — 2 January 2027**.

## 10. References

- `src/shared/LayoutMath.luau`
- `src/shared/LayoutMathSelfCheck.luau`
- `src/client/FarmBuilder.luau`
- `src/client/FarmBuilderSelfCheck.luau`
- `src/client/ui/screens/ConfigurationScreen.luau`
- `src/client/controllers/AppController.luau`
- `src/client/ui/screens/VisualisationScreen.luau`
- `src/shared/PhysicalConfig.luau`
- `src/shared/Validation.luau`
- `docs/phase-02-prototype-first-specification.md` §6.0, §6.3, §6.4
- `docs/phase-02-verification-record.md`
- `docs/phase-02-handoff-record.md`
- `docs/phase-03-wp2-closure-record.md`
- `docs/phase-03-wp3-evaluation.md`
