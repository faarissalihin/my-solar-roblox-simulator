# Roblox Development Guidelines — My Solar Roblox Simulator

> **Status: ACCEPTED — M0 baseline (30 December 2026); Phase 1 ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026); scope amended 30 December 2026; Phase 2 entry decisions recorded 31 December 2026 (entry gate partially satisfied); Phase 2 initial defaults recorded 31 December 2026.** Accepted as the project development-guideline baseline (`docs/phase-00-owner-acceptance.md`). Practical conventions for future implementation phases; M0/Phase 1 acceptance is not evidence that deferred tests or performance validation have passed. Deferred/NOT VERIFIED items remain listed in `docs/phase-01-verification-record.md` and `docs/phase-01-owner-acceptance.md`; phases 2–8 remain Proposed. **Phase 2 remains PROPOSED — NOT AUTHORISED:** the Project Owner's 31 December 2026 entry decisions (`docs/phase-02-entry-decision-record.md`) record high-level direction for seven physical/visual fields (`panel_orientation` replaced by independent `panel_azimuth_deg` and `panel_tilt_deg`), and `docs/phase-02-initial-defaults-owner-decision.md` records Owner-approved initial simulator defaults; placeholder-only UI is excluded by default, `derived_visual_capacity_mwp` remains optional, mapping to calculator `capacity_mwp` is excluded without separate approval, handoff is documentation/design only and API/backend/authentication/transport/calculator changes are excluded; remaining technical field specifications and validation rules remain pending and implementation requires separate explicit authorisation. **Project Owner scope decision dated 30 December 2026:** Roblox manages only physical/visual configuration; all 22 financial-model parameters belong exclusively to the standalone Web Calculator and must not be exposed, edited, calculated or managed in Roblox; optional future handoff is physical/visual prefill candidates only, design-level in Phase 2; API/backend/transport/auth/calculator-side implementation requires future separate authorisation. See `docs/scope-impact-report-roblox-calculator-separation.md`. Where platform-specific behaviour is uncertain, verify against current official documentation: Roblox <https://create.roblox.com/docs> and Rojo <https://rojo.space/docs/>. Do not invent API behaviour from memory.

## 1. Ground rules

