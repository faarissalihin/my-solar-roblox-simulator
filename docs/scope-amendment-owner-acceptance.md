# Scope Amendment — Project Owner Acceptance Record

> **Status: ACCEPTED — 31 December 2026.**

## Identification

- **Project:** My Solar Roblox Simulator
- **Repository:** `~/project/my-solar-roblox-simulator` (<https://github.com/faarissalihin/my-solar-roblox-simulator>)
- **Package:** Roblox/Calculator scope-separation documentation amendment and review corrections
- **Review branch:** `review/roblox-calculator-scope-separation-20261230`
- **Decision date:** 31 December 2026
- **Decision authority:** Project Owner
- **Official decision:** **ACCEPTED** — all documentation changes made to date in the review package are accepted.
- **Recorded by:** Project Owner decision recorded in the project workflow on 31 December 2026. No signature or individual name is fabricated in this record.

## Accepted scope

The Project Owner accepts the documentation-only scope amendment package comprising the following seven documents, with the accepted changes maintained as their content:

1. `docs/MY-SOLAR-SIMULATOR-SRS.md`
2. `docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md`
3. `PROJECT-ROADMAP.md`
4. `AGENTS.md`
5. `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`
6. `README.md`
7. `docs/scope-impact-report-roblox-calculator-separation.md`

The accepted package records and applies the Project Owner's 30 December 2026 scope decision and subsequent review corrections, including:

- Roblox Simulator manages **only physical/visual configuration** of the solar farm; all **22 financial-model parameters belong exclusively to the standalone Web Solar Investment Calculator** and must not be exposed, edited, calculated or managed in Roblox.
- Python remains the **sole authoritative financial calculation engine**; both applications remain independently usable; integration remains optional, user-initiated and unimplemented; API/backend/transport/auth/calculator-side implementation requires separate future authorisation.
- Optional future handoff is limited to approved physical/visual configuration data (and optionally approved derived values) as prefill candidates; the calculator validates received data, presents only approved mapped values for review, handles missing financial inputs through its existing defaults or user entry, and requires explicit user confirmation before calculation; receiving data never auto-executes calculation; `capacity_mwp` and financial assumptions are never silently overwritten.
- Roblox-derived visual capacity uses the distinct name `derived_visual_capacity_mwp`; FR-007 is optional with Priority **Should** unless the Project Owner explicitly approves it as mandatory; any mapping to calculator `capacity_mwp` is optional, requires separate Owner approval, and must never silently overwrite the calculator value.
- Requirement historical traceability is transparent: superseded FR-001/FR-002/FR-005 wording remains quoted with superseded disposition; original wording for amended requirements (including FR-003, FR-004 and FR-006–FR-010) is not reconstructed and is recoverable through Git history from the commit prior to the 30 December 2026 scope amendment.
- Six physical/visual field definitions (`panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_orientation`, `farm_layout`) remain **TBD** and require explicit Project Owner approval before physical validation, optional `derived_visual_capacity_mwp` or actual configuration editing can be implemented/accepted.
- The Phase 2 default entry gate applies consistently across all seven documents: a placeholder-only UI/stage requires separate Project Owner approval, does not constitute completed physical/visual configuration functionality, and internal technical placeholders are design/data-model scaffolding only—they do not mean a TBD placeholder UI is displayed automatically.
- Phase 2 deliverables are classified in the scope-impact report (`RETAIN`, `AMEND`, `REDUCE`, `DEFER`, `REMOVE`, `MOVE TO FUTURE INTEGRATION PHASE`); financial registry snapshot/editor/financial validation infrastructure is removed from Roblox scope; the future handoff contract remains design-level only.

## Basis of decision

Acceptance follows the document review and cross-document verification completed on the review branch, including:

- Owner review of the documentation findings and corrections, including SRS FR-007 priority/optional status, requirement historical traceability, `derived_visual_capacity_mwp` naming, Phase 2 entry gate consistency, SRS §8.1 placeholder-approval correction, and technical-placeholder clarifications.
- Consistency verification across the seven documents confirming the shared scope boundaries, responsible parties, six-field TBD status, Phase 2 gate and ownership rules.
- `git diff --check` whitespace validation (clean).
- Confirmation that no Luau source, `default.project.json`, `.gitignore`, calculator repository, API/backend or dependency changes were made; historical M0/Phase 1 acceptance records remain unchanged.

## Status and authority restrictions

- **Phase 2 remains Proposed and Not Authorised.** This acceptance accepts the scope-amendment documentation package only; it does not approve, start or authorise Phase 2 or any implementation.
- The six physical/visual field definitions remain TBD; no specifications/defaults/ranges/enums are invented by this acceptance.
- M0 remains ACCEPTED and Phase 1 remains ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026); deferred/NOT VERIFIED Phase 1 items remain not retested/passed by this documentation acceptance.
- Historical M0/Phase 1 acceptance, verification and entry-plan records remain unchanged.
- No calculator repository changes are authorised or made; `~/project/my-solar-invt-cal` remains unchanged.
- No staging, commit, merge or push is authorised or performed by this record; instructions for staging, commit and push of the review branch require separate Project Owner direction.
- This acceptance record is the new eighth document recording the decision; the seven accepted documents above remain the accepted package content.
