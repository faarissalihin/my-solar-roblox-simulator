--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Components = require(script.Parent.Parent:WaitForChild("Components"))

local ConfigurationScreen = {}

export type ConfigurationScreenHandlers = {
	onFieldSubmit: ((string, any) -> ())?,
	onReset: (() -> ())?,
	onReload: (() -> ())?,
}

local errorColor = Color3.fromRGB(255, 120, 120)

local function createTextBox(parent: Instance, name: string, position: UDim2, size: UDim2): TextBox
	local textBox = Instance.new("TextBox")
	textBox.Name = name
	textBox.Position = position
	textBox.Size = size
	textBox.BackgroundColor3 = Theme.Surface
	textBox.TextColor3 = Theme.TextPrimary
	textBox.PlaceholderColor3 = Theme.TextSecondary
	textBox.PlaceholderText = "Waiting for server..."
	textBox.Text = ""
	textBox.Font = Theme.FontRegular
	textBox.TextSize = 15
	textBox.ClearTextOnFocus = false
	textBox.BorderSizePixel = 0
	textBox.Parent = parent
	Components.addCorner(textBox, 6)
	Components.addBorder(textBox)
	return textBox
end

local function fieldMetadataText(field: any): string
	local parts: { string } = {}
	if field.unit ~= nil then
		table.insert(parts, tostring(field.unit))
	end
	if field.classification ~= nil then
		table.insert(parts, "Field: " .. tostring(field.classification))
	end
	if field.acceptedRange ~= nil then
		local rangeText = string.format("%s–%s", tostring(field.acceptedRange.min), tostring(field.acceptedRange.max))
		if field.acceptedRangeClassification ~= nil then
			rangeText ..= " (" .. tostring(field.acceptedRangeClassification) .. ")"
		end
		table.insert(parts, "Range: " .. rangeText)
	end
	return table.concat(parts, " · ")
end

