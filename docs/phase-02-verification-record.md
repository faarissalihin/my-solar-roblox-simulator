# Phase 2 Verification Record — WP7 Consolidated Verification (WP1–WP6)

> **Status: DRAFT — PENDING OWNER REVIEW (31 December 2026).** This record consolidates WP1–WP6 verification evidence for Phase 2. Static checks were executed by the agent on 31 December 2026 in the Linux environment and are recorded below. Roblox Studio / Luau runtime self-checks and visual checks were **not executed** and remain **NOT RUN / DEFERRED**; no runtime PASS is claimed. Phase 2 acceptance and WP7 acceptance have not been recorded. Phase 3 remains not authorised.

## 1. Scope and environment

- **Authorised scope:** full Phase 2 scope, including the ODR-10 limited 3D visual prototype (`docs/phase-02-implementation-owner-authorisation.md`, 31 December 2026).
- **Specification baseline:** `docs/phase-02-prototype-first-specification.md` (accepted by Owner, 31 December 2026).
- **Branch:** `review/roblox-calculator-scope-separation-20261230`
- **Baseline commit:** `9446234` (`docs: authorise Phase 2 implementation`)
- **Agent environment:** Linux; Rojo `7.8.1` available. `luau` CLI, `selene`, `stylua` and `roblox-studio` were not found/available.
- **Working tree:** WP1–WP6 implementation changes are uncommitted; WP7 adds documentation only. No staging, commit, push, merge, rebase or branch switch was performed.

## 2. WP1–WP6 consolidated implementation summary

| Work package | Deliverables (files) | Self-check module | Runtime status |
|---|---|---|---|
| WP1 — Physical configuration contract | `src/shared/PhysicalConfig.luau` (seven fields, contract version `0.1`, Owner defaults, closed `farm_layout` list, classifications, accepted ranges) | covered by `ValidationSelfCheck`, `ConfigurationScreenSelfCheck` | NOT RUN |
| WP2 — Shared validation | `src/shared/Validation.luau`, `src/shared/ValidationSelfCheck.luau` | `ValidationSelfCheck.run()` | NOT RUN |
| WP3 — Server-authoritative state | `src/server/ConfigService.luau`, `src/server/ConfigServiceSelfCheck.luau`, `src/server/init.server.luau`, `src/shared/ConfigRemote.luau` | `ConfigServiceSelfCheck.run()` | NOT RUN |
| WP4 — Configuration UI | `src/client/ui/screens/ConfigurationScreen.luau`, `src/client/ui/screens/ConfigurationScreenSelfCheck.luau`, `src/client/ui/AppView.luau`, `src/client/controllers/AppController.luau`, `src/shared/Contract.luau` | `ConfigurationScreenSelfCheck.run()` | NOT RUN |
| WP5 — Pure layout math and custom rules | `src/shared/LayoutMath.luau`, `src/shared/LayoutMathSelfCheck.luau` | `LayoutMathSelfCheck.run()` | NOT RUN |
| WP6 — Limited 3D visual prototype | `src/client/FarmBuilder.luau`, `src/client/CameraController.luau`, `src/client/FarmBuilderSelfCheck.luau`, `src/client/ui/screens/VisualisationScreen.luau`, `src/client/ui/AppView.luau`, `src/client/controllers/AppController.luau` | `FarmBuilderSelfCheck.run()` | NOT RUN |

All self-check modules declare `--!strict` and expose a manually invoked `run(): boolean`; none auto-runs.

## 3. Manual Luau `assert()` self-checks in Roblox Studio (NOT RUN)

Five assert-based self-check modules exist:

1. `ReplicatedStorage.Shared.ValidationSelfCheck` — shared contract/validation checks.
2. `ReplicatedStorage.Shared.LayoutMathSelfCheck` — exact capacity boundaries, decimal parser, rectangular/land_fitted/custom layout and slot mapping.
3. `ServerScriptService.Server.ConfigServiceSelfCheck` — server-authoritative state, validation rejection/retention, reset, rate limit, payload shape, player isolation.
4. `StarterPlayer.StarterPlayerScripts.Client.ui.screens.ConfigurationScreenSelfCheck` in the Rojo build (during Play Test the `Client` LocalScript is copied to `Players.LocalPlayer.PlayerScripts.Client`, so the runtime path is `Players.LocalPlayer.PlayerScripts.Client.ui.screens.ConfigurationScreenSelfCheck`) — seven-field UI, metadata/classification display, error/loading/reset states.
5. `StarterPlayer.StarterPlayerScripts.Client.FarmBuilderSelfCheck` in the Rojo build (runtime path `Players.LocalPlayer.PlayerScripts.Client.FarmBuilderSelfCheck`) — visual generation metadata/grouping, invalid rejection, camera controller, atomic scene replacement.

The Rojo build hierarchy was verified from `/tmp/opencode/wp7-verification-build.rbxlx` (XML parse): `StarterPlayer > StarterPlayerScripts > Client` LocalScript contains `FarmBuilderSelfCheck` and `ui > screens > ConfigurationScreenSelfCheck`.

### Manual Studio procedure (pending Owner/Studio execution)

The agent environment cannot run Roblox Studio. Recommended manual procedure:

1. Sync/build the Rojo project into Roblox Studio and start Play Test. Confirm the actual runtime hierarchy: `ReplicatedStorage.Shared`, `ServerScriptService.Server`, and `Players.LocalPlayer.PlayerScripts.Client` (with `ui.screens` and `FarmBuilderSelfCheck`).
2. Verify Output has no runtime errors and the phase UI loads.
3. Run each module in the **correct context**. Server checks must run in a server context (for example a temporary non-synced `Script` in `ServerScriptService` or the Studio command bar in server context); client checks must run in a client context (for example a temporary non-synced `LocalScript` under `StarterPlayerScripts` or the Studio command bar in client context). Server and client checks are not interchangeable; do not substitute one context for the other.
4. **Server context:** run:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Server = game:GetService("ServerScriptService"):WaitForChild("Server")

local function runCheck(name: string, getModule: () -> any): ()
	local ok, result = pcall(function(): any
		local module = getModule()
		assert(type(module.run) == "function", "Missing run()")
		return module.run()
	end)

	if ok and result == true then
		print("[WP7 self-check] " .. name .. ": PASS")
	else
		warn("[WP7 self-check] " .. name .. ": FAIL", result)
	end
end

runCheck("ValidationSelfCheck", function(): any
	return require(Shared:WaitForChild("ValidationSelfCheck"))
end)
runCheck("LayoutMathSelfCheck", function(): any
	return require(Shared:WaitForChild("LayoutMathSelfCheck"))
end)
runCheck("ConfigServiceSelfCheck", function(): any
	return require(Server:WaitForChild("ConfigServiceSelfCheck"))
end)
```

5. **Client context:** run:

```luau
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PlayerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts")
local Client = PlayerScripts:WaitForChild("Client")
local screens = Client:WaitForChild("ui"):WaitForChild("screens")

local function runCheck(name: string, getModule: () -> any): ()
	local ok, result = pcall(function(): any
		local module = getModule()
		assert(type(module.run) == "function", "Missing run()")
		return module.run()
	end)

	if ok and result == true then
		print("[WP7 self-check] " .. name .. ": PASS")
	else
		warn("[WP7 self-check] " .. name .. ": FAIL", result)
	end
end

