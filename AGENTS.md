# AGENTS.md — My Solar Roblox Simulator

> **Status: ACCEPTED — M0 documentation baseline (30 December 2026); Phase 1 ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026); scope amended 30 December 2026; Phase 2 entry decisions recorded 31 December 2026 (entry gate partially satisfied); Phase 2 initial defaults recorded 31 December 2026; ODR-10 limited prototype visual scope and ODR-11 Controlled Prototype-First Gate recorded 31 December 2026.** Accepted by the Project Owner as the project instruction baseline (`docs/phase-00-owner-acceptance.md`). M0 acceptance is not evidence of runtime, Studio or performance validation. Phase 1 is **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** (`docs/phase-01-owner-acceptance.md`); deferred/NOT VERIFIED items remain as listed in `docs/phase-01-verification-record.md`; later phases remain Proposed. **Phase 2 specification is ACCEPTED BY OWNER (31 December 2026; `docs/phase-02-specification-owner-acceptance.md`), but Phase 2 implementation remains NOT AUTHORISED:** the Project Owner recorded high-level decisions on 31 December 2026 (`docs/phase-02-entry-decision-record.md`), amending the proposed field set to seven fields (replacing `panel_orientation` with `panel_azimuth_deg` and `panel_tilt_deg`), initial simulator defaults in `docs/phase-02-initial-defaults-owner-decision.md`, and ODR-10/ODR-11 in `docs/phase-02-prototype-first-owner-decision.md`. ODR-10 includes only the limited Phase 2 3D prototype visual subset (generation from physical configuration, visual panel layout display, camera exploration, regeneration after valid configuration changes) and retains remaining Phase 3 work; existing Phase 2 contract, validation, server-authoritative state, verification record and handoff design deliverables remain required. ODR-11 requires configuration contract/validation/logical panel count integrity/data safety rules clear before related implementation; non-critical visual details may remain `Provisional` (never `Approved`); changes to Owner decisions/contract/integrity require Owner approval. A Prototype-First Specification is recorded and ACCEPTED BY OWNER (31 December 2026) in `docs/phase-02-prototype-first-specification.md`, including Owner-accepted ranges `panel_rating_wp = 100–1,000 Wp` and `array_spacing_m = 1.0–20.0 m` and only four statuses `Approved`/`Provisional`/`Deferred`/`Requires testing`; specification acceptance does not reclassify `Provisional`/`Deferred`/`Requires testing` items as `Approved`. Placeholder-only UI is excluded by default; `derived_visual_capacity_mwp` remains optional (not a mandatory prototype criterion) and any automatic mapping to calculator `capacity_mwp` is excluded without separate approval. Remaining technical specifications, other valid ranges, limits, precision rules, angle conventions, validation rules and constraints remain pending/provisional/deferred/requires-testing for the seven fields (the `farm_layout` option list is approved as closed: `rectangular`, `land_fitted`, `custom`), and implementation requires separate explicit Owner authorisation. See `PROJECT-ROADMAP.md` for phase status.
>
> **Project Owner scope decision dated 30 December 2026:** Roblox Simulator manages **only physical/visual configuration** of the solar farm. All **22 financial-model parameters belong exclusively to the standalone Web Solar Investment Calculator**; Roblox MUST NOT expose, edit, calculate or manage them. Optional future handoff from Roblox is limited to approved physical/visual configuration data as prefill candidates; the calculator validates received data, presents mapped values for review, handles missing financial inputs via its existing defaults or user entry, and requires explicit user confirmation before calculation. Receiving data never automatically executes calculation. Python remains sole financial authority; integration is optional/user-initiated; API/backend/transport/auth/calculator-side implementation requires future separate authorisation. See `docs/scope-impact-report-roblox-calculator-separation.md`. Historical M0/Phase 1 acceptance records are preserved unchanged.

## Project purpose

