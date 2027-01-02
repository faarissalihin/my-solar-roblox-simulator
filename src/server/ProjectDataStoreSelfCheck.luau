--!strict
-- Call require(...).run() manually in Roblox Studio server context; this module does not auto-run.

local ProjectDataStore = require(script.Parent:WaitForChild("ProjectDataStore"))

local ProjectDataStoreSelfCheck = {}

local function newMockStore(): any
	local store: any = {
		data = {},
		getAttempts = 0,
		updateAttempts = 0,
		getError = nil,
		updateError = nil,
		failGetUntilAttempt = 0,
	}
	function store.GetAsync(self: any, key: string): any
		self.getAttempts += 1
		if self.getError ~= nil and self.getAttempts < self.failGetUntilAttempt then
			error(self.getError)
		end
		if self.getError ~= nil and self.failGetUntilAttempt == 0 then
			error(self.getError)
		end
		return self.data[key]
	end
	function store.UpdateAsync(self: any, key: string, transform: (any) -> any?): any?
		self.updateAttempts += 1
		if self.updateError ~= nil then
			error(self.updateError)
		end
		local result = transform(self.data[key])
		if result == nil then
			return nil
		end
		self.data[key] = result
		return result
	end
	return store
end

function ProjectDataStoreSelfCheck.run(): boolean
	assert(ProjectDataStore.userKey(123456789) == "user_123456789", "user key layout mismatch")
	assert(ProjectDataStore.DataStoreName == "MySolarProjects_v1", "DataStore name mismatch")
	assert(ProjectDataStore.SchemaVersion == 1, "schema version mismatch")

	local store = newMockStore()
	store.data["user_1"] = { schemaVersion = 1, projects = {} }

	local readResult = ProjectDataStore.readCollection(store, "user_1", { MaxAttempts = 1, BaseDelay = 0, MaxDelay = 0 })
	assert(readResult.success == true, "successful read failed")
	assert(readResult.collection.schemaVersion == 1, "read collection mismatch")

	local transformed = ProjectDataStore.updateCollection(store, "user_1", function(current: any): any
		return { schemaVersion = current.schemaVersion, projects = { { projectId = "p1" } } }
	end)
	assert(transformed.success == true, "successful update failed")
	assert(store.data["user_1"].projects[1].projectId == "p1", "update did not persist mock data")

	local aborted = ProjectDataStore.updateCollection(store, "user_1", function(_current: any): any?
		return nil
	end)
	assert(aborted.success == true and aborted.collection == nil, "aborted update must return nil without error")
	assert(#store.data["user_1"].projects == 1, "aborted update must not modify data")

	local retryStore = newMockStore()
	retryStore.data["user_2"] = { schemaVersion = 1, projects = {} }
	retryStore.getError = "503 Temporarily unavailable"
	retryStore.failGetUntilAttempt = 3
	local retryResult = ProjectDataStore.readCollection(retryStore, "user_2", { MaxAttempts = 3, BaseDelay = 0, MaxDelay = 0 })
	assert(retryResult.success == true, "transient read should retry and succeed")
	assert(retryStore.getAttempts == 3, "transient read attempt count mismatch")

	local throttleStore = newMockStore()
	throttleStore.getError = "429 Too Many Requests"
	local throttleResult = ProjectDataStore.readCollection(throttleStore, "user_3", { MaxAttempts = 3, BaseDelay = 0, MaxDelay = 0 })
	assert(throttleResult.success == false, "throttled read should fail")
	assert(throttleResult.code == "THROTTLED", "throttled read code mismatch")
	assert(throttleStore.getAttempts == 3, "throttled read should use bounded retries")

	local disabledStore = newMockStore()
	disabledStore.getError = "Studio access to API services is disabled"
	local disabledResult = ProjectDataStore.readCollection(disabledStore, "user_4", { MaxAttempts = 3, BaseDelay = 0, MaxDelay = 0 })
	assert(disabledResult.success == false, "non-transient read should fail")
	assert(disabledResult.code == "STORAGE_UNAVAILABLE", "non-transient read code mismatch")
	assert(disabledStore.getAttempts == 1, "non-transient read must not retry")

	local updateFailureStore = newMockStore()
	updateFailureStore.updateError = "503 unavailable"
	local updateFailure = ProjectDataStore.updateCollection(updateFailureStore, "user_5", function(_current: any): any?
		return { schemaVersion = 1, projects = {} }
	end)
	assert(updateFailure.success == false, "update error should fail")
	assert(updateFailure.code == "OUTCOME_UNCONFIRMED", "update error code mismatch")

	local nilStoreResult = ProjectDataStore.readCollection(nil, "user_6", { MaxAttempts = 1, BaseDelay = 0, MaxDelay = 0 })
	assert(nilStoreResult.success == false and nilStoreResult.code == "STORAGE_UNAVAILABLE", "nil store read mismatch")
	local nilUpdateResult = ProjectDataStore.updateCollection(nil, "user_6", function(_current: any): any?
		return nil
	end)
	assert(nilUpdateResult.success == false and nilUpdateResult.code == "STORAGE_UNAVAILABLE", "nil store update mismatch")

	return true
end

return table.freeze(ProjectDataStoreSelfCheck)
