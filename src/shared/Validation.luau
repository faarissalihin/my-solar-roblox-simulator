--!strict

local PhysicalConfig = require(script.Parent:WaitForChild("PhysicalConfig"))

local Validation = {}

export type ValidationError = {
	field: string?,
	code: string,
	message: string,
	classification: string?,
}

export type ValidationResult = {
	isValid: boolean,
	errors: { ValidationError },
	fieldErrors: { [string]: ValidationError },
	normalizedConfig: { [string]: any }?,
}

Validation.ErrorCodes = table.freeze({
	InvalidConfig = "invalid_config",
	MissingField = "missing_field",
	MissingValue = "missing_value",
	UnknownField = "unknown_field",
	InvalidType = "invalid_type",
	NotFinite = "not_finite",
	NotInteger = "not_integer",
	AcceptedRangeViolation = "accepted_range_violation",
	ProvisionalRuleViolation = "provisional_rule_violation",
	InvalidFarmLayout = "invalid_farm_layout",
})

Validation.UnresolvedRules = table.freeze({
	panel_count = "No fixed maximum or UI cap is enforced; the provisional minimum is 1.",
	panel_rating_wp = "Accepted range is enforced from PhysicalConfig; precision, increment and validation details remain Provisional/Requires testing.",
	land_area_ha = "Provisional minimum 0.001 ha is enforced; maximum, precision and increment remain unresolved.",
	array_spacing_m = "Accepted range is enforced from PhysicalConfig; precision, increment and validation details remain Provisional/Requires testing.",
	panel_azimuth_deg = "Only integer/type checking is enforced; proposed 0–359° range and clockwise-from-north convention remain Provisional and are not adopted as Approved.",
	panel_tilt_deg = "Only integer/type checking is enforced; proposed 0–90° range remains Provisional and is not adopted as Approved.",
	farm_layout = "Closed list is enforced; custom block geometry and placement validation belong to WP5.",
})

-- These are the explicitly documented provisional prototype rules for WP2; accepted ranges come from PhysicalConfig.
local provisionalRules: { [string]: { min: number?, max: number? } } = {
	panel_count = { min = 1 },
	land_area_ha = { min = 0.001 },
}

