# My Solar Roblox Simulator — Development Roadmap

> **Status: ACCEPTED — M0 baseline (30 December 2026); Phase 1 ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026); scope amended 30 December 2026; Phase 2 entry decisions recorded 31 December 2026 (entry gate partially satisfied); Phase 2 initial defaults recorded 31 December 2026; ODR-10 limited prototype visual scope and ODR-11 Controlled Prototype-First Gate recorded 31 December 2026; Phase 2 specification ACCEPTED BY OWNER 31 December 2026 (`docs/phase-02-specification-owner-acceptance.md`) and full Phase 2 implementation, including the ODR-10 limited 3D visual prototype, AUTHORISED 31 December 2026 (`docs/phase-02-implementation-owner-authorisation.md`); Phase 3 not authorised.** M0: **ACCEPTED** (`docs/phase-00-owner-acceptance.md`). Phase 1: **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** (`docs/phase-01-owner-acceptance.md`), with deferred/NOT VERIFIED items preserved in `docs/phase-01-verification-record.md`. Phase 2 specification is ACCEPTED BY OWNER and full Phase 2 implementation, including the ODR-10 limited 3D visual prototype, is AUTHORISED (31 December 2026; `docs/phase-02-implementation-owner-authorisation.md`); implementation work has not yet been completed and Phase 3–8 remain **Proposed**. **Phase 2 implementation is AUTHORISED (31 December 2026; `docs/phase-02-implementation-owner-authorisation.md`) for the full Phase 2 scope; Phase 3 remains not authorised:** Owner decisions dated 31 December 2026 (`docs/phase-02-entry-decision-record.md`) record high-level direction for seven physical/visual fields (replacing `panel_orientation` with independent `panel_azimuth_deg` and `panel_tilt_deg`), and `docs/phase-02-initial-defaults-owner-decision.md` records Owner-approved initial simulator defaults for all seven fields; `panel_rating_wp` range `100–1,000 Wp` and `array_spacing_m` range `1.0–20.0 m` are Owner-accepted in `docs/phase-02-prototype-first-specification.md` (ACCEPTED BY OWNER, 31 December 2026; `docs/phase-02-specification-owner-acceptance.md`). ODR-10 (`docs/phase-02-prototype-first-owner-decision.md`) includes only a limited 3D prototype visual subset in Phase 2 and retains remaining Phase 3 work; ODR-11 approves the Controlled Prototype-First Gate (critical contract/validation/integrity/data-safety rules clear before related implementation; non-critical visual details may remain `Provisional`; provisional is not `Approved`). Remaining technical specifications remain pending/provisional/deferred/requires-testing and implementation is authorised only within the full Phase 2 scope; Phase 3 and other out-of-scope work require separate explicit authorisation. **Owner scope decision dated 30 December 2026:** Roblox Simulator manages only physical/visual configuration; all 22 financial-model parameters belong exclusively to the standalone Web Calculator; Roblox must not expose/edit/calculate/manage them; optional future handoff is physical/visual prefill candidates only, design-level; API/backend/auth/transport/calculator-side implementation requires future separate authorisation. See `docs/scope-impact-report-roblox-calculator-separation.md`, `docs/phase-02-entry-decision-record.md` and `docs/phase-02-initial-defaults-owner-decision.md`. M0/Phase 1 acceptance is not evidence that deferred tests or performance validation have passed. Each phase requires explicit owner approval before implementation begins.

Related documents: `AGENTS.md`, `docs/MY-SOLAR-SIMULATOR-SRS.md`, `docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md`, `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`.

## Roadmap principles

