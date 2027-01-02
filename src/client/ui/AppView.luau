--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Contract"))
local Theme = require(script.Parent:WaitForChild("Theme"))
local Components = require(script.Parent:WaitForChild("Components"))

local screensFolder = script.Parent:WaitForChild("screens")
local ConfigurationScreen = require(screensFolder:WaitForChild("ConfigurationScreen"))
local VisualisationScreen = require(screensFolder:WaitForChild("VisualisationScreen"))
local PlaceholderScreen = require(screensFolder:WaitForChild("PlaceholderScreen"))

local AppView = {}

export type Handlers = {
	onNavigate: ((string) -> ())?,
	onGenerate: (() -> ())?,
}

function AppView.new(): any
	local player = Players.LocalPlayer
	if not player then
		error("AppView requires a local player")
	end
	local playerGui = player:WaitForChild("PlayerGui")

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "MySolarSimulatorApp"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	local root = Components.createPanel(screenGui, "Root", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Theme.Background)

	local header = Components.createPanel(root, "Header", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 72), Theme.Surface)
	Components.createLabel(header, "AppTitle", Contract.APP_NAME, UDim2.fromOffset(24, 8), UDim2.new(0.7, 0, 0, 32), {
		textSize = 24,
		bold = true,
	})
	Components.createLabel(
		header,
		"PhaseLabel",
		"Phase 2 — Physical Configuration",
		UDim2.fromOffset(24, 40),
		UDim2.new(0.85, 0, 0, 22),
		{ textSize = 14, color = Theme.TextSecondary }
	)

	local sidebar = Components.createPanel(root, "Sidebar", UDim2.fromOffset(0, 72), UDim2.new(0, 220, 1, -144), Theme.Surface)
	Components.createLabel(sidebar, "NavTitle", "SCREENS", UDim2.fromOffset(16, 12), UDim2.new(1, -32, 0, 20), {
		textSize = 12,
		bold = true,
		color = Theme.TextSecondary,
	})

	local navButtons: { [string]: TextButton } = {}
	for index, screenId in ipairs(Contract.ScreenOrder) do
		local button = Components.createButton(
			sidebar,
			"Nav_" .. screenId,
			screenId,
			UDim2.fromOffset(16, 44 + (index - 1) * 56),
			UDim2.new(1, -32, 0, 46),
			{ textSize = 16 }
		)
		navButtons[screenId] = button
	end

	local content = Components.createPanel(root, "Content", UDim2.fromOffset(240, 88), UDim2.new(1, -264, 1, -160), Theme.Surface)
	Components.addCorner(content, 12)
	Components.addBorder(content)

	local footer = Components.createPanel(root, "ActionBar", UDim2.new(0, 0, 1, -72), UDim2.new(1, 0, 0, 72), Theme.Surface)
	local generateButton = Components.createButton(
		footer,
		"GenerateSolarFarm",
		"Generate Solar Farm",
		UDim2.fromOffset(24, 14),
		UDim2.fromOffset(220, 44),
		{ accent = true, textSize = 17 }
	)
	local statusLabel = Components.createLabel(
		footer,
		"StatusMessage",
		"Loading configuration...",
		UDim2.fromOffset(264, 10),
		UDim2.new(1, -288, 0, 52),
		{ textSize = 14, color = Theme.TextSecondary, wrapped = true }
	)

	local configurationScreen = ConfigurationScreen.create(content)
	local visualisationScreen = VisualisationScreen.create(content)
	local screenFrames: { [string]: Frame } = {}
	screenFrames[Contract.Screens.Configuration] = configurationScreen.frame
	screenFrames[Contract.Screens.Visualisation] = visualisationScreen.frame
	screenFrames[Contract.Screens.Results] = PlaceholderScreen.create(content, {
		title = "Results",
		message = Contract.Placeholder.ResultsNote,
		status = "NOT IMPLEMENTED — PHASE 1 PLACEHOLDER",
	})
	screenFrames[Contract.Screens.Scenarios] = PlaceholderScreen.create(content, {
		title = "Scenarios",
		message = Contract.Placeholder.ScenariosNote,
		status = "NOT IMPLEMENTED — PHASE 1 PLACEHOLDER",
	})

	local handlers: Handlers = {}
	local view: any = {
		_screenFrames = screenFrames,
		_configurationScreen = configurationScreen,
		_visualisationScreen = visualisationScreen,
		_navButtons = navButtons,
		_generateButton = generateButton,
		_statusLabel = statusLabel,
		_handlers = handlers,
	}

	function view.setHandlers(newHandlers: Handlers): ()
		view._handlers = newHandlers
	end

	function view.setActiveScreen(screenId: string): ()
		for id, frame in pairs(view._screenFrames) do
			frame.Visible = (id == screenId)
		end
		for id, button in pairs(view._navButtons) do
			local isActive = (id == screenId)
			button.BackgroundColor3 = if isActive then Theme.Accent else Theme.SurfaceMuted
			button.TextColor3 = if isActive then Theme.AccentText else Theme.TextPrimary
		end
	end

	function view.setStatusMessage(message: string, isError: boolean?): ()
		view._statusLabel.Text = message
		view._statusLabel.TextColor3 = if isError then Color3.fromRGB(255, 120, 120) else Theme.TextSecondary
	end

	function view.setConfigurationHandlers(newHandlers: any): ()
		view._configurationScreen.setHandlers(newHandlers)
	end

	function view.setConfigurationState(config: { [string]: any }): ()
		view._configurationScreen.setState(config)
	end

	function view.setConfigurationLoading(isLoading: boolean): ()
		view._configurationScreen.setLoading(isLoading)
	end

	function view.setConfigurationErrors(errors: { any }?): ()
		view._configurationScreen.setErrors(errors)
	end

	function view.clearConfigurationErrors(): ()
		view._configurationScreen.clearErrors()
	end

	function view.setProjectLoading(isLoading: boolean): ()
		view._configurationScreen.setProjectLoading(isLoading)
	end

	function view.setProjects(projects: { any }): ()
		view._configurationScreen.setProjects(projects)
	end

	function view.setProjectListError(message: string): ()
		view._configurationScreen.setProjectListError(message)
	end

	function view.setProjectStatus(message: string, isError: boolean?): ()
		view._configurationScreen.setProjectStatus(message, isError)
	end

	function view.showReplaceConfirmation(projectName: string, existingProjectId: string, existingProjectName: string): ()
		view._configurationScreen.showReplaceConfirmation(projectName, existingProjectId, existingProjectName)
	end

	function view.showDeleteConfirmation(projectId: string, projectName: string): ()
		view._configurationScreen.showDeleteConfirmation(projectId, projectName)
	end

	function view.clearProjectConfirmations(): ()
		view._configurationScreen.clearProjectConfirmations()
	end

	function view.setVisualisationFarm(model: Instance, metadata: any, config: any?): boolean
		return view._visualisationScreen.setFarm(model, metadata, config)
	end

	function view.clearVisualisationFarm(): ()
		view._visualisationScreen.clearFarm()
	end

	for screenId, button in pairs(view._navButtons) do
		button.Activated:Connect(function()
			local handler = view._handlers.onNavigate
			if handler then
				handler(screenId)
			end
		end)
	end

	view._generateButton.Activated:Connect(function()
		local handler = view._handlers.onGenerate
		if handler then
			handler()
		end
	end)

	return view
end

return table.freeze(AppView)
