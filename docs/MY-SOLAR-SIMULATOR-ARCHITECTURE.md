# My Solar Roblox Simulator — Preliminary Technical Architecture

> **Status: ACCEPTED — M0 baseline (30 December 2026); Phase 1 ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026); Phase 2 entry decisions recorded 31 December 2026 (entry gate partially satisfied); Phase 2 initial defaults recorded 31 December 2026; ODR-10 limited prototype visual scope and ODR-11 Controlled Prototype-First Gate recorded 31 December 2026; Phase 2 specification ACCEPTED BY OWNER 31 December 2026 (`docs/phase-02-specification-owner-acceptance.md`) and full Phase 2 implementation, including the ODR-10 limited 3D prototype, AUTHORISED 31 December 2026 (`docs/phase-02-implementation-owner-authorisation.md`); Phase 3 not authorised.** Accepted as the project architecture baseline (`docs/phase-00-owner-acceptance.md`). It remains the architecture specification; Phase 1 foundation files and owner-observed Studio runtime verification are recorded and accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`), while later proposals remain unverified/not implemented. M0/Phase 1 acceptance is not evidence that deferred tests or performance validation have passed. Deferred/NOT VERIFIED items remain in `docs/phase-01-verification-record.md`; phases 2–8 remain not started/completed; later phases remain Proposed. **Phase 2 specification is ACCEPTED BY OWNER (31 December 2026; `docs/phase-02-specification-owner-acceptance.md`) and full Phase 2 implementation, including the ODR-10 limited 3D prototype, is AUTHORISED (31 December 2026; `docs/phase-02-implementation-owner-authorisation.md`); Phase 3 remains not authorised:** the Project Owner's 31 December 2026 entry decisions (`docs/phase-02-entry-decision-record.md`) record high-level direction for seven physical/visual fields (`panel_orientation` replaced by independent `panel_azimuth_deg` and `panel_tilt_deg`), and `docs/phase-02-initial-defaults-owner-decision.md` records Owner-approved initial simulator defaults for all seven fields; `panel_rating_wp` range `100–1,000 Wp` and `array_spacing_m` range `1.0–20.0 m` are Owner-accepted in `docs/phase-02-prototype-first-specification.md` (ACCEPTED BY OWNER, 31 December 2026; `docs/phase-02-specification-owner-acceptance.md`). ODR-10 (`docs/phase-02-prototype-first-owner-decision.md`) includes only the limited 3D prototype visual subset in Phase 2 and retains remaining Phase 3 work; ODR-11 approves the Controlled Prototype-First Gate (configuration contract, related validation rules, logical panel count integrity and data safety rules clear, explicit, deterministic and testable; clearly defined/testable/data-integrity-safe `Provisional` validation rules allowed; critical ambiguous rules not assumed; non-critical visual details may remain `Provisional`; provisional is not `Approved`). Remaining technical specifications remain pending/provisional/deferred/requires-testing, and full Phase 2 implementation is authorised (31 December 2026; `docs/phase-02-implementation-owner-authorisation.md`); Phase 3 and other out-of-scope work remain not authorised.
>
> **Scope amendment — Project Owner decision dated 30 December 2026:** Roblox Simulator manages **only physical/visual configuration** of the solar farm. All **22 financial-model parameters belong exclusively to the standalone Web Calculator**; Roblox MUST NOT expose, edit, calculate or manage them. Roblox may optionally send approved physical/visual configuration data as prefill candidates; the calculator validates received data, presents mapped values for user review, handles missing financial inputs via its existing defaults or user entry, and requires explicit user review/confirmation before calculation. Receiving Roblox data never automatically executes calculation; Python is sole financial authority; integration is optional/user-initiated; API/backend/transport/calculator-side implementation is future integration work requiring separate authorisation. See `docs/scope-impact-report-roblox-calculator-separation.md`.

## 1. Basis and confirmed vs proposed

### Confirmed by project background (inspection verified where noted)

- Roblox platform with Luau; local development uses Roblox Studio + Rojo for filesystem sync.
- Rojo 7.8.1 binary detected locally (`~/.local/bin/rojo`); sync with Studio not tested.
- Repository at preparation time contains only `README.md` and Git metadata; no Rojo config, no `src/`, no Luau files, no tool/dependency configs. Remote `origin` is `git@github.com:faarissalihin/my-solar-roblox-simulator.git`, branch `main`.
- Original calculator (`~/project/my-solar-invt-cal`) is the sole authoritative Python financial engine (web calculator). Read-only inspection confirmed: its `data/defaults.toml` registry schema 0.2 has 22 parameters in 7 categories; cross-field rule `debt_tenor_years <= ppa_term_years`; Excel template import/export exists in Python with strict all-or-nothing validation and 5 MB limit. These 22 financial-model parameters belong **exclusively** to the calculator; Roblox does not load, expose, edit, calculate or manage them.
- **Two independent applications:** My Solar Roblox Simulator (3D **physical/visual configuration**/simulation) and My Solar Investment Calculator (web-based financial assessment). Both must remain independently usable within their respective platform requirements; neither requires the other to be active. Roblox must work without the web calculator, calculator API or Roblox-to-calculator data transfer; Roblox still requires normal Roblox platform connectivity and offline Roblox operation is neither required nor promised. The web calculator must work without Roblox or Roblox-originated data.
- **Optional, user-initiated integration:** Roblox may make approved physical/visual configuration data available as prefill candidates; the user explicitly chooses to send it to the web calculator; the calculator validates it, presents mapped prefill candidates only where an approved mapping exists, handles missing financial inputs through its existing defaults or user entry, presents inputs for user review, and requires explicit confirmation of assumptions. Only after confirmation may the user execute calculation; Python produces all financial results/outputs and the web calculator displays them. Receiving data must NOT auto-execute calculation; financial-model parameters are calculator-owned and never managed by Roblox.
- **Value provenance and capacity consistency:** calculator must distinguish received physical/visual prefill candidates, calculator defaults, user-entered/modified values and missing/invalid financial inputs; never silently overwrite financial assumptions; `capacity_mwp` is exclusively calculator-owned and never silently overwritten; any optional Roblox derived visual value uses the distinct name `derived_visual_capacity_mwp`; if it is compared with or offered as a prefill candidate for calculator `capacity_mwp`, show a discrepancy/validation warning when values differ; any mapping of `derived_visual_capacity_mwp` to `capacity_mwp` is optional, requires separate Owner approval, and must never silently overwrite the calculator value; panel count/rating do not exist in calculator currently.
- Simulator scope: standalone 3D **physical/visual configuration**, future procedural farm generation, physical/visual configuration display, optional basic scenario exploration, and optional user-initiated handoff of approved physical/visual prefill candidates to the web calculator. Roblox does not expose/edit/calculate/manage financial-model parameters or display financial assessment results.
- Mock/visual values in Roblox must retain exact label `DEMO DATA — NOT FINANCIAL OUTPUT`; Roblox must never mark mock values as calculated. Roblox may show simple physical/visual configuration values labelled visual/derived (e.g. in future if approved); not financial-model parameters.
- **API direction:** intended long-term integration is an optional Roblox-to-web-calculator API; no API endpoint, backend, transport, authentication or API contract exists today and no backend integration is claimed implemented. API/backend/auth/transport/calculator-side implementation requires future separate authorisation and must never become prerequisites for standalone use.
- Progressive path: no financial engine or financial-model parameter management in Luau; no one-instance-per-panel; no assumption Roblox natively processes `.xlsx`; no automatic transfer/calculation on receiving data.

### Proposed, requiring evaluation and approval

- `src/` layout and `default.project.json` mappings in section 5 (existing Phase 1 baseline; Phase 2 physical/visual additions require authorization).
- Physical/visual configuration contract/model for the seven fields (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout`), with high-level definition direction recorded 31 December 2026 (`docs/phase-02-entry-decision-record.md`), initial defaults recorded in `docs/phase-02-initial-defaults-owner-decision.md`, Owner-accepted ranges `panel_rating_wp = 100–1,000 Wp` and `array_spacing_m = 1.0–20.0 m` recorded in `docs/phase-02-prototype-first-specification.md` (ACCEPTED BY OWNER, 31 December 2026; `docs/phase-02-specification-owner-acceptance.md`), remaining details classified under Controlled Prototype-First Gate ODR-11; **no financial registry snapshot/generator in Roblox**.
- ODR-10 limited Phase 2 3D prototype visual subset: visual generation from physical/visual configuration, visual panel layout display, camera exploration and regeneration after valid configuration changes. Existing Phase 2 contract/validation/server-authoritative state/verification/handoff deliverables remain required; full scalable Phase 3 generation/benchmark work remains in Phase 3.
- Specific physical/visual validation module boundaries, remote interfaces and naming (no financial-parameter validation in Roblox).
- Whether scalable visual farm generation runs on the server or client, evaluated in Phase 3 (section 8.2). The server remains authoritative for accepted physical/visual configuration either way. The ODR-10 Phase 2 limited prototype visual subset may use a simple implementation consistent with the Prototype-First Specification without claiming scalable performance or final Phase 3 execution-side decisions.
- Grouped visual representation technique, chunking and LOD implementation details.
- Design-level future handoff data contract in section 9 (physical data prefill candidates, calculator-owned financial parameters/defaults/user values, validation/confirmation, provenance; no transport/API implementation).
- Optional Roblox-to-web-calculator integration approach, API design/auth/validation/error handling/hosting and any web-calculator receiving/prefill UI (section 11) - deliberately not selected/not implemented/not authorised; changes to the original calculator repo require separate approval.
- Performance targets (including the proposed 30 FPS and 2-second regeneration targets) are provisional until benchmark results are obtained and the project owner approves them.

