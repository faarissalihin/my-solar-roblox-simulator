# My Solar Roblox Simulator — Development Roadmap

> **Status: ACCEPTED — M0 baseline (30 December 2026); Phase 1 ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026).** M0: **ACCEPTED** (`docs/phase-00-owner-acceptance.md`). Phase 1: **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** (`docs/phase-01-owner-acceptance.md`), with deferred/NOT VERIFIED items preserved in `docs/phase-01-verification-record.md`. Phases 2–8: **Proposed** (not approved, started, completed or accepted). M0/Phase 1 acceptance is not evidence that deferred tests or performance validation have passed. Each phase requires explicit owner approval before implementation begins.

Related documents: `AGENTS.md`, `docs/MY-SOLAR-SIMULATOR-SRS.md`, `docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md`, `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`.

## Roadmap principles

- The project consists of two **independent applications**: My Solar Roblox Simulator (visual configuration/simulation) and My Solar Investment Calculator (web-based financial assessment using the existing Python engine). Both must remain independently usable; neither requires the other to be active.
- The Python Solar Investment Calculator remains the sole authoritative financial engine. No phase implements a second financial engine in Luau or displays financial assessment results in Roblox.
- Integration between the applications is optional and user-initiated. Receiving transferred data must never automatically execute a financial calculation; the user must explicitly review and confirm assumptions in the web calculator before calculation, and results are displayed in the web calculator.
- Visual configuration parameters are kept separate from financial parameters; capacity discrepancies are warned about, never silently overwritten.
- Mock results are always labelled `DEMO DATA — NOT FINANCIAL OUTPUT`.
- Large logical panel counts are represented by grouped visual representations, never one Roblox instance per logical panel.
- Each phase ends with a review gate; later phases may be re-scoped after what is learned.
- Keep the initial version lightweight and standalone: a working Roblox visual prototype, configuration display, and basic scenario exploration where practical; Roblox works without the calculator/API or Roblox-to-calculator data transfer, while normal Roblox platform connectivity is still required (offline Roblox operation is neither required nor promised). The web calculator works without Roblox. Optional calculator handoff, Excel and direct API integration are later incremental milestones, not mandatory initial deliverables or prerequisites; Phase 2 handoff contract preparation is design-only and does not implement a transport or API; multiplayer, persistent storage, analytics and advanced scenario management are not required for the initial version.
- Release scope may be an explicitly approved and completed subset of phases (see Phase 8), rather than every phase.
- Sequence note: the optional Roblox-to-calculator integration (Phase 6) is a later optional milestone; Excel data exchange (Phase 7) remains an optional future enhancement. The intended long-term integration is an optional Roblox-to-web-calculator API, but no endpoint/backend exists today and it is not a prerequisite for standalone use.

## Milestones

| Milestone | Meaning | Target gate |
|---|---|---|
| M0 | Foundation approved: documentation consistent and owner decisions recorded | End of Phase 0 |
| M1 | Rojo workflow verified in Studio and navigable standalone UI shell exists | End of Phase 1 |
| M2 | Parameter registry, data contract and validation foundation working | End of Phase 2 |
| M3 | Procedural 3D farm configuration prototype benchmarked | End of Phase 3 |
| M4 | Standalone demonstration experience complete (configuration summary/demo placeholders, basic scenarios, optional visual timeline) | End of Phase 5 |
| M5 | Optional Roblox-to-calculator handoff works end-to-end: user-initiated transfer, calculator validation/prefill, user review and explicit confirmation before Python calculation and web results display | End of Phase 6 |
| M6 | Excel workbook exchange works through a trusted processor (optional, if approved) | End of Phase 7 |
| M7 | v0.1.0 release approved and tagged | End of Phase 8 |

**Milestone status (30 December 2026):** M0 is **ACCEPTED** (`docs/phase-00-owner-acceptance.md`); Phase 1/M1 gate is **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** (`docs/phase-01-owner-acceptance.md`); M2–M7 are not yet achieved.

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

## Phase 2 — Parameter Management, Data Contract and Validation

**Status:** Proposed.

**Objective:** Create a single parameter and configuration contract derived from the authoritative Python registry for standalone Roblox configuration and **define** the future optional handoff data contract, with validation. Contract definition is design/documentation work only and does not implement a transfer transport or API.

