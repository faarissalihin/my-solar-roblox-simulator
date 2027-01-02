--!strict
-- Call require(...).run() manually in Roblox Studio server context; this module does not auto-run.

local ProjectRemoteHandler = require(script.Parent:WaitForChild("ProjectRemoteHandler"))

local ProjectRemoteHandlerSelfCheck = {}

local function fakePlayer(userId: number): any
	return { UserId = userId }
end

local function envelope(action: string, requestId: string, payload: any): any
	return {
		action = action,
		requestId = requestId,
		payload = payload,
	}
end

local function newFakeService(): any
	local service: any = {
		calls = {},
		nextResult = nil,
		nextError = nil,
	}
	local function record(action: string, first: any, second: any): any
		table.insert(service.calls, { action = action, args = { first, second } })
		if service.nextError ~= nil then
			local err = service.nextError
			service.nextError = nil
			error(err)
		end
		local result = service.nextResult
		service.nextResult = nil
		if result ~= nil then
			return result
		end
		return { success = true, code = "SUCCESS", message = "Done.", data = { action = action } }
	end
	function service.saveProject(_player: any, projectName: any, replaceProjectId: any): any
		return record("Save", projectName, replaceProjectId)
	end
	function service.listProjects(_player: any): any
		return record("List", nil, nil)
	end
	function service.loadProject(_player: any, projectId: any): any
		return record("Load", projectId, nil)
	end
	function service.deleteProject(_player: any, projectId: any): any
		return record("Delete", projectId, nil)
	end
	return service
end

