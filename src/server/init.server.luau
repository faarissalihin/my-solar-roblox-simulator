--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Contract = require(Shared:WaitForChild("Contract"))
local ConfigRemote = require(Shared:WaitForChild("ConfigRemote"))
local ProjectRemote = require(Shared:WaitForChild("ProjectRemote"))
local ConfigService = require(script:WaitForChild("ConfigService"))
local ProjectRemoteHandler = require(script:WaitForChild("ProjectRemoteHandler"))

ConfigService.init()

local remote = Instance.new("RemoteFunction")
remote.Name = ConfigRemote.InstanceName
remote.Parent = ReplicatedStorage
remote.OnServerInvoke = function(player: Player, request: any): any
	return ConfigService.handleRequest(player, request)
end

local projectRemote = Instance.new("RemoteFunction")
projectRemote.Name = ProjectRemote.InstanceName
projectRemote.Parent = ReplicatedStorage
projectRemote.OnServerInvoke = function(player: Player, request: any): any
	return ProjectRemoteHandler.handleRequest(player, request)
end

Players.PlayerRemoving:Connect(function(player: Player): ()
	ProjectRemoteHandler.cleanupPlayer(player)
end)

local playerCount = #Players:GetPlayers()
print(
	string.format(
		"[%s] %s server bootstrap: physical configuration and saved-project services ready (%d player session(s))",
		Contract.APP_NAME,
		Contract.PHASE_LABEL,
		playerCount
	)
)