runCheck("ConfigurationScreenSelfCheck", function(): any
	return require(screens:WaitForChild("ConfigurationScreenSelfCheck"))
end)
runCheck("FarmBuilderSelfCheck", function(): any
	return require(Client:WaitForChild("FarmBuilderSelfCheck"))
end)
```

6. **State/cleanup:** self-checks create temporary UI/model/camera instances and exercise in-memory server config/rate-limit state (for example fake negative UserIds in `ConfigServiceSelfCheck`). Delete temporary non-synced scripts after running; restart Play Test (fresh session) if any self-check mutates state that could affect subsequent checks or manual verification. Do not leave test scripts or mutated state in a session used for manual acceptance.
7. **Failure handling:** each module's result must be recorded separately. Each `require()` and `run()` call is wrapped inside the same per-module `pcall` via its own `getModule` closure, so a failed `require()` or a missing `run()` is recorded as that module's FAIL and later modules still run. `pcall` success with a non-`true` result is a FAIL; `pcall` failure with an error is a FAIL; one module's failure must not be hidden or replaced by another module's result. Record the actual Output/warn line per module; never mark PASS without execution evidence.

**Execution status: NOT RUN.** No output from these checks exists. Until an Owner/Studio run is recorded, the runtime verification items remain **NOT VERIFIED / DEFERRED**.

## 4. Agent-performed static checks (actual results, 31 December 2026)

| Check | Command / method | Actual result |
|---|---|---|
| Tool availability | `command -v rojo luau selene stylua roblox-studio` | Rojo `7.8.1` found; `luau` CLI, `selene`, `stylua`, `roblox-studio` not found |
| Rojo project JSON validity | `python3 -m json.tool default.project.json > /dev/null` | **PASS** — valid JSON, exit 0 |
| Static Rojo build | `rojo build default.project.json -o /tmp/opencode/wp7-verification-build.rbxlx` | **PASS (static build only)** — `Building project 'MySolarRobloxSimulator'`, `Built project to wp7-verification-build.rbxlx`; output written outside repository |
| Built instance hierarchy inspection | XML parse of `/tmp/opencode/wp7-verification-build.rbxlx` | Observed ModuleScript/Script/LocalScript nodes: Shared (`ConfigRemote`, `Contract`, `LayoutMath`, `LayoutMathSelfCheck`, `PhysicalConfig`, `Validation`, `ValidationSelfCheck`); Server (`Server` Script, `ConfigService`, `ConfigServiceSelfCheck`); Client (`Client` LocalScript, `App`, `CameraController`, `FarmBuilder`, `FarmBuilderSelfCheck`, `AppController`, `AppView`, `Components`, `Theme`, `ConfigurationScreen`, `ConfigurationScreenSelfCheck`, `PlaceholderScreen`, `VisualisationScreen`). Static packaging check only; does not prove Studio runtime behaviour. |
| Forbidden-term / ownership-boundary scan | `grep -RInE "panel_orientation\|capacity_mwp\|derived_visual_capacity_mwp\|IRR\|NPV\|LCOE\|DSCR\|payback\|cash flow\|tax\|tariff\|DataStore\|HttpService\|MarketplaceService\|ProcessReceipt\|analytics\|telemetry\|RegistrySnapshot\|financial parameter\|api key\|secret\|token\|password" src default.project.json` | **PASS (static)** — no matches |
| Financial-term scan (case-insensitive) | Python scan of `src/**/*.luau` for `capacity_mwp`, `derived_visual_capacity_mwp`, `npv`, `irr`, `lcoe`, `dscr`, `payback`, `cash_flow`, `discount_rate`, `tariff`, `feed_in_tariff`, `capex`, `opex`, `degradation`, `inflation` | **PASS (static)** — 0 hits |
| Calculator repository unchanged | `git -C ~/project/my-solar-invt-cal status --short --branch`, `rev-parse --short HEAD` | **PASS** — branch `main`, no working-tree changes, HEAD `18a34b0` (unchanged; read-only checks only) |
| Mock label presence | `grep -RIn "DEMO DATA — NOT FINANCIAL OUTPUT" src` | Present in `src/shared/Contract.luau:7` |
| Remote surface scan | `grep -RIn "RemoteFunction\|RemoteEvent\|BindableEvent\|InvokeServer\|FireServer\|HttpService\|DataStoreService" src` | Only one `RemoteFunction` created in `src/server/init.server.luau:13`; one client `InvokeServer` call in `src/client/controllers/AppController.luau:41`; no `RemoteEvent`, `HttpService`, `DataStoreService` |
| Per-panel instance scan | `grep -RIn "for .*panel\|for .*Panel" src/client src/shared src/server` | No per-panel instance loop found. Code-derived estimate for the Owner default configuration (not a Studio runtime measurement): logical panels `500,000`; grouped visual row Parts `177`; land boundary Parts `1`; Model container `1` (included by `FarmBuilder` metadata `instanceCount = #model:GetDescendants() + 1`). Estimated total model-tree instances: `179` (`177 + 1 + 1`). |
| Self-check inventory | `grep -RIn "function .*SelfCheck.run" src` | Five `run()` functions found (Validation, LayoutMath, ConfigService, ConfigurationScreen, FarmBuilder) |
| Forbidden artifacts in repository | `find` for `.rbxl`, `.rbxlx`, `.rbxm`, `.rbxmx`, `.env*` | **PASS** — none present in repository |
| Tracked diff whitespace check | `git diff --check` | **PASS** — no output/errors |
| Whole-tree whitespace/conflict scan | Python scan of working tree for trailing whitespace/conflict markers | 0 conflict markers; 4 pre-existing trailing-whitespace lines in `docs/phase-02-entry-decision-record.md` (pre-existing document, not modified by WP7) |
| Luau static type check | Not available (`luau`/analyzer not installed) | **NOT RUN** — `--!strict` annotations not statically type-checked in this environment |
| Luau runtime / Studio self-checks | Not runnable in agent environment | **NOT RUN / DEFERRED** |

