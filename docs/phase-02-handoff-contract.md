# Phase 2 Future Physical/Visual Handoff Contract — Design Only

> **Status: DRAFT — DESIGN ONLY (31 December 2026).** This document defines a conceptual future handoff contract between My Solar Roblox Simulator and the standalone Web Solar Investment Calculator. It implements no transport, API endpoint, HTTP/JSON payload, authentication, backend, calculator-side receiving/prefill code or actual data transfer. No file in `~/project/my-solar-invt-cal` was read beyond reference and none was modified. Phase 3 and all API/backend/calculator integration remain not authorised.

## 1. Purpose and boundary

- The Roblox Simulator manages **only physical/visual configuration** of a solar farm.
- The Web Solar Investment Calculator (Python/Streamlit engine) remains the **sole authoritative financial calculation engine** and exclusively owns all 22 financial-model parameters and its `capacity_mwp` input.
- The future handoff is **optional and user-initiated**. Neither application may require the other to be active for standalone use. Roblox must remain fully usable without the calculator; the calculator must remain usable without Roblox or any Roblox-originated data.
- This contract carries only approved physical/visual prefill candidates for review; receiving candidates must **never** automatically execute a financial calculation or silently overwrite calculator values.

## 2. Contract identity and provenance (conceptual)

| Item | Conceptual content |
|---|---|
| Contract name | `MySolarPhysicalConfig` |
| Contract version | `0.1` (matching `PhysicalConfig.ContractName`/`ContractVersion`) |
| Source application | `MySolar Roblox Simulator` |
| Purpose | Physical/visual prefill candidates only, for explicit user review in the calculator |
| Provenance marker | Conceptual only — source application, contract name/version, and notional origin timestamp/session identifier placeholders. No provenance mechanism, serialization, timestamp/session tracking or transport is implemented. |
| Payload character | Untrusted input requiring calculator-side validation |

Version changes must be explicit and versioned. The calculator must reject or explicitly handle unsupported contract versions rather than guessing.

## 3. Candidate data (conceptual, physical/visual only)

Only the seven Owner-approved physical/visual fields may be carried, each with its value and classification/provenance metadata:

| Field | Meaning | Classification note |
|---|---|---|
| `panel_count` | Number of panels (integer) | Validation rules `Provisional` |
| `panel_rating_wp` | Panel rating in Wp | Accepted range `100–1,000 Wp` (`Approved`); precision/increment details `Provisional`/`Requires testing` |
| `land_area_ha` | Land area in hectares | `Provisional` rules |
| `array_spacing_m` | Row pitch in metres | Accepted range `1.0–20.0 m` (`Approved`); precision/increment details `Provisional`/`Requires testing` |
| `panel_azimuth_deg` | Panel azimuth in degrees | `Provisional` |
| `panel_tilt_deg` | Panel tilt in degrees | `Provisional` |
| `farm_layout` | Closed list: `rectangular`, `land_fitted`, `custom` | List `Approved`; layout validation details `Provisional` |

Optional conceptual derived value (not implemented in Phase 2 and not emitted by current Roblox code):

- `derived_visual_capacity_mwp = panel_count × panel_rating_wp / 1,000,000`.
- If ever implemented and later included in a handoff, it must be clearly labelled as a **derived visual estimate**, never a financial assessment result, and kept distinct from calculator-owned `capacity_mwp`.
- Any comparison with or mapping to calculator `capacity_mwp` requires separate Owner approval, must present discrepancy/validation warnings when values differ, and must never silently overwrite `capacity_mwp`. Current Phase 2 scope excludes automatic mapping.

### Explicitly excluded from the handoff payload

- All 22 calculator-owned financial-model parameters, their defaults/ranges/units/labels, and any financial parameter registry/snapshot.
- Any financial result or assessment (NPV, IRR, LCOE, payback, DSCR, cash flow, tax or similar).
- `capacity_mwp` as a Roblox-authored field; the calculator owns it exclusively.
- Authentication secrets, tokens or credentials.
- Unapproved derived values or calculator-side assumptions.

## 4. Calculator-side receiving requirements (design level)

If a future integration is separately authorised, the calculator must:

1. Validate received data against its own rules and contract version; treat all incoming data as untrusted prefill candidates.
2. Distinguish clearly between:
   - physical/visual prefill candidates received from Roblox;
   - existing calculator defaults (including inputs missing from the candidate payload);
   - values entered or modified by the user;
   - missing or invalid values.
3. Present ONLY explicitly approved mappings for user review before any calculation.
4. Handle missing financial inputs through existing calculator defaults or user entry, without inventing values from physical data.
5. Never automatically overwrite financial assumptions or `capacity_mwp`.
6. Require explicit user review and confirmation before executing the existing Python calculation engine.
7. Never execute a financial calculation merely because data was received.
8. Display calculation results only in the web calculator, produced by the existing Python engine.

## 5. Roblox-side requirements (design level)

- Transfer, if ever implemented, is explicitly user-initiated only; never automatic or background.
- Roblox must not require the calculator/API to be available for normal configuration, layout and visual use.
- Calculations must not be performed in Luau; no second financial engine exists in Roblox.
- Any future transport/extraction must be validated server-side and remain within separately authorised scope.

## 6. Non-goals / not implemented in Phase 2

- No API endpoint, HTTP/JSON transport, serialization/transport encoding, authentication, hosting, backend or calculator-side code.
- No auto-send, auto-calculation, silent overwrite or background transfer.
- No mapping of `derived_visual_capacity_mwp` to `capacity_mwp`.
- No changes to the Web Solar Investment Calculator repository.
- No persistence/DataStore, multiplayer or analytics.

## 7. Open / deferred decisions

- Whether optional integration will ever be implemented and its transport/authentication/hosting design.
- Whether `derived_visual_capacity_mwp` will be implemented and displayed in Roblox.
- Any future mapping/prefill relationship with calculator `capacity_mwp` (requires separate explicit Owner approval).
- Exact calculator-side UI/endpoint design and validation presentation (separate authorisation required).
- Final (non-provisional) definitions for the seven physical/visual fields and validation rules.

This document is a design-only deliverable and does not authorise or claim any implemented integration.