function ConfigurationScreen.create(parent: Instance): any
	local screen = Instance.new("Frame")
	screen.Name = "ConfigurationScreen"
	screen.Size = UDim2.fromScale(1, 1)
	screen.BackgroundTransparency = 1
	screen.BorderSizePixel = 0
	screen.Parent = parent

	Components.createLabel(screen, "Title", "Solar Farm Configuration", UDim2.fromOffset(0, 0), UDim2.new(1, -420, 0, 32), {
		textSize = 28,
		bold = true,
	})
	Components.createLabel(
		screen,
		"Subtitle",
		"Seven physical/visual fields — values are validated by the server.",
		UDim2.fromOffset(0, 34),
		UDim2.new(1, -420, 0, 20),
		{ textSize = 15, color = Theme.TextSecondary, wrapped = true }
	)
	Components.createLabel(
		screen,
		"ServerNote",
		"Editing feedback is shared with Validation; rejected edits restore the last valid server configuration.",
		UDim2.fromOffset(0, 56),
		UDim2.new(1, -420, 0, 20),
		{ textSize = 13, color = Theme.TextSecondary, wrapped = true }
	)

	local reloadButton = Components.createButton(
		screen,
		"ReloadConfiguration",
		"Reload",
		UDim2.new(1, -400, 0, 2),
		UDim2.fromOffset(180, 32),
		{ textSize = 15 }
	)
	local resetButton = Components.createButton(
		screen,
		"ResetConfiguration",
		"Reset to Defaults",
		UDim2.new(1, -210, 0, 2),
		UDim2.fromOffset(210, 32),
		{ textSize = 15 }
	)

	local fieldCardHeight = 86
	local fieldRowSpacing = 94
	local fieldTopPadding = 14
	local fieldBottomPadding = 14
	local fieldRowCount = math.ceil(#PhysicalConfig.FieldOrder / 2)
	local fieldsCanvasHeight = fieldTopPadding + (fieldRowCount - 1) * fieldRowSpacing + fieldCardHeight + fieldBottomPadding

	local grid = Instance.new("ScrollingFrame")
	grid.Name = "ConfigurationFields"
	grid.Position = UDim2.fromOffset(0, 84)
	grid.Size = UDim2.new(1, 0, 1, -84)
	grid.BackgroundColor3 = Theme.Surface
	grid.BackgroundTransparency = 0
	grid.BorderSizePixel = 0
	grid.ClipsDescendants = true
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.None
	grid.CanvasSize = UDim2.new(1, 0, 0, fieldsCanvasHeight)
	grid.ScrollBarThickness = 8
	grid.Parent = screen
	Components.addCorner(grid, 12)
	Components.addBorder(grid)

	local fields: any = PhysicalConfig.Fields
	local fieldViews: { [string]: any } = {}
	local fieldErrorLabels: { [string]: TextLabel } = {}
	local textBoxes: { TextBox } = {}
	local applyButtons: { TextButton } = {}
	local layoutButtons: { [string]: TextButton } = {}

	local handlers: ConfigurationScreenHandlers = {}
	local savedConfig: { [string]: any }? = nil
	local loading = true

	local function setButtonEnabled(button: TextButton, enabled: boolean): ()
		button.Active = enabled
		button.Selectable = enabled
		button.AutoButtonColor = enabled
		button.TextTransparency = if enabled then 0 else 0.5
		button.BackgroundTransparency = if enabled then 0 else 0.45
	end

	local function updateEditable(): ()
		local editable = (not loading) and savedConfig ~= nil
		for _, textBox in ipairs(textBoxes) do
			textBox.TextEditable = editable
			textBox.Active = editable
			textBox.TextTransparency = if editable then 0 else 0.45
		end
		for _, button in ipairs(applyButtons) do
			setButtonEnabled(button, editable)
		end
		for _, button in pairs(layoutButtons) do
			setButtonEnabled(button, editable)
		end
		setButtonEnabled(resetButton, editable)
		setButtonEnabled(reloadButton, not loading)
	end

	local index = 0
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		local field = fields[fieldId]
		local column = index % 2
		local row = math.floor(index / 2)
		local card = Components.createPanel(
			grid,
			"Field_" .. fieldId,
			UDim2.new(column * 0.5, 12, 0, fieldTopPadding + row * fieldRowSpacing),
			UDim2.new(0.5, -24, 0, fieldCardHeight),
			Theme.SurfaceMuted
		)
		Components.addCorner(card, 10)
		Components.addBorder(card)
		Components.createLabel(card, "Label", field.label, UDim2.fromOffset(12, 6), UDim2.new(0.55, -12, 0, 22), {
			textSize = 16,
			bold = true,
		})
		Components.createLabel(
			card,
			"Metadata",
			fieldMetadataText(field),
			UDim2.new(0.55, 0, 0, 6),
			UDim2.new(0.45, -12, 0, 22),
			{ textSize = 12, color = Theme.TextSecondary, xAlignment = Enum.TextXAlignment.Right }
		)

		local errorLabel = Components.createLabel(card, "Error", "", UDim2.fromOffset(12, 62), UDim2.new(1, -24, 0, 18), {
			textSize = 12,
			color = errorColor,
			wrapped = true,
		})
		fieldErrorLabels[fieldId] = errorLabel

		local fieldView: any = {
			errorLabel = errorLabel,
			input = nil,
			applyButton = nil,
			layoutButtons = nil,
		}

		if field.valueType == "string" then
			local buttons: { [string]: TextButton } = {}
			local layoutCount = #PhysicalConfig.FarmLayouts
			for layoutIndex, layoutValue in ipairs(PhysicalConfig.FarmLayouts) do
				local button = Components.createButton(
					card,
					"Layout_" .. layoutValue,
					layoutValue,
					UDim2.new((layoutIndex - 1) / layoutCount, 8, 0, 32),
					UDim2.new(1 / layoutCount, -12, 0, 25),
					{ textSize = 13 }
				)
				button.Activated:Connect(function(): ()
					local handler = handlers.onFieldSubmit
					if handler ~= nil then
						handler(fieldId, layoutValue)
					end
				end)
				buttons[layoutValue] = button
				layoutButtons[layoutValue] = button
			end
			fieldView.layoutButtons = buttons
		else
			local textBox = createTextBox(card, "Input", UDim2.fromOffset(12, 32), UDim2.new(1, -108, 0, 25))
			textBox.PlaceholderText = "Enter value"
			local applyButton = Components.createButton(
				card,
				"Apply",
				"Apply",
				UDim2.new(1, -88, 0, 30),
				UDim2.fromOffset(76, 28),
				{ textSize = 14 }
			)
			applyButton.Activated:Connect(function(): ()
				local handler = handlers.onFieldSubmit
				if handler ~= nil then
					handler(fieldId, textBox.Text)
				end
			end)
			table.insert(textBoxes, textBox)
			table.insert(applyButtons, applyButton)
			fieldView.input = textBox
			fieldView.applyButton = applyButton
		end

		fieldViews[fieldId] = fieldView
		index += 1
	end

	reloadButton.Activated:Connect(function(): ()
		local handler = handlers.onReload
		if handler ~= nil then
			handler()
		end
	end)
	resetButton.Activated:Connect(function(): ()
		local handler = handlers.onReset
		if handler ~= nil then
			handler()
		end
	end)

	local view: any = {
		frame = screen,
		_handlers = handlers,
		_fieldViews = fieldViews,
		_fieldErrorLabels = fieldErrorLabels,
	}

	function view.setHandlers(newHandlers: ConfigurationScreenHandlers): ()
		handlers = newHandlers
		view._handlers = handlers
	end

	function view.setState(config: { [string]: any }): ()
		savedConfig = config
		for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
			local fieldView = fieldViews[fieldId]
			if fieldView.input ~= nil then
				fieldView.input.Text = tostring(config[fieldId])
			end
			if fieldView.layoutButtons ~= nil then
				local selected = config[fieldId]
				for layoutValue, button in pairs(fieldView.layoutButtons) do
					if layoutValue == selected then
						button.BackgroundColor3 = Theme.Accent
						button.TextColor3 = Theme.AccentText
					else
						button.BackgroundColor3 = Theme.SurfaceMuted
						button.TextColor3 = Theme.TextPrimary
					end
				end
			end
		end
		updateEditable()
	end

	function view.setLoading(isLoading: boolean): ()
		loading = isLoading
		updateEditable()
	end

	function view.setErrors(errors: { any }?): ()
		for _, label in pairs(fieldErrorLabels) do
			label.Text = ""
		end
		if errors ~= nil then
			for _, err in ipairs(errors) do
				if type(err) == "table" and type(err.field) == "string" then
					local label = fieldErrorLabels[err.field]
					if label ~= nil then
						label.Text = if type(err.message) == "string" then err.message else "Invalid value."
					end
				end
			end
		end
	end

	function view.clearErrors(): ()
		view.setErrors(nil)
	end

	updateEditable()
	return view
end

return table.freeze(ConfigurationScreen)