- The project consists of two **independent applications**: My Solar Roblox Simulator (visual configuration/simulation) and My Solar Investment Calculator (web-based financial assessment using the existing Python engine). Both must remain independently usable; neither requires the other to be active.
- The Python Solar Investment Calculator remains the sole authoritative financial engine. No phase implements a second financial engine in Luau or displays financial assessment results in Roblox.
- Integration between the applications is optional and user-initiated. Receiving transferred data must never automatically execute a financial calculation; the user must explicitly review and confirm assumptions in the web calculator before calculation, and results are displayed in the web calculator.
- **Roblox manages only physical/visual configuration; all 22 financial-model parameters belong exclusively to the standalone Web Calculator.** Roblox MUST NOT expose, edit, calculate or manage financial-model parameters, a financial parameter registry/snapshot, or a financial-parameter editor UI. Physical configuration fields are the seven fields (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout`); their high-level definition direction is recorded in `docs/phase-02-entry-decision-record.md` and initial simulator defaults in `docs/phase-02-initial-defaults-owner-decision.md`; `panel_rating_wp` range `100–1,000 Wp` and `array_spacing_m` range `1.0–20.0 m` are Owner-accepted in `docs/phase-02-prototype-first-specification.md`, while other valid ranges, limits, precision rules, angle conventions, validation rules and constraints remain pending, provisional or deferred (the `farm_layout` option list is approved as closed: `rectangular`, `land_fitted`, `custom`); capacity discrepancies are warned about, never silently overwritten.
- Mock results are always labelled `DEMO DATA — NOT FINANCIAL OUTPUT`.
- Large logical panel counts are represented by grouped visual representations, never one Roblox instance per logical panel.
- Each phase ends with a review gate; later phases may be re-scoped after what is learned.
- Keep the initial version lightweight and standalone: a working Roblox **physical/visual configuration** prototype, configuration display, and basic scenario exploration where practical; Roblox works without the calculator/API or Roblox-to-calculator data transfer, while normal Roblox platform connectivity is still required (offline Roblox operation is neither required nor promised). The web calculator works without Roblox and exclusively owns all 22 financial-model parameters/calculation outputs. Optional calculator handoff (approved physical/visual prefill candidates only, calculator validation/user review/confirmation/defaults/user entry, no auto calc), Excel and direct API integration are later future-integration milestones requiring separate authorisation, not mandatory initial deliverables/prerequisites; Phase 2 handoff contract work is design-only and does not implement transport/API/backend/auth; multiplayer, persistent storage, analytics and advanced scenario management are not required for the initial version.
- Release scope may be an explicitly approved and completed subset of phases (see Phase 8), rather than every phase.
- Sequence note: the optional Roblox-to-calculator integration (Phase 6) is a later optional milestone; Excel data exchange (Phase 7) remains an optional future enhancement. The intended long-term integration is an optional Roblox-to-web-calculator API, but no endpoint/backend exists today and it is not a prerequisite for standalone use.

## Milestones

| Milestone | Meaning | Target gate |
|---|---|---|
| M0 | Foundation approved: documentation consistent and owner decisions recorded | End of Phase 0 |
| M1 | Rojo workflow verified in Studio and navigable standalone UI shell exists | End of Phase 1 |
| M2 | Physical/visual configuration contract, validation, server-authoritative state, verification and limited ODR-10 prototype visual subset working under Controlled Prototype-First Gate (no financial parameter management in Roblox) | End of Phase 2 |
| M3 | Procedural 3D farm configuration prototype benchmarked | End of Phase 3 |
| M4 | Standalone demonstration experience complete (configuration summary/demo placeholders, basic scenarios, optional visual timeline) | End of Phase 5 |
| M5 | Optional Roblox-to-calculator handoff works end-to-end: user-initiated transfer, calculator validation/prefill, user review and explicit confirmation before Python calculation and web results display | End of Phase 6 |
| M6 | Excel workbook exchange works through a trusted processor (optional, if approved) | End of Phase 7 |
| M7 | v0.1.0 release approved and tagged | End of Phase 8 |

**Milestone status (31 December 2026):** M0 is **ACCEPTED** (`docs/phase-00-owner-acceptance.md`); Phase 1/M1 gate is **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** (`docs/phase-01-owner-acceptance.md`); M2 scope includes ODR-10 limited prototype visual subset and Controlled Prototype-First Gate ODR-11 (`docs/phase-02-prototype-first-owner-decision.md`); M2–M7 are not yet achieved.

---

## Phase 0 — Foundation and Specifications

**Status:** ACCEPTED — M0 accepted by the Project Owner on 30 December 2026 (`docs/phase-00-owner-acceptance.md`). Documentation baseline accepted; no runtime, Rojo, Luau or performance validation is implied.

**Objective:** Establish an agreed, consistent foundation for scope, architecture, conventions and Rojo structure before any application code is written.

**Scope:** Repository inspection; initial documentation; proposed Rojo structure and `default.project.json`; owner decision list. No application code, no tool installation, no Rojo configuration file created yet.

**Main tasks:**
- Inspect existing repository, README, Git state and local tool availability.
- Read the original calculator's registry and docs (read-only) to align parameter and exchange assumptions.
- Prepared `AGENTS.md`, this roadmap, SRS, architecture and development guidelines as DRAFT; the five-document baseline was subsequently accepted at M0 on 30 December 2026 (`docs/phase-00-owner-acceptance.md`).
- Record open decisions and unverified items.
- Owner reviews and approves or amends the documents and proposed Rojo structure.

**Expected deliverables:** `AGENTS.md`, `PROJECT-ROADMAP.md`, `docs/MY-SOLAR-SIMULATOR-SRS.md`, `docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md`, `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`; owner decision record.

**Dependencies:** None.

**Acceptance criteria:**
- All five documents exist and are mutually consistent (scope, phase names, parameter baseline, data contract, visual config names).
- Repository inspection findings and unverified claims are reported.
- No application code, financial logic, backend, commit or push performed as part of this phase.
- Owner signs off M0 and records decisions on open items.

**Risks / considerations:** Documents may drift from implementation unless updated per phase; Rojo and Roblox Studio behaviour cannot be verified in this environment; scope may creep toward a financial tool.

---

## Phase 1 — Rojo Workflow and Roblox UI Shell

**Status:** ACCEPTED WITH EXPLICIT DEFERRED ITEMS — formal Project Owner acceptance recorded 30 December 2026 (`docs/phase-01-owner-acceptance.md`). Phase 1 foundation/Luau UI shell and owner-observed Studio verification are accepted; deferred items remain NOT VERIFIED/deferred in `docs/phase-01-verification-record.md` and are not completed tests. Phase 1 entry plan: `docs/phase-01-entry-plan.md`; verification record: `docs/phase-01-verification-record.md`. Phase 2 requires separate planning and Project Owner authorisation.

**Objective:** Establish a working local Rojo-to-Studio workflow and a navigable UI shell with clearly labelled placeholder states.

**Scope:** Create approved `default.project.json` and `src/` folders; minimal client/server entry scripts; UI screens for Configuration, Visualisation, Results and Scenarios (empty/placeholder states only); placeholder error states; development notes. No real parameter registry, no generation, no mock result values beyond obvious placeholders.

**Main tasks:**
- Verify Rojo version and Studio plugin/sync behaviour in the owner's Studio environment.
- Create project mappings and minimal entry scripts.
- Build a UI shell with navigation and a consistent visual style.
- Show explicit "not implemented" / `DEMO DATA — NOT FINANCIAL OUTPUT` states where content is placeholder.
- Document the Studio test checklist and verify manually.

**Expected deliverables:** Approved Rojo project file and source tree; runnable Roblox place for local development; UI shell; updated dev setup notes; Studio verification record.

**Dependencies:** Phase 0 (M0).

**Acceptance criteria:**
- `rojo serve` (or owner-approved equivalent) syncs project into Roblox Studio; verified and recorded by a human in Studio. Rojo configuration and Luau features are verified against the installed Rojo toolchain and current Roblox Studio, with a verification record (NFR-008).
- User can navigate between the four placeholder screens; no runtime errors in output.
- Roblox runs standalone without the web calculator, calculator API or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation is neither required nor promised); the web calculator remains usable without Roblox.
- No financial calculations, no procedural farm generation and no per-panel instances.
- Placeholder content is clearly labelled as not implemented/demo; explicit empty/loading/integration-unavailable/unimplemented states are present where applicable (FR-023).

**Risks / considerations:** Agent Linux environment lacks Roblox Studio; owner-observed Studio verification was recorded 30 December 2026. Owner-approved UI approach is Luau code-built UI (Hybrid UI optional future only, not required for Phase 1). Explicitly deferred runtime/quality checks remain NOT VERIFIED as listed in the acceptance/verification records.

---

## Phase 2 — Physical/Visual Configuration Contract, Validation and Limited Prototype Visual Subset (Scope amended 30 December 2026; ODR-10/ODR-11 recorded 31 December 2026)

**Status:** **Specification accepted by Owner — full Phase 2 implementation authorised (31 December 2026; `docs/phase-02-implementation-owner-authorisation.md`); Phase 3 not authorised.** Scope amended by Project Owner decision dated 30 December 2026: Roblox physical/visual configuration only; financial-registry snapshot, financial-parameter editor and financial-parameter validation are removed from Roblox scope. Project Owner Phase 2 entry decisions recorded 31 December 2026 (`docs/phase-02-entry-decision-record.md`): entry gate partially satisfied; initial simulator defaults recorded in `docs/phase-02-initial-defaults-owner-decision.md`; Prototype-First Specification recorded as ACCEPTED BY OWNER (31 December 2026; `docs/phase-02-specification-owner-acceptance.md`) in `docs/phase-02-prototype-first-specification.md`; Owner-accepted ranges `panel_rating_wp` `100–1,000 Wp` and `array_spacing_m` `1.0–20.0 m`; ODR-10 limited Phase 2 3D prototype visual scope and ODR-11 Controlled Prototype-First Gate recorded in `docs/phase-02-prototype-first-owner-decision.md`; full Phase 2 implementation AUTHORISED 31 December 2026 (`docs/phase-02-implementation-owner-authorisation.md`). See `docs/scope-impact-report-roblox-calculator-separation.md` for deliverable classifications and traceability.

**Objective:** Establish a lightweight standalone Roblox **physical/visual configuration** foundation: a versioned physical/visual configuration contract/model for the seven physical fields (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout`; high-level definition direction and initial defaults recorded 31 December 2026), physical/visual validation, physical/visual configuration UI/server-authoritative state, a **design-level** future handoff contract separating Roblox physical data, approved derived values, calculator-owned financial parameters, calculator defaults/user-entered values, validation/confirmation requirements, contract version/provenance, and the ODR-10 limited 3D visual prototype subset (visual generation from physical configuration, visual panel layout display, camera exploration and regeneration after valid configuration changes). Existing contract/validation/state/verification/handoff deliverables remain required. No financial-model parameter management/calculation in Roblox; no transport/API/backend/auth/calculator-side implementation; full scalable Phase 3 generation/benchmark work is not included.

