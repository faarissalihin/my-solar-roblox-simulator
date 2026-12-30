# Roblox Solar Investment Simulator

A Roblox-based 3D visual configuration simulator developed as a supporting project for the [Solar Investment Calculator](https://github.com/faarissalihin/my-solar-invt-cal).

## Project Overview

The Roblox Solar Investment Simulator aims to provide an interactive 3D environment where users can configure, visualize and explore utility-scale solar farm projects.

The project extends the experience of the existing Solar Investment Calculator by introducing a visual configuration interface and 3D solar farm representation.

Users will be able to configure solar farm parameters, generate solar panel layouts, explore project scenarios and visualize the project over its investment horizon.

## Relationship with the Solar Investment Calculator

This repository is a supporting project for the original Solar Investment Calculator.

- **Solar Investment Calculator:** Responsible for financial modelling, investment calculations, sensitivity analysis and reporting.
- **Roblox Solar Investment Simulator:** Responsible for 3D visualization, project configuration and interactive simulation experiences.

The Python calculation engine remains the authoritative source for financial calculations. Roblox is not intended to maintain a separate financial calculation engine.

## Project Objectives

- Develop an interactive Roblox-based solar farm simulator.
- Provide a visual interface for solar project configuration.
- Generate procedural 3D solar farm layouts.
- Support solar investment scenario visualization.
- Explore future integration with the Python-based Solar Investment Calculator.
- Provide a visual and interactive way to understand solar investment projects.

## Development Status

**M0 — Project Documentation and Specification Baseline: ACCEPTED (30 December 2026).** The five project documents (`AGENTS.md`, `PROJECT-ROADMAP.md`, `docs/MY-SOLAR-SIMULATOR-SRS.md`, `docs/MY-SOLAR-SIMULATOR-ARCHITECTURE.md`, `docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`) are accepted as the project specification baseline. See [`docs/phase-00-owner-acceptance.md`](docs/phase-00-owner-acceptance.md).

**Phase 1 — Rojo Workflow and Roblox UI Shell: ACCEPTED WITH EXPLICIT DEFERRED ITEMS (30 December 2026).** The Phase 1 acceptance record is at [`docs/phase-01-owner-acceptance.md`](docs/phase-01-owner-acceptance.md), the entry plan at [`docs/phase-01-entry-plan.md`](docs/phase-01-entry-plan.md), and verification details at [`docs/phase-01-verification-record.md`](docs/phase-01-verification-record.md). The Rojo project mapping (`default.project.json`) and Luau UI shell foundation (`src/`) pass static `rojo build`; the owner observed Rojo 7.8.1 connection, initial sync, Explorer hierarchy, Play Test, main UI, four-screen navigation, Generate placeholder message and server bootstrap output with no additional runtime errors during tested interactions. Explicitly deferred items remain **NOT VERIFIED/deferred**: runtime cross-application independence confirmation (including web calculator without Roblox), full visual label/state readback, performance benchmarks, multi-device/accessibility/touch/gamepad checks, exact Studio version/device metadata, and optional Luau analyzer. Empty/loading/integration-unavailable states and remote client/server interactions are not applicable to current Phase 1 implementation and are not completed tests. Visual configuration field definitions remain TBD, integration with the original Solar Investment Calculator remains optional future work, and Phase 2 is not started/authorised.

### Local development (Phase 1)

- Local tool detected: Rojo `7.8.1` (`rojo --version`). Roblox Studio is not available/verified in this Linux agent environment; owner-observed Studio verification is recorded in [`docs/phase-01-verification-record.md`](docs/phase-01-verification-record.md) and accepted with explicit deferred items in [`docs/phase-01-owner-acceptance.md`](docs/phase-01-owner-acceptance.md).
- From the repository root, run `rojo serve default.project.json` to start the local Rojo server.
- Roblox Studio workflow: open the place in Roblox Studio, connect the Rojo plugin to the local server, verify the mapped tree (`ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayerScripts.Client`), play-test the UI shell, and record actual results. See [`docs/ROBLOX-DEVELOPMENT-GUIDELINES.md`](docs/ROBLOX-DEVELOPMENT-GUIDELINES.md) and [`docs/phase-01-verification-record.md`](docs/phase-01-verification-record.md). Do not claim unperformed or deferred checks as verified.

## Related Project

[Solar Investment Calculator](https://github.com/faarissalihin/my-solar-invt-cal)

## Disclaimer

This project is a visual simulation and configuration tool under development. Its 3D representation does not constitute a detailed engineering, solar irradiation or physical energy simulation.

Financial calculations, when integrated, will be performed by the designated Solar Investment Calculator engine.

## License

See [LICENSE](LICENSE) for licensing information.