- Read `AGENTS.md`, the SRS (`docs/MY-SOLAR-SIMULATOR-SRS.md`), architecture and current roadmap status before changing code.
- Keep the initial version lightweight and **standalone**: working Roblox physical/visual prototype, physical/visual configuration display, and basic scenario exploration where practical. Roblox must work without the web calculator, calculator API or Roblox-to-calculator data transfer; Roblox still requires normal Roblox platform connectivity and offline Roblox operation is neither required nor promised. The web calculator must work without Roblox. Optional calculator handoff (approved physical/visual prefill candidates only)/Excel/API are future integration possibilities requiring separate authorisation, not mandatory initial deliverables; Phase 2 handoff data contract definition is design-only and does not implement a transport/API/backend/auth/calculator-side flow. Do not require multiplayer, persistent storage, analytics or advanced scenario management for the initial version.
- **Ownership boundary (30 Dec 2026 scope decision):** Roblox manages only physical/visual configuration. Never expose, edit, calculate or manage the calculator's 22 financial-model parameters, a financial parameter registry/snapshot, financial defaults/ranges or a financial-parameter editor UI in Roblox. The calculator exclusively owns all 22 financial-model parameters and its registry.
- Only implement an approved phase/scope. Stop and ask before adding features, dependencies or infrastructure.
- Never implement financial calculations or financial assessment results in Luau. The existing Python calculator engine in the web calculator is the sole financial authority for all financial calculations/outputs; Roblox may show simple physical/visual configuration values labelled visual/derived (e.g. optional `derived_visual_capacity_mwp` if definitions are approved) but not as financial assessment results or calculator-owned `capacity_mwp`.
- Never create one Part/Model per logical panel. Always distinguish logical panel count, visual panel representations and Roblox instances.
- Label mock results exactly `DEMO DATA — NOT FINANCIAL OUTPUT`; never show them as calculated. Integration with the web calculator is optional and user-initiated; Roblox may send only approved physical/visual prefill candidates; receiving data must never auto-execute calculation, and the calculator validates/presents mapped values for review, handles missing financial inputs via defaults or user entry, and requires explicit user review/confirmation of financial assumptions before calculation.
- No secrets or credentials in repository, clients or shared modules.
- Change isolation: the simulator runtime and ordinary simulator development workflow must not modify the original calculator repository (`~/project/my-solar-invt-cal`); separately approved and explicitly scoped work there requires its own approval.
- Do not invent physical/visual field definitions (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout`). The 31 December 2026 Phase 2 entry decision record (`docs/phase-02-entry-decision-record.md`) records high-level definition direction and replaces `panel_orientation` with independent azimuth and tilt fields; `docs/phase-02-initial-defaults-owner-decision.md` records Owner-approved initial simulator defaults only (simplified visual defaults, not engineering specifications). The `farm_layout` option list is approved as a closed list (`rectangular`, `land_fitted`, `custom`); valid ranges, limits, precision rules, angle conventions, validation rules and constraints require explicit Owner approval before physical validation, optional `derived_visual_capacity_mwp` or actual configuration editing can be implemented/accepted (owner-decision gate; entry gate partially satisfied). Placeholder-only UI is excluded from Phase 2 by default; any exception requires separate Owner approval and does not constitute completed physical configuration functionality.

## 2. Luau coding conventions

- Start new modules with `--!strict`. Prefer explicit types on function parameters/returns and shared data structures; avoid `any` unless unavoidable at a validated boundary.
- Localise services at the top of the module:
  ```luau
  local ReplicatedStorage = game:GetService("ReplicatedStorage")
  local ServerScriptService = game:GetService("ServerScriptService")
  ```
- Use `task.wait`, `task.spawn`, `task.defer` rather than legacy `wait`/`spawn`/`delay` (verify current Roblox docs for scheduling APIs).
- Use `local` everywhere; no accidental globals. Prefer generalized iteration and string interpolation where readable.
- Keep functions small and single-purpose. Return early on invalid input.
- Comments: explain why, in one line. Do not narrate obvious code or leave commented-out code.
- Do not copy financial-registry metadata or parameter values/ranges/defaults into Roblox code; Roblox has no financial registry snapshot. Recorded initial physical/visual defaults are limited to those in `docs/phase-02-initial-defaults-owner-decision.md`; remaining physical/visual field definitions and validation rules remain pending explicit Owner approval and must not be hand-invented. Internal technical placeholders are design/data-model scaffolding only and do not mean a TBD placeholder UI is displayed automatically.
- Validate untrusted inputs (remote payloads, pasted handoff contracts, future optional API responses) at the boundary: type checks, finite-number checks, size limits, ranges. Check the type first, then exclude NaN, positive infinity and negative infinity:
  ```luau
  local function isFiniteNumber(value: any): boolean
      if type(value) ~= "number" then
          return false
      end
      return value == value and value ~= math.huge and value ~= -math.huge
  end
  ```
- Use `pcall`/`xpcall` for expected failure boundaries (remote handlers, optional API/handoff calls, generation) and return structured errors; never silently swallow errors.
- No unused imports/variables or dead code. Do not add third-party Luau packages/frameworks without owner approval.
- Do not use `loadstring`, arbitrary code execution, user-supplied URLs or unsafe string evaluation.

## 3. File and folder organisation (proposed; pending approval)

```
src/
├── shared/     -> ReplicatedStorage.Shared
├── server/     -> ServerScriptService.Server
└── client/     -> StarterPlayer.StarterPlayerScripts.Client
```

- `shared/`: physical/visual contract definitions and internal technical placeholders only (seven fields; initial defaults recorded, remaining detailed specs pending; technical placeholders are design/data-model scaffolding and do not imply automatic TBD UI display), physical/visual validation rules, pure layout maths, design-level handoff data types only. No financial registry snapshot, financial-parameter validation or financial data. No Roblox instance creation or privileged actions.
- `server/`: bootstrap, physical/visual configuration state service, farm generator only if Phase 3 selects server-side generation, optional future physical-prefill handoff/future API service only if separately approved (not implemented).
- `client/`: bootstrap, app state, screen/component modules, camera controller.
- `tools/`: only for approved physical/visual tooling if needed (none exists; no financial registry snapshot generator belongs in Roblox).
- Do not add generated financial registry files to this repository. Roblox does not import/mirror `my-solar-invt-cal/data/defaults.toml`.
- `default.project.json` and `src/` were created in the Phase 1 foundation from the architecture proposal; static `rojo build` validation succeeded and owner-observed Studio verification is recorded in `docs/phase-01-verification-record.md`; Phase 1 is accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`), and deferred checks (runtime cross-application independence, visual label/state readback, performance, multi-device/accessibility/input, Studio metadata, optional Luau analyzer) remain NOT VERIFIED/deferred. Future structure changes require authorised phase scope and documentation updates.

