--!strict
-- Call require(...).run() manually in Roblox Studio server context; this module does not auto-run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local ConfigService = require(script.Parent:WaitForChild("ConfigService"))
local ProjectService = require(script.Parent:WaitForChild("ProjectService"))

local ProjectServiceSelfCheck = {}

local function copyDefaults(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy: any = {}
	for key, item in pairs(value) do
		copy[key] = deepCopy(item)
	end
	return copy
end

local function assertDeepEqual(actual: any, expected: any, label: string): ()
	assert(type(actual) == type(expected), label .. ": type mismatch")
	if type(actual) ~= "table" then
		assert(actual == expected, label .. ": value mismatch")
		return
	end
	local actualCount = 0
	for key, value in pairs(actual) do
		actualCount += 1
		assertDeepEqual(value, expected[key], label .. "." .. tostring(key))
	end
	local expectedCount = 0
	for _ in pairs(expected) do
		expectedCount += 1
	end
	assert(actualCount == expectedCount, label .. ": key count mismatch")
end

local function countKeys(value: { [any]: any }): number
	local count = 0
	for _ in pairs(value) do
		count += 1
	end
	return count
end

local function assertConfigEquals(actual: { [string]: any }, expected: { [string]: any }, label: string): ()
	assert(countKeys(actual) == #PhysicalConfig.FieldOrder, label .. ": config key count mismatch")
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		assert(actual[fieldId] == expected[fieldId], label .. ": config mismatch for " .. fieldId)
	end
end

local function fakePlayer(userId: number): any
	return { UserId = userId }
end

local function setupConfig(player: any, overrides: { [string]: any }?): ()
	local config = copyDefaults()
	if overrides ~= nil then
		for key, value in pairs(overrides) do
			config[key] = value
		end
	end
	local result = ConfigService.applyValidatedConfig(player, config)
	assert(result.success == true, "test setup applyValidatedConfig failed")
end

local function getSnapshot(player: any): { [string]: any }
	local snapshot = ConfigService.getSnapshot(player)
	if snapshot == nil then
		error("test expected ConfigService snapshot")
	end
	return snapshot
end

local function newMockStore(): any
	local store: any = {
		data = {},
		readCalls = 0,
		updateCalls = 0,
		readError = nil,
		updateMode = nil,
		beforeUpdate = nil,
	}
	function store.GetAsync(self: any, key: string): any
		self.readCalls += 1
		if self.readError ~= nil then
			error(self.readError)
		end
		return deepCopy(self.data[key])
	end
	function store.UpdateAsync(self: any, key: string, transform: any): any?
		self.updateCalls += 1
		if self.updateMode == "raiseBeforeWrite" then
			self.updateMode = nil
			error("timeout before write")
		end
		if type(self.beforeUpdate) == "function" then
			self.beforeUpdate(self, key)
		end
		local current = deepCopy(self.data[key])
		local result = transform(current)
		if result == nil then
			return nil
		end
		self.data[key] = deepCopy(result)
		if self.updateMode == "raiseAfterWrite" then
			self.updateMode = nil
			error("timeout after write")
		end
		return deepCopy(self.data[key])
	end
	return store
end

local function newHarness(configServiceOverride: any?): any
	local store = newMockStore()
	local idCounter = 0
	local now = 1000
	local service = ProjectService.create({
		store = store,
		configService = configServiceOverride or ConfigService,
		clock = function(): number
			return now
		end,
		idGenerator = function(): string
			idCounter += 1
			return string.format("project-%06d", idCounter)
		end,
		retryPolicy = { MaxAttempts = 1, BaseDelay = 0, MaxDelay = 0 },
	})
	return {
		service = service,
		store = store,
		setNow = function(value: number): ()
			now = value
		end,
	}
end

local function makeRecord(projectId: string, projectName: string, timestamp: number, config: { [string]: any }): any
	return {
		projectId = projectId,
		projectName = projectName,
		nameKey = string.lower(projectName),
		createdAt = timestamp,
		updatedAt = timestamp,
		config = deepCopy(config),
	}
end

function ProjectServiceSelfCheck.run(): boolean
	local ids = { 910000001, 910000002, 910000003, 910000004, 910000005, 910000006, 910000007, 910000008 }
	local players: { any } = {}
	for index, userId in ipairs(ids) do
		players[index] = fakePlayer(userId)
		ConfigService.removePlayer(players[index])
	end
	local playerA = players[1]
	local playerB = players[2]
	local playerC = players[3]
	local playerD = players[4]
	local playerE = players[5]
	local playerF = players[6]
	local playerG = players[7]
	local playerH = players[8]

	-- 1. Save, normalization, list, duplicate, replacement, ownership, load, delete, errors.
	setupConfig(playerA, { panel_count = 500001, farm_layout = "land_fitted" })
	setupConfig(playerB, { panel_count = 700001, farm_layout = "custom" })
	local harnessA = newHarness()
	local serviceA = harnessA.service
	local storeA = harnessA.store
	local keyA = "user_910000001"

	local saveResult = serviceA.saveProject(playerA, "  Solar Farm A  ", nil)
	assert(saveResult.success == true, "initial save failed")
	assert(saveResult.code == "SUCCESS", "initial save code")
	assert(saveResult.data.projectId == "project-000001", "server project id mismatch")
	assert(saveResult.data.projectName == "Solar Farm A", "project name was not trimmed")
	assert(saveResult.data.createdAt == 1000 and saveResult.data.updatedAt == 1000, "save timestamps mismatch")

	local storedCollection = storeA.data[keyA]
	assert(storedCollection ~= nil, "collection was not saved")
	assertDeepEqual(storedCollection.schemaVersion, 1, "stored schema version")
	assert(#storedCollection.projects == 1, "stored project count")
	local storedRecord = storedCollection.projects[1]
	assert(countKeys(storedRecord) == 6, "stored record key count")
	assert(storedRecord.projectId == "project-000001", "stored project id mismatch")
	assert(storedRecord.projectName == "Solar Farm A", "stored display name mismatch")
	assert(storedRecord.nameKey == "solar farm a", "stored nameKey mismatch")
	assert(storedRecord.createdAt == 1000 and storedRecord.updatedAt == 1000, "stored timestamps mismatch")
	assertConfigEquals(storedRecord.config, getSnapshot(playerA), "saved config is not current config")

	local listResult = serviceA.listProjects(playerA)
	assert(listResult.success == true, "list failed")
	assert(#listResult.data.projects == 1, "list project count")
	local summary = listResult.data.projects[1]
	assert(countKeys(summary) == 4, "list summary must expose only metadata")
	assert(summary.projectId == "project-000001" and summary.projectName == "Solar Farm A", "list summary mismatch")
	assert(summary.createdAt == 1000 and summary.updatedAt == 1000, "list summary timestamps")
	assert(summary.config == nil, "list must not return configuration fields")

	harnessA.setNow(2000)
	setupConfig(playerA, { panel_count = 500002, farm_layout = "land_fitted" })
	local beforeDuplicate = deepCopy(storeA.data[keyA])
	local duplicateResult = serviceA.saveProject(playerA, "solar farm a", nil)
	assert(duplicateResult.success == false, "case-insensitive duplicate should fail")
	assert(duplicateResult.code == "DUPLICATE_NAME", "duplicate code")
	assert(duplicateResult.data.projectId == "project-000001", "duplicate conflict id")
	assert(duplicateResult.data.projectName == "Solar Farm A", "duplicate conflict name")
	assertDeepEqual(storeA.data[keyA], beforeDuplicate, "duplicate save must not modify collection")

	local mismatchResult = serviceA.saveProject(playerA, "Different Name", "project-000001")
	assert(mismatchResult.success == false, "mismatched replacement should fail")
	assert(mismatchResult.code == "REPLACEMENT_REQUIRED", "replacement mismatch code")
	assertDeepEqual(storeA.data[keyA], beforeDuplicate, "replacement mismatch must not modify collection")

	local missingReplaceResult = serviceA.saveProject(playerA, "Solar Farm A", "project-999999")
	assert(missingReplaceResult.success == false, "missing replacement target should fail")
	assert(missingReplaceResult.code == "PROJECT_NOT_FOUND", "missing replacement code")
	assertDeepEqual(storeA.data[keyA], beforeDuplicate, "missing replacement must not modify collection")

	local replaceResult = serviceA.saveProject(playerA, "Solar Farm A", "project-000001")
	assert(replaceResult.success == true, "replacement failed")
	assert(replaceResult.code == "SUCCESS", "replacement code")
	assert(replaceResult.data.projectId == "project-000001", "replacement changed project id")
	assert(replaceResult.data.createdAt == 1000 and replaceResult.data.updatedAt == 2000, "replacement timestamps mismatch")
	assert(#storeA.data[keyA].projects == 1, "replacement changed project count")
	assert(storeA.data[keyA].projects[1].config.panel_count == 500002, "replacement config was not updated")

	local saveB = serviceA.saveProject(playerB, "Solar Farm A", nil)
	assert(saveB.success == true, "second player save failed")
	assert(saveB.data.projectId ~= "project-000001", "players must receive distinct project ids")
	local keyB = "user_910000002"
	assert(storeA.data[keyB] ~= nil and #storeA.data[keyB].projects == 1, "player B collection not isolated")
	assert(storeA.data[keyB].projects[1].config.panel_count == 700001, "player B config mismatch")
	local beforeB = deepCopy(storeA.data[keyB])

	local crossLoad = serviceA.loadProject(playerB, "project-000001")
	assert(crossLoad.success == false, "player B must not load player A project")
	assert(crossLoad.code == "PROJECT_NOT_FOUND", "cross-player load code")
	local crossDelete = serviceA.deleteProject(playerB, "project-000001")
	assert(crossDelete.success == false, "player B must not delete player A project")
	assert(crossDelete.code == "PROJECT_NOT_FOUND", "cross-player delete code")
	assertDeepEqual(storeA.data[keyB], beforeB, "cross-player delete modified player B collection")
	assert(#storeA.data[keyA].projects == 1, "cross-player operation modified player A collection")

	setupConfig(playerA, { panel_count = 999999, farm_layout = "rectangular" })
	local configBeforeLoad = getSnapshot(playerA)
	local storedBeforeLoad = deepCopy(storeA.data[keyA])
	local loadResult = serviceA.loadProject(playerA, "project-000001")
	assert(loadResult.success == true, "load failed")
	assert(loadResult.code == "SUCCESS", "load code")
	assert(loadResult.data.projectId == "project-000001", "load project id")
	assertConfigEquals(loadResult.data.config, storeA.data[keyA].projects[1].config, "load returned config mismatch")
	assertConfigEquals(getSnapshot(playerA), storeA.data[keyA].projects[1].config, "load did not apply config")
	assert(getSnapshot(playerA).panel_count == 500002, "load applied wrong panel count")
	assert(getSnapshot(playerA).panel_count ~= configBeforeLoad.panel_count, "load did not change previous config")
	assertDeepEqual(storeA.data[keyA], storedBeforeLoad, "load must not modify saved project")

	local loadMissing = serviceA.loadProject(playerA, "project-999999")
	assert(loadMissing.success == false and loadMissing.code == "PROJECT_NOT_FOUND", "missing load result")
	assertConfigEquals(getSnapshot(playerA), storeA.data[keyA].projects[1].config, "failed load changed config")

	local invalidConfigStored = deepCopy(storeA.data[keyA])
	invalidConfigStored.projects[1].config.panel_rating_wp = 99
	storeA.data[keyA] = invalidConfigStored
	local beforeInvalidLoad = getSnapshot(playerA)
	local invalidLoad = serviceA.loadProject(playerA, "project-000001")
	assert(invalidLoad.success == false, "invalid stored config load should fail")
	assert(invalidLoad.code == "INVALID_CONFIGURATION", "invalid stored config code")
	assertConfigEquals(getSnapshot(playerA), beforeInvalidLoad, "invalid load changed current config")

	local malformed = deepCopy(storeA.data[keyA])
	malformed.schemaVersion = 2
	storeA.data[keyA] = malformed
	local malformedBefore = deepCopy(storeA.data[keyA])
	local malformedList = serviceA.listProjects(playerA)
	assert(malformedList.success == false and malformedList.code == "INCOMPATIBLE_DATA", "malformed list result")
	local malformedSave = serviceA.saveProject(playerA, "New Project", nil)
	assert(malformedSave.success == false and malformedSave.code == "INCOMPATIBLE_DATA", "malformed save result")
	local malformedLoad = serviceA.loadProject(playerA, "project-000001")
	assert(malformedLoad.success == false and malformedLoad.code == "INCOMPATIBLE_DATA", "malformed load result")
	local malformedDelete = serviceA.deleteProject(playerA, "project-000001")
	assert(malformedDelete.success == false and malformedDelete.code == "INCOMPATIBLE_DATA", "malformed delete result")
	assertDeepEqual(storeA.data[keyA], malformedBefore, "malformed collection was modified")

	-- 2. Twenty-project limit and delete behaviour.
	setupConfig(playerC, { panel_count = 400001 })
	local harnessC = newHarness()
	local serviceC = harnessC.service
	local storeC = harnessC.store
	local keyC = "user_910000003"
	for index = 1, 20 do
		local saved = serviceC.saveProject(playerC, "Project " .. tostring(index), nil)
		assert(saved.success == true, "limit setup save failed at " .. tostring(index))
	end
	assert(#storeC.data[keyC].projects == 20, "limit setup project count")
	local beforeLimit = deepCopy(storeC.data[keyC])
	local limitResult = serviceC.saveProject(playerC, "Project 21", nil)
	assert(limitResult.success == false and limitResult.code == "PROJECT_LIMIT_REACHED", "21st project should be rejected")
	assertDeepEqual(storeC.data[keyC], beforeLimit, "limit rejection modified collection")
	local project20Id = storeC.data[keyC].projects[20].projectId
	harnessC.setNow(5000)
	local replaceAtLimit = serviceC.saveProject(playerC, "Project 20", project20Id)
	assert(replaceAtLimit.success == true, "replacement at limit should succeed")
	assert(#storeC.data[keyC].projects == 20, "replacement at limit changed count")
	assert(storeC.data[keyC].projects[20].createdAt == 1000, "replacement at limit changed createdAt")
	assert(storeC.data[keyC].projects[20].updatedAt == 5000, "replacement at limit updatedAt")

	local project5 = storeC.data[keyC].projects[5]
	local project5Id = project5.projectId
	local project1Id = storeC.data[keyC].projects[1].projectId
	local configBeforeDelete = getSnapshot(playerC)
	local deleteResult = serviceC.deleteProject(playerC, project5Id)
	assert(deleteResult.success == true and deleteResult.code == "SUCCESS", "delete failed")
	assert(#storeC.data[keyC].projects == 19, "delete did not remove exactly one record")
	local listAfterDelete = serviceC.listProjects(playerC)
	assert(listAfterDelete.success == true and #listAfterDelete.data.projects == 19, "list after delete count")
	for _, item in ipairs(listAfterDelete.data.projects) do
		assert(item.projectId ~= project5Id, "deleted project still listed")
	end
	assert(listAfterDelete.data.projects[1].projectId == project1Id, "delete changed unrelated project")
	assertConfigEquals(getSnapshot(playerC), configBeforeDelete, "delete changed current config")
	local deleteAgain = serviceC.deleteProject(playerC, project5Id)
	assert(deleteAgain.success == false and deleteAgain.code == "PROJECT_NOT_FOUND", "repeat delete result")

	local emptyDelete = serviceC.deleteProject(playerD, "project-000001")
	assert(emptyDelete.success == false and emptyDelete.code == "PROJECT_NOT_FOUND", "empty delete result")
	assert(storeC.data["user_910000004"] == nil, "empty delete created a collection")

	-- 3. Invalid configuration and invalid requests.
	local invalidSnapshotService = newHarness({
		getSnapshot = function(_player: any): any
			local config = copyDefaults()
			config.panel_count = 0
			return config
		end,
	}).service
	local invalidConfigResult = invalidSnapshotService.saveProject(playerE, "Invalid Config", nil)
	assert(invalidConfigResult.success == false and invalidConfigResult.code == "INVALID_CONFIGURATION", "invalid config save result")
	local nilSnapshotService = newHarness({
		getSnapshot = function(_player: any): any
			return nil
		end,
	}).service
	local nilConfigResult = nilSnapshotService.saveProject(playerE, "Nil Config", nil)
	assert(nilConfigResult.success == false and nilConfigResult.code == "INVALID_CONFIGURATION", "nil config save result")

	local requestHarness = newHarness()
	local requestService = requestHarness.service
	setupConfig(playerE, nil)
	local invalidName = requestService.saveProject(playerE, "Bad/Name", nil)
	assert(invalidName.success == false and invalidName.code == "INVALID_NAME", "invalid name result")
	assert(requestHarness.store.updateCalls == 0, "invalid name must not touch storage")
	local invalidPlayer = requestService.saveProject({}, "Valid Name", nil)
	assert(invalidPlayer.success == false and invalidPlayer.code == "INVALID_PLAYER", "invalid player result")
	local invalidIdLoad = requestService.loadProject(playerE, "bad id")
	assert(invalidIdLoad.success == false and invalidIdLoad.code == "INVALID_REQUEST", "invalid load id result")
	local invalidIdDelete = requestService.deleteProject(playerE, "bad/id")
	assert(invalidIdDelete.success == false and invalidIdDelete.code == "INVALID_REQUEST", "invalid delete id result")

	-- 4. Storage read failure and uncertain mutation outcomes.
	local errorHarness = newHarness()
	local errorService = errorHarness.service
	setupConfig(playerF, { panel_count = 123456 })
	errorHarness.store.readError = "Studio access to API services is disabled"
	local readErrorList = errorService.listProjects(playerF)
	assert(readErrorList.success == false and readErrorList.code == "STORAGE_UNAVAILABLE", "read error list result")
	local readErrorLoad = errorService.loadProject(playerF, "project-000001")
	assert(readErrorLoad.success == false and readErrorLoad.code == "STORAGE_UNAVAILABLE", "read error load result")
	assert(getSnapshot(playerF).panel_count == 123456, "failed load changed configuration")

	errorHarness.store.readError = nil
	errorHarness.store.updateMode = "raiseAfterWrite"
	local uncertainSaved = errorService.saveProject(playerF, "Uncertain Saved", nil)
	assert(uncertainSaved.success == true, "confirmed write after error should succeed")
	assert(uncertainSaved.code == "SUCCESS", "confirmed write code")
	assert(#errorHarness.store.data["user_910000006"].projects == 1, "confirmed write missing from store")
	local firstProjectId = errorHarness.store.data["user_910000006"].projects[1].projectId

	errorHarness.store.updateMode = "raiseBeforeWrite"
	local uncertainFailed = errorService.saveProject(playerF, "Uncertain Failed", nil)
	assert(uncertainFailed.success == false and uncertainFailed.code == "OUTCOME_UNCONFIRMED", "uncertain failed save result")
	assert(#errorHarness.store.data["user_910000006"].projects == 1, "uncertain failed save changed collection")

	errorHarness.store.updateMode = "raiseAfterWrite"
	local uncertainDelete = errorService.deleteProject(playerF, firstProjectId)
	assert(uncertainDelete.success == true and uncertainDelete.code == "SUCCESS", "confirmed delete after error result")
	assert(#errorHarness.store.data["user_910000006"].projects == 0, "confirmed delete missing from store")

	local savedForDelete = errorService.saveProject(playerF, "Keep Me", nil)
	assert(savedForDelete.success == true, "setup save for delete uncertainty failed")
	local keepId = savedForDelete.data.projectId
	errorHarness.store.updateMode = "raiseBeforeWrite"
	local uncertainDeleteFailed = errorService.deleteProject(playerF, keepId)
	assert(uncertainDeleteFailed.success == false and uncertainDeleteFailed.code == "OUTCOME_UNCONFIRMED", "uncertain delete result")
	assert(#errorHarness.store.data["user_910000006"].projects == 1, "uncertain delete removed record")

	-- 5. Atomic inside-callback duplicate check with concurrent insertion.
	local raceHarness = newHarness()
	local raceService = raceHarness.service
	setupConfig(playerG, { panel_count = 222222 })
	local raceInjected = false
	raceHarness.store.beforeUpdate = function(store: any, key: string): ()
		if not raceInjected then
			raceInjected = true
			local collection = store.data[key]
			if collection == nil then
				collection = { schemaVersion = 1, projects = {} }
				store.data[key] = collection
			end
			table.insert(collection.projects, makeRecord("race-0001", "Race", 1000, copyDefaults()))
		end
	end
	local raceSave = raceService.saveProject(playerG, "Race", nil)
	assert(raceSave.success == false and raceSave.code == "DUPLICATE_NAME", "in-callback duplicate check failed")
	assert(#raceHarness.store.data["user_910000007"].projects == 1, "race duplicate save modified collection")

	-- 6. Handler-level payload validation is covered in ProjectRemoteHandlerSelfCheck; no client configuration is accepted here.
	local beforeCleanupList = serviceA.listProjects(playerH)
	assert(beforeCleanupList.success == true and #beforeCleanupList.data.projects == 0, "new player should have empty list")

	for _, player in ipairs(players) do
		ConfigService.removePlayer(player)
	end
	return true
end

return table.freeze(ProjectServiceSelfCheck)