## 5. Verification matrix — status by evidence type

| Area | Evidence available | Status |
|---|---|---|
| WP1 contract: seven fields, defaults, versions, classifications, closed `farm_layout` list | Static source review + Rojo build inclusion | **STATIC PASS only; runtime NOT VERIFIED** |
| WP2 validation (types, ranges, unknown/missing fields, mutation safety, deterministic order) | Static source/self-check review; `ValidationSelfCheck.run()` not executed | **STATIC ONLY; runtime NOT VERIFIED** |
| WP3 server-authoritative state (last-valid retention, revision, reset, rates, player isolation, payload shape) | Static source review; `ConfigServiceSelfCheck.run()` not executed | **STATIC ONLY; runtime NOT VERIFIED** |
| WP4 configuration UI (seven fields, metadata/classification, error/loading/reset, no financial editor) | Static source review; `ConfigurationScreenSelfCheck.run()` not executed | **STATIC ONLY; runtime NOT VERIFIED** |
| WP5 layout math (exact `C_max`/`R_max` bigint boundaries, decimal parsing, rectangular/land_fitted/custom rules, slot mapping, overflow) | Static source review; exact boundary inputs independently checked with Python `Fraction` during WP5; `LayoutMathSelfCheck.run()` not executed | **STATIC ONLY; runtime NOT VERIFIED** |
| WP6 visual prototype (grouped generation, metadata, camera, atomic scene replacement, rejection retains scene) | Static source review; `FarmBuilderSelfCheck.run()` not executed | **STATIC ONLY; runtime NOT VERIFIED** |
| Visual rendering, viewport/camera usability, scene appearance, regeneration observation | None (no Studio) | **NOT VERIFIED / DEFERRED** |
| Performance: generation time, frame rate, instance counts under load, 1:1000 grouping ratio not a pass/fail criterion | None (no Studio profiling) | **NOT VERIFIED / DEFERRED** |
| Multi-device scaling, readability/contrast/accessibility, touch/gamepad | None | **NOT VERIFIED / DEFERRED** |
| Full standalone/calculator-independence runtime test | Static evidence only (no calculator/API code, no network calls; Roblox requires only normal platform connectivity) | **STATIC ONLY; full runtime NOT VERIFIED** |
| Scope compliance (no financial params/calculations, no API/transport/auth/DataStore, no Phase 3 benchmark/chunking/LOD claims) | Static source scan + review | **STATIC PASS (within reviewed source)** |
| Atomic visual scene replacement correction (WP6 M1) | Static source review | **STATIC ONLY; runtime NOT VERIFIED** |

## 6. Integration and scope compliance findings

### Confirmed by static review