## 4. Naming conventions

| Item | Convention | Example |
|---|---|---|
| Files / ModuleScripts | `PascalCase.luau` | `ConfigService.luau`, `Validation.luau` |
| Server entry scripts | `name.server.luau` (Script) | `init.server.luau` |
| Client entry scripts | `name.client.luau` (LocalScript) | `init.client.luau` |
| Functions / locals | `camelCase` | `validateConfiguration` |
| Types | `PascalCase` | `ConfigPayload` |
| Constants | `UPPER_SNAKE_CASE` | `MAX_PAYLOAD_BYTES` |
| Remote instances | `PascalCase` with clear verb/noun | `SubmitConfiguration` |
| Generated farm folders | Stable descriptive names | `Workspace/SolarFarm/Chunks/Chunk_0_0` |

Verify Rojo's handling of folder init files and `.server.luau`/`.client.luau` suffixes against the installed Rojo version's documentation before relying on them.

## 5. ModuleScript organisation

- One ModuleScript per clear responsibility. Prefer returning a table of functions/constants over classes with hidden state unless state encapsulation is clearly needed.
- Pure modules (`Validation`, `LayoutMath`, `Contract`) must not require Roblox services or create instances, so they can be checked without Studio. Pass plain tables in and out.
- Roblox-facing modules wrap pure modules: e.g. `ConfigService` holds accepted values on the server and calls `Validation`; the generation module turns `LayoutMath` output into grouped instances on whichever side (server or client) Phase 3 selects.
- Dependencies flow one way: `shared` is required by `server`/`client`; `client` and `server` never require each other.
- Avoid circular requires. Do not expose mutable internal tables directly; return copies or controlled setters.
- Exact module names in the architecture document are proposals; rename only with a doc update.

## 6. Client/server separation

- **Client:** collects physical/visual input and shows physical/visual validation feedback only after explicit Owner approval of the completed seven-field specification; renders approved physical/visual metadata read-only (placeholder-only UI is excluded from Phase 2 by default; any separately Owner-approved placeholder-only UI does not constitute completed physical/visual configuration functionality), runs camera/exploration, manages UI-only state. No financial-model parameters. If Phase 3 selects client-side visual generation, the client builds the visual farm deterministically from server-approved physical/visual configuration and shared layout maths. Never authoritative for accepted configuration; never holds secrets; never calls `HttpService`; never automatically sends configuration to the calculator or calls calculation APIs.
- **Server:** owns accepted **physical/visual** configuration state only, re-validates every incoming physical/visual payload, enforces rate limits/size limits, returns display data to clients. No financial-model parameter state/validation. If Phase 3 selects server-side visual generation, the server also generates/streams farm instances. If optional future calculator handoff/API is approved, prepare approved physical/visual prefill candidates and make future API calls only after explicit user action, server-side only; never auto-send/auto-calculate; never treat optional integration as required for core Roblox use.
- **Generation strategy:** do not assume server-side or client-side visual generation is final before Phase 3 evaluation. Phase 3 compares both against measured performance and consistency, then chooses the simplest approach and avoids unnecessary networking or replication complexity. The server remains authoritative for accepted physical/visual configuration either way.
- **Standalone operation:** Roblox core features must work with no calculator/API access or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation is neither required nor promised). The web calculator remains independently usable without Roblox and exclusively owns its 22 financial-model parameters; do not introduce a dependency on Roblox data into standalone calculator use.
- Use `RemoteEvent` for one-way notifications and `RemoteFunction` only for request/response where needed; keep the remote surface minimal and documented. Do not expose generic "invoke anything" remotes.
- Validate arguments explicitly; never pass client tables straight into internal services without normalising/checking shape and limits.
- Handle player join/leave and per-player state cleanly (clean up connections and session data).
- Do not use `HttpService` in client or shared code. If an optional API token is needed later, keep it server-side only; never transfer configuration automatically or in the background, and handle API/calculator unavailable states while keeping Roblox usable.
- Roblox API details (remote semantics, streaming replication, instance limits) must be verified against current official docs.

