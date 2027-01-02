--!strict
-- Call require(...).run() manually in Roblox Studio client context; this module does not auto-run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local ConfigurationScreen = require(script.Parent:WaitForChild("ConfigurationScreen"))

local ConfigurationScreenSelfCheck = {}

local function copyDefaults(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

function ConfigurationScreenSelfCheck.run(): boolean
	local parent = Instance.new("Frame")
	parent.Name = "ConfigurationScreenSelfCheckParent"
	local view = ConfigurationScreen.create(parent)

	-- Seven field views only.
	local fieldCount = 0
	for fieldId in pairs(view._fieldViews) do
		assert(PhysicalConfig.Fields[fieldId] ~= nil, "unexpected UI field: " .. tostring(fieldId))
		fieldCount += 1
	end
	assert(fieldCount == #PhysicalConfig.FieldOrder, "UI must expose exactly seven fields")
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		assert(view._fieldViews[fieldId] ~= nil, "missing UI field: " .. fieldId)
	end

	-- Fields must be inside a vertical ScrollingFrame with enough canvas height for all cards.
	local fieldsScroll = view.frame:FindFirstChild("ConfigurationFields")
	assert(fieldsScroll ~= nil and fieldsScroll:IsA("ScrollingFrame"), "ConfigurationFields must be a ScrollingFrame")
	assert(fieldsScroll.ScrollingDirection == Enum.ScrollingDirection.Y, "ConfigurationFields must scroll vertically")
	assert(fieldsScroll.AutomaticCanvasSize == Enum.AutomaticSize.None, "ConfigurationFields must use explicit vertical CanvasSize")
	local maxCardBottom = 0
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		local card = fieldsScroll:FindFirstChild("Field_" .. fieldId)
		assert(card ~= nil, "missing field card in scrolling container: " .. fieldId)
		local cardBottom = card.Position.Y.Offset + card.Size.Y.Offset
		if cardBottom > maxCardBottom then
			maxCardBottom = cardBottom
		end
	end
	assert(fieldsScroll.CanvasSize.Y.Offset >= maxCardBottom, "ScrollingFrame canvas must include all field cards")
	local expectedRowCount = math.ceil(#PhysicalConfig.FieldOrder / 2)
	local expectedFieldsHeight = 14 + (expectedRowCount - 1) * 94 + 86 + 14
	assert(view._layout.fieldsCanvasHeight == expectedFieldsHeight, "field section height mismatch")
	assert(fieldsScroll.CanvasSize.Y.Offset == view._layout.canvasHeight, "ScrollingFrame canvas height mismatch")
	assert(view._layout.canvasHeight > expectedFieldsHeight, "project section must extend scrolling canvas")
	assert(fieldsScroll.Size.Y.Scale == 1, "ScrollingFrame must fill the remaining screen height")

	-- Project management is integrated inside the same vertical scrolling container; Generate remains in AppView footer.
	local projectPanel = fieldsScroll:FindFirstChild("ProjectManagementPanel")
	assert(projectPanel ~= nil, "ProjectManagementPanel must be inside ConfigurationFields")
	local projectControls = view._projectControls
	assert(projectControls ~= nil and projectControls.panel == projectPanel, "missing project control references")
	assert(projectControls.nameInput ~= nil, "missing project name input")
	assert(projectControls.saveButton ~= nil, "missing Save Project button")
	assert(projectControls.refreshButton ~= nil, "missing Refresh Projects button")
	assert(projectControls.statusLabel ~= nil, "missing project status label")
	assert(projectControls.confirmPanel ~= nil, "missing project confirmation panel")
	assert(projectControls.emptyLabel ~= nil, "missing empty project list label")
	assert(projectControls.countLabel ~= nil, "missing project count label")
	assert(#projectControls.rows == 20, "project list must support up to 20 rows")
	assert(projectControls.confirmPanel.Visible == false, "confirmation panel should start hidden")
	assert(projectControls.emptyLabel.Visible == false, "empty label should start hidden until list success")
	local projectBottom = projectPanel.Position.Y.Offset + projectPanel.Size.Y.Offset
	assert(fieldsScroll.CanvasSize.Y.Offset >= projectBottom, "ScrollingFrame canvas must include project panel")

	-- Three closed-list layout buttons only.
	local layoutView = view._fieldViews.farm_layout
	assert(layoutView ~= nil and layoutView.layoutButtons ~= nil, "missing farm_layout UI")
	local layoutCount = 0
	for layoutValue in pairs(layoutView.layoutButtons) do
		assert(table.find(PhysicalConfig.FarmLayouts, layoutValue) ~= nil, "unexpected layout button: " .. tostring(layoutValue))
		layoutCount += 1
	end
	assert(layoutCount == #PhysicalConfig.FarmLayouts, "UI must expose only the approved layout choices")

	-- Numeric/integer fields expose editable input; layout field does not use text input.
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		local fieldView = view._fieldViews[fieldId]
		if fieldId == "farm_layout" then
			assert(fieldView.input == nil, "farm_layout must use approved buttons")
		else
			assert(fieldView.input ~= nil, "missing input for " .. fieldId)
		end
	end

	-- Display state and error mapping.
	local defaults = copyDefaults()
	view.setState(defaults)
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		local fieldView = view._fieldViews[fieldId]
		if fieldView.input ~= nil then
			assert(fieldView.input.Text == tostring(defaults[fieldId]), "displayed value mismatch for " .. fieldId)
		end
	end
	view.setErrors({
		{ field = "panel_rating_wp", message = "Expected range error." },
	})
	assert(view._fieldErrorLabels.panel_rating_wp.Text == "Expected range error.", "field error not displayed")
	view.clearErrors()
	assert(view._fieldErrorLabels.panel_rating_wp.Text == "", "field errors not cleared")

	-- Project management list and confirmation states.
	view.setLoading(false)
	assert(projectControls.nameInput.TextEditable == true, "project name input should enable after configuration state")
	view.setProjectListError("Unable to access saved projects.")
	assert(projectControls.emptyLabel.Visible == false, "list failure must not appear as a successful empty list")
	assert(projectControls.countLabel.Text == "Projects: unavailable", "unavailable count label mismatch")
	view.setProjects({
		{ projectId = "project-1", projectName = "Solar Farm A", createdAt = 1, updatedAt = 1 },
		{ projectId = "project-2", projectName = "Solar Farm B", createdAt = 2, updatedAt = 2 },
	})
	assert(projectControls.rows[1].frame.Visible == true, "first project row should be visible")
	assert(projectControls.rows[1].label.Text == "Solar Farm A", "first project name mismatch")
	assert(projectControls.rows[2].frame.Visible == true, "second project row should be visible")
	assert(projectControls.rows[3].frame.Visible == false, "unused project rows should stay hidden")
	assert(projectControls.emptyLabel.Visible == false, "empty label should hide when projects exist")
	assert(projectControls.countLabel.Text == "Projects: 2 / 20", "project count label mismatch")

	view.showReplaceConfirmation("Solar Farm A", "project-1", "Solar Farm A")
	assert(projectControls.confirmPanel.Visible == true, "replace confirmation should show")
	assert(projectControls.confirmButton.Text == "Replace", "replace confirmation button label")
	assert(string.find(projectControls.confirmLabel.Text, "Solar Farm A", 1, true) ~= nil, "replace confirmation should identify project")
	view.clearProjectConfirmations()
	assert(projectControls.confirmPanel.Visible == false, "confirmation should clear")

	view.showDeleteConfirmation("project-2", "Solar Farm B")
	assert(projectControls.confirmPanel.Visible == true, "delete confirmation should show")
	assert(projectControls.confirmButton.Text == "Delete", "delete confirmation button label")
	view.setProjectLoading(true)
	assert(projectControls.confirmPanel.Visible == false, "loading should clear confirmation")
	assert(projectControls.nameInput.TextEditable == false, "project input should disable while loading")
	view.setProjectLoading(false)

	view.setProjects({})
	assert(projectControls.emptyLabel.Visible == true, "empty list should show empty label")
	assert(projectControls.countLabel.Text == "Projects: 0 / 20", "empty project count mismatch")

	view.setProjectListError("Unable to access saved projects.")
	assert(projectControls.statusLabel.TextColor3 == Color3.fromRGB(255, 120, 120), "project list error should use error colour")
	assert(projectControls.emptyLabel.Visible == true, "previously successful empty list should not become unavailable text")

	parent:Destroy()
	return true
end

return table.freeze(ConfigurationScreenSelfCheck)
