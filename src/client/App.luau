--!strict

local App = {}

function App.start(): ()
	local uiFolder = script.Parent:WaitForChild("ui")
	local controllersFolder = script.Parent:WaitForChild("controllers")
	local AppView = require(uiFolder:WaitForChild("AppView"))
	local AppController = require(controllersFolder:WaitForChild("AppController"))
	local view = AppView.new()
	AppController.start(view)
end

return table.freeze(App)
