# P5-WP1 — TECHNICAL DESIGN AND DATA CONTRACT
## My Solar Roblox Simulator

**Document Date:** 2 January 2027
**Revision:** 1.0
**Work Package:** P5-WP1 — Project Save/Load Technical Design and Data Contract
**Status:** FINAL — OWNER-APPROVED DESIGN
**Owner Approval Date:** 2 January 2027
**Scope Authority:** Phase 5 Scope Revision 2 — OWNER-APPROVED
**Implementation Authority:** P5-WP1 ONLY
**P5-WP2:** NOT AUTHORISED
**P5-WP3:** NOT AUTHORISED

---

# 1. Executive Summary

This document defines the Owner-approved technical design for persistent project management in My Solar Roblox Simulator.

The feature allows a Roblox user to:

- Save named solar-farm physical configurations.
- List previously saved projects.
- Load a selected project.
- Delete an unwanted saved project.
- Retrieve saved projects in future Roblox sessions.

Each Roblox account can store a maximum of 20 projects.

The design reuses the existing seven-field PhysicalConfig model and its validation rules. Persistence is introduced as a separate server-side responsibility and does not change the visual farm generation architecture.

The storage technology is Roblox DataStoreService.

No financial or energy calculations are introduced.

---

# 2. Design Principles

The implementation must follow these principles:

1. Server-authoritative data ownership.
2. Reuse existing physical configuration definitions and validation.
3. Persistent storage separated from visual generation.
4. Atomic project collection updates where required.
5. Explicit user confirmation for replacement and deletion.
6. Safe failure behaviour.
7. No silent data loss.
8. No reliance on client-supplied ownership identifiers.
9. Minimal data storage.
10. No unrelated architectural changes.

---

# 3. Architecture

## 3.1 Existing Responsibilities

| Existing Component | Responsibility |
|---|---|
| PhysicalConfig | Seven physical configuration definitions |
| Validation | Existing physical configuration validation |
| ConfigService | Server-authoritative per-player configuration state |
| FarmBuilder | Generate solar-farm visual model |
| VisualisationScreen | Display generated farm and configuration summary |
| ConfigurationScreen | Existing configuration UI |

These existing responsibilities remain unchanged except for the added server-only atomic configuration-apply method defined below (TD-04).

## 3.2 New Responsibilities (P5-WP2 Implementation)

The following logical modules are part of the approved design. Exact filenames and integration points must be confirmed against the current repository before P5-WP2 implementation.

| Module | Responsibility |
|---|---|
| ProjectDataStore | DataStore access and persistence operations |
| ProjectService | Project ownership, validation and project-management rules |
| ProjectNameValidator | Project-name normalisation and validation |
| ProjectRemoteHandler | Controlled client/server project-management requests through a separate project RemoteFunction |
| ConfigService (server-only extension) | Add a server-only method to validate and atomically apply all seven physical configuration fields; not exposed to clients |

These are approved logical boundaries; the corresponding source files do not yet exist and must not be created under P5-WP1.

## 3.3 Architecture Flow

```text
ConfigurationScreen
        |
        | Project action
        v
Project Remote Interface
        |
        v
ProjectRemoteHandler
        |
        v
ProjectService
        |
        +---- ConfigService
        |       |
        |       +---- Current Configuration
        |
        +---- Validation
        |       |
        |       +---- PhysicalConfig
        |
        +---- ProjectDataStore
                |
                v
          DataStoreService
```

Load operation:

```text
ConfigurationScreen
        |
        v
Project Remote Interface
        |
        v
ProjectService
        |
        v
ProjectDataStore
        |
        v
Retrieve and validate saved record
        |
        v
ConfigService
        |
        v
Return successful result to client
        |
        v
Populate ConfigurationScreen
        |
        v
User explicitly selects Generate Solar Farm
```

FarmBuilder is not involved in Save, List, Load or Delete.

## 3.4 Repository Architecture Findings and Integration Constraints

Read-only inspection of the current repository (Phase 4 baseline) identified these constraints that P5-WP2 must respect:

