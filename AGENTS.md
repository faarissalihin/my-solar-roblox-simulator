# AGENTS.md — My Solar Roblox Simulator

> **Status: ACCEPTED — M0 documentation baseline (30 December 2026); Phase 1 ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026).** Accepted by the Project Owner as the project instruction baseline (`docs/phase-00-owner-acceptance.md`). M0 acceptance is not evidence of runtime, Studio or performance validation. Phase 1 is **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** (`docs/phase-01-owner-acceptance.md`); deferred/NOT VERIFIED items remain as listed in `docs/phase-01-verification-record.md`; later phases remain Proposed. See `PROJECT-ROADMAP.md` for phase status.

## Project purpose

My Solar Roblox Simulator is an interactive **3D visual configuration simulator** for utility-scale solar farm investments in Malaysia. It is an official supporting project for the [Solar Investment Calculator](https://github.com/faarissalihin/my-solar-invt-cal) ([live demo](https://my-solar-invt-cal.streamlit.app/)).

Users configure a solar farm through an interface and the simulator generates a corresponding 3D farm automatically. Users do not place individual panels manually. This is **not** a Roblox entertainment game: no combat, progression, gacha, pets, tycoon loops or unrelated game mechanics.

Repository: <https://github.com/faarissalihin/my-solar-roblox-simulator>

## Two independent applications

The project consists of two **independent** applications:

1. **My Solar Roblox Simulator** (this repository) — visual solar farm configuration and simulation.
2. **My Solar Investment Calculator** (`~/project/my-solar-invt-cal`, web-based Streamlit app) — financial assessment using the existing Python calculation engine.

Both applications MUST remain independently usable:

- Roblox MUST work without requiring the web calculator, calculator API or Roblox-to-calculator data transfer. Roblox still requires normal Roblox platform connectivity; offline Roblox operation is neither required nor promised. A user may open Roblox, configure a solar farm, and leave without using the calculator.
- The web calculator MUST work without requiring Roblox or any Roblox-originated data. A user may use the calculator directly without ever opening Roblox.
- Neither application may require the other to be active. Integration between them is **optional and user-initiated**.

## Relationship with the Python calculator

- The Python calculator in `~/project/my-solar-invt-cal` remains the **sole authoritative financial calculation engine**: financial modelling, cash flows, investment indicators, sensitivity, scenarios and Excel import/export.
- **Do not implement a second financial calculation engine in Luau.** Roblox MUST NOT independently calculate or display as financial assessment results any NPV, IRR, LCOE, payback period, DSCR, cash flow, tax or other investment indicator. Roblox may calculate or display simple visual configuration values where appropriate (for example derived DC capacity), but MUST label them as visual/derived values and MUST NOT present them as financial assessment results.
- **Optional handoff flow:** a user completes visual configuration in Roblox, Roblox makes the relevant configuration data available, the user explicitly chooses to send it to the web calculator, the web calculator receives and validates it, prefills relevant calculator fields only where an approved mapping exists, presents inputs for user review, and the user explicitly reviews and confirms the financial assumptions. Only after confirmation may the user execute the calculation in the web calculator; the Python engine produces results and the web calculator displays them. **Receiving data MUST NOT automatically execute the financial calculation.** Results are displayed in the web calculator, not calculated by Roblox.
- **No silent overwrites:** the web calculator MUST distinguish values received from Roblox, existing calculator defaults, values entered/modified by the user, and values that remain missing or invalid. The user can review and modify relevant assumptions before calculation. Do not silently overwrite financial assumptions or assume visual configuration data is sufficient for a financial assessment.
- **Capacity consistency:** the calculator uses `capacity_mwp` as installed DC capacity. Roblox visual configuration may eventually provide panel count and panel rating; if both are available and derived capacity `capacity_mwp = panel_count × panel_rating_wp / 1,000,000` is compared with or used to prefill calculator `capacity_mwp`, show a discrepancy/validation warning when the values differ. Never silently overwrite `capacity_mwp`; panel count/rating do not currently exist in the calculator; any prefill mapping must be explicitly documented and approved; visual field definitions require owner approval before use.
- The original calculator's parameter registry (`my-solar-invt-cal/data/defaults.toml`, schema 0.2, 22-parameter baseline at the time of writing) remains the authoritative source for parameter definitions.
- The simulator uses a **generated snapshot** of that registry. The snapshot MUST record its source version, provenance (source repository and commit/tag), generation date and review date. The snapshot is not independently authoritative and must not be assumed to reflect the latest registry without verification. **Do not hardcode parameter values, ranges, units or labels** into simulator code; regenerate the snapshot deliberately when the registry changes. The baseline may change.
- **Change isolation:** the simulator runtime and ordinary simulator development workflow MUST NOT modify the original calculator repository. Separately approved and explicitly scoped work in `my-solar-invt-cal` remains possible (including any future web-calculator receiving/prefill UI or endpoint), but it requires its own approval and is not part of ordinary simulator work.
- Mock or placeholder results are allowed only when clearly labelled exactly: **`DEMO DATA — NOT FINANCIAL OUTPUT`**. Never present mock data as a financial assessment result. Roblox MUST NOT mark any result as calculated; actual financial results are produced and displayed only by the web calculator after user confirmation.
- **API direction:** the intended long-term integration is an optional Roblox-to-web-calculator API. No API endpoint exists today, no backend integration is implemented, and API design, authentication, validation, error handling and hosting remain future technical work. API integration MUST NOT become a prerequisite for standalone use of either application. Do not claim any API/backend is implemented.
- Visual configuration (panel count, panel rating, land area, spacing, orientation, layout) is separate from financial parameters. Unresolved visual field types/units/limits/enums remain TBD until approved.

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
- Phases 2–8 remain **Proposed** (not approved, started, completed or accepted) in `PROJECT-ROADMAP.md`.
- Do not implement features beyond the authorised phase scope or the user's request. If a task seems to need extra features, stop and ask.
- Do not commit or push unless the user asks. When asked, follow the repository's existing Git configuration.

## Development principles

- Keep the initial version lightweight and standalone: a working Roblox visual prototype, configuration information display, and basic scenario exploration where practical. Roblox MUST remain usable without the web calculator, calculator API or Roblox-to-calculator data transfer (normal Roblox platform connectivity is still required; offline operation is neither required nor promised). Optional handoff to the web calculator, Excel exchange and direct API integration are incremental future possibilities, not mandatory initial deliverables. The web calculator remains usable without Roblox. Do not require multiplayer, persistent storage or analytics for the initial version. Defining the handoff data contract in Phase 2 is design work only; it does not implement a transfer transport or API and does not make optional integration a prerequisite.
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

- **Client:** input UI, metadata display, local validation feedback, camera and visual exploration, basic scenario UI, and (if approved) a user-initiated "continue to calculator" handoff control. No secrets, no authoritative state, no direct HTTP calls, no automatic data transfer. If Phase 3 selects client-side visual generation, the client only renders a farm from server-approved configuration.
- **Server:** authoritative accepted configuration state and validation. If Phase 3 selects server-side generation, also procedural layout generation and instance/streaming management. If optional integration is approved, prepare/send handoff data only after explicit user action and make future API calls server-side only. Validate and rate-limit every RemoteEvent/RemoteFunction payload. The execution side for visual generation (server or client) is to be evaluated in Phase 3; choose the simplest approach with acceptable performance and consistency.
- **Shared:** contract types, generated registry snapshot, validation rules, pure layout maths. Shared code must not hold secrets or perform privileged actions.
- **Optional calculator integration (future, not implemented):** intended long-term direction is an optional Roblox-to-web-calculator API. The web calculator validates incoming data, prefills only explicitly approved mappings, presents inputs for review and requires explicit user confirmation before running the existing Python engine and displaying results. Receiving data MUST NOT automatically trigger calculation. No endpoint, backend or API contract exists yet; no secrets in Roblox clients; standalone use of both apps is always preserved.

## Security requirements

- Never commit credentials, API keys, tokens or `.env` files. Never place secrets in Roblox clients or shared modules.
- Use `HttpService` only from server-side code; never trust client-supplied values without server validation. Data transfer to the calculator must be explicitly initiated by the user, never sent automatically or in the background; an unavailable calculator/API must leave Roblox fully usable.
- Incoming/prefilled calculator data must be validated and distinguished from defaults, user modifications and missing/invalid values; never silently overwrite financial assumptions or auto-execute calculation on receipt.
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

- Full Roblox UI implementation, procedural generation, financial calculations, backend/API, database or persistence.
- Auto-sending configuration to the calculator, auto-executing calculator calculations, or silently overwriting calculator financial assumptions.
- Making either application require the other to be active, or displaying mock/visual values as financial assessment results.
- Installing or upgrading tools or dependencies.
- Changing the original calculator repository or its GitHub settings without separate approval.
- Inventing API endpoints, contracts or verified platform limits.
- Implementing any roadmap phase before it is approved.
