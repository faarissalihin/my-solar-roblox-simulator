--!strict
-- Call require(...).run() manually in Roblox Studio; this module does not auto-run.

local PhysicalConfig = require(script.Parent:WaitForChild("PhysicalConfig"))
local Validation = require(script.Parent:WaitForChild("Validation"))

local ValidationSelfCheck = {}

local NAN = math.huge - math.huge

local function copyDefaults(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

local function snapshot(config: { [string]: any }): { [string]: any }
	local copy: { [string]: any } = {}
	for key, value in pairs(config) do
		copy[key] = value
	end
	return copy
end

local function keyCount(config: { [string]: any }): number
	local count = 0
	for _ in pairs(config) do
		count += 1
	end
	return count
end

local function assertUnchanged(config: { [string]: any }, before: { [string]: any }, label: string): ()
	assert(keyCount(config) == keyCount(before), label .. ": key count changed")
	for key, value in pairs(before) do
		assert(config[key] == value, label .. ": value changed for " .. tostring(key))
	end
end

local function expectValid(config: { [string]: any }, label: string): any
	local result = Validation.validate(config)
	assert(result.isValid == true, label .. ": expected valid")
	assert(result.normalizedConfig ~= nil, label .. ": expected normalizedConfig")
	assert(#result.errors == 0, label .. ": expected no errors")
	assert(next(result.fieldErrors) == nil, label .. ": expected no fieldErrors")
	return result
end

local function expectInvalid(config: any, expectedField: string?, label: string): any
	local result = Validation.validate(config)
	assert(result.isValid == false, label .. ": expected invalid")
	assert(result.normalizedConfig == nil, label .. ": expected no normalizedConfig")
	assert(#result.errors > 0, label .. ": expected errors")
	if expectedField ~= nil then
		assert(result.fieldErrors[expectedField] ~= nil, label .. ": expected field error for " .. expectedField)
	end
	return result
end

function ValidationSelfCheck.run(): boolean
	local defaults = copyDefaults()
	local defaultsBefore = snapshot(defaults)
	local defaultResult = expectValid(defaults, "default configuration")
	assert(defaultResult.normalizedConfig ~= nil)
	assert(defaultResult.normalizedConfig ~= defaults, "normalizedConfig should be a new table")
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		assert(defaultResult.normalizedConfig[fieldId] == defaults[fieldId], "default normalized value mismatch for " .. fieldId)
	end
	assertUnchanged(defaults, defaultsBefore, "valid input mutation check")

	local validCases = {
		{ field = "panel_rating_wp", value = 100 },
		{ field = "panel_rating_wp", value = 1000 },
		{ field = "array_spacing_m", value = 1.0 },
		{ field = "array_spacing_m", value = 20.0 },
		{ field = "panel_count", value = 1 },
		{ field = "panel_count", value = 500001 },
		{ field = "panel_count", value = 10000000 },
		{ field = "land_area_ha", value = 0.001 },
		{ field = "land_area_ha", value = 1000000 },
		{ field = "farm_layout", value = "rectangular" },
		{ field = "farm_layout", value = "land_fitted" },
		{ field = "farm_layout", value = "custom" },
	}
	for _, case in ipairs(validCases) do
		local config = copyDefaults()
		config[case.field] = case.value
		expectValid(config, string.format("valid %s=%s", case.field, tostring(case.value)))
	end

	local invalidRangeCases = {
		{ field = "panel_rating_wp", value = 99 },
		{ field = "panel_rating_wp", value = 1001 },
		{ field = "array_spacing_m", value = 0.9 },
		{ field = "array_spacing_m", value = 20.1 },
	}
	for _, case in ipairs(invalidRangeCases) do
		local config = copyDefaults()
		config[case.field] = case.value
		local result = expectInvalid(config, case.field, string.format("invalid range %s", case.field))
		assert(result.fieldErrors[case.field].code == Validation.ErrorCodes.AcceptedRangeViolation)
		assert(result.fieldErrors[case.field].classification == PhysicalConfig.Classifications.Approved)
	end

	local invalidTypeOrRuleCases = {
		{ field = "panel_count", value = 0, code = Validation.ErrorCodes.ProvisionalRuleViolation, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "panel_count", value = 1.5, code = Validation.ErrorCodes.NotInteger, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "panel_count", value = "500000", code = Validation.ErrorCodes.InvalidType, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "panel_rating_wp", value = "550", code = Validation.ErrorCodes.InvalidType, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "panel_rating_wp", value = NAN, code = Validation.ErrorCodes.NotFinite, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "panel_rating_wp", value = math.huge, code = Validation.ErrorCodes.NotFinite, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "panel_rating_wp", value = -math.huge, code = Validation.ErrorCodes.NotFinite, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "land_area_ha", value = 0.0009, code = Validation.ErrorCodes.ProvisionalRuleViolation, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "panel_azimuth_deg", value = 180.5, code = Validation.ErrorCodes.NotInteger, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "panel_tilt_deg", value = 15.5, code = Validation.ErrorCodes.NotInteger, classification = PhysicalConfig.Classifications.Provisional },
		{ field = "farm_layout", value = "invalid", code = Validation.ErrorCodes.InvalidFarmLayout, classification = PhysicalConfig.Classifications.Approved },
		{ field = "farm_layout", value = 1, code = Validation.ErrorCodes.InvalidType, classification = PhysicalConfig.Classifications.Provisional },
	}
	for _, case in ipairs(invalidTypeOrRuleCases) do
		local config = copyDefaults()
		config[case.field] = case.value
		local result = expectInvalid(config, case.field, string.format("invalid %s", case.field))
		assert(result.fieldErrors[case.field].code == case.code, "unexpected code for " .. case.field)
		assert(result.fieldErrors[case.field].classification == case.classification, "unexpected classification for " .. case.field)
	end

	expectInvalid("not a table", nil, "non-table string")
	expectInvalid(nil, nil, "non-table nil")
	expectInvalid(42, nil, "non-table number")

	local missingConfig = copyDefaults()
	missingConfig.panel_rating_wp = nil
	local missingResult = expectInvalid(missingConfig, "panel_rating_wp", "missing field")
	assert(missingResult.fieldErrors.panel_rating_wp.code == Validation.ErrorCodes.MissingField)

	local emptyValueConfig = copyDefaults()
	emptyValueConfig.farm_layout = ""
	local emptyResult = expectInvalid(emptyValueConfig, "farm_layout", "empty value")
	assert(emptyResult.fieldErrors.farm_layout.code == Validation.ErrorCodes.MissingValue)

	local unknownConfig = copyDefaults()
	unknownConfig.extra_field = "not allowed"
	local unknownResult = expectInvalid(unknownConfig, "extra_field", "unknown field")
	assert(unknownResult.fieldErrors.extra_field.code == Validation.ErrorCodes.UnknownField)

	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		local wrongTypeConfig = copyDefaults()
		wrongTypeConfig[fieldId] = true
		expectInvalid(wrongTypeConfig, fieldId, "all-field type check " .. fieldId)

		local missingFieldConfig = copyDefaults()
		missingFieldConfig[fieldId] = nil
		expectInvalid(missingFieldConfig, fieldId, "all-field missing check " .. fieldId)
	end

	local invalidConfig = copyDefaults()
	invalidConfig.panel_rating_wp = 99
	local invalidBefore = snapshot(invalidConfig)
	expectInvalid(invalidConfig, "panel_rating_wp", "invalid input mutation check")
	assertUnchanged(invalidConfig, invalidBefore, "invalid input mutation check")

	local orderingConfig = copyDefaults()
	orderingConfig.panel_count = 0
	orderingConfig.panel_rating_wp = 99
	orderingConfig.array_spacing_m = 20.1
	orderingConfig.farm_layout = "invalid"
	orderingConfig.z_extra = 1
	orderingConfig.a_extra = 1
	local firstOrderingResult = Validation.validate(orderingConfig)
	local secondOrderingResult = Validation.validate(orderingConfig)
	assert(firstOrderingResult.isValid == false and secondOrderingResult.isValid == false)
	assert(#firstOrderingResult.errors == #secondOrderingResult.errors)
	local expectedOrder = { "panel_count", "panel_rating_wp", "array_spacing_m", "farm_layout", "a_extra", "z_extra" }
	assert(#firstOrderingResult.errors == #expectedOrder)
	for index, expectedField in ipairs(expectedOrder) do
		local firstError = firstOrderingResult.errors[index]
		local secondError = secondOrderingResult.errors[index]
		assert(firstError.field == expectedField, "deterministic order mismatch at " .. tostring(index))
		assert(secondError.field == expectedField, "deterministic second order mismatch at " .. tostring(index))
		assert(firstError.code == secondError.code and firstError.message == secondError.message)
	end

	return true
end

return table.freeze(ValidationSelfCheck)
