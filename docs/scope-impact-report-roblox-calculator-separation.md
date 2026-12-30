# Scope Impact Report — Roblox Physical/Visual Configuration vs Calculator Financial Model

> **Status: DRAFT (prepared 30 December 2026) — documentation amendment for Project Owner review.** This report records the Project Owner's 30 December 2026 scope decision and its impact on existing documentation and the proposed Phase 2. It does not mark any phase approved, started, completed or accepted. It does not amend historical M0 or Phase 1 acceptance records. This report is **documentation-only**; no Luau source, Roblox implementation, Rojo project config, calculator code, API/backend or dependency was changed.
>
> **Subsequent decision note (31 December 2026):** The Project Owner's Phase 2 entry decision record (`docs/phase-02-entry-decision-record.md`) amends the proposed field set to seven fields by replacing `panel_orientation` with independent `panel_azimuth_deg` and `panel_tilt_deg`. References below to six fields or `panel_orientation` are preserved as part of this dated 30 December 2026 report; detailed field specifications remain pending and Phase 2 remains Proposed — not authorised.

## 1. Executive summary

On 30 December 2026 the Project Owner decided that the Roblox Simulator manages **only physical/visual configuration** of the solar farm, while **all 22 financial-model parameters belong exclusively to the standalone Web Solar Investment Calculator**. Roblox must not expose, edit, calculate or manage those 22 parameters (including the former Phase 2 plan to generate a financial registry snapshot, build a financial-parameter editor and validate financial cross-field rules in Roblox).

This report:
- records the decision and its effective date without rewriting the historical M0/Phase 1 acceptance records;
- separates Roblox responsibilities (six TBD physical/visual fields, server-authoritative physical configuration, physical UI) from calculator responsibilities (all 22 financial-model parameters, authoritative Python engine, defaults/user entry, validation/prefill review, explicit confirmation, result display);
- defines the optional, user-initiated integration boundary at design level only: Roblox may send approved physical/visual configuration data as prefill candidates; the calculator validates received data, presents mapped values for review, handles missing financial inputs via its existing defaults or user entry, and requires explicit user confirmation before calculation. Receiving data never auto-executes calculation. No API/transport/backend/auth/calculator-side implementation exists or is authorised;
- amends the SRS, architecture, roadmap, development guidelines, `AGENTS.md` and `README.md` with traceable requirement dispositions;
- classifies every existing Phase 2 deliverable as `RETAIN`, `AMEND`, `REDUCE`, `DEFER`, `REMOVE` or `MOVE TO FUTURE INTEGRATION PHASE`;
- recommends a reduced Phase 2 focused only on approved physical/visual configuration work, still gated by unresolved owner decisions and separate Phase 2 authorisation.

**Outcome:** Phase 2 remains **Proposed and not authorised**. Six physical/visual field definitions remain **TBD**. M0 is still ACCEPTED and Phase 1 is still ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026); none of the deferred/NOT VERIFIED items were retested or resolved by this documentation work.

## 2. Owner decision and effective date

