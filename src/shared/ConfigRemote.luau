--!strict

local ConfigRemote = {}

ConfigRemote.InstanceName = "PhysicalConfigRemote"

ConfigRemote.Actions = table.freeze({
	Get = "get",
	UpdateField = "update_field",
	Reset = "reset",
})

ConfigRemote.ResultCodes = table.freeze({
	Ok = "ok",
	InvalidRequest = "invalid_request",
	InvalidField = "invalid_field",
	ValidationFailed = "validation_failed",
	RateLimited = "rate_limited",
	InvalidPlayer = "invalid_player",
})

return table.freeze(ConfigRemote)
