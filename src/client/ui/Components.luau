--!strict

local Theme = require(script.Parent:WaitForChild("Theme"))

local Components = {}

export type LabelOptions = {
	textSize: number?,
	color: Color3?,
	bold: boolean?,
	xAlignment: Enum.TextXAlignment?,
	yAlignment: Enum.TextYAlignment?,
	wrapped: boolean?,
	transparency: number?,
}

export type ButtonOptions = {
	accent: boolean?,
	textSize: number?,
}

function Components.createPanel(parent: Instance, name: string, position: UDim2, size: UDim2, color: Color3?): Frame
	local panel = Instance.new("Frame")
	panel.Name = name
	panel.Position = position
	panel.Size = size
	panel.BackgroundColor3 = color or Theme.Surface
	panel.BackgroundTransparency = 0
	panel.BorderSizePixel = 0
	panel.Parent = parent
	return panel
end

function Components.addCorner(panel: Instance, radius: number): UICorner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = panel
	return corner
end

function Components.addBorder(panel: Instance, color: Color3?, thickness: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Theme.Border
	stroke.Thickness = thickness or 1
	stroke.Parent = panel
	return stroke
end

function Components.createLabel(
	parent: Instance,
	name: string,
	text: string,
	position: UDim2,
	size: UDim2,
	options: LabelOptions?
): TextLabel
	local opts = options or {}
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Text = text
	label.Font = if opts.bold then Theme.FontBold else Theme.FontRegular
	label.TextSize = opts.textSize or 18
	label.TextColor3 = opts.color or Theme.TextPrimary
	label.TextTransparency = opts.transparency or 0
	label.TextWrapped = opts.wrapped or false
	label.TextXAlignment = opts.xAlignment or Enum.TextXAlignment.Left
	label.TextYAlignment = opts.yAlignment or Enum.TextYAlignment.Center
	label.Parent = parent
	return label
end

function Components.createButton(
	parent: Instance,
	name: string,
	text: string,
	position: UDim2,
	size: UDim2,
	options: ButtonOptions?
): TextButton
	local opts = options or {}
	local button = Instance.new("TextButton")
	button.Name = name
	button.Position = position
	button.Size = size
	button.Text = text
	button.Font = Theme.FontBold
	button.TextSize = opts.textSize or 18
	button.TextWrapped = true
	button.AutoButtonColor = true
	button.BorderSizePixel = 0
	button.BackgroundColor3 = if opts.accent then Theme.Accent else Theme.SurfaceMuted
	button.TextColor3 = if opts.accent then Theme.AccentText else Theme.TextPrimary
	button.Parent = parent
	Components.addCorner(button, 10)
	return button
end

function Components.createBadge(parent: Instance, name: string, text: string, position: UDim2, size: UDim2): TextLabel
	local badge = Instance.new("TextLabel")
	badge.Name = name
	badge.Position = position
	badge.Size = size
	badge.BackgroundColor3 = Theme.SurfaceRaised
	badge.BackgroundTransparency = 0
	badge.BorderSizePixel = 0
	badge.Text = text
	badge.Font = Theme.FontBold
	badge.TextSize = 14
	badge.TextColor3 = Theme.Accent
	badge.TextWrapped = true
	badge.TextXAlignment = Enum.TextXAlignment.Center
	badge.TextYAlignment = Enum.TextYAlignment.Center
	badge.Parent = parent
	Components.addCorner(badge, 8)
	Components.addBorder(badge, Theme.Accent, 1)
	return badge
end

return table.freeze(Components)