- `ConfigService` currently exposes `init`, `ensurePlayer`, `removePlayer`, `getSnapshot` and `handleRequest`; field-update/reset helpers are private. It has no public atomic method to validate and apply a complete seven-field configuration snapshot. P5-WP2 must add a **server-only** `ConfigService` method (designated `ConfigService.applyValidatedConfig(player, config)` in this design) that validates all seven fields with `Validation.validate`, rejects invalid input without changing state, and updates the player's current configuration/revision atomically. It must not be exposed through the existing client configuration remote.
- `AppController` currently calls `regenerateVisualisation` after successful configuration load, field update and reset (`AppController.luau`). Project Load must use a separate configuration-application path that updates the server-confirmed configuration and displayed fields **without** calling `regenerateVisualisation` or replacing the currently displayed `SolarFarmVisual` model (TD-05).
- The existing `PhysicalConfigRemote` is a single server-created `RemoteFunction` with `get`, `update_field` and `reset` actions. `PhysicalConfigRemote` and its action contract remain unchanged; project Save/List/Load/Delete use a separate dedicated project `RemoteFunction` (TD-03).
- `ConfigurationScreen` currently presents the seven physical field cards inside a vertical `ScrollingFrame`. Future project-management UI must be integrated into the existing Configuration screen without breaking existing fields/validation/generation behavior.
- No `DataStoreService` persistence or project-management modules currently exist in `src/`; no generated Roblox visual objects are stored. P5-WP2 must introduce persistence as a separate server-side responsibility and must not alter `FarmBuilder`/visual generation architecture.

---

# 4. DataStore Design

## 4.1 Storage Selection

Persistence service:

`DataStoreService`

DataStore name:

`MySolarProjects_v1`

The version suffix identifies the storage schema generation.

The production and testing environments must use isolated experiences or otherwise demonstrably separate DataStore namespaces.

A published test experience is preferred for integration testing.

Studio API access must never be enabled against production data merely to facilitate development testing.

## 4.2 Key Layout

Approved key layout (TD-01: one collection key per `Player.UserId`):

`user_<Player.UserId>`

Example:

`user_123456789`

The UserId must be obtained from the authenticated server-side Player instance.

The client must never supply the owner UserId.

One key represents one user's complete saved-project collection.

## 4.3 Storage Structure

Conceptual Luau data structure:

```lua
{
    schemaVersion = 1,

    projects = {
        {
            projectId = "server-generated-guid",

            projectName = "Solar Farm 500k",

            nameKey = "solar farm 500k",

            createdAt = 1798896000000,

            updatedAt = 1798896000000,

            config = {
                panel_count = 500000,
                panel_rating_wp = 550,
                land_area_ha = 400,
                array_spacing_m = 5.0,
                panel_azimuth_deg = 180,
                panel_tilt_deg = 15,
                farm_layout = "rectangular"
            }
        }
    }
}
```

The timestamps above are illustrative only.

The actual implementation must use server-generated timestamps.

The actual project ID must be generated by the server.

No generated Roblox Model, Part, Instance, or other visual object is stored.

## 4.4 Why One Key Per User?

Advantages:

- Maximum project count can be checked atomically.
- Duplicate names can be checked within the same transaction.
- Save and Delete can update the collection without maintaining a separate index.
- List operation requires only one collection read.
- All projects belonging to one account share one ownership boundary.

The 20-project limit makes this approach proportionate to the current requirements.

Potential disadvantage:

- Each project modification rewrites the user's collection.
- Concurrent changes to the same user's collection require careful handling.
- Per-key throughput must be respected.

If actual usage demonstrates a need for separate project keys, that would require a separate design review.

## 4.5 Data Size

A project stores only:

- Project ID.
- Project name and normalised name.
- Two timestamps.
- Seven physical configuration fields.

The collection has a maximum of 20 projects.

Roblox currently documents a maximum DataStore value size of 4,194,304 bytes per key. The collection is expected to be substantially smaller, but actual encoded size should be checked during implementation.

Reference: Roblox Data Store Error Codes and Limits.

---

# 5. Project Identity and Naming

## 5.1 Project Identifier

Each project receives a server-generated GUID.

The project ID is stable and independent of its displayed name.

Reasons:

- Renaming is excluded from Phase 5 but may be considered later.
- Duplicate names must not create ambiguous project references.
- Delete and Load operations can identify a project without relying on its display name.

The project ID must not be generated or trusted from client input.

## 5.2 Approved Project Name Rules

