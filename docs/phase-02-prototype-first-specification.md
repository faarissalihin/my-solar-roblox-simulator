# My Solar Roblox Simulator
# Phase 2 — Prototype-First Specification

**Document status:** ACCEPTED BY OWNER — 31 December 2026 (`docs/phase-02-specification-owner-acceptance.md`)

**Implementation status:** AUTHORISED — 31 December 2026 (`docs/phase-02-implementation-owner-authorisation.md`)

**Phase 2 status:** SPECIFICATION ACCEPTED — IMPLEMENTATION AUTHORISED

**Governance decisions recorded:** ODR-10 and ODR-11, 31 December 2026 (`docs/phase-02-prototype-first-owner-decision.md`); Owner specification acceptance 31 December 2026 (`docs/phase-02-specification-owner-acceptance.md`); Owner implementation authorisation 31 December 2026 (`docs/phase-02-implementation-owner-authorisation.md`)

**Date:** 31 December 2026

**Repository:** `faarissalihin/my-solar-roblox-simulator`

---

## 1. Purpose

Phase 2 adopts a Prototype-First approach.

The objective is to produce an initial, usable Roblox solar-farm configuration prototype so the Owner can see, explore and evaluate the visual result before investing time in detailed technical specifications.

The prototype will use:
- Decisions already approved by the Owner.
- Initial defaults already accepted by the Owner.
- Temporary technical recommendations proposed by ChatGPT where decisions are still outstanding.
- Simple algorithms appropriate for an initial visual simulator.

Temporary recommendations may be revised after the Owner evaluates the prototype.

The Controlled Prototype-First Gate (ODR-11) requires the configuration contract, related validation rules, logical panel count integrity and data safety rules to be clear, explicit, deterministic and testable before related implementation begins, while allowing non-critical visual details to remain provisional. `Provisional` validation rules may be used if their behaviour is clearly defined, testable and does not compromise data integrity; critical ambiguous rules must not be implemented on assumptions. `Provisional` means a temporary defined rule, not a vague rule, and is not Owner-approved (`Approved`). See `docs/phase-02-prototype-first-owner-decision.md` §3.4.

This document is not intended to define a complete engineering-grade solar-farm design system.

## 2. Product boundary

Roblox is responsible only for physical and visual solar-farm configuration.

The following boundaries remain unchanged:

1. Roblox manages the seven approved physical/visual configuration fields.
2. The standalone Web Solar Investment Calculator remains responsible for all 22 financial-model parameters.
3. The Python engine remains the sole financial calculation authority.
4. Roblox must not implement a second financial calculation engine.
5. Integration between Roblox and the calculator remains optional and user-initiated.
6. No API, backend, authentication, database or calculator-repository changes are included in this Phase 2 specification.
7. Receiving or preparing configuration data must never automatically execute a financial calculation.

### 2.1 Phase 2/Phase 3 boundary (ODR-10)

The Project Owner approved the inclusion of a limited **3D solar-farm visual prototype** in Phase 2 through ODR-10 (`docs/phase-02-prototype-first-owner-decision.md`):

- Visual solar-farm generation from physical/visual configuration.
- Visual display of panel layout.
- Camera exploration of the solar farm.
- Regeneration of the view after valid configuration changes.

This does **not** transfer the whole Phase 3 scope to Phase 2. Phase 2 retains its configuration contract, shared validation, configuration UI, server-authoritative configuration state, tests/verification record and design-only handoff contract deliverables. Phase 3 retains its remaining work: scalable generation architecture evaluation (for example server/client execution evaluation), grouped representation refinement, spatial chunking/streaming/LOD, performance profiling and reproducible benchmarks, stress testing, instance budgets, measured frame times and the Phase 3 benchmark report.

## 3. Initial configuration fields

The prototype uses the following seven fields.

| Field | Description | Initial default |
|---|---|---:|
| `panel_count` | Number of logical solar panels | 500,000 |
| `panel_rating_wp` | Nominal rating per panel | 550 Wp |
| `land_area_ha` | Total land area | 400 ha |
| `array_spacing_m` | Horizontal distance between equivalent reference points on adjacent panel rows (row pitch) | 5.0 m |
| `panel_azimuth_deg` | Panel direction | 180° |
| `panel_tilt_deg` | Panel inclination | 15° |
| `farm_layout` | Solar-farm arrangement | `rectangular` |

These defaults have already been accepted by the Owner. They are initial simulator values, not validated real-world engineering specifications.

### 3.1 Initial numeric validation proposals and status

The following table distinguishes accepted ranges from temporary recommendations.

