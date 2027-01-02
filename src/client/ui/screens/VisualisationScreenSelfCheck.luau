--!strict
-- Call require(...).run() manually in Roblox Studio client context; this module does not auto-run.
-- P4-WP2 targeted verification for the read-only Configuration Summary in FarmInfo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local FarmBuilder = require(script.Parent.Parent.Parent:WaitForChild("FarmBuilder"))
local VisualisationScreen = require(script.Parent:WaitForChild("VisualisationScreen"))

local VisualisationScreenSelfCheck = {}

local function copyDefaults(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

local function copyConfig(config: { [string]: any }): { [string]: any }
	local copy: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		copy[fieldId] = config[fieldId]
	end
	return copy
end

local function assertConfigUnchanged(actual: { [string]: any }, expected: { [string]: any }, label: string): ()
	local count = 0
	for _ in pairs(actual) do
		count += 1
	end
	assert(count == #PhysicalConfig.FieldOrder, label .. ": unexpected config keys")
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		assert(actual[fieldId] == expected[fieldId], label .. ": config mutated at " .. fieldId)
	end
end

local function assertSummaryContains(text: string, config: { [string]: any }, label: string): ()
	local fields: any = PhysicalConfig.Fields
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		local field = fields[fieldId]
		local unit = if type(field.unit) == "string" and field.unit ~= "enum" then " " .. field.unit else ""
		local expected = string.format("%s: %s%s", tostring(field.label), tostring(config[fieldId]), unit)
		assert(string.find(text, expected, 1, true) ~= nil, label .. ": missing summary field '" .. fieldId .. "' expected '" .. expected .. "' in '" .. text .. "'")
	end
end

local function makeConfig1(): { [string]: any }
	local config = copyDefaults()
	config.panel_count = 10
	config.panel_rating_wp = 600
	config.land_area_ha = 0.045
	config.array_spacing_m = 5.0
	config.panel_azimuth_deg = 120
	config.panel_tilt_deg = 25
	config.farm_layout = "rectangular"
	return config
end

local function makeConfig2(): { [string]: any }
	local config = copyDefaults()
	config.panel_count = 12
	config.panel_rating_wp = 700
	config.land_area_ha = 0.05
	config.array_spacing_m = 4.0
	config.panel_azimuth_deg = 90
	config.panel_tilt_deg = 30
	config.farm_layout = "land_fitted"
	return config
end

function VisualisationScreenSelfCheck.run(): boolean
	local parent = Instance.new("Frame")
	parent.Name = "VisualisationScreenSelfCheckParent"
	local visualisation = VisualisationScreen.create(parent)
	local infoObject = visualisation.frame:FindFirstChild("FarmInfo")
	assert(infoObject ~= nil and infoObject:IsA("TextLabel"), "FarmInfo must exist as a TextLabel")
	local infoLabel = infoObject :: TextLabel

	-- Read-only presentation: no TextBox or editable input in the visualisation screen.
	for _, descendant in ipairs(visualisation.frame:GetDescendants()) do
		assert(not descendant:IsA("TextBox"), "Visualisation screen must not include editable inputs")
	end

	local config1 = makeConfig1()
	local config2 = makeConfig2()
	local config1Before = copyConfig(config1)
	local config2Before = copyConfig(config2)
	local result1: any = FarmBuilder.build(config1)
	assert(result1.isValid == true and result1.model ~= nil and result1.metadata ~= nil, "config1 must build")
	local result2: any = FarmBuilder.build(config2)
	assert(result2.isValid == true and result2.model ~= nil and result2.metadata ~= nil, "config2 must build")

	local ok1 = visualisation.setFarm(result1.model, result1.metadata, config1)
	assert(ok1 == true, "config1 scene installation failed")
	local text1 = infoLabel.Text
	assertSummaryContains(text1, config1, "first successful generation")
	assert(
		string.find(text1, "Visual representations: " .. tostring(result1.metadata.visualRepresentationCount), 1, true) ~= nil,
		"summary must include available visual representation count"
	)
	assert(result1.model.Parent == visualisation._viewport, "config1 model not installed")

	-- Rejected generation/validation must not alter the last valid summary.
	local invalidConfig = copyDefaults()
	invalidConfig.panel_count = 0
	local rejectedResult = FarmBuilder.build(invalidConfig)
	assert(rejectedResult.isValid == false and rejectedResult.model == nil, "invalid config must not produce a model")
	assert(infoLabel.Text == text1, "rejected generation must retain last valid summary")

	-- Failed scene replacement must retain previous model and summary.
	local invalidModel: any = {}
	local replaceOk, replaceError = pcall(function(): ()
		visualisation.setFarm(invalidModel, {}, config2)
	end)
	assert(replaceOk == false and type(replaceError) == "string", "invalid scene replacement should fail")
	assert(infoLabel.Text == text1, "failed replacement must retain previous summary")
	assert(result1.model.Parent == visualisation._viewport, "failed replacement must retain previous model")

	-- Successful regeneration updates summary to the newly generated scene only.
	local ok2 = visualisation.setFarm(result2.model, result2.metadata, config2)
	assert(ok2 == true, "config2 scene installation failed")
	local text2 = infoLabel.Text
	assertSummaryContains(text2, config2, "second successful generation")
	assert(
		string.find(text2, "Visual representations: " .. tostring(result2.metadata.visualRepresentationCount), 1, true) ~= nil,
		"updated summary must include new visual representation count"
	)
	assert(result2.model.Parent == visualisation._viewport, "config2 model not installed")
	assert(result1.model.Parent == nil, "previous model must be removed after successful replacement")
	assert(text2 ~= text1, "summary must change when generated configuration changes")

	-- Another failed replacement after regeneration retains the newer summary.
	local failedAgain = pcall(function(): ()
		visualisation.setFarm(invalidModel, {}, config1)
	end)
	assert(failedAgain == false, "second invalid scene replacement should fail")
	assert(infoLabel.Text == text2, "second failed replacement must retain last valid summary")
	assert(result2.model.Parent == visualisation._viewport, "second failed replacement must retain current model")

	assertConfigUnchanged(config1, config1Before, "config1 snapshot")
	assertConfigUnchanged(config2, config2Before, "config2 snapshot")

	visualisation.clearFarm()
	assert(infoLabel.Text == "No farm generated yet.", "clearFarm must reset summary")
	parent:Destroy()
	return true
end

return table.freeze(VisualisationScreenSelfCheck)
