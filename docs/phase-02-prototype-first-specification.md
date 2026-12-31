# My Solar Roblox Simulator
# Phase 2 — Prototype-First Specification

**Document status:** PROPOSED — FOR OWNER REVIEW

**Implementation status:** NOT AUTHORISED

**Governance decisions recorded:** ODR-10 and ODR-11, 31 December 2026 (`docs/phase-02-prototype-first-owner-decision.md`)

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

### 6.1 `rectangular`

The default layout.

- Generates a regular rectangular solar-farm arrangement.
- Uses the rectangular land boundary.
- Distributes visual panel representations in an orderly pattern.
- Uses the configured spacing and panel orientation.
- Required layout footprint is compared with the available land boundary. If all configured logical panels cannot fit, the layout must be rejected with a clear warning/message rather than silently truncating `panel_count` or displaying a partial layout; the last valid configuration/scene is retained. This rejection behaviour is a `Provisional` prototype rule; exact overflow diagnostics/visual scaling remain `Provisional` and any performance impact is `Requires testing`.

### 6.2 `land_fitted`

Automatically arranges panels within the available rectangular land boundary.

Temporary (`Provisional`) implementation recommendations:

- Use flat land only.
- Generate rows and columns automatically.
- Keep all visual representations inside the land boundary.
- Do not use complex terrain, slope or elevation calculations.
- Leftover space may remain empty only after all logical panels have been successfully placed. If the land cannot fit all logical panels, reject the layout with a clear message and retain the last valid scene; do not display a partial layout as complete.

The initial implementation may use a simple grid-based fitting algorithm with defined, testable behaviour. This algorithm remains `Provisional`; it does not need sophisticated land optimisation.

### 6.3 `custom`

Allows the user to specify multiple layout blocks using simple UI controls.

Temporary (`Provisional`) implementation recommendations:

- The user selects the number of blocks.
- The user selects the position of each block through simple controls.
- The system distributes the logical panel count evenly between blocks.
- For `N` logical panels across `B` blocks, each block receives `floor(N / B)` logical panels. The remainder `N mod B` is assigned one panel at a time to the first `r` blocks in block-index order, for the initial prototype.
- Blocks may therefore differ by at most one logical panel under this provisional even-distribution rule. Arbitrary per-block custom counts are `Deferred`.
- Block size/placement controls and block sizing rules remain `Provisional`, but must define a deterministic, testable block capacity.
- Total block capacity must accommodate all distributed logical panels. If block positions are invalid or total capacity is insufficient for all logical panels, reject the layout with a clear message and retain the last valid scene; do not silently reduce or drop logical panels.
- Shared panel spacing and orientation apply across the layout.

Example:

For 500,000 logical panels across 10 blocks:

\[
500,000 \div 10 = 50,000
\]

Each block represents 50,000 logical panels.

The remainder distribution rule is `Provisional` and may be refined after Owner visual review. There is no arbitrary maximum of 20 blocks; the practical maximum number of custom blocks is `Requires testing`.

### 6.4 Invalid block positions

For the initial prototype (`Provisional` validation constraints):

- Blocks must remain within the land boundary.
- Blocks must not overlap.
- Invalid positions should produce a clear message.
- The system should reject an invalid arrangement rather than silently changing the user's intended positions.
- If total block capacity cannot accommodate all logical panels, reject the layout and retain the last valid scene; never present a partial or silently reduced layout as complete.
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
3. The three `farm_layout` options can be selected and each demonstrates its defined behaviour:
   - `rectangular` rejects layouts where all configured panels cannot fit within the land boundary.
   - `land_fitted` places all logical panels inside the boundary; leftover space remains empty only after all panels are placed, otherwise the layout is rejected.
   - `custom` distributes panels evenly with remainder rule, rejects invalid block positions and rejects insufficient total block capacity.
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
| Initial layout-generation algorithms (`rectangular` fit, `land_fitted`, `custom` remainder/placement rules) | `Provisional` |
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
- This gate does not remove Owner control over scope and implementation; a separate explicit implementation authorisation is still required.

## 14. Implementation governance

This specification does not itself authorise implementation.

Recorded Owner governance decisions (31 December 2026):
- **ODR-10 — Phase 2 Prototype Visual Scope Amendment** (`docs/phase-02-prototype-first-owner-decision.md`): limited 3D visual prototype components included in Phase 2; remaining Phase 3 work retained.
- **ODR-11 — Controlled Prototype-First Field-Specification Gate** (`docs/phase-02-prototype-first-owner-decision.md`): critical contract/validation/integrity/data-safety rules clear; non-critical visual details may remain provisional; provisional is not approved; Owner decisions/contract/integrity changes require approval; Owner control over scope and implementation retained.

The project remains:

**Phase 2: PROPOSED — NOT AUTHORISED**

The next governance steps are:

1. Owner reviews and accepts or amends this specification.
2. Any material scope or product-boundary changes are recorded.
3. A separate explicit implementation authorisation is obtained.
4. Only then may the approved Phase 2 implementation begin.

No changes to `main`, no unapproved calculator changes and no unapproved integration work are implied by this document.

---

**End of document**
