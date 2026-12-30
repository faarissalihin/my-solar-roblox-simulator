--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Contract = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Contract"))

export type PlaceholderState = {
	revision: number,
	status: string,
	message: string,
}

local state: PlaceholderState = {
	revision = 0,
	status = "placeholder",
	message = Contract.Placeholder.ServerMessage,
}

local ConfigService = {}

function ConfigService.getSummary(): PlaceholderState
	return {
		revision = state.revision,
		status = state.status,
		message = state.message,
	}
end

function ConfigService.recordPlaceholderGenerateRequest(): PlaceholderState
	state.revision += 1
	state.status = "placeholder"
	state.message = Contract.Placeholder.GenerateMessage
	return ConfigService.getSummary()
end

return table.freeze(ConfigService)
