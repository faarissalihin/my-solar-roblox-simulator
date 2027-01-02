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
	local expectedCanvasHeight = 14 + (expectedRowCount - 1) * 94 + 86 + 14
	assert(fieldsScroll.CanvasSize.Y.Offset == expectedCanvasHeight, "ScrollingFrame canvas height mismatch")
	assert(fieldsScroll.Size.Y.Scale == 1, "ScrollingFrame must fill the remaining screen height")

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

	parent:Destroy()
	return true
end

return table.freeze(ConfigurationScreenSelfCheck)
