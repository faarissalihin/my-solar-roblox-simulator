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

**Phase 1 — Rojo Workflow and Roblox UI Shell: AUTHORISED — ready to proceed (not started).** See the Phase 1 entry plan in [`docs/phase-01-entry-plan.md`](docs/phase-01-entry-plan.md). No application code, `default.project.json`, `src/` tree or Roblox place has been created, and Roblox Studio/Rojo synchronisation/Luau runtime have not been verified yet. Visual configuration field definitions remain TBD, and integration with the original Solar Investment Calculator remains optional future work.

## Related Project

[Solar Investment Calculator](https://github.com/faarissalihin/my-solar-invt-cal)

## Disclaimer

This project is a visual simulation and configuration tool under development. Its 3D representation does not constitute a detailed engineering, solar irradiation or physical energy simulation.

Financial calculations, when integrated, will be performed by the designated Solar Investment Calculator engine.

## License

See [LICENSE](LICENSE) for licensing information.