**Phase 2 entry gate (partially satisfied):** The Owner's 31 December 2026 record approves in principle the seven physical/visual fields and replaces `panel_orientation` with two independent fields, `panel_azimuth_deg` and `panel_tilt_deg`. The subsequent Owner decision (`docs/phase-02-initial-defaults-owner-decision.md`) records initial simulator defaults for all seven fields: `panel_count = 500000`, `panel_rating_wp = 550`, `land_area_ha = 400` (400 ha = 4,000,000 m² = 4 km²), `array_spacing_m = 5.0` (row pitch: horizontal distance between equivalent reference points on two adjacent panel rows, not clear physical gap), `panel_azimuth_deg = 180`, `panel_tilt_deg = 15`, `farm_layout = rectangular` (standard rectangular land area with system-generated length and width). These are simplified visual simulator defaults, not engineering specifications or validated real-world design parameters. The `farm_layout` option list is approved as a closed list: `rectangular` (standard rectangular layout), `land_fitted` (automatic panel layout within land boundary), `custom` (user determines number and position of layout blocks). The Prototype-First Specification (`docs/phase-02-prototype-first-specification.md`, ACCEPTED BY OWNER, 31 December 2026; `docs/phase-02-specification-owner-acceptance.md`) records Owner-accepted ranges `panel_rating_wp = 100–1,000 Wp` and `array_spacing_m = 1.0–20.0 m` and classifies remaining items as `Approved`, `Provisional`, `Deferred` or `Requires testing`; provisional recommendations are not Owner-approved specifications. ODR-10 (`docs/phase-02-prototype-first-owner-decision.md`) includes only the limited 3D prototype visual subset in Phase 2; ODR-11 approves the Controlled Prototype-First Gate: configuration contract, related validation rules, logical panel count integrity and data safety rules must be clear, explicit, deterministic and testable before related implementation begins; `Provisional` validation rules may be used only if clearly defined, testable and data-integrity safe; critical ambiguous rules must not be implemented on assumptions; `Provisional` is temporary defined rule, never `Approved`, reviewable after prototype; non-critical visual details may remain `Provisional`. Exact types where unresolved, other ranges, precision rules, angle conventions, validation rules and constraints remain pending/provisional/deferred/requires testing; changes to Owner decisions/contract/data integrity require Owner approval. Placeholder-only UI is excluded from Phase 2 by default; `derived_visual_capacity_mwp` remains optional and not a mandatory prototype criterion; automatic mapping to calculator `capacity_mwp` is excluded unless separately approved; the future handoff contract is documentation/design only; API/backend/authentication/transport/calculator changes are outside Phase 2. Phase 2 implementation authorisation is recorded in `docs/phase-02-implementation-owner-authorisation.md` (31 December 2026) for the full Phase 2 scope; Phase 3 and other out-of-scope work remain not authorised.

**Scope:** Physical/visual configuration contract/model for `panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout` only (high-level definition direction, initial defaults, closed `farm_layout` option list and Owner-accepted `panel_rating_wp`/`array_spacing_m` ranges recorded; remaining non-critical visual details `Provisional`/`Deferred`/`Requires testing` per Prototype-First Specification); approved physical/visual metadata/configuration UI model (placeholder-only UI excluded by default); shared pure validation for physical/visual fields; server-authoritative physical/visual configuration state and minimal remote flow if required; design-level future handoff contract documentation (no transport/API); tests and Phase 2 verification record; ODR-10 limited 3D prototype visual subset (visual generation from physical configuration, visual panel layout display, camera exploration, regeneration after valid configuration changes). Optional derived visual estimate `derived_visual_capacity_mwp = panel_count × panel_rating_wp / 1,000,000` only after owner definitions, optional and not a mandatory prototype criterion, never automatically mapped to calculator `capacity_mwp`. **Out of Roblox Phase 2:** 22-parameter financial registry snapshot/generator/loader; financial parameter editor UI; financial parameter/cross-field validation (`debt_tenor_years <= ppa_term_years` belongs to calculator); financial defaults/calculation; automatic mapping `derived_visual_capacity_mwp` to calculator `capacity_mwp`; API/backend/auth/transport/calculator-side receiving/prefill/confirmation implementation; calculator repository changes; remaining Phase 3 scalable generation architecture evaluation, grouped representation refinement, chunking/streaming/LOD, stress testing, instance budgets and benchmark report.

