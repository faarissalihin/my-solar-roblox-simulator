--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local Validation = require(Shared:WaitForChild("Validation"))
local ProjectRemote = require(Shared:WaitForChild("ProjectRemote"))
local ConfigService = require(script.Parent:WaitForChild("ConfigService"))
local ProjectDataStore = require(script.Parent:WaitForChild("ProjectDataStore"))
local ProjectNameValidator = require(script.Parent:WaitForChild("ProjectNameValidator"))

local ProjectService = {}

ProjectService.OperationalLimits = table.freeze({
	MaxQueuedOperations = 8,
})

export type ProjectServiceOptions = {
	store: any?,
	configService: any?,
	clock: (() -> number)?,
	idGenerator: (() -> string)?,
	retryPolicy: any?,
}

local collectionKeys = table.freeze({
	schemaVersion = true,
	projects = true,
})

local recordKeys = table.freeze({
	projectId = true,
	projectName = true,
	nameKey = true,
	createdAt = true,
	updatedAt = true,
	config = true,
})

local function getUserId(player: any): number?
	if player == nil then
		return nil
	end
	local ok, userId = pcall(function(): any
		return player.UserId
	end)
	if not ok or type(userId) ~= "number" or userId ~= userId then
		return nil
	end
	if userId == math.huge or userId == -math.huge then
		return nil
	end
	if math.floor(userId) ~= userId then
		return nil
	end
	return userId
end

local function isPlayerActive(player: any): boolean
	if getUserId(player) == nil then
		return false
	end
	if typeof(player) == "Instance" then
		local okPlayer, isPlayer = pcall(function(): any
			return player:IsA("Player")
		end)
		if not okPlayer or isPlayer ~= true then
			return false
		end
		local okParent, parent = pcall(function(): any
			return player.Parent
		end)
		return okParent and parent == Players
	end
	return true
end

local function copyConfig(config: { [string]: any }): { [string]: any }
	local copy: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		copy[fieldId] = config[fieldId]
	end
	return copy
end

local function configsEqual(left: { [string]: any }, right: { [string]: any }): boolean
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		if left[fieldId] ~= right[fieldId] then
			return false
		end
	end
	return true
end

local function isFiniteInteger(value: any): boolean
	if type(value) ~= "number" or value ~= value then
		return false
	end
	if value == math.huge or value == -math.huge then
		return false
	end
	return math.floor(value) == value
end

local function isValidProjectId(value: any): boolean
	if type(value) ~= "string" or #value < 1 or #value > 64 then
		return false
	end
	return string.match(value, "^[-A-Za-z0-9_]+$") ~= nil
end

local function hasExactKeys(value: { [any]: any }, allowed: { [string]: boolean }, expectedCount: number): boolean
	local count = 0
	for key in pairs(value) do
		if type(key) ~= "string" or allowed[key] ~= true then
			return false
		end
		count += 1
	end
	return count == expectedCount
end

local function failure(code: string, message: string, data: any?): any
	local result: any = {
		success = false,
		code = code,
		message = message,
	}
	if data ~= nil then
		result.data = data
	end
	return result
end

local function success(data: any, message: string): any
	return {
		success = true,
		code = ProjectRemote.ResultCodes.Success,
		message = message,
		data = data,
	}
end

local function projectSummary(record: any): any
	return {
		projectId = record.projectId,
		projectName = record.projectName,
		createdAt = record.createdAt,
		updatedAt = record.updatedAt,
	}
end

