# My Solar Roblox Simulator — Preliminary Technical Architecture

> **Status: ACCEPTED — M0 baseline (30 December 2026); Phase 1 ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026).** Accepted as the project architecture baseline (`docs/phase-00-owner-acceptance.md`). It remains the architecture specification; Phase 1 foundation files and owner-observed Studio runtime verification are recorded and accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`), while later proposals remain unverified/not implemented. M0/Phase 1 acceptance is not evidence that deferred tests or performance validation have passed. Deferred/NOT VERIFIED items remain in `docs/phase-01-verification-record.md`; phases 2–8 remain Proposed. See `docs/MY-SOLAR-SIMULATOR-SRS.md` for requirements and `PROJECT-ROADMAP.md` for phases.

## 1. Basis and confirmed vs proposed

### Confirmed by project background (inspection verified where noted)

- Roblox platform with Luau; local development uses Roblox Studio + Rojo for filesystem sync.
- Rojo 7.8.1 binary detected locally (`~/.local/bin/rojo`); sync with Studio not tested.
- Repository at preparation time contains only `README.md` and Git metadata; no Rojo config, no `src/`, no Luau files, no tool/dependency configs. Remote `origin` is `git@github.com:faarissalihin/my-solar-roblox-simulator.git`, branch `main`.
- Original calculator (`~/project/my-solar-invt-cal`) is the sole authoritative Python financial engine (web calculator). Read-only inspection confirmed: registry `data/defaults.toml` schema 0.2, 22 parameters in 7 categories; cross-field rule `debt_tenor_years <= ppa_term_years`; Excel template import/export exists in Python with strict all-or-nothing validation and 5 MB limit.
- **Two independent applications:** My Solar Roblox Simulator (3D visual configuration/simulation) and My Solar Investment Calculator (web-based financial assessment). Both must remain independently usable within their respective platform requirements; neither requires the other to be active. Roblox must work without the web calculator, calculator API or Roblox-to-calculator data transfer; Roblox still requires normal Roblox platform connectivity and offline Roblox operation is neither required nor promised. The web calculator must work without Roblox or Roblox-originated data.
- **Optional, user-initiated integration:** Roblox makes relevant configuration data available; the user explicitly chooses to send it to the web calculator; the calculator receives and validates it, prefills fields only where an approved mapping exists, presents inputs for review, and requires explicit user confirmation of assumptions. Only after confirmation may the user execute the calculation; the Python engine produces results and the web calculator displays them. Receiving data must NOT auto-execute calculation.
- **Value provenance and capacity consistency:** calculator must distinguish received values, defaults, user-modified values and missing/invalid values; never silently overwrite assumptions; `capacity_mwp` is never silently overwritten; if panel count/rating are available and derived capacity is compared with or used to prefill `capacity_mwp`, show a discrepancy/validation warning when values differ; panel count/rating do not exist in the calculator currently; prefill mapping must be explicit/documented/approved.
- Simulator scope: standalone 3D visual configuration, procedural farm generation, visualisation of parameters/configuration, optional basic scenario exploration, and optional user-initiated handoff to the web calculator. Results are displayed in the web calculator, not calculated/displayed as financial assessment results in Roblox.
- Mock/visual values in Roblox must retain exact label `DEMO DATA — NOT FINANCIAL OUTPUT`; Roblox must never mark mock values as calculated. Roblox may show simple visual configuration values labelled visual/derived.
- **API direction:** intended long-term integration is an optional Roblox-to-web-calculator API; no API endpoint, backend or API contract exists today and no backend integration is claimed implemented. API design, authentication, validation, error handling and hosting remain future technical work and must never become prerequisites for standalone use.
- Progressive path: no financial engine in Luau; no one-instance-per-panel; no assumption Roblox natively processes `.xlsx`; no automatic transfer/calculation on receiving data.

### Proposed, requiring evaluation and approval

- `src/` layout and `default.project.json` mappings in section 5.
- Snapshot generation process from the original TOML registry into a simulator-consumable snapshot.
- Specific validation module boundaries, remote interfaces and naming.
- Whether visual farm generation runs on the server or client, evaluated in Phase 3 (section 8.2). The server remains authoritative for accepted configuration either way.
- Grouped visual representation technique, chunking and LOD implementation details.
- Draft handoff data contract envelope in section 9.
- Optional Roblox-to-web-calculator integration approach, API design/auth/validation/error handling/hosting and any web-calculator receiving/prefill UI (section 11) - deliberately not selected yet, not implemented, not required for standalone apps or initial working prototype; changes to the original calculator repo require separate approval.
- Performance targets (including the proposed 30 FPS and 2-second regeneration targets) are provisional until benchmark results are obtained and the project owner approves them.

### Initial version simplicity

The initial working version should remain a lightweight **standalone** Roblox visual simulator: generate a basic 3D farm representation from configuration, display relevant configuration information, and support basic scenario exploration where practical. Roblox must remain usable without the web calculator, calculator API or Roblox-to-calculator data transfer (normal Roblox platform connectivity is still required; offline operation is neither required nor promised); the web calculator remains independently usable without Roblox. No real financial assessment results are calculated/displayed in Roblox; any mock values carry exact label `DEMO DATA — NOT FINANCIAL OUTPUT`. Optional handoff to the web calculator (manual copy-paste is a proposed simple future transport candidate), Excel exchange and direct API integration remain later incremental milestones, not mandatory initial deliverables or prerequisites. Defining the handoff data contract in Phase 2 is design work only and does not implement a transport/API or make integration a prerequisite. Multiplayer, persistent storage, analytics, advanced scenario management and unnecessary services/frameworks/dependencies are not required.

## 2. System context

```
+-------------------- Independent App 1: Roblox experience --------------------+
|  Roblox Client (player)                    Roblox Server                   |
|  - UI screens / input editing              - authoritative config state    |
|  - local validation feedback               - shared validation re-check    |
|  - camera / exploration                    - generation/chunk management   |
|  - configuration display + labelled demo     only if server-side chosen    |
|  - farm build if client-side chosen        - optional user-initiated       |
|                                              handoff preparation / future   |
|                                              API call (server-side only)    |
|            |                                      |                         |
|            +-------- RemoteEvents/Functions ------+                         |
+---------------------------------------------------|-------------------------+
                                                    |
                       OPTIONAL, USER-INITIATED handoff of configuration
                       (no automatic send; no calculation on receipt)
                       proposed simple transport: copy-paste snapshot;
                       intended long-term direction: optional Roblox-to-web API
                       (no endpoint/backend implemented today)
                                                    v
