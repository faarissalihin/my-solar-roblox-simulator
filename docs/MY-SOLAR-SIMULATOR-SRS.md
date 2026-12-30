# My Solar Roblox Simulator — Software Requirements Specification

> **Status: ACCEPTED — M0 baseline (30 December 2026); Phase 1 ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026).** Accepted as the project specification baseline (`docs/phase-00-owner-acceptance.md`); requirements describe intended behaviour for future approved phases. M0 acceptance is not runtime, Studio or performance validation. Phase 1 is **ACCEPTED WITH EXPLICIT DEFERRED ITEMS** (`docs/phase-01-owner-acceptance.md`); deferred/NOT VERIFIED items remain listed in `docs/phase-01-verification-record.md`; phases 2–8 remain Proposed. All TBD decisions and technical limitations remain as listed in this specification.

- Repository: <https://github.com/faarissalihin/my-solar-roblox-simulator>
- Related calculator: <https://github.com/faarissalihin/my-solar-invt-cal> (live demo: <https://my-solar-invt-cal.streamlit.app/>)
- Document version: 0.1-draft

## 1. Project overview

The project consists of **two independent applications**:

1. **My Solar Roblox Simulator** — interactive 3D visual configuration and simulation for utility-scale solar farm investments in Malaysia, built on Roblox with Luau and synchronised locally using Rojo.
2. **My Solar Investment Calculator** — web-based financial assessment (Python + Streamlit in `my-solar-invt-cal`) using the existing Python calculation engine.

Both applications MUST remain independently usable within their respective platform requirements. Roblox must work without requiring the web calculator, calculator API or Roblox-to-calculator data transfer; Roblox still requires normal Roblox platform connectivity, and offline Roblox operation is neither required nor promised. The web calculator must work without requiring Roblox or Roblox-originated data. A user may open Roblox, configure a farm and leave without using the calculator, or use the calculator directly without ever opening Roblox. Neither application requires the other to be active.

Users configure a solar farm through an interface. The simulator automatically generates a corresponding 3D environment; users never manually place individual panels. The simulator supports exploring large logical solar farm configurations while using grouped visual representations rather than one Roblox instance per logical panel.

The Python calculator remains the sole authoritative financial calculation engine. The simulator does not implement financial calculations or display financial assessment results in Luau. Integration from Roblox to the web calculator is **optional and user-initiated**; receiving data in the web calculator must not automatically execute the financial calculation.

## 2. Objectives

- Provide an interactive standalone 3D environment for configuring a solar farm visually.
- Let users configure parameters using authoritative registry metadata loaded via a pre-generated local registry snapshot (generated offline from the registry; this does not mean Roblox operates offline).
- Generate a procedural 3D solar farm layout based on visual configuration.
- Display relevant configuration information and, where present, clearly labelled mock/placeholder values (never financial assessment results in Roblox).
- Keep a clear boundary between visual simulation and financial calculation; avoid any dependency between the two applications.
- Enable an optional, user-initiated handoff from Roblox to the web calculator: receiving/validating data, approved prefill mappings, user review and explicit confirmation before the Python engine calculates and the web calculator displays results.
- Prepare for a possible future optional Roblox-to-web-calculator API without claiming it exists now or making it a prerequisite for standalone use.
- Ensure the project is maintainable, rojo-synchronised, version-controlled and safe for AI-assisted development.

## 3. Intended users

| User | Need |
|---|---|
| Solar project analysts / developers / early-stage investors | Quickly understand the physical scale and configuration of a proposed utility-scale solar farm alongside preliminary investment context. |
| Project owner / maintainer | A maintainable, documented Roblox project with clear scope and reliable release process. |
| AI coding agents / future contributors | Explicit scope, conventions, requirements and verification expectations. |

The simulator is a configuration/exploration aid, not investment, legal, tax or engineering advice, and not a bankable financial model.

## 4. Scope

### 4.1 In scope

- Standalone interactive Roblox 3D environment for solar farm visual configuration, working without web calculator/API access or Roblox-to-calculator data transfer (normal Roblox platform connectivity is still required; offline Roblox operation is neither required nor promised).
- Configuration UI displaying parameters with authoritative metadata and validation.
- Procedural generation of grouped solar farm visual representations.
- Scalable visualisation strategy (grouping, chunking/streaming, LOD, instance discipline).
- Configuration summary and demo/placeholder presentation (clearly labelled mock only; no financial assessment results in Roblox).
- Basic scenario exploration where practical and an optional illustrative accelerated project timeline (incremental enhancements, not mandatory initial deliverables).
- Consistent configuration/handoff data contract supporting optional future manual copy-paste, Excel download/upload and optional future Roblox-to-web-calculator API exchange.
- Optional user-initiated Roblox-to-web-calculator handoff: receiving and validating incoming configuration, approved prefill mapping, value provenance, user review and explicit confirmation before Python-engine calculation and web-calculator result display.
- Rojo-based local development structure, documentation and tests.
- Continued independent usability of the web calculator without Roblox.

**Initial working version priorities (lightweight, standalone):** build a basic standalone Roblox visual simulator that works without the web calculator, calculator API or Roblox-to-calculator data transfer: (1) generate a basic 3D visual representation of the solar farm from configuration, (2) display relevant configuration information, and (3) support basic scenario exploration where practical. Roblox still requires normal Roblox platform connectivity; offline Roblox operation is neither required nor promised. The simulator may use a pre-generated local registry snapshot; this does not mean Roblox operates offline. Optional handoff to the web calculator, Excel exchange and the intended future API are incremental later milestones, not prerequisites for the initial working prototype. The web calculator remains usable directly and independently; standalone Roblox shows no real financial assessment results (only clearly labelled mock/demo placeholders, if any). Avoid unnecessary architecture, infrastructure or prolonged development work.