### Initial version simplicity

The initial working version should remain a lightweight **standalone** Roblox physical/visual simulator: generate a basic 3D farm representation from physical/visual configuration, display relevant physical/visual configuration information, and support basic scenario exploration where practical. Roblox must remain usable without the web calculator, calculator API or Roblox-to-calculator data transfer (normal Roblox platform connectivity is still required; offline operation is neither required nor promised); the web calculator remains independently usable without Roblox. No financial-model parameters or real financial assessment results are managed/calculated/displayed in Roblox; any mock values carry exact label `DEMO DATA — NOT FINANCIAL OUTPUT`. Optional handoff of approved physical/visual prefill candidates to the web calculator (manual copy-paste is a proposed future transport candidate), Excel exchange and direct API integration remain later future-integration milestones, not mandatory initial deliverables or prerequisites. Defining the handoff contract design in Phase 2 is design work only and does not implement transport/API/backend/auth or make integration a prerequisite. Multiplayer, persistent storage, analytics, advanced scenario management and unnecessary services/frameworks/dependencies are not required.

## 2. System context

```
+-------------------- Independent App 1: Roblox experience --------------------+
|  Roblox Client (player)                    Roblox Server                   |
|  - physical/visual UI / input editing      - authoritative physical/visual |
|  - local physical/visual validation          configuration state           |
|  - camera / exploration                    - shared validation re-check    |
|  - physical/visual config display          - generation/chunk management   |
|    + labelled demo placeholders              only if prototype/Phase 3 side|
|  - farm build if prototype/Phase 3 client-side - optional user-initiated   |
|                                              physical prefill preparation /|
|                                              future API call (server-only) |
|            |                                      |                         |
|            +-------- RemoteEvents/Functions ------+                         |
+---------------------------------------------------|-------------------------+
                                                    |
             OPTIONAL, USER-INITIATED handoff of approved
             PHYSICAL/VISUAL configuration data as prefill candidates
             (no financial-model parameters from Roblox; no auto send;
              no calculation on receipt; no transport/API implemented)
                                                    v
+-------------------- Independent App 2: Web calculator -----------------------+
|  My Solar Investment Calculator (my-solar-invt-cal, Python + Streamlit)     |
|  - exclusive owner of all 22 financial-model parameters + registry         |
|  - receives/validates physical prefill candidates (future, separate auth)  |
|  - presents mapped values for user review; handles missing financial inputs|
|    via existing calculator defaults or user entry                          |
|  - requires explicit user confirmation of financial assumptions            |
|  - only after confirmation: existing Python engine calculates all results  |
|  - displays financial results in web calculator; works standalone          |
+-----------------------------------------------------------------------------+

Calculator-owned financial registry (NOT loaded/exposed/managed by Roblox):
my-solar-invt-cal/data/defaults.toml (authoritative for 22 financial parameters)

Roblox standalone: works with no calculator/API access or Roblox-to-calculator data
transfer, while normal Roblox platform connectivity is still required (offline
Roblox operation is neither required nor promised). Web calculator standalone:
works with no Roblox data. Neither requires the other to be active.
```

## 3. Component responsibilities

| Component | Responsibilities | Must not do |
|---|---|---|
| Roblox client | Render **physical/visual configuration** UI, show approved/clearly defined physical/visual field metadata/placeholders (never 22 financial-model parameters), collect physical/visual edits, display local validation feedback, camera/exploration (ODR-10 Phase 2 limited prototype subset or Phase 3 scalable refinement), basic physical/visual scenario UI, clearly labelled mock/demo placeholder display. If Phase 2 prototype or Phase 3 scalable generation is client-side, build/update visual farm deterministically from server-approved **physical/visual** configuration using shared layout maths; final scalable execution-side decision remains Phase 3. If optional future handoff is approved, provide a user-initiated physical-prefill control only; no auto-send. | Hold secrets, call external calculator APIs directly, be authoritative for accepted config, perform financial calculations or display financial assessment results, expose/edit/calculate/manage the 22 financial-model parameters, create one instance per logical panel, treat locally generated farm as changing accepted configuration, or automatically transfer data. |
| Roblox server | Authoritative validation and accepted **physical/visual configuration** state only, rate-limit/validate physical/visual config remotes, safe error logging. For ODR-10 Phase 2 limited prototype or Phase 3 scalable server-side generation (if selected), also procedural layout generation and chunk/stream/instance management as applicable; scalable execution-side decision remains Phase 3. If optional future handoff/API is approved, prepare approved physical/visual prefill candidates and make future API calls only after explicit user action, server-side only. | Perform financial calculations, manage/store/expose/edit/validate the 22 calculator-owned financial-model parameters, trust client payloads, expose secrets, auto-send configuration, call calculator API on server startup/without user action, or assume server-side generation is final before Phase 3 evaluation. |
| Shared modules | Physical/visual contract types/helpers, approved/clearly defined physical/visual field placeholders/definitions, validation rules for physical/visual fields only (clear deterministic/testable rules; Provisional only under ODR-11 if clearly defined/testable/data-integrity safe), pure layout maths; design-level handoff data categories/types only (no transport). No financial registry snapshot or financial-parameter validation. | Hold secrets, perform privileged actions or financial calculations, import/expose/manage the 22 financial-model parameters, auto-execute transfers, or implement API/transport. |
| Web calculator (independent app, `my-solar-invt-cal`) | Standalone financial assessment using existing Python engine; **exclusive owner of all 22 financial-model parameters/registry/defaults**; if optional future integration is separately approved: receive/validate physical/visual prefill candidates, present only approved mappings for review, handle missing financial inputs via existing calculator defaults or user entry, distinguish received/default/user-modified/missing-invalid financial values, require explicit user confirmation before calculation, display all results in web calculator. | Require Roblox to be active or data to exist; auto-execute calculation on receipt; silently overwrite financial assumptions or assume physical/visual data is sufficient; be changed by simulator work without separate approval. |
| Future optional receiving/API layer (not implemented) | Only if separately authorised later: authenticate/validate optional Roblox-to-web-calculator physical-prefill requests, pass to calculator validation/prefill review/confirmation flow, return validation/status metadata (not calculation results for display in Roblox), host appropriately. | Claim to exist now, duplicate financial formulas, expose secrets to Roblox clients, accept financial-model parameters from Roblox, become prerequisite for standalone apps, or auto-run calculation on receipt. |
| Python calculator engine | Authoritative financial registry (22 parameters), sole financial calculation engine for all financial calculations/outputs, existing Excel conventions. | Be changed by simulator work without separate approval; calculations run automatically without explicit user confirmation. |

