# Phase 1 Entry Plan — Rojo Workflow and Roblox UI Shell

> **Status: ACCEPTED WITH EXPLICIT DEFERRED ITEMS — formal Project Owner acceptance recorded 30 December 2026 (`docs/phase-01-owner-acceptance.md`).** Phase 1 foundation and Luau UI shell are accepted; deferred/NOT VERIFIED items remain listed in `docs/phase-01-verification-record.md` and the acceptance record and are not completed tests. See `docs/phase-01-verification-record.md` for owner-observed Studio results, agent static checks and remaining NOT VERIFIED items. The roadmap Phase 1 definition (`PROJECT-ROADMAP.md`) and the five M0-accepted documents remain the governing specification; see `docs/phase-00-owner-acceptance.md`. **Owner-approved UI construction decision:** Luau code-built UI is the primary UI approach; Hybrid UI is an optional future approach, not required for Phase 1 (see "UI construction decision" below).

## Objective and scope

**Objective:** Establish a working local Rojo-to-Studio workflow and a navigable Roblox UI shell with clearly labelled placeholder states, kept proportionate to a lightweight standalone visual configuration simulator.

**UI construction decision (approved by the Project Owner; preparation only, not implemented):**
- **Primary UI approach: Luau code-built UI.** Phase 1 UI components are to be created through Luau scripts/modules and managed through the Rojo project structure.
- UI components should be modular and maintainable; presentation and interaction logic should be separated appropriately (for example screen/component presentation vs input/interaction handlers/state).
- UI code must remain separate from solar configuration logic and solar farm generation logic; Phase 1 must not add those later-phase features to the UI modules.
- **Rojo** manages and synchronises the project structure (`default.project.json` mappings and `src/` tree); workspace/Luau files remain the source of truth while syncing.
- **Hybrid UI** (creating or customising selected UI components in Roblox Studio) is permitted only as a future optional approach if specific visual design requirements justify it. It is **not required** for the current Phase 1 implementation; no `StarterGui` mapping or Studio-mapped UI component is required in Phase 1.
- Actual visual, runtime, sync and placeholder verification still requires **Roblox Studio**; Luau code-built UI does not remove the Studio verification dependency or imply that Studio/runtime has been tested.

**In scope (Phase 1 tasks; foundation prepared, owner-observed Studio runtime verification recorded 30 December 2026, remaining checks NOT VERIFIED):**
- Create the accepted proposed `default.project.json` mappings and `src/` folders (`src/shared`, `src/server`, `src/client`), with minimal client/server entry scripts and placeholder ModuleScripts.
- Build a **Luau code-built UI shell** with modular screen/component modules and navigation between Configuration, Visualisation, Results and Scenarios screens, with presentation/interaction logic separated appropriately and a consistent minimal style.
- Keep UI modules separate from solar configuration logic and solar farm generation logic (neither is implemented in Phase 1).
- Show explicit placeholder/not-implemented and error/unavailable states, using the exact label `DEMO DATA — NOT FINANCIAL OUTPUT` wherever mock/placeholder result content appears.
- Document local setup/Studio verification notes and record actual Studio verification results.
- Verify Roblox runs standalone without the web calculator, calculator API or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation neither required nor promised); verify the web calculator remains unaffected without Roblox.

**Out of scope for Phase 1:**
- Real parameter registry loading/validation, handoff contract implementation, or real scenario logic (Phase 2 scope).
- Procedural farm generation, logical/visual panel counts, LOD/streaming or benchmark scenes (Phase 3 scope).
- Any financial calculation, financial assessment result display, API/backend, authentication, multiplayer, persistence, analytics or advanced scenario management.
- Any modification to `my-solar-invt-cal`; visual field definitions remain TBD and must not be invented; no calculator dependency is introduced.

## Required inputs and prerequisites

- M0 documentation baseline accepted on 30 December 2026 (`docs/phase-00-owner-acceptance.md`).
- Accepted architecture proposal for `default.project.json` mappings and directory layout (`docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md` section 5).
- **Owner-approved UI construction decision (recorded above):** primary UI is **Luau code-built UI** managed via the Rojo project structure; **Hybrid UI is optional future work only**, not a Phase 1 requirement. No further UI-approach approval is pending; any workspace/place setup preferences remain minor setup details.
- Local Rojo `7.8.1` binary detected (`rojo --version` run during preparation; only version presence verified).
- **Owner-environment Roblox Studio** with the Rojo Studio plugin/workflow available for sync, play-test and UI verification. Owner-observed Studio runtime verification was recorded on 30 December 2026 (`docs/phase-01-verification-record.md`); the agent Linux environment still lacks Studio, and remaining non-Studio/unperformed checks listed in the verification record are NOT VERIFIED.

## Tasks in order

### A. Tasks that can proceed without Roblox Studio (Phase 1 foundation prepared; maintain only within authorised scope)