- **Decision:** Roblox Simulator manages only physical/visual configuration of the solar farm; all 22 financial-model parameters belong exclusively to the standalone Web Solar Investment Calculator.
- **Effective date:** 30 December 2026 (Project Owner scope decision recorded in this documentation amendment).
- **Decision consequences stated by the Owner:**
  - Roblox must not expose, edit, calculate or manage the 22 financial-model parameters.
  - Roblox may optionally send approved physical/visual configuration data to the calculator as prefill candidates.
  - The calculator validates received data, presents only approved mapped values for review, uses its existing defaults or user entry for missing financial inputs, and requires explicit user confirmation before calculation.
  - Receiving data must never automatically execute calculation; the Python financial engine remains the sole authority; both applications remain independently usable; integration remains optional and user-initiated.
  - Roblox must not silently overwrite `capacity_mwp` or financial assumptions.
  - API, backend, authentication, transport and calculator-side implementation remain future work requiring separate authorisation.
  - The six physical/visual fields (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation`, `farm_layout`) remain fully TBD for definitions, types, units, ranges, defaults and permitted values; no specifications are invented.
- **Historical record preservation:** The M0 acceptance record (`docs/phase-00-owner-acceptance.md`) and Phase 1 acceptance/verification/entry-plan records (`docs/phase-01-owner-acceptance.md`, `docs/phase-01-verification-record.md`, `docs/phase-01-entry-plan.md`) are preserved unchanged. This new decision is recorded separately with its own date and traceability in the amended documents and this report.

## 3. Previous vs approved scope

| Aspect | Previous documented scope | Approved scope (30 December 2026) |
|---|---|---|
| Roblox configuration domain | All 22 calculator registry parameters plus six separate visual/configuration fields | Only physical/visual configuration fields (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation`, `farm_layout`; definitions TBD) |
| Financial parameter registry | Simulator would generate/load a snapshot of `my-solar-invt-cal/data/defaults.toml` (schema 0.2, 22 parameters) into `src/shared/` | No financial registry snapshot/generator/loader/editor in Roblox; calculator exclusively owns and manages the 22 parameters and its registry |
| Roblox configuration UI | Display/edit all registry parameters with metadata + separate visual fields | Physical/visual configuration UI only after explicit Owner approval of all six field definitions; placeholder-only UI only with separate Owner approval and not completed functionality; no financial-parameter editor, defaults, ranges or validation |
| Shared validation | Registry ID/type/range checks plus cross-field rule `debt_tenor_years <= ppa_term_years` | Physical/visual field validation only once owner-approved; no financial-parameter/cross-field validation in Roblox |
| Handoff contract | Draft envelope carried `values` such as `capacity_mwp`, `ppa_term_years`, `debt_tenor_years` plus `visual` | Design-level physical/visual prefill-candidate contract only: Roblox physical data, approved derived values, calculator-owned financial parameters, calculator defaults/user-entered values, validation/confirmation requirements, contract version/provenance |
| Calculator responsibilities | Financial engine, validation/prefill review, explicit confirmation, result display | Unchanged, and clarified as **exclusive owner of all 22 financial-model parameters/registry/defaults** |
| Integration | Optional, user-initiated; contract design in Phase 2; API/Excel future | Unchanged in optionality/user initiation, narrowed to approved physical/visual prefill candidates only; API/backend/transport/auth/calculator-side implementation remains future work requiring separate authorisation |
| Historical acceptance | M0 accepted; Phase 1 accepted with explicit deferred items | Unchanged; new scope decision recorded separately on 30 December 2026 |

## 4. Roblox responsibilities

- Manage **only** physical/visual configuration for the six proposed fields. Their definitions, data types, units, valid ranges, defaults and permitted values/enums remain TBD until explicit Owner approval.
- Define a versioned physical/visual configuration contract/data model within the six-field gate; do not invent definitions. Until all six field definitions receive explicit Project Owner approval, physical/visual configuration editing and validation are unavailable. A placeholder-only UI may be retained only with separate Project Owner approval and does not constitute completed physical/visual configuration functionality; internal technical placeholders are design/data-model scaffolding only and do not imply automatic TBD UI display.
- Validate physical/visual configuration values against owner-approved definitions only; client feedback followed by authoritative server validation for accepted physical/visual configuration.
- Hold server-authoritative accepted physical/visual configuration state; validate/rate-limit/size-bound physical configuration remote payloads; retain last valid configuration on invalid submission; no persistence/DataStore without separate approval.
- Display physical/visual configuration information and, where present, clearly labelled mock/demo values using the exact label `DEMO DATA — NOT FINANCIAL OUTPUT`; never present mock/visual values as financial assessment results.
- Optionally derive and display a simple physical/visual value using the distinct Roblox name `derived_visual_capacity_mwp = panel_count × panel_rating_wp / 1,000,000` only after `panel_count`/`panel_rating_wp` definitions are owner-approved; optional unless the Project Owner explicitly approves it as mandatory; label it clearly as a derived visual estimate, distinct from calculator-owned `capacity_mwp` and never a financial assessment result. Any future mapping to calculator `capacity_mwp` is optional, requires separate Owner approval, and must never silently overwrite the calculator value.
- If optional future integration is separately authorised/implemented: make approved physical/visual configuration data available as prefill candidates only after explicit user action; never auto-send/background-send; never send financial-model parameters; remain usable if calculator/API is unavailable.
- Remain fully standalone within normal Roblox platform connectivity; do not depend on the calculator, calculator API or Roblox-to-calculator data transfer.

**Explicitly not Roblox responsibilities:** all 22 financial-model parameters; a financial parameter registry snapshot/generator/loader; financial-parameter editor UI; financial defaults/ranges/validation; `debt_tenor_years <= ppa_term_years` validation; financial calculations or financial assessment results; API/backend/transport/auth/calculator-side receiving/prefill/confirmation code.

## 5. Calculator responsibilities

