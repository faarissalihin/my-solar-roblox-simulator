# Phase 2 Prototype-First Owner Decisions (ODR-10 and ODR-11)

> **Status: OWNER DECISIONS RECORDED — PHASE 2 REMAINS PROPOSED — NOT AUTHORISED.**
>
> **Decision date:** 31 December 2026
>
> **Decision authority:** Project Owner
>
> **Related branch:** `review/roblox-calculator-scope-separation-20261230`

## 1. Purpose

This record records two Project Owner decisions dated 31 December 2026 concerning the Phase 2 Prototype-First approach:

- **ODR-10 — Phase 2 Prototype Visual Scope Amendment**
- **ODR-11 — Controlled Prototype-First Field-Specification Gate**

These decisions are governance and scope decisions only. They do not authorise Phase 2 implementation, and Phase 2 remains **PROPOSED — NOT AUTHORISED** pending separate explicit implementation authorisation.

## 2. ODR-10 — Phase 2 Prototype Visual Scope Amendment

The Project Owner approved the inclusion of a limited **3D solar-farm visual prototype** in Phase 2 through a formally recorded scope change.

### 2.1 Included Phase 2 prototype visual scope

The included visual prototype components are limited to:

- Visual solar-farm generation based on physical/visual configuration.
- Visual display of the panel layout.
- Exploration of the solar farm using the camera.
- Regeneration of the view after valid configuration changes.

### 2.2 Phase 2/Phase 3 boundary

- This decision covers **only** the prototype visual components listed in Section 2.1.
- It does **not** transfer the whole Phase 3 scope into Phase 2.
- Phase 3 retains its remaining work, including scalable generation architecture evaluation (for example server/client execution evaluation), grouped representation refinement, spatial chunking/streaming/LOD, performance profiling and reproducible benchmarks, stress testing, instance budgets, measured frame times and the Phase 3 benchmark report.
- Phase 2 existing deliverables are **not removed or replaced** by the visual prototype scope: the versioned configuration contract, shared physical/visual validation, configuration UI, server-authoritative configuration state, tests/verification record and design-only future handoff contract remain Phase 2 deliverables.
- Basic prototype camera exploration and regeneration are included in Phase 2; Phase 3 retains scalability, performance verification and any advanced generation refinement.

## 3. ODR-11 — Controlled Prototype-First Field-Specification Gate

The Project Owner approved the use of a **Controlled Prototype-First Gate** for Phase 2 field-related work.

### 3.1 Principles

- Configuration contract, validation, logical panel count integrity and data safety rules must be clear before related implementation begins.
- Non-critical visual details may use provisional recommendations so an initial prototype can be built.
- Provisional recommendations are not Owner decisions and must not be labelled or treated as `Approved`.
- Provisional recommendations must be identified, recorded and remain changeable after the Owner reviews the prototype.
- Changes to Owner decisions, the configuration contract or data integrity still require the appropriate Owner approval.
- This gate does not remove Owner control over scope and implementation.

### 3.2 Classification discipline

Only these four statuses are used for specification decisions and recommendations:

| Status | Meaning |
|---|---|
| `Approved` | Explicitly accepted by the Owner |
| `Provisional` | Temporary recommendation for the prototype; not Owner-approved |
| `Deferred` | To be decided later |
| `Requires testing` | Cannot be confirmed without Roblox Studio testing |

### 3.3 Relationship to previous decisions and records

- All previous Owner decisions, defaults, accepted ranges and the closed `farm_layout` option list remain unchanged.
- `docs/phase-02-prototype-first-specification.md` remains `PROPOSED — FOR OWNER REVIEW`; ODR-10 and ODR-11 record the Owner-approved governance and Phase 2 scope amendment applicable to it.
- ODR-10 and ODR-11 are not implementation authorisation. A separate explicit Owner implementation authorisation remains required.
- No API, backend, authentication, transport, database or calculator repository changes are authorised.

### 3.4 ODR-11 application interpretation (documentation correction, 31 December 2026)

This interpretation applies ODR-11 consistently without reopening or changing the decision:

- Configuration contract, related validation rules, logical panel count integrity and data safety rules must be clear, explicit, deterministic and testable before related implementation begins.
- Not every visual detail needs to be a final specification before a prototype.
- `Provisional` validation rules may be used in the prototype if their behaviour is clearly defined, has testable outcomes and does not compromise data integrity.
- Critical rules that remain ambiguous must not be implemented based on assumptions.
- `Provisional` means a temporary rule defined for prototype purposes, not a vague or freely interpretable rule.
- `Provisional` is not `Approved` and remains reviewable after the Owner evaluates the prototype.

## 4. Authorisation status

Phase 2 remains **PROPOSED — NOT AUTHORISED**. This record documents Owner scope and governance decisions only and does not authorise implementation.
