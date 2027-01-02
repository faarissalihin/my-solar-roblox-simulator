--!strict
-- Call require(...).run() manually in Roblox Studio server context; this module does not auto-run.

local ProjectNameValidator = require(script.Parent:WaitForChild("ProjectNameValidator"))

local ProjectNameValidatorSelfCheck = {}

function ProjectNameValidatorSelfCheck.run(): boolean
	local validCases = {
		{ raw = "Solar Farm 500k", normalized = "Solar Farm 500k", key = "solar farm 500k" },
		{ raw = "  Solar Farm A  ", normalized = "Solar Farm A", key = "solar farm a" },
		{ raw = "(Phase-5)_Test 123", normalized = "(Phase-5)_Test 123", key = "(phase-5)_test 123" },
		{ raw = "a", normalized = "a", key = "a" },
		{ raw = string.rep("a", 40), normalized = string.rep("a", 40), key = string.rep("a", 40) },
	}
	for _, case in ipairs(validCases) do
		local result = ProjectNameValidator.validate(case.raw)
		assert(result.isValid == true, "expected valid name: " .. case.raw)
		assert(result.normalized == case.normalized, "normalized mismatch: " .. case.raw)
		assert(result.nameKey == case.key, "nameKey mismatch: " .. case.raw)
	end

	local invalidCases = {
		{ raw = "", code = ProjectNameValidator.ErrorCodes.Empty },
		{ raw = "   ", code = ProjectNameValidator.ErrorCodes.Empty },
		{ raw = string.rep("a", 41), code = ProjectNameValidator.ErrorCodes.TooLong },
		{ raw = "Solar/Farm", code = ProjectNameValidator.ErrorCodes.InvalidCharacters },
		{ raw = "Solar.Farm", code = ProjectNameValidator.ErrorCodes.InvalidCharacters },
		{ raw = "Solar@Farm", code = ProjectNameValidator.ErrorCodes.InvalidCharacters },
		{ raw = "Solar\tFarm", code = ProjectNameValidator.ErrorCodes.InvalidCharacters },
		{ raw = "Solar\nFarm", code = ProjectNameValidator.ErrorCodes.InvalidCharacters },
		{ raw = "Solar 🌞", code = ProjectNameValidator.ErrorCodes.InvalidCharacters },
		{ raw = 15, code = ProjectNameValidator.ErrorCodes.InvalidType },
		{ raw = nil, code = ProjectNameValidator.ErrorCodes.InvalidType },
	}
	for _, case in ipairs(invalidCases) do
		local result = ProjectNameValidator.validate(case.raw)
		assert(result.isValid == false, "expected invalid name: " .. tostring(case.raw))
		assert(result.code == case.code, "unexpected invalid code for: " .. tostring(case.raw))
		assert(result.normalized == nil and result.nameKey == nil, "invalid name must not normalize")
	end

	local upper = ProjectNameValidator.validate("SOLAR FARM")
	local lower = ProjectNameValidator.validate("solar farm")
	assert(upper.isValid and lower.isValid, "case variants should both be valid")
	assert(upper.nameKey == lower.nameKey, "case-insensitive nameKey mismatch")

	return true
end

return table.freeze(ProjectNameValidatorSelfCheck)