**Scope:** Versioned registry snapshot generated from the original calculator's `data/defaults.toml` (currently schema 0.2, 22 parameters); metadata display model; separate visual configuration fields; shared validation including cross-field rules; conditional derived DC capacity display after the owner-decision gate; **handoff data contract definition only** (separating visual configuration, approved prefill candidates, metadata and value provenance; no handoff transport/API/calculator-side receiving implementation in this phase); tests for pure logic. No calculator dependency or API for standalone use; defining the contract does not implement data transfer or make integration a prerequisite.

**Main tasks:**
- Agree snapshot generation approach and provenance metadata (source repository, source version/commit or tag, registry schema version, generation date, review date, content hash or equivalent source identifier where practical).
- Provide all registry metadata fields: ID, name, category, unit, kind, min, max, default, description/note, source/source_url.
- Implement shared validation: required IDs, finite numbers, integer/float kinds, min/max ranges, unknown IDs, cross-field rule `debt_tenor_years <= ppa_term_years`.
- **Owner-decision gate for visual fields:** obtain owner approval for the data type, unit, valid range and enums (where applicable) of `panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation` and `farm_layout`. Do not invent final definitions before approval; record approved definitions in SRS/architecture. FR-007 derived capacity and FR-009 visual validation cannot be accepted as implemented before this gate.
- Implement conditional derived capacity `capacity_mwp = panel_count × panel_rating_wp / 1,000,000` once `panel_count` and `panel_rating_wp` definitions are approved/available; warn on mismatch with financial `capacity_mwp` without silently overwriting it.
- Implement configuration UI: category grouping, value-only editing, metadata read-only, reset-to-defaults.
- Define and document the versioned handoff data contract (visual configuration, approved prefill candidates, metadata/registry provenance, value provenance/approved mapping metadata) as design only. Do NOT implement a handoff transport/API, calculator-side receiving/prefill, auto-send or auto-execute in this phase; those belong to later optional phases if approved.
- Define in the contract the provenance markers so future calculator-side receiving can distinguish received values, defaults, user-modified values and missing/invalid values.

**Expected deliverables:** Handoff data contract definition (draft version; design only, no transport implemented), generated registry snapshot with provenance, shared validation module with tests, configuration editor UI, owner-approved visual field definition decision record (types, units, ranges, enums where applicable), decision note on snapshot pipeline.

**Dependencies:** Phase 1 (M1).

**Acceptance criteria:**
- All active registry parameters from the chosen source version are present with metadata matching the source; no hand-copied parameter constants in Luau.
- Regenerating from an updated registry changes the snapshot without editing UI logic (handle added/removed/changed parameters gracefully).
- Invalid type, out-of-range, missing/unknown ID and `debt_tenor_years > ppa_term_years` are rejected with clear field-level messages; server validation is authoritative and payload/rate limits apply.
- **Owner-decision gate:** data types, units, valid ranges and enums (where applicable) are approved by the project owner for all six proposed visual fields before FR-007 capacity derivation and FR-009 visual validation can be accepted as implemented. After the gate, visual fields never enter financial parameter values unless explicitly mapped and approved; derived capacity is labelled derived; mismatch with `capacity_mwp` is warned about, never silently overwritten; panel count/rating are not assumed to exist in the calculator.
- Handoff data contract definition separates visual configuration, approved prefill candidates, metadata and value provenance (FR-024). Contract preparation does not implement a transport/API and does not trigger or require calculation.
- Standalone Roblox configuration does not require the web calculator, calculator API or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline operation neither required nor promised).
- Shared validation logic has tests or assert-based self-checks that actually run and are reported.

**Risks / considerations:** Registry baseline may change; pipeline for TOML-to-Roblox snapshot is unproven; avoid duplicating validation rules between client and server by sharing one module; do not add financial parameters; do not let contract/transfer work make standalone Roblox depend on the calculator; visual field definitions remain TBD until the owner-decision gate.

---

## Phase 3 — 3D Solar Farm Configuration and Procedural Generation

**Status:** Proposed.

**Objective:** Automatically generate a deterministic, grouped 3D solar farm from visual configuration, with performance measured and documented.

**Scope:** Procedural layout from visual parameters; evaluate whether visual farm generation runs on the server or client; grouped array representations; spatial chunking/streaming and LOD strategy; camera navigation; regeneration; scale benchmarks; logical/visual/instance count reporting. No financial results.

