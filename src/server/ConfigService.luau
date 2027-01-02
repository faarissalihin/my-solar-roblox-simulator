--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local Validation = require(Shared:WaitForChild("Validation"))
local ConfigRemote = require(Shared:WaitForChild("ConfigRemote"))

export type RequestResult = {
	success: boolean,
	code: string,
	message: string,
	revision: number?,
	config: { [string]: any }?,
	errors: { any }?,
}

type PlayerState = {
	config: { [string]: any },
	revision: number,
	windowStart: number,
	windowCount: number,
}

local ConfigService = {}

-- Operational anti-abuse controls only; these are not domain validation limits.
ConfigService.OperationalLimits = table.freeze({
	WindowSeconds = 1,
	MaxRequestsPerWindow = 30,
})

local statesByUserId: { [number]: PlayerState } = {}
local initialized = false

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
	return userId
end

local function createDefaultConfig(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

local function copyConfig(config: { [string]: any }): { [string]: any }
	local copy: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		copy[fieldId] = config[fieldId]
	end
	return copy
end

local function getOrCreateStateByUserId(userId: number): PlayerState
	local existing = statesByUserId[userId]
	if existing ~= nil then
		return existing
	end
	local state: PlayerState = {
		config = createDefaultConfig(),
		revision = 0,
		windowStart = os.clock(),
		windowCount = 0,
	}
	statesByUserId[userId] = state
	return state
end

local function makeResult(
	success: boolean,
	code: string,
	message: string,
	state: PlayerState,
	errors: { any }?
): RequestResult
	local result: RequestResult = {
		success = success,
		code = code,
		message = message,
		revision = state.revision,
		config = copyConfig(state.config),
	}
	if errors ~= nil then
		result.errors = errors
	end
	return result
end

local function consumeRateLimit(state: PlayerState): boolean
	local limits = ConfigService.OperationalLimits
	local now = os.clock()
	if now - state.windowStart >= limits.WindowSeconds then
		state.windowStart = now
		state.windowCount = 0
	end
	if state.windowCount >= limits.MaxRequestsPerWindow then
		return false
	end
	state.windowCount += 1
	return true
end

local function hasOnlyKeys(request: { [any]: any }, allowed: { [string]: boolean }, expectedCount: number): boolean
	local count = 0
	for key in pairs(request) do
		if type(key) ~= "string" or allowed[key] ~= true then
			return false
		end
		count += 1
	end
	return count == expectedCount
end

local actionOnlyKeys = table.freeze({
	action = true,
})

local updateFieldKeys = table.freeze({
	action = true,
	field = true,
	value = true,
})

function ConfigService.init(): ()
	if initialized then
		return
	end
	initialized = true
	Players.PlayerAdded:Connect(function(player: Player): ()
		ConfigService.ensurePlayer(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player): ()
		ConfigService.removePlayer(player)
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		ConfigService.ensurePlayer(player)
	end
end

function ConfigService.ensurePlayer(player: Player): ()
	local userId = getUserId(player)
	if userId ~= nil then
		getOrCreateStateByUserId(userId)
	end
end

function ConfigService.removePlayer(player: Player): ()
	local userId = getUserId(player)
	if userId ~= nil then
		statesByUserId[userId] = nil
	end
end

function ConfigService.getSnapshot(player: Player): { [string]: any }?
	local userId = getUserId(player)
	if userId == nil then
		return nil
	end
	local state = getOrCreateStateByUserId(userId)
	return copyConfig(state.config)
end

-- Server-only atomic configuration application for validated project loads; never exposed through PhysicalConfigRemote.
function ConfigService.applyValidatedConfig(player: Player, config: any): RequestResult
	local userId = getUserId(player)
	if userId == nil then
		return {
			success = false,
			code = ConfigRemote.ResultCodes.InvalidPlayer,
			message = "Requesting player is not valid.",
		}
	end

	local state = getOrCreateStateByUserId(userId)
	local validationResult = Validation.validate(config)
	if not validationResult.isValid or validationResult.normalizedConfig == nil then
		return makeResult(false, ConfigRemote.ResultCodes.ValidationFailed, "Configuration snapshot rejected.", state, validationResult.errors)
	end

	state.config = validationResult.normalizedConfig
	state.revision += 1
	return makeResult(true, ConfigRemote.ResultCodes.Ok, "Configuration applied.", state)
end

local function applyFieldUpdate(player: Player, fieldId: string, value: any): RequestResult
	local userId = getUserId(player)
	if userId == nil then
		return {
			success = false,
			code = ConfigRemote.ResultCodes.InvalidPlayer,
			message = "Requesting player is not valid.",
		}
	end

	local state = getOrCreateStateByUserId(userId)
	local fields: any = PhysicalConfig.Fields
	if type(fieldId) ~= "string" or fields[fieldId] == nil then
		return makeResult(false, ConfigRemote.ResultCodes.InvalidField, "Unknown configuration field.", state)
	end

	local candidate = copyConfig(state.config)
	candidate[fieldId] = value
	local validationResult = Validation.validate(candidate)
	if not validationResult.isValid or validationResult.normalizedConfig == nil then
		return makeResult(false, ConfigRemote.ResultCodes.ValidationFailed, "Configuration update rejected.", state, validationResult.errors)
	end

	state.config = validationResult.normalizedConfig
	state.revision += 1
	return makeResult(true, ConfigRemote.ResultCodes.Ok, "Configuration updated.", state)
end

local function applyReset(player: Player): RequestResult
	local userId = getUserId(player)
	if userId == nil then
		return {
			success = false,
			code = ConfigRemote.ResultCodes.InvalidPlayer,
			message = "Requesting player is not valid.",
		}
	end

	local state = getOrCreateStateByUserId(userId)
	local candidate = createDefaultConfig()
	local validationResult = Validation.validate(candidate)
	if not validationResult.isValid or validationResult.normalizedConfig == nil then
		return makeResult(false, ConfigRemote.ResultCodes.ValidationFailed, "Default configuration failed validation.", state, validationResult.errors)
	end

	state.config = validationResult.normalizedConfig
	state.revision += 1
	return makeResult(true, ConfigRemote.ResultCodes.Ok, "Configuration reset to defaults.", state)
end

function ConfigService.handleRequest(player: Player, request: any): RequestResult
	local userId = getUserId(player)
	if userId == nil then
		return {
			success = false,
			code = ConfigRemote.ResultCodes.InvalidPlayer,
			message = "Requesting player is not valid.",
		}
	end

	local state = getOrCreateStateByUserId(userId)
	if not consumeRateLimit(state) then
		return makeResult(false, ConfigRemote.ResultCodes.RateLimited, "Too many configuration requests. Try again shortly.", state)
	end

	if type(request) ~= "table" then
		return makeResult(false, ConfigRemote.ResultCodes.InvalidRequest, "Request must be a table.", state)
	end

	local action = rawget(request, "action")
	if type(action) ~= "string" then
		return makeResult(false, ConfigRemote.ResultCodes.InvalidRequest, "Request action is required.", state)
	end

	if action == ConfigRemote.Actions.Get then
		if not hasOnlyKeys(request, actionOnlyKeys, 1) then
			return makeResult(false, ConfigRemote.ResultCodes.InvalidRequest, "Malformed request.", state)
		end
		return makeResult(true, ConfigRemote.ResultCodes.Ok, "Configuration retrieved.", state)
	elseif action == ConfigRemote.Actions.UpdateField then
		if not hasOnlyKeys(request, updateFieldKeys, 3) then
			return makeResult(false, ConfigRemote.ResultCodes.InvalidRequest, "Malformed request.", state)
		end
		local fieldId = rawget(request, "field")
		local value = rawget(request, "value")
		if type(fieldId) ~= "string" then
			return makeResult(false, ConfigRemote.ResultCodes.InvalidRequest, "Request field must be a string.", state)
		end
		if value == nil then
			return makeResult(false, ConfigRemote.ResultCodes.InvalidRequest, "Request value is required.", state)
		end
		return applyFieldUpdate(player, fieldId, value)
	elseif action == ConfigRemote.Actions.Reset then
		if not hasOnlyKeys(request, actionOnlyKeys, 1) then
			return makeResult(false, ConfigRemote.ResultCodes.InvalidRequest, "Malformed request.", state)
		end
		return applyReset(player)
	else
		return makeResult(false, ConfigRemote.ResultCodes.InvalidRequest, "Unknown request action.", state)
	end
end

return table.freeze(ConfigService)
