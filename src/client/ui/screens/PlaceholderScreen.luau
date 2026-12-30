--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Contract = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Contract"))
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Components = require(script.Parent.Parent:WaitForChild("Components"))

local PlaceholderScreen = {}

export type PlaceholderOptions = {
	title: string,
	message: string,
	status: string,
}

function PlaceholderScreen.create(parent: Instance, options: PlaceholderOptions): Frame
	local screen = Instance.new("Frame")
	screen.Name = options.title .. "Screen"
	screen.Size = UDim2.fromScale(1, 1)
	screen.BackgroundTransparency = 1
	screen.BorderSizePixel = 0
	screen.Parent = parent

	Components.createLabel(screen, "Title", options.title, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 36), {
		textSize = 28,
		bold = true,
	})
	Components.createBadge(screen, "MockLabel", Contract.MOCK_LABEL, UDim2.fromOffset(0, 44), UDim2.fromOffset(360, 30))
	Components.createLabel(screen, "Status", options.status, UDim2.fromOffset(0, 88), UDim2.new(1, 0, 0, 24), {
		textSize = 14,
		bold = true,
		color = Theme.Accent,
	})

	local card = Components.createPanel(screen, "PlaceholderCard", UDim2.fromOffset(0, 128), UDim2.new(1, 0, 1, -128), Theme.SurfaceMuted)
	Components.addCorner(card, 12)
	Components.addBorder(card)
	Components.createLabel(
		card,
		"Message",
		options.message,
		UDim2.new(0.05, 0, 0.15, 0),
		UDim2.new(0.9, 0, 0.6, 0),
		{ textSize = 18, color = Theme.TextPrimary, xAlignment = Enum.TextXAlignment.Center, wrapped = true }
	)

	return screen
end

return table.freeze(PlaceholderScreen)