## 4. Roblox client/server separation

- **UI and state:** Client owns presentation state only (selected screen, draft **physical/visual configuration** values, local physical/visual errors, camera). Server owns accepted **physical/visual configuration** (and canonical session data if basic physical/visual scenarios are implemented); server remains authoritative for accepted physical/visual configuration regardless of where future visual generation executes. Neither client nor server owns, stores/exposes/edits/calculates the 22 financial-model parameters.
- **Generation execution side (Phase 3 decision; ODR-10 prototype subset in Phase 2):** Phase 3 will evaluate whether scalable visual farm generation should run on the server or client. Do not assume server-side generation is final. Choose simplest approach with acceptable measured performance/consistency, avoiding unnecessary networking/replication complexity. If client-side, generation uses server-approved **physical/visual configuration** and shared pure layout maths; if server-side, server manages generated instances. Neither mandatory yet. ODR-10 includes only limited prototype visual generation/display/camera/regeneration in Phase 2; remaining scalable execution-side evaluation/chunking/streaming/LOD/benchmark work stays Phase 3.
- **Remotes:** Keep a small documented set for **physical/visual configuration** validation/state only (e.g. submit physical/visual config for validation, request current physical/visual state, scenario apply if included). No financial-model parameter remotes/state/validation exist in Roblox. Exact names/shape proposed and only after approval; every payload validated server-side (type, range, size, rate limit). Avoid extra remotes if generation runs client-side.
- **Shared validation:** Pure validation in shared module covers only owner-approved **physical/visual configuration** rules; client feedback and server acceptance share rules; server remains authoritative. No financial-model parameter/registry validation in Roblox.
- **Single-player vs multiplayer:** Small/private session assumed; no multiplayer collaboration/persistence designed. If multiplayer later required, per-player configuration ownership/data isolation needs new decision.
- **Standalone operation:** Roblox core features run without calculator/API access or Roblox-to-calculator data transfer; Roblox still requires normal Roblox platform connectivity and offline operation is neither required nor promised. Web calculator runs without Roblox data. Optional integration failure/unavailability must not break either standalone app.
- **User-initiated handoff only:** if optional future integration is separately approved, no configuration data is sent automatically/background; user explicitly chooses to send approved **physical/visual configuration data as prefill candidates** (never financial-model parameters); calculator validates/presents mapped values/handles missing financial inputs via defaults or user entry/requires explicit user confirmation before calculation (see section 11). No transport/API/calculator-side implementation is authorised now.
- **No secrets:** Clients never receive secrets; any future API token stays server-side in secure configuration. `HttpService` only in server scripts if future integration separately authorised.

## 5. Proposed Luau project organisation and Rojo integration

Phase 1 foundation files have been created from this proposal (`default.project.json` and `src/`); static `rojo build` succeeded, and owner-observed Studio runtime verification was recorded on 30 December 2026 (see `docs/phase-01-verification-record.md` and accepted with explicit deferred items in `docs/phase-01-owner-acceptance.md`); performance/multi-device/full calculator-independence checks remain NOT VERIFIED/deferred. This section remains the architecture baseline.

### Proposed directory layout

```
my-solar-roblox-simulator/
├── default.project.json            # existing Rojo project (Phase 1)
├── AGENTS.md
├── PROJECT-ROADMAP.md
├── README.md
├── docs/
│   ├── MY-SOLAR-SIMULATOR-SRS.md
│   ├── MY-SOLAR-SIMULATOR-ARCHITECTURE.md
│   ├── MY-SOLAR-SIMULATOR-... (other docs)
│   └── scope-impact-report-roblox-calculator-separation.md
├── tools/                          # only approved physical/config tooling if needed (none now)
└── src/
    ├── shared/                     # -> ReplicatedStorage.Shared
    │   ├── Contract.luau           # existing shared constants/placeholders
    │   ├── PhysicalConfig.luau     # proposed physical/visual config contract/types (Phase 2; not implemented)
    │   └── Validation.luau         # proposed physical/visual validation only (Phase 2; not implemented)
    ├── server/                     # -> ServerScriptService.Server
    │   ├── init.server.luau        # existing server bootstrap
    │   ├── ConfigService.luau      # existing; Phase 2 to hold physical/visual state only
    │   ├── FarmGenerator.luau      # proposed ODR-10 Phase 2 prototype / Phase 3 scalable generation if server-side selected (not implemented)
    │   └── HandoffService.luau     # future optional physical-prefill handoff only if approved (not implemented)
    └── client/                     # -> StarterPlayer.StarterPlayerScripts.Client
        ├── init.client.luau        # existing client bootstrap
        ├── App.luau
        ├── ui/                     # existing screen/component modules
        ├── FarmBuilder.luau        # proposed ODR-10 Phase 2 prototype / Phase 3 scalable generation if client-side selected (not implemented)
        └── CameraController.luau
```

**Removed from the former proposed simulator layout:** `RegistrySnapshot.luau` (22-parameter financial registry snapshot) and any financial parameter editor/default/validation modules are **not** part of Roblox. The calculator repository owns its registry; Roblox does not import or mirror it.

File suffix conventions (proposed; verify against Rojo 7.8.1 docs when implementing): `.luau` → ModuleScript, `.server.luau` → Script, `.client.luau` → LocalScript. Folder-init conventions such as `init.luau` must be verified against the installed Rojo version before use.

### Proposed `default.project.json`

```json
{
  "name": "MySolarRobloxSimulator",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": {
      "Shared": { "$path": "src/shared" }
    },
    "ServerScriptService": {
      "Server": { "$path": "src/server" }
    },
    "StarterPlayer": {
      "StarterPlayerScripts": {
        "Client": { "$path": "src/client" }
      }
    }
  }
}
```

Mapping purpose:
- `ReplicatedStorage.Shared` ← `src/shared`: shared modules replicated to both sides (physical/visual contract, physical/visual validation, pure layout maths; no financial registry snapshot/financial parameters).
- `ServerScriptService.Server` ← `src/server`: server-only bootstrap and authoritative services (generation code for ODR-10 Phase 2 prototype subset or Phase 3 scalable generation only when approved/selected).
- `StarterPlayer.StarterPlayerScripts.Client` ← `src/client`: client bootstrap, UI and camera code.

