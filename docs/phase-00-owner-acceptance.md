# Phase 0 / M0 — Project Owner Acceptance Record

> **Status: ACCEPTED — M0 documentation and specification baseline.**

## Identification

- **Project:** My Solar Roblox Simulator
- **Repository:** `~/project/my-solar-roblox-simulator` (<https://github.com/faarissalihin/my-solar-roblox-simulator>)
- **Milestone:** M0 — Project Documentation and Specification Baseline (end of Phase 0)
- **Acceptance date:** 30 December 2026
- **Decision:** **ACCEPTED**
- **Recorded by:** Project Owner decision recorded in the project workflow on 30 December 2026. No signature or individual name is fabricated in this record.

## Acceptance scope

The Project Owner accepts the following five documents as the foundation of the project specification baseline:

1. `AGENTS.md`
2. `PROJECT-ROADMAP.md`
3. `docs/MY-SOLAR-SIMULATOR-SRS.md`
4. `docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md`
5. `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`

The acceptance confirms the following approved direction:

- **Two standalone applications:** My Solar Roblox Simulator (visual configuration/simulation) and My Solar Investment Calculator (web-based financial assessment). Both remain independently usable within their respective platform requirements; neither requires the other to be active. Roblox does not require the web calculator, calculator API or Roblox-to-calculator data transfer for basic simulation, while normal Roblox platform connectivity is still required and offline Roblox operation is neither required nor promised.
- **Optional integration:** Handoff from Roblox to the web calculator is optional and user-initiated. Receiving data must not automatically execute a financial calculation; the user must review and explicitly confirm financial assumptions before calculation.
- **Financial authority:** The existing Python calculator engine remains the sole authority for financial calculations. Roblox does not calculate or display financial assessment results. Mock values retain the exact label `DEMO DATA — NOT FINANCIAL OUTPUT`.
- **Change isolation:** The simulator runtime and ordinary simulator development workflow do not modify the original calculator repository; separately approved and explicitly scoped work in `my-solar-invt-cal` remains possible under its own approval.
- **Phase 1 authorised:** Phase 1 (Rojo Workflow and Roblox UI Shell) is authorised to proceed according to its accepted roadmap definition and the Phase 1 entry plan (`docs/phase-01-entry-plan.md`). Phase 1 has not been started or completed by this acceptance; implementation and verification have not yet occurred.

## Explicit exclusions and technical limitations

M0 acceptance is a documentation and specification-baseline acceptance only. It is **not** evidence of runtime, Studio, integration or performance validation. In particular:

- Roblox Studio has not been opened, installed for this work, or tested in this environment; Roblox Studio and Rojo sync behaviour are not verified.
- Rojo synchronisation, Luau runtime behaviour, plugin setup and `default.project.json` execution have not been tested. Only the local Rojo binary version (`7.8.1`) was checked; this is not sync or runtime validation.
- No API, backend, authentication, database, persistence or Roblox-to-calculator transfer is implemented or claimed. The intended optional Roblox-to-web-calculator API is future work with design/authentication/validation/error handling/hosting unresolved.
- No performance targets have been demonstrated; 30 FPS and 2-second regeneration figures remain provisional targets pending later measurement and owner approval.
- No application code, Luau scripts, `default.project.json`, `src/` tree, dependencies or Roblox place binaries have been created by M0 acceptance or this record.
- No commit or push is implied or performed by this record; the repository working state remains under owner control.
- The original calculator repository is not authorised for modification by this acceptance; any such work requires separate explicit approval and scope.

## Unresolved TBD items and owner-decision gates

The following remain open and are not resolved by M0 acceptance:

- Visual configuration field definitions remain **TBD** for `panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation` and `farm_layout`: data types, units, valid ranges and applicable enums require an explicit owner-decision gate before `FR-007` capacity derivation and `FR-009` visual validation can be accepted as implemented.
- Approved visual-to-calculator prefill mappings (including capacity comparison/prefill behavior) remain TBD; panel count and panel rating do not currently exist in the calculator.
- Optional handoff transport choice, API design/authentication/validation/error handling/hosting, and Excel processing path remain future decisions; none is a prerequisite for the basic standalone release.
- Phase 3 server-side versus client-side visual generation decision remains deferred to Phase 3 evaluation.
- UI construction approach (Luau code-built versus Studio-mapped instances) was pending at M0 acceptance and was subsequently resolved by the Project Owner: **Luau code-built UI is the primary UI approach**, managed through Rojo; Hybrid UI is an optional future approach only and not required for Phase 1 (see `docs/phase-01-entry-plan.md`). Owner-observed Studio runtime verification was subsequently recorded on 30 December 2026 (`docs/phase-01-verification-record.md`); multi-device scaling, performance and full calculator-independence runtime checks remain pending/NOT VERIFIED.
- Provisional performance targets remain unverified pending later benchmark measurements and owner approval.
- Phases 2–8 remain **Proposed** (not approved, started, completed or accepted), and all requirements remain unimplemented.

## Acceptance statement

**M0 — Project Documentation and Specification Baseline is ACCEPTED as of 30 December 2026.** As of this acceptance, Phase 1 was authorised to proceed but had not been started or completed; current Phase 1 progress/status is tracked in `PROJECT-ROADMAP.md` and `docs/phase-01-verification-record.md`. Technical limitations, TBD decisions and later phase statuses remain visible in the accepted roadmap and related documents.

**Post-acceptance owner decision (UI construction):** The Project Owner subsequently selected **Luau code-built UI** as the primary UI construction approach, managed through Rojo; Hybrid UI is permitted only as an optional future approach if specific visual design requirements justify it and is not required for Phase 1. This decision is recorded in `docs/phase-01-entry-plan.md` and does not change the M0 acceptance scope, runtime/performance exclusions or other TBD decisions.
