# Phase 1 — Project Owner Acceptance Record

> **Status: ACCEPTED WITH EXPLICIT DEFERRED ITEMS — 30 December 2026.**

## Identification

- **Project:** My Solar Roblox Simulator
- **Repository:** `~/project/my-solar-roblox-simulator` (<https://github.com/faarissalihin/my-solar-roblox-simulator>)
- **Phase:** Phase 1 — Project Foundation and UI Shell (Rojo Workflow and Roblox UI Shell)
- **Milestone:** End of Phase 1 (M1 gate: Rojo workflow verified in Studio and navigable standalone UI shell exists)
- **Decision date:** 30 December 2026
- **Decision authority:** Project Owner
- **Official decision:** **ACCEPTED WITH EXPLICIT DEFERRED ITEMS**
- **Recorded by:** Project Owner decision recorded in the project workflow on 30 December 2026. No signature or individual name is fabricated in this record.

## Basis of decision

The acceptance is based on:

1. **Owner-observed Roblox Studio testing recorded 30 December 2026** (`docs/phase-01-verification-record.md:20–41`).
2. **Agent-performed static checks and source inspection** (`docs/phase-01-verification-record.md:43–59`).
3. **Completed Phase 1 Acceptance Criteria Classification Review**, which recommended `READY FOR OWNER ACCEPTANCE WITH EXPLICIT DEFERRED ITEMS`.
4. The accepted M0 documentation baseline (`docs/phase-00-owner-acceptance.md`) and the Phase 1 entry plan (`docs/phase-01-entry-plan.md`).

## Accepted outcomes

The Project Owner accepts the following Phase 1 outcomes, based on the recorded evidence:

- Rojo `7.8.1` synchronisation into Roblox Studio via `localhost:34872`, with initial sync accepted for `MySolarRobloxSimulator`.
- Expected project hierarchy and bootstrap structure confirmed: `ReplicatedStorage > Shared > Contract`; `ServerScriptService > Server > ConfigService`; `StarterPlayer > StarterPlayerScripts > Client`; `Server`/`Client` objects contain their respective bootstrap source and child modules consistent with Rojo folder-init conventions.
- Server bootstrap execution confirmed via Script > Output message: `[My Solar Roblox Simulator] Phase 1 — Project Foundation server bootstrap: placeholder (revision 0)`.
- Client application rendering confirmed: main application UI appeared.
- Navigation across Configuration, Visualisation, Results and Scenarios worked.
- Generate Solar Farm placeholder behaviour confirmed: displayed `Generate Solar Farm is a placeholder in Phase 1. Solar farm generation is not implemented.`
- No additional Output messages or runtime errors observed after navigation and the Generate placeholder interaction during the tested interactions.
- No financial calculations or actual solar farm generation were implemented or observed in Phase 1; placeholder/demo indications remain clearly separate from real functionality.

## Explicit deferred items (NOT VERIFIED or deferred)

The following remain explicitly deferred and **NOT VERIFIED**; this acceptance does not mean they have passed, and they must not be represented as completed or verified tests:

1. **Explicit runtime cross-application independence confirmation**, including direct confirmation that the web calculator works without Roblox. Architectural/static evidence is recorded separately (standalone architecture, no calculator/API/network calls in simulator source, calculator repository unchanged at `18a34b0`); the owner Studio run occurred over a mobile hotspot without calculator/API configured or mentioned. Do not describe the full criterion as runtime-tested unless such a test is actually performed.
2. **Full visual readback of `DEMO DATA — NOT FINANCIAL OUTPUT` and all relevant placeholder/unimplemented labels.** Static source contains the exact label and placeholder/unimplemented text; owner observed UI/navigation and the exact Generate placeholder message, but did not enumerate every label/state visually.
3. **Performance benchmarks**, including the provisional 30 FPS and 2-second regeneration targets. These remain unmeasured and provisional; they are not mandatory Phase 1 acceptance thresholds.
4. **Multi-device scaling, accessibility and touch/gamepad compatibility.** These are NFR-009 Should/future UI-quality items, not mandatory Phase 1 acceptance requirements.
5. **Exact Roblox Studio version and device/OS metadata**, if available. Not supplied in the owner report and not invented; may be appended to the verification record later.
6. **Optional separate Luau CLI/static type-checking.** No separate Luau CLI/analyzer was available or required for Phase 1; owner-observed Play Test showed no runtime errors during tested interactions.

## Not applicable to current Phase 1 implementation (not completed tests)

The following have no corresponding Phase 1 implementation/data flow and must not be described as completed tests:

- **Empty/loading/integration-unavailable states** with no corresponding Phase 1 data flow (no asynchronous/list loading or integration/API paths exist in Phase 1; placeholder/unimplemented states are present).
- **Client/server remote interactions**, since no remote communication (`RemoteEvent`/`RemoteFunction`) has been implemented; only the server bootstrap Output was observed.

## Scope and authority restrictions

- Phase 1 acceptance does **not** mean all deferred tests have passed; deferred items remain NOT VERIFIED/deferred as listed above.
- Solar farm generation is **not implemented**; Generate Solar Farm is a placeholder only.
- Financial calculations and calculator API/backend integration **do not exist**; the existing Python calculator remains the sole financial calculation authority for future optional integration.
- No technical implementation or configuration changes are made by this acceptance record.
- The original calculator repository (`~/project/my-solar-invt-cal`) was not modified and is not authorised for modification by this acceptance without separate approval.
- **Phase 2 is not started and not authorised by this acceptance.** Phase 2 requires separate planning and explicit Project Owner authorisation.
- All existing TBD decisions and future-phase boundaries remain unresolved and unchanged, including visual field definitions/owner-decision gate, prefill mappings, Phase 3 generation-side decision, optional integration/API design/auth/hosting/Excel path, and target devices/performance approvals.
- Current Phase 1 status is accepted with explicit deferred items; later phases (Phases 2–8) remain **Proposed**.