Notes and caveats:
- Rojo requires the mapped paths to exist; Phase 1 foundation directories have been created and validated by static `rojo build`, and owner-observed Studio sync/Play Test verification was recorded on 30 December 2026 and accepted with explicit deferred items (see `docs/phase-01-verification-record.md` and `docs/phase-01-owner-acceptance.md`); remaining checks remain NOT VERIFIED/deferred.
- `StarterGui` is intentionally not mapped initially. **Owner-approved UI construction decision:** the primary UI approach is **Luau code-built UI** managed through Rojo, with modular maintainable components and presentation/interaction logic separated appropriately; UI stays separate from solar configuration and farm generation logic. Hybrid UI (Studio-created/customised components) is an optional future approach only if specific visual design requirements justify it and is not required for Phase 1. Actual visual/runtime verification still requires Roblox Studio.
- No `Workspace` mapping is proposed; generated farm instances are created at runtime on the side selected for the ODR-10 Phase 2 prototype subset or Phase 3 scalable generation; final scalable execution-side selection remains Phase 3, and generated instances must not be committed as place binaries.
- Owner-observed Studio verification recorded 30 December 2026 (Rojo 7.8.1 connection, initial sync accepted, hierarchy and Play Test observed) and Phase 1 accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`); remaining performance/multi-device/full calculator-independence checks remain NOT VERIFIED/deferred. Agent environment did not test Roblox Studio.

## 6. UI architecture (proposed)

- Simple screen-based shell: Configuration, Visualisation, Results, Scenarios.
- Each screen is a module/component; a small app state module tracks active screen, draft values, validation errors, loading/generation state and scenario list.
- Configuration UI renders **only approved/clearly defined physical/visual field metadata/values** (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout`); high-level definition direction and initial defaults are recorded 31 December 2026 (`docs/phase-02-initial-defaults-owner-decision.md`), Owner-accepted `panel_rating_wp`/`array_spacing_m` ranges are recorded in `docs/phase-02-prototype-first-specification.md`, while remaining details are classified `Provisional`/`Deferred`/`Requires testing` under ODR-11 (closed `farm_layout` list: `rectangular`, `land_fitted`, `custom`). Physical/visual configuration editing and validation require critical contract/related validation/integrity/data-safety rules clear, explicit, deterministic and testable per ODR-11 plus the implementation authorisation recorded in `docs/phase-02-implementation-owner-authorisation.md` (31 December 2026, full Phase 2 scope); `Provisional` validation rules may be used if clearly defined, testable and data-integrity safe; critical ambiguous rules are not assumed. Placeholder-only UI is excluded from Phase 2 by default; any separately approved placeholder-only UI does not constitute completed physical/visual configuration functionality. **No financial-model parameters/registry metadata/editor UI is displayed in Roblox.** Input constraints are presentation hints; shared physical/visual validation is authoritative.
- Every mock/demo component in Roblox always renders the exact label `DEMO DATA — NOT FINANCIAL OUTPUT` with `demo` status. Roblox never marks results as calculated, always labels simple physical/visual values (e.g. optional future `derived_visual_capacity_mwp`) as visual/derived, and never displays financial assessment results. Real financial results are calculated and displayed only in the web calculator after user confirmation.
- If optional future handoff is approved, any "continue to financial assessment" action must be clearly user-initiated; no automatic send; when unavailable/unimplemented it is disabled or clearly labelled. Do not use mock/visual values as financial assumptions; only approved physical/visual prefill candidates may be sent; calculator owns financial parameters/defaults/review/confirmation.
- States: empty, loading, invalid, generated, error/unavailable must be explicit; no silent fallbacks.
- Keep styling consistent and minimal; no UI framework dependency without approval. Roblox UI API details (layout, scaling, input modes) must be checked against current official Roblox documentation during implementation.

## 7. Physical/visual configuration management and future handoff design (proposed)

**No financial registry snapshot in Roblox:** The former Phase 2 proposal to generate/import a snapshot of the calculator's 22-parameter financial registry into `src/shared/` is **superseded by the 30 December 2026 scope amendment**. The calculator (`my-solar-invt-cal/data/defaults.toml`, schema 0.2, 22 parameters) exclusively owns those parameters/registry; Roblox MUST NOT load, expose, edit, calculate or manage them, and no financial registry snapshot/generator/editor belongs in this repository. The calculator repository remains unchanged/read-only.

### 7.1 Physical/visual configuration contract (Phase 2 focus)

```
Physical/visual fields (simulator-owned; high-level direction and initial defaults recorded, remaining details Provisional/Deferred/Requires testing under ODR-11)
  panel_count, panel_rating_wp, land_area_ha, array_spacing_m,
  panel_azimuth_deg, panel_tilt_deg, farm_layout
        │ approved or clearly defined deterministic/testable prototype rules (Provisional ≠ Approved; critical rules must be clear)
        ▼
Shared/PhysicalConfig.luau (proposed contract/types/internal technical placeholders only)
Shared/Validation.luau (proposed physical/visual validation only)
        │
        ├── client: physical/visual UI metadata/values/local checks
        └── server: authoritative physical/visual configuration state
```