local function isFiniteNumber(value: any): boolean
	if type(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isIntegerNumber(value: any): boolean
	return isFiniteNumber(value) and math.floor(value) == value
end

local function addError(
	sink: { errors: { ValidationError }, fieldErrors: { [string]: ValidationError } },
	field: string?,
	code: string,
	message: string,
	classification: string?
): ()
	local errorItem: ValidationError = {
		field = field,
		code = code,
		message = message,
		classification = classification,
	}
	table.insert(sink.errors, errorItem)
	if field ~= nil and sink.fieldErrors[field] == nil then
		sink.fieldErrors[field] = errorItem
	end
end

local function validateFieldValue(
	fieldId: string,
	field: any,
	value: any,
	sink: { errors: { ValidationError }, fieldErrors: { [string]: ValidationError } }
): ()
	local valueType = field.valueType
	local validationClassification = field.validationClassification or field.classification

	if valueType == "integer" then
		if type(value) ~= "number" then
			addError(sink, fieldId, Validation.ErrorCodes.InvalidType, string.format("Field '%s' must be an integer number.", fieldId), validationClassification)
			return
		end
		if not isFiniteNumber(value) then
			addError(sink, fieldId, Validation.ErrorCodes.NotFinite, string.format("Field '%s' must be a finite number.", fieldId), validationClassification)
			return
		end
		if not isIntegerNumber(value) then
			addError(sink, fieldId, Validation.ErrorCodes.NotInteger, string.format("Field '%s' must be an integer.", fieldId), validationClassification)
			return
		end
	elseif valueType == "number" then
		if type(value) ~= "number" then
			addError(sink, fieldId, Validation.ErrorCodes.InvalidType, string.format("Field '%s' must be a number.", fieldId), validationClassification)
			return
		end
		if not isFiniteNumber(value) then
			addError(sink, fieldId, Validation.ErrorCodes.NotFinite, string.format("Field '%s' must be a finite number.", fieldId), validationClassification)
			return
		end
	elseif valueType == "string" then
		if type(value) ~= "string" then
			addError(sink, fieldId, Validation.ErrorCodes.InvalidType, string.format("Field '%s' must be a string.", fieldId), validationClassification)
			return
		end
		if value == "" then
			addError(sink, fieldId, Validation.ErrorCodes.MissingValue, string.format("Field '%s' must not be empty.", fieldId), validationClassification)
			return
		end
	else
		addError(sink, fieldId, Validation.ErrorCodes.InvalidType, string.format("Field '%s' has an unsupported contract valueType.", fieldId), validationClassification)
		return
	end

	local acceptedRange = field.acceptedRange
	if acceptedRange ~= nil and (value < acceptedRange.min or value > acceptedRange.max) then
		addError(
			sink,
			fieldId,
			Validation.ErrorCodes.AcceptedRangeViolation,
			string.format("Field '%s' must be between %s and %s.", fieldId, tostring(acceptedRange.min), tostring(acceptedRange.max)),
			field.acceptedRangeClassification
		)
		return
	end

	if fieldId == "farm_layout" then
		local found = false
		for _, allowedValue in ipairs(PhysicalConfig.FarmLayouts) do
			if value == allowedValue then
				found = true
				break
			end
		end
		if not found then
			addError(
				sink,
				fieldId,
				Validation.ErrorCodes.InvalidFarmLayout,
				string.format("Field 'farm_layout' must be one of: %s.", table.concat(PhysicalConfig.FarmLayouts, ", ")),
				field.classification
			)
			return
		end
	end

	local provisionalRule = provisionalRules[fieldId]
	if provisionalRule ~= nil then
		if provisionalRule.min ~= nil and value < provisionalRule.min then
			addError(
				sink,
				fieldId,
				Validation.ErrorCodes.ProvisionalRuleViolation,
				string.format("Field '%s' must be at least %s (Provisional).", fieldId, tostring(provisionalRule.min)),
				PhysicalConfig.Classifications.Provisional
			)
			return
		end
		if provisionalRule.max ~= nil and value > provisionalRule.max then
			addError(
				sink,
				fieldId,
				Validation.ErrorCodes.ProvisionalRuleViolation,
				string.format("Field '%s' must be at most %s (Provisional).", fieldId, tostring(provisionalRule.max)),
				PhysicalConfig.Classifications.Provisional
			)
			return
		end
	end
end

function Validation.validate(config: any): ValidationResult
	local errors: { ValidationError } = {}
	local fieldErrors: { [string]: ValidationError } = {}
	local sink = {
		errors = errors,
		fieldErrors = fieldErrors,
	}

	if type(config) ~= "table" then
		addError(sink, nil, Validation.ErrorCodes.InvalidConfig, "Configuration must be a table.", nil)
		return {
			isValid = false,
			errors = errors,
			fieldErrors = fieldErrors,
		}
	end

	local fields: any = PhysicalConfig.Fields
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		local field = fields[fieldId]
		local value = rawget(config, fieldId)
		if value == nil then
			addError(sink, fieldId, Validation.ErrorCodes.MissingField, string.format("Missing required field '%s'.", fieldId), field.classification)
		else
			validateFieldValue(fieldId, field, value, sink)
		end
	end

	local unknownKeys: { any } = {}
	for key in pairs(config) do
		if fields[key] == nil then
			table.insert(unknownKeys, key)
		end
	end
	table.sort(unknownKeys, function(a: any, b: any): boolean
		local aText = tostring(a)
		local bText = tostring(b)
		if aText == bText then
			return type(a) < type(b)
		end
		return aText < bText
	end)
	for _, key in ipairs(unknownKeys) do
		local fieldName = tostring(key)
		addError(sink, fieldName, Validation.ErrorCodes.UnknownField, string.format("Unknown field '%s'.", fieldName), nil)
	end

	if #errors > 0 then
		return {
			isValid = false,
			errors = errors,
			fieldErrors = fieldErrors,
		}
	end

	local normalizedConfig: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		normalizedConfig[fieldId] = rawget(config, fieldId)
	end

	return {
		isValid = true,
		errors = errors,
		fieldErrors = fieldErrors,
		normalizedConfig = normalizedConfig,
	}
end

return table.freeze(Validation)