- Remain the **exclusive owner** of all 22 financial-model parameters, defaults, ranges, units, labels, cross-field rules and authoritative parameter registry (`my-solar-invt-cal/data/defaults.toml`, schema 0.2 baseline at time of writing; baseline may evolve).
- Remain the **sole authoritative financial calculation engine** for financial modelling, cash flows, investment indicators, sensitivity, scenarios and Excel import/export; Python produces all financial results and outputs.
- Remain independently usable without Roblox or Roblox-originated data; never require Roblox to be active or data to exist.
- In any future optional integration (requiring separately approved work in `my-solar-invt-cal`):
  - validate received physical/visual prefill candidates (structure, contract version, types, ranges, permitted values) before use; reject/flag invalid data with clear errors and no silent partial application;
  - present mapped prefill candidates only where an explicitly documented and Owner-approved mapping exists;
  - handle missing financial inputs through its existing defaults or user entry;
  - distinguish physical prefill candidates from Roblox, calculator defaults, user-entered/modified values and missing/invalid financial values;
  - require explicit user review and confirmation of financial assumptions before calculation;
  - never auto-execute calculation on receipt of data or opening a prefilled view;
  - never silently overwrite `capacity_mwp` or any financial assumption; show a discrepancy/validation warning if an optional approved `derived_visual_capacity_mwp` is compared with or offered as a prefill candidate for `capacity_mwp`; any such mapping is optional and requires separate Owner approval;
  - display all financial assessment results in the web calculator; never return financial results to Roblox for display as assessment results.

## 6. Integration boundary and future flow

**Boundary:** Roblox-originated data is limited to approved physical/visual configuration data (six fields, definitions TBD) and optionally an approved `derived_visual_capacity_mwp` value. Financial-model parameters are calculator-owned and are never managed, supplied or assumed by Roblox. Any mapping of `derived_visual_capacity_mwp` to calculator `capacity_mwp` is optional, requires separate Owner approval, and must never silently overwrite the calculator value. Integration is optional, user-initiated and unimplemented.

**Future optional flow (design level only; no transport/API/backend/auth/calculator-side code exists or is authorised now):**
1. User completes physical/visual solar farm configuration in Roblox.
2. Roblox makes approved physical/visual configuration data available as prefill candidates only (no financial-model parameters; no automatic transfer).
3. User explicitly chooses to send/continue the data to the web calculator; nothing is sent automatically and the user can leave Roblox without transferring.
4. Web calculator receives and validates physical/visual prefill candidates (structure, contract version, types, ranges, permitted values); receiving data does not execute calculation.
5. Where an explicitly documented and Owner-approved mapping exists, the calculator presents mapped values as prefill candidates for user review; missing financial inputs are handled through the calculator's existing defaults or user entry; financial-model parameters remain calculator-owned; any capacity discrepancy warning is shown and `capacity_mwp`/financial assumptions are never silently overwritten.
6. Calculator presents inputs for review, distinguishing physical prefill candidates received from Roblox, calculator defaults (including missing financial inputs), user-modified values and missing/invalid values.
7. User reviews/modifies and explicitly confirms the financial assumptions.
8. Only after confirmation may the user execute the financial calculation.
9. Existing Python calculation engine produces all financial results/outputs.
10. Results are displayed in the web calculator; Roblox does not manage financial-model parameters or calculate/display financial assessment results.

**Handoff contract data categories (design level; FR-024/FR-044):**
1. physical/visual configuration data originating from Roblox (six fields TBD; approved data only);
2. derived values only if separately approved (clearly labelled derived; never authoritative financial output);
3. financial-model parameters owned exclusively by the calculator (not exposed/edited/calculated/managed by Roblox);
4. calculator defaults and user-entered values for missing financial inputs;
5. validation and explicit user-confirmation requirements;
6. contract version and data provenance.

**Versions/transport:** contract version and physical configuration contract version/provenance are recorded; mismatches detected, not guessed. Roblox does not manage a financial registry schema version. Any future transport (manual copy-paste, Excel or optional Roblox-to-web-calculator API) would adapt to the same design contract; no transport/API/backend/auth/calculator-side implementation is part of Phase 2.

## 7. SRS requirement impact table

Requirement IDs refer to `docs/MY-SOLAR-SIMULATOR-SRS.md` (§6 and §6.6). Superseded requirement wording (FR-001, FR-002, FR-005) is quoted with disposition labels for traceability. For amended requirements (including FR-003, FR-004 and FR-006–FR-010), original wording is not preserved verbatim in the current SRS; the current SRS states transparently that original wording is recoverable through Git history from the commit prior to the 30 December 2026 scope amendment, and no historical wording is reconstructed or invented here.

