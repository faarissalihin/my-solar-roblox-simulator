--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Contract = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Contract"))
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Components = require(script.Parent.Parent:WaitForChild("Components"))

local ConfigurationScreen = {}

function ConfigurationScreen.create(parent: Instance): Frame
	local screen = Instance.new("Frame")
	screen.Name = "ConfigurationScreen"
	screen.Size = UDim2.fromScale(1, 1)
	screen.BackgroundTransparency = 1
	screen.BorderSizePixel = 0
	screen.Parent = parent

	Components.createLabel(screen, "Title", "Solar Farm Configuration", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 36), {
		textSize = 28,
		bold = true,
	})
	Components.createLabel(
		screen,
		"Subtitle",
		"Phase 1 shell — configuration fields are clearly marked placeholders.",
		UDim2.fromOffset(0, 40),
		UDim2.new(1, 0, 0, 24),
		{ textSize = 16, color = Theme.TextSecondary, wrapped = true }
	)
	Components.createLabel(screen, "Note", Contract.Placeholder.ConfigurationNote, UDim2.fromOffset(0, 70), UDim2.new(1, 0, 0, 48), {
		textSize = 15,
		color = Theme.TextSecondary,
		wrapped = true,
	})

	local grid = Components.createPanel(screen, "PlaceholderFields", UDim2.fromOffset(0, 128), UDim2.new(1, 0, 1, -128), Theme.Surface)
	Components.addCorner(grid, 12)
	Components.addBorder(grid)

	local index = 0
	for _, field in ipairs(Contract.VisualFieldPlaceholders) do
		local column = index % 2
		local row = math.floor(index / 2)
		local card = Components.createPanel(
			grid,
			"Field_" .. field.id,
			UDim2.new(column * 0.5, 12, 0, 16 + row * 80),
			UDim2.new(0.5, -24, 0, 64),
			Theme.SurfaceMuted
		)
		Components.addCorner(card, 10)
		Components.addBorder(card)
		Components.createLabel(card, "Label", field.label, UDim2.fromOffset(16, 8), UDim2.new(1, -100, 0, 24), {
			textSize = 17,
			bold = true,
		})
		Components.createLabel(card, "Status", field.status, UDim2.fromOffset(16, 34), UDim2.new(1, -32, 0, 20), {
			textSize = 14,
			color = Theme.Accent,
			wrapped = true,
		})
		index += 1
	end

	return screen
end

return table.freeze(ConfigurationScreen)