+-------------------- Independent App 2: Web calculator -----------------------+
|  My Solar Investment Calculator (my-solar-invt-cal, Python + Streamlit)     |
|  - receives/validates incoming data (future, separate approval)             |
|  - prefills only explicitly approved mappings; shows value provenance       |
|  - presents inputs for user review and explicit confirmation                |
|  - only after confirmation: existing Python engine calculates               |
|  - displays financial results in the web calculator                         |
|  - works standalone without Roblox or Roblox-originated data                |
+-----------------------------------------------------------------------------+

Pre-generated source of truth for parameter definitions (not a runtime dependency):
my-solar-invt-cal/data/defaults.toml --generated snapshot--> simulator repo

Roblox standalone: works with no calculator/API access or Roblox-to-calculator data
transfer, while normal Roblox platform connectivity is still required (offline
Roblox operation is neither required nor promised). Web calculator standalone:
works with no Roblox data. Neither requires the other to be active.
```

## 3. Component responsibilities

| Component | Responsibilities | Must not do |
|---|---|---|
| Roblox client | Render UI, show registry metadata, collect edits, display local validation feedback, camera/exploration, basic scenario UI, configuration summary and clearly labelled mock/demo placeholder display. If Phase 3 selects client-side generation, build/update the visual farm deterministically from the server-approved configuration using shared layout maths. If optional handoff is approved, provide a user-initiated handoff control only; no auto-send. | Hold secrets, call external calculator APIs directly, be authoritative for accepted config, perform financial calculations or display financial assessment results, create one instance per logical panel, treat locally generated farm as changing accepted configuration, or automatically transfer data. |
| Roblox server | Authoritative validation and accepted configuration state, rate-limit/validate remotes, safe error logging. If Phase 3 selects server-side generation, also procedural layout generation and chunk/stream/instance management. If optional handoff/API is approved, prepare handoff snapshot and make future API calls only after explicit user action, server-side only. | Perform financial calculations, trust client payloads, expose secrets, auto-send configuration, call calculator API on server startup/without user action, or assume server-side generation is final before Phase 3 evaluation. |
| Shared modules | Contract types/helpers, generated registry snapshot, validation rules, pure layout maths, handoff snapshot composition/validation. | Hold secrets, perform privileged actions or financial calculations, auto-execute transfers. |
| Web calculator (independent app, `my-solar-invt-cal`) | Standalone financial assessment using existing Python engine; if optional integration is separately approved: receive/validate incoming data, prefill only approved mappings, distinguish received/default/user-modified/missing-invalid values, present inputs for review, require explicit user confirmation before calculation, display results in web calculator. | Require Roblox to be active or data to exist; auto-execute calculation on receipt; silently overwrite financial assumptions or assume visual data is sufficient; be changed by simulator work without separate approval. |
| Future optional receiving/API layer (not implemented) | Only if approved later: authenticate/validate optional Roblox-to-web-calculator handoff requests, return validation/status metadata (not calculation results for display in Roblox), host appropriately. | Claim to exist now, duplicate financial formulas, expose secrets to Roblox clients, become prerequisite for standalone apps, or auto-run calculation on receipt. |
| Python calculator engine | Authoritative registry and sole financial calculation engine; existing Excel conventions. | Be changed by simulator work without separate approval; calculations run automatically without explicit user confirmation. |

## 4. Roblox client/server separation

- **UI and state:** Client owns presentation state only (selected screen, draft values, local errors, camera). Server owns accepted configuration (and canonical session data if basic scenarios are implemented); the server remains authoritative for accepted configuration regardless of where visual generation executes.
- **Generation execution side (Phase 3 decision):** Phase 3 will evaluate whether visual farm generation should run on the server or client. Do not assume server-side generation is the final approach. Choose the simplest approach that provides acceptable measured performance and consistency, avoiding unnecessary networking or replication complexity. If client-side is chosen, visual generation uses the server-approved configuration and shared pure layout maths; if server-side is chosen, the server manages generated instances. Neither model is mandatory yet.
- **Remotes:** Keep a small, documented set (for example: submit configuration for validation, request current state, scenario apply if included). Exact names/shape are proposed and implemented only after approval. Every payload is validated server-side (type, range, size, rate limit), including values already validated on the client. Avoid extra remotes if generation runs client-side.
- **Shared validation:** Put pure validation in a shared module so client feedback and server acceptance use the same rules; the server remains authoritative.
- **Single-player vs multiplayer:** The experience is assumed to be a small/private session for now; no multiplayer collaboration or persistence is designed. If multiplayer is later required, per-player configuration ownership and data isolation need a new decision.
- **Standalone operation:** Roblox core features run without calculator/API access or Roblox-to-calculator data transfer; Roblox still requires normal Roblox platform connectivity and offline Roblox operation is neither required nor promised. The web calculator runs without Roblox data. Optional integration failure/unavailability must not break either standalone app.
- **User-initiated handoff only:** if optional integration is approved, no configuration data is sent automatically/background; transfer requires explicit user action, and the web calculator must validate/prefill/review/confirm before calculation (see section 11).
- **No secrets:** Clients never receive secrets; any future API token stays server-side in secure configuration. `HttpService` is used only by server scripts.

## 5. Proposed Luau project organisation and Rojo integration

Phase 1 foundation files have been created from this proposal (`default.project.json` and `src/`); static `rojo build` succeeded, and owner-observed Studio runtime verification was recorded on 30 December 2026 (see `docs/phase-01-verification-record.md` and accepted with explicit deferred items in `docs/phase-01-owner-acceptance.md`); performance/multi-device/full calculator-independence checks remain NOT VERIFIED/deferred. This section remains the architecture baseline.

### Proposed directory layout

```
my-solar-roblox-simulator/
├── default.project.json            # proposed Rojo project (not created yet)
├── AGENTS.md
├── PROJECT-ROADMAP.md
├── README.md                       # existing
├── docs/
│   ├── MY-SOLAR-SIMULATOR-SRS.md
│   ├── MY-SOLAR-SIMULATOR-ARCHITECTURE.md
│   └── ROBLOX-DEVELOPMENT-GUIDELINES.md
├── tools/                          # optional future snapshot generator (owner approval)
└── src/
    ├── shared/                     # -> ReplicatedStorage.Shared
    │   ├── Contract.luau           # contract types/envelope helpers (proposed)
    │   ├── Validation.luau         # shared validation rules (proposed)
    │   ├── RegistrySnapshot.luau   # generated from original defaults.toml (proposed)
    │   └── LayoutMath.luau         # pure layout maths (proposed)
    ├── server/                     # -> ServerScriptService.Server
    │   ├── init.server.luau        # server bootstrap (proposed)
    │   ├── ConfigService.luau
    │   ├── FarmGenerator.luau      # only if Phase 3 selects server-side generation
    │   └── HandoffService.luau     # optional handoff snapshot/future API (proposed; not implemented)
    └── client/                     # -> StarterPlayer.StarterPlayerScripts.Client
        ├── init.client.luau        # client bootstrap (proposed)
        ├── App.luau
        ├── ui/                     # screen/component modules (proposed)
        ├── FarmBuilder.luau        # only if Phase 3 selects client-side generation
        └── CameraController.luau