| Requirement ID(s) | Disposition | Impact / replacement |
|---|---|---|
| FR-001 | SUPERSEDED — moved to calculator ownership | Roblox no longer loads/manages a 22-parameter financial registry snapshot; calculator owns its registry. Replaced for Roblox by FR-042/FR-043; provenance design in FR-044. |
| FR-002 | SUPERSEDED — removed from Roblox scope | Roblox must not expose the 22 financial parameters; physical/visual configuration UI is FR-043/FR-003. |
| FR-003, FR-004 | AMENDED | Narrowed to approved physical/visual field editing/validation only; financial-parameter editing/validation is calculator-owned. |
| FR-005 | SUPERSEDED — moved to calculator | `debt_tenor_years <= ppa_term_years` is calculator-owned financial-model validation; removed from Roblox responsibility. |
| FR-006, FR-007, FR-008, FR-009, FR-010 | AMENDED | Narrowed to physical/visual ownership boundary, **optional** derived visual capacity `derived_visual_capacity_mwp` (FR-007 priority changed from Must to Should; optional unless Owner explicitly approves mandatory; conditional on approved field definitions), physical defaults/reset, physical field validation (six fields TBD) and physical/visual contract version; financial parameter responsibilities moved to calculator. Original wording for these amended requirements is recoverable through Git history (commit prior to the 30 December 2026 scope amendment); it is not preserved verbatim in the current SRS and is not reconstructed here. |
| FR-011–FR-018, FR-022, FR-023 | RETAINED | Future visual/generation/timeline/state requirements remain; physical/visual scope; no financial-parameter management. |
| FR-019, FR-020, FR-021 | RETAINED / AMENDED (minor wording) | Mock label/no financial calculation remain; FR-020 additionally prohibits exposing/editing/calculating/managing the 22 financial parameters; FR-021 scenarios are physical/visual only. |
| FR-024 | AMENDED | Handoff contract design aligned to physical/visual boundary and the six future data categories; design-only, no API/transport/backend/auth/calculator-side implementation. |
| FR-025–FR-029, FR-034–FR-041 | AMENDED / RETAINED FOR FUTURE INTEGRATION | Future optional integration requirements narrowed to approved physical/visual prefill candidates, calculator validation/presented mapped values, calculator defaults/user entry for missing financial inputs, explicit confirmation, no auto-calculation, no silent overwrite of `capacity_mwp`/financial assumptions; not Phase 2 implementation. |
| FR-030, FR-031 | AMENDED | Server authority and change isolation aligned to physical/visual ownership boundary and calculator-owned financial registry. |
| FR-032, FR-033 | RETAINED / AMENDED (minor wording) | Standalone independence preserved; calculator explicitly retains its authoritative 22-parameter financial model. |
| FR-042, FR-043, FR-044 | NEW | FR-042 physical/visual ownership boundary; FR-043 versioned physical/visual configuration contract/UI/server state (six fields TBD); FR-044 future handoff contract data categories (design only). |
| NFR-005 and acceptance criteria/assumptions | AMENDED | Remove financial-registry/financial-parameter infrastructure from Roblox code review/acceptance; physical/visual only; six field definitions remain TBD; historical scope amendment recorded. |

**SRS sections amended:** status/header scope amendment; overview/objectives; scope and out-of-scope; concepts; FR table (amendments/supersessions + §6.6 new requirements/traceability); scenarios 8.1–8.5; configuration requirements §9; integration §11–§12; NFR-005; acceptance criteria; assumptions/limitations/scope amendment history.

## 8. Document amendment inventory