- **Phase 2 entry gate (partially satisfied; Controlled Prototype-First Gate ODR-11):** Roblox manages only the seven physical/visual fields; the 31 December 2026 entry decisions approve in principle the field set and replace `panel_orientation` with independent `panel_azimuth_deg` and `panel_tilt_deg` fields. Initial defaults (recorded in `docs/phase-02-initial-defaults-owner-decision.md`) are `panel_count = 500000`, `panel_rating_wp = 550`, `land_area_ha = 400` (400 ha = 4,000,000 m² = 4 km²), `array_spacing_m = 5.0` (row pitch: horizontal distance between equivalent reference points on two adjacent panel rows, not clear physical gap), `panel_azimuth_deg = 180`, `panel_tilt_deg = 15` and `farm_layout = rectangular` (standard rectangular land area with system-generated length and width). The `farm_layout` option list is approved as a closed list: `rectangular` (standard rectangular layout), `land_fitted` (automatic panel layout within land boundary), `custom` (user determines number and position of layout blocks). `docs/phase-02-prototype-first-specification.md` (ACCEPTED BY OWNER, 31 December 2026; `docs/phase-02-specification-owner-acceptance.md`) records Owner-accepted ranges `panel_rating_wp = 100–1,000 Wp` and `array_spacing_m = 1.0–20.0 m` and classifies remaining items using only `Approved`, `Provisional`, `Deferred` or `Requires testing`; provisional recommendations are not approved specifications. ODR-11 requires configuration contract, related validation rules, logical panel count integrity and data safety rules to be clear, explicit, deterministic and testable before related implementation begins; non-critical visual details may remain `Provisional` if clearly defined, testable and data-integrity safe; critical ambiguous rules must not be implemented on assumptions. Logical panel count integrity is mandatory: successful layouts represent all logical panels; `panel_count` is never silently reduced; invalid/insufficient capacity rejects with clear error and retains last valid scene; no partial layout shown as complete. Prototype behaviour rules (`rectangular` reject overflow; `land_fitted` leftover empty only after all panels placed else reject; `rectangular`/`land_fitted` permitted identical slot coordinates on rectangular land under Owner-confirmed `Provisional` equivalence; `custom` positive integer `B`, submitted block-list index order, ascending remainder allocation, current-session active in-memory configuration preserving block order on regeneration (`Provisional`), changing `B` creating a new submitted list/allocation without retaining prior indices, `B > panel_count` permitted with valid zero-assigned empty blocks, reject invalid block positions or insufficient per-block or total block capacity; UI close/reopen/reload/cross-session persistence/DataStore `Deferred`/outside Phase 2 scope) are `Provisional` where not Owner-decided. These are simplified visual simulator defaults, not engineering specifications or validated real-world design parameters. Remaining valid ranges, limits, precision rules, angle conventions, validation rules and constraints remain pending/provisional/deferred/requires-testing before physical validation, optional derived visual capacity or actual configuration editing can be implemented and accepted. Placeholder-only UI is excluded from Phase 2 by default; any separate approval does not constitute completed physical configuration functionality. Do not invent definitions. ODR-10 includes only the limited Phase 2 prototype visual subset; existing contract/validation/server-state/verification/handoff deliverables are retained and full Phase 3 scalable generation/benchmark work remains Phase 3.
- **Technical placeholders are not UI approval:** internal code/contract placeholders in `Shared/PhysicalConfig.luau` (types, structure or placeholder rules) are for design/data-model scaffolding only and do not mean a TBD placeholder UI is displayed automatically; placeholder-only UI is excluded from Phase 2 by default and any exception requires separate Owner approval as above.
- `Shared/PhysicalConfig.luau`/contract is versioned and simulator-only; no financial-model parameters, financial-model ranges/defaults or cross-field financial rules copied into Roblox. `Shared/Validation.luau` validates only approved or clearly defined deterministic/testable physical/visual rules (Provisional rules allowed only if clearly defined, testable and data-integrity safe); server authoritative for accepted physical/visual configuration; `ConfigService` handles physical/visual state only.
- Optional derived visual value (conditional on sufficiently clear definitions): `derived_visual_capacity_mwp = panel_count × panel_rating_wp / 1,000,000` may optionally be calculated/displayed only after `panel_count`/`panel_rating_wp` definitions are sufficiently clear (Owner-approved or clearly defined testable prototype rules under ODR-11), clearly labelled as a derived visual estimate—not a financial assessment result and distinct from calculator-owned `capacity_mwp`. It is optional unless the Project Owner explicitly approves it as mandatory and is **not** a mandatory prototype acceptance criterion. Automatic mapping `derived_visual_capacity_mwp` to calculator `capacity_mwp` is excluded from Phase 2 and requires separate Owner approval; if ever approved and offered as a prefill candidate/compared by calculator, discrepancy/validation warning when values differ; never silently overwrite calculator `capacity_mwp`/financial assumptions.

### 7.2 Future handoff contract design (design only; no API/transport/backend/auth/calculator implementation)

The future optional handoff data contract design MUST distinguish:

| Data category | Origin/ownership | Handoff design rule |
|---|---|---|
| Roblox-originated physical/visual configuration data | Roblox Simulator (seven fields; detailed specs pending; only approved data; excludes `panel_orientation` in favour of independent `panel_azimuth_deg` and `panel_tilt_deg`) | May be offered only as prefill candidates after explicit user action; never financial-model parameters. |
| Derived values (only if optional value is approved) | Roblox Simulator, e.g. `derived_visual_capacity_mwp` | Optional, clearly labelled derived; never authoritative financial result; mapping to calculator `capacity_mwp` is excluded from Phase 2 and requires separate Owner approval; calculator validates/warns discrepancy; never silently overwrites `capacity_mwp`. |
| Financial-model parameters (22) | Web Calculator exclusively (registry `data/defaults.toml`) | Owned/managed/calculated/displayed only by calculator; Roblox MUST NOT expose/edit/calculate/manage or supply them as financial assumptions. |
| Calculator defaults and user-entered values | Web Calculator | Used for missing financial inputs and user review/modification; presented for explicit user confirmation before calculation. |
| Validation and user confirmation requirements | Calculator-side (future implementation) | Calculator validates incoming physical data, presents mapped values for review, requires explicit user review/confirmation; receiving data never auto-executes calculation. |
| Contract version and data provenance | Design metadata | Include contract version, source/physical-config provenance; design only, no actual transport/API. |

- Handoff contract/design is **design-level only** in Phase 2 (`FR-024`/`FR-044`); it does not implement API endpoints, HTTP/JSON transport, authentication, backend, calculator-side receiving/prefill/confirmation code or any actual data transfer. Future integration requires separate authorisation.
- No financial assessment results are returned to Roblox; results displayed only in web calculator after explicit user confirmation; Python engine sole financial authority.

## 8. Procedural solar farm generation and large-scale visualisation

### 8.1 Three distinct quantities

| Quantity | Meaning | Example (illustrative only, not measured) |
|---|---|---|
| Logical panel count `N` | Configured panel count used for scale/derivation | 1,000,000 logical panels |
| Visual panel representations `V` | Grouped 3D units that visually stand in for many panels | e.g. array blocks/segments, far fewer than `N` |
| Roblox instances `I` and rendering complexity | Actual Parts/Models/MeshParts etc. in the DataModel | Must be measured; not proportional to `N` |

Example derivation: 1,000,000 panels × 550 Wp = 550 MWp optional `derived_visual_capacity_mwp` (illustrative formula only; distinct from calculator-owned `capacity_mwp`). This does NOT mean 1,000,000 Roblox instances. Do not claim million-panel individual rendering is efficient; whether a given visual representation performs acceptably must be measured in Roblox Studio on target devices.

### 8.2 Proposed generation approach