| Field | Initial validation proposal | Status |
|---|---|---|
| `panel_count` | Whole number, minimum 1; no fixed maximum before performance testing | Provisional |
| `panel_rating_wp` | 100–1,000 Wp | Approved (Owner-accepted range) |
| `land_area_ha` | Minimum 0.001 ha; maximum determined later | Provisional |
| `array_spacing_m` | 1.0–20.0 m | Approved (Owner-accepted range) |
| `panel_azimuth_deg` | Integer, 0–359° | Provisional |
| `panel_tilt_deg` | Integer, 0–90° | Provisional |

Only `Approved`, `Provisional`, `Deferred` and `Requires testing` are used as decision/recommendation statuses. The accepted ranges do not automatically approve every proposed precision, increment or validation detail.

For the initial prototype, use straightforward input validation and clear error messages. Avoid building a complicated validation framework unless testing demonstrates that it is needed.

## 4. Land geometry

### 4.1 Land shape

**Owner-approved:** The land uses a standard rectangular shape.

The system automatically determines its length and width from `land_area_ha`.

### 4.2 Temporary aspect-ratio recommendation

**Provisional recommendation:** Use a 2:1 length-to-width ratio for the initial prototype.

For the default land area of 400 hectares:

- Total area: 4,000,000 m².
- Approximate length: 2,828.4 m.
- Approximate width: 1,414.2 m.

The calculation is:

\[
L = \sqrt{2A}
\]

\[
W = \sqrt{\frac{A}{2}}
\]

Where:
- \(A\) is the land area in square metres.
- \(L\) is the land length.
- \(W\) is the land width.

This is a convenient visual starting point, not a mandatory real-world land shape. The exact land aspect ratio remains `Provisional`.

### 4.3 Roblox scene scale

The Roblox scene does not need to reproduce every physical metre at a 1:1 scale.

A consistent visual scale factor is a `Provisional` implementation recommendation to keep large solar farms manageable and navigable.

The logical dimensions and land area must remain accurate in the configuration data even if the 3D scene is visually scaled down.

## 5. Solar-panel visual representation

### 5.1 Logical panels versus visual objects

The simulator must distinguish three quantities:

1. **Logical panel count:** The exact configured number of panels.
2. **Visual representations:** Grouped visual units representing multiple logical panels.
3. **Roblox instances:** Actual Parts, Models or other objects created in the Roblox environment.

These quantities are not interchangeable.

The simulator must preserve the exact `panel_count`, regardless of how many visual objects are used. Logical panel count integrity is mandatory:

- `panel_count` must never be reduced silently.
- Every logical panel must be represented in a layout reported as successful.
- Grouped visual representation is allowed without changing logical panel count.
- If a layout is invalid or spatial capacity is insufficient, new generation must be rejected with a clear message.
- The last valid scene must be retained.
- A partial result must not be presented as a complete layout.

### 5.2 Representation method

**Provisional recommendation:** Use grouped or procedural panel representations.

For example, a group of panels may be displayed as one visual array segment rather than creating an individual Roblox object for every panel.

A ratio such as 1 visual object per 1,000 logical panels is only an illustrative example and is **not** a pass/fail criterion. The actual number of visual representations must be determined through testing based on visual quality and performance. The exact visual grouping ratio remains `Provisional`; actual representation counts and performance outcomes are `Requires testing`.

### 5.3 Panel dimensions

The system determines a standard visual panel size.

No additional user-configurable panel-dimension field is introduced.

Detailed visual panel dimensions are a `Provisional` recommendation; the initial prototype does not need engineering-accurate panel dimensions.

## 6. Farm layout options

The Owner has approved a closed list of three layout options.

### 6.0 Provisional deterministic geometry and capacity model (`Provisional`)

The following formulas and reference constants are `Provisional` prototype rules, not Owner-approved engineering specifications. They must be deterministic and testable; implementation must not substitute different assumptions without updating this specification.

**Inputs and land geometry**