function ProjectRemoteHandlerSelfCheck.run(): boolean
	local service = newFakeService()
	local handler = ProjectRemoteHandler.create(service, {
		WindowSeconds = 60,
		MaxPlayerRequestsPerWindow = 100,
		MaxActionRequestsPerWindow = 100,
	})
	local player = fakePlayer(920000001)
	local key = "user_920000001"

	-- Save payload parsing and forwarding.
	local saveResponse = handler.handleRequest(player, envelope("Save", "req-save-1", { projectName = "Solar Farm A" }))
	assert(saveResponse.success == true, "valid save failed")
	assert(saveResponse.code == "SUCCESS", "valid save code")
	assert(saveResponse.requestId == "req-save-1", "save requestId echo")
	assert(service.calls[#service.calls].action == "Save", "save not forwarded")
	assert(service.calls[#service.calls].args[1] == "Solar Farm A", "save name forwarding")
	assert(service.calls[#service.calls].args[2] == nil, "save replaceProjectId should be nil")

	local replaceResponse = handler.handleRequest(player, envelope("Save", "req-save-2", {
		projectName = "Solar Farm A",
		replaceProjectId = "project-000001",
	}))
	assert(replaceResponse.success == true, "valid replace save failed")
	assert(service.calls[#service.calls].args[2] == "project-000001", "replace id forwarding")

	-- List, Load, Delete payload parsing.
	local listResponse = handler.handleRequest(player, envelope("List", "req-list", {}))
	assert(listResponse.success == true and service.calls[#service.calls].action == "List", "list forwarding")
	local loadResponse = handler.handleRequest(player, envelope("Load", "req-load", { projectId = "project-000001" }))
	assert(loadResponse.success == true and service.calls[#service.calls].action == "Load", "load forwarding")
	assert(service.calls[#service.calls].args[1] == "project-000001", "load id forwarding")
	local deleteResponse = handler.handleRequest(player, envelope("Delete", "req-delete", { projectId = "project-000001" }))
	assert(deleteResponse.success == true and service.calls[#service.calls].action == "Delete", "delete forwarding")
	assert(service.calls[#service.calls].args[1] == "project-000001", "delete id forwarding")

	-- Invalid player and malformed envelopes/payloads.
	local callsBefore = #service.calls
	local invalidPlayerResponse = handler.handleRequest({}, envelope("List", "req-bad-player", {}))
	assert(invalidPlayerResponse.success == false and invalidPlayerResponse.code == "INVALID_PLAYER", "invalid player result")

	local nilRequestResponse = handler.handleRequest(player, nil)
	assert(nilRequestResponse.success == false and nilRequestResponse.code == "INVALID_REQUEST", "nil request result")
	local invalidRequests: { any } = {
		"not a table",
		{},
		{ action = "List", requestId = "x", payload = {}, extra = true },
		{ action = "Unknown", requestId = "x", payload = {} },
		{ action = "List", payload = {} },
		{ action = "List", requestId = "", payload = {} },
		{ action = "List", requestId = string.rep("x", 65), payload = {} },
		{ action = "List", requestId = "x", payload = "not a table" },
		{ action = "List", requestId = "x", payload = { extra = true } },
		{ action = "Save", requestId = "x", payload = {} },
		{ action = "Save", requestId = "x", payload = { projectName = 15 } },
		{ action = "Save", requestId = "x", payload = { projectName = "Solar", config = { panel_count = 1 } } },
		{ action = "Save", requestId = "x", payload = { projectName = "Solar", replaceProjectId = 5 } },
		{ action = "Save", requestId = "x", payload = { projectName = "Solar", replaceProjectId = "" } },
		{ action = "Save", requestId = "x", payload = { projectName = string.rep("a", 257) } },
		{ action = "Load", requestId = "x", payload = {} },
		{ action = "Load", requestId = "x", payload = { projectId = 5 } },
		{ action = "Load", requestId = "x", payload = { projectId = "p", extra = true } },
		{ action = "Load", requestId = "x", payload = { projectId = string.rep("p", 65) } },
		{ action = "Delete", requestId = "x", payload = {} },
		{ action = "Delete", requestId = "x", payload = { projectId = "" } },
	}
	for index, request in ipairs(invalidRequests) do
		local response = handler.handleRequest(player, request)
		assert(response.success == false, "invalid request should fail: " .. tostring(index))
		assert(response.code == "INVALID_REQUEST", "invalid request code: " .. tostring(index))
		assert(response.requestId ~= nil, "invalid request response must include requestId field")
	end
	assert(#service.calls == callsBefore, "invalid requests must not reach service")

	-- Service failure and non-table responses are sanitised.
	service.nextError = "secret datastore key user_920000001 stack trace"
	local errorResponse = handler.handleRequest(player, envelope("List", "req-error", {}))
	assert(errorResponse.success == false and errorResponse.code == "STORAGE_UNAVAILABLE", "service error result")
	assert(string.find(errorResponse.message, "secret", 1, true) == nil, "service error leaked details")
	assert(string.find(errorResponse.message, key, 1, true) == nil, "service error leaked key")
	service.nextResult = "not a table"
	local badResponse = handler.handleRequest(player, envelope("List", "req-bad-response", {}))
	assert(badResponse.success == false and badResponse.code == "STORAGE_UNAVAILABLE", "non-table service result")

	-- Service duplicate failure conflict metadata is preserved for UI confirmation.
	service.nextResult = {
		success = false,
		code = "DUPLICATE_NAME",
		message = "A project with this name already exists.",
		data = { projectId = "project-000001", projectName = "Solar Farm A" },
	}
	local duplicateResponse = handler.handleRequest(player, envelope("Save", "req-duplicate", { projectName = "Solar Farm A" }))
	assert(duplicateResponse.success == false and duplicateResponse.code == "DUPLICATE_NAME", "duplicate response")
	assert(duplicateResponse.data.projectId == "project-000001", "duplicate response project id")
	assert(duplicateResponse.data.projectName == "Solar Farm A", "duplicate response project name")

	-- Per-player and per-action rate limiting plus cleanup.
	local rateService = newFakeService()
	local rateHandler = ProjectRemoteHandler.create(rateService, {
		WindowSeconds = 60,
		MaxPlayerRequestsPerWindow = 3,
		MaxActionRequestsPerWindow = 2,
	})
	local ratePlayer = fakePlayer(920000002)
	local first = rateHandler.handleRequest(ratePlayer, envelope("Save", "r1", { projectName = "A" }))
	local second = rateHandler.handleRequest(ratePlayer, envelope("Save", "r2", { projectName = "B" }))
	local thirdSave = rateHandler.handleRequest(ratePlayer, envelope("Save", "r3", { projectName = "C" }))
	assert(first.success and second.success, "rate setup requests")
	assert(thirdSave.success == false and thirdSave.code == "THROTTLED", "per-action throttle")
	assert(#rateService.calls == 2, "throttled request reached service")
	local listAllowed = rateHandler.handleRequest(ratePlayer, envelope("List", "r4", {}))
	assert(listAllowed.success == true, "different action should remain allowed")
	local loadThrottled = rateHandler.handleRequest(ratePlayer, envelope("Load", "r5", { projectId = "project-000001" }))
	assert(loadThrottled.success == false and loadThrottled.code == "THROTTLED", "per-player throttle")
	rateHandler.cleanupPlayer(ratePlayer)
	local afterCleanup = rateHandler.handleRequest(ratePlayer, envelope("List", "r6", {}))
	assert(afterCleanup.success == true, "cleanupPlayer should clear rate state")

	return true
end

return table.freeze(ProjectRemoteHandlerSelfCheck)