-- Validates and normalizes stored data without mutating the input or yielding.
local function validateStoredCollection(raw: any): any
	if raw == nil then
		return {
			isValid = true,
			collection = {
				schemaVersion = ProjectDataStore.SchemaVersion,
				projects = {},
			},
		}
	end

	if type(raw) ~= "table" or not hasExactKeys(raw, collectionKeys, 2) then
		return { isValid = false, reason = "schema" }
	end
	if rawget(raw, "schemaVersion") ~= ProjectDataStore.SchemaVersion then
		return { isValid = false, reason = "schema" }
	end

	local rawProjects = rawget(raw, "projects")
	if type(rawProjects) ~= "table" then
		return { isValid = false, reason = "schema" }
	end

	local projectCount = 0
	for key in pairs(rawProjects) do
		if not isFiniteInteger(key) or key < 1 then
			return { isValid = false, reason = "schema" }
		end
		projectCount += 1
	end
	if projectCount > ProjectRemote.MaxProjects then
		return { isValid = false, reason = "schema" }
	end
	for index = 1, projectCount do
		if rawget(rawProjects, index) == nil then
			return { isValid = false, reason = "schema" }
		end
	end

	local normalizedProjects: { any } = {}
	local seenIds: { [string]: boolean } = {}
	local seenNames: { [string]: boolean } = {}

	for index = 1, projectCount do
		local rawRecord = rawget(rawProjects, index)
		if type(rawRecord) ~= "table" or not hasExactKeys(rawRecord, recordKeys, 6) then
			return { isValid = false, reason = "schema" }
		end

		local projectId = rawget(rawRecord, "projectId")
		local projectName = rawget(rawRecord, "projectName")
		local nameKey = rawget(rawRecord, "nameKey")
		local createdAt = rawget(rawRecord, "createdAt")
		local updatedAt = rawget(rawRecord, "updatedAt")

		if not isValidProjectId(projectId) then
			return { isValid = false, reason = "schema" }
		end
		if type(projectName) ~= "string" or type(nameKey) ~= "string" then
			return { isValid = false, reason = "schema" }
		end
		if not isFiniteInteger(createdAt) or createdAt < 0 then
			return { isValid = false, reason = "schema" }
		end
		if not isFiniteInteger(updatedAt) or updatedAt < 0 then
			return { isValid = false, reason = "schema" }
		end

		local nameResult = ProjectNameValidator.validate(projectName)
		if not nameResult.isValid or nameResult.normalized ~= projectName or nameResult.nameKey ~= nameKey then
			return { isValid = false, reason = "schema" }
		end

		if seenIds[projectId] == true or seenNames[nameKey] == true then
			return { isValid = false, reason = "schema" }
		end

		local configResult = Validation.validate(rawget(rawRecord, "config"))
		local normalizedConfig = configResult.normalizedConfig
		if not configResult.isValid or normalizedConfig == nil then
			return { isValid = false, reason = "config" }
		end

		seenIds[projectId] = true
		seenNames[nameKey] = true
		normalizedProjects[index] = {
			projectId = projectId,
			projectName = projectName,
			nameKey = nameKey,
			createdAt = createdAt,
			updatedAt = updatedAt,
			config = copyConfig(normalizedConfig),
		}
	end

	return {
		isValid = true,
		collection = {
			schemaVersion = ProjectDataStore.SchemaVersion,
			projects = normalizedProjects,
		},
	}
end

local function mapReadFailure(readResult: any): any
	if type(readResult) == "table" and readResult.code == ProjectRemote.ResultCodes.Throttled then
		return failure(ProjectRemote.ResultCodes.Throttled, "Saved projects are temporarily unavailable. Try again shortly.")
	end
	return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to access saved projects.")
end

local function defaultClock(): number
	return DateTime.now().UnixTimestampMillis
end

local function defaultIdGenerator(): string
	return HttpService:GenerateGUID(false)
end

