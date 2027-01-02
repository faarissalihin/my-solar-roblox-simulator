--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local ProjectRemote = require(Shared:WaitForChild("ProjectRemote"))
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Components = require(script.Parent.Parent:WaitForChild("Components"))

local ConfigurationScreen = {}

export type ConfigurationScreenHandlers = {
	onFieldSubmit: ((string, any) -> ())?,
	onReset: (() -> ())?,
	onReload: (() -> ())?,
	onProjectSave: ((any, any?) -> ())?,
	onProjectRefresh: (() -> ())?,
	onProjectLoad: ((string) -> ())?,
	onProjectDelete: ((string) -> ())?,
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

	local projectTop = fieldsCanvasHeight + 8
	local projectRowTop = 146
	local projectRowHeight = 32
	local projectRowSpacing = 4
	local maxProjectRows = ProjectRemote.MaxProjects
	local projectPanelHeight = projectRowTop + maxProjectRows * (projectRowHeight + projectRowSpacing) - projectRowSpacing + 12
	local canvasHeight = projectTop + projectPanelHeight + 14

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
	grid.CanvasSize = UDim2.new(1, 0, 0, canvasHeight)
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
	local projectLoading = false
	local loadedProjects: { any } = {}
	local projectListAvailable = false
	local pendingConfirmation: any = nil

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

	local projectPanel = Components.createPanel(
		grid,
		"ProjectManagementPanel",
		UDim2.fromOffset(12, projectTop),
		UDim2.new(1, -24, 0, projectPanelHeight),
		Theme.SurfaceMuted
	)
	Components.addCorner(projectPanel, 10)
	Components.addBorder(projectPanel)

	Components.createLabel(projectPanel, "ProjectTitle", "Project Management", UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 22), {
		textSize = 17,
		bold = true,
	})

	local projectNameInput = createTextBox(projectPanel, "ProjectNameInput", UDim2.fromOffset(12, 36), UDim2.new(1, -220, 0, 28))
	projectNameInput.PlaceholderText = "Project name (1-40 characters)"
	projectNameInput.TextSize = 14

	local saveProjectButton = Components.createButton(
		projectPanel,
		"SaveProject",
		"Save Project",
		UDim2.new(1, -200, 0, 36),
		UDim2.fromOffset(90, 28),
		{ textSize = 13 }
	)
	local refreshProjectsButton = Components.createButton(
		projectPanel,
		"RefreshProjects",
		"Refresh",
		UDim2.new(1, -104, 0, 36),
		UDim2.fromOffset(92, 28),
		{ textSize = 13 }
	)

	local projectStatusLabel = Components.createLabel(
		projectPanel,
		"ProjectStatus",
		"Saved projects are not loaded yet.",
		UDim2.fromOffset(12, 68),
		UDim2.new(1, -24, 0, 18),
		{ textSize = 12, color = Theme.TextSecondary, wrapped = true }
	)

	local confirmPanel = Components.createPanel(
		projectPanel,
		"ProjectConfirmation",
		UDim2.fromOffset(12, 90),
		UDim2.new(1, -24, 0, 30),
		Theme.SurfaceRaised
	)
	Components.addCorner(confirmPanel, 6)
	Components.addBorder(confirmPanel)
	confirmPanel.Visible = false
	local confirmLabel = Components.createLabel(
		confirmPanel,
		"Message",
		"",
		UDim2.fromOffset(8, 0),
		UDim2.new(1, -176, 0, 30),
		{ textSize = 12, wrapped = true }
	)
	local confirmButton = Components.createButton(
		confirmPanel,
		"Confirm",
		"Confirm",
		UDim2.new(1, -164, 0, 3),
		UDim2.fromOffset(84, 24),
		{ textSize = 12 }
	)
	local cancelButton = Components.createButton(
		confirmPanel,
		"Cancel",
		"Cancel",
		UDim2.new(1, -76, 0, 3),
		UDim2.fromOffset(68, 24),
		{ textSize = 12 }
	)

	Components.createLabel(projectPanel, "SavedProjectsTitle", "Saved Projects", UDim2.fromOffset(12, 124), UDim2.new(1, -200, 0, 20), {
		textSize = 15,
		bold = true,
	})
	local projectCountLabel = Components.createLabel(
		projectPanel,
		"ProjectCount",
		string.format("Projects: 0 / %d", maxProjectRows),
		UDim2.new(1, -220, 0, 124),
		UDim2.fromOffset(208, 20),
		{ textSize = 12, color = Theme.TextSecondary, xAlignment = Enum.TextXAlignment.Right }
	)
	local emptyProjectsLabel = Components.createLabel(
		projectPanel,
		"EmptyProjects",
		"No saved projects yet.",
		UDim2.fromOffset(12, projectRowTop),
		UDim2.new(1, -24, 0, 20),
		{ textSize = 13, color = Theme.TextSecondary }
	)
	emptyProjectsLabel.Visible = false

	local updateEditable: () -> ()
	local projectRows: { any } = {}
	for rowIndex = 1, maxProjectRows do
		local row = Components.createPanel(
			projectPanel,
			"ProjectRow_" .. tostring(rowIndex),
			UDim2.fromOffset(8, projectRowTop + (rowIndex - 1) * (projectRowHeight + projectRowSpacing)),
			UDim2.new(1, -16, 0, projectRowHeight),
			Theme.Surface
		)
		Components.addCorner(row, 6)
		Components.addBorder(row)
		local nameLabel = Components.createLabel(
			row,
			"ProjectName",
			"",
			UDim2.fromOffset(10, 0),
			UDim2.new(1, -180, 0, projectRowHeight),
			{ textSize = 13 }
		)
		local loadButton = Components.createButton(
			row,
			"LoadProject",
			"Load",
			UDim2.new(1, -164, 0, 5),
			UDim2.fromOffset(76, 22),
			{ textSize = 12 }
		)
		local deleteButton = Components.createButton(
			row,
			"DeleteProject",
			"Delete",
			UDim2.new(1, -80, 0, 5),
			UDim2.fromOffset(72, 22),
			{ textSize = 12 }
		)
		row.Visible = false
		projectRows[rowIndex] = {
			frame = row,
			label = nameLabel,
			loadButton = loadButton,
			deleteButton = deleteButton,
		}

		local rowSlot = rowIndex
		loadButton.Activated:Connect(function(): ()
			local project = loadedProjects[rowSlot]
			if project == nil then
				return
			end
			local handler = handlers.onProjectLoad
			if handler ~= nil then
				handler(project.projectId)
			end
		end)
		deleteButton.Activated:Connect(function(): ()
			local project = loadedProjects[rowSlot]
			if project == nil then
				return
			end
			local message = string.format('Delete "%s"? This cannot be undone.', project.projectName)
			pendingConfirmation = {
				kind = "delete",
				projectId = project.projectId,
			}
			confirmLabel.Text = message
			confirmButton.Text = "Delete"
			confirmPanel.Visible = true
			updateEditable()
		end)
	end

	local function setButtonEnabled(button: TextButton, enabled: boolean): ()
		button.Active = enabled
		button.Selectable = enabled
		button.AutoButtonColor = enabled
		button.TextTransparency = if enabled then 0 else 0.5
		button.BackgroundTransparency = if enabled then 0 else 0.45
	end

	local function clearConfirmation(): ()
		pendingConfirmation = nil
		confirmPanel.Visible = false
		confirmLabel.Text = ""
		confirmButton.Text = "Confirm"
	end

	updateEditable = function(): ()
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

		local projectEditable = editable and not projectLoading
		projectNameInput.TextEditable = projectEditable
		projectNameInput.Active = projectEditable
		projectNameInput.TextTransparency = if projectEditable then 0 else 0.45
		setButtonEnabled(saveProjectButton, projectEditable)
		setButtonEnabled(refreshProjectsButton, projectEditable)
		for _, rowView in ipairs(projectRows) do
			local rowEditable = projectEditable and rowView.frame.Visible
			setButtonEnabled(rowView.loadButton, rowEditable)
			setButtonEnabled(rowView.deleteButton, rowEditable)
		end
		local confirmationEditable = projectEditable and confirmPanel.Visible
		setButtonEnabled(confirmButton, confirmationEditable)
		setButtonEnabled(cancelButton, confirmationEditable)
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
	saveProjectButton.Activated:Connect(function(): ()
		local handler = handlers.onProjectSave
		if handler ~= nil then
			handler(projectNameInput.Text, nil)
		end
	end)
	refreshProjectsButton.Activated:Connect(function(): ()
		local handler = handlers.onProjectRefresh
		if handler ~= nil then
			handler()
		end
	end)
	confirmButton.Activated:Connect(function(): ()
		local pending = pendingConfirmation
		if pending == nil then
			return
		end
		clearConfirmation()
		if pending.kind == "replace" then
			local handler = handlers.onProjectSave
			if handler ~= nil then
				handler(pending.projectName, pending.projectId)
			end
		elseif pending.kind == "delete" then
			local handler = handlers.onProjectDelete
			if handler ~= nil then
				handler(pending.projectId)
			end
		end
		updateEditable()
	end)
	cancelButton.Activated:Connect(function(): ()
		clearConfirmation()
		updateEditable()
	end)

	local view: any = {
		frame = screen,
		_handlers = handlers,
		_fieldViews = fieldViews,
		_fieldErrorLabels = fieldErrorLabels,
		_layout = {
			fieldsCanvasHeight = fieldsCanvasHeight,
			projectTop = projectTop,
			projectPanelHeight = projectPanelHeight,
			canvasHeight = canvasHeight,
		},
		_projectControls = {
			panel = projectPanel,
			nameInput = projectNameInput,
			saveButton = saveProjectButton,
			refreshButton = refreshProjectsButton,
			statusLabel = projectStatusLabel,
			confirmPanel = confirmPanel,
			confirmLabel = confirmLabel,
			confirmButton = confirmButton,
			cancelButton = cancelButton,
			countLabel = projectCountLabel,
			emptyLabel = emptyProjectsLabel,
			rows = projectRows,
		},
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

	function view.setProjectStatus(message: string, isError: boolean?): ()
		projectStatusLabel.Text = message
		projectStatusLabel.TextColor3 = if isError then errorColor else Theme.TextSecondary
	end

	function view.setProjectLoading(isLoading: boolean): ()
		projectLoading = isLoading
		if isLoading then
			clearConfirmation()
		end
		updateEditable()
	end

	function view.setProjects(projects: { any }): ()
		loadedProjects = {}
		projectListAvailable = true
		for rowIndex = 1, maxProjectRows do
			local rowView = projectRows[rowIndex]
			local project = projects[rowIndex]
			if project ~= nil then
				loadedProjects[rowIndex] = {
					projectId = project.projectId,
					projectName = project.projectName,
					createdAt = project.createdAt,
					updatedAt = project.updatedAt,
				}
				rowView.frame.Visible = true
				rowView.label.Text = tostring(project.projectName)
			else
				rowView.frame.Visible = false
				rowView.label.Text = ""
			end
		end
		emptyProjectsLabel.Visible = (#projects == 0)
		if #projects >= maxProjectRows then
			projectCountLabel.Text = string.format("Projects: %d / %d — limit reached", #projects, maxProjectRows)
		else
			projectCountLabel.Text = string.format("Projects: %d / %d", #projects, maxProjectRows)
		end
		if pendingConfirmation ~= nil and pendingConfirmation.kind == "delete" then
			local stillPresent = false
			for _, project in ipairs(loadedProjects) do
				if project.projectId == pendingConfirmation.projectId then
					stillPresent = true
					break
				end
			end
			if not stillPresent then
				clearConfirmation()
			end
		end
		updateEditable()
	end

	function view.setProjectListError(message: string): ()
		if not projectListAvailable then
			emptyProjectsLabel.Visible = false
			projectCountLabel.Text = "Projects: unavailable"
			for _, rowView in ipairs(projectRows) do
				rowView.frame.Visible = false
			end
		end
		view.setProjectStatus(message, true)
		updateEditable()
	end

	function view.showReplaceConfirmation(projectName: string, existingProjectId: string, existingProjectName: string): ()
		pendingConfirmation = {
			kind = "replace",
			projectName = projectName,
			projectId = existingProjectId,
		}
		confirmLabel.Text = string.format('Replace "%s"? The existing saved project will be overwritten.', existingProjectName)
		confirmButton.Text = "Replace"
		confirmPanel.Visible = true
		updateEditable()
	end

	function view.showDeleteConfirmation(projectId: string, projectName: string): ()
		pendingConfirmation = {
			kind = "delete",
			projectId = projectId,
		}
		confirmLabel.Text = string.format('Delete "%s"? This cannot be undone.', projectName)
		confirmButton.Text = "Delete"
		confirmPanel.Visible = true
		updateEditable()
	end

	function view.clearProjectConfirmations(): ()
		clearConfirmation()
		updateEditable()
	end

	updateEditable()
	return view
end

return table.freeze(ConfigurationScreen)
