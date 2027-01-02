--!strict

local ProjectRemote = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("ProjectRemote"))

local ProjectNameValidator = {}

export type NameValidationResult = {
	isValid: boolean,
	normalized: string?,
	nameKey: string?,
	code: string?,
	message: string?,
}

ProjectNameValidator.ErrorCodes = table.freeze({
	InvalidType = "invalid_type",
	Empty = "empty",
	TooLong = "too_long",
	InvalidCharacters = "invalid_characters",
})

local maxLength = ProjectRemote.MaxProjectNameLength

local function isAllowedByte(byteValue: number): boolean
	if byteValue >= 48 and byteValue <= 57 then
		return true
	end
	if byteValue >= 65 and byteValue <= 90 then
		return true
	end
	if byteValue >= 97 and byteValue <= 122 then
		return true
	end
	return byteValue == 32 or byteValue == 45 or byteValue == 95 or byteValue == 40 or byteValue == 41
end

function ProjectNameValidator.validate(rawName: any): NameValidationResult
	if type(rawName) ~= "string" then
		return {
			isValid = false,
			code = ProjectNameValidator.ErrorCodes.InvalidType,
			message = "Project name must be text.",
		}
	end

	local trimmed = string.match(rawName, "^%s*(.-)%s*$")
	if trimmed == nil then
		trimmed = rawName
	end

	if #trimmed == 0 then
		return {
			isValid = false,
			code = ProjectNameValidator.ErrorCodes.Empty,
			message = "Project name is required.",
		}
	end

	if #trimmed > maxLength then
		return {
			isValid = false,
			code = ProjectNameValidator.ErrorCodes.TooLong,
			message = string.format("Project name must be %d characters or fewer.", maxLength),
		}
	end

	for index = 1, #trimmed do
		local byteValue = string.byte(trimmed, index)
		if byteValue == nil or not isAllowedByte(byteValue) then
			return {
				isValid = false,
				code = ProjectNameValidator.ErrorCodes.InvalidCharacters,
				message = "Project name can use English letters, numbers, spaces, hyphen, underscore and parentheses only.",
			}
		end
	end

	return {
		isValid = true,
		normalized = trimmed,
		nameKey = string.lower(trimmed),
	}
end

return table.freeze(ProjectNameValidator)