### 4.2 Out of scope

- A second financial calculation engine in Luau (financial modelling, cash flow, IRR, NPV, LCOE, DSCR, sensitivity, tax, scenario maths) or financial assessment results displayed by Roblox.
- Requiring Roblox to have web-calculator/API access or Roblox-to-calculator data transfer, or requiring the web calculator to have Roblox data/access, for standalone use.
- Offline Roblox operation or operation without normal Roblox platform connectivity; offline Roblox operation is neither required nor promised.
- Auto-executing a financial calculation when data is received or prefilled; silently overwriting calculator financial assumptions; assuming visual configuration is sufficient for financial assessment.
- Hourly solar irradiation, weather or physical energy-generation simulation.
- One Roblox Part/Model per logical solar panel; claims that millions of individual 3D panels can be rendered efficiently.
- Batteries, C&I rooftop/NEM, merchant revenue or other calculator V2 financial scope.
- Native `.xlsx` parsing inside Roblox.
- Unrelated entertainment-game mechanics (combat, progression, gacha, pets, tycoon loops, etc.).
- Production backend, API endpoint, database or persistence unless separately approved.
- Multiplayer collaboration, persistent storage, analytics or advanced scenario management required for the initial version.
- Modifying the original calculator repository or its GitHub settings unless separately approved.
- Assuming an API endpoint, API contract or backend integration exists today.

## 5. Definitions

- **Logical solar panel count:** the configured number of panels used for scale/derivation, which may be extremely large.
- **Visual panel representation:** a grouped 3D representation standing in for many logical panels (for example an array block or row segment).
- **Roblox instance:** an actual Roblox object (Part, Model, MeshPart, etc.) in the DataModel. Rendering cost depends on instances and visual complexity, not logical panel count.
- **Parameter registry:** the original calculator's `my-solar-invt-cal/data/defaults.toml` (schema 0.2 at time of writing, 22 parameters across Plant, Energy, Revenue, CAPEX, OPEX, Financing, Economics). It remains the authoritative source of parameter definitions; the simulator uses a generated snapshot and must not assume it is current without verification.
- **Visual configuration:** simulator-specific fields describing physical layout (panel count, panel rating, land area, spacing, orientation, farm layout), separate from financial parameters.
- **Independent applications:** the Roblox simulator and the web calculator are separately usable within their respective platform requirements; neither requires the other to be active. Roblox still requires normal Roblox platform connectivity and is not required to operate offline; the web calculator requires no Roblox or Roblox-originated data.
- **Mock/demo data:** placeholder values in Roblox clearly labelled `DEMO DATA — NOT FINANCIAL OUTPUT`; never shown as calculated or as a financial assessment result.
- **Calculated data / financial assessment results:** results actually produced by the existing Python calculation engine inside the web calculator after explicit user confirmation; displayed in the web calculator, never calculated or displayed as assessment results by Roblox.
- **Optional handoff:** a user-initiated transfer of relevant configuration data from Roblox to the web calculator; no transfer happens automatically.
- **Received/prefilled values:** values supplied by Roblox to the web calculator that must be validated and distinguished from defaults, user-modified values and missing/invalid values; never silently applied as confirmed assumptions.
- **Explicit confirmation:** a deliberate user action in the web calculator reviewing and confirming financial assumptions before calculation; receiving/prefilling data must never substitute for it.
- **Accelerated visual timeline:** a short animation visually representing a multi-year project horizon; not an energy or financial simulation.
- **Data contract:** the versioned handoff configuration envelope shared by optional exchange methods (separate from financial calculation results).

## 6. Functional requirements

Priority: Must = required for release scope where the feature is approved; Should = expected but may be deferred with owner approval; Could = optional future enhancement. Phase references are to proposed phases in `PROJECT-ROADMAP.md`.

