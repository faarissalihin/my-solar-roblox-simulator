--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProjectRemote = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProjectRemote"))
local ProjectService = require(script.Parent:WaitForChild("ProjectService"))

local ProjectRemoteHandler = {}

ProjectRemoteHandler.OperationalLimits = table.freeze({
	WindowSeconds = 1,
	MaxPlayerRequestsPerWindow = 20,
	MaxActionRequestsPerWindow = 10,
})

local envelopeKeys = table.freeze({
	action = true,
	requestId = true,
	payload = true,
})

local emptyKeys = table.freeze({})
local saveKeys = table.freeze({
	projectName = true,
	replaceProjectId = true,
})
local idKeys = table.freeze({
	projectId = true,
})

local allowedActions: { [string]: boolean } = table.freeze({
	[ProjectRemote.Actions.Save] = true,
	[ProjectRemote.Actions.List] = true,
	[ProjectRemote.Actions.Load] = true,
	[ProjectRemote.Actions.Delete] = true,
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
	if userId == math.huge or userId == -math.huge or math.floor(userId) ~= userId then
		return nil
	end
	return userId
end

local function failure(requestId: string, code: string, message: string, data: any?): any
	local response: any = {
		success = false,
		code = code,
		requestId = requestId,
		message = message,
	}
	if data ~= nil then
		response.data = data
	end
	return response
end

local function responseFromService(requestId: string, result: any): any
	local response: any = {
		success = result.success == true,
		code = if type(result.code) == "string" then result.code else ProjectRemote.ResultCodes.StorageUnavailable,
		requestId = requestId,
	}
	if type(result.message) == "string" and result.message ~= "" then
		response.message = result.message
	end
	if result.data ~= nil then
		response.data = result.data
	end
	return response
end

local function extractRequestId(request: any): string
	if type(request) ~= "table" then
		return ""
	end
	local requestId = rawget(request, "requestId")
	if type(requestId) == "string" and #requestId >= 1 and #requestId <= 64 then
		return requestId
	end
	return ""
end

local function checkAllowedKeys(payload: { [any]: any }, allowed: { [string]: boolean }): (boolean, number)
	local count = 0
	for key in pairs(payload) do
		if type(key) ~= "string" or allowed[key] ~= true then
			return false, count
		end
		count += 1
	end
	return true, count
end

local function hasExactEnvelopeKeys(request: { [any]: any }): boolean
	local ok, count = checkAllowedKeys(request, envelopeKeys)
	return ok and count == 3
end

function ProjectRemoteHandler.create(service: any, options: any?): any
	local opts: any = options or {}
	local limits = ProjectRemoteHandler.OperationalLimits
	local windowSeconds = if type(opts.WindowSeconds) == "number" then opts.WindowSeconds else limits.WindowSeconds
	local maxPlayerRequests = if type(opts.MaxPlayerRequestsPerWindow) == "number"
		then opts.MaxPlayerRequestsPerWindow
		else limits.MaxPlayerRequestsPerWindow
	local maxActionRequests = if type(opts.MaxActionRequestsPerWindow) == "number"
		then opts.MaxActionRequestsPerWindow
		else limits.MaxActionRequestsPerWindow

	local rateStatesByUserId: { [number]: any } = {}

	local function consumeRateLimit(userId: number, actionKey: string): boolean
		local state = rateStatesByUserId[userId]
		local now = os.clock()
		if state == nil then
			state = {
				windowStart = now,
				total = 0,
				byAction = {},
			}
			rateStatesByUserId[userId] = state
		elseif now - state.windowStart >= windowSeconds then
			state.windowStart = now
			state.total = 0
			state.byAction = {}
		end

		if state.total >= maxPlayerRequests then
			return false
		end
		local actionCount = state.byAction[actionKey] or 0
		if actionCount >= maxActionRequests then
			return false
		end

		state.total += 1
		state.byAction[actionKey] = actionCount + 1
		return true
	end

	local handler = {}

	function handler.handleRequest(player: any, request: any): any
		local requestId = extractRequestId(request)
		local userId = getUserId(player)
		if userId == nil then
			return failure(requestId, ProjectRemote.ResultCodes.InvalidPlayer, "Requesting player is not valid.")
		end

		local actionCandidate = if type(request) == "table" then rawget(request, "action") else nil
		local actionKey = if type(actionCandidate) == "string" and allowedActions[actionCandidate] == true
			then actionCandidate
			else "*"
		if not consumeRateLimit(userId, actionKey) then
			return failure(requestId, ProjectRemote.ResultCodes.Throttled, "Too many saved-project requests. Try again shortly.")
		end

		if type(request) ~= "table" then
			return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Request must be a table.")
		end
		if not hasExactEnvelopeKeys(request) then
			return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Malformed request.")
		end

		local action = rawget(request, "action")
		if type(action) ~= "string" or allowedActions[action] ~= true then
			return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Unknown request action.")
		end
		local payloadRequestId = rawget(request, "requestId")
		if type(payloadRequestId) ~= "string" or #payloadRequestId < 1 or #payloadRequestId > 64 then
			return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Request identifier is required.")
		end
		requestId = payloadRequestId

		local payload = rawget(request, "payload")
		if type(payload) ~= "table" then
			return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Request payload must be a table.")
		end

		local okCall = false
		local result: any = nil

		if action == ProjectRemote.Actions.List then
			local keysOk, keyCount = checkAllowedKeys(payload, emptyKeys)
			if not keysOk or keyCount ~= 0 then
				return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Malformed request payload.")
			end
			okCall, result = pcall(function(): any
				return service.listProjects(player)
			end)
		elseif action == ProjectRemote.Actions.Save then
			local keysOk, keyCount = checkAllowedKeys(payload, saveKeys)
			if not keysOk or keyCount < 1 or keyCount > 2 then
				return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Malformed request payload.")
			end
			local projectName = rawget(payload, "projectName")
			if type(projectName) ~= "string" or #projectName > 256 then
				return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Project name payload is invalid.")
			end
			local replaceProjectId = rawget(payload, "replaceProjectId")
			if replaceProjectId ~= nil then
				if type(replaceProjectId) ~= "string" or #replaceProjectId < 1 or #replaceProjectId > 64 then
					return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Malformed replacement reference.")
				end
			end
			okCall, result = pcall(function(): any
				return service.saveProject(player, projectName, replaceProjectId)
			end)
		else
			local keysOk, keyCount = checkAllowedKeys(payload, idKeys)
			if not keysOk or keyCount ~= 1 then
				return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Malformed request payload.")
			end
			local projectId = rawget(payload, "projectId")
			if type(projectId) ~= "string" or #projectId < 1 or #projectId > 64 then
				return failure(requestId, ProjectRemote.ResultCodes.InvalidRequest, "Project identifier is required.")
			end
			okCall, result = pcall(function(): any
				if action == ProjectRemote.Actions.Load then
					return service.loadProject(player, projectId)
				end
				return service.deleteProject(player, projectId)
			end)
		end

		if not okCall or type(result) ~= "table" then
			return failure(requestId, ProjectRemote.ResultCodes.StorageUnavailable, "Unable to complete saved-project request.")
		end
		return responseFromService(requestId, result)
	end

	function handler.cleanupPlayer(player: any): ()
		local userId = getUserId(player)
		if userId ~= nil then
			rateStatesByUserId[userId] = nil
		end
	end

	return handler
end

local defaultHandler: any? = nil

local function getDefaultHandler(): any
	if defaultHandler == nil then
		defaultHandler = ProjectRemoteHandler.create(ProjectService.create())
	end
	return defaultHandler
end

function ProjectRemoteHandler.handleRequest(player: any, request: any): any
	return getDefaultHandler().handleRequest(player, request)
end

function ProjectRemoteHandler.cleanupPlayer(player: any): ()
	if defaultHandler ~= nil then
		defaultHandler.cleanupPlayer(player)
	end
end

return table.freeze(ProjectRemoteHandler)