```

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
- `ReplicatedStorage.Shared` ← `src/shared`: shared modules replicated to both sides (contract, validation, registry snapshot, pure layout maths).
- `ServerScriptService.Server` ← `src/server`: server-only bootstrap and authoritative services (generation code only if Phase 3 selects server-side generation).
- `StarterPlayer.StarterPlayerScripts.Client` ← `src/client`: client bootstrap, UI and camera code.

Notes and caveats:
- Rojo requires the mapped paths to exist; Phase 1 foundation directories have been created and validated by static `rojo build`, and owner-observed Studio sync/Play Test verification was recorded on 30 December 2026 and accepted with explicit deferred items (see `docs/phase-01-verification-record.md` and `docs/phase-01-owner-acceptance.md`); remaining checks remain NOT VERIFIED/deferred.
- `StarterGui` is intentionally not mapped initially. **Owner-approved UI construction decision:** the primary UI approach is **Luau code-built UI** managed through Rojo, with modular maintainable components and presentation/interaction logic separated appropriately; UI stays separate from solar configuration and farm generation logic. Hybrid UI (Studio-created/customised components) is an optional future approach only if specific visual design requirements justify it and is not required for Phase 1. Actual visual/runtime verification still requires Roblox Studio.
- No `Workspace` mapping is proposed; generated farm instances are created at runtime on the side selected in Phase 3 (server or client) and must not be committed as place binaries.
- Owner-observed Studio verification recorded 30 December 2026 (Rojo 7.8.1 connection, initial sync accepted, hierarchy and Play Test observed) and Phase 1 accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`); remaining performance/multi-device/full calculator-independence checks remain NOT VERIFIED/deferred. Agent environment did not test Roblox Studio.