1. **Confirm Phase 1 entry/scope and remaining setup details** — the UI construction decision is already confirmed (Luau code-built UI primary; Hybrid UI optional future only); confirm any workspace/place setup preferences and keep Phase 1 scope limited to shell/placeholder work.
2. **Create proposed project mappings** — add `default.project.json` per accepted architecture (`src/shared` → `ReplicatedStorage.Shared`, `src/server` → `ServerScriptService.Server`, `src/client` → `StarterPlayer.StarterPlayerScripts.Client`) and create `src/shared`, `src/server`, `src/client` skeletons; Rojo manages/syncs this structure.
3. **Create minimal entry scripts** — bootstrap server/client entry scripts and minimal placeholder modules only; no registry snapshot, validation logic, generation or financial code.
4. **Build the Luau code-built UI shell** — implement modular screen/component modules and navigation for Configuration, Visualisation, Results and Scenarios (for example under `src/client/ui`), with presentation and interaction logic separated appropriately, consistent minimal styling, placeholder "not implemented" content, and exact mock label where mock/placeholder result content appears. Keep UI modules independent of solar configuration logic and solar farm generation logic; Hybrid UI/Studio-mapped components are not required.
5. **Implement explicit placeholder states** — empty/loading/invalid/unavailable/not-implemented handling for shell screens and clearly labelled disabled optional-integration entry points (no auto-send, no API calls).
6. **Prepare Phase 1 documentation/verification template** — update local setup/Studio test notes as needed and prepare a verification record template for Studio results; do not record test results until actually performed.
7. **Static file sanity checks** — inspect generated files/JSON structure and check no unintended code/dependencies/scope was added; any automated tooling requires owner approval (no Luau test framework is currently selected/installed).

### B. Tasks requiring Roblox Studio / owner environment (owner-observed verification recorded 30 December 2026; deferred items remain NOT VERIFIED)

1. **Rojo/Studio sync verification** — open Roblox Studio in the owner environment, verify Rojo plugin/workflow and `rojo serve` (or owner-approved equivalent) sync `ReplicatedStorage.Shared`, `ServerScriptService.Server` and `StarterPlayerScripts.Client`; verify `default.project.json` mappings and current Studio compatibility for Rojo config/Luau features (NFR-008).
2. **Studio play test** — run Solo/client-server play test, confirm no runtime errors/warnings on placeholder screens.
3. **UI navigation/placeholder verification** — in Roblox Studio, click through all four screens built by Luau modules, confirm placeholder labels/states, `DEMO DATA — NOT FINANCIAL OUTPUT` where applicable, and explicit empty/loading/integration-unavailable/unimplemented states; verify actual visual/runtime behaviour (code-built UI is not verified until tested in Studio).
4. **Standalone verification** — with calculator/API unavailable or disabled, confirm Roblox core shell works with normal Roblox platform connectivity and no automatic Roblox-to-calculator transfer is attempted; confirm calculator remains usable without Roblox.
5. **Record actual results** — write the Phase 1 Studio verification record with Studio version, environment/device, commands/steps executed and observed outcomes. Only report what was actually tested.

## Expected deliverables

- Approved/created `default.project.json` and `src/` project tree managed by Rojo, with minimal entry scripts and modular Luau code-built UI modules (presentation/interaction separated; UI separate from solar configuration/generation logic).
- Local Roblox place/development setup usable in the owner's Roblox Studio (no place binaries committed unless owner approves).
- Navigable Luau code-built placeholder UI shell with exact required labels/states; no Hybrid UI/Studio-mapped components required in Phase 1.
- Updated local development setup notes and a completed Phase 1 verification record **only after** actual Studio testing (visual/runtime verification remains Studio-dependent).

## Acceptance criteria (unchanged from accepted roadmap Phase 1)

- `rojo serve` (or owner-approved equivalent) syncs the project into Roblox Studio; verified and recorded by a human in Studio. Rojo configuration and Luau features are verified against the installed Rojo toolchain and current Roblox Studio, with a verification record (NFR-008).
- User can navigate between the four placeholder screens; no runtime errors in output.
- Roblox runs standalone without the web calculator, calculator API or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation is neither required nor promised); the web calculator remains usable without Roblox.
- No financial calculations, no procedural farm generation and no per-panel instances.
- Placeholder content is clearly labelled as not implemented/demo; explicit empty/loading/integration-unavailable/unimplemented states are present where applicable (FR-023).

## Dependencies and blockers

- **Available/verified:** M0 acceptance record; accepted documentation; local Rojo 7.8.1 binary version.
- **Not available/blocked in this environment:** Roblox Studio installation, Rojo Studio plugin/workflow, Studio sync/play-test/verification, and current Studio/Luau compatibility confirmation.
- **Owner decision recorded:** primary UI approach is **Luau code-built UI**, managed through Rojo; Hybrid UI is optional future work only, not required for Phase 1. Any preferred place/workspace setup preference is a minor setup detail, not a UI-approach blocker.
- **Outstanding TBD decisions (unchanged):** visual field definitions, prefill mappings, Phase 3 generation side, optional integration transport/API design/auth/hosting, and target devices/performance approvals remain TBD for their relevant later phases; none is resolved or required for Phase 1.
- **Not prerequisites:** web calculator availability, API/backend, multiplayer, persistence, analytics, Excel/handoff transport or performance benchmark targets; Hybrid UI is not required for Phase 1.

Implementation status: Phase 1 is **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** by the Project Owner on 30 December 2026 (`docs/phase-01-owner-acceptance.md`). Foundation files, static checks, owner-observed Studio runtime verification and the acceptance criteria classification review are recorded in `docs/phase-01-verification-record.md`; deferred items (explicit cross-application independence runtime confirmation, full visual label/state readback, performance benchmarks, multi-device/accessibility/touch/gamepad checks, exact Studio/device metadata, optional Luau analyzer) remain NOT VERIFIED/deferred and are not completed tests. This document remains the planning baseline.