**Main tasks:**
- **Controlled Prototype-First Gate (ODR-11):** configuration contract, related validation rules, logical panel count integrity and data safety rules must be clear, explicit, deterministic and testable before related implementation begins; `Provisional` validation rules may be used if clearly defined, testable and data-integrity safe; critical ambiguous rules must not be implemented on assumptions; `Provisional` means a temporary defined rule (not vague), is not `Approved`, and remains reviewable after prototype evaluation; non-critical visual details may remain `Provisional`; changes to Owner decisions/config contract/data integrity require Owner approval; Owner control over scope and implementation is retained.
- Define versioned physical/visual configuration contract/data model and internal technical placeholders/constants only within approved scope (design/data-model scaffolding only; does not imply automatic TBD UI display); ensure no 22 financial-model parameters, financial registry snapshot, financial defaults/ranges or financial-parameter UI exist in Roblox. Placeholder-only UI is excluded from Phase 2 by default; any exception requires separate Owner approval and does not constitute completed physical configuration functionality.
- Implement shared pure physical/visual validation once configuration contract, related validation rules, logical panel count integrity and data safety rules are clear, explicit, deterministic and testable and implementation is authorised: required physical fields, numeric/type/finiteness/approved ranges/permitted values/enums and clearly defined/testable/data-integrity-safe `Provisional` validation rules, unknown fields, clear field-level errors; critical ambiguous rules not assumed; client feedback and authoritative server validation only. Do not implement financial-parameter/cross-field validation in Roblox.
- Extend `ConfigService`/minimal remote flow for server-authoritative accepted physical/visual configuration state, last-valid retention on invalid submission, reset to the Owner-approved initial physical defaults; validate/rate-limit/size-bound physical remote payloads; no persistence/DataStore/financial state.
- Implement configuration UI integration for approved physical/visual fields (metadata read-only, value editing only, category/field grouping as approved, reset/errors/empty/invalid states as applicable); no 22 financial-model parameter editor. Placeholder-only UI is excluded from Phase 2 by default.
- Implement only the ODR-10 limited 3D prototype visual subset: visual generation from physical/visual configuration, visual panel layout display, camera exploration, regeneration after valid configuration changes, using the deterministic `Provisional` geometry/capacity model in `docs/phase-02-prototype-first-specification.md` §6.0 (normative exact rational/integer squared grid-boundary inequalities `C_max = max{C∈Z>=0:(C×p_w)^2 <= 2A}`, `R_max = max{R∈Z>=0:(R×s)^2 <= A/2}` from decimal inputs; approximate sqrt/floating division must not decide boundaries; any alternative arithmetic method conforming only if mathematically proven to return exactly the same `C_max`/`R_max` as the normative exact inequalities for every valid input (smaller conservative capacity non-conforming; approximate methods must refine/verify to exact maximum; no conservative undercount or implementation-specific reduction); no positive epsilon; logical column/row pitches separate from visual object size; row-major unique slot mapping; authoritative integer `cols_max`/`rows_max`/`cols_i`/`rows_i` and custom `capacity_i = cols_i × rows_i`; formulas for `rectangular`, `land_fitted`, `custom`; permitted identical `rectangular`/`land_fitted` slot coordinates on rectangular land with distinct semantic purposes; custom positive integer `B` in submitted block-list order, `B > panel_count` and valid zero-assigned empty blocks permitted; global-grid-aligned custom blocks with disjoint cell ranges/touching boundaries allowed; current-session active-configuration regeneration preserves block order, changing `B` starts new order/allocation, UI close/reopen/reload/cross-session persistence/DataStore `Deferred`/outside Phase 2 scope; clear rejection on invalid/insufficient per-block or total capacity). Preserve exact logical panel count; use grouped visual representations; invalid/failed generation retains last valid scene/configuration with clear error. `derived_visual_capacity_mwp` remains optional and not a mandatory prototype criterion.
- **Design-level future handoff contract:** document/define data categories/types (not transport) distinguishing physical/visual data originating from Roblox, optional derived values only if separately approved, calculator-owned financial-model parameters, calculator defaults/user-entered values for missing financial inputs, validation and explicit user-confirmation requirements, contract version/provenance. No API endpoints, HTTP/JSON transport, backend, auth, auto-send or calculator-side implementation.
- Add tests/assert-based self-checks for shared physical/visual validation/contract logic; static/source checks; owner-observed Studio verification record when runtime tests can be performed; preserve Phase 1 deferred items separately. Performance limits and actual grouping ratios from prototype visual work are `Requires testing`, not assumed.

**Expected deliverables:** Versioned physical/visual configuration contract/data model; Owner decision/specification records (initial defaults, closed `farm_layout` list and Owner-accepted ranges recorded; remaining items classified); shared physical/visual validation module with tests/self-checks; configuration UI integration; server-authoritative physical/visual configuration state/minimal remote flow if required; design-level future handoff contract documentation with data categories/version/provenance; Phase 2 verification record; ODR-10 limited 3D visual prototype subset (generation, visual layout display, camera exploration, regeneration). **No registry snapshot/generator, financial-parameter editor, financial registry metadata model, financial parameter validation or calculator-repository deliverables in Roblox.** **Phase 2 deliverables are retained; the visual prototype subset does not replace contract, validation, server state, verification or handoff design.**

**Dependencies:** Phase 1 (M1); recorded Owner decisions ODR-10/ODR-11 and controlled prototype-first gate clarity for critical contract/validation/integrity/data-safety rules; recorded separate explicit Phase 2 implementation authorisation (`docs/phase-02-implementation-owner-authorisation.md`, 31 December 2026).