| Document | Status/change | What changed | Historical preservation |
|---|---|---|---|
| `docs/MY-SOLAR-SIMULATOR-SRS.md` | Amended (0.2-draft scope amendment) | Scope decision banner, overview/objectives/scope/concepts, FR dispositions and new FR-042–FR-044 with §6.6 traceability, FR-007 optional/Should priority and `derived_visual_capacity_mwp` naming, historical wording transparency note, Phase 2 default gate, §8.1 placeholder-approval correction (editing/validation unavailable until six-field Owner approval; placeholder-only UI only with separate approval), scenarios, §9 physical/visual fields, integration, NFR-005, acceptance criteria, assumptions/history | M0/Phase 1 acceptance status unchanged; superseded FR-001/002/005 wording retained with superseded labels; amended FR original wording noted as recoverable through Git history without reconstruction |
| `docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md` | Amended | Scope banner; confirmed/proposed scope; diagrams and responsibilities tables; physical/visual configuration section replacing financial snapshot; §6 editing/validation unavailable until six-field Owner approval and placeholder-only UI gate; §7.1/§13 technical placeholders clarified as design/data-model scaffolding not automatic TBD UI; §9 design-level future handoff contract; future methods; timeline boundary; integration flow; security/testing/risks sections | M0/Phase 1 status unchanged; former financial snapshot/envelope explicitly marked superseded |
| `PROJECT-ROADMAP.md` | Amended | Scope banner/principles; M2 milestone wording; Phase 2 rewritten to physical/visual contract/validation (no financial registry snapshot/editor/validation) with default six-field gate and placeholder-only UI approval; internal technical placeholders clarified; Phases 4–7 aligned to physical/visual prefill candidates, `derived_visual_capacity_mwp` naming and calculator ownership; Phase 8 code review wording; summary table Phase 2 title | M0/Phase 1 status rows unchanged; Phases 2–8 remain Proposed |
| `AGENTS.md` | Amended | Scope decision banner; independent-app descriptions; calculator relationship/ownership; no financial registry snapshot in Roblox; physical/visual-only handoff; six-field gate and placeholder-only UI approval; client/shared technical-placeholder clarification; security/prohibited list | Existing M0/Phase 1 acceptance references unchanged |
| `README.md` | Amended | Project overview/relationship/objectives; scope amendment note with six-field gate and `derived_visual_capacity_mwp` naming; Phases 2–8 Proposed/Phase 2 not authorised; disclaimer clarifies exclusive calculator ownership and explicit user confirmation | M0/Phase 1 status text and deferred items unchanged; scope decision added separately dated 30 December 2026 |
| `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md` | Amended | Scope banner/ground rules; no financial registry metadata/values in Roblox; six-field gate and placeholder-only UI approval; folder/module guidance with technical-placeholder clarification; UI/validation/testing checklist aligned to physical/visual only; documentation consistency reminder | M0/Phase 1 deferred items/status unchanged |
| `docs/scope-impact-report-roblox-calculator-separation.md` | **Created (DRAFT)** | This 15-section impact report with decision, scope comparison, responsibilities, integration boundary, SRS impact, document inventory, Phase 2 deliverable classifications, Phase 2 recommendation, calculator implications, risks, unresolved decisions, Phase 1 deferred status, out-of-scope work | Does not modify or supersede M0/Phase 1 acceptance records |
| `docs/phase-00-owner-acceptance.md`, `docs/phase-01-owner-acceptance.md`, `docs/phase-01-verification-record.md`, `docs/phase-01-entry-plan.md` | **Unchanged** | Preserved as historical acceptance/verification/plan records | Intact; new decision recorded separately in this report and amended forward-looking docs |

**Cross-document validation:** all amended documents state that Roblox manages only physical/visual configuration; all 22 financial-model parameters are calculator-owned; Roblox does not expose/edit/calculate/manage financial parameters or load a financial registry snapshot; Python is sole financial engine; both apps remain independent; integration is optional/user-initiated and unimplemented; calculator validates/presents mapped values for review/handles missing inputs via defaults or user entry/requires explicit confirmation; receiving data never auto-executes calculation; `capacity_mwp` and financial assumptions are never silently overwritten; Roblox-generated visual capacity uses distinct `derived_visual_capacity_mwp` and is optional unless Owner explicitly approves it as mandatory; any mapping to calculator `capacity_mwp` is optional/requires separate Owner approval; six visual fields remain TBD and are the default Phase 2 blocking gate before physical validation/derived capacity/actual configuration editing, with any placeholder-only stage requiring separate Owner approval and not constituting completed physical configuration functionality; amended requirements' original wording is acknowledged as recoverable through Git history without reconstruction; M0/Phase 1 acceptance records and deferred items are intact; no Phase 2 authorisation is claimed.

## 9. Phase 2 deliverable impact and classification

The existing proposed Phase 2 content was assessed against the 30 December 2026 decision. Classification vocabulary: `RETAIN`, `AMEND`, `REDUCE`, `DEFER`, `REMOVE`, `MOVE TO FUTURE INTEGRATION PHASE`.