## 6. UI architecture (proposed)

- Simple screen-based shell: Configuration, Visualisation, Results, Scenarios.
- Each screen is a module/component; a small app state module tracks active screen, draft values, validation errors, loading/generation state and scenario list.
- Registry metadata rendered from the generated snapshot; only value inputs are editable. Input constraints (text/number, bounds) are presentation hints; shared validation is authoritative.
- Every mock/demo component in Roblox always renders the exact label `DEMO DATA — NOT FINANCIAL OUTPUT` with `demo` status. Roblox never marks results as calculated, always labels simple visual configuration values (e.g. derived visual capacity) as visual/derived, and never displays financial assessment results. Real financial results are calculated and displayed in the web calculator after user confirmation.
- If optional handoff is approved, any "continue to financial assessment" action must be clearly user-initiated; no automatic send; when unavailable/unimplemented it is disabled or clearly labelled. Do not use mock/visual values as prefill financial assumptions without validation and approved mapping.
- States: empty, loading, invalid, generated, error/unavailable must be explicit; no silent fallbacks.
- Keep styling consistent and minimal; no UI framework dependency without approval. Roblox UI API details (layout, scaling, input modes) must be checked against current official Roblox documentation during implementation.

## 7. Configuration management and registry snapshot (proposed)

```
my-solar-invt-cal/data/defaults.toml (authoritative, read-only for simulator)
        │  owner-approved generation step (Phase 2)
        ▼
Generated versioned snapshot in simulator repo (metadata where practical)
  - source repository (faarissalihin/my-solar-invt-cal)
  - source commit or tag
  - registry schema_version and status
  - generation date
  - review date
  - content hash or equivalent source identifier (if practical)
  - parameters: id, category, label, unit, kind, default, min, max, note, source, source_url
        │  loaded by
        ▼
Shared/RegistrySnapshot.luau  +  Shared/Validation.luau
        │
        ├── client: renders metadata, read-only rules, local checks
        └── server: authoritative validation + accepted configuration state
```

- The original calculator's `my-solar-invt-cal/data/defaults.toml` remains the authoritative parameter registry. The documented baseline is 22 parameters in schema 0.2 (Plant 2, Energy 2, Revenue 1, CAPEX 5, OPEX 6, Financing 4, Economics 2). The snapshot is not independently authoritative and must not be assumed to reflect the latest registry without verification. Do not hardcode these counts or definitions in simulator logic; handle additions/removals/changes from the snapshot.
- Proposed generation mechanism: a small deliberate script/process (tooling location and language to be agreed; Python is already available locally) converts the TOML registry into a versioned snapshot (JSON or Luau data module) with provenance metadata: source repository, source commit/tag, registry schema version, generation date, review date, and content hash or equivalent source identifier where practical. The snapshot is committed and regenerated deliberately when the original registry changes; it is never hand-edited. Exact tooling is an owner decision; no generator exists yet.
- Do not build a complicated registry synchronisation service or fetch the registry at runtime from GitHub/API: availability, trust and security are unresolved for the initial phase; a simple pre-generated deliberate process is sufficient and reviewable. The simulator runtime and ordinary simulator development workflow must not modify the original calculator repository; separately approved and explicitly scoped work in `my-solar-invt-cal` remains possible under its own approval.
- Metadata (`id`, name/label, category, unit, kind, min, max, default, description/note, source/source_url) is application-controlled; only values are user-editable.
- Validation checks: complete ID set, finite numbers, int/whole-number rules, min/max, unknown IDs, and cross-field rules (`debt_tenor_years <= ppa_term_years` is the only known rule in schema 0.2). Future cross-field rules are added centrally in the shared validation module; any future calculator-side receiving validation must apply equivalent rules when that optional integration is separately approved.
- Visual config is separate:

| Proposed visual field | Intended meaning | Decision status (TBD until needed for implementation) |
|---|---|---|
| `panel_count` | Logical number of panels | Type/constraint, minimum, maximum and UI cap TBD. |
| `panel_rating_wp` | Panel rating used in derived capacity | Type, unit confirmation (Wp implied by formula) and allowed range TBD. |
| `land_area_ha` | Land area available for the farm | Unit/scale, type and allowed range TBD. |
| `array_spacing_m` | Spacing between array rows | Definition, unit, type and allowed range TBD. |
| `panel_orientation` | Orientation of panels/arrays | Representation (azimuth/tilt/enum) and allowed values TBD; do not assume it matches a financial input. |
| `farm_layout` | Solar farm layout pattern | Available layout options/enum TBD. |

No final limits or enums are defined in this accepted baseline; resolve each TBD decision with the project owner when implementation needs it and record the decision in the SRS and this document.

- Derived capacity: `capacity_mwp = panel_count × panel_rating_wp / 1,000,000`. Derivation/display is conditional on approved definitions (data types, units, valid ranges and any applicable enums) for `panel_count` and `panel_rating_wp`. Where available, display as a derived visual estimate; if derived capacity is compared with or used to prefill the financial `capacity_mwp`, show a discrepancy/validation warning when the values differ and never silently overwrite `capacity_mwp`. Mapping visual config into financial parameters requires explicit owner approval and must not be implied.

## 8. Procedural solar farm generation and large-scale visualisation

### 8.1 Three distinct quantities

| Quantity | Meaning | Example (illustrative only, not measured) |
|---|---|---|
| Logical panel count `N` | Configured panel count used for scale/derivation | 1,000,000 logical panels |
| Visual panel representations `V` | Grouped 3D units that visually stand in for many panels | e.g. array blocks/segments, far fewer than `N` |
| Roblox instances `I` and rendering complexity | Actual Parts/Models/MeshParts etc. in the DataModel | Must be measured; not proportional to `N` |

Example derivation: 1,000,000 panels × 550 Wp = 550 MWp derived capacity (illustrative formula only). This does NOT mean 1,000,000 Roblox instances. Do not claim million-panel individual rendering is efficient; whether a given visual representation performs acceptably must be measured in Roblox Studio on target devices.

### 8.2 Proposed generation approach

- **Pure layout maths** (`LayoutMath`): convert visual config into logical array geometry in abstract coordinates (rows/blocks/chunks, spacing, land area, orientation, layout pattern). Deterministic for identical inputs; testable without Roblox.
- **Grouped representation:** represent logical panels as grouped array blocks/rows/tables with coarse geometry rather than individual panel parts. The mapping from logical panels to visual representations is an explicit documented rule (e.g., panels per visual block) to be tuned by benchmarking; it may cap detail at low tiers.
- **Spatial chunking:** divide the farm into spatial chunks, parent only needed chunks under `Workspace/SolarFarm/<chunk>`. Keep representation counts bounded.
- **Streaming and LOD:** evaluate Roblox `Workspace.StreamingEnabled` and Roblox LOD/streaming behaviour in Studio; consider distance-based detail tiers (full grouped geometry near camera, simplified coarse representation or hidden far chunks) implemented with verified APIs/patterns. Verify current Roblox documentation before relying on any specific API or property name.
- **Generation execution side (Phase 3 evaluation):** Phase 3 must evaluate whether visual farm generation should run on the server or client. The server remains authoritative for accepted configuration in either case. Choose the simplest approach that provides acceptable measured performance and visual consistency, avoiding unnecessary networking or replication complexity. If client-side: each client deterministically builds its own visual farm from shared layout maths and the server-approved configuration, with no replication of generated instances. If server-side: the server generates in bounded chunks/batches and manages/replicates instances. Neither approach is assumed final here. In either case, generate in bounded batches to avoid long freezes; on failure retain the last valid scene and surface an error.
- **Budgets and benchmarks:** agree instance budgets per tier and stress case in Phase 3. Each benchmark observation must distinguish and record logical panel count, number of visual panel representations, actual Roblox instance count and observed frame time with device/Studio context. The 30 FPS and 2-second regeneration targets are provisional only until benchmark results are obtained and the project owner approves them. If configuration demands exceed approved budgets, show warning and/or degrade detail; never pretend all logical panels are individually rendered.
- **Camera:** client-side camera/exploration controls over the generated farm; reset/focus actions as approved.
- **Verification:** benchmark small, default (30 MWp example) and stress scenarios, recording `N`, `V`, `I`, device/Studio context and observed frame time. No performance numbers are verified yet.

## 9. Data contract design (proposed)

There is no existing API contract and no implemented transfer feature. The draft below is a proposed canonical **Roblox-to-web-calculator handoff** envelope shared by optional transports; field names/versions require owner approval and future implementation. Numeric visual values are illustrative placeholders only; visual field types/units/limits/enums remain TBD (see section 7). The contract transfers configuration/prefill data only, never financial assessment results back to Roblox. Defining this contract is Phase 2 design/documentation work only: it does not implement a transfer transport or API and does not make optional integration a prerequisite for the basic release.