- **Pure layout maths** (`LayoutMath`): convert visual config into logical array geometry in abstract coordinates (rows/blocks/chunks, spacing, land area, orientation, layout pattern). Deterministic for identical inputs; testable without Roblox.
- **Grouped representation:** represent logical panels as grouped array blocks/rows/tables with coarse geometry rather than individual panel parts. The mapping from logical panels to visual representations is an explicit documented rule (e.g., panels per visual block) to be tuned by benchmarking; it may cap detail at low tiers.
- **Spatial chunking:** divide the farm into spatial chunks, parent only needed chunks under `Workspace/SolarFarm/<chunk>`. Keep representation counts bounded.
- **Streaming and LOD:** evaluate Roblox `Workspace.StreamingEnabled` and Roblox LOD/streaming behaviour in Studio; consider distance-based detail tiers (full grouped geometry near camera, simplified coarse representation or hidden far chunks) implemented with verified APIs/patterns. Verify current Roblox documentation before relying on any specific API or property name.
- **Prototype subset versus Phase 3 scalability (ODR-10):** Phase 2 includes only the limited 3D visual prototype subset (visual generation from physical configuration, visual panel layout display, camera exploration, regeneration after valid changes). Phase 2 prototype uses the deterministic `Provisional` geometry/capacity model in `docs/phase-02-prototype-first-specification.md` §6.0 (2:1 land dimensions; normative exact rational/integer squared boundary inequalities `C_max = max{C∈Z>=0:(C×p_w)^2 <= 2A}`, `R_max = max{R∈Z>=0:(R×s)^2 <= A/2}` from decimal inputs with no approximate sqrt/floating division deciding acceptance; any alternative arithmetic method conforming only if mathematically proven to return exactly the same `C_max`/`R_max` as the normative exact inequalities for every valid input (smaller conservative capacity non-conforming; approximate methods must refine/verify to exact maximum; no conservative undercount or implementation-specific reduction); no positive overcounting epsilon; logical column pitch `p_w = 1.0 m` not physical panel width; logical row pitch `s = array_spacing_m`; row-major panel-index-to-slot mapping; authoritative integer `cols_max`/`rows_max`/`cols_i`/`rows_i`; single-global-grid-aligned custom blocks with disjoint cell ranges/touching boundaries allowed; authoritative `capacity_i = cols_i × rows_i`; rejection rules; permitted identical `rectangular`/`land_fitted` coordinates on rectangular land with distinct semantic purposes; positive integer `B` in submitted-list order with zero-assigned valid empty blocks permitted; current-session active-configuration regeneration preserves block order, changing `B` starts new submitted order/allocation, UI close/reopen/reload/cross-session persistence/DataStore `Deferred`/outside Phase 2 scope); geometry rules remain `Provisional`, visual Roblox object size/scale/grouping ratio cannot change logical capacity or `panel_count`, while logical panel count integrity is mandatory. Phase 2 prototype must preserve exact logical panel count with grouped representations, not one object per logical panel; 1:1000 grouping is illustrative only, not pass/fail; actual representation counts and performance are `Requires testing`. Full scalable generation execution-side evaluation, chunking/streaming/LOD, instance budgets and reproducible benchmarks remain Phase 3.
- **Generation execution side (Phase 3 evaluation):** Phase 3 must evaluate whether scalable visual farm generation should run on the server or client. The server remains authoritative for accepted configuration in either case. Choose the simplest approach that provides acceptable measured performance and visual consistency, avoiding unnecessary networking or replication complexity. If client-side: each client deterministically builds its own visual farm from shared layout maths and the server-approved configuration, with no replication of generated instances. If server-side: the server generates in bounded chunks/batches and manages/replicates instances. Neither approach is assumed final here. In either case, generate in bounded batches to avoid long freezes; on failure retain the last valid scene and surface an error. Phase 2 prototype may use a simple implementation consistent with the Prototype-First Specification without claiming scalable performance.
- **Budgets and benchmarks:** agree instance budgets per tier and stress case in Phase 3. Each benchmark observation must distinguish and record logical panel count, number of visual panel representations, actual Roblox instance count and observed frame time with device/Studio context. The 30 FPS and 2-second regeneration targets are provisional only until benchmark results are obtained and the project owner approves them. If configuration demands exceed approved budgets, show warning and/or degrade detail; never pretend all logical panels are individually rendered.
- **Camera:** client-side camera/exploration controls over the generated farm; reset/focus actions as approved.
- **Verification:** benchmark small, default (30 MWp example) and stress scenarios, recording `N`, `V`, `I`, device/Studio context and observed frame time. No performance numbers are verified yet.

## 9. Future handoff data contract design (proposed; design only; no transport/API/backend implemented)

**Scope amendment 30 December 2026:** The former draft handoff envelope containing `values` such as `capacity_mwp`, `ppa_term_years`, `debt_tenor_years` from Roblox is **superseded**. Roblox owns only physical/visual configuration and may send only approved physical/visual configuration data (and separately approved derived values) as prefill candidates. All 22 financial-model parameters belong exclusively to the Web Calculator; Roblox must not expose, edit, calculate, manage or supply them as financial assumptions. This is a **design-level** data contract only—no API endpoint, HTTP/JSON transport, authentication, backend or calculator-side implementation exists or is authorised in Phase 2.

### 9.1 Future handoff contract data categories (design-level)

| Category | Owner / source | Design requirement |
|---|---|---|
| Physical/visual configuration data originating from Roblox | Roblox Simulator (seven fields; detailed specs pending; only approved fields) | Outbound prefill candidates only; no financial-model parameters; no automatic/background send; only after explicit user action. |
| Derived values (only if optional value is separately approved) | Roblox Simulator (e.g. `derived_visual_capacity_mwp`) | Labelled derived visual value distinct from calculator `capacity_mwp`; never a financial assessment result; mapping to calculator `capacity_mwp` is excluded from Phase 2 and requires separate Owner approval; calculator validates/warns on discrepancy; never silently overwrites calculator `capacity_mwp`. |
| Financial-model parameters (all 22) | Web Calculator exclusively (`my-solar-invt-cal/data/defaults.toml` registry) | Owned/edited/calculated/displayed only by calculator; Roblox MUST NOT expose/edit/calculate/manage; not accepted as Roblox-supplied assumptions. |
| Calculator defaults and user-entered/modified values | Web Calculator | Fill missing financial inputs (defaults or user entry); user modifies/reviews financial assumptions in calculator; provenance shown to user. |
| Validation and user confirmation requirements | Web Calculator (future implementation) | Calculator validates received physical data, presents mapped values for user review, requires explicit user confirmation of financial assumptions; receiving data NEVER auto-executes calculation. |
| Contract version and data provenance | Shared design metadata | Versioned contract/design + source physical-config provenance; mismatches detected not guessed; no financial registry snapshot in Roblox. |

### 9.2 Illustrative physical-prefill envelope (design-level only; not implemented; values/TBD fields not invented)

```json
{
  "contract_version": "0.1-draft",
  "handoff_purpose": "physical_configuration_prefill_candidates_for_calculator_review_only",
  "source_application": "my-solar-roblox-simulator",
  "source_physical_contract_version": "TBD",
  "physical_configuration": {
    "panel_count": null,
    "panel_rating_wp": null,
    "land_area_ha": null,
    "array_spacing_m": null,
    "panel_azimuth_deg": null,
    "panel_tilt_deg": null,
    "farm_layout": null
  },
  "derived_values": {
    "derived_visual_capacity_mwp": null
  },
  "calculator_owned_state_reference": {
    "financial_parameters_owner": "my-solar-invt-cal (not supplied or managed by Roblox)",
    "missing_financial_inputs": "calculator defaults or user entry",
    "requires_user_review": true,
    "requires_explicit_confirmation_before_calculation": true
  },
  "provenance": {
    "generated_at": "TBD",
    "physical_config_source": "Roblox Simulator",
    "notes": "Design draft only; field types/units/ranges/precision/conventions/permitted values remain TBD; Owner-approved initial defaults recorded separately"
  }
}
```

The `null`/`TBD` entries show structure only; they do not define types, units, ranges or values beyond the Owner-approved initial defaults recorded separately in `docs/phase-02-initial-defaults-owner-decision.md`. Financial-model parameters are deliberately absent from the Roblox-outbound envelope; the calculator owns its defaults/user-entered financial inputs. A future acknowledgement/prefill-preview design may return only validation status/mapped prefill candidate metadata and `calculation_executed: false` plus `requires_user_confirmation: true`; it must not return calculated financial results to Roblox or auto-execute the Python engine.

**Rules:**
- Roblox-originated contract data is physical/visual configuration prefill candidates only; it does not carry financial-model parameter values/assumptions. Any derived value is optional/approved and clearly labelled derived; never authoritative financial output.
- **Receiving data MUST NOT execute calculation.** Calculator receives/validates physical data, presents only approved mapped values as prefill candidates for review, handles missing financial inputs via its existing defaults or user entry, requires explicit user confirmation of financial assumptions, and only then executes the Python engine in the web calculator.
- **Value provenance:** calculator distinguishes physical prefill candidates received from Roblox, calculator defaults (including missing financial inputs), user-entered/modified values and missing/invalid values; never silently overwrites financial assumptions or `capacity_mwp`.
- **Validation:** incoming physical data must pass contract/structure/version/type/range/permitted-value validation using approved or clearly defined deterministic/testable rules (Provisional prototype rules allowed only under ODR-11 if clearly defined, testable and data-integrity safe); invalid data rejected/flagged with clear field-level errors and no silent partial application.
- **Capacity consistency:** if panel count/rating available and an optional approved `derived_visual_capacity_mwp` is compared/offered for calculator `capacity_mwp`, calculator warns on discrepancy; mapping to `capacity_mwp` is excluded from Phase 2 and requires separate Owner approval; never silently overwrite `capacity_mwp`; panel count/rating not currently in calculator and not assumed.
- **Versioning/provenance:** contract version and physical-config contract version/provenance recorded; mismatches detected, not guessed. No financial registry schema version is managed by Roblox.
- **Transports (future integration only):** manual copy-paste/Excel/API adapters would convert to this same design contract; no transport/API/backend/auth/calculator-side code implemented or authorised now.