### 6.1 Parameters and configuration

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| FR-001 | The original calculator's `data/defaults.toml` remains the authoritative parameter registry. The simulator MUST load parameter definitions from a versioned snapshot generated from it, recording source version, provenance (source repository, source commit/tag), registry schema version, generation date and review date. The snapshot is not independently authoritative and must not be assumed to reflect the latest registry without verification. Parameter values, units, ranges, labels and defaults MUST NOT be hand-hardcoded in simulator logic. | Must | 2 |
| FR-002 | The simulator MUST display every parameter active in the loaded registry, grouped by category (currently Plant, Energy, Revenue, CAPEX, OPEX, Financing, Economics), showing parameter ID, name, category, unit, minimum, maximum, default, and description/notes. | Must | 2 |
| FR-003 | The user MUST normally be able to edit only the parameter value. Metadata, validation rules and category definitions MUST be read-only and application-controlled. | Must | 2 |
| FR-004 | The simulator MUST validate parameter completeness, numeric type, finiteness, integer/whole-number constraints where `kind = int`, unknown IDs and min/max ranges. Client-side feedback MUST be followed by authoritative server-side validation before a configuration is accepted. | Must | 2 |
| FR-005 | The simulator MUST enforce cross-field validation, including `debt_tenor_years <= ppa_term_years`, reporting clear field-level errors. The rule set MUST be extensible without scattering checks across UI code. | Must | 2 |
| FR-006 | The simulator MUST keep visual configuration fields (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation`, `farm_layout`) separate from financial parameter values. Visual fields MUST NOT be submitted as financial parameters unless an explicit mapping is approved and documented. | Must | 2 |
| FR-007 | **Conditional on approved visual field definitions:** once `panel_count` and `panel_rating_wp` have owner-approved data types, units, valid ranges and any applicable enums/constraints, the simulator MUST derive and display an estimated installed DC capacity using `capacity_mwp = panel_count × panel_rating_wp / 1,000,000`, labelled as derived. If the derived value differs from the financial `capacity_mwp` parameter, the simulator MUST show a warning and MUST NOT silently overwrite the financial value. Before those field definitions are approved, this derivation requirement MUST NOT be treated as implemented or accepted. | Must | 2 (after owner-decision gate) |
| FR-008 | The user MUST be able to reset parameter values to the loaded registry defaults, with confirmation where unsaved edits exist. | Should | 2 |
| FR-009 | The simulator MUST validate visual configuration separately from financial parameters using owner-approved field definitions. Before implementation, the project owner MUST approve each field's data type, unit, valid range and enums where applicable for `panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation` and `farm_layout`; until then these remain explicitly **TBD** and no final limits or enums are invented here. The validation requirement applies once those definitions are approved and MUST NOT be accepted as implemented before that owner-decision gate. | Must | 2 / 3 (after owner-decision gate) |
| FR-010 | The simulator MUST record and display which registry version/schema is active for a configuration. | Should | 2 |

### 6.2 3D visualisation and procedural generation

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| FR-011 | The user MUST be able to configure visual farm parameters and trigger automatic procedural generation of the 3D solar farm; the simulator MUST NOT require users to place individual panels. | Must | 3 |
| FR-012 | The same visual configuration MUST produce a deterministic, repeatable layout. | Must | 3 |
| FR-013 | The simulator MUST NOT create one Roblox Part/Model per logical solar panel. It MUST represent logical panels using grouped visual representations (for example grouped array blocks/rows), independent of proportional instance growth. | Must | 3 |
| FR-014 | The simulator MUST distinguish and make visible to the user: logical panel count and number of visual panel representations. Developer diagnostics SHOULD expose actual Roblox instance count. | Must | 3 |
| FR-015 | The simulation MUST use a scale strategy including spatial chunking, streaming and level of detail (LOD) appropriate to Roblox. Scalability MUST be checked using measurable benchmark observations that record, for each tested configuration, logical panel count, number of visual panel representations, actual Roblox instance count and observed frame time with device/Studio context. Approaches and limits must be verified in Roblox Studio before being presented as supported; unsupported performance claims are prohibited. | Must | 3 |
| FR-016 | The user MUST be able to navigate/inspect the generated farm with interactive camera controls, and regenerate the farm when configuration changes. | Must | 3 |
| FR-017 | For extreme configurations beyond measured budgets, the simulator MUST show a warning and/or degrade representation gracefully rather than crash or imply individual rendering of all logical panels. | Must | 3 |
| FR-018 | If generation fails, the previously valid scene/configuration MUST remain available with a clear error message. | Should | 3 |

### 6.3 Results, scenarios and accelerated timeline

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| FR-019 | Roblox configuration/demo views MUST show provenance. Any mock values in Roblox MUST always display the visible label `DEMO DATA — NOT FINANCIAL OUTPUT` and status `demo`. Roblox MUST NOT mark any result as calculated, present mock/visual values as financial assessment results, or invent financial results. Real financial assessment results are produced and displayed only by the web calculator after explicit user confirmation. | Must | 4 / 6 |
| FR-020 | The simulator MUST NOT implement financial calculations (cash flow, IRR, NPV, LCOE, DSCR, tax, sensitivity or scenario financial indicators) in Luau. Roblox may calculate/display simple visual configuration values where appropriate (e.g. derived visual DC capacity) clearly labelled visual/derived, but the existing Python engine is the sole source of financial assessment results, produced only after explicit user confirmation in the web calculator. | Must | 4 / 6 |
| FR-021 | Where practical, the user SHOULD be able to create, validate, switch and reset configurations as scenarios within a session. Side-by-side comparison is optional and may be added later; advanced scenario management is not required for the initial version. Persistence beyond a session is out of scope until separately approved. | Should | 5 |
| FR-022 | The simulator MAY provide an accelerated visual timeline for a 21-year (or configured PPA-term) horizon as an optional future enhancement, not required for the initial working prototype. If implemented, it MUST be clearly labelled as an illustrative visual animation and MUST NOT be represented as hourly solar irradiation, weather, physical energy-generation or financial simulation. It MUST NOT display financial assessment results; any numeric values are simple visual/configuration values or clearly labelled mock. | Could | 5 |
| FR-023 | The simulator MUST handle empty, loading, integration-unavailable and unimplemented states explicitly, without showing fake calculated data or invented financial results. Optional calculator/API unavailability MUST NOT break standalone Roblox use. | Must | 1 / 4 / 6 |

### 6.4 Data exchange and integration

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| FR-024 | **Handoff data contract definition (documentation/design requirement):** all optional exchange methods MUST use one versioned **handoff** data contract that separates visual configuration, approved prefill candidates, metadata/registry provenance, and value provenance/approved mapping metadata. It does not transfer financial assessment results to Roblox. Defining this contract is a Phase 2 Must design requirement; it does NOT require implementing data transfer or API development, and does NOT make optional integration a prerequisite for the basic release. Phase 2 MUST distinguish contract preparation from implementation of an actual handoff transport. | Must | 2 (contract definition only; transport implementation optional/later) |
| FR-025 | Manual copy-and-paste handoff (optional; not required for standalone Roblox) MUST emit the canonical configuration snapshot from Roblox; the web calculator MUST validate it completely before applying/prefilling, reject invalid input with errors and no partial application, and never auto-execute calculation. | Could | 6 |
| FR-026 | Excel download/upload exchange is an optional long-term incremental enhancement, not required for standalone Roblox or the initial working prototype. If implemented, it MUST use the same handoff contract and registry metadata, be processed outside Roblox (trusted processor or owner-approved external converter/web-calculator feature), validate/prefill only approved mappings, require user review/confirmation, and never auto-execute calculation. Roblox code MUST NOT claim to natively read/write `.xlsx`. | Could | 7 |
| FR-027 | If Excel import is implemented, it MUST be all-or-nothing, matching rows by parameter ID, rejecting wrong contract/registry version, missing/unknown/duplicate IDs, changed units, out-of-range values, and formulas/macros, with an approved file-size limit. Workbook formulas MUST NOT be evaluated or executed; receiving data must not run the calculation. | Could | 7 |
| FR-028 | The intended long-term integration is an optional **Roblox-to-web-calculator API** using the shared handoff contract. No API endpoint or backend currently exists; API design, authentication, validation, error handling and hosting remain future technical work. API integration MUST NOT be required for standalone use of either application; Roblox clients MUST NOT hold API credentials or call calculator APIs directly. | Could | 6 |
| FR-029 | If optional handoff/API is implemented, Roblox-side sending MUST be explicitly user-initiated (never automatic/background), use bounded timeouts and clear error/unavailable states, and leave Roblox usable if the calculator/API is unavailable. The web calculator side MUST validate incoming data before any prefill; receiving data MUST NOT auto-execute the financial calculation. | Should | 6 |
| FR-030 | The Roblox server MUST be authoritative for accepted configuration state and MUST validate/rate-limit client remote payloads. | Must | 1–3 |
| FR-031 | Simulator work MUST NOT modify the original calculator repository without separate approval; any future web-calculator receiving/prefill/confirmation UI or optional API endpoint requires its own approved work there. Registry updates enter the simulator only through an explicit versioned snapshot/generation process with recorded provenance. | Must | 2–8 |

### 6.5 Standalone operation, optional handoff validation and user confirmation

| ID | Requirement | Priority | Phase |
|---|---|---|---|
| FR-032 | **Roblox standalone:** all basic Roblox simulation functions (configuration, visualisation and configuration display) MUST work without the web calculator, calculator API or Roblox-to-calculator data transfer, and without the other application active. Roblox still requires normal Roblox platform connectivity; offline Roblox operation is neither required nor promised. A user MUST be able to open Roblox, configure a farm and leave without using the calculator. | Must | 1–3 |
| FR-033 | **Calculator standalone:** the existing web calculator MUST continue to work independently within its normal platform requirements without Roblox or Roblox-originated data; direct use and all existing behaviour remain available. Simulator work MUST NOT make the web calculator depend on Roblox, and any integration additions must be optional and separately approved. | Must | 2–8 |
| FR-034 | **Optional, user-initiated transfer:** integration is optional. Roblox makes relevant configuration data available only for transfer; the user MUST explicitly choose to send/continue to the web calculator. No automatic or background transfer may occur; not choosing to transfer must leave both applications fully usable within their normal platform requirements (Roblox still requires normal Roblox platform connectivity; offline Roblox operation is neither required nor promised). | Must | 6 |
| FR-035 | **Receiving and validating incoming configuration:** the web calculator MUST receive and validate incoming handoff data (structure, contract/registry version, types, ranges, cross-field rules) before use; invalid data MUST be rejected or clearly flagged with errors, with no silent partial application. Receiving data MUST NOT automatically execute the financial calculation. | Must | 6 |
| FR-036 | **Approved prefill mapping:** only explicitly documented and owner-approved mappings from Roblox visual/configuration fields to web-calculator inputs may prefill calculator fields. Unmapped fields remain existing calculator defaults. The calculator MUST NOT silently overwrite financial assumptions or assume visual configuration data is sufficient for a financial assessment. | Must | 2 / 6 |
| FR-037 | **Value provenance and user review:** the web calculator MUST distinguish values received from Roblox, existing calculator defaults, values entered or modified by the user, and values that remain missing or invalid. The user MUST be able to review and modify relevant financial assumptions before calculation. | Must | 6 |
| FR-038 | **Explicit confirmation:** the web calculator MUST present resulting inputs for user review, and the user MUST explicitly review and confirm the financial assumptions before calculation can execute. Only after confirmation may the user execute the calculation; receiving data or opening a prefilled view MUST NOT trigger calculation. | Must | 6 |
| FR-039 | **Calculation and result display:** after explicit user confirmation, the existing Python calculation engine MUST produce the financial results and the web calculator MUST display them. Roblox MUST NOT independently calculate or display financial assessment results in this integration flow. | Must | 6 |
| FR-040 | **Capacity consistency:** the calculator's `capacity_mwp` is installed DC capacity. If panel count and panel rating are available and derived capacity (`panel_count × panel_rating_wp / 1,000,000`) is compared with or used to prefill `capacity_mwp`, a discrepancy/validation warning MUST be shown when the values differ. `capacity_mwp` MUST NOT be silently overwritten; panel count/rating do not currently exist in the calculator and MUST NOT be assumed. | Must | 2 / 6 |
| FR-041 | **Transport-independent safety rules:** whichever optional transport is used (manual copy-paste, Excel or future API), the same handoff contract validation, approved-prefill mapping, value provenance, user review and explicit confirmation before calculation MUST apply. | Must | 6–7 |

## 7. Non-functional requirements

| ID | Requirement | Priority | Verification |
|---|---|---|---|
| NFR-001 | **Performance:** Benchmark measurements MUST be taken and recorded in Studio with device/environment context. The proposed targets of at least 30 FPS for interactive camera navigation on the default demonstration farm and at most 2 seconds for default configuration regeneration are **provisional targets only**; they MUST NOT become mandatory acceptance thresholds until benchmark results have been obtained and the project owner has approved them. | Must (measurement); provisional targets pending approval | Phase 3/8 benchmark report |
| NFR-002 | **Instance scalability:** Roblox instance count and rendering complexity MUST NOT grow proportionally with logical panel count beyond grouped representation tiers. Scalability checks MUST distinguish and record, for each tested configuration: (1) logical panel count, (2) number of visual panel representations, (3) actual Roblox instance count, and (4) observed frame time with device/Studio context. An instance budget per representation tier MUST be agreed and recorded in Phase 3; exceeding it requires redesign or explicit owner approval. No unsupported performance claims are allowed. | Must | Benchmark report; instance count inspection |
| NFR-003 | **Memory and streaming:** Repeated regenerations and basic scenario switches MUST NOT show unbounded instance/memory growth in observed benchmarks; chunking/streaming MUST be used where verified appropriate. | Should | Studio profiling/benchmark observations |
| NFR-004 | **Security:** No credentials, tokens, API keys or secrets may appear in the repository, Roblox clients or shared modules. `HttpService` calls MUST be server-side only; remote payloads MUST be type/range/size validated and rate-limited; least privilege applies. | Must | Security review; secret scan |
| NFR-005 | **Maintainability:** Luau code MUST be modular, typed where practical (`--!strict` for new modules), with pure logic separated from Roblox instance code and no hand-hardcoded registry values. | Must | Code review |
| NFR-006 | **Testability:** Shared pure logic (contract parsing, validation, layout maths) MUST have automated tests or assert-based self-checks when implementation begins; Roblox-dependent behaviour MUST have a documented manual Studio checklist. | Must | Test report |
| NFR-007 | **Reliability:** Invalid input or generation failure MUST NOT destroy the last valid configuration/scene or partially apply a rejected import. Errors MUST be reported clearly. | Must | Manual/automated checks |
| NFR-008 | **Tool compatibility:** Rojo config and Luau features MUST be verified against the installed Rojo version (7.8.1 detected at preparation time) and current Roblox Studio at implementation time; where uncertain, consult official Roblox/Rojo documentation. | Must | Phase 1 verification record |
| NFR-009 | **Accessibility and legibility:** UI text/controls MUST remain legible and operable across supported screen sizes; normal text SHOULD meet at least 4.5:1 contrast, and controls SHOULD support mouse/touch/gamepad where practical. | Should | UI review checklist |
| NFR-010 | **Privacy:** The initial scope MUST NOT collect personal data or add persistence/telemetry/DataStore use without owner approval. | Must | Design/code review |
| NFR-011 | **Observability:** Server-side errors MUST be logged without exposing secrets or sensitive data; user-facing errors MUST be clear and non-sensitive. | Should | Code review |
| NFR-012 | **Documentation consistency:** Behaviour changes MUST update the SRS, architecture, roadmap status and guidelines in the same change; assumptions and unverified claims MUST be reported. | Must | Documentation review |
| NFR-013 | **Change isolation:** The simulator runtime and ordinary simulator development workflow MUST NOT modify the original calculator repository. Separately approved and explicitly scoped work in `my-solar-invt-cal` (including any future receiving/prefill/confirmation UI or API endpoint) remains possible under its own approval. | Must | Repository check |
| NFR-014 | **Startup readiness:** The experience MAY target reaching an interactive UI shell within 10 seconds of joining on the reference device (provisional and optional; verify in Studio before relying on it; not a mandatory acceptance threshold). | Could | Studio measurement |

## 8. User workflows

### 8.1 Configure parameters and generate a farm

1. User opens the simulator and sees the configuration screen with parameters grouped by category from the loaded registry.
2. User edits only parameter values and visual configuration fields; metadata remains read-only.
3. Client gives immediate validation feedback; the server validates the submitted configuration authoritatively.
4. On valid configuration, a deterministic grouped 3D farm is generated (on the server or client side as evaluated in Phase 3); the user explores it with camera controls.
5. Where visual field definitions are owner-approved and `panel_count`/`panel_rating_wp` are available, derived DC capacity is shown as derived; if compared with or used to prefill financial `capacity_mwp`, any discrepancy/warning is flagged, not overwritten.

### 8.2 Roblox configuration summary and demo placeholders (no financial assessment results)

1. User opens the configuration summary/dashboard in Roblox.
2. Relevant configuration information (e.g. capacity, term, visual counts, derived visual capacity clearly labelled) is displayed from Roblox/local snapshot data.
3. Any mock financial-looking values are covered by the visible label `DEMO DATA — NOT FINANCIAL OUTPUT` and status `demo`; Roblox never marks a result as calculated or presents mock/visual values as a financial assessment.
4. Roblox works without the web calculator, calculator API or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation is neither required nor promised); optional integration entry points are clearly labelled/unavailable until approved and implemented, and never auto-send or auto-calculate.

### 8.3 Manage scenarios and view accelerated timeline (optional where practical)

1. User saves current configuration as a named scenario (in-session).
2. User switches (and optionally compares) scenarios; each scenario is validated.
3. If implemented, user may play an accelerated visual timeline clearly labelled illustrative only; no hourly irradiation, energy or financial simulation is implied. Timeline and side-by-side comparison are optional enhancements, not required for the initial working prototype.

### 8.4 Optional handoff to the web calculator (user-initiated; not standalone prerequisite)

1. User completes the visual solar farm configuration in Roblox.
2. Roblox makes the relevant configuration data available for transfer (e.g. a versioned configuration snapshot).
3. The user explicitly chooses to send/continue the data to the web calculator. Nothing is sent automatically; the user can leave Roblox without transferring.
4. The web calculator receives the incoming data and validates it (structure, version, types, ranges, cross-field rules). Receiving data does not execute the calculation.
5. Relevant calculator fields may be prefilled from received data only where an explicitly documented and approved mapping exists; capacity discrepancy warnings are shown where applicable and `capacity_mwp` is never silently overwritten.
6. The web calculator presents the resulting inputs for user review, distinguishing received values, existing defaults, user-modified values and missing/invalid values.
7. The user reviews/modifies the relevant financial assumptions and explicitly confirms them.
8. Only after confirmation does the user execute the financial calculation.
9. The existing Python calculation engine produces the results.
10. The results are displayed in the web calculator. Roblox does not calculate or display financial assessment results.

### 8.5 Optional handoff transports

All transports, if implemented, follow the workflow in 8.4 and the same handoff contract; they never auto-execute calculation and never become prerequisites for standalone use:
1. **Manual copy-paste (optional, proposed simple initial handoff):** Roblox provides a configuration snapshot text; user explicitly copies/pastes it into the web calculator; calculator validates, prefills approved mappings and presents for review/confirmation.
2. **Excel (optional future):** user exports/edits a template outside Roblox; trusted processor/calculator feature validates all-or-nothing and presents changes for review/confirmation before calculation.
3. **API (optional future direction):** user explicitly chooses to send from Roblox; a future optional Roblox-to-web-calculator API delivers the handoff contract; calculator validates/prefills/presents for review/confirmation before any calculation. No endpoint exists today.

## 9. Configuration requirements

- Authoritative source: original calculator `my-solar-invt-cal/data/defaults.toml` (schema 0.2, 22 parameters: Plant 2, Energy 2, Revenue 1, CAPEX 5, OPEX 6, Financing 4, Economics 2 at time of inspection). This baseline is expected to evolve; the simulator uses a generated snapshot with recorded source version, provenance, generation date and review date.
- Metadata retained per parameter: ID, name/label, category, unit, kind (`int`/`float`), minimum, maximum, default, description/note, and source/source_url from the registry.
- Only values are user-editable; metadata/validation rules are application-controlled.
- Cross-field validation: `debt_tenor_years` must not exceed `ppa_term_years` (introduced in registry schema 0.2); future cross-field rules require owner approval and shared implementation.
- Visual configuration fields are separate from financial parameters. The following decisions remain **TBD** until needed for implementation; no final limits, units, types or enums are invented in this accepted baseline:

| Proposed visual field | Intended meaning | Decision status (TBD until needed for implementation) |
|---|---|---|
| `panel_count` | Logical number of solar panels | Type/constraint (e.g. whole number), minimum, maximum and any UI cap TBD. |
| `panel_rating_wp` | Panel rating used in the derived capacity formula | Type, allowed range and limits TBD (Wp implied by the formula's 1,000,000 divisor; confirm before implementation). |
| `land_area_ha` | Land area available for the farm | Unit/scale, type and allowed range TBD. |
| `array_spacing_m` | Spacing between solar array rows | Definition, unit, type and allowed range TBD. |
| `panel_orientation` | Orientation of panels/arrays | Representation (e.g. azimuth/tilt or enum) and allowed values TBD. |
| `farm_layout` | Solar farm layout pattern | Available layout options/enum TBD. |

- Resolve each TBD decision with the project owner as an explicit owner-decision gate before Phase 2 `FR-007`/`FR-009` can be accepted as implemented; record the approved data type, unit, valid range and enums where applicable here and in the architecture document. Do not silently assume defaults.
- Derived capacity formula: `capacity_mwp = panel_count × panel_rating_wp / 1,000,000`. Once `panel_count` and `panel_rating_wp` definitions are owner-approved and the fields are available, display it as a derived visual estimate, not a replacement for the financial `capacity_mwp` parameter. If compared with or used to prefill `capacity_mwp`, show a discrepancy/validation warning when values differ; never silently overwrite the financial value.
- Do not invent new financial parameters; do not assume visual parameters are supported by the original financial model.

## 10. Visualisation requirements

- Distinguish clearly at all times: (1) logical solar panel count, (2) number of visual panel representations, (3) actual Roblox instances/rendering complexity. Scalability benchmark observations must also record (4) observed frame time with device/Studio context.
- Do not create one Part/Model per logical panel. Use grouped array representations (e.g., array blocks/rows), spatial chunking, streaming and LOD.
- Rendering limits are device- and platform-dependent and must be measured in Roblox Studio; do not claim unverified capacity for millions of individual panels. Use measured benchmark observations instead of unsupported performance claims.
- The farm must be generated automatically from configuration; users do not place panels.
- Interactive camera inspection is required; regeneration must be repeatable for identical inputs.
- An accelerated timeline, if provided, is visual only and clearly labelled as not an irradiation/energy/financial simulation.

## 11. Data exchange requirements

All optional handoff methods use one versioned handoff contract (see architecture document for the draft envelope) in the **Roblox-to-web-calculator** direction. Integration is optional; standalone Roblox and standalone web-calculator use never depend on any exchange method or Roblox-to-calculator data transfer (within their normal platform requirements; Roblox still requires normal Roblox platform connectivity and offline Roblox operation is neither required nor promised). Defining the handoff contract in Phase 2 is design work only: it does not implement a transport or API and does not make optional integration a prerequisite for the basic release. Manual copy-paste is a proposed simple future handoff candidate; Excel and the intended long-term Roblox-to-web-calculator API are optional incremental future enhancements. No method is required for the initial standalone working prototype, and no method may auto-execute the financial calculation on receipt:

| Method | Advantages | Limitations / considerations |
|---|---|---|
| Manual copy-paste (optional) | No backend/API required; user-initiated and transparent; simple early handoff candidate; easy debugging via JSON text. | Requires web-calculator receiving/prefill/review UI (separate approved work); manual effort/typing errors; must validate before prefill; user review/confirmation still required before calculation. |
| Excel download/upload (optional future) | Familiar to analysts; bulk editing; can align with existing calculator Excel conventions. | Roblox cannot natively process `.xlsx`; requires trusted processor/external converter or calculator-side feature; file size/security/version checks; formulas not evaluated; all-or-nothing validation; still requires review/confirmation and no auto-calculation. |
| Direct API (future, optional) | User-initiated handoff can be convenient; version/provenance metadata portable; existing Python engine remains authoritative in web calculator. | No endpoint/backend exists; API design/auth/validation/error handling/hosting future work; network latency/outages; secrets only server-side; contract versioning across Python/Luau; must not be a prerequisite for standalone use; never auto-calculates on receipt. |

- Do not assume API integration or backend already exists; do not invent an existing endpoint/contract.
- Do not expose API credentials or secrets to Roblox clients.
- Do not evaluate workbook formulas or create a second financial engine.
- Do not silently overwrite calculator defaults/assumptions; receiving values must be validated, provenance-labelled and reviewed/confirmed by the user before calculation.
- Optional transfer failure/unavailability must leave both standalone applications usable.

## 12. Integration requirements

- The two applications are independent within their respective platform requirements; neither requires the other to be active. Roblox still requires normal Roblox platform connectivity (offline Roblox operation is neither required nor promised); the web calculator requires no Roblox or Roblox-originated data. Optional integration must never become a prerequisite for standalone Roblox or direct web-calculator use.
- **Confirmed optional handoff flow when a user chooses to continue from Roblox to financial assessment:**
  1. User completes the visual solar farm configuration in Roblox.
  2. Roblox makes the relevant configuration data available for transfer.
  3. User explicitly chooses to send the data to the web calculator (no automatic/background transfer).
  4. Web calculator receives the incoming data and validates it; receiving never auto-executes calculation.
  5. Relevant calculator fields may be prefilled using received data only where an explicitly documented and approved mapping exists.
  6. Calculator presents the resulting inputs for user review.
  7. User explicitly reviews and confirms the financial assumptions.
  8. Only after confirmation may the user execute the financial calculation.
  9. Existing Python calculation engine produces the financial results (web calculator is the sole calculation/result-display context for this flow).
  10. Results are displayed in the web calculator.
- **Validation and provenance:** web calculator must distinguish received values, existing defaults, user-entered/modified values, and missing/invalid values; invalid incoming data is rejected/flagged with clear errors and no silent partial application or silent overwrite of assumptions.
- **Approved mapping only:** do not assume visual configuration is sufficient for financial assessment; unmapped fields remain calculator defaults; `capacity_mwp` is never silently overwritten; show discrepancy warning if panel count & rating allow derived capacity comparison.
- **Explicit confirmation:** receiving or prefilling data MUST NOT trigger calculation; calculation runs only after explicit user confirmation/review of assumptions.
- **API direction (future, optional):** intended long-term integration is an optional Roblox-to-web-calculator API using the handoff contract. No endpoint exists; API design, authentication, validation, error handling and hosting remain future technical work. If implemented, Roblox calls must be server-side only with no client secrets; web-calculator side changes require separate approval in the original repository.
- **Failure behaviour:** optional integration unavailable/error shows clear states and leaves Roblox usable; mock/visual content remains labelled; no invented financial results or fake calculated data.
- Results are displayed in the web calculator, not calculated or displayed as financial assessment results by Roblox. Mock results in Roblox retain exact label `DEMO DATA — NOT FINANCIAL OUTPUT`.

## 13. Performance expectations

- Provisional targets only (not mandatory acceptance thresholds until benchmark results are obtained and approved by the project owner): >= 30 FPS interactive camera on the reference device for the default demo farm; default configuration regeneration <= 2 seconds; optional startup readiness target (NFR-014) of an interactive UI shell within 10 seconds of join.
- Instance count must be bounded and reported; no linear instance growth with logical panel count.
- Each benchmark observation must distinguish and record: logical panel count, number of visual panel representations, actual Roblox instance count, observed frame time, and device/Studio context.
- These are provisional expectations, not verified platform limits; verify with current Roblox documentation and Studio profiling. Do not present unmeasured or remembered figures as results.

## 14. Security requirements

- No secrets/credentials/tokens in repo, clients or shared modules; server-side secret storage only.
- Data transfer to the calculator must be explicitly user-initiated; never auto-send/background transfer; optional integration unavailability must not affect standalone Roblox use.
- `HttpService` only on server (if optional API implemented); validate all responses and inputs; bound payload sizes and timeouts; no user-supplied URLs.
- Validate and rate-limit RemoteEvent/RemoteFunction calls; server authoritative for configuration state.
- Receiving/prefill web-calculator data must be validated; never silently overwrite assumptions or auto-execute calculations; distinguish received/default/user-modified/missing-invalid values.
- Excel/file processing outside Roblox with type/size/macro/formula rejection; no formula evaluation.
- No personal data collection, telemetry or persistence without owner approval.
- Follow current official Roblox security guidance; verify APIs rather than relying on memory.

## 15. Initial acceptance criteria (v0.1.0, proposed scope)

The first release is acceptable when, for the phases approved into that release:

1. Documentation (AGENTS, roadmap, SRS, architecture, guidelines) is owner-approved and consistent with implemented behaviour; known limitations and demo boundaries are documented (NFR-012).
2. Roblox Studio sync via Rojo and the basic UI shell are verified and recorded. Roblox core functions work standalone without web calculator/API access or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline Roblox operation is neither required nor promised); the web calculator remains usable without Roblox or Roblox-originated data (FR-032, FR-033).
3. Parameters are loaded from a generated registry snapshot with metadata; only values are editable; range/type/cross-field validation rejects invalid input with field-level errors; no hardcoded financial parameter constants exist; the Roblox server is authoritative for accepted configuration and validates/rate-limits remote payloads (FR-001–FR-005, FR-030, FR-031).
4. Visual config is separated from financial parameters (FR-006). Owner-decision gate: before acceptance of capacity derivation/validation as implemented, the project owner has approved data types, units, valid ranges and enums where applicable for `panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation` and `farm_layout`. After that gate, derived capacity is shown as a derived visual value with a mismatch warning; `capacity_mwp` is never silently overwritten, and visual validation uses the approved definitions (FR-007, FR-009, FR-040).
5. Procedural farm generation works from configuration, is deterministic, uses grouped representations, distinguishes logical panel count, visual representation count, actual Roblox instance count and observed frame time, and has recorded benchmark observations on the default and a stress configuration demonstrating bounded instance counts (FR-011–FR-015). Interactive camera navigation/regeneration is usable on the target device, and extreme configurations warn/degrade rather than claiming individual million-panel rendering (FR-016, FR-017). Performance targets are treated as provisional unless owner-approved after benchmarking (NFR-001, NFR-002).
6. Failed regeneration retains the last valid configuration/scene and displays a clear error; invalid input or a rejected import does not destroy the last valid configuration/scene or partially apply (FR-018, NFR-007).
7. Mock results in Roblox are visibly labelled exactly `DEMO DATA — NOT FINANCIAL OUTPUT`; no financial calculation or financial assessment results exist in Luau; Roblox never marks results as calculated; basic scenarios and optional timeline carry required clarity labels where implemented (FR-019, FR-020, FR-022).
8. Explicit empty, loading, integration-unavailable and unimplemented UI states are implemented and manually verified without fake calculated data or invented financial results (FR-023).
9. Standalone Roblox core works without calculator/API integration or Roblox-to-calculator data transfer, with normal Roblox platform connectivity (offline operation neither required nor promised); the web calculator remains usable without Roblox. If optional handoff is included in the release scope (not required), it must be user-initiated, validate incoming data and reject/flag invalid data with no silent partial application, prefill only approved mappings (unmapped fields retain calculator defaults and financial assumptions are never silently overwritten), distinguish received/default/user-modified/missing-invalid values, present inputs for review, require explicit user confirmation before the Python engine calculates, display results in the web calculator, and never auto-execute calculation on receipt; transport-independent safety rules apply to whichever optional transport is used (FR-032–FR-039, FR-041).
10. The Phase 2 handoff data contract definition (design/documentation only) separates visual configuration, approved prefill candidates, metadata and value provenance; defining the contract implements no transfer transport/API and is not a prerequisite for the basic release (FR-024).
11. Security and privacy review confirms: no secrets/credentials in repo or clients; server-side validation/rate limits; secrets/access handled with least privilege (NFR-004); and no unapproved personal data collection, telemetry or DataStore persistence (NFR-010). Safe handling of any implemented handoff/API is confirmed where in scope.
12. Code review confirms modular Luau structure, typed interfaces where practical (`--!strict` for new modules), pure logic separated from Roblox instance code, and no hardcoded business/registry parameter definitions (NFR-005).
13. Rojo configuration and Luau features are verified against the installed Rojo toolchain and current Roblox Studio, with a verification record (NFR-008).
14. Automated tests/self-checks for shared logic and manual Studio checks pass and are reported with environment details; manual checks include the lightweight standalone checklist (NFR-006).
15. The simulator runtime and ordinary simulator development workflow made no changes to the original calculator repository; any separately approved and explicitly scoped work in `my-solar-invt-cal` is tracked under its own approval (FR-031, NFR-013).

## 16. Assumptions and items requiring verification

- Rojo 7.8.1 binary presence was verified (`rojo --version`); Rojo sync with Roblox Studio was NOT tested in this environment. Normal Roblox platform connectivity/Studio environment is required for Roblox use; offline Roblox operation is neither required nor promised.
- Roblox Studio, Luau CLI, code-quality tools and automated Luau test frameworks were not verified as installed; manual Studio testing is required on the owner's machine.
- The 22-parameter schema 0.2 registry, cross-field rule and Excel import/export behaviour were inspected read-only in the local original calculator repository; the live deployment was not tested and future registry changes are expected. No web-calculator receiving/prefill/confirmation feature or optional Roblox API endpoint exists today.
- Optional Roblox-to-web-calculator API design, authentication, validation, error handling, hosting, Excel processing path, target devices and performance budgets require future owner decisions. No endpoint/backend is claimed implemented. The 30 FPS and 2-second regeneration targets are provisional until benchmark results are obtained and owner-approved.
- Visual configuration field definitions (data types, units, valid ranges and enums where applicable) for `panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation` and `farm_layout` remain TBD and require an explicit owner-decision gate before FR-007/FR-009 can be accepted as implemented; no final limits or enums are defined here.
- The server-side vs client-side visual generation decision is deferred to Phase 3 evaluation; the server remains authoritative for accepted configuration either way.
- Optional handoff mappings from visual configuration to financial inputs (including any capacity comparison/prefill) remain TBD and require explicit documentation/owner approval; visual configuration must not be assumed sufficient for financial assessment.
- Integration is optional; standalone Roblox is the initial priority and the web calculator remains independently usable. Phase 2 handoff contract preparation is design-only and does not implement transport/API; manual copy-paste, Excel and API are optional future exchange methods, not all required for the initial standalone prototype.
- This requirement baseline was accepted at M0 on 30 December 2026 (`docs/phase-00-owner-acceptance.md`). Phase 1 is accepted with explicit deferred items on 30 December 2026 (`docs/phase-01-owner-acceptance.md`); later-phase requirements remain unimplemented and require their own approval; all open TBD decisions and technical limitations remain unresolved.