**Acceptance criteria:**
- Roblox configuration contract/UI/state manages only physical/visual configuration; no 22 financial-model parameters are exposed, edited, validated, calculated or managed in Roblox; no financial registry snapshot/generator/editor exists in Roblox; calculator owns all 22 financial-model parameters/registry unchanged.
- **Controlled Prototype-First Gate (ODR-11):** configuration contract, related validation rules, logical panel count integrity and data safety rules are clear, explicit, deterministic and testable before related implementation; `Provisional` validation rules are allowed only if clearly defined, testable and data-integrity safe; critical ambiguous rules are not implemented on assumptions; only `Approved`, `Provisional`, `Deferred` and `Requires testing` statuses are used; provisional recommendations are not labelled `Approved`; changes to Owner decisions/contract/integrity require Owner approval; Owner control over scope and implementation remains.
- Shared physical/visual validation rejects missing required physical fields, invalid type/non-finite values, out-of-range values, unknown fields and invalid permitted values/enums with clear field-level errors; client feedback is followed by authoritative server validation for physical/visual configuration only; payload/rate limits apply; rejected input retains last valid physical/visual configuration; no financial-parameter or cross-field financial rules in Roblox.
- Physical/visual configuration UI displays only approved physical fields with read-only metadata/value-only editing/reset using the Owner-approved initial physical defaults/explicit invalid/loading/error states as applicable; no financial-parameter editor; optional `derived_visual_capacity_mwp` (not a mandatory prototype criterion) is clearly labelled derived visual estimate, distinct from calculator-owned `capacity_mwp` (never overwritten); no automatic mapping to `capacity_mwp`.
- **ODR-10 limited visual prototype subset:** visual generation from physical configuration, visual panel layout display, camera exploration and regeneration after valid configuration changes work; exact logical panel count is preserved with grouped visual representations and every successful layout represents all logical panels; no one object per logical panel; no partial layout shown as complete; `rectangular` rejects overflow; `land_fitted` allows leftover empty only after all panels placed else rejects; `rectangular` and `land_fitted` may produce identical slot coordinates on rectangular land (`Provisional` Owner-confirmed behavior; distinct semantic purposes retained); `custom` requires positive integer `B` in submitted block-list order, preserves current-session active-configuration block order during regeneration (`Provisional`), starts a new submitted list/allocation when `B` changes, permits `B > panel_count` with valid zero-assigned empty blocks, and rejects invalid block positions or insufficient per-block or total block capacity; grid-boundary decisions use normative exact rational/integer squared inequalities, or an alternative arithmetic method mathematically proven to return exactly the same maximum `C_max`/`R_max` for every valid input (smaller conservative capacity non-conforming; approximate methods must refine/verify to exact maximum); UI close/reopen/reload/cross-session persistence/DataStore are `Deferred`/outside Phase 2 scope; these prototype behaviour rules are `Provisional` where not Owner-decided; invalid/failed generation rejects and retains last valid configuration/scene with clear error; 1:1000 grouping ratio is illustrative only and not a pass/fail criterion; actual representation counts/performance `Requires testing` and reported honestly.
- Design-level future handoff contract distinguishes physical data originating from Roblox, optional derived values only if separately approved, calculator-owned financial-model parameters, calculator defaults/user-entered values for missing financial inputs, validation/user-confirmation requirements, contract version/provenance; states physical data is prefill candidates only; no transport/API/backend/auth/auto-send/auto-calc/calculator-side implementation. Placeholder-only UI is excluded by default; mapping `derived_visual_capacity_mwp` to calculator `capacity_mwp` requires separate Owner approval; calculator repository unchanged.
- Standalone Roblox works without calculator/API/data transfer (normal platform connectivity; offline not required/promised); web calculator remains standalone and unchanged.
- Shared physical/visual validation logic has tests/assert-based self-checks that actually run and are reported; Phase 1 deferred items remain not completed tests and are not silently marked passed; Phase 2 verification record also covers the limited visual prototype subset and explicitly distinguishes what remains for Phase 3.

**Risks / considerations:** Prototype-first allows provisional non-critical visual recommendations, but configuration contract, related validation rules, logical panel count integrity and data safety rules must be clear, explicit, deterministic and testable before related implementation per ODR-11; clearly defined/testable/data-integrity-safe `Provisional` validation rules may be used, critical ambiguous rules must not be assumed, and provisional recommendations (2:1 land ratio, panel dimensions, layout algorithms, grouping ratio, simple validation details) are not Owner decisions and must not be labelled `Approved`; custom/overflow/fit logic is provisional/deferred/testing and must not silently alter logical panel count; actual performance and grouping counts require Studio testing and 1:1000 is illustrative only. Initial defaults and closed `farm_layout` option list are recorded in `docs/phase-02-initial-defaults-owner-decision.md`, and Owner-accepted ranges are recorded in `docs/phase-02-prototype-first-specification.md`; defaults must not be mistaken for technical limits or validated engineering parameters; avoid inventing specs. ODR-10 includes only the limited prototype visual subset in Phase 2; full Phase 3 scalable generation/benchmark deliverables remain Phase 3. Placeholder-only UI is excluded by default; do not treat any separately approved placeholder-only UI as completed physical configuration functionality. Do not retain/import financial registry snapshot/editor/validation infrastructure in Roblox; all 22 financial parameters/calculator registry stay calculator-owned. Derived visual value uses distinct `derived_visual_capacity_mwp` and any mapping to calculator `capacity_mwp` is excluded unless separately approved and must never silently overwrite it. Handoff design must remain design-only; do not drift into API/transport/backend/auth/calculator-side implementation or calculator-repository changes. Avoid overengineering/persistence/multiplayer; physical/visual rules shared client/server; tests need owner-approved execution mechanism; Studio runtime verification requires owner environment.

---

## Phase 3 — 3D Solar Farm Scalable Generation, Configuration and Benchmarking

**Status:** Proposed. **ODR-10 note (31 December 2026):** the limited Phase 2 prototype visual subset includes basic visual generation from physical configuration, visual panel layout display, camera exploration and regeneration after valid configuration changes. Phase 3 retains the remaining scalable generation, optimisation, evaluation and benchmark work; the whole Phase 3 scope was not transferred to Phase 2.

**Objective:** Extend the Phase 2 visual prototype into a scalable, deterministic, grouped 3D solar farm generation foundation with performance measured and documented.

**Scope:** Remaining Phase 3 work: execution-side evaluation (server or client) for scalable generation; grouped array representation refinement; spatial chunking/streaming and LOD strategy; pure layout maths refinement; scalable generation implementation and any advanced camera/regeneration refinement needed for large scenes; reproducible scale benchmarks, stress testing and instance budgets; logical/visual/instance count and frame-time reporting; Phase 3 benchmark report. Basic prototype generation/display/camera/regeneration is already in Phase 2 per ODR-10. No financial results.

**Main tasks:**
- Evaluate whether scalable visual farm generation should run on the server or client in Phase 3; choose the simplest approach providing acceptable performance and consistency. The server remains authoritative for accepted configuration; avoid unnecessary networking/replication complexity.
- Evaluate and refine grouped representation options (array blocks, rows/tables, chunked coarse geometry) against Studio measurements.
- Refine pure layout maths (land area, spacing, orientation, layout pattern) separate from instance creation; incorporate Owner-approved field decisions and clearly labelled provisional/deferred/testing items without treating them as approved specs.
- Implement scalable/chunked generation on the evaluated side; enable/verify streaming and LOD behaviour where relevant.
- Refine camera/exploration and regeneration for scalable scenes as needed; basic prototype camera/regeneration remains Phase 2 scope per ODR-10; retain last valid scene on failure.
- Display/record logical panel count, number of visual panel representations and (for developers) actual instance count.
- Run reproducible benchmark scenes (small, default 30 MWp example, stress case such as 1,000,000 logical panels) and record, per tested configuration: logical panel count, visual representation count, actual Roblox instance count and observed frame time with device/Studio context. Treat 30 FPS / 2-second targets as provisional until benchmarked and owner-approved.

**Expected deliverables:** Phase 3 layout/generation refinement with tests, scalable/chunked generation implementation, streaming/LOD notes, benchmark report with measured values, updated architecture notes. Basic prototype visual generation/display/camera/regeneration screen from ODR-10 is delivered in Phase 2, not duplicated as a replacement for Phase 2 deliverables.

