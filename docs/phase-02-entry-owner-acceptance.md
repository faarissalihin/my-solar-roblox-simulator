# Phase 2 Entry — Project Owner Acceptance Record

> **Status: ENTRY DECISION RECORD ACCEPTED — PHASE 2 REMAINS PROPOSED — NOT AUTHORISED.**
>
> **Subsequent Owner decision update — 31 December 2026:** Initial simulator defaults for the seven fields were subsequently approved in `docs/phase-02-initial-defaults-owner-decision.md`, and the `farm_layout` option list was approved as a closed list (`rectangular`, `land_fitted`, `custom`). The references to pending defaults and pending `farm_layout` option confirmation in the original Pending specifications section below are superseded to that extent. `panel_rating_wp` (100–1,000 Wp) and `array_spacing_m` (1.0–20.0 m) ranges were subsequently recorded as Owner-accepted in `docs/phase-02-prototype-first-specification.md`; other ranges, limits, precision rules, angle conventions, validation rules and constraints remain pending. Subsequent Owner decisions ODR-10 and ODR-11 (31 December 2026) are recorded separately in `docs/phase-02-prototype-first-owner-decision.md` and do not authorise implementation. Phase 2 remains **PROPOSED — NOT AUTHORISED**.

## Identification

- **Project:** My Solar Roblox Simulator
- **Repository:** `~/project/my-solar-roblox-simulator` (<https://github.com/faarissalihin/my-solar-roblox-simulator>)
- **Decision:** Acceptance of the Phase 2 Entry Decision Record
- **Decision date:** 31 December 2026
- **Decision authority:** Project Owner
- **Accepted document:** `docs/phase-02-entry-decision-record.md`
- **Related branch:** `review/roblox-calculator-scope-separation-20261230`
- **Related commit:** `736f273` (`docs: record Phase 2 entry decisions`)
- **Recorded by:** Project Owner acceptance recorded in the project workflow on 31 December 2026. No signature or individual name is fabricated in this record.

## Basis of decision

The Project Owner has reviewed and formally accepted the documentation changes recording the Phase 2 entry decisions in `docs/phase-02-entry-decision-record.md`.

## Accepted outcomes

The Project Owner accepts:

- `docs/phase-02-entry-decision-record.md` as the recorded Phase 2 entry decision document.
- The amended seven-field physical/visual configuration model:
  - `panel_count`
  - `panel_rating_wp`
  - `land_area_ha`
  - `array_spacing_m`
  - `panel_azimuth_deg`
  - `panel_tilt_deg`
  - `farm_layout`
- The replacement of the original `panel_orientation` field with two independent fields, `panel_azimuth_deg` and `panel_tilt_deg`.

## Maintained decisions

The Owner's decisions recorded in `docs/phase-02-entry-decision-record.md` remain in force:

- Placeholder-only UI is excluded from Phase 2 by default.
- `derived_visual_capacity_mwp` remains optional and must be labelled as a derived visual estimate, not a financial assessment result.
- `derived_visual_capacity_mwp` remains distinct from calculator-owned `capacity_mwp`; any mapping to `capacity_mwp` is excluded and requires separate Owner approval, and must never silently overwrite calculator-owned values.
- The future handoff contract is documentation/design only; no data transfer, API, backend, authentication, transport or calculator-side implementation is included.
- API, backend, authentication, transport and Web Solar Investment Calculator repository changes remain outside Phase 2.
- The 22 financial-model parameters remain exclusively calculator-owned and are not managed, exposed, edited or calculated by Roblox.

## Pending specifications

- Detailed numerical and semantic specifications for all seven fields remain pending Owner approval, including applicable types, units, ranges, defaults, precision, spacing/angle conventions, constraints and permitted `farm_layout` options.
- Explicit confirmation of the `farm_layout` definition direction remains pending if not already covered by the Owner's response.
- The physical/visual configuration contract and validation design remain to be finalised.

## Authorisation restriction

- This acceptance accepts the entry decision record only.
- It does **not** authorise Phase 2 implementation, validation, derived visual capacity, configuration editing, handoff implementation or any code/UI changes.
- Phase 2 remains **PROPOSED — NOT AUTHORISED**.
- A separate explicit Owner decision is required for Phase 2 implementation authorisation after the entry gate is satisfied.
