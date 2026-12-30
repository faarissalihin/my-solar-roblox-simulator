--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Contract = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Contract"))
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Components = require(script.Parent.Parent:WaitForChild("Components"))

local VisualisationScreen = {}

function VisualisationScreen.create(parent: Instance): Frame
	local screen = Instance.new("Frame")
	screen.Name = "VisualisationScreen"
	screen.Size = UDim2.fromScale(1, 1)
	screen.BackgroundTransparency = 1
	screen.BorderSizePixel = 0
	screen.Parent = parent

	Components.createLabel(screen, "Title", "Solar Farm Visualisation", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 36), {
		textSize = 28,
		bold = true,
	})
	Components.createBadge(screen, "MockLabel", Contract.MOCK_LABEL, UDim2.fromOffset(0, 44), UDim2.fromOffset(360, 30))
	Components.createLabel(screen, "Note", Contract.Placeholder.VisualisationNote, UDim2.fromOffset(0, 84), UDim2.new(1, 0, 0, 26), {
		textSize = 15,
		color = Theme.TextSecondary,
		wrapped = true,
	})

	local placeholder = Components.createPanel(screen, "VisualisationPlaceholder", UDim2.fromOffset(0, 122), UDim2.new(1, 0, 1, -122), Theme.SurfaceMuted)
	Components.addCorner(placeholder, 12)
	Components.addBorder(placeholder)
	Components.createLabel(
		placeholder,
		"PlaceholderTitle",
		"3D Solar Farm Visualisation Placeholder",
		UDim2.new(0.1, 0, 0.35, 0),
		UDim2.new(0.8, 0, 0, 40),
		{ textSize = 22, bold = true, xAlignment = Enum.TextXAlignment.Center, wrapped = true }
	)
	Components.createLabel(
		placeholder,
		"PlaceholderStatus",
		"PLACEHOLDER — NOT IMPLEMENTED IN PHASE 1",
		UDim2.new(0.1, 0, 0.48, 0),
		UDim2.new(0.8, 0, 0, 28),
		{ textSize = 15, color = Theme.Accent, xAlignment = Enum.TextXAlignment.Center, wrapped = true }
	)

	return screen
end

return table.freeze(VisualisationScreen)
