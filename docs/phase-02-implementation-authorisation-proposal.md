# Phase 2 Implementation Authorisation Proposal

> **Status: DRAFT — NOT AUTHORISED.** This proposal does not authorise Phase 2 implementation. Phase 2 remains **PROPOSED — NOT AUTHORISED** until a separate explicit Project Owner approval is recorded.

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
  - `docs/scope-impact-report-roblox-calculator-separation.md` (30 December 2026 scope decision, with successor note)
- **Proposal status:** DRAFT — NOT AUTHORISED
- **Owner-approved initial defaults status:** Recorded in `docs/phase-02-initial-defaults-owner-decision.md` (defaults only; implementation not authorised)

## 1. Proposed objective and implementation scope

### 1.1 Objective

Establish a lightweight standalone Roblox **physical/visual configuration** foundation for the seven approved physical/visual fields: a versioned configuration contract, shared physical/visual validation, configuration UI integration, server-authoritative physical/visual configuration state, tests/verification, and a **design-only** future handoff contract.

Phase 2 remains limited to physical/visual configuration. Roblox does not expose, edit, calculate or manage the 22 financial-model parameters, which belong exclusively to the standalone Web Solar Investment Calculator.

### 1.2 Proposed implementation scope

- Define a versioned physical/visual configuration contract and data model for the seven approved fields only.
- Implement shared pure physical/visual validation once the detailed field specifications are Owner-approved.
- Integrate configuration UI for approved physical/visual fields only, after the field-specification gate is satisfied.
- Implement server-authoritative accepted physical/visual configuration state with minimal remote interaction and validation/rate/size limits, if required by the approved design.
- Add tests/assert-based self-checks for shared physical/visual logic and record verification honestly, including what cannot be verified in the agent environment.
- Document the future physical/visual handoff contract at design level only.
- Record approved field definitions and implementation status in the appropriate documentation without inventing specifications.

### 1.3 Optional item

- `derived_visual_capacity_mwp` remains **optional** and conditional on Owner-approved field definitions. It is not a mandatory deliverable and must be labelled as a derived visual estimate, not a financial assessment result or calculator-owned `capacity_mwp`.

## 2. Approved physical/visual configuration fields

The original six-field proposal is amended to seven fields. `panel_orientation` is replaced by two independent fields: `panel_azimuth_deg` and `panel_tilt_deg`.

| Field | Approved definition direction | Owner-approved initial default | Remaining detailed specification |
|---|---|---|---|
| `panel_count` | Integer; unit is number of panels | `500000` | Exact minimum, maximum and UI limit pending |
| `panel_rating_wp` | Panel rating in Wp | `550` | Exact valid range pending |
| `land_area_ha` | Land area in hectares | `400` (400 ha = 4,000,000 m² = 4 km²) | Decimal precision and valid range pending |
| `array_spacing_m` | Array spacing in metres; horizontal distance between equivalent reference points on two adjacent panel rows (row pitch), not the clear physical gap | `5.0` | Valid range pending |
| `panel_azimuth_deg` | Panel/array azimuth in degrees | `180` | Angle convention and valid range pending |
| `panel_tilt_deg` | Panel tilt in degrees | `15` | Valid range pending |
| `farm_layout` | Solar farm layout pattern; closed option list: `rectangular` (standard rectangular layout), `land_fitted` (automatic panel layout within land boundary), `custom` (user determines number and position of layout blocks) | `rectangular` (standard rectangular land area; system automatically generates length and width) | Validation rules and constraints for the closed option list pending |

`panel_azimuth_deg` and `panel_tilt_deg` represent different geometric properties and must be specified and validated independently.

The initial defaults are Owner-approved as simplified visual simulator defaults, not engineering specifications or validated real-world solar-farm design parameters. The `farm_layout` option list is approved as a closed list (`rectangular`, `land_fitted`, `custom`). Other technical limits, ranges, precision rules, angle conventions, validation rules and constraints are not defined or invented by this proposal.

## 3. Proposed deliverables

### 3.1 Versioned configuration contract

A versioned, physical/visual-only configuration contract/data model for the seven approved fields, with internal technical placeholders/constants only where the approved scope permits. It must not contain financial-model parameters, financial registry snapshots, financial defaults/ranges or financial cross-field rules.

### 3.2 Shared physical/visual validation

Pure shared validation logic for the seven Owner-approved physical/visual fields only. It remains blocked on the detailed field specifications and explicit Owner approval. Validation must reject missing required physical fields, invalid types/non-finite values, out-of-range values, unknown fields and invalid permitted values/enums where applicable, with clear field-level errors.

### 3.3 Configuration UI

Configuration UI integration for Owner-approved physical/visual fields only, with read-only metadata/value-only editing/category-field grouping as approved, explicit error/empty/invalid/reset states where applicable, and no financial-model parameter editor. Actual editing/validation remains blocked until the detailed field-specification gate is approved.

### 3.4 Server-authoritative configuration state

Server-authoritative accepted physical/visual configuration state, including last-valid retention on invalid submission, validation/rate/size limits on any minimal remote surface, and reset to the Owner-approved initial physical defaults. No persistence/DataStore, financial state or financial-model parameters.

