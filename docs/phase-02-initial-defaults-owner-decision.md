# Phase 2 Initial Defaults — Project Owner Decision Record

> **Status: OWNER DECISION RECORDED — PHASE 2 REMAINS PROPOSED — NOT AUTHORISED.**
>
> **Decision date:** 31 December 2026
>
> **Decision authority:** Project Owner
>
> **Related branch:** `review/roblox-calculator-scope-separation-20261230`
>
> **Subsequent Owner-accepted range update — 31 December 2026:** `panel_rating_wp` range `100–1,000 Wp` and `array_spacing_m` range `1.0–20.0 m` are recorded as Owner-accepted in `docs/phase-02-prototype-first-specification.md`. This supersedes the "valid ranges not approved" status in Section 4 only for those two ranges; precision, increment, other limits and validation details remain pending or provisional. Subsequent Owner decisions ODR-10 and ODR-11 (31 December 2026) are recorded in `docs/phase-02-prototype-first-owner-decision.md`; they do not authorise implementation. Phase 2 remains **PROPOSED — NOT AUTHORISED**.

## 1. Purpose

This record records the Project Owner's acceptance of the **initial simulator defaults** and the closed `farm_layout` option list for the seven physical/visual configuration fields approved in `docs/phase-02-entry-decision-record.md`.

It supplements the entry decision and acceptance records without changing the Phase 2 scope boundary or authorising Phase 2 implementation.

## 2. Owner-approved initial defaults

| Field | Initial default |
|---|---:|
| `panel_count` | `500000` |
| `panel_rating_wp` | `550` |
| `land_area_ha` | `400` |
| `array_spacing_m` | `5.0` |
| `panel_azimuth_deg` | `180` |
| `panel_tilt_deg` | `15` |
| `farm_layout` | `rectangular` |

## 3. Approved definitions accompanying the defaults

- `land_area_ha = 400` means 400 hectares, equivalent to 4,000,000 m² or 4 km².
- `array_spacing_m = 5.0` means the horizontal distance between equivalent reference points on two adjacent panel rows (row pitch). It does not mean the clear physical gap between panel rows.
- Owner-accepted ranges (subsequently recorded in `docs/phase-02-prototype-first-specification.md`): `panel_rating_wp` is `100–1,000 Wp`; `array_spacing_m` is `1.0–20.0 m`.
- `farm_layout = rectangular` uses a standard rectangular land area. The system automatically generates its length and width.
- These values are initial defaults for a simplified visual simulator, not engineering specifications or validated real-world solar-farm design parameters.

### 3.1 Owner-approved `farm_layout` options (closed list)

The Owner has approved the following three `farm_layout` values as a **closed list**; no other values are approved:

| Value | Meaning |
|---|---|
| `rectangular` | Standard rectangular layout |
| `land_fitted` | Automatic panel layout within the land area boundary |
| `custom` | User determines the number and position of layout blocks |

`rectangular` is the initial default. The closed option list is approved; validation rules and technical constraints for these options remain pending.

## 4. Defaults versus unapproved technical rules

The approval covers the initial default values, definitions and approved `farm_layout` closed list above only. It does **not** establish or approve:

- Valid ranges or minimum/maximum limits, except the Owner-accepted `panel_rating_wp` (`100–1,000 Wp`) and `array_spacing_m` (`1.0–20.0 m`) ranges recorded above.
- UI input limits.
- Decimal precision rules beyond the recorded default values.
- Angle conventions for `panel_azimuth_deg` or `panel_tilt_deg`.
- Validation rules or cross-field constraints, including constraints for the approved `farm_layout` options.
- Any other default not listed in Section 2.

The `farm_layout` option list itself is no longer pending: the Owner has approved the closed list in Section 3.1.

Those technical details remain pending explicit Owner approval. They must not be invented or treated as approved merely because initial defaults are recorded.

## 5. Relationship to previous decisions

- The seven-field model and all scope decisions in `docs/phase-02-entry-decision-record.md` remain unchanged.
- The Owner acceptance in `docs/phase-02-entry-owner-acceptance.md` remains recorded.
- The pending-specification lists in those earlier records are updated by this subsequent Owner decision only to the extent that the initial defaults in Section 2 and the closed `farm_layout` option list in Section 3.1 are now approved.
- Placeholder-only UI remains excluded from Phase 2 by default.
- `derived_visual_capacity_mwp` remains optional.
- Mapping to calculator-owned `capacity_mwp` remains excluded without separate Owner approval.
- API, backend, authentication, transport and Web Solar Investment Calculator repository changes remain outside Phase 2.

## 6. Authorisation status

This decision records initial defaults, the approved closed `farm_layout` option list and the subsequently recorded Owner-accepted ranges for `panel_rating_wp` and `array_spacing_m` only. It does **not** authorise implementation, validation, UI editing, derived visual capacity or any code/config/runtime change. Phase 2 remains **PROPOSED — NOT AUTHORISED**, and a separate explicit Phase 2 implementation authorisation decision remains required.
