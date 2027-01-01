# Phase 2 Handoff Record — WP7 Verification and Deferred Issues

> **Status: DRAFT — HANDOFF PENDING OWNER/STUDIO VERIFICATION (31 December 2026).** WP1–WP6 implementation is present as **uncommitted working-tree changes** (not a release or deployment) and agent-performed static checks passed as recorded in `docs/phase-02-verification-record.md`. No commit or push has been performed; the Rojo build is a static packaging check only. Manual Roblox Studio self-checks and visual/runtime verification have **not** been executed and remain **NOT RUN / DEFERRED**. WP7 and Phase 2 are not marked accepted here. Phase 3 is not authorised.

## 1. What is being handed off

- **Phase 2 implementation (WP1–WP6):**
  - WP1 physical/visual contract (`src/shared/PhysicalConfig.luau`)
  - WP2 shared validation + self-check (`src/shared/Validation.luau`, `src/shared/ValidationSelfCheck.luau`)
  - WP3 server-authoritative state + remote contract + self-check (`src/server/ConfigService.luau`, `src/server/ConfigServiceSelfCheck.luau`, `src/server/init.server.luau`, `src/shared/ConfigRemote.luau`)
  - WP4 configuration UI + integration + self-check (`src/client/ui/screens/ConfigurationScreen.luau`, `src/client/ui/screens/ConfigurationScreenSelfCheck.luau`, `src/client/ui/AppView.luau`, `src/client/controllers/AppController.luau`, `src/shared/Contract.luau`)
  - WP5 exact layout math + self-check (`src/shared/LayoutMath.luau`, `src/shared/LayoutMathSelfCheck.luau`)
  - WP6 limited 3D visual prototype + atomic scene replacement (`src/client/FarmBuilder.luau`, `src/client/CameraController.luau`, `src/client/FarmBuilderSelfCheck.luau`, `src/client/ui/screens/VisualisationScreen.luau`, client integration in `AppView`/`AppController`)
- **WP7 verification and documentation:**
  - `docs/phase-02-verification-record.md` — consolidated WP1–WP6 static checks, Studio self-check procedure, actual results and deferred items
  - `docs/phase-02-handoff-contract.md` — design-only future physical/visual handoff contract
  - `docs/phase-02-handoff-record.md` — this handoff record and deferred issue list

## 2. Verification evidence actually obtained

| Evidence | Actual result |
|---|---|
| Rojo project JSON validity | PASS (static) |
| Rojo static build (`rojo build default.project.json -o /tmp/opencode/wp7-verification-build.rbxlx`) | PASS (static packaging only); all expected scripts/modules present in built XML |
| Forbidden-term/financial-parameter/API/DataStore/secret scan in `src` + `default.project.json` | PASS (static) — no matches |
| Calculator repo unchanged (`~/project/my-solar-invt-cal`) | PASS — clean working tree, HEAD `18a34b0` |
| Mock label `DEMO DATA — NOT FINANCIAL OUTPUT` present in Contract | Present |
| No generated `.rbxl*`/`.env*` artifacts in repository | PASS |
| `git diff --check` | PASS |
| Luau `--!strict` static analyzer | NOT RUN — tool unavailable |
| Manual Lua/Luau `assert()` self-checks in Roblox Studio (5 modules) | **NOT RUN / DEFERRED** |
| Visual rendering, camera controls, regeneration and rejection retention in Studio | **NOT RUN / DEFERRED** |
| Performance/frame/instance-count/stress verification | **NOT RUN / DEFERRED** |

Full command details and results are in `docs/phase-02-verification-record.md` §4–§5.

## 3. Integration and scope compliance summary

- Roblox manages only the seven approved physical/visual fields; no calculator-owned financial parameter, financial registry/snapshot, financial calculation or financial result display exists in `src`.
- No API/backend/auth/transport/calculator-side code, `DataStore`, `HttpService`, analytics or telemetry exists in `src`; calculator repository untouched.
- Only one server-created `RemoteFunction` exists; payload shape, player validity, server validation and operational rate limiting are implemented.
- Grouped visual generation is used; no per-panel instance loop found. Code-derived estimate for the Owner default configuration (not a Studio runtime measurement): `500,000` logical panels; `177` grouped visual row Parts; `1` land boundary Part; `1` Model container (included in `FarmBuilder` metadata `instanceCount = #model:GetDescendants() + 1`); estimated total `179` model-tree instances.
- `derived_visual_capacity_mwp` is not implemented (optional, not a mandatory prototype criterion) and is not mapped to `capacity_mwp`.
- Phase 3 scope (scalable generation evaluation, chunking/streaming/LOD, stress testing, benchmark report) is not implemented or claimed.

## 4. Deferred issues list