| # | Existing Phase 2 deliverable | Classification | Rationale and resulting scope |
|---|---|---|---|
| 1 | 22-parameter financial registry snapshot in Roblox | **REMOVE** | All 22 financial-model parameters belong exclusively to the calculator. Roblox must not load, mirror, expose, edit, calculate or manage them or a financial registry snapshot. No snapshot file/module/loader in Roblox. |
| 2 | Financial parameter editor UI | **REMOVE** | Roblox must not expose or edit the 22 financial parameters. Replaced by physical/visual configuration UI (item 6). |
| 3 | Shared validation (financial registry IDs/types/ranges/cross-field `debt_tenor_years <= ppa_term_years`) | **REDUCE** | Remove all financial-parameter and cross-field financial validation from Roblox; calculator already owns it. Retain only shared pure validation for owner-approved physical/visual fields once defined (physical validation itself is amended/reduced to physical fields only). |
| 4 | Physical/visual configuration contract (six fields TBD) | **RETAIN** | Retain as the central Phase 2 deliverable, reduced to a versioned physical/visual-only contract/data model; internal technical placeholders are design/data-model scaffolding only and do not imply automatic TBD UI display; placeholder-only UI only with separate Owner approval. No financial-model parameters/defaults/rules included; field definitions remain blocked on Owner decision gate. |
| 5 | Server-authoritative configuration state | **AMEND** | Retain server authority only for accepted **physical/visual** configuration, physical validation/rate/size limits, last-valid retention and reset once physical defaults defined; remove any financial-parameter state, defaults or validation. |
| 6 | Configuration editor UI | **AMEND** | Replace financial-parameter editor with physical/visual configuration UI integration only after explicit Owner approval of the six field definitions; read-only metadata, value-only editing, clear errors/states; no 22 financial-model parameter UI. A placeholder-only stage is optional only with separate Owner approval and does not constitute completed physical configuration functionality. |
| 7 | Handoff data contract | **AMEND** | Document a versioned physical/visual prefill-candidate contract design (design-level only) separating Roblox-originated physical data, approved derived values, calculator-owned financial parameters, calculator defaults/user-entered values, validation/confirmation requirements, contract version/provenance. No API/transport/backend/auth/calculator-side implementation. Actual transport/handoff implementation is **MOVE TO FUTURE INTEGRATION PHASE** (Phase 6/7 candidate requiring separate authorisation). |
| 8 | Automated validation tests (including financial cross-field rules) | **AMEND** | Replace financial validation tests with tests/assert-based self-checks for physical/visual contract and physical/visual validation only; no financial-parameter/cross-field validation tests in Roblox. Test framework/execution mechanism remains an owner decision. |
| 9 | Registry generation pipeline (`defaults.toml` TOML-to-Roblox snapshot generator) | **REMOVE** (from Roblox Phase 2); future calculator-side/registry work **MOVE TO FUTURE INTEGRATION PHASE** if ever needed | Roblox does not import a financial registry snapshot, so the simulator snapshot generator and provenance pipeline are removed. The calculator already owns its registry; any future handoff/registry metadata work belongs to separate approved calculator-side/future integration work, not Roblox Phase 2. |

**Additional retained/optional Phase 2 items:**
- Owner-approved physical/visual field definition decision record (six fields: definitions/types/units/ranges/defaults/permitted values) — **RETAIN** as mandatory owner-decision gate.
- Optional derived visual value `derived_visual_capacity_mwp` (`panel_count × panel_rating_wp / 1,000,000`) with clear derived visual label and distinct calculator-owned `capacity_mwp` safeguards — **RETAIN (optional; conditional on Owner-approved field definitions)**; optional unless Owner explicitly approves mandatory; not accepted as implemented before gate; any mapping to calculator `capacity_mwp` is optional, requires separate Owner approval and must never silently overwrite the calculator value; no calculator overwrite logic implemented in Roblox.
- Phase 2 verification record and ownership-boundary/source checks (no financial parameters/registry/editor/validation in Roblox) — **RETAIN**.

## 10. Revised Phase 2 recommendation

**Recommendation: Phase 2 remains `READY WITH OWNER DECISIONS REQUIRED` only for a reduced physical/visual scope, and is not authorised.** The prior readiness view is narrowed as follows:

