# P5-WP3 — T2 LIVE DATASTORE VERIFICATION PROCEDURE
## My Solar Roblox Simulator

**Document Date:** 3 January 2027
**Revision:** 1.0
**Work Package:** P5-WP3 — Targeted Verification (T2 DataStore)
**Status:** PROPOSED — AWAITING OWNER REVIEW / EXECUTION AUTHORIZATION
**Target Experience:** My Solar Roblox Simulator - T2 TEST
**GameId:** `10799212942`
**PlaceId:** `104093452032223`
**T3 Status:** DEFERRED — UNVERIFIED

---

# 1. Purpose and Boundaries

This document prepares the next live T2 DataStore verification for Owner review before execution.

It is **not** execution evidence. No live T2 DataStore test has been run as part of preparing this procedure. P5-WP3 remains not accepted or closed.

Rules for execution:

- Use only the isolated published T2 TEST experience above.
- Do not use mocks for T2 evidence.
- Do not touch the production experience or production DataStore.
- Do not enable or change API access without Owner approval.
- Do not modify source code, project configuration or published code unless a defect is found and separately approved.
- Do not run Git operations.
- Do not claim T2 PASS without actual screenshots, Output logs and observed UI/DataStore results.
- Two-account isolation is designed below but **must not be executed yet**; it requires separate prerequisites and authorization.

---

# 2. Confirmed Implementation Contract

Read-only source inspection confirms:

| Item | Confirmed value |
|---|---|
| DataStore name | `MySolarProjects_v1` (`src/server/ProjectDataStore.luau:9`) |
| Per-user key format | `user_<Player.UserId>` (`ProjectDataStore.KeyPrefix = "user_"`, `ProjectDataStore.userKey`) |
| Owner identity source | Server-side `Player.UserId`; never accepted from client request payload |
| Schema version | `1` |
| Max saved projects | `20` per account |
| Stored record fields | `projectId`, `projectName`, `nameKey`, `createdAt`, `updatedAt`, `config` with exactly the seven physical fields |
| Remote interface | Separate `ProjectRemote`; actions `Save`, `List`, `Load`, `Delete`; existing `PhysicalConfigRemote` unchanged |
| Collection mutations | `DataStoreService` `UpdateAsync`; reads via `GetAsync` with bounded retry/backoff |
| Duplicate handling | Case-insensitive duplicate requires explicit replacement confirmation; server rechecks inside update |
| Load behaviour | Applies seven fields only through server-only `ConfigService.applyValidatedConfig`; no automatic farm regeneration |
| Delete behaviour | Removes only selected saved record; does not change configuration or visual scene |

---

# 3. T2 Environment Preconditions

## 3.1 Owner-Confirmed State

Owner has confirmed:

- New published experience **My Solar Roblox Simulator - T2 TEST** exists.
- GameId `10799212942`, PlaceId `104093452032223`.
- Rojo 7.8.1 successfully connected in **Edit mode**.
- Latest project code synced and published to T2 TEST.
- **Enable Studio Access to API Services** is enabled for T2 TEST.
- No setup errors reported.

Read-only StudioMCP inspection confirms the open Studio session is in **Edit** mode with:

- `placeId = 104093452032223`
- `universeId = 10799212942`
- `persistedToCloud = true`

## 3.2 Preflight Checks Before Any T2 Test

1. Confirm Owner authorization to execute T2 live DataStore verification.
2. Confirm Studio is open on **My Solar Roblox Simulator - T2 TEST** and no production experience is open.
3. Confirm Studio is in **Edit** mode before connecting Rojo; do not attempt Rojo Connect from Play mode.
4. Confirm **Game Settings → Security → Enable Studio Access to API Services** is enabled for T2 TEST (Owner-checked UI).
5. Confirm published code includes the current P5-WP2 implementation.
6. Confirm test account is the approved T2 test account and record its `Player.UserId` once Play starts.
7. Confirm T2 baseline project list for that account. A new T2 key is expected to be empty. If records already exist, stop and record them; do not delete or overwrite unknown existing data.
8. Capture evidence folder naming (screenshots, Studio Output text, timestamps, account UserId, project names, place/game IDs). Do not capture secrets or credentials.
9. Do not enable mocks or temporary server harness scripts for T2 evidence.
10. Do not publish or save changes to the place during data testing.

---

# 4. Exact Studio UI Workflow

All UI actions are on the existing **Configuration** screen. Project management is below the seven field cards inside the same vertical `ScrollingFrame`.

## 4.1 Navigation and Controls