### 9.3 Optional future handoff methods comparison (future integration only; not authorised in Phase 2)

| Method | Advantages | Limitations | Implementation considerations |
|---|---|---|---|
| Manual copy-paste (future integration candidate) | No backend/API required; user-initiated/transparent; simplest future physical-prefill candidate. | Requires web-calculator receiving/prefill/review UI (separate approved work); manual errors; text-only physical payload. | Roblox provides physical/visual prefill candidate text on user action; calculator validates, presents approved mapped values for review, handles missing financial inputs via defaults/user entry, requires explicit confirmation; no auto-send/auto-calc. |
| Excel download/upload (future integration) | Familiar analysts' workflow; bulk editing; can align with existing calculator Excel conventions. | Roblox cannot natively read/write `.xlsx`; requires trusted processor/external converter/calculator-side feature; physical/visual data only; file security/version/size handling. | Use same handoff design; process workbook outside Roblox; reject formulas/macros/wrong version/changed units/out-of-range/oversized; never evaluate formulas; review/confirm before calculation; no financial parameter management in Roblox. |
| Direct API (future integration, optional) | Convenient user-initiated physical handoff; version/provenance metadata portable; Python engine remains authoritative in calculator. | No endpoint/backend exists; API design/auth/transport/validation/error handling/hosting require future separate authorisation; cost/ops/latency; cross-language contract versioning. | Intended long-term optional Roblox-to-web-calculator API; shared physical-prefill design; server-only `HttpService`; no secrets in clients; bounded timeouts/retries; clear unavailable states; calculator validates/presents mapped values/handles missing financial inputs default/user entry/requires confirmation; never auto-calculates on receipt; never prerequisite for standalone use. |

## 10. Accelerated visual timeline boundary

- A future optional illustrative accelerated visual timeline (fixed illustrative horizon, not a financial-model parameter) is a visual animation only. It is an incremental enhancement, not required for the initial working prototype.
- It is NOT an hourly solar irradiation, weather or physical energy-generation simulation, and must not imply that financial results/parameters are being simulated or managed frame-by-frame in Luau.
- Roblox must not display financial assessment results or manage financial-model parameters from this animation; any numeric values are simple physical/visual configuration values or clearly labelled mock (`DEMO DATA — NOT FINANCIAL OUTPUT`). Real financial results are displayed in the web calculator after optional future handoff and explicit user confirmation.
- If implemented, UI must carry a clear permanent label such as "Illustrative visual timeline — not an energy or financial simulation."

## 11. Optional Roblox-to-web-calculator handoff and future API (not implemented)

- **Independence first:** both applications remain independently usable within their respective platform requirements. Roblox works without the web calculator, calculator API or Roblox-to-calculator data transfer; Roblox still requires normal Roblox platform connectivity and offline Roblox operation is neither required nor promised. The web calculator works without Roblox or Roblox-originated data. Integration is optional, user-initiated and a later development milestone, not a prerequisite for standalone use or the initial working prototype.
- **No existing integration:** no API endpoint, backend, API contract or web-calculator receiving/prefill feature exists today. Do not assume the calculator is hosted as an API; its current public interface is the Streamlit app and Python package/Excel functionality. API design, authentication, validation, error handling and hosting remain future technical work.
- **Confirmed optional handoff flow (future integration; design only in Phase 2) when a user chooses to continue from Roblox to financial assessment:**
  1. The user completes the physical/visual solar farm configuration in Roblox.
  2. Roblox makes approved physical/visual configuration data available as prefill candidates only (no financial-model parameters; no automatic transmission).
  3. The user explicitly chooses to send/continue the data to the web calculator.
  4. The web calculator receives and validates the physical/visual prefill candidates (structure, contract version, types, ranges, permitted values). Receiving data MUST NOT execute calculation.
  5. Only where an explicitly documented and owner-approved mapping exists, the calculator presents mapped values as prefill candidates for review; missing financial inputs use calculator's existing defaults or user entry; `capacity_mwp` and financial assumptions are never silently overwritten.
  6. The web calculator presents resulting inputs for user review, distinguishing physical prefill candidates, calculator defaults, user-entered/modified values and missing/invalid financial inputs.
  7. The user explicitly reviews/modifies and confirms the financial assumptions.
  8. Only after explicit confirmation may the user execute the financial calculation.
  9. Existing Python calculation engine produces all financial results/outputs.
  10. Results are displayed in the web calculator. Roblox does not expose/edit/calculate/manage financial-model parameters or display financial assessment results.
- **Value provenance:** calculator distinguishes physical prefill candidates received from Roblox, calculator defaults (including missing financial inputs), user-entered/modified values and missing/invalid values; invalid incoming data rejected/flagged with clear errors and no partial/silent application; physical/visual config not assumed sufficient for financial assessment.
- **Capacity consistency:** `capacity_mwp` is calculator-owned installed DC capacity and remains unchanged. If Roblox physical configuration provides panel count/rating and optional approved `derived_visual_capacity_mwp = panel_count × panel_rating_wp / 1,000,000` is compared with or offered as prefill candidate for `capacity_mwp`, calculator shows discrepancy/validation warning when values differ; any mapping of `derived_visual_capacity_mwp` to `capacity_mwp` is optional and requires separate Owner approval; never silently overwrite `capacity_mwp`; panel count/rating do not currently exist in calculator; mapping explicit/documented/owner-approved.
- **Transports (future integration only; not authorised now):**
  - Manual copy-paste physical prefill candidate: future integration candidate; calculator validates/presents mapped values/reviews/confirms; missing financial inputs via calculator defaults/user entry.
  - Excel exchange: future integration; workbook processed outside Roblox; physical/visual data only; validate/prefill/review/confirm; no formula evaluation; not required now.
  - Optional Roblox-to-web-calculator API: intended long-term direction; future separate authorisation required; Roblox server calls only server-side via `HttpService` over HTTPS with server-side credentials if ever implemented; calculator-side endpoint/receiving logic validates, presents approved mapped values, requires user confirmation, handles missing financial inputs defaults/user entry, returns status/validation metadata (not financial results for display in Roblox). Hosting/auth/transport/rate limiting/timeouts open future decisions; no endpoint claimed now.
- **Security:** no credentials in Roblox clients/shared code; secrets only server/calculator-side configuration; HTTPS/input size limits/minimal scopes/log without secrets/no user-supplied URLs if future API authorised. Roblox `HttpService` limits/rules verified against current official docs before use.
- **Standalone preservation:** optional integration failure/unavailability must show clear states and leave Roblox fully usable within normal Roblox platform connectivity requirements; calculator remains usable standalone without any Roblox data and exclusively owns its 22 financial-model parameters. Simulator runtime/ordinary simulator development workflow do not modify original calculator repository; any receiving/prefill/confirmation UI/optional API endpoint there requires separately approved, explicitly scoped work. Never duplicate financial formulas/parameters in Luau or any backend.