- **Focus:** small standalone Roblox physical/visual configuration foundation — versioned physical/visual contract/data model for the six TBD fields (internal technical placeholders only), pure physical/visual validation and actual configuration UI integration only once definitions are explicitly Owner-approved, server-authoritative physical configuration state/minimal physical remote flow if required, tests/assert-based self-checks for physical/visual logic, and design-level future handoff contract documentation. A placeholder-only UI stage is only an option with separate Owner approval and does not constitute completed physical configuration functionality.
- **Removed from Phase 2:** financial registry snapshot/generator/loader, financial-parameter editor UI, financial parameter/cross-field validation, financial defaults/calculation, and any API/transport/backend/auth/calculator-side implementation.
- **Default Phase 2 entry gate:** The six physical/visual field definitions (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation`, `farm_layout`) remain **TBD**. Explicit Project Owner approval of all six field definitions is required before physical validation, optional derived visual capacity (`derived_visual_capacity_mwp`) or actual configuration editing can be implemented and accepted. A placeholder-only stage is only an option if separately approved by the Project Owner; it does not constitute completed physical configuration functionality.
- **Blocking Owner decisions before implementation/acceptance:**
  1. Explicitly approve definitions (data type, unit, valid range, default, permitted values/enums, constraints/UI caps) for all six physical/visual fields. If a placeholder-only stage is retained as an option, it requires separate Owner approval and does not constitute completed physical configuration functionality (no physical validation/derived capacity/actual configuration editing).
  2. Confirm Phase 2 authorisation, reduced scope and any tooling/test execution approach (no Luau test framework/CLI verified in this environment).
  3. Confirm whether the design-level handoff contract documentation is acceptable as Phase 2 output with no transport/API/calculator-side code.
  4. Confirm that `capacity_mwp`/financial assumption safeguards remain calculator-side only; any mapping of `derived_visual_capacity_mwp` to calculator `capacity_mwp` is optional and requires separate future Owner approval; never silently overwrite `capacity_mwp`.
  5. Confirm whether optional derived visual capacity `derived_visual_capacity_mwp` should be implemented after field definitions or explicitly approved as mandatory (default: optional).
- **Non-goals:** no financial parameter management/registry/validation in Roblox; no API/backend/auth/transport; no Phase 3 generation; no Phase 2 authorisation implied by this report.
- **Suggested Phase 2 sequence (if later authorised):** (a) explicit Owner field-definition approval decision record → (b) physical/visual contract/data model with internal technical placeholders only (placeholder-only UI only if separately Owner-approved) → (c) shared physical validation/tests → (d) UI integration for approved fields → (e) server-authoritative physical state/minimal remote flow → (f) design-level handoff contract documentation → (g) verification record with ownership-boundary checks. No implementation is approved by this report.

## 11. Future calculator-side implications

- No calculator repository changes were made or are authorised by this documentation task. `my-solar-invt-cal` remains clean/read-only baseline (22-parameter schema 0.2 registry and existing Python engine).
- Future optional integration would require separate, explicitly scoped approval in the calculator repository for physical/visual prefill-candidate receiving/validation, provenance display, prefill review UI, missing-financial-input handling via existing defaults or user entry, explicit confirmation gate and no auto-execution.
- The calculator remains the exclusive owner of the 22 financial-model parameters; it does not need to accept financial-model parameters from Roblox. Any future mapping from physical/visual fields to calculator prefill candidates must be explicitly documented and Owner-approved; panel count/rating do not currently exist in the calculator and are not assumed.
- `capacity_mwp` remains calculator-owned installed DC capacity and unchanged. If a future separately approved mapping offers Roblox's optional `derived_visual_capacity_mwp` estimate, the calculator must show discrepancy/validation warnings and must never silently overwrite `capacity_mwp` or financial assumptions.
- If a future optional API is pursued, API/transport/auth/validation/error handling/hosting/rate limiting require separate design/approval and must not make either standalone application depend on the other. Existing calculator Excel behaviour/rules remain calculator-side and unchanged.

## 12. Risks and technical considerations

- **Scope drift risk:** reintroducing a financial registry snapshot, financial-parameter editor or financial validation into Roblox would violate the Owner's separation decision. Code review must check that no 22 financial-model parameter definitions/defaults/ranges/validation or registry snapshot exist in this repository.
- **TBD field-definition risk:** without explicit Owner-approved definitions for the six physical/visual fields, physical validation, defaults, UI input constraints, actual configuration editing and optional `derived_visual_capacity_mwp` cannot be implemented or accepted; inventing specifications would be unapproved. Default position: wait for field-definition approval before those features; a placeholder-only stage requires separate Owner approval and does not constitute completed physical configuration functionality.
- **Handoff design vs implementation risk:** design-level handoff contract documentation must not drift into transport/API/backend/auth/calculator-side implementation, and must not carry financial-model parameters from Roblox.
- **Auto-calculation/overwrite risk:** any future integration must keep calculator validation, mapped prefill review, calculator defaults/user entry for missing financial inputs, explicit user confirmation and no auto-execution central; `capacity_mwp`/financial assumptions must never be silently overwritten.
- **Standalone/coupling risk:** optional integration must never make Roblox or calculator depend on the other; Roblox still requires normal Roblox platform connectivity; calculator must work without Roblox or Roblox-originated data.
- **Historical traceability risk:** prior M0/Phase 1 acceptance and Phase 1 deferred items must remain intact and must not be described as retested/passed. Superseded requirement wording (FR-001/002/005) is quoted with SUPERSEDED labels; amended requirement original wording (including FR-003, FR-004 and FR-006–FR-010) is not preserved verbatim in the current SRS and is recoverable through Git history without reconstruction.
- **Unknowns/unverified items:** six visual-field definitions; Phase 2 authorisation/scope/tooling; any future handoff mapping; API/backend/auth/transport/hosting; calculator-side receiving/prefill implementation; Luau test runner/CLI/static tools unverified; Studio runtime verification not available in this Linux agent environment.

## 13. Unresolved owner decisions (especially six visual fields)

The following decisions remain open; no specifications are invented in this documentation amendment.

| Decision area | Required Owner decision | Status |
|---|---|---|
| `panel_count` | Definition, data type/constraints (e.g. whole number), unit semantics, valid range, default, UI cap | **TBD — blocks Phase 2 physical validation/actual configuration editing/optional derived visual capacity** |
| `panel_rating_wp` | Data type, unit confirmation (Wp implied by formula), valid range, default, limits | **TBD — blocks optional `derived_visual_capacity_mwp`/physical validation** |
| `land_area_ha` | Unit/scale confirmation, data type, valid range, default | **TBD** |
| `array_spacing_m` | Definition (row spacing semantics), unit, data type, valid range, default | **TBD** |
| `panel_orientation` | Representation (e.g. azimuth/tilt or enum), data type/unit, permitted values/enums, default | **TBD** |
| `farm_layout` | Data type, permitted layout options/enum, default | **TBD** |
| Phase 2 authorisation and reduced scope | Confirm reduced physical/visual Phase 2 scope, sub-stage sequence and authorisation; placeholder-only stage (if any) requires separate Owner approval and is not completed physical configuration functionality | **Pending** |
| Tooling/testing | Confirm Luau test/assert-based self-check execution approach and any approved tooling; Phase 1 deferred static analyzer remains optional/deferred | **Pending** |
| Handoff design scope | Confirm design-level handoff contract documentation as Phase 2 output without transport/API/calculator-side code; any prefill mapping remains future approval | **Pending** |
| Future integration | API/backend/auth/transport/hosting, calculator-side receiving/prefill UI, manual copy-paste vs Excel vs API choices | **Future work requiring separate authorisation** |

## 14. Phase 1 deferred items and status

Phase 1 remains **ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026)** (`docs/phase-01-owner-acceptance.md`, `docs/phase-01-verification-record.md`). This scope amendment does **not** retest, resolve or mark any deferred item passed. Still deferred/NOT VERIFIED:

- explicit runtime cross-application independence confirmation (including web calculator without Roblox);
- full visual readback of `DEMO DATA — NOT FINANCIAL OUTPUT` and placeholder labels;
- performance benchmarks and provisional 30 FPS/2-second targets (unverified until measured in Studio and Owner-approved);
- multi-device scaling/accessibility/touch/gamepad checks;
- exact Roblox Studio version/device metadata;
- optional Luau CLI/static type-checking.

Empty/loading/integration-unavailable states and client/server remote interactions are not applicable to the current Phase 1 placeholder-only implementation and are not completed tests. Approved UI approach remains Luau code-built UI primary (Hybrid UI optional future only), with actual visual/runtime verification requiring Roblox Studio. Current implementation baseline remains the placeholder-only Phase 1 UI shell (`src/shared/Contract.luau`, `src/server/ConfigService.luau`, `src/client/...`); no real financial or physical field validation/configuration editor/generation exists.

## 15. Work outside current authorisation

The following are **not authorised** by this documentation-only scope amendment and were not performed:

- any Luau source changes, Roblox implementation, UI/physical configuration/validation/state/generation code;
- changes to `default.project.json`, `.gitignore`, Rojo configuration or dependencies;
- Phase 2 implementation/authorisation, Phase 3 generation or later phase implementation;
- financial-parameter registry snapshot/generator/editor/validation in Roblox;
- any change to `~/project/my-solar-invt-cal` (calculator repository/Python/Streamlit/registry) or its GitHub settings;
- API endpoints, backend, authentication, transport, calculator-side receiving/prefill/confirmation UI or any data transfer implementation;
- installation/upgrade of tools or dependencies;
- Git staging, commit, push, history rewrite or repository setting changes;
- changing M0/Phase 1 acceptance status or claiming deferred items passed.

**Current Git state (review snapshot):** branch `review/roblox-calculator-scope-separation-20261230` tracking `origin/review/roblox-calculator-scope-separation-20261230` at pushed commit `0fa0c22`; documentation review corrections across the amended documents and this report are unstaged/uncommitted for Owner review. No new commit/merge/push has been performed for these review corrections. Calculator repository `~/project/my-solar-invt-cal` remains unchanged. **Validation performed:** cross-document scope/keyword consistency checks across the seven documents, 15-section report completeness check, historical M0/Phase 1 record integrity check (unchanged), six visual fields marked TBD check, 22 financial parameters calculator-owned/no Roblox management check, Python sole-engine/explicit-confirmation/no-auto-calc/independent-apps check, full diff review and `git diff --check` (whitespace clean); no Luau/Studio execution or automated tests were run because no code/tooling was changed or available. No implementation occurred beyond documentation.