Draft handoff snapshot envelope (proposed; not implemented):

```json
{
  "contract_version": "0.1-draft",
  "handoff_purpose": "prefill_for_user_review_only",
  "registry_schema_version": "0.2",
  "registry_provenance": {
    "source_repository": "faarissalihin/my-solar-invt-cal",
    "source_commit_or_tag": "TBD",
    "schema_version": "0.2",
    "generated": "YYYY-MM-DD",
    "reviewed": "YYYY-MM-DD",
    "content_hash": "TBD (e.g. sha256:...)"
  },
  "scenario_name": "Base",
  "values": {
    "capacity_mwp": 30.0,
    "ppa_term_years": 21,
    "debt_tenor_years": 18
  },
  "visual": {
    "panel_count": 1000000,
    "panel_rating_wp": 550,
    "land_area_ha": 60.0,
    "array_spacing_m": 8.0,
    "panel_orientation": "TBD",
    "farm_layout": "TBD"
  }
}
```

The snapshot/provenance metadata (`registry_provenance`) should include, where practical: source repository, source commit or tag, registry schema version, generation date, review date, and content hash or equivalent source identifier. The snapshot is not independently authoritative and must not be assumed to reflect the latest registry without verification.

Draft future handoff acknowledgement (proposed for optional API only; not implemented; contains no calculation results for Roblox):

```json
{
  "contract_version": "0.1-draft",
  "handoff_status": "validated_pending_user_review",
  "calculation_executed": false,
  "validation_errors": [],
  "received_fields": ["capacity_mwp"],
  "unmapped_fields": ["visual.panel_count"]
}
```

Rules:
- The handoff contract carries configuration/prefill data from Roblox to the web calculator only. `values` are relevant calculator input candidates/prefill values only where present and mapped; `visual` is separate. `registry_provenance`/versions are readonly metadata, not user-editable values. It does not carry financial assessment results to Roblox.
- **Receiving data MUST NOT execute calculation.** `handoff_purpose` is prefill-for-review; the calculator must validate, prefill only where an explicitly documented/approved mapping exists, show value provenance, present inputs for user review and require explicit confirmation before the Python engine runs and displays results in the web calculator. Acknowledgement/status must not include calculated financial results for Roblox.
- **Mock/visual labels in Roblox:** mock values must always display exact label `DEMO DATA — NOT FINANCIAL OUTPUT`; Roblox never marks values as calculated and never displays financial assessment results. Simple visual configuration values (e.g. derived visual capacity) are labelled visual/derived.
- **Value provenance:** web calculator must distinguish received values, existing calculator defaults, user-modified/entered values, and missing/invalid values; never silently overwrite assumptions; no visual configuration is assumed sufficient for financial assessment.
- **Capacity consistency:** if panel count and panel rating are available and derived capacity is compared with or used to prefill calculator `capacity_mwp`, show a discrepancy/validation warning when values differ; never silently overwrite `capacity_mwp`; do not assume panel count/rating exist currently.
- **Validation:** incoming data must pass structure, contract/registry version, type, range and cross-field validation. Invalid data is rejected or flagged with clear field-level errors and must not be partially/silently applied.
- Versioning: contract version changes when envelope shape changes; registry schema version changes when parameter definitions change. Mismatches are detected, not guessed.
- Transport adapters (manual copy-paste text, Excel processing outside Roblox, future optional API) convert into this canonical handoff envelope so validation/prefill/provenance/confirmation logic is shared. Every transport obeys the same no-auto-calculation and explicit-user-confirmation rules.

### 9.1 Optional handoff methods comparison

| Method | Advantages | Limitations | Implementation considerations |
|---|---|---|---|
| Manual copy-paste (optional) | No backend/API required; user-initiated and transparent; simple early handoff candidate; easy debugging via JSON text; works without either app being continuously connected. | Requires web-calculator receiving/prefill/review UI (separate approved work); manual errors; text-only payload; must validate before prefill. | Roblox produces canonical snapshot text on user action; user pastes into calculator; calculator validates/prefills approved mappings, shows provenance and requires review/confirmation before calculation; limit payload size; no auto-send/auto-calc. |
| Excel download/upload (optional future) | Familiar analysts' workflow; bulk editing; can align with existing calculator Excel template conventions. | Roblox cannot natively read/write `.xlsx`; requires trusted processor/approved external converter or calculator-side feature; file security/version/size handling. | Use same handoff contract; process workbook outside Roblox; match rows by parameter ID; reject formulas/macros, wrong version, changed units, out-of-range, > approved size (calculator uses 5 MB); all-or-nothing; never evaluate formulas; still review/confirm before calculation; optional. |
| Direct API (future, optional) | Convenient user-initiated handoff; version/provenance metadata portable; Python engine remains authoritative in web calculator. | No endpoint/backend exists today; hosting/auth/cost/ops/latency; cross-language contract versioning; authentication/validation/error handling/hosting are future work. | Intended long-term optional Roblox-to-web-calculator API; shared handoff contract; server-only `HttpService`; no secrets in clients; bounded timeouts/retries; clear unavailable states; must not auto-calculate on receipt; never prerequisite for standalone use. |

