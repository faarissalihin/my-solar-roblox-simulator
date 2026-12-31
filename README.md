# Roblox Solar Investment Simulator

A Roblox-based 3D visual configuration simulator developed as a supporting project for the [Solar Investment Calculator](https://github.com/faarissalihin/my-solar-invt-cal).

## Project Overview

The Roblox Solar Investment Simulator aims to provide an interactive 3D environment where users can configure, visualize and explore utility-scale solar farm projects.

The project extends the experience of the existing Solar Investment Calculator by introducing a visual configuration interface and 3D solar farm representation.

Users will be able to configure the physical/visual layout of a solar farm, generate solar panel layouts, explore physical configuration scenarios and visualize the project over its investment horizon. Roblox manages **only physical/visual configuration**; it does not expose, edit, calculate or manage the calculator's 22 financial-model parameters.

## Relationship with the Solar Investment Calculator

This repository is a supporting project for the original Solar Investment Calculator.

- **Solar Investment Calculator:** Exclusive owner of all 22 financial-model parameters and the authoritative Python calculation engine; responsible for financial modelling, investment calculations, sensitivity analysis and reporting.
- **Roblox Solar Investment Simulator:** Responsible for physical/visual configuration (seven fields — `panel_count`, `panel_rating_wp`, `land_area_ha`, `array_spacing_m`, `panel_azimuth_deg`, `panel_tilt_deg`, `farm_layout` — high-level definitions, initial defaults and Owner-accepted ranges for `panel_rating_wp`/`array_spacing_m` recorded 31 December 2026; limited 3D prototype visual scope ODR-10 and Controlled Prototype-First Gate ODR-11 recorded 31 December 2026; Prototype-First Specification ACCEPTED BY OWNER 31 December 2026 (`docs/phase-02-specification-owner-acceptance.md`), implementation not authorised; remaining detailed items Provisional/Deferred/Requires testing), 3D visualization and interactive simulation experiences.

The two applications remain independent. Roblox may optionally send approved physical/visual configuration data to the calculator as prefill candidates; the calculator validates received data, presents mapped values for review, handles missing financial inputs via its existing defaults or user entry, and requires explicit user confirmation before calculation. Receiving data never automatically executes calculation. The Python calculation engine remains the authoritative source for all financial calculations; Roblox is not intended to maintain a separate financial calculation engine or manage financial-model parameters. Any optional Roblox derived visual value uses the distinct name `derived_visual_capacity_mwp`; any mapping to calculator `capacity_mwp` is optional, requires separate Owner approval, and must never silently overwrite the calculator value.

## Project Objectives

- Develop an interactive Roblox-based solar farm physical/visual simulator.
- Provide a visual interface for solar project physical/visual configuration.
- Generate procedural 3D solar farm layouts.
- Support solar investment scenario visualization.
- Explore future optional integration with the Python-based Solar Investment Calculator (user-initiated physical prefill candidates only; API/transport/calculator-side implementation requires separate authorisation).
- Provide a visual and interactive way to understand solar investment projects.

## Development Status

**M0 — Project Documentation and Specification Baseline: ACCEPTED (30 December 2026).** The five project documents (`AGENTS.md`, `PROJECT-ROADMAP.md`, `docs/MY-SOLAR-SIMULATOR-SRS.md`, `docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md`, `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`) are accepted as the project specification baseline. See [`docs/phase-00-owner-acceptance.md`](docs/phase-00-owner-acceptance.md).

**Phase 1 — Rojo Workflow and Roblox UI Shell: ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026).** The Phase 1 acceptance record is at [`docs/phase-01-owner-acceptance.md`](docs/phase-01-owner-acceptance.md), the entry plan at [`docs/phase-01-entry-plan.md`](docs/phase-01-entry-plan.md), and verification details at [`docs/phase-01-verification-record.md`](docs/phase-01-verification-record.md). The Rojo project mapping (`default.project.json`) and Luau UI shell foundation (`src/`) pass static `rojo build`; the owner observed Rojo 7.8.1 connection, initial sync, Explorer hierarchy, Play Test, main UI, four-screen navigation, Generate placeholder message and server bootstrap output with no additional runtime errors during tested interactions. Explicitly deferred items remain **NOT VERIFIED/deferred**: runtime cross-application independence confirmation (including web calculator without Roblox), full visual label/state readback, performance benchmarks, multi-device/accessibility/touch/gamepad checks, exact Studio version/device metadata, and optional Luau analyzer. Empty/loading/integration-unavailable states and remote client/server interactions are not applicable to current Phase 1 implementation and are not completed tests. Remaining detailed physical/visual field specifications remain pending (initial defaults recorded 31 December 2026), integration with the original Solar Investment Calculator remains optional future work, the Phase 2 specification is ACCEPTED BY OWNER ([`docs/phase-02-specification-owner-acceptance.md`](docs/phase-02-specification-owner-acceptance.md)), and Phase 2 implementation is not started/authorised.

