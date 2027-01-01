--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Contract = require(Shared:WaitForChild("Contract"))
local ConfigRemote = require(Shared:WaitForChild("ConfigRemote"))
local ConfigService = require(script:WaitForChild("ConfigService"))

ConfigService.init()

local remote = Instance.new("RemoteFunction")
remote.Name = ConfigRemote.InstanceName
remote.Parent = ReplicatedStorage
remote.OnServerInvoke = function(player: Player, request: any): any
	return ConfigService.handleRequest(player, request)
end

local playerCount = #Players:GetPlayers()
print(
	string.format(
		"[%s] %s server bootstrap: physical configuration service ready (%d player session(s))",
		Contract.APP_NAME,
		Contract.PHASE_LABEL,
		playerCount
	)
)
