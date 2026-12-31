# Phase 2 Implementation Authorisation Proposal

> **Status: AUTHORISED — 31 December 2026.** The Phase 2 specification is accepted by the Owner (`docs/phase-02-specification-owner-acceptance.md`), and full Phase 2 implementation, including the ODR-10 limited 3D visual prototype, is **AUTHORISED** by the Project Owner (`docs/phase-02-implementation-owner-authorisation.md`). Phase 3 and other out-of-scope work remain not authorised.

## Identification

- **Project:** My Solar Roblox Simulator
- **Repository:** `~/project/my-solar-roblox-simulator` (<https://github.com/faarissalihin/my-solar-roblox-simulator>)
- **Phase:** Phase 2 — Physical/Visual Configuration Contract and Validation
- **Proposal date:** 31 December 2026
- **Related branch:** `review/roblox-calculator-scope-separation-20261230`
- **Authoritative baseline:**
  - `docs/phase-02-entry-decision-record.md` (entry decisions, 31 December 2026)
  - `docs/phase-02-entry-owner-acceptance.md` (Owner acceptance of the entry decision record, 31 December 2026)
  - `docs/phase-02-initial-defaults-owner-decision.md` (Owner-approved initial defaults, 31 December 2026)
  - `docs/phase-02-prototype-first-specification.md` (Prototype-First Specification, ACCEPTED BY OWNER, 31 December 2026)
  - `docs/phase-02-specification-owner-acceptance.md` (Owner acceptance of the Phase 2 specification, 31 December 2026)
  - `docs/phase-02-implementation-owner-authorisation.md` (Owner implementation authorisation, full Phase 2 scope including ODR-10 limited 3D prototype, 31 December 2026)
  - `docs/phase-02-prototype-first-owner-decision.md` (ODR-10 Phase 2 Prototype Visual Scope Amendment and ODR-11 Controlled Prototype-First Field-Specification Gate, 31 December 2026)
  - `docs/scope-impact-report-roblox-calculator-separation.md` (30 December 2026 scope decision, with successor note)
- **Proposal status:** AUTHORISED — 31 December 2026 (full Phase 2 scope)
- **Owner-approved initial defaults status:** Recorded in `docs/phase-02-initial-defaults-owner-decision.md` (defaults only; implementation authorised separately on 31 December 2026)
- **Owner-accepted field ranges:** `panel_rating_wp` `100–1,000 Wp`; `array_spacing_m` `1.0–20.0 m` (recorded in `docs/phase-02-prototype-first-specification.md`)
- **Owner-approved scope/gate decisions:** ODR-10 limited Phase 2 3D prototype visual scope; ODR-11 Controlled Prototype-First Field-Specification Gate; separate full Phase 2 implementation authorisation recorded in `docs/phase-02-implementation-owner-authorisation.md` (31 December 2026)

## 1. Proposed objective and implementation scope

### 1.1 Objective

Establish a lightweight standalone Roblox **physical/visual configuration** foundation for the seven approved physical/visual fields: a versioned configuration contract, shared physical/visual validation, configuration UI integration, server-authoritative physical/visual configuration state, tests/verification, a **design-only** future handoff contract, and the ODR-10 limited 3D visual prototype subset (visual solar-farm generation from physical configuration, visual panel layout display, camera exploration and regeneration after valid configuration changes).

The Prototype-First Specification (`docs/phase-02-prototype-first-specification.md`, ACCEPTED BY OWNER 31 December 2026) uses Owner-approved decisions/defaults plus provisional recommendations where decisions remain outstanding. It uses only `Approved`, `Provisional`, `Deferred` and `Requires testing`. Only Owner-approved items are treated as accepted; provisional recommendations are not approved specifications.

ODR-10 includes only the listed visual prototype components in Phase 2; it does not transfer the whole Phase 3 scope. Phase 3 retains scalable generation architecture evaluation, grouped representation refinement, chunking/streaming/LOD, performance profiling/benchmarks, stress testing, instance budgets and the benchmark report. Existing Phase 2 configuration contract, validation, server-authoritative state, tests/verification record and handoff contract deliverables remain required and are not replaced by the prototype visual subset.

Phase 2 remains limited to physical/visual configuration. Roblox does not expose, edit, calculate or manage the 22 financial-model parameters, which belong exclusively to the standalone Web Solar Investment Calculator.

### 1.2 Proposed implementation scope

- Define a versioned physical/visual configuration contract and data model for the seven approved fields only.
- Implement shared pure physical/visual validation once the configuration contract, related validation rules, logical panel count integrity and data safety rules are clear, explicit, deterministic and testable per ODR-11 and implementation is authorised; clearly defined, testable, data-integrity-safe `Provisional` validation rules may be used; critical ambiguous rules must not be implemented on assumptions; non-critical visual details may remain `Provisional`.
- Integrate configuration UI for approved physical/visual fields only, after the Controlled Prototype-First Gate requirements and implementation authorisation are satisfied.
- Implement server-authoritative accepted physical/visual configuration state with minimal remote interaction and validation/rate/size limits, if required by the approved design.
- Implement only the ODR-10 limited visual prototype subset: visual generation from physical/visual configuration, visual panel layout display, camera exploration and regeneration after valid configuration changes.
- Retain all existing Phase 2 deliverables: configuration contract, validation, server-authoritative state, tests/verification record and design-only handoff contract.
- Add tests/assert-based self-checks for shared physical/visual logic and record verification honestly, including what cannot be verified in the agent environment.
- Document the future physical/visual handoff contract at design level only.
- Record approved field definitions, classifications and implementation status in the appropriate documentation without inventing specifications or treating provisional recommendations as `Approved`.

### 1.3 Optional item

- `derived_visual_capacity_mwp` remains **optional** and conditional on sufficiently clear field definitions (Owner-approved or clearly defined testable prototype rules under ODR-11). It is not a mandatory deliverable or mandatory prototype criterion and must be labelled as a derived visual estimate, not a financial assessment result or calculator-owned `capacity_mwp`.

## 2. Approved physical/visual configuration fields

The original six-field proposal is amended to seven fields. `panel_orientation` is replaced by two independent fields: `panel_azimuth_deg` and `panel_tilt_deg`.

| Field | Approved definition direction | Owner-approved initial default | Remaining detailed specification |
|---|---|---|---|
| `panel_count` | Integer; unit is number of panels | `500000` | Exact minimum, maximum and UI limit pending; prototype proposal whole number, minimum 1, no fixed maximum before performance testing — `Provisional` |
| `panel_rating_wp` | Panel rating in Wp | `550` | Owner-accepted range `100–1,000 Wp` (`Approved`); precision, increment and validation details pending/`Provisional` |
| `land_area_ha` | Land area in hectares | `400` (400 ha = 4,000,000 m² = 4 km²) | Decimal precision and maximum pending; prototype proposal minimum 0.001 ha, maximum later — `Provisional` |
| `array_spacing_m` | Array spacing in metres; horizontal distance between equivalent reference points on two adjacent panel rows (row pitch), not the clear physical gap | `5.0` | Owner-accepted range `1.0–20.0 m` (`Approved`); precision, increment and validation details pending/`Provisional` |
| `panel_azimuth_deg` | Panel/array azimuth in degrees | `180` | Angle convention and validation detail pending; prototype proposal integer 0–359° with clockwise-from-north convention — `Provisional` |
| `panel_tilt_deg` | Panel tilt in degrees | `15` | Validation detail pending; prototype proposal integer 0–90° — `Provisional` |
| `farm_layout` | Solar farm layout pattern; closed option list: `rectangular` (standard rectangular layout), `land_fitted` (automatic panel layout within land boundary), `custom` (user determines number and position of layout blocks) | `rectangular` (standard rectangular land area; system automatically generates length and width) | Option list is `Approved` closed list; prototype validation rules/constraints and custom/overflow logic remain `Provisional`/`Deferred`/`Requires testing` |

`panel_azimuth_deg` and `panel_tilt_deg` represent different geometric properties and must be specified and validated independently.

The initial defaults are Owner-approved as simplified visual simulator defaults, not engineering specifications or validated real-world solar-farm design parameters. The `farm_layout` option list is approved as a closed list (`rectangular`, `land_fitted`, `custom`). `docs/phase-02-prototype-first-specification.md` records provisional prototype recommendations for remaining details; they are not Owner-approved specifications except for the explicitly Owner-accepted `panel_rating_wp` and `array_spacing_m` ranges.

## 3. Proposed deliverables

### 3.1 Versioned configuration contract

A versioned, physical/visual-only configuration contract/data model for the seven approved fields, with internal technical placeholders/constants only where the approved scope permits. It must not contain financial-model parameters, financial registry snapshots, financial defaults/ranges or financial cross-field rules.

### 3.2 Shared physical/visual validation

Pure shared validation logic for the seven Owner-approved physical/visual fields only. Related implementation begins only after configuration contract, related validation rules, logical panel count integrity and data safety rules are clear, explicit, deterministic and testable per ODR-11 and implementation is authorised; clearly defined, testable, data-integrity-safe `Provisional` validation rules may be used, critical ambiguous rules must not be assumed, and non-critical visual details may remain `Provisional`. Validation must reject missing required physical fields, invalid types/non-finite values, out-of-range values, unknown fields and invalid permitted values/enums where applicable, with clear field-level errors.

### 3.3 Configuration UI

Configuration UI integration for Owner-approved physical/visual fields only, with read-only metadata/value-only editing/category-field grouping as approved, explicit error/empty/invalid/reset states where applicable, and no financial-model parameter editor. Actual editing/validation requires configuration contract, related validation rules, logical panel count integrity and data safety rules clear, explicit, deterministic and testable per ODR-11 plus implementation authorisation; clearly defined/testable/data-integrity-safe `Provisional` validation rules may be used; critical ambiguous rules must not be assumed; non-critical visual details may remain `Provisional`.

### 3.4 Server-authoritative configuration state

Server-authoritative accepted physical/visual configuration state, including last-valid retention on invalid submission, validation/rate/size limits on any minimal remote surface, and reset to the Owner-approved initial physical defaults. No persistence/DataStore, financial state or financial-model parameters.

### 3.5 Tests and verification record

Tests/assert-based self-checks for shared physical/visual contract and validation logic, static/source checks, ownership-boundary checks confirming no 22 financial-model parameters are managed in Roblox, and a Phase 2 verification record stating what was actually run and what remains manual/Studio-dependent. Phase 1 deferred items remain NOT VERIFIED and are not silently marked passed.

### 3.6 Design-only future handoff contract

Documentation/design of the future optional physical/visual handoff contract distinguishing Roblox-originated physical/visual data, optional approved derived values, calculator-owned financial parameters, calculator defaults/user-entered financial inputs, validation/review/explicit confirmation, and contract version/provenance. Receiving data must never automatically execute a financial calculation. This deliverable includes no transport, API, backend, authentication or calculator-side implementation.

### 3.7 Limited 3D visual prototype subset (ODR-10)

The ODR-10 Phase 2 prototype visual scope includes only visual generation from physical/visual configuration, visual panel layout display, camera exploration and regeneration after valid configuration changes. It does not replace Phase 2 contract, validation, server-authoritative state, tests/verification record or handoff design deliverables. Full scalable Phase 3 generation evaluation, chunking/streaming/LOD, stress testing, instance budgets and benchmark report remain Phase 3 work.

## 4. Explicit exclusions

Phase 2 implementation authorisation does **not** include:

- Management, exposure, editing, calculation or validation of the 22 financial-model parameters in Roblox.
- Any financial calculation engine, financial result display, financial defaults or financial parameter registry/snapshot/editor in Roblox.
- Mapping `derived_visual_capacity_mwp` to calculator `capacity_mwp`; any such mapping is excluded and requires separate Owner approval and must never silently overwrite calculator-owned values.
- API, backend, authentication, transport or calculator-side receiving/prefill/confirmation implementation.
- Changes to the Web Solar Investment Calculator repository (`~/project/my-solar-invt-cal`).
- Placeholder-only UI as a Phase 2 deliverable.
- Mandatory `derived_visual_capacity_mwp`; it remains optional unless the Owner explicitly approves it as mandatory.
- Automatic or background data transfer, automatic calculation on receipt, or silent overwrite of calculator assumptions/`capacity_mwp`.
- Persistence, DataStore, multiplayer or analytics.
- The remainder of Phase 3 scope beyond the ODR-10 limited prototype visual components (scalable generation evaluation, chunking/streaming/LOD, stress testing and performance benchmark report).

## 5. Acceptance criteria by deliverable

### 5.1 Versioned configuration contract

- Defines and versions only the seven Owner-approved physical/visual fields.
- Contains no 22 financial-model parameters, financial registry snapshot, financial defaults/ranges or financial-parameter validation.
- Uses the Owner-approved initial defaults in `docs/phase-02-initial-defaults-owner-decision.md`, Owner-accepted `panel_rating_wp`/`array_spacing_m` ranges and approved closed `farm_layout` list; clear critical contract/validation/integrity/data-safety rules per ODR-11; non-critical visual recommendations remain `Provisional` and are not presented as `Approved`.
- Internal technical placeholders remain design/data-model scaffolding only and do not automatically create placeholder-only UI.

### 5.2 Shared physical/visual validation

- Implemented only after the configuration contract, related validation rules, logical panel count integrity and data safety rules are clear, explicit, deterministic and testable per ODR-11 and implementation is authorised; clearly defined/testable/data-integrity-safe `Provisional` validation rules may be used; critical ambiguous rules must not be assumed; non-critical visual details may remain `Provisional`.
- Shared pure validation is used by client feedback and authoritative server validation.
- Rejects missing required physical fields, invalid type/non-finite values, out-of-range values, unknown fields and invalid permitted values/enums where applicable, with clear field-level errors.
- Contains no financial-parameter or cross-field financial rules.
- Has tests/assert-based self-checks that actually run and are reported.

### 5.3 Configuration UI

- Displays only Owner-approved physical/visual fields with read-only metadata and permitted value-only editing.
- Provides explicit invalid/loading/empty/error/reset states as applicable, using the Owner-approved initial defaults for reset once implementation is authorised.
- Contains no financial-model parameter editor, financial defaults, financial values or financial result displays.
- Does not add placeholder-only UI as a Phase 2 deliverable.
- Client UI constraints are presentation hints only; shared validation remains authoritative.

### 5.4 Server-authoritative configuration state

- Server is authoritative for accepted physical/visual configuration state only.
- Re-validates client physical/visual payloads; applies payload size/type/rate limits; retains last valid physical/visual configuration on invalid submission.
- Supports reset to the Owner-approved initial physical defaults.
- Contains no persistence/DataStore, financial state or calculator-owned financial-model parameters.

### 5.5 Tests and verification record

- Records actual commands/results, environment and what was not verified.
- Confirms ownership-boundary checks: no 22 financial-model parameters or financial registry snapshot/editor/validation in Roblox.
- Phase 1 deferred items remain NOT VERIFIED/deferred and are not represented as completed tests.
- Manual Studio checks are documented as required where the agent environment cannot run Roblox Studio.

### 5.6 Design-only future handoff contract

- Documentation distinguishes physical/visual data originating from Roblox, optional approved derived values, calculator-owned financial parameters, calculator defaults/user-entered financial inputs, validation/review/explicit confirmation, and contract version/provenance.
- States physical data is prefill candidates only; receiving data never automatically executes a calculation.
- Contains no API endpoint, HTTP/JSON transport, authentication, backend, calculator-side implementation or actual data transfer.
- Does not map `derived_visual_capacity_mwp` to calculator `capacity_mwp` without separate Owner approval.

### 5.7 Optional derived visual capacity

- If implemented, uses `derived_visual_capacity_mwp = panel_count × panel_rating_wp / 1,000,000` only after `panel_count`/`panel_rating_wp` definitions are sufficiently clear (Owner-approved or clearly defined testable prototype rules under ODR-11).
- Clearly labelled as a derived visual estimate, not a financial assessment result, and distinct from calculator-owned `capacity_mwp`.
- Remains optional unless the Owner explicitly approves it as mandatory; it is **not** a mandatory prototype acceptance criterion.
- Never automatically maps to calculator-owned `capacity_mwp`.

### 5.8 Limited 3D visual prototype subset (ODR-10)

- Visual solar-farm generation from physical/visual configuration is available; basic visual panel layout display and camera exploration are available.
- Valid configuration changes can regenerate the view; invalid changes, invalid custom positions or insufficient capacity reject the new layout, retain last valid configuration/scene and display clear error; no partial layout shown as complete.
- Logical panel count integrity is mandatory: every successful layout represents all logical panels and never silently reduces `panel_count`; grouped visual representation allowed; no one Roblox object per logical panel required.
- Deterministic `Provisional` geometry/capacity model in `docs/phase-02-prototype-first-specification.md` §6.0 is used: `A = land_area_ha × 10,000`, 2:1 land `L = sqrt(2A)`, `W = sqrt(A/2)` for display/visual transforms; normative exact rational/integer grid-boundary definitions `C_max = max{C∈Z>=0:(C×p_w)^2 <= 2A}` and `R_max = max{R∈Z>=0:(R×s)^2 <= A/2}` using exact decimal/rational inputs (approximate sqrt/floating division must not determine acceptance; any alternative arithmetic method conforming only if mathematically proven to return exactly the same `C_max`/`R_max` as the normative exact inequalities for every valid input (smaller conservative capacity non-conforming; approximate methods must refine/verify to exact maximum; no conservative undercount or implementation-specific reduction); no positive epsilon); logical column pitch `p_w = 1.0 m` (not physical panel width), logical row pitch `s = array_spacing_m`; authoritative integer `cols_max`/`rows_max`; integer indices validated before deriving visual coordinates; `rectangular` uses `cols=min(panel_count, cols_max)`, `rows=ceil(panel_count/cols)` and rejects overflow (`cols_max < 1 or rows_max < 1`); `land_fitted` uses full `cols_max × rows_max` grid and rejects `panel_count > grid_capacity`; `rectangular` and `land_fitted` may produce identical slot coordinates on rectangular land (Owner-confirmed `Provisional` behavior; distinct semantic purposes retained; no artificial visual difference required); `custom` requires positive integer `B >= 1` and submitted block-list order, uses single global grid-aligned integer cell blocks (`a_i,b_i,cols_i,rows_i`), disjoint cell ranges (touching boundaries allowed), authoritative `capacity_i = cols_i × rows_i` only (floor expression only algebraic equivalence), even/remainder distribution in ascending block-index order, `B > panel_count` permitted provisionally with valid zero-assigned empty blocks, rejects non-grid-aligned/overlapping-cell/invalid blocks or insufficient per-block/total capacity; current-session active in-memory configuration preserves block order on regeneration (`Provisional`), changing `B` creates new submitted list/allocation with prior indices not implicitly retained; UI close/reopen with lost in-memory state, configuration reload semantics, cross-session persistence and DataStore/other persistence mechanism are `Deferred`/outside Phase 2 prototype scope. Panels map to unique slots row-major deterministically (`c = k mod cols`, `r = floor(k/cols)`), unused slots empty, identical inputs regenerate identical mapping; visual Roblox object size/scale/grouping ratio must not alter logical capacity/slot positions/`panel_count`. These geometry/rejection rules are `Provisional` where not Owner-decided and must be deterministic/testable; logical panel count integrity is mandatory; `rectangular` wide/shallow shape using `cols_max` remains `Provisional` for visual review.
- The 1:1000 grouping ratio is illustrative only and not a pass/fail criterion; actual visual representation counts and performance outcomes require Studio testing and are reported honestly.
- `derived_visual_capacity_mwp` remains optional and not a mandatory prototype criterion; never mapped automatically to `capacity_mwp`.
- No financial calculations occur in Roblox; `derived_visual_capacity_mwp` is optional and never mapped automatically to `capacity_mwp`.
- Phase 3 scalable generation evaluation, benchmarking and remaining Phase 3 deliverables are not claimed as completed by this prototype subset.

## 6. Dependencies and Owner approval gates

### 6.1 Dependencies

- Accepted Phase 1 baseline (`docs/phase-01-owner-acceptance.md`) with deferred items preserved.
- Accepted Phase 2 entry decision record and Owner acceptance record (`docs/phase-02-entry-decision-record.md`, `docs/phase-02-entry-owner-acceptance.md`).
- Recorded Owner decisions ODR-10 (limited Phase 2 prototype visual scope) and ODR-11 (Controlled Prototype-First Field-Specification Gate) in `docs/phase-02-prototype-first-owner-decision.md`.
- Owner-approved initial defaults, closed `farm_layout` option list and Owner-accepted `panel_rating_wp`/`array_spacing_m` ranges.
- Clear, explicit, deterministic and testable configuration contract, related validation rules, logical panel count integrity and data safety rules per ODR-11 before related implementation begins; `Provisional` validation rules allowed only if clearly defined/testable/data-integrity safe; critical ambiguous rules not assumed; non-critical visual details may remain `Provisional`.
- Recorded separate explicit Owner decision authorising Phase 2 implementation (`docs/phase-02-implementation-owner-authorisation.md`, 31 December 2026), covering the full Phase 2 scope including the ODR-10 limited 3D visual prototype.
- Owner decision on test execution mechanism/tooling if automated Luau testing requires anything beyond existing approved mechanisms; no unapproved tools/frameworks/dependencies.
- Roblox Studio manual verification remains Owner-environment dependent.

### 6.2 Owner approval gates

1. **Controlled Prototype-First Gate (ODR-11):** configuration contract, related validation rules, logical panel count integrity and data safety rules must be clear, explicit, deterministic and testable before related implementation begins. Not all visual details need final specification before prototype; non-critical visual details may remain `Provisional`. `Provisional` validation rules may be used if clearly defined, testable and data-integrity safe; critical ambiguous rules must not be implemented on assumptions. `Provisional` means temporary defined rule (not vague/free), is not `Approved`, and remains reviewable after prototype evaluation. Changes to Owner decisions, contract or data integrity require appropriate Owner approval.
2. **Contract/validation design gate:** physical/visual configuration contract and validation design are reviewed/finalised consistent with the Controlled Prototype-First Gate.
3. **Phase 2 implementation authorisation gate (blocking):** satisfied by the separate explicit Owner implementation authorisation recorded in `docs/phase-02-implementation-owner-authorisation.md` (31 December 2026), covering full Phase 2 scope including the ODR-10 limited 3D visual prototype; Phase 3 and other out-of-scope work remain not authorised. ODR-10 and ODR-11 are not implementation authorisation by themselves.
4. **Optional derived-capacity gate:** if `derived_visual_capacity_mwp` is implemented, confirm the approved field definitions make it possible and keep it clearly labelled as optional/derived; it is not a mandatory prototype criterion.
5. **Any `capacity_mwp` mapping:** excluded and requires separate explicit Owner approval before any work.
6. **Tooling gate:** any dependency/test framework/tool not already approved requires separate Owner approval.

## 7. Outstanding field specifications and provisional/deferred/testing items

The Owner-approved initial defaults, closed `farm_layout` option list and Owner-accepted ranges for `panel_rating_wp` (`100–1,000 Wp`) and `array_spacing_m` (`1.0–20.0 m`) are recorded in `docs/phase-02-initial-defaults-owner-decision.md` and `docs/phase-02-prototype-first-specification.md`. They do not approve technical limits or validation rules except where explicitly accepted.

The following remain non-Approved and must not be invented or mislabelled:

| Item | Status / remaining detail |
|---|---|
| `panel_count` | `Provisional`: whole number, minimum 1, no fixed maximum before performance testing; exact limits/UI cap not Owner-approved |
| `panel_rating_wp` | Range `100–1,000 Wp` `Approved`; precision, increment and validation details `Provisional`/`Requires testing` as applicable |
| `land_area_ha` | `Provisional`: minimum 0.001 ha, maximum later; decimal precision/range not Owner-approved |
| `array_spacing_m` | Range `1.0–20.0 m` `Approved`; precision, increment and validation details `Provisional`/`Requires testing` as applicable |
| `panel_azimuth_deg` | `Provisional`: integer 0–359° and clockwise-from-north convention; not Owner-approved |
| `panel_tilt_deg` | `Provisional`: integer 0–90°; not Owner-approved |
| `farm_layout` | Closed list `Approved`: `rectangular`, `land_fitted`, `custom`; validation constraints, exact rational/integer grid-boundary rule, fit/overflow rules, custom block placement/order/remainder rules and current-session in-memory order preservation `Provisional`; arbitrary per-block counts/final validation rules/UI close-reopen-reload semantics/cross-session persistence/DataStore `Deferred` (persistence outside Phase 2 prototype); practical max custom blocks/performance limits `Requires testing` |
| Land aspect ratio 2:1, visual panel dimensions, visual grouping ratio | `Provisional`; 1:1000 grouping is illustrative only, actual representation counts `Requires testing` |
| Derived visual capacity | Optional; not a mandatory prototype criterion; never automatically mapped to `capacity_mwp` |

Critical configuration contract, related validation, logical panel count integrity and data safety rules must be clear, explicit, deterministic and testable before related implementation begins per ODR-11; non-critical visual details may remain provisional for the prototype. `Provisional` validation rules are temporary defined rules with testable outcomes that do not compromise data integrity and are not `Approved`; they may be used in the prototype, subject to the recorded implementation authorisation (`docs/phase-02-implementation-owner-authorisation.md`, 31 December 2026, full Phase 2 scope), but do not constitute automatic permission to implement and remain reviewable after prototype review. Final undecided validation rules are `Deferred` and require Owner approval before replacing prototype rules or final acceptance; critical ambiguous rules must not be implemented on assumptions.

## 8. Owner approval section

> **The Project Owner recorded implementation authorisation in `docs/phase-02-implementation-owner-authorisation.md` on 31 December 2026. This section records the resulting approval state.**

- **Owner implementation-authorisation decision:** AUTHORISED — full Phase 2 scope including the ODR-10 limited 3D visual prototype
- **Decision date:** 31 December 2026
- **Approved scope / amendments:** As recorded in `docs/phase-02-implementation-owner-authorisation.md` and this proposal; no amendments beyond the accepted specification and stated exclusions
- **Conditions / required changes before implementation:** ODR-10/ODR-11 remain in force; `Provisional`/`Deferred`/`Requires testing` classifications unchanged; ODR-11 gate and tooling gate apply; Phase 3, API/backend/calculator integration, financial calculations in Roblox and ODR changes remain outside authorisation
- **Authorised implementation start:** 31 December 2026 within authorised Phase 2 scope, subject to separate Owner direction for out-of-scope work
- **Owner acknowledgement:** Recorded in `docs/phase-02-implementation-owner-authorisation.md` on 31 December 2026

Approval recorded in `docs/phase-02-implementation-owner-authorisation.md` authorises only the approved Phase 2 implementation scope (including only the ODR-10 limited prototype visual components) and does not authorise remaining Phase 3 scalable generation/benchmark work, API/backend/authentication/transport, financial calculations in Roblox or any change to the Web Solar Investment Calculator repository.