The following project-name rules are part of the approved P5-WP1 design (TD-02):

| Property | Approved Rule |
|---|---|
| Minimum length | 1 character |
| Maximum length | 40 characters |
| Leading/trailing whitespace | Trimmed |
| Empty name after trimming | Rejected |
| Allowed characters | English letters, numbers, spaces, hyphen, underscore and parentheses |
| Duplicate handling | Case-insensitive |
| Rename | Excluded |
| Unicode names | Excluded initially |

The character limit should be enforced using a consistent server-side rule.

## 5.3 Name Normalisation

Example:

` Solar Farm A `

Normalised display name:

`Solar Farm A`

Duplicate comparison key:

`solar farm a`

The normalised name is used only for duplicate detection.

The original display name remains available to the UI.

## 5.4 Duplicate Name Handling

If the user saves a project with an existing project name:

1. The server reports a duplicate-name condition.
2. The UI identifies the existing project.
3. The user is asked to confirm replacement.
4. The user explicitly confirms or cancels.
5. The server verifies the replacement target again before writing.

A replacement must not happen merely because the client sends a duplicate name.

The replacement target must be identified using the existing server-stored project ID.

---

# 6. Project Data Contract

## 6.1 Stored Project Fields

| Field | Type | Source | Required |
|---|---|---|---|
| projectId | string | Server-generated GUID | Yes |
| projectName | string | User input, server validated | Yes |
| nameKey | string | Server-normalised name | Yes |
| createdAt | integer | Server timestamp | Yes |
| updatedAt | integer | Server timestamp | Yes |
| config.panel_count | number/integer | ConfigService | Yes |
| config.panel_rating_wp | number | ConfigService | Yes |
| config.land_area_ha | number | ConfigService | Yes |
| config.array_spacing_m | number | ConfigService | Yes |
| config.panel_azimuth_deg | number | ConfigService | Yes |
| config.panel_tilt_deg | number | ConfigService | Yes |
| config.farm_layout | string | ConfigService | Yes |

No other physical configuration fields may be introduced.

## 6.2 Schema Version

Collection schema:

`schemaVersion = 1`

Version 1 defines the initial seven-field project format.

Version policy:

- Version 1: accepted.
- Missing version: rejected as incompatible unless a separately approved legacy format is identified.
- Unknown future version: rejected safely.
- Known older version: requires an explicit tested migration.
- Invalid project record: rejected without modifying current configuration.

Migration must never silently reinterpret physical parameter values.

---

# 7. Save Contract

## 7.1 Save Source

Save uses the server-authoritative Current Configuration from ConfigService.

It does not use:

- Client-supplied owner IDs.
- Unvalidated client configuration.
- Last Generated Configuration as a substitute for Current Configuration.
- FarmBuilder output.
- Generated visual model metadata.

This means a user may save a valid configuration even if they have not generated the corresponding visual farm yet.

## 7.2 Request Structure

Client request:

```lua
{
    action = "Save",

    requestId = "client-request-id",

    projectName = "Solar Farm 500k",

    replaceProjectId = nil
}
```

The request does not contain the seven configuration values.

The server obtains the current configuration directly from ConfigService.

`replaceProjectId` is supplied only after an explicit replacement confirmation and must be validated against the user's stored project collection.

`requestId` is a correlation identifier, not an ownership credential.

## 7.3 Save Processing

1. Validate request shape and payload size.
2. Identify the authenticated Player.
3. Apply per-player request rate limits.
4. Obtain Current Configuration from ConfigService.
5. Validate using existing Validation.validate.
6. Validate project name.
7. Generate a stable project ID outside the UpdateAsync callback.
8. Execute the collection update through UpdateAsync.
9. Recheck schema, duplicate name and project count inside the update callback.
10. Save or explicitly reject.
11. Return the confirmed result.

## 7.4 Save Outcomes

Possible results:

- `SUCCESS`
- `INVALID_NAME`
- `INVALID_CONFIGURATION`
- `PROJECT_LIMIT_REACHED`
- `DUPLICATE_NAME`
- `REPLACEMENT_REQUIRED`
- `PROJECT_NOT_FOUND`
- `STORAGE_UNAVAILABLE`
- `THROTTLED`
- `OUTCOME_UNCONFIRMED`
- `INVALID_REQUEST`