1. Start **Play** from T2 TEST in Studio.
2. Wait for configuration to load and the farm to generate.
3. In the Configuration screen, move the mouse over the scrolling area and scroll down to **Project Management**.
4. Confirm controls exist:
   - `ProjectNameInput` — project name input.
   - `Save Project` button.
   - `Refresh` button.
   - `ProjectStatus` label.
   - `ProjectConfirmation` panel with action button (`Replace` or `Delete`) and `Cancel`.
   - Saved-project rows with `Load` and `Delete`.
   - `ProjectCount`: `Projects: N / 20`.
   - Empty list label: `No saved projects yet.`
5. `Generate Solar Farm` remains fixed in the bottom action bar outside the scroll area.

## 4.2 Save Workflow

1. Enter a unique test name in `ProjectNameInput`, for example:
   `T2 Persist A`
2. Click `Save Project`.
3. Expected UI:
   - Project status briefly: `Saving project...`
   - On success: `Project saved.`
   - Main status: `Project saved.`
   - Saved-project list refreshes; row `T2 Persist A` appears; count increments.
4. Expected Output: no Rojo/DataStore/script error. Successful Save does not print a server success message.

## 4.3 List Workflow

1. Click `Refresh`.
2. Expected UI:
   - `Loading saved projects...` then `Saved projects loaded.`
   - Rows and `Projects: N / 20` match the server's stored collection.
3. A storage failure must show an error, not a successful empty list.

## 4.4 Load Workflow

1. Click `Load` on the target row.
2. Expected UI:
   - Project status: `Loading project...` then `Project loaded.`
   - Main status: `Project loaded. Select Generate Solar Farm to update the visualisation.`
   - All seven configuration fields show the saved project values.
3. Expected behaviour:
   - Displayed visual farm remains the previously generated scene until `Generate Solar Farm` is explicitly clicked.
   - Saved project record is unchanged by Load.

## 4.5 Delete Workflow

1. Click `Delete` on the target row.
2. Expected confirmation:
   - `Delete "<name>"? This cannot be undone.`
   - Buttons `Delete` and `Cancel`.
3. Click `Cancel` to verify no deletion; repeat and click `Delete` to delete.
4. Expected UI on confirmed delete:
   - `Deleting project...` then `Project deleted.`
   - Main status: `Project deleted.`
   - Row disappears and count decrements.
5. Current configuration and visual farm must remain unchanged.

## 4.6 Duplicate / Replacement Workflow (Optional Live T2 Check)

1. Save a project name that already exists for the same account.
2. Expected:
   - Project/main status: `Project name already exists. Confirm replacement or cancel.`
   - Confirmation label: `Replace "<existing>"? The existing saved project will be overwritten.`
   - Buttons `Replace` and `Cancel`.
3. `Cancel` must leave the record unchanged.
4. Repeat Save and click `Replace`; same project ID is updated, `projects` count stays unchanged, `updatedAt` changes.

---

# 5. Planned T2 Test Cases

## 5.1 T2-01 — Live Save and List (Session 1)

Precondition: T2 baseline list is empty for the test account.

1. Record test account `Player.UserId` from server context (or Server Output command bar) and expected key `user_<UserId>`.
2. Set a distinct valid Configuration B through the existing seven fields, for example:
   - `panel_count = 300000`
   - `panel_rating_wp = 700`
   - `land_area_ha = 300`
   - `array_spacing_m = 7.5`
   - `panel_azimuth_deg = 120`
   - `panel_tilt_deg = 25`
   - `farm_layout = land_fitted`
3. Apply each field through the existing UI (or verify via Reload/state) and record resulting values.
4. Ensure **no generated model is required** for Save; Save uses `ConfigService.getSnapshot(player)`.
5. Save project `T2 Persist A`.
6. Expect row `T2 Persist A`, count `Projects: 1 / 20`, status `Project saved.`; capture screenshot and Output.
7. Click `Refresh`; row remains and count remains 1.
8. Optional read-only server-context verification (only if Server command bar context is available):
   - Read `DataStoreService:GetDataStore("MySolarProjects_v1"):GetAsync("user_<UserId>")`.
   - Confirm `schemaVersion == 1`, one project record, `projectName == "T2 Persist A"`, `nameKey == "t2 persist a"`, and exactly seven config fields matching Configuration B.
   - This step is read-only; do not use `SetAsync`/`UpdateAsync`/`RemoveAsync` directly.
9. Capture screenshot of row and Output. Stop Play completely.

## 5.2 T2-02 — Persistence Across Play Sessions / List and Load (Session 2)