**Main tasks:**
- Evaluate whether visual farm generation should run on the server or client in Phase 3; choose the simplest approach that provides acceptable performance and consistency. The server remains authoritative for accepted configuration, and unnecessary networking or replication complexity must be avoided.
- Evaluate grouped representation options (array blocks, rows/tables, chunked coarse geometry) against Studio measurements.
- Implement pure layout maths (land area, spacing, orientation, layout pattern) separate from instance creation.
- Implement chunked generation on the evaluated side; enable/verify streaming and LOD behaviour where relevant.
- Implement camera/exploration controls and a regenerate action that keeps the last valid scene on failure.
- Display logical panel count, number of visual panel representations and (for developers) actual instance count.
- Run reproducible benchmark scenes (small, default 30 MWp example, stress case such as 1,000,000 logical panels) and record, per tested configuration: logical panel count, visual representation count, actual Roblox instance count and observed frame time with device/Studio context. Treat 30 FPS / 2-second targets as provisional until benchmarked and owner-approved.

**Expected deliverables:** Layout module with tests, farm generator, 3D visualisation screen, benchmark report with measured values, updated architecture notes on LOD/streaming.

**Dependencies:** Phase 2 (M2).

**Acceptance criteria:**
- Same configuration produces the same layout; changing visual parameters visibly updates the farm.
- No one-part-per-logical-panel approach; instance count is sub-linear versus logical panel count and stays within an owner-approved budget.
- Logical panel count, visual representation count, actual Roblox instance count and observed frame time are clearly distinguished and recorded in the benchmark report with device/Studio context.
- Interactive camera is usable on the target device for the default demonstration scene; measured result recorded honestly; provisional targets are not treated as mandatory thresholds before owner approval.
- Extreme configurations show a clear warning or degraded representation rather than claims of million-panel individual rendering.
- Failed regeneration retains the last valid configuration/scene and displays a clear error; invalid input does not destroy the last valid scene/configuration (NFR-007).
- Roblox visual configuration and generation work standalone without the calculator, calculator API or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation is neither required nor promised); no financial calculations occur.

**Risks / considerations:** Roblox rendering limits are device-dependent and unverified here; coordinate/precision and streaming behaviour must be tested; LOD appearance may be distracting; benchmark scenes must not be mistaken for real projects; server-side and client-side generation trade-offs (simplicity, networking, consistency, performance) must be judged from measurements.

---

## Phase 4 — Configuration Summary and Demo Placeholder Results

**Status:** Proposed.

**Objective:** Present the configuration information and any clearly labelled demo/placeholder financial display without calculating or claiming real financial assessment results in Roblox.

**Scope:** Configuration summary and dashboard placeholder panels, loading/empty/unavailable states, provenance badge, and a user-initiated "continue to financial assessment" entry point placeholder (disabled/unavailable until optional integration is approved and implemented). Mock results are clearly labelled `DEMO DATA — NOT FINANCIAL OUTPUT`. No financial calculation logic; real financial results are displayed in the web calculator.

**Main tasks:**
- Define display-only placeholder view model and configuration summary; do not implement or imply real engine results in Roblox.
- Build dashboard UI with the `DEMO DATA — NOT FINANCIAL OUTPUT` banner on every mock view.
- Add empty, loading, unavailable/not-implemented and invalid-data states.
- Add a clearly labelled, user-initiated handoff placeholder only if approved; it must never auto-send data or auto-run calculations.
- Verify no numeric transformations beyond formatting except already-approved simple visual configuration values (e.g. derived visual capacity clearly labelled).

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

## Phase 5 — Scenario Management and Accelerated Visual Timeline

**Status:** Proposed.

**Objective:** Let users manage multiple configurations and explore an illustrative accelerated project timeline without misrepresenting it as energy simulation.

**Scope:** Basic scenario exploration where practical: create, switch and reset scenarios (in-session scope; persistence mechanism is a separate owner decision); validation per scenario; optional accelerated visual timeline for a 21-year horizon as a visual animation only. Side-by-side comparison and the timeline are enhancements, not mandatory for the initial working prototype. No hourly irradiation or energy-generation simulation, no financial calculation.

**Main tasks:**
- Define scenario container on top of the canonical contract (name, parameter values, visual values, data provenance).
- Build scenario UI and in-session storage; do not add DataStore/persistence without approval.
- Implement visual timeline playback only if included in approved scope (e.g. year markers, camera/time-of-day styling if approved) with permanent clarity label: illustrative only, not a physical or financial simulation.
- Test that scenario operations reject invalid values and isolate scenario data.

**Expected deliverables:** Basic scenario UI/logic with tests, clarity labels, updated SRS/architecture notes; visual timeline feature only if approved in scope.

**Dependencies:** Phase 2 (contract/validation), Phase 4 (dashboard).