The exact result envelope is defined in Section 13.

---

# 8. List Contract

## 8.1 Purpose

List retrieves the authenticated user's saved-project collection.

The client cannot request another user's collection.

## 8.2 List Data

The server returns only the information required by the UI:

- Project ID.
- Project name.
- Creation timestamp.
- Last updated timestamp.

The seven physical fields need not be returned in the list response.

The list operation must not modify saved records.

## 8.3 Empty and Error States

The UI must distinguish:

- Successful empty list.
- Successful list with projects.
- Storage unavailable.
- Request throttled.
- Invalid or incompatible collection.

An empty list must not be interpreted as proof of successful retrieval when the DataStore request failed.

---

# 9. Load Contract

## 9.1 Load Request

```lua
{
    action = "Load",

    requestId = "client-request-id",

    projectId = "server-generated-guid"
}
```

The server obtains the owner identity from the authenticated Player.

## 9.2 Load Processing

1. Validate request shape.
2. Verify Player identity.
3. Retrieve the user's project collection.
4. Locate the requested project ID.
5. Verify schema version.
6. Validate all seven configuration values.
7. Validate against the existing physical configuration rules.
8. Apply the validated configuration atomically through the server-only `ConfigService.applyValidatedConfig(player, config)` method; this method validates the complete snapshot and updates server-authoritative current configuration/revision without calling FarmBuilder or any visualisation path.
9. Return the validated configuration to the client.
10. Populate the Configuration screen through the dedicated load-apply path without calling `AppController.regenerateVisualisation`.

## 9.3 Load Behaviour

Load restores configuration only.

It must not:

- Automatically call FarmBuilder.
- Automatically generate a new visual farm.
- Replace the last successfully generated scene.
- Call `AppController.regenerateVisualisation` or any equivalent automatic regeneration path.
- Modify the saved project.
- Delete or replace another saved project.

The existing generated `SolarFarmVisual` scene remains displayed and unchanged until the user explicitly selects Generate Solar Farm.

## 9.4 Load Failure

If any validation or storage step fails:

- Current Configuration remains unchanged.
- Last successfully generated scene remains unchanged.
- The UI reports the failure.
- No partial configuration is applied.

The server should validate the complete configuration before changing ConfigService state.

---

# 10. Delete Contract

## 10.1 Delete Request

```lua
{
    action = "Delete",

    requestId = "client-request-id",

    projectId = "server-generated-guid"
}
```

## 10.2 Delete Processing

1. User selects Delete.
2. UI asks for confirmation.
3. User confirms.
4. Server validates the request.
5. Server identifies the authenticated owner.
6. Server updates the owner's collection using UpdateAsync.
7. The target project is removed if it exists.
8. Server confirms the result.

## 10.3 Delete Behaviour

Delete affects only the saved project record.

It must not:

- Delete the generated visual farm.
- Modify Current Configuration.
- Modify Last Generated Configuration.
- Affect other saved projects.
- Affect another user's data.

A failed or unconfirmed deletion must not be reported as successful.

---

# 11. Concurrency and Request Ordering

## 11.1 Main Risk

Multiple servers or overlapping requests could attempt to modify the same user's project collection.

Examples:

- Save and Delete at approximately the same time.
- Two Save requests with the same name.
- Duplicate-name replacement while another request deletes the target.
- A request retrying after a newer operation has succeeded.

## 11.2 Protection

Use two levels of protection.

**Level 1 — Per-Player Request Queue**

Within a single server:

- Serialize mutating operations for each Player.
- Avoid overlapping Save, replacement and Delete operations.
- Prevent accidental duplicate submissions from the UI.
- Keep request processing bounded.

**Level 2 — DataStore UpdateAsync**

Across servers:

- Use UpdateAsync for collection mutations.
- Perform project count checks inside the callback.
- Perform duplicate-name checks inside the callback.
- Verify replacement targets inside the callback.
- Verify Delete targets inside the callback.

The callback must be deterministic and non-yielding.

No remote calls, task.wait, or external side effects may occur inside UpdateAsync callbacks.

## 11.3 Cross-Server Concurrency

UpdateAsync is the primary protection against conflicting writes to the same user key.

The design does not depend solely on an in-memory lock because an in-memory lock cannot coordinate different Roblox servers.