- `A = land_area_ha × 10,000` (land area in m²).
- With the `Provisional` 2:1 land aspect ratio: `L = sqrt(2A)` (east-west length) and `W = sqrt(A/2)` (north-south width), in metres.
- `p_w = 1.0 m` is the `Provisional` **logical column pitch** between slot centres along a row. It is not a physical panel width or panel footprint. Actual visual panel-object dimensions are separate `Provisional` visual details and must not change logical capacity or slot positions.
- `s = array_spacing_m` is the **logical row pitch** (Owner-accepted range `1.0–20.0 m`, default `5.0 m`). It is the horizontal distance between equivalent reference points on adjacent logical panel rows, not a physical clear gap between panels.
- `p_w` and `s` alone determine logical slot positions and logical capacity. Roblox visual-object size, visual scale, and grouping ratio must never increase or reduce reported logical capacity or cause the system to report panels that were not placed.
- Coordinates use one global origin `(0, 0)` at the south-west land corner: `x` along length `[0, L]`, `y` along width `[0, W]`.
- Grid column `c` and row `r` have logical cell centres `x_c = (c + 0.5) × p_w` and `y_r = (r + 0.5) × s` in global land coordinates.
- Capacity geometry is computed in logical metres; any visual scale factor is applied afterwards without changing logical dimensions/capacity.
- For the initial prototype, azimuth/tilt affect visual representation orientation only and do not change the logical cell-capacity formula; coupling orientation to capacity is `Deferred`.

**Exact rational/integer boundary rule (`Provisional`, normative)**

- Configured decimal values (`land_area_ha`, `array_spacing_m`) are converted from their decimal configuration representation to exact rational numbers (for example integer numerator/denominator pairs; `p_w = 1.0 m` is exact). `A = land_area_ha × 10,000` is an exact rational value.
- For positive exact rational/decimal inputs, define the authoritative integer grid dimensions exactly as:
  - `C_max = max{ C ∈ Z>=0 : (C × p_w)^2 <= 2A }`
  - `R_max = max{ R ∈ Z>=0 : (R × s)^2 <= A/2 }`
- The squared rational/integer comparisons above are the normative method for grid-boundary decisions. Exact rational/integer arithmetic derived from decimal configuration inputs is normative; approximate square roots and floating-point division must not determine grid-boundary acceptance.
- `cols_max = C_max` and `rows_max = R_max` remain authoritative integer values. Once determined, `c`, `r`, `a_i`, `b_i`, `cols_i`, `rows_i` are integer indices/counts validated before any visual coordinate is derived.
- Any alternative arithmetic method is conforming only if it is mathematically proven to return exactly the same maximum integer values `C_max` and `R_max` as the normative exact rational/integer inequalities for every valid input. A method that returns a smaller but conservative capacity is non-conforming. An approximate method must refine or verify its result until the exact maximum integer is established; if it cannot establish the exact result, it must not silently substitute a smaller capacity and claim conformity. No positive epsilon, unproven rounding adjustment, conservative undercount or implementation-specific capacity reduction is permitted. Exact rational/integer conformity remains the normative requirement regardless of native numeric support or platform limitations; no particular programming language, library, precision threshold or implementation mechanism is prescribed.
- Validate every integer slot against integer grid bounds (`0 <= c < cols_max`, `0 <= r < rows_max`; for custom blocks `0 <= a_i`, `0 <= b_i`, `a_i + cols_i <= cols_max`, `b_i + rows_i <= rows_max`) before deriving `x`/`y`. No accepted slot may exceed the integer grid boundaries.
- `L` and `W` from the square-root formulas may be used for display/visual transforms only; approximate values never determine grid-boundary acceptance. Visual transforms/scaling must not change logical grid capacity.
- Custom block capacity is defined exclusively as `capacity_i = cols_i × rows_i` using authoritative integer cell counts. The expression `floor(w_i / p_w) × floor(h_i / s)` is only an algebraic equivalence for exact grid-aligned dimensions and is not the authoritative capacity calculation.
- No arbitrary precision threshold or new maximum land-area value is introduced by this rule; existing Owner-approved defaults/ranges and the provisional `land_area_ha` minimum/maximum status remain unchanged.

**Common deterministic slot-mapping rule (row-major)**

For all layouts, logical panels are assigned to unique logical slots in deterministic **row-major** order: fill columns from left to right within a row, then move to the next row. For a grid region with `C` columns and a local panel index `k = 0, 1, ..., N-1`:

- `c_local = k mod C`
- `r_local = floor(k / C)`
- For a region with origin `(x_0, y_0)`, slot centre is `x = x_0 + (c_local + 0.5) × p_w`, `y = y_0 + (r_local + 0.5) × s`; in global coordinates this equals `(c_global + 0.5) × p_w`, `(r_global + 0.5) × s`.
- Each logical panel receives exactly one unique slot; unused slots remain empty.
- Panel index-to-slot mapping is stable: regenerating with identical input produces the same mapping and positions.

**Grid capacities**

