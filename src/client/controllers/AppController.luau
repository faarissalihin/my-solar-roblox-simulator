--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Contract = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Contract"))

local AppController = {}

function AppController.start(view: any): ()
	local function showScreen(screenId: string): ()
		view.setActiveScreen(screenId)
	end

	view.setHandlers({
		onNavigate = function(screenId: string): ()
			showScreen(screenId)
		end,
		onGenerate = function(): ()
			view.setStatusMessage(Contract.Placeholder.GenerateMessage)
		end,
	})

	showScreen(Contract.Screens.Configuration)
	view.setStatusMessage(Contract.Placeholder.ReadyMessage)
end

return table.freeze(AppController)
