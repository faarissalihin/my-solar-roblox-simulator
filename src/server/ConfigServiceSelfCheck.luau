--!strict
-- Call require(...).run() manually in Roblox Studio server context; this module does not auto-run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local Validation = require(Shared:WaitForChild("Validation"))
local ConfigRemote = require(Shared:WaitForChild("ConfigRemote"))
local ConfigService = require(script.Parent:WaitForChild("ConfigService"))

local ConfigServiceSelfCheck = {}

local function fakePlayer(userId: number): any
	return { UserId = userId }
end

local function copyDefaults(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

local function assertConfigEquals(actual: { [string]: any }, expected: { [string]: any }, label: string): ()
	local count = 0
	for _ in pairs(actual) do
		count += 1
	end
	assert(count == #PhysicalConfig.FieldOrder, label .. ": unexpected field count")
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		assert(actual[fieldId] == expected[fieldId], string.format("%s: mismatch for %s", label, fieldId))
	end
end

local function getResponse(player: any, label: string): any
	local result = ConfigService.handleRequest(player, { action = ConfigRemote.Actions.Get })
	assert(result.success == true, label .. ": get failed")
	assert(result.code == ConfigRemote.ResultCodes.Ok, label .. ": unexpected get code")
	assert(result.config ~= nil, label .. ": missing snapshot")
	return result
end

local function getConfig(player: any, label: string): { [string]: any }
	return getResponse(player, label).config :: any
end

local function updateField(player: any, fieldId: string, value: any): any
	return ConfigService.handleRequest(player, {
		action = ConfigRemote.Actions.UpdateField,
		field = fieldId,
		value = value,
	})
end

function ConfigServiceSelfCheck.run(): boolean
	local playerA = fakePlayer(-900000001)
	local playerB = fakePlayer(-900000002)
	local revisionPlayer = fakePlayer(-900000003)
	local rateLimitPlayer = fakePlayer(-900000005)
	local removalPlayer = fakePlayer(-900000004)

	ConfigService.removePlayer(playerA)
	ConfigService.removePlayer(playerB)
	ConfigService.removePlayer(revisionPlayer)
	ConfigService.removePlayer(rateLimitPlayer)
	ConfigService.removePlayer(removalPlayer)

	local defaults = copyDefaults()

	-- 1. Initial state uses all seven defaults.
	local initialResponse = getResponse(playerA, "initial defaults")
	assertConfigEquals(initialResponse.config :: any, defaults, "initial defaults")
	assert(initialResponse.revision == 0, "initial revision should be 0")

	-- Get does not increment revision.
	local getOnlyPlayer = getResponse(revisionPlayer, "get revision first")
	local getOnlyPlayerSecond = getResponse(revisionPlayer, "get revision second")
	assert(getOnlyPlayer.revision == 0, "initial revision should be 0 for get-only player")
	assert(getOnlyPlayerSecond.revision == 0, "get must not increment revision")
	assertConfigEquals(getOnlyPlayerSecond.config :: any, defaults, "get-only player defaults")

	-- 2. Two players receive independent configurations.
	local initialB = getConfig(playerB, "initial defaults B")
	assertConfigEquals(initialB, defaults, "initial defaults B")
	local updateA = updateField(playerA, "panel_count", 500001)
	assert(updateA.success == true, "independent update A")
	assert(updateA.config ~= nil, "independent update A snapshot")
	assert(updateA.config.panel_count == 500001)
	assert(updateA.revision == 1, "independent update A revision")
	local afterA = getConfig(playerA, "independent A")
	local afterB = getConfig(playerB, "independent B")
	assert(afterA.panel_count == 500001, "player A update failed")
	assert(afterB.panel_count == 500000, "player B should remain independent")
	local updateB = updateField(playerB, "panel_rating_wp", 800)
	assert(updateB.success == true, "independent update B")
	assert(getConfig(playerA, "independent A after B").panel_rating_wp == 550, "player A should remain independent after B update")
	assert(getConfig(playerB, "independent B after B").panel_rating_wp == 800, "player B update failed")

	-- 3. Valid field update succeeds.
	local validUpdate = updateField(playerA, "array_spacing_m", 10.0)
	assert(validUpdate.success == true, "valid field update")
	assert(validUpdate.code == ConfigRemote.ResultCodes.Ok, "valid update code")
	assert(validUpdate.config ~= nil and validUpdate.config.array_spacing_m == 10.0, "valid update value")
	assert(validUpdate.revision ~= nil and validUpdate.revision == 2, "valid update revision")

	-- 4/5. Invalid update is rejected and previous state is unchanged.
	local beforeInvalidResponse = getResponse(playerA, "before invalid")
	local beforeInvalid = beforeInvalidResponse.config :: any
	local beforeRevision = beforeInvalidResponse.revision
	local invalidUpdate = updateField(playerA, "panel_rating_wp", 99)
	assert(invalidUpdate.success == false, "invalid update should fail")
	assert(invalidUpdate.code == ConfigRemote.ResultCodes.ValidationFailed, "invalid update code")
	assert(invalidUpdate.revision == beforeRevision, "invalid update must not increment revision")
	assert(invalidUpdate.errors ~= nil and #invalidUpdate.errors > 0, "invalid update errors")
	assert(invalidUpdate.errors[1].code == Validation.ErrorCodes.AcceptedRangeViolation, "invalid update validation code")
	assert(invalidUpdate.errors[1].classification == PhysicalConfig.Classifications.Approved, "invalid update classification")
	local afterInvalid = getConfig(playerA, "after invalid")
	assertConfigEquals(afterInvalid, beforeInvalid, "invalid update state retention")
	local afterInvalidGet = getResponse(playerA, "after invalid revision")
	assert(afterInvalidGet.revision == beforeRevision, "invalid update revision retention")

	-- 6. Unknown field is rejected without revision change.
	local unknownFieldUpdate = updateField(playerA, "unknown_field", 180)
	assert(unknownFieldUpdate.success == false, "unknown field should fail")
	assert(unknownFieldUpdate.code == ConfigRemote.ResultCodes.InvalidField, "unknown field code")
	assert(unknownFieldUpdate.revision == beforeRevision, "unknown field must not increment revision")
	assertConfigEquals(getConfig(playerA, "after unknown field"), beforeInvalid, "unknown field state retention")

	-- 7. Malformed request is rejected without revision change.
	local malformedRequests = {
		"not a table",
		{},
		{ action = "unknown_action" },
		{ action = ConfigRemote.Actions.Get, unexpected = true },
		{ action = ConfigRemote.Actions.UpdateField, field = "panel_count" },
		{ action = ConfigRemote.Actions.UpdateField, field = 5, value = 1 },
		{ action = ConfigRemote.Actions.UpdateField, field = "panel_count", value = 1, extra = true },
	}
	for index, request in ipairs(malformedRequests) do
		local result = ConfigService.handleRequest(playerA, request)
		assert(result.success == false, "malformed request should fail: " .. tostring(index))
		assert(result.code == ConfigRemote.ResultCodes.InvalidRequest, "malformed request code: " .. tostring(index))
		assert(result.revision == beforeRevision, "malformed request must not increment revision: " .. tostring(index))
	end
	assertConfigEquals(getConfig(playerA, "after malformed"), beforeInvalid, "malformed request state retention")

	-- 8. Client cannot change another player's state or supply identity.
	local beforeB = getConfig(playerB, "before cross-player")
	local crossPlayer = ConfigService.handleRequest(playerA, {
		action = ConfigRemote.Actions.UpdateField,
		field = "panel_count",
		value = 10,
		playerId = playerB.UserId,
	})
	assert(crossPlayer.success == false, "cross-player identity injection should fail")
	assert(crossPlayer.code == ConfigRemote.ResultCodes.InvalidRequest, "cross-player code")
	assert(crossPlayer.revision == beforeRevision, "cross-player request must not increment revision")
	assertConfigEquals(getConfig(playerB, "after cross-player"), beforeB, "cross-player state retention")

	-- 9. Client cannot inject additional fields or replace full state.
	local fullStateAttempt = ConfigService.handleRequest(playerA, {
		action = ConfigRemote.Actions.UpdateField,
		field = "panel_count",
		value = 10,
		panel_rating_wp = 800,
	})
	assert(fullStateAttempt.success == false, "full-state injection should fail")
	assert(fullStateAttempt.code == ConfigRemote.ResultCodes.InvalidRequest, "full-state injection code")
	assert(fullStateAttempt.revision == beforeRevision, "full-state injection must not increment revision")
	local replacementAttempt = ConfigService.handleRequest(playerA, {
		action = "replace",
		config = { panel_count = 1 },
	})
	assert(replacementAttempt.success == false, "state replacement should fail")
	assert(replacementAttempt.code == ConfigRemote.ResultCodes.InvalidRequest, "state replacement code")
	assert(replacementAttempt.revision == beforeRevision, "state replacement must not increment revision")
	assertConfigEquals(getConfig(playerA, "after injection attempts"), beforeInvalid, "injection state retention")

	-- 10. Returned snapshots cannot mutate internal server state.
	local mutableSnapshot = getConfig(playerA, "snapshot mutation before")
	mutableSnapshot.panel_count = 1
	mutableSnapshot.farm_layout = "custom"
	mutableSnapshot.extra_field = "injected"
	local freshSnapshot = getConfig(playerA, "snapshot mutation after")
	assert(freshSnapshot.panel_count == beforeInvalid.panel_count, "snapshot mutation leaked panel_count")
	assert(freshSnapshot.farm_layout == beforeInvalid.farm_layout, "snapshot mutation leaked farm_layout")
	assert(freshSnapshot.extra_field == nil, "snapshot mutation leaked extra field")
	assertConfigEquals(freshSnapshot, beforeInvalid, "snapshot mutation isolation")

	-- 12. Existing WP2 validation is used for candidate updates.
	local invalidTypeUpdate = updateField(playerA, "farm_layout", 1)
	assert(invalidTypeUpdate.success == false, "type update should fail")
	assert(invalidTypeUpdate.revision == beforeRevision, "type update must not increment revision")
	assert(invalidTypeUpdate.errors ~= nil and invalidTypeUpdate.errors[1].code == Validation.ErrorCodes.InvalidType, "type error code")
	assert(invalidTypeUpdate.errors[1].classification == PhysicalConfig.Classifications.Provisional, "type error classification")
	local invalidMinUpdate = updateField(playerA, "panel_count", 0)
	assert(invalidMinUpdate.success == false, "min update should fail")
	assert(invalidMinUpdate.revision == beforeRevision, "min update must not increment revision")
	assert(invalidMinUpdate.errors ~= nil and invalidMinUpdate.errors[1].code == Validation.ErrorCodes.ProvisionalRuleViolation, "min error code")

	-- Reset path uses server defaults only and increments revision exactly once.
	local resetResult = ConfigService.handleRequest(playerA, { action = ConfigRemote.Actions.Reset })
	assert(resetResult.success == true, "reset should succeed")
	assert(resetResult.config ~= nil, "reset snapshot missing")
	assertConfigEquals(resetResult.config :: any, defaults, "reset defaults")
	assert(resetResult.revision == beforeRevision + 1, "reset must increment revision exactly once")
	local afterResetResponse = getResponse(playerA, "after reset revision")
	assert(afterResetResponse.revision == beforeRevision + 1, "get after reset must not increment revision")
	assertConfigEquals(afterResetResponse.config :: any, defaults, "after reset defaults")

	-- Reset the test rate-limit window before the atomic-apply block so its extra Get requests stay within limits.
	task.wait(ConfigService.OperationalLimits.WindowSeconds + 0.05)

	-- Server-only atomic applyValidatedConfig validates the full seven-field snapshot and updates revision once.
	local applyCandidate = copyDefaults()
	applyCandidate.panel_count = 600000
	applyCandidate.array_spacing_m = 12.5
	applyCandidate.farm_layout = "land_fitted"
	local beforeApply = getResponse(playerA, "before atomic apply")
	local applyResult = ConfigService.applyValidatedConfig(playerA, applyCandidate)
	assert(applyResult.success == true, "applyValidatedConfig should succeed")
	assert(applyResult.code == ConfigRemote.ResultCodes.Ok, "applyValidatedConfig code")
	assert(applyResult.config ~= nil, "applyValidatedConfig snapshot missing")
	assertConfigEquals(applyResult.config :: any, applyCandidate, "applyValidatedConfig snapshot")
	assert(applyResult.revision == (beforeApply.revision :: number) + 1, "applyValidatedConfig revision")
	local afterApply = getResponse(playerA, "after atomic apply")
	assert(afterApply.revision == applyResult.revision, "get after apply must not increment revision")
	assertConfigEquals(afterApply.config :: any, applyCandidate, "after apply state")

	local applyRevisionBefore = afterApply.revision
	local incompleteApply = copyDefaults()
	incompleteApply.panel_tilt_deg = nil
	local incompleteResult = ConfigService.applyValidatedConfig(playerA, incompleteApply)
	assert(incompleteResult.success == false, "incomplete snapshot must be rejected")
	assert(incompleteResult.code == ConfigRemote.ResultCodes.ValidationFailed, "incomplete snapshot code")
	assert(incompleteResult.revision == applyRevisionBefore, "incomplete snapshot must not increment revision")
	assertConfigEquals(getConfig(playerA, "after incomplete apply"), applyCandidate, "incomplete apply state retention")

	local extraApply = copyDefaults()
	extraApply.extra_field = "not allowed"
	local extraResult = ConfigService.applyValidatedConfig(playerA, extraApply)
	assert(extraResult.success == false, "unknown field snapshot must be rejected")
	assert(extraResult.revision == applyRevisionBefore, "unknown field apply must not increment revision")
	assertConfigEquals(getConfig(playerA, "after extra field apply"), applyCandidate, "extra field apply state retention")

	local invalidPlayer = { UserId = "invalid" }
	local invalidPlayerResult = ConfigService.applyValidatedConfig(invalidPlayer :: any, copyDefaults())
	assert(invalidPlayerResult.success == false, "invalid player apply must be rejected")
	assert(invalidPlayerResult.code == ConfigRemote.ResultCodes.InvalidPlayer, "invalid player apply code")

	-- 11. Player removal cleans up session state.
	ConfigService.removePlayer(removalPlayer)
	local removalUpdate = updateField(removalPlayer, "panel_count", 500001)
	assert(removalUpdate.success == true, "removal setup update")
	ConfigService.removePlayer(removalPlayer)
	local afterRemoval = getConfig(removalPlayer, "after removal")
	assertConfigEquals(afterRemoval, defaults, "player removal cleanup defaults")

	-- Operational rate-limit coverage.
	local rateBaseline = getResponse(rateLimitPlayer, "rate limit baseline")
	assert(rateBaseline.revision == 0, "rate baseline revision should be 0")
	local rateConfig = rateBaseline.config :: any
	for index = 2, ConfigService.OperationalLimits.MaxRequestsPerWindow do
		local accepted = getResponse(rateLimitPlayer, "rate limit accepted " .. tostring(index))
		assert(accepted.revision == rateBaseline.revision, "accepted request changed revision")
	end
	local rateLimited = ConfigService.handleRequest(rateLimitPlayer, {
		action = ConfigRemote.Actions.UpdateField,
		field = "panel_count",
		value = 500001,
	})
	assert(rateLimited.success == false, "rate limited request should fail")
	assert(rateLimited.code == ConfigRemote.ResultCodes.RateLimited, "rate limited code")
	assert(rateLimited.revision == rateBaseline.revision, "rate limited request must not increment revision")
	assertConfigEquals(rateLimited.config :: any, rateConfig, "rate limited request must not modify configuration")
	task.wait(ConfigService.OperationalLimits.WindowSeconds + 0.05)
	local afterWindow = getResponse(rateLimitPlayer, "rate limit after window")
	assert(afterWindow.revision == rateBaseline.revision, "get after window must not increment revision")
	assertConfigEquals(afterWindow.config :: any, rateConfig, "rate limit after window configuration")

	ConfigService.removePlayer(playerA)
	ConfigService.removePlayer(playerB)
	ConfigService.removePlayer(revisionPlayer)
	ConfigService.removePlayer(rateLimitPlayer)
	ConfigService.removePlayer(removalPlayer)

	return true
end

return table.freeze(ConfigServiceSelfCheck)