1. Start a **new Play** session (new server) on the same T2 TEST place.
2. Wait for initial configuration and project List to finish.
3. Expect `Saved projects loaded.`, `T2 Persist A` visible, `Projects: 1 / 20`; no `StudioAccessToApisNotAllowed` and no DataStore error in Output.
4. Capture initial Session 2 screenshot and Output.
5. Click `Load` on `T2 Persist A`.
6. Expect all seven fields restored to Configuration B; status `Project loaded.` and main status `Project loaded. Select Generate Solar Farm to update the visualisation.`
7. Confirm the currently displayed farm summary/scene is still the pre-Load scene; click `Generate Solar Farm` explicitly and confirm the farm updates to Configuration B.
8. Capture screenshots for fields and visual summary; record Output.
9. Do not yet delete if T2-04 duplicate/replacement check is also authorized; otherwise continue to T2-03.

## 5.3 T2-03 — Delete Persistence (Session 2→3)

1. In Session 2, click `Delete` on `T2 Persist A`.
2. Verify `Cancel` leaves the row; repeat and confirm `Delete`.
3. Expect `Project deleted.`, row removed, `Projects: 0 / 20`; current configuration and farm unchanged.
4. Stop Play completely.
5. Start **Session 3** (new Play).
6. Expect initial List succeeds with `Projects: 0 / 20`, empty label visible, no `T2 Persist A`; no DataStore error.
7. Capture screenshot/Output.
8. Optional read-only server check: confirm `user_<UserId>` collection now has `projects = {}` (or key absent); do not use direct write/remove without separate approval.

## 5.4 T2-04 — Live Duplicate/Replacement (Optional, same test account)

Perform between T2-02 verification and T2-03 cleanup if Owner wants live duplicate evidence:

1. Save `T2 Duplicate`; verify row/count.
2. Save `T2 Duplicate` again; verify duplicate message and confirmation; click `Cancel`; verify one record.
3. Save `T2 Duplicate` again; click `Replace`; verify success, count unchanged, same row, and optional read-only server check that `projectId` is unchanged and `updatedAt` increased.
4. Include `T2 Duplicate` in cleanup (T2-03-style confirmation/delete) before final empty-session check.

## 5.5 T2-05 — Failure/Retry/Concurrency Notes

Live fault injection for throttling/transient DataStore failures is not included in this initial procedure because it requires controlled test conditions approved by Owner. Do not simulate it by disabling API access or injecting mock stores. If a natural DataStore error occurs during T2 execution, capture the full Output and stop; do not claim failure handling passed from mock self-check evidence.

---

# 6. Two-Account Isolation Test Design (DO NOT EXECUTE YET)

**Status:** DESIGN ONLY — NOT AUTHORIZED FOR EXECUTION. Requires second approved test account and separate Owner authorization.

## 6.1 Prerequisites

- Approved Account A (primary T2 test account) and approved Account B (second test account).
- Both accounts have legitimate access to T2 TEST as required (Studio edit/play or play access approved by Owner).
- A safe way to run Studio Play as Account B without mixing sessions (separate Windows user/session or approved sign-out/sign-in). Roblox Studio Play Solo uses one authenticated account; two-player Studio local testing would reuse the same account and cannot prove cross-account isolation.
- Record each account's exact `Player.UserId`; expected keys `user_<A>` and `user_<B>`.
- Separate unique project names and evidence; no production accounts.
- If Account B or a second authenticated environment is unavailable, mark this test **BLOCKED** and do not substitute mock players as live T2 evidence.

## 6.2 Procedure

1. **Account A setup:** Play T2 as Account A; ensure list baseline recorded. Save `T2 Isolation A` with a known config. Record A `UserId`, project name and project ID (optional read-only server check of `user_<A>`). Capture screenshot. Stop Play.
2. **Switch to Account B:** Sign Studio into Account B; open **only** T2 place. Verify place IDs.
3. **Account B baseline:** Start Play as B; verify B `UserId != A UserId`. Expect `T2 Isolation A` is not present in B's list.
4. **Cross-owner Load attempt:** From client context (or UI-equivalent controlled call), invoke `ProjectRemote` Load with A's project ID:
   - Expected failure `success=false`, `code="PROJECT_NOT_FOUND"`; B's current configuration and scene remain unchanged.
5. **Cross-owner Delete attempt:** Invoke `ProjectRemote` Delete with A's project ID:
   - Expected `success=false`, `code="PROJECT_NOT_FOUND"`.
   - Verify via optional read-only server check that `user_<A>` still contains A's record unchanged.