**Acceptance criteria:**
- Users can create, switch and reset valid scenarios within a session; invalid scenario values are rejected with messages.
- Timeline, if implemented, is clearly labelled as an illustrative accelerated visual, not hourly solar irradiation, weather or physical energy-generation simulation.
- No financial assessment metrics are computed in Luau; any numeric figures shown in Roblox are simple visual/configuration values or clearly labelled mock (`DEMO DATA — NOT FINANCIAL OUTPUT`), never financial assessment results.
- No persistence is promised until an approved mechanism exists.

**Risks / considerations:** Animation may mislead; persistence and DataStore use require separate security/privacy approval; comparison features could drift into financial analysis, which is out of scope.

---

## Phase 6 — Optional Roblox-to-Calculator Integration (Handoff and Future API)

**Status:** Proposed. Optional later milestone; not required for the basic standalone Roblox simulator or for standalone use of the web calculator. The intended long-term integration is an optional Roblox-to-web-calculator API, but no endpoint exists today and API design/auth/hosting remain future work.

**Objective:** Allow a user who chooses to continue from Roblox to financial assessment to transfer relevant visual configuration to the web calculator, where it is validated and used to prefill only approved fields for review; the user explicitly confirms assumptions before the existing Python engine calculates and the web calculator displays results. Both applications remain independently usable.

**Scope:** Optional user-initiated handoff from Roblox to the web calculator, starting with the simplest approved transport (manual copy-paste of a configuration snapshot is a candidate) and/or a future optional API. Receiving/validation/prefill UI in the web calculator requires separately approved work in the original calculator repository. API design, authentication, validation, error handling and hosting remain future technical work; no backend is implemented here. No automatic calculation on receipt; results displayed in web calculator. Standalone Roblox and calculator behaviour unchanged.

**Main tasks:**
- Define the handoff contract and documented, owner-approved mapping from Roblox visual/config fields to calculator prefill fields. Do not assume panel count/rating exist or that visual data is sufficient for financial assessment.
- In Roblox (if approved): make configuration data available and add an explicit user action to send/continue to calculator; no background/automatic transfer; handle unavailable/error states while leaving Roblox usable.
- In the web calculator (separate approved work): receive incoming data, validate structure/version/types/ranges/cross-field rules, reject or flag invalid values with clear messages and no partial silent application; never execute calculation merely on receipt.
- Prefill only approved mapped fields; distinguish values received from Roblox, existing calculator defaults, values entered/modified by the user, and values missing or invalid. Present inputs for user review; never silently overwrite financial assumptions.
- Require an explicit user confirmation action before enabling/running calculation; then let the existing Python engine produce results and display them in the web calculator.
- Compare derived visual capacity (`panel_count × panel_rating_wp / 1,000,000`) with calculator `capacity_mwp` only if both panel data are available; show discrepancy/validation warning and never silently overwrite `capacity_mwp`.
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

**Objective:** Optionally support exchanging a configuration snapshot/template via Excel using the same handoff contract, with workbook processing handled outside Roblox and all receiving/review/confirmation rules preserved in the web calculator.

**Scope:** Optional Excel template aligned with the handoff contract and existing calculator conventions where practical; export/import flow through a trusted processor or approved calculator-side feature; all-or-nothing validation; size/type limits; reject formulas/macros as appropriate; no xlsx parsing in Roblox; receiving workbook data never auto-executes a calculation. Does not require Phase 6 API; can use an owner-approved external/trusted converter (future separate approval; original calculator repo changes require separate approval).

**Main tasks:**
- Decide template structure and compatibility with the original calculator's Excel import/export conventions; keep scope optional.
- Implement template handling in a trusted processor/calculator-side feature using shared validation rules and registry metadata.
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
- Code review: modular Luau structure, typed interfaces where practical, pure logic separated from Roblox code, no hardcoded business/registry parameter definitions (NFR-005).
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
- Code review confirms modular Luau structure, typed interfaces where practical, pure logic separate from Roblox code, and no hardcoded business/registry definitions (NFR-005).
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
| 2 | Parameter Management, Data Contract and Validation | M2 | Proposed |
| 3 | 3D Solar Farm Configuration and Procedural Generation | M3 | Proposed |
| 4 | Configuration Summary and Demo Placeholder Results | — | Proposed |
| 5 | Scenario Management and Accelerated Visual Timeline | M4 | Proposed |
| 6 | Optional Roblox-to-Calculator Integration (Handoff and Future API) | M5 | Proposed |
| 7 | Excel Data Exchange | M6 | Proposed |
| 8 | Testing, Optimisation and Release | M7 | Proposed |