My Solar Roblox Simulator is an interactive **3D visual configuration simulator** for utility-scale solar farm investments in Malaysia. It is an official supporting project for the [Solar Investment Calculator](https://github.com/faarissalihin/my-solar-invt-cal) ([live demo](https://my-solar-invt-cal.streamlit.app/)).

Users configure a solar farm through an interface and the simulator generates a corresponding 3D farm automatically. Users do not place individual panels manually. This is **not** a Roblox entertainment game: no combat, progression, gacha, pets, tycoon loops or unrelated game mechanics.

Repository: <https://github.com/faarissalihin/my-solar-roblox-simulator>

## Two independent applications

The project consists of two **independent** applications:

1. **My Solar Roblox Simulator** (this repository) — physical/visual solar farm configuration and simulation.
2. **My Solar Investment Calculator** (`~/project/my-solar-invt-cal`, web-based Streamlit app) — financial assessment using the existing Python calculation engine; exclusive owner of all 22 financial-model parameters.

Both applications MUST remain independently usable:

- Roblox MUST work without requiring the web calculator, calculator API or Roblox-to-calculator data transfer. Roblox still requires normal Roblox platform connectivity; offline Roblox operation is neither required nor promised. A user may open Roblox, configure a solar farm, and leave without using the calculator.
- The web calculator MUST work without requiring Roblox or any Roblox-originated data. A user may use the calculator directly without ever opening Roblox.
- Neither application may require the other to be active. Integration between them is **optional and user-initiated**.

## Relationship with the Python calculator

- The Python calculator in `~/project/my-solar-invt-cal` remains the **sole authoritative financial calculation engine**: financial modelling, cash flows, investment indicators, sensitivity, scenarios and Excel import/export.
- **Financial parameters are calculator-owned:** all 22 financial-model parameters in `my-solar-invt-cal/data/defaults.toml` (schema 0.2 baseline at time of writing) belong exclusively to the standalone Web Calculator. Roblox MUST NOT expose, edit, calculate or manage any of those 22 financial-model parameters, a financial parameter registry/snapshot, financial-parameter defaults/ranges or a financial-parameter editor UI.
- **Do not implement a second financial calculation engine in Luau.** Roblox MUST NOT independently calculate or display as financial assessment results any NPV, IRR, LCOE, payback period, DSCR, cash flow, tax or other investment indicator. Roblox may calculate or display simple physical/visual configuration values where appropriate (for example optional `derived_visual_capacity_mwp` if field definitions are approved and the value is implemented; optional unless the Project Owner explicitly approves it as mandatory), but MUST label them as visual/derived values and MUST NOT present them as financial assessment results.
- **Optional handoff flow (future integration; design only in Phase 2):** a user completes physical/visual configuration in Roblox, Roblox may make approved physical/visual configuration data available as prefill candidates, the user explicitly chooses to send it to the web calculator, the web calculator validates received data, presents only owner-approved mapped values for review, handles missing financial inputs through its existing defaults or user entry, and the user explicitly reviews and confirms the financial assumptions. Only after confirmation may the user execute the calculation in the web calculator; the Python engine produces all financial results and the web calculator displays them. **Receiving data MUST NOT automatically execute the financial calculation.** Results are displayed in the web calculator, not calculated by Roblox. No API/transport/backend/auth/calculator-side implementation is authorised now.
- **No silent overwrites:** the web calculator MUST distinguish physical/visual prefill candidates received from Roblox, existing calculator defaults (including missing financial inputs), values entered/modified by the user, and values that remain missing or invalid. The user can review and modify relevant assumptions before calculation. Do not silently overwrite financial assumptions or assume physical/visual configuration data is sufficient for a financial assessment.
- **Capacity consistency:** the calculator uses `capacity_mwp` as installed DC capacity and owns it exclusively; that name/value remains unchanged. Roblox physical configuration may eventually provide panel count and panel rating; any optional Roblox derived visual estimate must use the distinct name `derived_visual_capacity_mwp = panel_count × panel_rating_wp / 1,000,000` (optional unless the Project Owner explicitly approves it as mandatory). Any future mapping of `derived_visual_capacity_mwp` to calculator `capacity_mwp` is optional, requires separate Owner approval, and must never silently overwrite the calculator value; if an approved derived value is compared with or offered as a prefill candidate for calculator `capacity_mwp`, the calculator must show a discrepancy/validation warning when the values differ. Never silently overwrite `capacity_mwp` or financial assumptions; panel count/rating do not currently exist in the calculator; any prefill mapping must be explicitly documented and approved; physical/visual field definitions require explicit Owner approval before physical validation, derived capacity or actual configuration editing can be implemented/accepted.
- The original calculator's parameter registry (`my-solar-invt-cal/data/defaults.toml`, schema 0.2, 22-parameter baseline at the time of writing) remains the authoritative source for **the calculator's** financial parameter definitions. Roblox does not load, mirror or use a snapshot of that financial registry. Do not copy financial parameter values, ranges, units, labels or defaults into Roblox code.
- **Change isolation:** the simulator runtime and ordinary simulator development workflow MUST NOT modify the original calculator repository. Separately approved and explicitly scoped work in `my-solar-invt-cal` remains possible (including any future web-calculator receiving/prefill UI or endpoint), but it requires its own approval and is not part of ordinary simulator work.
- Mock or placeholder results are allowed only when clearly labelled exactly: **`DEMO DATA — NOT FINANCIAL OUTPUT`**. Never present mock data as a financial assessment result. Roblox MUST NOT mark any result as calculated; actual financial results are produced and displayed only by the web calculator after user confirmation.
- **API direction:** the intended long-term integration is an optional Roblox-to-web-calculator API carrying approved physical/visual prefill candidates only. No API endpoint exists today, no backend/transport/auth integration is implemented, and API design, authentication, validation, error handling and hosting remain future technical work requiring separate authorisation. API integration MUST NOT become a prerequisite for standalone use of either application. Do not claim any API/backend is implemented.
- **Physical/visual configuration** (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout`) is the only configuration Roblox manages. The 31 December 2026 Phase 2 entry decision record (`docs/phase-02-entry-decision-record.md`) records high-level approval direction for these seven fields and splits orientation into independent azimuth and tilt fields. The subsequent Owner decision (`docs/phase-02-initial-defaults-owner-decision.md`) records initial simulator defaults only: `panel_count = 500000`, `panel_rating_wp = 550`, `land_area_ha = 400` (400 ha = 4,000,000 m² = 4 km²), `array_spacing_m = 5.0` (row pitch: horizontal distance between equivalent reference points on two adjacent panel rows, not clear physical gap), `panel_azimuth_deg = 180`, `panel_tilt_deg = 15`, `farm_layout = rectangular` (standard rectangular land area with system-generated length and width). The `farm_layout` option list is approved as a closed list: `rectangular`, `land_fitted` (automatic panel layout within the land area boundary), `custom` (user determines number and position of layout blocks). `docs/phase-02-prototype-first-specification.md` (ACCEPTED BY OWNER, 31 December 2026; `docs/phase-02-specification-owner-acceptance.md`) records Owner-accepted ranges `panel_rating_wp = 100–1,000 Wp` and `array_spacing_m = 1.0–20.0 m` and uses only `Approved`, `Provisional`, `Deferred` or `Requires testing`; provisional recommendations are not approved specifications. ODR-10 includes only limited Phase 2 prototype visual components; ODR-11 Controlled Prototype-First Gate requires configuration contract, related validation rules, logical panel count integrity and data safety rules clear, explicit, deterministic and testable before related implementation; `Provisional` validation rules may be used only if clearly defined, testable and data-integrity safe; critical ambiguous rules must not be implemented on assumptions; `Provisional` means temporary defined rule (not vague), never `Approved`, reviewable after prototype review. Non-critical visual recommendations (2:1 land ratio, panel dimensions, layout algorithms, grouping ratio; 1:1000 grouping illustrative only, actual counts require testing) remain provisional/deferred/testing. Logical panel count integrity is mandatory: successful layout represents all logical panels; `panel_count` never silently reduced; invalid/insufficient capacity rejects with clear error, retains last valid scene, and no partial layout is shown as complete; rectangular/land_fitted/custom prototype rejection rules remain Provisional where not Owner-decided. These are simplified visual simulator defaults, not engineering specifications or validated real-world design parameters. Other valid ranges, limits, precision rules, angle conventions, validation rules and constraints remain pending/provisional/deferred/requires-testing; do not invent them. `derived_visual_capacity_mwp` is optional, not a mandatory prototype criterion, and never automatically mapped to calculator `capacity_mwp`. Explicit separate Phase 2 implementation authorisation is required before implementation; placeholder-only UI is excluded from Phase 2 by default; any placeholder-only UI would require separate Project Owner approval and does not constitute completed physical/visual configuration functionality.

## Technical stack

- Roblox Studio (client/server runtime, Luau)
- Rojo for filesystem-to-Studio sync (Rojo 7.8.1 detected on this machine; sync not yet tested)
- Luau
- Git and GitHub
- AI-assisted development workflow
- Existing web calculator (separate independent app): Python + Streamlit using the `solar_calc` engine in `~/project/my-solar-invt-cal`; do not modify it without separate approval.

Roblox Studio, Luau CLI tools, Selene, StyLua and automated Luau test runners are **not verified as installed/working** in this environment. Do not claim they are.

## Current authorisation

- M0 documentation baseline is **ACCEPTED** (30 December 2026; `docs/phase-00-owner-acceptance.md`).
- Phase 1 (Rojo Workflow and Roblox UI Shell) is **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** (Project Owner, 30 December 2026; `docs/phase-01-owner-acceptance.md`); deferred/NOT VERIFIED items remain listed in `docs/phase-01-verification-record.md` and are not completed tests. See `docs/phase-01-entry-plan.md` and `docs/phase-01-verification-record.md`. Do not proceed to Phase 2 without separate planning and Project Owner authorisation.
- Phase 2 entry decisions are recorded in `docs/phase-02-entry-decision-record.md` (31 December 2026), with Owner acceptance in `docs/phase-02-entry-owner-acceptance.md`; initial field defaults are recorded in `docs/phase-02-initial-defaults-owner-decision.md` (31 December 2026); ODR-10 limited Phase 2 prototype visual scope and ODR-11 Controlled Prototype-First Gate are recorded in `docs/phase-02-prototype-first-owner-decision.md` (31 December 2026); the Prototype-First Specification is recorded and ACCEPTED BY OWNER (31 December 2026; `docs/phase-02-specification-owner-acceptance.md`) in `docs/phase-02-prototype-first-specification.md`, including Owner-accepted `panel_rating_wp` range `100–1,000 Wp` and `array_spacing_m` range `1.0–20.0 m`. Specification accepted; implementation NOT authorised; `Provisional`/`Deferred`/`Requires testing` classifications remain unchanged. Existing Phase 2 contract, validation, server-authoritative state, verification record and handoff design deliverables remain required; ODR-10 does not transfer all Phase 3 scope to Phase 2. Placeholder-only UI excluded by default; derived visual capacity optional and not a mandatory prototype criterion; mapping to calculator `capacity_mwp` excluded unless separately approved; handoff contract documentation/design only; API/backend/auth/transport/calculator changes outside Phase 2.
- Phase 2 specification is accepted (implementation not authorised); Phases 2–8 remain not started or completed, with later phases Proposed in `PROJECT-ROADMAP.md`.
- Do not implement features beyond the authorised phase scope or the user's request. If a task seems to need extra features, stop and ask.
- Do not commit or push unless the user asks. When asked, follow the repository's existing Git configuration.

## Development principles

- Keep the initial version lightweight and standalone: a working Roblox physical/visual prototype, physical/visual configuration information display, and basic scenario exploration where practical. Roblox MUST remain usable without the web calculator, calculator API or Roblox-to-calculator data transfer (normal Roblox platform connectivity is still required; offline operation is neither required nor promised). Optional handoff of approved physical/visual prefill candidates to the web calculator, Excel exchange and direct API integration are incremental future possibilities requiring separate authorisation, not mandatory initial deliverables. The web calculator remains usable without Roblox and exclusively owns all 22 financial-model parameters. Do not require multiplayer, persistent storage or analytics for the initial version. Defining the handoff data contract design in Phase 2 is design work only; it does not implement a transport/API/backend/auth/calculator-side flow and does not make optional integration a prerequisite.
1. Stay focused on solar farm visual configuration and investment exploration; keep both applications independent.
2. Prefer the smallest complete change that satisfies the approved scope.
3. Keep all financial calculations in the Python calculator; never auto-execute calculation on receiving transferred data.
4. Clearly label mock data and unimplemented integration.
5. Prioritise efficient grouped visual representation over large Roblox instance counts.
6. Do not invent verified technical capabilities, API endpoints or contracts.
7. Do not add unnecessary infrastructure, dependencies or abstractions.
8. Preserve existing files and documentation; inspect before changing.

## Luau expectations

- Use `--!strict` in new Luau modules where practical.
- Type function boundaries and shared data structures; validate untrusted input at the trust boundary.
- Use `task.wait`, not legacy `wait`; localise services at the top of modules; avoid globals.
- One ModuleScript per clear responsibility. Keep pure logic (data contract, validation, layout maths) separate from Roblox instance manipulation so it can be tested.
- Do not add third-party Luau packages or frameworks without owner approval.
- Comment only the why, in one line. Do not leave dead code or placeholder financial formulas.

## Rojo workflow

- The Rojo project file (`default.project.json`) and `src/` layout exist from the Phase 1 foundation, following the accepted architecture baseline (`docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md`). Owner-observed Studio verification is recorded in `docs/phase-01-verification-record.md`; future structure changes require authorised phase scope and documentation updates.
- Once approved, treat the filesystem as the source of truth while Rojo is syncing and avoid manual edits in Studio to mapped instances.
- Do not start Roblox Studio or Rojo sync processes unless explicitly necessary and authorised. Do not install tools or plugins.

## Client/server responsibilities

- **Client:** physical/visual configuration input UI, approved physical/visual metadata display (or a separately Owner-approved placeholder-only UI; placeholder-only UI does not constitute completed physical/visual configuration functionality), local physical/visual validation feedback (only after field-definition approval), camera and visual exploration, basic scenario UI, and (if approved) a user-initiated "continue to calculator" handoff control for approved physical/visual prefill candidates. No secrets, no authoritative state, no direct HTTP calls, no automatic data transfer, and no financial-model parameters. If Phase 3 selects client-side visual generation, the client only renders a farm from server-approved physical/visual configuration.
- **Server:** authoritative accepted **physical/visual** configuration state and validation only. If Phase 3 selects server-side generation, also procedural layout generation and instance/streaming management. If optional future integration is approved, prepare/send approved physical/visual prefill candidates only after explicit user action and make future API calls server-side only. Validate and rate-limit every RemoteEvent/RemoteFunction payload. The execution side for visual generation (server or client) is to be evaluated in Phase 3; choose the simplest approach with acceptable performance and consistency. Server must not manage financial-model parameters.
- **Shared:** physical/visual contract types/internal technical placeholders (seven fields TBD; technical placeholders are design/data-model scaffolding only and do not mean a TBD placeholder UI is displayed automatically), physical/visual validation rules, pure layout maths, design-level handoff data types only. No financial registry snapshot or financial-parameter validation in Roblox. Shared code must not hold secrets or perform privileged actions.
- **Optional calculator integration (future, design only in Phase 2, not implemented):** intended long-term direction is an optional Roblox-to-web-calculator API carrying approved physical/visual prefill candidates only. The web calculator validates incoming data, presents only explicitly approved mappings for review, handles missing financial inputs via existing defaults or user entry, and requires explicit user confirmation before running the existing Python engine and displaying results. Receiving data MUST NOT automatically trigger calculation. No endpoint/backend/transport/auth/calculator-side code exists or is authorised now; no secrets in Roblox clients; standalone use of both apps is always preserved.

## Security requirements

- Never commit credentials, API keys, tokens or `.env` files. Never place secrets in Roblox clients or shared modules.
- Use `HttpService` only from server-side code; never trust client-supplied values without server validation. Data transfer to the calculator must be explicitly initiated by the user, never sent automatically or in the background; an unavailable calculator/API must leave Roblox fully usable.
- Incoming/prefilled physical configuration data must be validated by the calculator; the calculator must distinguish physical prefill candidates, defaults (including missing financial inputs), user modifications and missing/invalid values; never silently overwrite financial assumptions/`capacity_mwp` or auto-execute calculation on receipt. Roblox must not manage financial-model parameters.
- Keep the remote surface minimal; validate types, ranges, sizes and rate limits.
- Excel workbooks cannot be processed natively by Roblox; do not claim otherwise or execute workbook formulas.
- Follow current official Roblox security guidance (verify at <https://create.roblox.com/docs>).

## Performance considerations

- Never create one Roblox Part/Model per logical solar panel. Distinguish and report: logical panel count, visual panel representations, actual Roblox instances.
- Use grouped array representations, spatial chunking, streaming and LOD where appropriate; measure rather than assume platform limits.
- Record logical panel count, visual representation count, actual Roblox instance count and observed frame time together in a reproducible benchmark. Mark any performance target as provisional/unverified until measured in Studio and approved by the project owner.

## Testing expectations

- No automated Luau test framework is selected yet; owner approval is required before adding one.
- New non-trivial shared logic (validation, contract parsing, layout maths) needs a test or an assert-based self-check when implementation starts.
- Manual Studio checks are required for UI, Rojo sync and 3D rendering since this environment cannot run Roblox Studio.
- Manual checks must include confirming Roblox core functions work standalone without calculator/API access or Roblox-to-calculator data transfer (with normal Roblox platform connectivity); if optional handoff is implemented, verify explicit user initiation, validation/prefill provenance, explicit assumption confirmation and no automatic calculation.
- Report exactly what was tested, how, and what was not tested. Do not claim Roblox Studio, Rojo sync or performance has been verified unless it actually was.

## Documentation expectations

- Requirement IDs use `FR-###` / `NFR-###` from `docs/MY-SOLAR-SIMULATOR-SRS.md`.
- Keep SRS, architecture, roadmap, guidelines and this file consistent. Update docs in the same change as behaviour changes.
- Mark new documents DRAFT until the owner approves them; record explicit owner acceptance decisions (as in `docs/phase-00-owner-acceptance.md`) before marking a document or milestone accepted. Do not mark a phase approved, started, completed or accepted without recorded owner sign-off.
- Record assumptions, limitations, unverified claims and open decisions explicitly in the final report.

## Git and GitHub practices

- Default branch: `main`; remote `origin` uses SSH key configured for account `faarissalihin`.
- Make small, coherent commits with clear messages when the user requests a commit.
- Do not force-push `main`, rewrite shared history or change GitHub repository settings without explicit instruction.
- Do not commit generated Studio lock files, local binaries or secrets unless the owner approves.

## Prohibited without explicit owner approval

- Full Roblox UI implementation, procedural generation, financial calculations, financial-model parameter management, backend/API/transport/auth/calculator-side implementation, database or persistence.
- Auto-sending configuration to the calculator, auto-executing calculator calculations, or silently overwriting calculator financial assumptions/`capacity_mwp`.
- Exposing, editing, calculating or managing the 22 financial-model parameters or importing a financial registry snapshot into Roblox.
- Making either application require the other to be active, or displaying mock/visual values as financial assessment results.
- Installing or upgrading tools or dependencies.
- Changing the original calculator repository or its GitHub settings without separate approval.
- Inventing API endpoints, contracts or verified platform limits.
- Implementing any roadmap phase before it is approved.