6. **Same-name uniqueness isolation:** As B, save a project named `T2 Isolation A` (same display name as A's project). Expect success for B because name uniqueness is per user collection. Record B project ID distinct from A's.
7. **Account A verification:** Stop Play, switch back to Account A, start new Play. Expect A's list still contains A's `T2 Isolation A` with A project ID, and does not contain B's project ID; optional read-only check both `user_<A>` and `user_<B>` exist independently.
8. **Cleanup:** Each account deletes only its own test project via UI and verifies list. Do not use direct `RemoveAsync` on another account's key. If full key removal is desired, requires separate Owner approval and exact target `user_<UserId>` verification.

---

# 7. Expected Output Messages and Stop Conditions

## 7.1 Expected Normal Output

- Server startup informational line:
  `[My Solar Roblox Simulator] Phase 1 — Project Foundation server bootstrap: physical configuration and saved-project services ready (N player session(s))`
- Successful Save/List/Load/Delete do not print server success lines; UI status labels are the primary expected messages.
- No mock harness lines (`[P5-WP3][Harness]`, `P5WP3TestControl`) should appear in T2 evidence.

## 7.2 Stop / Investigate Conditions

Stop the test immediately and record full Output if any of these appear:

- `DataStoreService: StudioAccessToApisNotAllowed` — API access not effective for T2; report **BLOCKED**, do not proceed.
- `DataStoreService` throttling/storage/write errors or `OUTCOME_UNCONFIRMED` UI message — treat as failure/unconfirmed; do not blindly repeat Delete/Save writes.
- `[Rojo-Warn] Disconnected from an error: ...` — Rojo Play-mode connection issue; stop Play, reconnect Rojo in Edit mode; do not count as T2 result.
- `Saved project data is incompatible.` — inspect T2 key/collection in read-only server context; do not overwrite.
- Any error/warning not expected from this procedure.

## 7.3 UI Expected Message Reference

| Operation | Expected success/status text |
|---|---|
| Initial/List loading | `Loading saved projects...` |
| Initial/List success | `Saved projects loaded.` |
| Initial List failure | `Unable to access saved projects.` or `Saved projects are temporarily unavailable. Try again shortly.` |
| Save in progress | `Saving project...` |
| Save success | `Project saved.` (project and main status) |
| Duplicate | `Project name already exists. Confirm replacement or cancel.` + confirmation `Replace "<name>"? The existing saved project will be overwritten.` |
| Limit reached | `Saved project limit reached (20 projects).` |
| Load in progress/success | `Loading project...` then `Project loaded.` |
| Load success main status | `Project loaded. Select Generate Solar Farm to update the visualisation.` |
| Delete confirm | `Delete "<name>"? This cannot be undone.` |
| Delete in progress/success | `Deleting project...` then `Project deleted.` |
| Count at limit | `Projects: 20 / 20 — limit reached` |

---

# 8. Safe Cleanup Procedure

1. Record baseline before testing. Expected T2 baseline for the test account is empty; if not empty, stop and report before changing anything.
2. Use only unique test project names prefixed `T2` and only the approved test account.
3. Delete test records through the UI Delete action with confirmation; after each delete wait for `Project deleted.` and list refresh.
4. Confirm cleanup by starting a fresh Play session and observing an empty list with no errors.
5. Optional full key removal:
   - Only if Owner separately approves direct key cleanup.
   - Run in **T2 Server context only** after verifying `game.GameId == 10799212942` and `game.PlaceId == 104093452032223`, and exact target key `user_<approvedTestUserId>`.
   - Never remove any other key; never run on production.
   - Preferred initial cleanup is UI Delete leaving valid empty collection `{ schemaVersion = 1, projects = {} }`.
6. On uncertain outcome (`OUTCOME_UNCONFIRMED`), do not blindly repeat writes: click Refresh, inspect list; record; report to Owner.
7. Stop Play at end; do not publish source or configuration changes during T2 verification.

---

# 9. Remaining Prerequisites Before Execution

1. Owner authorization to execute this T2 live DataStore procedure.
2. Owner/Studio interaction to run the Play sessions and capture screenshots/Output (or explicit authorization for agent StudioMCP execution).
3. Confirmation API access is enabled for T2 and initial List is expected to work; API access must not be changed from this procedure.
4. For two-account isolation (T2-06): second approved test account, safe separate Studio login/session, and separate Owner authorization. **Not executed yet.**
5. T3 standalone Roblox Player remains **DEFERRED — UNVERIFIED**.
6. No source fixture or production code changes are required for this procedure.

---

# 10. Current Status

- T2 procedure prepared only; **no live T2 DataStore test executed**.
- T2 remains **BLOCKED / NOT EXECUTED** pending execution authorization and actual evidence.
- T3 remains **DEFERRED — UNVERIFIED**.
- P5-WP3 remains **NOT ACCEPTED / NOT CLOSED**.
- No source code, project configuration, published place, DataStore or Git state was changed while preparing this procedure.

---

**END OF P5-WP3 T2 LIVE DATASTORE VERIFICATION PROCEDURE — REVISION 1.0**
