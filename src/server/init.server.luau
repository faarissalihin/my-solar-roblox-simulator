--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Contract = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Contract"))
local ConfigService = require(script:WaitForChild("ConfigService"))

local summary = ConfigService.getSummary()
print(
	string.format(
		"[%s] %s server bootstrap: %s (revision %d)",
		Contract.APP_NAME,
		Contract.PHASE_LABEL,
		summary.status,
		summary.revision
	)
)