**Dependencies:** Phase 2 (M2) including ODR-10 limited prototype visual subset and retained contract/validation/server-state/verification deliverables.

**Acceptance criteria:**
- Same configuration produces the same layout; changing visual parameters visibly updates the farm.
- No one-part-per-logical-panel approach; instance count is sub-linear versus logical panel count and stays within an owner-approved budget.
- Logical panel count, visual representation count, actual Roblox instance count and observed frame time are clearly distinguished and recorded in the benchmark report with device/Studio context.
- Interactive camera is usable on the target device for the default demonstration scene (building on the Phase 2 prototype camera); measured result recorded honestly; provisional targets are not treated as mandatory thresholds before owner approval.
- Extreme configurations show a clear warning or degraded representation rather than claims of million-panel individual rendering.
- Failed regeneration retains the last valid configuration/scene and displays a clear error; invalid input does not destroy the last valid scene/configuration (NFR-007).
- Roblox visual configuration and generation work standalone without the calculator, calculator API or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation is neither required nor promised); no financial calculations occur.

**Risks / considerations:** Roblox rendering limits are device-dependent and unverified here; coordinate/precision and streaming behaviour must be tested; LOD appearance may be distracting; benchmark scenes must not be mistaken for real projects; server-side and client-side generation trade-offs (simplicity, networking, consistency, performance) must be judged from measurements. Phase 3 must not be claimed complete merely because the limited Phase 2 prototype visual subset exists.

---

## Phase 4 — Configuration Summary and Demo Placeholder Results

**Status:** Proposed.

**Objective:** Present physical/visual configuration information and any clearly labelled demo/placeholder display without calculating or claiming real financial assessment results in Roblox.

**Scope:** Physical/visual configuration summary and dashboard placeholder panels (no 22 financial-model parameters), loading/empty/unavailable states, provenance badge, and a user-initiated "continue to financial assessment" entry point placeholder (disabled/unavailable until optional future integration is approved and implemented; approved physical/visual prefill candidates only). Mock results are clearly labelled `DEMO DATA — NOT FINANCIAL OUTPUT`. No financial calculation logic or financial-parameter management; real financial results are displayed only in the web calculator.

**Main tasks:**
- Define display-only placeholder view model and configuration summary; do not implement or imply real engine results in Roblox.
- Build dashboard UI with the `DEMO DATA — NOT FINANCIAL OUTPUT` banner on every mock view.
- Add empty, loading, unavailable/not-implemented and invalid-data states.
- Add a clearly labelled, user-initiated handoff placeholder only if approved; it must never auto-send data or auto-run calculations.
- Verify no numeric transformations beyond formatting except already-approved simple visual configuration values (optional `derived_visual_capacity_mwp` clearly labelled if approved; never calculator-owned `capacity_mwp`).

**Expected deliverables:** Configuration summary/dashboard UI, mock result fixture clearly labelled, display-state tests/checklist, user-initiated handoff placeholder if in scope.

**Dependencies:** Phase 1 (UI shell), Phase 2 (contract).

**Acceptance criteria:**
- Every mock result view carries the exact label `DEMO DATA — NOT FINANCIAL OUTPUT` and never presents mock/visual values as a financial assessment result.
- Roblox never marks a result as calculated, never invents financial results, and never auto-sends configuration or triggers a calculation; standalone dashboard works without calculator/API access or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline operation neither required nor promised).
- No financial formulas or financial assessment indicators exist in Luau; simple visual configuration values are clearly labelled visual/derived.
- Explicit empty, loading, integration-unavailable and unimplemented states are present and verified without fake calculated data or invented financial results (FR-023).
- Dashboard renders gracefully when no data or calculator is available.

**Risks / considerations:** Users may mistake mock values for real analysis; ensure labels are visible, not hidden in tooltips; keep scope to presentation; do not let a handoff CTA make Roblox depend on the calculator.

---

## Phase 5 — Project Save/Load

**Status:** CLOSED — OWNER APPROVED WITH EXPLICIT DEFERRED ITEMS
**Owner approval date:** 3 January 2027
**Scope authority:** Phase 5 Scope Revision 2 — OWNER-APPROVED
**Closure basis:** Explicit Deferred Items

**Supersession note:** The earlier proposed “Scenario Management and Accelerated Visual Timeline” scope is superseded by the approved Phase 5 Scope Revision 2 Project Save/Load scope. Accelerated energy production, financial simulation or calculator integration was not implemented.

**Final work-package status:**

| Work Package | Final Status |
|---|---|
| P5-WP1 — Project Save/Load Technical Design and Data Contract | ACCEPTED / CLOSED |
| P5-WP2 — Persistent Project Save/Load Implementation | IMPLEMENTED / VERIFIED THROUGH P5-WP3 |
| P5-WP3 — Targeted Verification and Owner Acceptance | ACCEPTED WITH EXPLICIT DEFERRED ITEMS |
| Phase 5 | CLOSED |

**Completed scope:**
- Persistent per-account project storage using `MySolarProjects_v1` and per-user key `user_<Player.UserId>`.
- Save, List, Load and Delete of named project configurations.
- Server-authoritative configuration persistence from `ConfigService`.
- Exactly the seven existing physical configuration fields retained; no new physical fields or financial parameters.
- Maximum 20 saved projects per Roblox account.
- Duplicate-name detection with explicit replacement confirmation.
- Configuration-only Load without automatic visual regeneration; explicit Generate remains required.
- Project management UI inside the existing Configuration screen with vertical scrolling and fixed Generate action.
- Owner-observed published Roblox Player testing, including cross-session persistence and 20-project limit observation (`Saved project limit reached.`).
- Formal verification and Owner acceptance recorded on 3 January 2027, followed by Owner-approved Phase 5 closure.

**Explicitly retained deferred/unverified items:**

| Item | Status |
|---|---|
| Two-account data isolation | NOT VERIFIED |
| Live DataStore failure/retry/concurrency | NOT VERIFIED |
| Automated live T2 DataStore evidence | NOT EXECUTED |
| T3 standalone Roblox Player verification | DEFERRED — UNVERIFIED |

Phase 5 closure does not mean these deferred items passed; they remain documented limitations. Future verification or remediation requires separate Owner authorization.

**References:** `docs/phase-05-wp1-technical-design.md`, `docs/phase-05-wp3-verification-report.md` (Revision 5.0), `docs/phase-05-wp3-owner-acceptance.md`, `docs/phase-05-wp3-t2-live-datastore-test-procedure.md`, `docs/phase-05-closure-review.md` (Revision 2.0), `docs/phase-05-closure-acceptance.md`.