## 12. Security considerations

- Trust boundary: every client payload is untrusted; server validates type/range/size physical/visual rules and rate-limits remote calls; no financial-model parameters accepted/managed by Roblox.
- Standalone safety: optional future handoff/API unavailability must not break Roblox core use; no automatic/background transfer of physical data to calculator.
- User confirmation: receiving/prefilling physical data in web calculator must never auto-execute calculation; explicit confirmation of financial assumptions required; missing financial inputs via calculator defaults/user entry; never silently overwrite financial assumptions; distinguish physical prefill candidates/defaults/user-modified/missing-invalid financial values.
- Secrets: never in repo, client, shared modules or logs; server/calculator-side secret storage only.
- Network (only if future optional API separately authorised/implemented): `HttpService` server-side only; HTTPS; validate requests/responses; bounded timeouts/retries; no user-supplied URLs; rate limiting; no transport/API implemented now.
- File/workbook upload (future): processed outside Roblox by trusted processor/calculator-side feature with size/type checks, formula/macro rejection, no formula evaluation; not parsed in Roblox; no financial-model parameter management in Roblox.
- Privacy: no personal data, telemetry or persistence (e.g. DataStore) without approval.
- Dependencies/tools: no unapproved third-party packages; follow current official Roblox/calculator security documentation.
- If multiplayer or persistent data is later added, revisit access control and data ownership.

## 13. Testing strategy (proposed)

| Layer | What | How (when implementation starts) |
|---|---|---|
| Pure shared logic | Physical/visual configuration contract parsing and internal technical placeholder rules (design/data-model scaffolding only; does not imply automatic TBD UI display—any placeholder-only UI requires separate Owner approval), physical/visual validation rules incl. approved types/ranges/permitted values, optional derived visual-capacity maths (`derived_visual_capacity_mwp`, conditional on field definitions), layout maths determinism; **no financial-registry/financial-parameter validation in Roblox** | Automated unit tests or assert-based self-checks; Luau test framework selection is an owner decision and not installed/verified yet. |
| Server modules | Physical/visual config state, remote validation for physical/visual state, generation planning (non-rendering parts); no financial parameter state | Isolated module checks where possible + Studio server play tests. |
| Standalone operation | Roblox core physical/visual features without calculator/API access or Roblox-to-calculator data transfer (normal Roblox platform connectivity still required; offline not required/promised); web calculator unaffected without Roblox and retains 22-param financial model | Manual Studio checklist + calculator workflow checks; confirm no dependency on other app; confirm 22 financial params absent from Roblox. |
| Optional future integration (if separately authorised) | Physical/visual prefill-candidate validation, calculator defaults/user entry for missing financial inputs, user review/explicit confirmation, no automatic calculation on receipt, calculator results display, failure/timeout states (API only if implemented), future Excel rules | Calculator-side tests in its own approved work + Roblox sender tests; verify receiving data never runs engine; verify review/confirmation required; verify physical data only/no financial params from Roblox; API auth/error tests if API exists. |
| Roblox Studio manual/E2E | Rojo sync, UI navigation, physical/visual validation messages, generation/regeneration, camera, labels, streaming/LOD, count diagnostics, standalone/no-auto-send behaviour | Documented checklist in `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`, run by human on Studio; results recorded with environment. |
| Performance | Default and stress scenarios | Reproducible benchmark report distinguishing logical panel count, visual representation count, actual Roblox instance count and observed frame time on a named environment. Targets remain provisional until measured and owner-approved. |
| Security | Secret scan, remote validation/rate-limit review, optional future API/calculator-side auth review if implemented, no financial params in Roblox | Checklist/review before release. |

Requirement traceability: tests/checks should reference SRS IDs (`FR-###`, `NFR-###`). No automated tests exist yet; Roblox Studio is not verified in the agent environment, while owner-observed Studio verification is recorded (`docs/phase-01-verification-record.md`) and Phase 1 is accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`).

## 14. Key risks and open questions

- Roblox Studio not available in the agent environment; owner-observed Studio sync/runtime verification is recorded for 30 December 2026 and accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`); deferred/quality checks remain NOT VERIFIED.
- Actual rendering limits and LOD behaviour for grouped representations are unmeasured; budgets must be established in Phase 3, and 30 FPS / 2-second targets remain provisional until benchmarked and owner-approved. Phase 2 ODR-10 prototype visual subset does not constitute Phase 3 benchmark completion.
- Server-side vs client-side scalable generation remains an open Phase 3 evaluation; neither is assumed final; Phase 2 prototype subset may use a simple implementation without claiming final execution-side/scalability decisions.
- Roblox coordinate/extent limits for very large farms need verification during generation design.
- Physical/visual field high-level direction, initial defaults and closed `farm_layout` option list for the seven fields are recorded in `docs/phase-02-entry-decision-record.md` and `docs/phase-02-initial-defaults-owner-decision.md` (31 December 2026); Owner-accepted ranges `panel_rating_wp = 100–1,000 Wp` and `array_spacing_m = 1.0–20.0 m` are recorded in `docs/phase-02-prototype-first-specification.md` (ACCEPTED BY OWNER, 31 December 2026; `docs/phase-02-specification-owner-acceptance.md`); remaining detailed specifications remain pending/provisional/deferred/requires-testing per Controlled Prototype-First Gate ODR-11 (`docs/phase-02-prototype-first-owner-decision.md`) before relevant implementation/acceptance. Provisional recommendations (2:1 ratio, panel dimensions, layout algorithms, grouping ratio, validation details) are not Owner-approved specs; 1:1000 grouping is illustrative only; custom/overflow/last-valid-scene rules remain provisional/NFR-007 as recorded. Phase 2 config contract/validation/server state/verification/handoff deliverables remain required; ODR-10 only adds limited prototype visual components to Phase 2.
- Scope-separation risk: financial-parameter registry/editor/validation infrastructure must not remain in Roblox; all 22 financial-model parameters belong exclusively to the calculator. See `docs/scope-impact-report-roblox-calculator-separation.md`.
- Optional integration risks: coupling applications, auto-executing calculation on receipt, silently overwriting calculator assumptions/`capacity_mwp`, unclear physical-prefill mappings/capacity discrepancy handling; must keep standalone use and explicit user confirmation central; no financial-model parameters from Roblox.
- Optional API/backend/auth/transport design/hosting and Excel processing path undecided; no endpoint exists; implementation requires future separate authorisation; must avoid premature infrastructure and never make API a prerequisite.
- Risk of scope creep into financial modelling, financial-parameter management or displaying financial assessment results in Roblox; enforce boundary in reviews.
- Hybrid UI (Studio-created/customised components) is optional future only if specific visual design requirements justify it; not required (owner-approved primary approach is Luau code-built UI).
- Physical/visual field types/units where unresolved, valid ranges, precision rules, angle conventions, validation rules/constraints and any approved handoff prefill mappings need owner approval or prototype-first classification before relevant phases; initial defaults and the closed `farm_layout` option list are recorded in `docs/phase-02-initial-defaults-owner-decision.md`, and Owner-accepted `panel_rating_wp`/`array_spacing_m` ranges are recorded in `docs/phase-02-prototype-first-specification.md`.
- Test framework/tooling needs approval; do not add dependencies by default.