**Scope amendment — 30 December 2026 (Project Owner decision):** The Roblox Simulator manages only physical/visual configuration; all 22 financial-model parameters belong exclusively to the standalone Web Solar Investment Calculator and must not be exposed, edited, calculated or managed in Roblox. Phase 2 scope was reclassified accordingly (financial-registry snapshot, financial-parameter editor and financial-parameter validation removed from Roblox). Subsequently (31 December 2026), ODR-11 Controlled Prototype-First Gate requires configuration contract, related validation, logical panel count integrity and data safety rules clear, explicit, deterministic and testable before related implementation; clearly defined, testable, data-integrity-safe `Provisional` validation rules may be used, critical ambiguous rules must not be assumed, and separate implementation authorisation remains required. Phase 2 specification is accepted by Owner; Phase 2 implementation is not authorised; later phases remain **Proposed**. See [`docs/scope-impact-report-roblox-calculator-separation.md`](docs/scope-impact-report-roblox-calculator-separation.md). Historical M0/Phase 1 acceptance records remain unchanged.

**Phase 2 entry decision record — 31 December 2026:** High-level Owner decisions are recorded in [`docs/phase-02-entry-decision-record.md`](docs/phase-02-entry-decision-record.md), and initial simulator defaults are recorded in [`docs/phase-02-initial-defaults-owner-decision.md`](docs/phase-02-initial-defaults-owner-decision.md). A Prototype-First Specification is recorded and ACCEPTED BY OWNER (31 December 2026; [`docs/phase-02-specification-owner-acceptance.md`](docs/phase-02-specification-owner-acceptance.md)) in [`docs/phase-02-prototype-first-specification.md`](docs/phase-02-prototype-first-specification.md), including Owner-accepted ranges `panel_rating_wp = 100–1,000 Wp` and `array_spacing_m = 1.0–20.0 m`; its remaining temporary recommendations use only `Provisional`, `Deferred` or `Requires testing` and are not Owner-approved specifications. Owner decisions ODR-10 and ODR-11 are recorded in [`docs/phase-02-prototype-first-owner-decision.md`](docs/phase-02-prototype-first-owner-decision.md): ODR-10 includes only a limited 3D visual prototype subset in Phase 2 and retains remaining Phase 3 work; ODR-11 approves the Controlled Prototype-First Gate requiring configuration contract, related validation rules, logical panel count integrity and data safety rules clear, explicit, deterministic and testable before related implementation; clearly defined, testable, data-integrity-safe `Provisional` validation rules may be used for the prototype, critical ambiguous rules must not be assumed, and `Provisional` is never `Approved`. Non-critical visual details may remain `Provisional`; existing Phase 2 contract/validation/server-state/verification/handoff deliverables remain required; `derived_visual_capacity_mwp` is optional and not a mandatory prototype criterion. The original six-field proposal is amended to seven fields (`panel_orientation` replaced by independent `panel_azimuth_deg` and `panel_tilt_deg`). Initial defaults: `panel_count = 500000`, `panel_rating_wp = 550`, `land_area_ha = 400` (400 ha = 4,000,000 m² = 4 km²), `array_spacing_m = 5.0` (row pitch, not clear physical gap), `panel_azimuth_deg = 180`, `panel_tilt_deg = 15`, `farm_layout = rectangular` (standard rectangular land area with system-generated length and width). The `farm_layout` option list is approved as a closed list: `rectangular`, `land_fitted` (automatic panel layout within the land area boundary), `custom` (user determines number and position of layout blocks). These are simplified visual simulator defaults, not engineering specifications. Owner-accepted ranges `panel_rating_wp = 100–1,000 Wp` and `array_spacing_m = 1.0–20.0 m` are recorded in the Prototype-First Specification; remaining ranges, limits, precision rules, angle conventions, validation rules and constraints remain pending Owner approval or provisional/deferred/requires-testing. Placeholder-only UI is excluded from Phase 2 by default; `derived_visual_capacity_mwp` remains optional; mapping to calculator `capacity_mwp` is excluded unless separately approved; future handoff contract is documentation/design only; API/backend/auth/transport/calculator changes are outside Phase 2. Entry gate partially satisfied; Phase 2 specification is accepted by Owner, and Phase 2 implementation remains **not authorised** pending separate explicit Owner implementation authorisation.

### Local development (Phase 1)

- Local tool detected: Rojo `7.8.1` (`rojo --version`). Roblox Studio is not available/verified in this Linux agent environment; owner-observed Studio verification is recorded in [`docs/phase-01-verification-record.md`](docs/phase-01-verification-record.md) and accepted with explicit deferred items in [`docs/phase-01-owner-acceptance.md`](docs/phase-01-owner-acceptance.md).
- From the repository root, run `rojo serve default.project.json` to start the local Rojo server.
- Roblox Studio workflow: open the place in Roblox Studio, connect the Rojo plugin to the local server, verify the mapped tree (`ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayerScripts.Client`), play-test the UI shell, and record actual results. See [`docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`](docs/ROBLOX-DEVELOPMENT-GUIDELINES.md) and [`docs/phase-01-verification-record.md`](docs/phase-01-verification-record.md). Do not claim unperformed or deferred checks as verified.

## Related Project

[Solar Investment Calculator](https://github.com/faarissalihin/my-solar-invt-cal)

## Disclaimer

This project is a visual simulation and configuration tool under development. Its 3D representation does not constitute a detailed engineering, solar irradiation or physical energy simulation.

All financial calculations and outputs are performed exclusively by the designated Solar Investment Calculator engine, after explicit user confirmation in the web calculator. Roblox does not manage financial-model parameters or produce financial assessment results.

## License

See [LICENSE](LICENSE) for licensing information.