**Risks / considerations:** Live two-account isolation and live DataStore failure/retry/concurrency remain unverified; no financial or energy-production calculation, calculator integration or persistent-data access outside the approved server-side project persistence scope was introduced.

---

## Phase 6 — Optional Roblox-to-Calculator Integration (Handoff and Future API)

**Status:** Proposed. Optional later milestone; not required for the basic standalone Roblox simulator or for standalone use of the web calculator. The intended long-term integration is an optional Roblox-to-web-calculator API, but no endpoint exists today and API design/auth/hosting remain future work.

**Objective:** Allow a user who chooses to continue from Roblox to financial assessment to transfer approved physical/visual configuration data as prefill candidates to the web calculator, where it is validated and presented for review because all 22 financial-model parameters are calculator-owned; the user reviews/confirms financial assumptions (including calculator defaults or user-entered values for missing financial inputs) before the existing Python engine calculates and the web calculator displays results. Both applications remain independently usable.

**Scope:** Optional future integration requiring separate authorisation: user-initiated handoff from Roblox to the web calculator of approved physical/visual prefill candidates only (no financial-model parameters from Roblox), starting with the simplest approved transport (manual copy-paste of physical configuration data is a candidate) and/or a future optional API. Receiving/validation/prefill/review/confirmation UI in the web calculator requires separately approved work in the original calculator repository. API design, authentication, transport, validation, error handling and hosting remain future technical work; no backend is implemented here. Receiving data never auto-executes calculation; results displayed in web calculator. Standalone Roblox and calculator behaviour unchanged.

**Main tasks:**
- Finalise the documented, owner-approved mapping from Roblox physical/visual fields to calculator prefill candidates (using the design-level handoff contract from Phase 2). Do not assume panel count/rating exist or that physical/visual data is sufficient for financial assessment; financial-model parameters remain calculator-owned.
- In Roblox (if approved): make approved physical/visual data available as prefill candidates and add an explicit user action to send/continue to calculator; no background/automatic transfer; handle unavailable/error states while leaving Roblox usable; never send financial-model parameters.
- In the web calculator (separate approved work): receive incoming physical/visual prefill candidates, validate structure/contract version/types/ranges/permitted values, reject or flag invalid values with clear messages and no partial silent application; never execute calculation merely on receipt.
- Present only approved mapped values as prefill candidates; distinguish physical prefill candidates received from Roblox, existing calculator defaults (including missing financial inputs), values entered/modified by the user, and values missing or invalid. Present inputs for user review; never silently overwrite financial assumptions or `capacity_mwp`; missing financial inputs use calculator defaults or user entry.
- Require an explicit user confirmation action before enabling/running calculation; then let the existing Python engine produce all financial results and display them in the web calculator.
- Compare optional `derived_visual_capacity_mwp` (`panel_count × panel_rating_wp / 1,000,000`) with calculator `capacity_mwp` only if both panel data/definitions are available/approved and the Project Owner separately approves the optional mapping; show discrepancy/validation warning and never silently overwrite `capacity_mwp`.
- If API is pursued later: document API contract/auth/error handling/hosting with owner approval; server-only `HttpService`; no credentials in Roblox clients; test failure paths and independence of standalone apps.

**Expected deliverables:** Approved handoff mapping/contract, Roblox user-initiated handoff interaction (if in scope), web-calculator receiving/validation/prefill review/confirmation flow (separate repo approval), tests, security notes, manual verification records.

**Dependencies:** Phase 2 (contract/validation), Phase 4 (configuration summary/handoff entry point if included); requires separate approved changes in `my-solar-invt-cal` for the web-calculator receiving/prefill/confirmation UI or optional API.

**Acceptance criteria:**
- Roblox remains fully usable without ever transferring data or contacting the calculator/API, within normal Roblox platform connectivity requirements (offline Roblox operation is neither required nor promised); the web calculator remains fully usable without Roblox or any Roblox data.
- No data transfer happens without an explicit user action; receiving/opening prefilled data never automatically executes the financial calculation.
- Incoming data is validated; values are clearly distinguished as received, default, user-modified, and missing/invalid; invalid data is rejected/flagged with clear errors and no silent overwrite of assumptions.
- Only explicitly approved mappings prefill calculator fields; user can review and modify assumptions and must explicitly confirm before calculation runs.
- The existing Python engine alone calculates results, which are displayed in the web calculator; Roblox does not calculate or display financial assessment results and never marks mock data as calculated.
- Capacity discrepancy warnings (where panel count/rating are available) do not silently overwrite `capacity_mwp`; panel count/rating are not assumed to exist.
- No credential/token/secret exists in Roblox clients or repository files; if API is implemented, auth/validation/error handling/hosting are owner-approved and documented.
- Security/privacy review for included integration features is completed; API integration is not a prerequisite for either standalone application.

**Risks / considerations:** Risk of coupling applications or auto-running calculations on receipt; field mapping and capacity mismatch ambiguity; changes to calculator repo require separate approval; hosting/auth/API cost and security if API is pursued; API limits/latency (verify official docs); ensure standalone apps never depend on integration; avoid duplicating calculations in Luau.

---

## Phase 7 — Excel Data Exchange (Optional Future Enhancement)

**Status:** Proposed. Future optional enhancement; not required for standalone Roblox or web calculator use and not a prerequisite for the initial working prototype.

**Objective:** Optionally support exchanging approved physical/visual configuration prefill-candidate data via Excel using the same handoff data contract, with workbook processing handled outside Roblox and all receiving/review/confirmation rules preserved in the web calculator; all 22 financial-model parameters remain exclusively calculator-owned.

**Scope:** Optional future Excel template aligned with the handoff contract and existing calculator conventions where practical; physical/visual prefill-candidate export/import flow through a trusted processor or approved calculator-side feature; all-or-nothing validation; size/type limits; reject formulas/macros as appropriate; no xlsx parsing in Roblox; no financial-model parameter management in Roblox; receiving workbook data never auto-executes a calculation. Does not require Phase 6 API; can use an owner-approved external/trusted converter (future separate approval; original calculator repo changes require separate approval).

**Main tasks:**
- Decide template structure and compatibility with the original calculator's Excel import/export conventions; keep scope optional and physical/visual-only from Roblox.
- Implement template handling in a trusted processor/calculator-side feature using shared validation rules and the calculator's authoritative parameter metadata; missing financial inputs remain calculator defaults/user entry and require review/confirmation.
- Enforce file type, size limit (existing calculator uses 5 MB; align or set approved limit), schema/version and unchanged units.
- Round-trip tests: export/edit/upload, show validated changes and value provenance for review; user confirmation before calculation; reject invalid workbooks without partial application.
- Document limitations clearly; confirm standalone apps still work without Excel exchange.