## 7. UI implementation guidelines

- Proposed screens: Configuration, Visualisation, Results, Scenarios. Keep each screen a separate module; share small components (labels, value fields, banners, buttons).
- **Owner-approved primary UI approach: Luau code-built UI** managed through the Rojo project structure; keep components modular and maintainable, separate presentation and interaction logic appropriately, and keep UI separate from solar configuration and solar farm generation logic. Hybrid UI (Studio-created/customised components) is permitted only as a future optional approach if specific visual design requirements justify it; it is not required for Phase 1. If any Studio-mapped instances are introduced later, keep a clear ownership rule and never mix mapped and manually-edited instances. Actual visual/runtime verification still requires Roblox Studio.
- Until the remaining seven-field physical/visual specification receives explicit Project Owner approval (high-level direction and initial defaults recorded 31 December 2026; remaining technical details pending), physical/visual configuration editing and validation are unavailable. Placeholder-only UI is excluded from Phase 2 by default; any separately Owner-approved placeholder-only UI does not constitute completed physical/visual configuration functionality. Once field definitions are approved, physical/visual field metadata is read-only and inputs allow only value editing for approved physical/visual fields; use inputs appropriate to approved field kinds, treat UI constraints as hints, rely on shared physical/visual validation. No financial-model parameter inputs/editor.
- Show clear field-level errors and a summary; retain previous valid physical/visual configuration/scene on failure.
- Mock/demo components must render provenance: mock values always display `DEMO DATA — NOT FINANCIAL OUTPUT` prominently. Roblox never marks results as calculated, never displays financial assessment results, never manages financial-model parameters, and never invents financial results; real financial results are calculated and displayed in the web calculator after user confirmation. Simple physical/visual configuration values (e.g. optional `derived_visual_capacity_mwp` if approved) are clearly labelled visual/derived and never presented as financial assessment.
- If optional future handoff is approved, add a clearly user-initiated "continue to financial assessment" control only for approved physical/visual prefill candidates; never auto-send or auto-calculate. If integration is unavailable/unimplemented, disable or clearly label the action. Any optional Roblox derived value must use the distinct name `derived_visual_capacity_mwp`; if it is separately approved for comparison/offered as prefill candidate for calculator `capacity_mwp`, the calculator shows a discrepancy/validation warning when values differ and never silently overwrites `capacity_mwp`; missing financial inputs use calculator defaults/user entry.
- Provide explicit empty/loading/error/unavailable/not-implemented states. Disable or clearly label unimplemented actions.
- Keep text legible at supported screen sizes; proposed minimum 4.5:1 contrast for normal text; make controls large enough for touch/gamepad where practical. Verify UI scaling/layout behaviour against current Roblox docs.
- Avoid rebuilding the entire UI tree on each state change; update only changed elements/components (measure if performance issues arise).

## 8. Rojo synchronisation practices