- Only the seven Owner-approved physical/visual fields are present in `PhysicalConfig`, validation, UI and server state.
- No calculator-owned financial parameter, financial registry snapshot, financial calculation, financial result display or financial-parameter editor exists in `src`.
- No `DataStore`, `HttpService`, analytics/telemetry, API/backend/auth or calculator-side code exists in `src`.
- The only remote is `ReplicatedStorage.PhysicalConfigRemote` (`RemoteFunction`); the server enforces action/field whitelists, denies malformed requests, validates via shared `Validation`, and applies an operational rate limit (`ConfigService.OperationalLimits`: 30 requests per 1-second window).
- Configuration state is in-memory per player, server-authoritative, retains last valid configuration on rejected updates and supports reset to Owner-approved defaults.
- Client uses shared validation for immediate feedback and relies on server snapshots for accepted state; rejected inputs restore the last accepted state.
- Layout generation uses exact bigint/rational comparisons in `LayoutMath`; no `sqrt`, epsilon or approximate acceptance was found in capacity decisions. No per-panel Roblox instance loop exists; visual generation groups panel rows.
- Visual scene replacement is atomic: previous scene is retained until the new model is parented and accepted; failure cleans up the new model and leaves the previous valid scene installed.
- `derived_visual_capacity_mwp` is not implemented (optional, not a mandatory prototype criterion) and is not mapped to `capacity_mwp`.

### Findings / known issues recorded (not silently fixed by WP7)

1. **Stale Phase 1 labels in shared Contract/placeholder UI (minor, cosmetic).** `Contract.PHASE_LABEL` remains `"Phase 1 — Project Foundation"`, the server bootstrap print uses that label, and several `Contract.Placeholder` messages plus Results/Scenarios placeholder status labels still reference Phase 1. AppView shows hardcoded `"Phase 2 — Physical Configuration"`. Runtime behaviour is unaffected, but labels are inconsistent with the Phase 2 implementation. Recorded as a deferred cleanup item.
2. **Core custom layout calculation implemented; UI block authoring deferred.** `LayoutMath`/`FarmBuilder` support `custom` blocks when block definitions are supplied, but the UI provides no way to enter block definitions (explicitly excluded from WP6 correction and not in this WP7 scope). Submitting `farm_layout = custom` from the UI therefore rejects with `MissingCustomBlocks` and retains the last valid scene/config. Custom layout is not a finished UI feature; it is recorded as a known limitation.
3. **Camera rollback after mid-install failure is approximate.** `VisualisationScreen.setFarm()` restores the previous scene and info text exactly; on a failure inside the HUD/camera update path it restores camera distance and default camera orientation rather than exact previous azimuth/elevation. Low impact; recorded for potential later refinement.
4. **Existing Phase 1 deferred items remain deferred.** They are not reclassified as PASS by this record (`docs/phase-01-verification-record.md`).

## 7. Explicitly deferred / NOT VERIFIED items

- Execution of all five Luau self-check modules (`ValidationSelfCheck`, `LayoutMathSelfCheck`, `ConfigServiceSelfCheck`, `ConfigurationScreenSelfCheck`, `FarmBuilderSelfCheck`) in Roblox Studio.
- Luau static type checking (`--!strict` analyzer/CLI not available).
- Visual verification: solar-farm visibility, layout display, camera exploration, regeneration after valid changes, rejection/retention after invalid changes.
- Performance/scale verification: generation timing, frame time, instance counts, practical custom-block limits, grouping-ratio suitability, stress behaviour.
- Multi-device/input/accessibility verification.
- Explicit runtime calculator-independence verification (static evidence recorded only).
- Custom-block UI/editing (`custom` layout generation from UI); current-session block-order UI preservation; persistence/reload/cross-session semantics are `Deferred`/outside Phase 2.
- `derived_visual_capacity_mwp` implementation (optional, not required).
- Final technical specifications for `Provisional`/`Deferred`/`Requires testing` items listed in `docs/phase-02-prototype-first-specification.md` §13 (not reclassified by this work).
- Phase 3 work (scalable generation architecture evaluation, chunking/streaming/LOD, benchmarking, stress testing, instance budgets, benchmark report) remains not authorised and not started.

## 8. WP7 conclusion

- WP1–WP6 implementation is present in the working tree and passes the agent-performed static checks recorded above.
- **WP7 cannot be marked complete/accepted on runtime evidence**: the required manual Roblox Studio self-checks and visual checks remain **NOT RUN / DEFERRED**.
- No runtime, Studio, type-check or performance PASS is claimed.
- This record is DRAFT pending Owner/Studio verification and Owner acceptance. Phase 3 remains not authorised. No Git staging/commit/push/merge/rebase or branch switch was performed.