**Expected deliverables:** Optional Excel template, trusted processor/approved tool or calculator-side receiving feature, preview/review flow, round-trip test report, documentation.

**Dependencies:** Phase 2 (contract); optional Phase 6 not required unless API transport chosen; original calculator changes require separate approval.

**Acceptance criteria:**
- User can exchange/edit values in Excel and see validated changes before any application; user review/confirmation remains required before financial calculation in the web calculator.
- Workbook processing occurs outside Roblox; nothing claims Roblox natively reads `.xlsx`.
- Wrong version, missing/unknown/duplicate IDs, changed units, out-of-range values, oversized files and formulas/macros are rejected all-or-nothing with clear messages.
- No workbook formula is evaluated by the system; received values are plain values validated against the registry and never silently overwrite assumptions or auto-run calculation.
- Exchanged data matches the canonical handoff contract and uses the authoritative parameter metadata.

**Risks / considerations:** Duplicate validation logic; file-upload security and memory limits; template drift with original calculator; exchange needs network/trusted processor availability; must remain optional and not affect standalone use.

---

## Phase 8 — Testing, Optimisation and Release (v0.1.0)

**Status:** Proposed.

**Objective:** Harden, test, document and release an explicitly approved and completed subset of phases as `v0.1.0`.

**Scope:** Automated tests for shared/pure logic and any implemented optional integration; Studio manual/E2E checklist; performance profiling and LOD tuning; security review; documentation and release notes; version tag `v0.1.0`. The release scope is an explicitly approved and completed subset of Phases 1–7 (for example a basic standalone visual prototype covering Phases 1–4), not necessarily all phases. Optional integration/API is not required for release. Features outside the release scope remain unimplemented/unavailable and are documented honestly.

**Main tasks:**
- Define the release scope (which approved phases/features are included) and obtain owner approval before release verification.
- Complete requirement traceability against SRS acceptance criteria for the included features only.
- Run automated tests and record commands/outputs; run Studio verification checklist on target device(s).
- Profile default and stress scenes; tune instance counts, streaming and LOD; record measurements.
- Security/privacy review: remotes, validation, secrets/least privilege, optional API auth/file uploads where in scope; confirm no unapproved personal data collection, telemetry or DataStore persistence.
- Code review: modular Luau structure, typed interfaces where practical, pure logic separated from Roblox code, no hardcoded financial-registry parameter definitions and no 22 financial-model parameters managed in Roblox (NFR-005).
- Verify Rojo/Luau compatibility against the installed toolchain and current Roblox Studio with a verification record (NFR-008).
- Verify standalone operation: Roblox runs without calculator/API access or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline operation neither required nor promised); web calculator remains usable without Roblox; if optional handoff is included, verify explicit user action, validation, prefill provenance, review and user confirmation before calculation (no auto-execution).
- Update README, docs, changelog and known limitations; prepare release notes that match implemented features.
- Obtain owner release approval; tag release.

**Expected deliverables:** Approved release-scope record, test report, performance report, security review notes for included features, updated documentation, v0.1.0 release tag and notes.

**Dependencies:** An explicitly approved and completed subset of Phases 1–7 that forms the release scope; completing all phases is not required for a release to be considered.

**Acceptance criteria:**
- Release scope is explicitly defined and owner-approved; only features actually implemented are listed as included. API/optional integration is not a prerequisite for release; Phase 2 contract preparation is design-only unless a transport phase is separately approved and implemented.
- Roblox standalone operation works without calculator/API access or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation is neither required nor promised); the web calculator remains usable without Roblox (verified for included scope).
- SRS initial acceptance criteria are met and evidenced for the implemented release scope only; criteria for excluded features are marked not applicable/out of scope, and excluded features remain labelled unavailable/not implemented.
- If optional handoff is included, receiving data never auto-executes calculation; user review/confirmation of assumptions and value provenance are verified.
- All automated tests for included features pass; Studio manual checks are recorded with environment details; Rojo/Luau compatibility with installed toolchain and current Roblox Studio is verified and recorded (NFR-008).
- Code review confirms modular Luau structure, typed interfaces where practical, pure logic separate from Roblox code, no hardcoded financial-registry definitions, and no 22 financial-model parameters managed in Roblox (NFR-005).
- No secrets in repo or clients; least-privilege security review covers included features and is signed off; privacy review confirms no unapproved personal data collection, telemetry or DataStore persistence (NFR-004, NFR-010).
- Performance measurements for included 3D features are documented with device/environment context; no unverified rendering claims.
- Failed generation/regeneration retains the last valid configuration/scene and displays a clear error; no partial application on invalid input (NFR-007).
- Known limitations and demo labels are accurate; owner approves release.

**Risks / considerations:** Roblox testing is partly manual; device variability; scope creep delaying release; release scope must not claim unimplemented features; optional API/integration availability/cost only if included; release must not imply bankable financial accuracy or that standalone use requires the other application.

---

## Phase summary table

| Phase | Title | Milestone | Status |
|---|---|---|---|
| 0 | Foundation and Specifications | M0 | ACCEPTED (30 December 2026) |
| 1 | Rojo Workflow and Roblox UI Shell | M1 | ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026); deferred/NOT VERIFIED items remain |
| 2 | Physical/Visual Configuration Contract, Validation and Limited Prototype Visual Subset (scope amended 30 Dec 2026; ODR-10/ODR-11 recorded 31 Dec 2026; specification accepted and full implementation authorised by Owner 31 Dec 2026) | M2 | Specification accepted — full implementation authorised; Phase 3 not authorised |
| 3 | 3D Solar Farm Scalable Generation, Configuration and Benchmarking (remaining Phase 3 work; ODR-10 prototype subset in Phase 2) | M3 | Proposed |
| 4 | Configuration Summary and Demo Placeholder Results | — | Proposed |
| 5 | Project Save/Load (Scope Revision 2; supersedes earlier Scenario Management and Accelerated Visual Timeline proposal) | M4 | CLOSED — OWNER APPROVED WITH EXPLICIT DEFERRED ITEMS (3 January 2027) |
| 6 | Optional Roblox-to-Calculator Integration (Handoff and Future API) | M5 | Proposed |
| 7 | Excel Data Exchange | M6 | Proposed |
| 8 | Testing, Optimisation and Release | M7 | Proposed |