If a project changes between retrieval and update, the callback must re-evaluate the current collection before applying the operation.

---

# 12. Retry, Throttling and Uncertain Outcomes

## 12.1 Error Handling

All DataStore operations must be protected using pcall.

The implementation must distinguish:

- Transient service errors.
- Throttling.
- Invalid data or request errors.
- Schema incompatibility.
- Unknown write outcomes.

## 12.2 Retry Policy

Retry policy:

- Retry only transient failures.
- Use bounded exponential backoff with jitter.
- Limit retry count.
- Do not retry invalid requests.
- Do not retry operations that cannot provide a useful result.
- Process retries in order for each user key.

A retry must not allow an older operation to overwrite a newer successful operation.

## 12.3 Uncertain Write Outcome

Roblox documents that a failed write response does not always prove the backend write did not occur.

Therefore:

- Do not blindly repeat a Save, replacement or Delete.
- Attempt a controlled follow-up verification read when appropriate.
- If the result still cannot be determined, return `OUTCOME_UNCONFIRMED`.
- Inform the user that the operation could not be confirmed.
- Do not claim that the operation definitely failed or succeeded.

The user may refresh the saved-project list to establish the current state.

## 12.4 DataStore Unavailable

When DataStore is unavailable:

- Save must not report success.
- List must not report an empty list as though retrieval succeeded.
- Load must not change Current Configuration.
- Delete must not report success.
- Existing local configuration and generated visual scene must remain intact.

---

# 13. Remote Interface Contract

## 13.1 Approved Interface

Project Save, List, Load and Delete use a separate server-side project `RemoteFunction` interface handled by ProjectRemoteHandler. The existing `PhysicalConfigRemote` and its actions (`get`, `update_field`, `reset`) remain unchanged and are not expanded for project-management operations.

The separate project remote exposes only whitelisted controlled project actions:

- Save
- List
- Load
- Delete

The implementation must not expose arbitrary server methods to the client.

## 13.2 Request Envelope

Request structure:

```lua
{
    action = "Save | List | Load | Delete",

    requestId = "request-correlation-id",

    payload = {}
}
```

Only the fields required by the selected action are accepted.

Unexpected fields should be rejected or ignored according to the final strict validation policy.

## 13.3 Response Envelope

Response structure:

```lua
{
    success = true,

    code = "SUCCESS",

    requestId = "request-correlation-id",

    data = {}
}
```

Failure response:

```lua
{
    success = false,

    code = "STORAGE_UNAVAILABLE",

    requestId = "request-correlation-id",

    message = "Unable to access saved projects."
}
```

User-facing messages should be understandable and must not expose internal DataStore details.

## 13.4 Action-Specific Payloads

| Action | Required payload |
|---|---|
| Save | projectName, optional replaceProjectId |
| List | None |
| Load | projectId |
| Delete | projectId |

No action accepts an owner UserId from the client.

## 13.5 Security Controls

The server must enforce:

- Action whitelist.
- Strict table/type validation.
- String length validation.
- Request payload size limits.
- Server-derived Player.UserId.
- Per-player rate limiting.
- Project ownership checks.
- Duplicate-name checks.
- Project count checks.
- Safe handling of concurrent requests.
- No client authority over persistent data.

---

# 14. UI Design

## 14.1 Placement

Save/Load functionality will be integrated into the existing Configuration screen.

No new main screen or Results screen is introduced.

## 14.2 Conceptual Layout

```text
CONFIGURATION

Existing seven physical configuration fields
----------------------------------------------
Project Management

[ Project Name                  ]

[ Save Project ]

Saved Projects
----------------------------------------------
Solar Farm 500k       [Load] [Delete]
Solar Farm 750k       [Load] [Delete]
Solar Farm 300k       [Load] [Delete]

Projects: 3 / 20
----------------------------------------------

[ Existing Generate Solar Farm button ]
```

This is a conceptual layout only. Exact placement, scrolling behaviour and available space must be checked against the existing UI.

## 14.3 Required UI States

- Initial loading.
- Empty project list.
- Loaded project list.
- Save in progress.
- Save successful.
- Save failed.
- Duplicate-name confirmation.
- Project-limit reached.
- Load in progress.
- Load successful.
- Load failed.
- Delete confirmation.
- Delete successful.
- Delete failed.
- DataStore unavailable.