function ProjectService.create(options: ProjectServiceOptions?): any
	local opts: any = options or {}
	local storeOverride = opts.store
	local configService = opts.configService or ConfigService
	local clock = opts.clock or defaultClock
	local idGenerator = opts.idGenerator or defaultIdGenerator
	local retryPolicy = opts.retryPolicy or ProjectDataStore.DefaultRetryPolicy
	local locksByUserId: { [number]: any } = {}

	local function getStore(): any?
		if storeOverride ~= nil then
			return storeOverride
		end
		return ProjectDataStore.getStore()
	end

	local function getNowMs(): number
		local ok, value = pcall(clock)
		if ok and type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge then
			return math.floor(value)
		end
		return DateTime.now().UnixTimestampMillis
	end

	local function acquireLock(userId: number): (() -> ())?
		local state = locksByUserId[userId]
		if state == nil then
			state = {
				nextTicket = 0,
				serving = 0,
				events = {},
				waiting = 0,
			}
			locksByUserId[userId] = state
		end
		if state.waiting >= ProjectService.OperationalLimits.MaxQueuedOperations then
			return nil
		end

		local ticket = state.nextTicket
		state.nextTicket += 1
		if ticket ~= state.serving then
			local event = Instance.new("BindableEvent")
			state.events[ticket] = event
			state.waiting += 1
			event.Event:Wait()
			state.waiting -= 1
			event:Destroy()
		end

		local released = false
		return function(): ()
			if released then
				return
			end
			released = true
			state.serving += 1
			local nextEvent = state.events[state.serving]
			if nextEvent ~= nil then
				state.events[state.serving] = nil
				nextEvent:Fire()
			elseif state.serving >= state.nextTicket then
				if locksByUserId[userId] == state then
					locksByUserId[userId] = nil
				end
			end
		end
	end

	local function finalizePlayerResult(player: any, result: any): any
		if type(result) == "table" and result.success == true and not isPlayerActive(player) then
			return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is no longer available.")
		end
		return result
	end

	local function verifySave(
		store: any,
		key: string,
		projectId: string,
		projectName: string,
		nameKey: string,
		config: { [string]: any },
		replaceProjectId: string?,
		now: number
	): any
		local readResult = ProjectDataStore.readCollection(store, key, retryPolicy)
		if readResult.success ~= true then
			return failure(ProjectRemote.ResultCodes.OutcomeUnconfirmed, "Project save could not be confirmed. Refresh the saved-project list to check.")
		end

		local validation = validateStoredCollection(readResult.collection)
		if not validation.isValid then
			return failure(ProjectRemote.ResultCodes.OutcomeUnconfirmed, "Project save could not be confirmed. Refresh the saved-project list to check.")
		end

		local projects = validation.collection.projects
		if replaceProjectId == nil then
			for _, record in ipairs(projects) do
				if record.projectId == projectId then
					if
						record.projectName == projectName
						and record.nameKey == nameKey
						and record.createdAt == now
						and record.updatedAt == now
						and configsEqual(record.config, config)
					then
						return success({
							projectId = projectId,
							projectName = projectName,
							createdAt = record.createdAt,
							updatedAt = record.updatedAt,
						}, "Project saved.")
					end
					break
				end
			end
		else
			for _, record in ipairs(projects) do
				if record.projectId == replaceProjectId then
					if
						record.projectName == projectName
						and record.nameKey == nameKey
						and record.updatedAt == now
						and configsEqual(record.config, config)
					then
						return success({
							projectId = replaceProjectId,
							projectName = projectName,
							createdAt = record.createdAt,
							updatedAt = record.updatedAt,
						}, "Project replaced.")
					end
					break
				end
			end
		end

		return failure(ProjectRemote.ResultCodes.OutcomeUnconfirmed, "Project save could not be confirmed. Refresh the saved-project list to check.")
	end

	local function persistSave(
		store: any,
		key: string,
		projectId: string,
		projectName: string,
		nameKey: string,
		config: { [string]: any },
		replaceProjectId: string?,
		now: number
	): any
		local decision: any = nil

		local updateResult = ProjectDataStore.updateCollection(store, key, function(current: any): any?
			decision = nil
			local validation = validateStoredCollection(current)
			if not validation.isValid then
				decision = failure(ProjectRemote.ResultCodes.IncompatibleData, "Saved project data is incompatible.")
				return nil
			end

			local projects = validation.collection.projects
			local duplicateIndex: number? = nil
			local targetIndex: number? = nil

			for index, record in ipairs(projects) do
				if record.projectId == projectId then
					decision = failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to prepare project identifier.")
					return nil
				end
				if record.nameKey == nameKey then
					duplicateIndex = index
				end
				if replaceProjectId ~= nil and record.projectId == replaceProjectId then
					targetIndex = index
				end
			end

			if replaceProjectId == nil then
				if duplicateIndex ~= nil then
					local existing = projects[duplicateIndex]
					decision = failure(ProjectRemote.ResultCodes.DuplicateName, "A project with this name already exists.", {
						projectId = existing.projectId,
						projectName = existing.projectName,
					})
					return nil
				end
				if #projects >= ProjectRemote.MaxProjects then
					decision = failure(ProjectRemote.ResultCodes.ProjectLimitReached, "Saved project limit reached (20 projects).")
					return nil
				end

				projects[#projects + 1] = {
					projectId = projectId,
					projectName = projectName,
					nameKey = nameKey,
					createdAt = now,
					updatedAt = now,
					config = copyConfig(config),
				}
				decision = success({
					projectId = projectId,
					projectName = projectName,
					createdAt = now,
					updatedAt = now,
				}, "Project saved.")
				return {
					schemaVersion = ProjectDataStore.SchemaVersion,
					projects = projects,
				}
			end

			if targetIndex == nil then
				decision = failure(ProjectRemote.ResultCodes.ProjectNotFound, "Replacement project was not found. Refresh the saved-project list and try again.")
				return nil
			end
			if duplicateIndex ~= nil and duplicateIndex ~= targetIndex then
				local existing = projects[duplicateIndex]
				decision = failure(ProjectRemote.ResultCodes.DuplicateName, "A project with this name already exists.", {
					projectId = existing.projectId,
					projectName = existing.projectName,
				})
				return nil
			end

			local target = projects[targetIndex]
			if target.nameKey ~= nameKey then
				decision = failure(ProjectRemote.ResultCodes.ReplacementRequired, "Replacement confirmation no longer matches the saved project. Save again to confirm.")
				return nil
			end

			local updated = {
				projectId = target.projectId,
				projectName = projectName,
				nameKey = nameKey,
				createdAt = target.createdAt,
				updatedAt = now,
				config = copyConfig(config),
			}
			projects[targetIndex] = updated
			decision = success({
				projectId = target.projectId,
				projectName = projectName,
				createdAt = target.createdAt,
				updatedAt = now,
			}, "Project replaced.")
			return {
				schemaVersion = ProjectDataStore.SchemaVersion,
				projects = projects,
			}
		end)

		if decision ~= nil then
			if decision.success ~= true then
				return decision
			end
			if updateResult.success == true and updateResult.collection ~= nil then
				return decision
			end
		end

		return verifySave(store, key, projectId, projectName, nameKey, config, replaceProjectId, now)
	end

	local service = {}

	function service.saveProject(player: any, projectName: any, replaceProjectId: any?): any
		local userId = getUserId(player)
		if userId == nil or not isPlayerActive(player) then
			return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is not valid.")
		end
		if replaceProjectId ~= nil and not isValidProjectId(replaceProjectId) then
			return failure(ProjectRemote.ResultCodes.InvalidRequest, "Invalid replacement reference.")
		end

		local nameResult = ProjectNameValidator.validate(projectName)
		if not nameResult.isValid then
			return failure(ProjectRemote.ResultCodes.InvalidName, nameResult.message or "Project name is invalid.")
		end
		local normalizedName = nameResult.normalized
		local nameKey = nameResult.nameKey
		if normalizedName == nil or nameKey == nil then
			return failure(ProjectRemote.ResultCodes.InvalidName, "Project name is invalid.")
		end

		local configSnapshot = configService.getSnapshot(player)
		if configSnapshot == nil then
			return failure(ProjectRemote.ResultCodes.InvalidConfiguration, "Current physical configuration is unavailable.")
		end
		local configResult = Validation.validate(configSnapshot)
		local normalizedConfig = configResult.normalizedConfig
		if not configResult.isValid or normalizedConfig == nil then
			return failure(ProjectRemote.ResultCodes.InvalidConfiguration, "Current physical configuration is invalid.")
		end
		local config = copyConfig(normalizedConfig)

		local idOk, generatedId = pcall(idGenerator)
		if not idOk or not isValidProjectId(generatedId) then
			return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to prepare project identifier.")
		end
		local projectId = generatedId :: string
		local now = getNowMs()

		local store = getStore()
		if store == nil then
			return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to access saved projects.")
		end

		local release = acquireLock(userId)
		if release == nil then
			return failure(ProjectRemote.ResultCodes.Throttled, "Too many saved-project operations are already in progress. Try again shortly.")
		end

		local operationOk, operationResult = pcall(function(): any
			if not isPlayerActive(player) then
				return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is no longer available.")
			end
			return persistSave(store, ProjectDataStore.userKey(userId), projectId, normalizedName, nameKey, config, replaceProjectId, now)
		end)
		release()

		if not operationOk or type(operationResult) ~= "table" then
			return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to complete saved-project request.")
		end
		return finalizePlayerResult(player, operationResult)
	end

	function service.listProjects(player: any): any
		local userId = getUserId(player)
		if userId == nil or not isPlayerActive(player) then
			return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is not valid.")
		end

		local store = getStore()
		if store == nil then
			return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to access saved projects.")
		end

		local readResult = ProjectDataStore.readCollection(store, ProjectDataStore.userKey(userId), retryPolicy)
		if readResult.success ~= true then
			return mapReadFailure(readResult)
		end

		local validation = validateStoredCollection(readResult.collection)
		if not validation.isValid then
			return failure(ProjectRemote.ResultCodes.IncompatibleData, "Saved project data is incompatible.")
		end

		local projects: { any } = {}
		for _, record in ipairs(validation.collection.projects) do
			table.insert(projects, projectSummary(record))
		end
		return finalizePlayerResult(player, success({ projects = projects }, "Saved projects retrieved."))
	end

	function service.loadProject(player: any, projectId: any): any
		local userId = getUserId(player)
		if userId == nil or not isPlayerActive(player) then
			return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is not valid.")
		end
		if not isValidProjectId(projectId) then
			return failure(ProjectRemote.ResultCodes.InvalidRequest, "Invalid project identifier.")
		end

		local store = getStore()
		if store == nil then
			return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to access saved projects.")
		end

		local release = acquireLock(userId)
		if release == nil then
			return failure(ProjectRemote.ResultCodes.Throttled, "Too many saved-project operations are already in progress. Try again shortly.")
		end

		local operationOk, operationResult = pcall(function(): any
			if not isPlayerActive(player) then
				return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is no longer available.")
			end

			local readResult = ProjectDataStore.readCollection(store, ProjectDataStore.userKey(userId), retryPolicy)
			if readResult.success ~= true then
				return mapReadFailure(readResult)
			end

			local validation = validateStoredCollection(readResult.collection)
			if not validation.isValid then
				if validation.reason == "config" then
					return failure(ProjectRemote.ResultCodes.InvalidConfiguration, "Saved project configuration is invalid.")
				end
				return failure(ProjectRemote.ResultCodes.IncompatibleData, "Saved project data is incompatible.")
			end

			local target: any = nil
			for _, record in ipairs(validation.collection.projects) do
				if record.projectId == projectId then
					target = record
					break
				end
			end
			if target == nil then
				return failure(ProjectRemote.ResultCodes.ProjectNotFound, "Saved project was not found. Refresh the saved-project list and try again.")
			end

			if not isPlayerActive(player) then
				return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is no longer available.")
			end
			local applyResult = configService.applyValidatedConfig(player, copyConfig(target.config))
			if type(applyResult) ~= "table" or applyResult.success ~= true or type(applyResult.config) ~= "table" then
				return failure(ProjectRemote.ResultCodes.InvalidConfiguration, "Saved project configuration could not be applied.")
			end

			return success({
				projectId = target.projectId,
				projectName = target.projectName,
				config = copyConfig(applyResult.config),
				revision = applyResult.revision,
			}, "Project loaded.")
		end)
		release()

		if not operationOk or type(operationResult) ~= "table" then
			return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to complete saved-project request.")
		end
		return finalizePlayerResult(player, operationResult)
	end

	function service.deleteProject(player: any, projectId: any): any
		local userId = getUserId(player)
		if userId == nil or not isPlayerActive(player) then
			return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is not valid.")
		end
		if not isValidProjectId(projectId) then
			return failure(ProjectRemote.ResultCodes.InvalidRequest, "Invalid project identifier.")
		end

		local store = getStore()
		if store == nil then
			return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to access saved projects.")
		end

		local release = acquireLock(userId)
		if release == nil then
			return failure(ProjectRemote.ResultCodes.Throttled, "Too many saved-project operations are already in progress. Try again shortly.")
		end

		local operationOk, operationResult = pcall(function(): any
			if not isPlayerActive(player) then
				return failure(ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is no longer available.")
			end

			local key = ProjectDataStore.userKey(userId)
			local decision: any = nil
			local updateResult = ProjectDataStore.updateCollection(store, key, function(current: any): any?
				decision = nil
				local validation = validateStoredCollection(current)
				if not validation.isValid then
					decision = failure(ProjectRemote.ResultCodes.IncompatibleData, "Saved project data is incompatible.")
					return nil
				end

				local projects = validation.collection.projects
				local targetIndex: number? = nil
				for index, record in ipairs(projects) do
					if record.projectId == projectId then
						targetIndex = index
						break
					end
				end
				if targetIndex == nil then
					decision = failure(ProjectRemote.ResultCodes.ProjectNotFound, "Saved project was not found. Refresh the saved-project list and try again.")
					return nil
				end

				table.remove(projects, targetIndex)
				decision = success({ projectId = projectId }, "Project deleted.")
				return {
					schemaVersion = ProjectDataStore.SchemaVersion,
					projects = projects,
				}
			end)

			if decision ~= nil then
				if decision.success ~= true then
					return decision
				end
				if updateResult.success == true and updateResult.collection ~= nil then
					return decision
				end

				local readResult = ProjectDataStore.readCollection(store, key, retryPolicy)
				if readResult.success == true then
					local validation = validateStoredCollection(readResult.collection)
					if validation.isValid then
						local stillPresent = false
						for _, record in ipairs(validation.collection.projects) do
							if record.projectId == projectId then
								stillPresent = true
								break
							end
						end
						if not stillPresent then
							return success({ projectId = projectId }, "Project deleted.")
						end
					end
				end
			end

			return failure(ProjectRemote.ResultCodes.OutcomeUnconfirmed, "Project deletion could not be confirmed. Refresh the saved-project list to check.")
		end)
		release()

		if not operationOk or type(operationResult) ~= "table" then
			return failure(ProjectRemote.ResultCodes.StorageUnavailable, "Unable to complete saved-project request.")
		end
		return finalizePlayerResult(player, operationResult)
	end

	return service
end

return table.freeze(ProjectService)