- `cols_max = C_max` as defined by the exact squared rational/integer boundary rule above.
- `rows_max = R_max` as defined by the exact squared rational/integer boundary rule above.
- `grid_capacity = cols_max × rows_max` using authoritative integer counts.
- If `cols_max < 1` or `rows_max < 1` or `panel_count > grid_capacity`, reject the layout with a clear error; do not truncate `panel_count` or display a partial layout.
- Any alternative arithmetic method is conforming only if it is mathematically proven to return exactly the same `C_max` and `R_max` as the normative exact inequalities for every valid input; a smaller conservative capacity or implementation-specific reduction is non-conforming. An approximate method must refine or verify until the exact maximum integer is established, and if it cannot establish the exact result it must not claim conformity by returning a smaller capacity.

**Per-layout deterministic rules**

- **`rectangular`:** `cols = min(panel_count, cols_max)`, `rows = ceil(panel_count / cols)`. Require `rows <= rows_max`; otherwise reject. Validate integer column/row indices `0 <= c < cols`, `0 <= r < rows` before deriving coordinates. Place panels row-major in the first `panel_count` cells using `cols` columns and `rows` rows; unused cells in the final row remain empty. Using `cols_max` columns produces a wide, shallow rectangular arrangement for the default 500,000 panels (for example 2,828 columns × 177 rows at default inputs); this shape is `Provisional` and will be evaluated visually through the prototype. Any alternative balanced row/column shape is `Deferred`.
- **`land_fitted`:** use `cols = cols_max`, `rows = rows_max`, and capacity `grid_capacity`. Reject if `panel_count > grid_capacity`. Validate integer indices `0 <= c < cols_max`, `0 <= r < rows_max`. Place panels row-major in the first `panel_count` cells of the full grid; unused cells may remain empty only after all logical panels are placed.
- **`custom`:** `B` must be a positive integer (`B >= 1`); reject `B <= 0` or non-integer `B`. Block indices follow the submitted block-list order (`i = 0 ... B-1`). In the current active in-memory configuration within the current Roblox session, regeneration with the same configuration preserves that submitted block order and deterministic remainder allocation (`Provisional` prototype behavior). Changing `B` creates a new submitted block list and a new deterministic allocation; previous block indices are not implicitly retained. UI close/reopen when in-memory state is lost, configuration reload semantics, persistence across Roblox application sessions, and DataStore or any other persistence mechanism are `Deferred`/outside Phase 2 prototype scope and are not implied as supported. Each block `i` is an axis-aligned rectangle `[x_i, x_i + w_i] × [y_i, y_i + h_i]` fully inside `[0, L] × [0, W]`. Blocks must be aligned to the single global logical grid: `x_i = a_i × p_w`, `w_i = cols_i × p_w`, `y_i = b_i × s`, `h_i = rows_i × s` for non-negative integers `a_i`, `b_i` and positive integers `cols_i >= 1`, `rows_i >= 1`, with `a_i + cols_i <= cols_max` and `b_i + rows_i <= rows_max`. Non-grid-aligned blocks reject. Every block, including a zero-assigned block, must pass coordinate, dimension, alignment and boundary validation. Blocks occupy integer cell ranges `{a_i .. a_i + cols_i - 1} × {b_i .. b_i + rows_i - 1}`; cell ranges must be disjoint. Adjacent blocks may touch on a boundary (for example `a_j = a_i + cols_i` or `b_j = b_i + rows_i`) but must not share any cell. Because all blocks share the global lattice, slots across block boundaries keep the same `p_w`/`s` pitch; no off-grid shift or overlapping slot is allowed. Custom block capacity is exclusively `capacity_i = cols_i × rows_i` using authoritative integer cell counts; `floor(w_i / p_w) × floor(h_i / s)` is only an algebraic equivalence for exact grid-aligned dimensions, not the authoritative calculation. Total capacity is `Σ capacity_i`. Distribution uses the existing formula: `base = floor(panel_count / B)`, `r = panel_count mod B`; assign `base + 1` logical panels to each of the first `r` blocks in ascending block-index order and `base` to remaining blocks. `B > panel_count` is permitted provisionally; zero-assigned blocks remain valid empty blocks if geometry is valid and do not contribute to logical panel count. Require every block's assigned count `<= capacity_i`; otherwise reject. Validate integer indices before coordinate derivation; within each block, `k_i = 0 .. assigned_i - 1` maps row-major in the block's own `cols_i` columns: `c_local = k_i mod cols_i`, `r_local = floor(k_i / cols_i)`, with integer indices `0 <= a_i + c_local < cols_max`, `0 <= b_i + r_local < rows_max`; global slot centre `x = (a_i + c_local + 0.5) × p_w`, `y = (b_i + r_local + 0.5) × s`. Arbitrary per-block panel counts remain `Deferred`.