| ID | Category | Item | Impact / status | Next action |
|---|---|---|---|---|
| WP7-D1 | Runtime verification | Manual Roblox Studio execution of all five self-check modules | Runtime verification **NOT RUN / DEFERRED**; no runtime PASS claimed | Owner/Studio run using procedure in `docs/phase-02-verification-record.md` §3; record actual output |
| WP7-D2 | Runtime verification | Studio visual verification (farm display, camera orbit/zoom/reset, regeneration, invalid-change retention) | **NOT RUN / DEFERRED** | Manual Studio check after sync/Play Test |
| WP7-D6 | Runtime verification | Full runtime calculator-independence check (static evidence only; no calculator/API code exists) | **STATIC ONLY; runtime NOT VERIFIED** | Explicit standalone check in Studio and calculator-without-Roblox check |
| WP7-D3 | Tooling verification | Luau static type check (`--!strict`) | **NOT RUN** — `luau`/analyzer unavailable in agent environment | Run analyzer where available if Owner requires |
| WP7-D4 | Future testing | Performance and scalability testing (generation time, frame time, instance counts, practical custom-block limits, grouping suitability) | **NOT VERIFIED / DEFERRED** — `Requires testing`; no performance claim | Future Owner-approved testing scope only; **does not authorise Phase 3 automatically** (Phase 3 remains not authorised) |
| WP7-D5 | Future testing | Multi-device scaling, readability/contrast/accessibility, touch/gamepad | **NOT VERIFIED / DEFERRED** | Future manual testing |
| WP7-D7 | Known implementation limitation | Core custom layout calculation implemented; UI block authoring deferred. `custom` can be selected but no UI block editor exists, so UI submission rejects with `MissingCustomBlocks` and retains last valid scene/config | Known implementation limitation; custom layout is not a finished UI feature | Separate approved scope change if Owner wants custom-block UI |
| WP7-D8 | Known implementation limitation | Stale Phase 1 labels (`Contract.PHASE_LABEL`, unused/placeholder `Contract.Placeholder` strings, Results/Scenarios `NOT IMPLEMENTED — PHASE 1 PLACEHOLDER` status text) | Minor cosmetic inconsistency with Phase 2 UI | Minor cleanup with Owner approval; does not affect runtime logic |
| WP7-D9 | Known implementation limitation | Approximate camera rollback on mid-install failure (restores scene/info label/distance, not exact previous azimuth/elevation) | Low-impact edge case in `VisualisationScreen.setFarm()` | Refine if camera failure path matters |
| WP7-D10 | Optional feature | `derived_visual_capacity_mwp` not implemented | Optional; not a mandatory prototype criterion; never mapped to `capacity_mwp` | Only if Owner requests optional implementation |
| WP7-D11 | Future Owner decisions / excluded scope | Final (non-provisional) field definitions/ranges/rules; persistence/reload/cross-session semantics; optional calculator handoff implementation | `Provisional`/`Deferred`/outside Phase 2; not reclassified by WP7 | Owner decisions / later authorised phases |

**Note:** WP7-D4 is recorded only as future testing; it is **not** a mandate or automatic authorisation to start Phase 3. Phase 3 remains not authorised until a separate explicit Owner authorisation.

Phase 1 deferred items (`docs/phase-01-verification-record.md`) remain deferred and are not reclassified as passed.

## 5. Handoff instructions / next gate

1. Owner/Studio syncs or builds the project and starts Play Test.
2. Execute the server and client self-check snippets in `docs/phase-02-verification-record.md` §3; record exact passed/failed results and Output errors.
3. Perform manual visual/prototype checks (WP7-D2) and record observations with actual evidence.
4. Update `docs/phase-02-verification-record.md` with actual runtime results; failures must be recorded and resolved before any PASS claim.
5. Owner records WP7 / Phase 2 verification acceptance decision; Phase 3 remains not authorised until a separate explicit Owner authorisation (WP7-D4 does not trigger Phase 3).
6. Design-only handoff contract (`docs/phase-02-handoff-contract.md`) is available for future review; it authorises no API/transport/calculator work.

## 6. Repository and Git state

- Branch unchanged: `review/roblox-calculator-scope-separation-20261230`, HEAD `9446234`.
- WP1–WP6 source changes remain uncommitted in the working tree; WP7 adds the three documentation files listed above. This is **uncommitted implementation**, not a release or deployment.
- No staging, commit, push, merge, rebase or branch switch was performed.
- The Rojo build is a static packaging check only; runtime verification remains pending.
- No generated build artifacts were written into the repository.
- No dependency, tooling or testing framework was added.
- The Web Solar Investment Calculator repository remains unchanged.
- No application source behaviour was changed by WP7.