## 10. Accelerated visual timeline boundary

- A future optional 21-year (or PPA-term) accelerated timeline is a visual animation only (for example, year markers/time-lapse style change). It is an incremental enhancement, not required for the initial working prototype.
- It is NOT an hourly solar irradiation, weather or physical energy-generation simulation, and must not imply that financial results are being simulated frame-by-frame in Luau.
- Roblox must not display financial assessment results from this animation; any numeric values are simple visual/configuration values or clearly labelled mock (`DEMO DATA — NOT FINANCIAL OUTPUT`). Real financial results are displayed in the web calculator after optional handoff and explicit user confirmation.
- If implemented, UI must carry a clear permanent label such as "Illustrative visual timeline — not an energy or financial simulation."

## 11. Optional Roblox-to-web-calculator handoff and future API (not implemented)

- **Independence first:** both applications remain independently usable within their respective platform requirements. Roblox works without the web calculator, calculator API or Roblox-to-calculator data transfer; Roblox still requires normal Roblox platform connectivity and offline Roblox operation is neither required nor promised. The web calculator works without Roblox or Roblox-originated data. Integration is optional, user-initiated and a later development milestone, not a prerequisite for standalone use or the initial working prototype.
- **No existing integration:** no API endpoint, backend, API contract or web-calculator receiving/prefill feature exists today. Do not assume the calculator is hosted as an API; its current public interface is the Streamlit app and Python package/Excel functionality. API design, authentication, validation, error handling and hosting remain future technical work.
- **Confirmed handoff flow when a user chooses to continue from Roblox to financial assessment:**
  1. The user completes the visual solar farm configuration in Roblox.
  2. Roblox makes the relevant configuration data available for transfer (a canonical handoff snapshot; no automatic transmission).
  3. The user explicitly chooses to send/continue the data to the web calculator.
  4. The web calculator receives and validates the incoming data (structure, contract/registry version, types, ranges, cross-field rules). Receiving data MUST NOT execute the calculation.
  5. Relevant calculator fields may be prefilled from received data only where an explicitly documented and owner-approved mapping exists; unmapped fields keep existing defaults; `capacity_mwp` is never silently overwritten.
  6. The web calculator presents the resulting inputs for user review.
  7. The user explicitly reviews and confirms the financial assumptions; user can modify relevant assumptions.
  8. Only after explicit confirmation may the user execute the financial calculation.
  9. The existing Python calculation engine produces the financial results.
  10. Results are displayed in the web calculator. Roblox does not calculate or display financial assessment results in this flow.
- **Value provenance:** the web calculator must distinguish values received from Roblox, existing calculator defaults, values entered/modified by the user, and values that remain missing or invalid. Invalid incoming data is rejected/flagged with clear errors and no partial/silent application. Visual configuration must not be assumed sufficient for a financial assessment.
- **Capacity consistency:** `capacity_mwp` is the calculator's installed DC capacity input. If Roblox visual configuration provides panel count and panel rating and derived capacity `panel_count × panel_rating_wp / 1,000,000` is compared with or used to prefill `capacity_mwp`, show a discrepancy/validation warning when the values differ. Never silently overwrite `capacity_mwp`; panel count/rating do not currently exist in the calculator; mapping must be explicit/documented/approved.
- **Transports (optional, all same rules):**
  - Manual copy-paste snapshot: proposed simplest future handoff candidate; user copies snapshot into calculator; calculator validates/prefills/reviews/confirms before calculation.
  - Excel exchange: optional future; workbook processed outside Roblox by trusted processor/calculator-side feature; validate/prefill/review/confirm; no formula evaluation; not required initial.
  - Optional Roblox-to-web-calculator API: intended long-term direction; if pursued, Roblox server calls only via `HttpService` over HTTPS with server-side credentials; calculator-side endpoint/receiving logic validates, prefills only approved mappings, requires review/confirmation and returns status/validation metadata (not financial results for display in Roblox). Hosting/auth/rate limiting/timeouts open decisions; no endpoint claimed now.
- **Security:** no credentials in Roblox clients/shared code; secrets only server/calculator-side configuration; HTTPS; input size limits; minimal scopes; log without secrets; no user-supplied URLs. Roblox `HttpService` limits and request rules must be checked against current official docs.
- **Standalone preservation:** optional integration failure/unavailability must show clear states and leave Roblox fully usable within normal Roblox platform connectivity requirements; calculator remains usable without any Roblox data. The simulator runtime and ordinary simulator development workflow do not modify the original calculator repository; any receiving/prefill/confirmation UI or optional API endpoint there requires separately approved, explicitly scoped work under its own approval. Never duplicate financial formulas in Luau or any backend.