### 3.5 Tests and verification record

Tests/assert-based self-checks for shared physical/visual contract and validation logic, static/source checks, ownership-boundary checks confirming no 22 financial-model parameters are managed in Roblox, and a Phase 2 verification record stating what was actually run and what remains manual/Studio-dependent. Phase 1 deferred items remain NOT VERIFIED and are not silently marked passed.

### 3.6 Design-only future handoff contract

Documentation/design of the future optional physical/visual handoff contract distinguishing Roblox-originated physical/visual data, optional approved derived values, calculator-owned financial parameters, calculator defaults/user-entered financial inputs, validation/review/explicit confirmation, and contract version/provenance. Receiving data must never automatically execute a financial calculation. This deliverable includes no transport, API, backend, authentication or calculator-side implementation.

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

## 5. Acceptance criteria by deliverable

### 5.1 Versioned configuration contract

- Defines and versions only the seven Owner-approved physical/visual fields.
- Contains no 22 financial-model parameters, financial registry snapshot, financial defaults/ranges or financial-parameter validation.
- Uses the Owner-approved initial defaults in `docs/phase-02-initial-defaults-owner-decision.md` and only Owner-approved field definitions once the detailed specification gate is satisfied; no invented ranges/enums or other defaults.
- Internal technical placeholders remain design/data-model scaffolding only and do not automatically create placeholder-only UI.

### 5.2 Shared physical/visual validation

- Implemented only after the completed seven-field specification receives explicit Owner approval.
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

- If implemented, uses `derived_visual_capacity_mwp = panel_count × panel_rating_wp / 1,000,000` only after `panel_count`/`panel_rating_wp` definitions are Owner-approved.
- Clearly labelled as a derived visual estimate, not a financial assessment result, and distinct from calculator-owned `capacity_mwp`.
- Remains optional unless the Owner explicitly approves it as mandatory.

## 6. Dependencies and Owner approval gates

### 6.1 Dependencies

- Accepted Phase 1 baseline (`docs/phase-01-owner-acceptance.md`) with deferred items preserved.
- Accepted Phase 2 entry decision record and Owner acceptance record (`docs/phase-02-entry-decision-record.md`, `docs/phase-02-entry-owner-acceptance.md`).
- Owner-approved detailed specifications for all seven physical/visual fields.
- A separate explicit Owner decision authorising Phase 2 implementation (this proposal, after amendment/approval).
- Owner decision on test execution mechanism/tooling if automated Luau testing requires anything beyond existing approved mechanisms; no unapproved tools/frameworks/dependencies.
- Roblox Studio manual verification remains Owner-environment dependent.

### 6.2 Owner approval gates

1. **Field-specification gate (blocking):** Owner approves remaining detailed specifications — exact types where unresolved, units where unresolved, ranges, precision rules, angle conventions, validation rules and constraints — for all seven fields. Owner-approved initial defaults and the closed `farm_layout` option list are already recorded in `docs/phase-02-initial-defaults-owner-decision.md` and do not by themselves satisfy this gate.
2. **Contract/validation design gate:** final physical/visual configuration contract and validation design are reviewed/finalised.
3. **Phase 2 implementation authorisation gate (blocking):** separate explicit Owner approval of this proposal or amended scope, deliverables and acceptance criteria.
4. **Optional derived-capacity gate:** if `derived_visual_capacity_mwp` is implemented, confirm the approved field definitions make it possible and keep it clearly labelled as optional/derived.
5. **Any `capacity_mwp` mapping:** excluded and requires separate explicit Owner approval before any work.
6. **Tooling gate:** any dependency/test framework/tool not already approved requires separate Owner approval.

## 7. Outstanding field specifications

The Owner-approved initial defaults and closed `farm_layout` option list are recorded in `docs/phase-02-initial-defaults-owner-decision.md`. They are defaults/options only and do not approve technical limits or validation rules.

The following remain pending and must not be invented:

- `panel_count`: exact minimum, maximum and UI limit.
- `panel_rating_wp`: exact valid range.
- `land_area_ha`: decimal precision and valid range.
- `array_spacing_m`: valid range.
- `panel_azimuth_deg`: angle convention and valid range.
- `panel_tilt_deg`: valid range.
- `farm_layout`: validation rules and constraints for the approved closed option list (`rectangular`, `land_fitted`, `custom`). Initial default `rectangular` and its standard-rectangular-area definition are recorded; the system automatically generates length and width.
- Validation rules and any technical constraints not listed as approved.

## 8. Owner approval section

> **This section is deliberately blank/pending. This proposal is DRAFT — NOT AUTHORISED until the Project Owner records an explicit decision here or in a separate dated Owner decision record.**

- **Owner decision:** Pending — not approved
- **Decision date:** TBD
- **Approved scope / amendments:** TBD
- **Conditions / required changes before implementation:** TBD
- **Authorised implementation start:** TBD
- **Owner acknowledgement:** TBD

Approval of this proposal, if later granted, would authorise only the approved Phase 2 implementation scope and would not authorise Phase 3 generation, API/backend/authentication/transport, financial calculations in Roblox or any change to the Web Solar Investment Calculator repository.