## 14.4 UI Behaviour

- Existing configuration controls remain functional.
- Existing Generate Solar Farm action remains separate.
- Save does not automatically generate a farm.
- Load does not automatically generate a farm.
- Delete does not remove the generated farm.
- Generate button placement and behaviour must not be unintentionally changed.

---

# 15. Failure and Recovery Matrix

| Failure | Expected Behaviour |
|---|---|
| DataStore unavailable during Save | No success message; current configuration and scene retained |
| DataStore unavailable during List | Show error, not empty list |
| DataStore unavailable during Load | Current configuration and scene retained |
| DataStore unavailable during Delete | Do not report deletion success |
| Invalid saved schema | Reject record safely |
| Invalid physical values | Reject without applying partial values |
| Project count already 20 | Reject new project unless explicit replacement |
| Duplicate project name | Require explicit replacement confirmation |
| Replacement target missing | Reject replacement |
| Delete target missing | Return project-not-found result |
| Concurrent Save | Re-evaluate collection inside UpdateAsync |
| Concurrent Delete | Re-evaluate target inside UpdateAsync |
| Throttling | Bounded retry or safe failure |
| Unknown write outcome | Verify where possible; otherwise report unconfirmed |
| Player leaves during operation | Do not report success without confirmed completion |

---

# 16. Testing Design

## 16.1 T1 — Static and Automated Verification

Test coverage:

- Schema validation.
- Project-name normalisation.
- Duplicate-name detection.
- 20-project limit.
- Project ID uniqueness.
- Invalid configuration rejection.
- Invalid payload rejection.
- Unknown action rejection.
- Replacement confirmation logic.
- Delete ownership checks.
- Mock DataStore errors.
- Mock throttling.
- Failure state preservation.
- UpdateAsync callback determinism.

Mocks are not proof of real DataStore persistence.

## 16.2 T2 — Roblox Studio

Test coverage:

- Configuration screen integration.
- Save/List/Load/Delete user workflow.
- Server/client remote communication.
- DataStore integration using a dedicated published test experience.
- Persistence across separate Studio sessions.
- Maximum 20 projects.
- Duplicate-name replacement.
- Delete confirmation.
- Storage failure handling.
- Generated scene preservation following unsuccessful operations.

Studio API Services must be configured for the test experience only.

The test environment must not accidentally access production project data.

## 16.3 T3 — Standalone Roblox Player

The Owner currently has Roblox Studio but not the standalone Roblox Player application.

**T3 status: DEFERRED — UNVERIFIED (not PASSED).**

Therefore:

- Standalone Player testing is not a Phase 5 prerequisite and is deferred.
- T3 remains `UNVERIFIED` in Phase 5 verification and closure reporting; it must never be recorded as `PASSED`.
- Player-specific behaviour that cannot be verified in Studio must be identified.
- No report may claim standalone Player verification without actual evidence.

## 16.4 Testing Evidence

Evidence should include:

- Test case ID.
- Expected outcome.
- Actual outcome.
- PASS/FAIL/NOT TESTED.
- Relevant Studio Output.
- Screenshots where useful.
- Environment used.
- Any deferred limitation.

---

# 17. Implementation File Impact — Future P5-WP2 Planning Only

The following are candidate areas for later implementation review. They are not an approved file modification list.

| Area | Potential Change |
|---|---|
| Server services | Add persistence and project-management services |
| Server remote handling | Add controlled project-management request interface |
| Client controllers | Integrate project-management UI actions |
| Configuration screen | Add Save/Load/List/Delete UI |
| Self-checks | Add targeted project-management tests |

Exact file paths and dependencies must be confirmed by read-only repository inspection before P5-WP2 is authorised.

No existing source file is authorised for modification under this document.

---

# 18. Risks and Mitigations

| Risk | Mitigation |
|---|---|
| DataStore unavailable | Safe failure and preserve local state |
| Concurrent modifications | UpdateAsync and per-player queue |
| Client impersonation | Server-derived UserId |
| Invalid stored data | Schema and physical validation |
| Accidental overwrite | Explicit confirmation |
| Accidental deletion | Confirmation and server verification |
| Stale list data | Controlled refresh/read strategy |
| Excessive requests | Rate limiting and bounded retries |
| Production test data corruption | Separate test experience |
| UI complexity | Existing Configuration screen only |
| Future schema changes | Explicit versioning and migration policy |