- Current state: Phase 1 foundation files exist (`default.project.json`, `src/`); static `rojo build` succeeded, owner-observed Studio runtime verification is recorded for 30 December 2026 (`docs/phase-01-verification-record.md`), and Phase 1 is accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`). Deferred checks (runtime cross-application independence, visual label/state readback, performance, multi-device/accessibility/input, Studio metadata, optional Luau analyzer) remain NOT VERIFIED/deferred; document actual commands/observations when performed.
- Verify Rojo version with `rojo --version` (7.8.1 was detected during preparation). Installing the Rojo Studio plugin or changing Rojo configuration requires owner approval.
- While Rojo is connected/syncing, the filesystem is the source of truth for mapped paths: edit files on disk, not the mapped instances in Studio. Manual Studio edits to mapped instances can be overwritten on re-sync.
- Unmapped Studio instances (if any are allowed later) must be documented and kept separate from mapped trees; do not commit place binaries unless owner approves.
- Do not start Rojo/Studio processes unless explicitly necessary and authorised. When running a sync session for testing, record the command, environment and result.
- Check `default.project.json` mapping paths exist before serving; keep the JSON minimal (no unused mappings).
- If Rojo reports build/sync errors, resolve in filesystem and re-test; do not work around by copying files manually.

## 9. Testing in Roblox Studio

No automated Luau test runner is selected/installed. Use this manual checklist (expand per phase) and record results with Studio version/device context:

1. **Sync:** start Rojo serve (when authorised), connect in Studio, confirm `ReplicatedStorage.Shared`, `ServerScriptService.Server` and `StarterPlayerScripts.Client` populate without errors.
2. **Play test (Solo / client-server):** Play in Studio (F5 or current equivalent; verify current Studio UI), check Output for errors/warnings on client and server.
3. **UI checks:** navigate every screen; verify no physical/visual editing or validation exists before the remaining seven-field specification is explicitly Owner-approved; placeholder-only UI is excluded from Phase 2 by default, so verify no additional placeholder-only configuration UI is presented as Phase 2 functionality (any separately Owner-approved exception must be clearly labelled read-only placeholder content and not treated as completed configuration functionality); after field approval verify metadata read-only, editing allowed only for approved physical/visual values, reset uses the Owner-approved initial defaults recorded in `docs/phase-02-initial-defaults-owner-decision.md`, truncation/overflow at supported resolutions; confirm no 22 financial-model parameter editor/inputs/values are present in Roblox.
4. **Validation checks:** once physical/visual definitions are owner-approved, test missing required physical fields, invalid type/non-numeric/non-finite input, out-of-range values, invalid permitted values/enums and unknown physical fields; confirm field-level errors and server rejection; confirm invalid payloads cannot bypass via remote invocation. Do not test or implement financial-parameter/cross-field validation (`debt_tenor_years > ppa_term_years`) in Roblox; that belongs to the calculator.
5. **Generation checks:** regenerate from changed visual config; confirm deterministic layout, visual representation count vs logical count, instance count diagnostic, last valid scene retained on failure, extreme config warning/degradation.
6. **Labels/provenance:** confirm `DEMO DATA — NOT FINANCIAL OUTPUT` is visible on every mock result view; confirm Roblox never shows a calculated status or financial assessment results; confirm simple visual config values are labelled visual/derived; confirm timeline disclaimer if implemented.
7. **Performance:** run default and stress scenes on reference device; record logical count, visual count, actual instance count and observed frame time (Studio stats/MicroProfiler; verify current tools in docs). Do not report remembered or assumed numbers.
8. **Standalone check:** with calculator/API unavailable or disabled, confirm all Roblox core physical/visual configuration/generation/display features work with normal Roblox platform connectivity (this is not an offline test; offline Roblox operation is neither required nor promised) and no automatic Roblox-to-calculator data transfer is attempted; confirm the web calculator remains usable without Roblox data and retains its 22 financial-model parameters. Confirm no 22 financial-model parameters are exposed/edited/calculated/managed in Roblox.
9. **Optional future handoff checks (only when integration phase exists):** confirm transfer requires explicit user action and sends only approved physical/visual prefill candidates (no financial-model parameters from Roblox); receiving validates data and never auto-executes calculation; web calculator distinguishes physical prefill candidates/calculator defaults/user-modified/missing-invalid financial inputs, presents only approved mappings for review, handles missing financial inputs via existing defaults or user entry, and requires explicit user confirmation before Python calculation and result display; capacity discrepancy warning does not overwrite `capacity_mwp` or financial assumptions.
10. **Error paths:** simulate optional API/calculator unavailable/failure (stub or disabled endpoint when integration exists), invalid pasted handoff, oversized file upload (when Excel phase exists); confirm safe, clear behaviour, last valid configuration/scene retained on failed regeneration, and standalone Roblox remains usable.

Also run any automated tests/self-checks added for shared logic and record commands/outputs. If something cannot be tested here (e.g. Roblox Studio unavailable in Linux environment), state it explicitly.

## 10. Performance and optimisation guidelines

- Measure first: benchmark observations must separately record logical panel count, visual representation count, actual Roblox instance count and observed frame time with environment details; do not present provisional targets (including the proposed 30 FPS / 2-second targets) as verified limits or mandatory thresholds until benchmarked and owner-approved.
- Never instantiate one Part/Model per logical panel. Use grouped visual representations and an explicit logical-to-visual mapping.
- Align visual generation with the architecture and Phase 3 evaluation: do not build both server-side and client-side generation or mandate one side before the evaluation; implement the simplest side chosen with acceptable measured performance and consistency.
- Use spatial chunking so the DataModel contains only needed chunks; evaluate `StreamingEnabled` and Roblox streaming/LOD features in Studio; verify API/property names in current docs before use.
- Prefer anchored, non-physics instances for static farm geometry; disable unnecessary collisions/touches/queries on decorative representations (verify applicable properties in docs).
- Avoid per-frame allocation/instance creation in render loops; batch generation across frames (`task.wait`/`task.spawn` respecting budget) to avoid long freezes.
- Keep remote payloads compact; send configuration/state, not large instance lists or full history each update.
- Instance cleanup must respect ownership and lifecycle. Tag or track which root/instances belong to each session/player and clean up only what that owner created. In the current single-player/private-session scope, a shared farm root may serve the session; if a player leaves, remove only instances owned by that player (or the shared root only when the session ends) and never delete visual objects belonging to other players or a shared session. Keep this simple and proportionate to the single-player/private-session scope; revisit ownership rules if multiplayer is ever added. Clean up connections and avoid leaks/unbounded growth on regeneration.
- Agree an instance budget per representation tier and stress case in Phase 3; exceeding it requires redesign or explicit owner approval.
- Do not assume performance of very large farms; if a config exceeds measured budgets, warn/degrade gracefully.

## 11. Documentation and change reporting

- Update relevant docs in the same change: SRS for requirement changes, architecture for design decisions, roadmap for phase status (only owner-approved status changes), guidelines for conventions. Preserve historical acceptance records unchanged; record new owner scope decisions separately with their date and traceability.
- Keep status honest: record explicit owner acceptance (for example `docs/phase-00-owner-acceptance.md`, `docs/phase-01-owner-acceptance.md`) before marking a document or milestone accepted; M0 baseline is ACCEPTED and Phase 1 is ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026), with deferred/NOT VERIFIED items preserved as not completed tests; the 30 December 2026 scope decision separates Roblox physical/visual configuration from calculator-owned 22 financial-model parameters (see `docs/scope-impact-report-roblox-calculator-separation.md`); the 31 December 2026 Phase 2 entry decision record (`docs/phase-02-entry-decision-record.md`) records high-level field direction, placeholder-only UI exclusion by default, optional derived capacity, excluded `capacity_mwp` mapping and design-only handoff scope, and `docs/phase-02-initial-defaults-owner-decision.md` records Owner-approved initial simulator defaults only; remaining detailed field specifications/validation rules remain pending and Phase 2 remains Proposed — not authorised; later phases remain Proposed until explicitly approved; do not mark anything completed/accepted without owner sign-off.
- Reference requirement IDs (`FR-###`, `NFR-###`) in code comments/PR notes/tests where useful.
- Report in every change summary: what changed, files affected, assumptions made, what was actually tested (command/output/environment), what was NOT tested or verified, and any risks/limitations.
- When uncertain about Roblox/Rojo API behaviour, point to current official docs and flag for verification rather than guessing or writing speculative code.
- Git: small coherent commits with clear messages only when requested; never commit secrets, local Studio binaries or generated caches unless owner approves; do not force-push `main` or alter GitHub settings without explicit instruction.