**Permitted equivalence of `rectangular` and `land_fitted` (Owner-confirmed `Provisional` behavior)**

The Owner agrees that in the initial prototype, `rectangular` and `land_fitted` may produce identical panel arrangements when both operate on rectangular land:

- Identical panel slot coordinates are permitted; neither layout is required to produce visually different coordinates.
- Each layout retains its distinct semantic purpose (`rectangular`: standard rectangular layout; `land_fitted`: automatic layout fitted within land boundary) even when their slot-generation output coincides for rectangular land.
- Identical inputs and the same rectangular land grid must produce deterministic mappings; no alternative algorithm may be invented merely to force different visual output.
- This is recorded as a `Provisional` prototype behavior; it does not amend ODR-10, ODR-11 or any prior Owner-approved decision.

**Common rejection and integrity behaviour**

- Invalid/out-of-bounds/non-grid-aligned/overlapping-cell blocks, `B <= 0` or non-integer `B`, insufficient per-block or total capacity, non-positive dimensions or invalid inputs reject the new layout with a clear message.
- The last valid configuration/scene is retained; no partial layout is presented as complete.
- All logical panels are represented exactly once in a successful layout; zero-assigned blocks contain no logical panels; visual grouping may reduce Roblox instance count but must not change logical capacity or `panel_count`.
- `p_w` and `s` are logical pitches, not physical visual object dimensions; changing visual Roblox object size/scale or grouping ratio must not alter logical slot positions, logical capacity or reported `panel_count`.
- All boundary decisions use the normative exact rational/integer squared inequalities above, or an alternative method proven to return exactly the same maximum integers `C_max` and `R_max`; no hidden rounding, conservative undercount, unproven rounding adjustment or silent clamping is allowed.

### 6.1 `rectangular`

The default layout.

- Generates a regular rectangular solar-farm arrangement.
- Uses the rectangular land boundary.
- Distributes visual panel representations in an orderly pattern.
- Uses the configured spacing and panel orientation.
- Capacity and placement follow the deterministic rules in §6.0. If all configured logical panels cannot fit, the layout must be rejected with a clear warning/message rather than silently truncating `panel_count` or displaying a partial layout; the last valid configuration/scene is retained. This rejection behaviour is a `Provisional` prototype rule; exact overflow diagnostics/visual scaling remain `Provisional` and any performance impact is `Requires testing`.
- `rectangular` retains its semantic purpose as the default standard rectangular arrangement; on rectangular land its slot coordinates may coincide with `land_fitted` (Owner-confirmed `Provisional` behavior, §6.0).

### 6.2 `land_fitted`

Automatically arranges panels within the available rectangular land boundary.

Temporary (`Provisional`) implementation recommendations:

- Use flat land only.
- Generate rows and columns automatically.
- Keep all visual representations inside the land boundary.
- Do not use complex terrain, slope or elevation calculations.
- Capacity and placement follow the deterministic full-grid rules in §6.0. Leftover space may remain empty only after all logical panels have been successfully placed. If the land cannot fit all logical panels, reject the layout with a clear message and retain the last valid scene; do not display a partial layout as complete.

The initial implementation uses the simple grid-based fitting algorithm in §6.0 with defined, testable behaviour. This algorithm remains `Provisional`; it does not need sophisticated land optimisation. `land_fitted` retains its semantic purpose as automatic boundary-fitted layout; on rectangular land its slot coordinates may coincide with `rectangular` (Owner-confirmed `Provisional` behavior, §6.0).

### 6.3 `custom`

Allows the user to specify multiple layout blocks using simple UI controls.

Temporary (`Provisional`) implementation recommendations:

- The user selects a positive integer number of blocks `B >= 1`; reject `B <= 0` or non-integer `B`.
- Block indices follow the submitted block-list order (`0 ... B-1`). Within the current active in-memory configuration of the current Roblox session, regenerating with the same configuration preserves that order and deterministic remainder allocation (`Provisional` prototype behavior). Changing `B` creates a new submitted block list and a new deterministic allocation; previous block indices are not implicitly retained.
- UI close/reopen when in-memory state is lost, configuration reload semantics, persistence across Roblox application sessions, and DataStore or any other persistence mechanism are `Deferred`/outside Phase 2 prototype scope; no such persistence or reload support is implied.
- The user selects the position and size of each block through simple controls, subject to the global-grid alignment rules in §6.0.
- The system distributes the logical panel count evenly between blocks.
- For `N` logical panels across `B` blocks, each block receives `floor(N / B)` logical panels. The remainder `N mod B` is assigned one panel at a time to the first `r` blocks in ascending block-index order, for the initial prototype.
- Blocks may therefore differ by at most one logical panel under this provisional even-distribution rule. Arbitrary per-block custom counts are `Deferred`.
- `B > panel_count` is permitted provisionally; zero-assigned blocks remain valid empty blocks if their coordinate, dimension, alignment and boundary validation passes, and do not contribute to logical panel count. All logical panels must still be represented exactly once.
- Block size/placement controls and block sizing rules remain `Provisional`, but authoritative block capacity is `capacity_i = cols_i × rows_i` using the integer cell counts from §6.0; the floor expression is only an algebraic equivalence for exact grid-aligned dimensions.
- Total and per-block capacity must accommodate all distributed logical panels using §6.0. If block positions are invalid or total/per-block capacity is insufficient for all logical panels, reject the layout with a clear message and retain the last valid scene; do not silently reduce or drop logical panels.
- Shared panel spacing and orientation apply across the layout.

Example:

For 500,000 logical panels across 10 blocks, assuming every block has `capacity_i >= 50,000` (otherwise the layout is rejected under §6.0):

\[
500,000 \div 10 = 50,000
\]

Each block represents 50,000 logical panels.

The remainder distribution rule is `Provisional` and may be refined after Owner visual review. There is no arbitrary maximum of 20 blocks; the practical maximum number of custom blocks is `Requires testing`.

### 6.4 Invalid block positions

For the initial prototype (`Provisional` validation constraints):

- Blocks must remain within the land boundary and align to the global logical grid.
- Blocks must not overlap cells; touching boundaries with disjoint cell ranges is allowed.
- Invalid positions should produce a clear message.
- The system should reject an invalid arrangement rather than silently changing the user's intended positions.
- If per-block or total block capacity cannot accommodate all logical panels, reject the layout and retain the last valid scene; never present a partial or silently reduced layout as complete.
- Invalid changes or failed generation must retain the last valid configuration/scene and display a clear error (existing NFR-007 requirement).

A sophisticated automatic block-packing algorithm is not required.

## 7. Panel orientation

The following conventions are `Provisional` recommendations, not Owner-approved specifications.

### 7.1 Azimuth

| Value | Direction |
|---:|---|
| 0° | North |
| 90° | East |
| 180° | South |
| 270° | West |

Angles increase clockwise from north.

### 7.2 Tilt

| Value | Meaning |
|---:|---|
| 0° | Horizontal |
| 15° | Slight inclination |
| 45° | Medium inclination |
| 90° | Vertical |

The initial prototype should make changes to azimuth and tilt visible in the panel arrangement.

These conventions are provisional and may be refined after visual review.

## 8. Derived visual information

The simulator may display estimated installed DC capacity derived from the visual configuration:

\[
C_{\text{visual}} =
\frac{N \times P}{1,000,000}
\]

Where:
- \(N\) = logical panel count.
- \(P\) = panel rating in Wp.
- \(C_{\text{visual}}\) = derived capacity in MWp.

For the initial defaults:

\[
C_{\text{visual}} =
\frac{500,000 \times 550}{1,000,000}
= 275\text{ MWp}
\]

The displayed field must be named `derived_visual_capacity_mwp`.

It is **optional** and is not a mandatory prototype acceptance criterion. If displayed, it must not silently overwrite or automatically map to the calculator's `capacity_mwp`. This is a simple derivation for visual configuration, not a financial calculation.

## 9. Initial prototype functionality

The initial prototype should provide the following user experience:

1. Open the existing Roblox simulator interface.
2. View the solar-farm configuration screen.
3. View and edit the seven configuration fields.
4. Select one of the three `farm_layout` options.
5. Trigger solar-farm generation.
6. Explore the generated farm using the camera.
7. Change configuration values and regenerate the scene.
8. View basic configuration information, including logical panel count; optionally display `derived_visual_capacity_mwp` where implemented (optional, not a mandatory prototype criterion).

The prototype should prioritise a working visual experience over a large number of secondary features.

## 10. Performance and scalability

The simulator must support the logical representation of at least 500,000 panels.

This does not mean that 500,000 individual Roblox objects must be created or rendered.

Performance-related decisions will be based on actual Roblox Studio tests and are classified `Requires testing`. The 1:1000 grouping ratio is only an illustrative example, not a pass/fail threshold; the actual number of visual representations must be determined through testing.

The prototype should record, where practical:

- Logical panel count.
- Number of visual representations.
- Number of Roblox instances.
- Whether the scene can be generated successfully.
- Whether the user can navigate the scene comfortably.

No untested performance limit or device compatibility claim should be presented as verified.

If a configuration is too demanding, the simulator should use a simpler visual representation or provide a clear warning rather than crash.

## 11. Explicit exclusions

The initial prototype does not include:

- Hourly solar irradiation or weather simulation.
- Real electrical-energy production simulation.
- Financial calculations such as IRR, NPV, LCOE or cash flow.
- A new financial parameter registry in Roblox.
- Battery or energy-storage configuration.
- Complex terrain, slopes or topographic modelling.
- Manual placement of every individual panel.
- Freeform 3D/CAD layout editing.
- Production backend, database or API integration.
- Automatic financial calculation after configuration generation.

These features may be considered separately if there is a justified future requirement.

## 12. Prototype acceptance criteria

The initial prototype can be presented to the Owner for review when:

1. The seven configuration fields are available.
2. The accepted initial defaults are loaded correctly.
3. The three `farm_layout` options can be selected and each demonstrates its defined deterministic behaviour under §6.0:
   - `rectangular` applies `cols = min(panel_count, cols_max)`, `rows = ceil(panel_count / cols)` and rejects if `rows > rows_max` or `cols_max < 1 OR rows_max < 1`.
   - `land_fitted` uses full `cols_max × rows_max` grid, rejects if `panel_count > grid_capacity`, and leaves leftover cells empty only after all panels are placed.
   - `rectangular` and `land_fitted` may produce identical slot coordinates on rectangular land (`Provisional` Owner-confirmed equivalence); each still retains its own semantic purpose and deterministic mapping requirement.
   - `custom` applies even/remainder distribution in submitted block-list order, the single global grid alignment/coordinate rules in §6.0 (axis-aligned integer cell ranges; touching boundaries allowed only with disjoint cell ranges), rejects `B <= 0`/non-integer `B`, non-grid-aligned/out-of-bounds/overlapping-cell blocks, rejects zero available capacity for a non-zero assigned block, rejects any block where assigned count exceeds authoritative `capacity_i = cols_i × rows_i`, and rejects insufficient per-block or total capacity; zero-assigned blocks are permitted as valid empty blocks if their geometry passes validation and do not contribute to logical panel count.
4. The system can generate a visible solar-farm arrangement.
5. The Owner can explore the generated environment.
6. Changing configuration values produces an observable change where applicable.
7. The logical panel count remains accurate even when visual representations are grouped; a layout reported as successful represents all logical panels and never silently reduces or drops `panel_count`.
8. No individual Roblox object is required for every logical panel.
9. The application does not perform financial calculations.
10. No unverified performance claim is made.
11. Invalid configuration changes, invalid block positions or failed/insufficient-capacity generation reject the new layout, retain the last valid configuration/scene and display a clear error; no partial layout is displayed as complete.
12. `derived_visual_capacity_mwp` is not required for acceptance; if implemented it is clearly labelled as a derived visual estimate and never mapped automatically to calculator `capacity_mwp`.
13. Prototype validation rules that are `Provisional` have clearly defined, deterministic and testable outcomes and do not compromise logical panel count integrity or data safety; critical ambiguous rules are not implemented on assumptions.
14. Logical slot selection follows the row-major mapping in §6.0; each logical panel has one unique slot, unused slots remain empty, and identical inputs regenerate the same panel-index-to-slot mapping. Grid-boundary decisions use the normative exact rational/integer squared inequalities, or an alternative arithmetic method mathematically proven to return exactly the same maximum `C_max` and `R_max` for every valid input (a smaller conservative capacity is non-conforming; approximate methods must refine or verify until the exact maximum integer is established); `cols_max`, `rows_max`, `cols_i`, `rows_i` are authoritative integers and custom capacity is exclusively `cols_i × rows_i`. `p_w` and `s` are logical pitches only; changing visual Roblox object size/scale or grouping ratio does not change logical capacity or reported `panel_count`. Current-session active-configuration block order is preserved; UI close/reopen/reload/cross-session persistence remains `Deferred`/outside Phase 2 scope.
15. `rectangular` shape using `cols_max` (wide/shallow at default inputs) remains `Provisional` for visual review; any alternative balanced shape is not implemented as Approved.

The Owner's visual review will determine whether further refinement is necessary.

## 13. Decision classification

For clarity, all decisions and recommendations in this document use only these four official statuses:

| Classification | Meaning |
|---|---|
| `Approved` | Explicitly accepted by the Owner |
| `Provisional` | Temporary recommendation for the initial prototype; not Owner-approved and may be revised after visual review |
| `Deferred` | Can be decided after the Owner reviews the prototype |
| `Requires testing` | Cannot be confirmed without Roblox Studio testing |

The following matters remain non-Approved:

| Matter | Status |
|---|---|
| Exact land aspect ratio (including the 2:1 recommendation) | `Provisional` |
| Detailed visual panel dimensions | `Provisional` |
| Initial layout-generation algorithms (`rectangular` full-width row-major shape, `land_fitted`, `custom` global-grid alignment/row-major placement/remainder rules) | `Provisional` |
| Permitted identical slot coordinates for `rectangular` and `land_fitted` on rectangular land (distinct semantic purposes retained) | `Provisional` (Owner-confirmed prototype behavior) |
| Orientation-to-capacity coupling | `Deferred` |
| Custom block input validation rules (positive integer `B`, submitted-list order, zero-assigned empty blocks) | `Provisional` |
| Current-session in-memory custom block order preservation and deterministic regeneration | `Provisional` |
| UI close/reopen with lost in-memory state, configuration reload semantics, cross-session persistence, DataStore or other persistence mechanism | `Deferred` / outside Phase 2 prototype scope |
| Alternative balanced `rectangular` row/column shape | `Deferred` |
| Exact visual grouping ratio (1:1000 is illustrative only) | `Provisional` |
| Arbitrary per-block custom panel counts | `Deferred` |
| Final input precision and validation rules | `Deferred` (prototype rules are `Provisional` only if clearly defined, deterministic, testable and data-integrity safe) |
| Practical maximum number of custom blocks | `Requires testing` |
| Actual visual representation counts, performance limits and target-device behaviour | `Requires testing` |

### 13.1 Controlled Prototype-First Gate (ODR-11)

- Configuration contract, related validation rules, logical panel count integrity and data safety rules must be clear, explicit, deterministic and testable before related implementation begins.
- Not every visual detail needs to be a final specification before a prototype; non-critical visual details may remain `Provisional`.
- `Provisional` validation rules may be used in the prototype if their behaviour is clearly defined, has testable outcomes and does not compromise data integrity.
- Critical rules that remain ambiguous must not be implemented based on assumptions.
- `Provisional` means a temporary rule defined for prototype purposes, not a vague or freely interpretable rule.
- `Provisional` recommendations are not Owner decisions and must not be labelled or treated as `Approved`; they remain reviewable after the Owner evaluates the prototype.
- Changes to Owner decisions, the configuration contract or data integrity still require appropriate Owner approval.
- This gate does not remove Owner control over scope and implementation; a separate explicit implementation authorisation is required. Full Phase 2 implementation authorisation is recorded in `docs/phase-02-implementation-owner-authorisation.md` (31 December 2026); Phase 3 remains not authorised.

## 14. Implementation governance

This specification does not itself authorise implementation.

Recorded Owner governance decisions (31 December 2026):
- **ODR-10 — Phase 2 Prototype Visual Scope Amendment** (`docs/phase-02-prototype-first-owner-decision.md`): limited 3D visual prototype components included in Phase 2; remaining Phase 3 work retained.
- **ODR-11 — Controlled Prototype-First Field-Specification Gate** (`docs/phase-02-prototype-first-owner-decision.md`): critical contract/validation/integrity/data-safety rules clear; non-critical visual details may remain provisional; provisional is not approved; Owner decisions/contract/integrity changes require approval; Owner control over scope and implementation retained.

The Project Owner accepted this specification on 31 December 2026 (`docs/phase-02-specification-owner-acceptance.md`) and separately authorised full Phase 2 implementation, including the ODR-10 limited 3D visual prototype, on 31 December 2026 (`docs/phase-02-implementation-owner-authorisation.md`). Specification acceptance does not reclassify `Provisional`, `Deferred` or `Requires testing` items as `Approved`. The implementation authorisation does not authorise Phase 3 or other out-of-scope work.

The project status is:

**Phase 2: SPECIFICATION ACCEPTED — IMPLEMENTATION AUTHORISED**

The next governance steps are:

1. Any material scope or product-boundary changes are recorded and require Owner approval.
2. Implementation proceeds within the authorised Phase 2 scope and retains the recorded `Provisional`, `Deferred` and `Requires testing` classifications and ODR-11 gate.
3. Phase 3 or other out-of-scope work requires separate explicit Owner authorisation.

No changes to `main`, no unapproved calculator changes and no unapproved integration work are implied by this document.

---

**End of document**