---

# 19. Owner-Approved Design Decisions (TD-01–TD-06)

**Owner acceptance date:** 2 January 2027. The Project Owner approved the following six official technical decisions as the P5-WP1 design.

| ID | Official Approved Decision |
|---|---|
| TD-01 | **One DataStore collection key per `Player.UserId`:** each user's saved-project collection is stored under `user_<Player.UserId>` using the server-derived authenticated UserId. One key holds up to 20 projects; keys and data are isolated per user. |
| TD-02 | **Project naming:** project names are 1–40 characters (after trimming) with case-insensitive uniqueness within the same user's collection; duplicate names require explicit user replacement confirmation. Allowed-character rules and normalisation in Sections 5.2–5.4 apply. Rename remains excluded. |
| TD-03 | **Separate project RemoteFunction:** project Save/List/Load/Delete use a separate dedicated server-side project `RemoteFunction` interface with whitelisted action/payload validation, rate limiting and server-side ownership checks. `PhysicalConfigRemote` and its existing actions remain unchanged. |
| TD-04 | **Server-only atomic ConfigService method:** add a server-only method, designated `ConfigService.applyValidatedConfig(player, config)`, to validate all seven physical configuration fields using `Validation.validate` and apply the complete configuration atomically to the server-authoritative per-player current configuration (including revision update). It is not exposed to clients and rejects invalid input without changing state. |
| TD-05 | **Load restores configuration only:** Load populates the seven configuration fields/current configuration through the dedicated load-apply path and must not call `AppController.regenerateVisualisation`, generate a new farm, or replace the currently displayed `SolarFarmVisual` scene. The user must explicitly select Generate Solar Farm to regenerate the visual. |
| TD-06 | **Standalone Roblox Player testing deferred:** T3 standalone Roblox Player verification is deferred and remains **`UNVERIFIED`** (never `PASSED`). T1 static/automated and T2 Roblox Studio verification remain the available evidence levels; any closure report must explicitly record T3 as deferred/unverified. |

Other design details in Sections 3–17 (DataStore name `MySolarProjects_v1`, server-generated GUID, schema version 1, 20-project limit, server-authoritative Current Configuration save source, UpdateAsync concurrency/retry rules, failure handling, UI placement on Configuration screen, security controls and T1/T2 test design) remain part of the approved Phase 5 design and are consistent with TD-01–TD-06.

---

# 20. P5-WP1 Deliverables

P5-WP1 deliverables are completed by this final design:

1. DataStore structure is documented.
2. Project data schema is documented.
3. Project ownership rules are documented.
4. Save/List/Load/Delete contracts are documented.
5. Server/client security requirements are documented.
6. Concurrency and retry handling are documented.
7. Failure behaviour is documented.
8. UI placement and workflows are documented.
9. Testing strategy is documented.
10. Official technical decisions TD-01–TD-06 are recorded and Owner-approved.
11. The design has been checked against the existing repository architecture without modifying implementation files; integration constraints are recorded in Section 3.4.

---

# 21. Governance

This document is the Owner-approved P5-WP1 technical design (owner approval recorded 2 January 2027). It does not authorise:

- P5-WP2 implementation.
- P5-WP3 testing or acceptance.
- Source-code modifications.
- Roblox Studio implementation testing.
- Git staging, committing or pushing.
- Branch switching, merging or release.
- Changes to Phase 3 or Phase 4 implementation.
- Changes to the approved Phase 5 scope.

Any implementation must wait for explicit Owner authorisation.

---

# 22. Final Status

**P5-WP1:** FINAL — OWNER-APPROVED DESIGN (2 January 2027)

**Phase 5 Scope:** OWNER-APPROVED — REVISION 2

**T3 Standalone Roblox Player Testing:** DEFERRED — UNVERIFIED (not PASSED)

**P5-WP2:** NOT AUTHORISED

**P5-WP3:** NOT AUTHORISED

**Code Changes:** NOT PERFORMED

**Implementation Tests:** NOT PERFORMED

**Git Operations:** NOT PERFORMED

**END OF P5-WP1 TECHNICAL DESIGN AND DATA CONTRACT — REVISION 1.0**
