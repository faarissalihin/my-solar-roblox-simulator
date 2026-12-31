# Phase 2 Implementation — Project Owner Authorisation Record

> **Status: PHASE 2 IMPLEMENTATION AUTHORISED BY OWNER — 31 December 2026.**
>
> **Phase 2 specification: ACCEPTED BY OWNER — 31 December 2026.**
>
> **Authorised scope: full Phase 2 scope, including the ODR-10 limited 3D visual prototype. Phase 3 remains not authorised.**

## Identification

- **Project:** My Solar Roblox Simulator
- **Repository:** `~/project/my-solar-roblox-simulator` (<https://github.com/faarissalihin/my-solar-roblox-simulator>)
- **Phase:** Phase 2 — Physical/Visual Configuration Contract, Validation and Limited Prototype Visual Subset
- **Decision:** Project Owner implementation authorisation for the full Phase 2 scope, including the ODR-10 limited 3D visual prototype
- **Decision date:** 31 December 2026
- **Decision authority:** Project Owner
- **Related branch:** `review/roblox-calculator-scope-separation-20261230`
- **Related baseline commit:** `5a57f1a` (`docs: align Phase 2 spec with audit findings and record owner acceptance`)
- **Authorisation basis and references:**
  - `docs/phase-02-specification-owner-acceptance.md` — Phase 2 specification accepted by Owner, 31 December 2026
  - `docs/phase-02-prototype-first-owner-decision.md` — recorded Owner decisions ODR-10 (limited Phase 2 prototype visual scope amendment) and ODR-11 (Controlled Prototype-First Field-Specification Gate)
  - `docs/phase-02-prototype-first-specification.md` — accepted Phase 2 Prototype-First Specification
  - `docs/phase-02-implementation-authorisation-proposal.md` — Phase 2 implementation authorisation proposal and approved scope baseline
  - `docs/phase-02-entry-decision-record.md`, `docs/phase-02-entry-owner-acceptance.md`, `docs/phase-02-initial-defaults-owner-decision.md` — recorded Phase 2 entry decisions, initial defaults, accepted ranges and closed `farm_layout` option list
- **Recorded by:** Project Owner implementation authorisation recorded in the project workflow on 31 December 2026. No signature or individual name is fabricated in this record.

## Basis of decision

This implementation authorisation is a separate Project Owner decision following:

1. Owner acceptance of the Phase 2 Prototype-First Specification and supporting documentation on 31 December 2026 (`docs/phase-02-specification-owner-acceptance.md`).
2. Owner review and approval of the full Phase 2 implementation scope, deliverables and acceptance criteria recorded in `docs/phase-02-implementation-authorisation-proposal.md`.
3. Recorded Owner governance decisions ODR-10 and ODR-11 (`docs/phase-02-prototype-first-owner-decision.md`), which remain in force unchanged.
4. Recorded Phase 2 entry decisions, initial defaults, accepted ranges and closed `farm_layout` option list, which remain in force unchanged.

This record is the separate explicit implementation authorisation required by `AGENTS.md`, the Phase 2 specification, the implementation proposal and ODR-11. Specification acceptance remains recorded separately; it is not replaced or revoked by this authorisation.

## Authorised scope

The Owner authorises implementation of the **full Phase 2 scope**, including the ODR-10 limited 3D visual prototype subset:

- all seven physical/visual configuration fields (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout`);
- configuration UI and physical/visual validation;
- server-authoritative physical/visual configuration state;
- limited 3D visual generation from physical/visual configuration;
- panel layout display;
- camera exploration;
- regeneration after valid configuration changes;
- tests, verification record and design-only future handoff contract;
- the existing Phase 2 contract, validation, server-state, verification and handoff design deliverables retained under ODR-10.

The authorised scope uses the accepted Prototype-First Specification, including its `Provisional` prototype rules and deterministic geometry/capacity model. This authorisation permits use of accepted `Provisional` prototype rules under ODR-11 where they are clearly defined, deterministic, testable and data-integrity safe. It does not reclassify any `Provisional`, `Deferred` or `Requires testing` item as `Approved`.

## Still outside authorisation

This authorisation does **not** authorise:

- Phase 3 scalability, scalable generation architecture evaluation, chunking/streaming/LOD refinement, performance profiling, stress testing, instance budgets, benchmarking or the Phase 3 benchmark report;
- API/backend integration with the calculator, HTTP/JSON transport, authentication, calculator-side receiving/prefill implementation or changes to the Web Solar Investment Calculator repository;
- financial calculations in Roblox, a second financial engine, or management/exposure/editing of the calculator's 22 financial-model parameters;
- changes to ODR-10 or ODR-11 or prior Owner decisions without a new explicit Owner approval;
- automatic mapping of `derived_visual_capacity_mwp` to calculator-owned `capacity_mwp` (excluded without separate Owner approval); `derived_visual_capacity_mwp` remains optional and is not a mandatory prototype criterion;
- persistence/DataStore, cross-session persistence, configuration reload semantics or UI close/reopen persistence marked `Deferred`/outside Phase 2;
- placeholder-only UI by default; any exception requires separate Owner approval;
- any new dependency, test framework or tool not already approved, which requires separate Owner approval under the tooling gate.

## Conditions and retained classifications

- ODR-10 and ODR-11 remain in force unchanged.
- All prior Owner decisions, initial defaults, accepted ranges and the closed `farm_layout` option list remain unchanged.
- `Provisional`, `Deferred` and `Requires testing` classifications remain as recorded in the accepted specification and are not reclassified as `Approved`.
- The Controlled Prototype-First Gate ODR-11 continues to apply: critical configuration contract, validation, logical panel count integrity and data safety rules must be clear, explicit, deterministic and testable; critical ambiguous rules must not be implemented on assumptions; `Provisional` validation rules may be used only if clearly defined, testable and data-integrity safe.
- Phase 2 work remains limited to physical/visual configuration and the ODR-10 limited prototype visual subset.
- This authorisation record is documentation-only. It does not itself modify code, Luau, UI, configuration, dependencies, Studio assets or calculator repository. No Git commit, push or merge is directed by this record.
- This record supersedes the status wording `IMPLEMENTATION NOT AUTHORISED` / `implementation not authorised` in active documentation only to the extent of recording that Phase 2 implementation is now AUTHORISED for the scope above; the separate specification acceptance record and all historical Owner decision records remain unchanged in their recorded content.

## Governance status

| Item | Status |
|---|---|
| Phase 2 specification | `ACCEPTED BY OWNER` — 31 December 2026 |
| Phase 2 implementation | `AUTHORISED` — 31 December 2026, full Phase 2 scope including ODR-10 limited 3D prototype |
| Phase 3 scalability and benchmarking | Not authorised |
| API/backend/calculator integration | Not authorised |
| Financial calculations in Roblox | Not authorised |
| ODR-10 / ODR-11 | Remain unchanged |
| Git commit / push / merge | Not directed by this record |

The next step is to establish the Phase 2 implementation baseline and begin controlled development work under the authorised scope, subject to separate Owner direction for any out-of-scope work.
