# Phase 2 Entry Decision Record — My Solar Roblox Simulator

**Status:** OWNER DECISIONS RECORDED — ENTRY GATE PARTIALLY SATISFIED  
**Decision date:** 31 December 2026  
**Phase status:** PROPOSED — NOT AUTHORISED  
**Related branch:** `review/roblox-calculator-scope-separation-20261230`  
**Related commit:** `4180cd1`

> **Subsequent Owner decision update — 31 December 2026:** Initial simulator defaults for all seven fields were subsequently approved in `docs/phase-02-initial-defaults-owner-decision.md` (`panel_count = 500000`, `panel_rating_wp = 550`, `land_area_ha = 400`, `array_spacing_m = 5.0`, `panel_azimuth_deg = 180`, `panel_tilt_deg = 15`, `farm_layout = rectangular`). The `farm_layout` option list was also approved as a closed list: `rectangular`, `land_fitted`, `custom`. This update supersedes the pending-default status and pending `farm_layout` option confirmation in Section 3 and Section 9. `panel_rating_wp` (100–1,000 Wp) and `array_spacing_m` (1.0–20.0 m) ranges were subsequently recorded as Owner-accepted in `docs/phase-02-prototype-first-specification.md`; other ranges, limits, precision rules, angle conventions, validation rules and constraints remain pending. Subsequent Owner decisions ODR-10 and ODR-11 (31 December 2026) are recorded separately in `docs/phase-02-prototype-first-owner-decision.md` and do not authorise implementation. Phase 2 remains **PROPOSED — NOT AUTHORISED**.

## 1. Purpose

This document records Project Owner decisions concerning the proposed Phase 2 — Physical/Visual Configuration Contract and Validation.

It distinguishes approved scope decisions from detailed field specifications that still require completion.

Recording these decisions does not authorise Phase 2 implementation.

## 2. Confirmed Project Owner Decisions

| ID | Decision | Owner decision |
|---|---|---|
| P2-D01 | Physical/visual configuration fields | Approved in principle, subject to the definitions recorded in Section 3 |
| P2-D02 | Placeholder-only UI | Excluded from Phase 2 by default |
| P2-D03 | `derived_visual_capacity_mwp` | Optional |
| P2-D04 | Mapping to calculator `capacity_mwp` | Excluded; separate Owner approval required |
| P2-D05 | Future handoff contract | Documentation/design only |
| P2-D06 | API/backend/authentication/transport/calculator changes | Outside Phase 2 |
| P2-D07 | Phase 2 implementation authorisation | Requires a separate explicit Owner approval after the entry gate is satisfied |

## 3. Approved Physical/Visual Configuration Fields

The original six-field proposal is amended to seven fields.

| Field | Approved definition direction | Remaining specification |
|---|---|---|
| `panel_count` | Integer; unit is number of panels | Exact minimum, maximum and UI limit |
| `panel_rating_wp` | Panel rating in Wp | Exact valid range and default |
| `land_area_ha` | Land area in hectares | Decimal precision and valid range |
| `array_spacing_m` | Array spacing in metres; spacing meaning must be documented precisely | Exact spacing convention and valid range |
| `panel_azimuth_deg` | Panel/array azimuth in degrees | Angle convention, valid range and default |
| `panel_tilt_deg` | Panel tilt in degrees | Valid range and default |
| `farm_layout` | Solar farm layout pattern | Permitted layout options and whether the list is closed |

### 3.1 Orientation decision

The original `panel_orientation` field is replaced by two independent fields:

- `panel_azimuth_deg`
- `panel_tilt_deg`

This is a refinement of the original field definition, not a change to the overall physical/visual ownership boundary.

The two fields represent different geometric properties and must be specified and validated independently.

### 3.2 Specification completion

The Owner's approval confirms the intended field characteristics and measurement dimensions. It does not establish numerical limits, defaults, precision, angle conventions or layout choices that have not yet been explicitly specified.

Those details must be documented and reviewed before implementation.

The `farm_layout` decision should also be explicitly confirmed if the Owner's intended approval was not already clear from the original decision.

## 4. Derived Visual Capacity

`derived_visual_capacity_mwp` remains optional.

If implemented after the field-definition gate:

\[
C_{\text{visual}} =
\frac{\text{panel\_count}\times\text{panel\_rating\_wp}}{1{,}000{,}000}
\]

It must be labelled as a derived visual estimate, not a financial assessment result.

It remains distinct from calculator-owned `capacity_mwp`.

Any mapping to `capacity_mwp` requires separate Owner approval and must never silently overwrite calculator-owned values.

## 5. Placeholder-only UI

Placeholder-only UI is not a Phase 2 deliverable by default.

The existing Phase 1 UI shell remains part of the accepted Phase 1 baseline. This decision does not require additional placeholder screens or placeholder-only configuration functionality.

## 6. Future Handoff Contract

Phase 2 may document the future physical/visual handoff contract only.

The documentation must distinguish:

- Roblox-originated physical/visual configuration;
- optional approved derived values;
- calculator-owned financial parameters;
- calculator defaults and user-entered financial inputs;
- validation, review and explicit confirmation;
- contract version and provenance.

No actual data transfer, API, backend, authentication, transport or calculator-side implementation is included.

Receiving data must never automatically execute a financial calculation.

## 7. Explicitly Excluded Scope

Phase 2 does not include:

- Management of the 22 financial-model parameters in Roblox.
- Financial parameter registry or editor in Roblox.
- Financial calculations or financial result displays in Roblox.
- Mapping derived visual capacity to calculator `capacity_mwp` without separate approval.
- API, backend, authentication or transport implementation.
- Changes to the Web Solar Investment Calculator repository.
- Placeholder-only UI as a default deliverable.

## 8. Phase 2 Entry Gate

Before implementation authorisation:

1. Complete the detailed specifications for all seven physical/visual fields.
2. Record exact types, units, ranges, defaults, precision, permitted values and constraints as applicable.
3. Obtain explicit Project Owner approval of the completed field specification.
4. Finalise the physical/visual configuration contract and validation design.
5. Present the Phase 2 implementation scope, deliverables and acceptance criteria for separate Owner approval.

## 9. Current Status

| Item | Status |
|---|---|
| Owner's high-level field decisions | Recorded |
| Orientation split into azimuth and tilt | Recorded |
| Detailed numerical field specifications | Pending |
| `farm_layout` explicit approval confirmation | To verify if not already covered by Owner's response |
| Handoff contract design scope | Approved |
| Placeholder-only UI exclusion | Approved |
| Derived capacity optional status | Approved |
| Phase 2 implementation authorisation | Not granted |

**Final status: Phase 2 remains PROPOSED — NOT AUTHORISED.**

This record documents decisions and establishes the remaining entry requirements. It does not constitute implementation approval or Phase 2 acceptance.