## 12. Security considerations

- Trust boundary: every client payload is untrusted; server validates type/range/size/cross-field rules and rate-limits remote calls.
- Standalone safety: optional handoff/API unavailability must not break Roblox core use; no automatic/background transfer of configuration to calculator.
- User confirmation: receiving/prefilling data in the web calculator must never auto-execute calculation; explicit confirmation of assumptions required; never silently overwrite assumptions; distinguish received/default/user-modified/missing-invalid values.
- Secrets: never in repo, client, shared modules or logs; server/calculator-side secret storage only.
- Network (only if optional API implemented): `HttpService` server-side only; HTTPS; validate requests/responses; bounded timeouts/retries; no user-supplied URLs; rate limiting.
- File/workbook upload: processed outside Roblox by trusted processor/calculator-side feature with size/type checks, formula/macro rejection, no formula evaluation; not parsed in Roblox.
- Privacy: no personal data, telemetry or persistence (e.g. DataStore) without approval.
- Dependencies/tools: no unapproved third-party packages; follow current official Roblox/calculator security documentation.
- If multiplayer or persistent data is later added, revisit access control and data ownership.

## 13. Testing strategy (proposed)

| Layer | What | How (when implementation starts) |
|---|---|---|
| Pure shared logic | Handoff contract parse/serialise, validation rules incl. cross-field, capacity consistency maths, layout maths determinism | Automated unit tests or assert-based self-checks; Luau test framework selection is an owner decision and not installed/verified yet. |
| Server modules | Config state, remote validation, generation planning (non-rendering parts) | Isolated module checks where possible + Studio server play tests. |
| Standalone operation | Roblox core features without calculator/API access or Roblox-to-calculator data transfer (normal Roblox platform connectivity still required; offline not required/promised); web calculator unaffected without Roblox | Manual Studio checklist and calculator workflow checks; confirm no dependency on other app. |
| Optional integration (future, if approved) | Handoff contract validation, approved prefill/provenance, explicit user confirmation, no automatic calculation on receipt, calculator results display, failure/timeout states (API only if implemented), Excel rules if included | Calculator-side tests in its own approved work + Roblox sender tests; verify receiving data never runs engine; verify review/confirmation required; API auth/error tests if API exists. |
| Roblox Studio manual/E2E | Rojo sync, UI navigation, validation messages, generation/regeneration, camera, labels, streaming/LOD, count diagnostics, standalone/no-auto-send behaviour | Documented checklist in `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`, run by human on Studio; results recorded with environment. |
| Performance | Default and stress scenarios | Reproducible benchmark report distinguishing logical panel count, visual representation count, actual Roblox instance count and observed frame time on a named environment. Targets remain provisional until measured and owner-approved. |
| Security | Secret scan, remote validation/rate-limit review, optional API/calculator-side auth review if implemented | Checklist/review before release. |

Requirement traceability: tests/checks should reference SRS IDs (`FR-###`, `NFR-###`). No automated tests exist yet; Roblox Studio is not verified in the agent environment, while owner-observed Studio verification is recorded (`docs/phase-01-verification-record.md`) and Phase 1 is accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`).

## 14. Key risks and open questions

- Roblox Studio not available in the agent environment; owner-observed Studio sync/runtime verification is recorded for 30 December 2026 and accepted with explicit deferred items (`docs/phase-01-owner-acceptance.md`); deferred/quality checks remain NOT VERIFIED.
- Actual rendering limits and LOD behaviour for grouped representations are unmeasured; budgets must be established in Phase 3, and 30 FPS / 2-second targets remain provisional until benchmarked and owner-approved.
- Server-side vs client-side generation is an open Phase 3 evaluation; neither is assumed final.
- Roblox coordinate/extent limits for very large farms need verification during generation design.
- Registry snapshot pipeline and schema evolution handling need owner decision.
- Optional integration risks: coupling applications, auto-executing calculation on receipt, silently overwriting calculator assumptions, unclear prefill mappings/capacity discrepancy handling; must keep standalone use and explicit user confirmation central.
- Optional API design/authentication/hosting and Excel processing path undecided; no endpoint exists; must avoid premature infrastructure and never make API a prerequisite.
- Risk of scope creep into financial modelling or displaying financial assessment results in Roblox; enforce boundary in reviews.
- Hybrid UI (Studio-created/customised components) is an optional future approach only if specific visual design requirements justify it; it is not required for Phase 1 (owner-approved primary approach is Luau code-built UI).
- Visual parameter types/units/enums and approved prefill mappings need owner approval before relevant phases.
- Test framework/tooling needs approval; do not add dependencies by default.
