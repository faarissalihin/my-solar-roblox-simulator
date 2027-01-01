--!strict
-- Call require(...).run() manually in Roblox Studio client context; this module does not auto-run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local LayoutMath = require(Shared:WaitForChild("LayoutMath"))
local FarmBuilder = require(script.Parent:WaitForChild("FarmBuilder"))
local CameraController = require(script.Parent:WaitForChild("CameraController"))
local VisualisationScreen = require(script.Parent:WaitForChild("ui"):WaitForChild("screens"):WaitForChild("VisualisationScreen"))

local FarmBuilderSelfCheck = {}

local function copyDefaults(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

local function assertApprox(actual: number, expected: number, label: string): ()
	assert(math.abs(actual - expected) <= 1e-6, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local function getPart(model: Model, name: string, label: string): Part
	local part = model:FindFirstChild(name)
	assert(part ~= nil and part:IsA("Part"), label .. ": missing part " .. name)
	return part :: Part
end

local function summarizeModules(
	model: Model,
	spacingM: number,
	namePattern: string,
	label: string
): (number, number)
	local moduleWidthFactor = FarmBuilder.VisualScale * LayoutMath.ColumnPitchM * (1 - FarmBuilder.VisualModuleGapRatio)
	local bandDepthFactor = FarmBuilder.VisualScale * spacingM * (1 - FarmBuilder.VisualBandGapRatio)
	local moduleCount = 0
	local representedPanels = 0
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("Part") and string.match(descendant.Name, namePattern) ~= nil then
			local part = descendant :: Part
			local cells = math.floor(part.Size.X / moduleWidthFactor + 0.5)
			local rows = math.floor(part.Size.Z / bandDepthFactor + 0.5)
			assert(cells >= 1 and rows >= 1, label .. ": module must represent at least one logical cell")
			moduleCount += 1
			representedPanels += cells * rows
		end
	end
	return moduleCount, representedPanels
end

local function assertGenerated(
	result: any,
	expectedLayout: string,
	expectedPanels: number,
	spacingM: number,
	label: string
): any
	assert(result.isValid == true, label .. ": expected valid farm generation")
	assert(result.model ~= nil, label .. ": missing model")
	assert(result.metadata ~= nil, label .. ": missing metadata")
	assert(result.metadata.layoutType == expectedLayout, label .. ": layout mismatch")
	assert(result.metadata.logicalPanelCount == expectedPanels, label .. ": logical panel count mismatch")
	assert(result.metadata.visualRepresentationCount > 0, label .. ": no visual representations")
	assert(result.metadata.visualRepresentationCount <= result.metadata.logicalPanelCount, label .. ": visual representations cannot exceed logical panels")
	assert(result.metadata.instanceCount == #result.model:GetDescendants() + 1, label .. ": instance count mismatch")
	assert(result.metadata.instanceCount == result.metadata.visualRepresentationCount + 2, label .. ": unexpected model contents")
	assert(result.model:FindFirstChild("LandBoundary") ~= nil, label .. ": missing land boundary")

	local moduleCount, representedPanels = summarizeModules(result.model, spacingM, "_Module_%d+$", label)
	assert(moduleCount == result.metadata.visualRepresentationCount, label .. ": visual representation count mismatch")
	assert(representedPanels == expectedPanels, label .. ": visual modules must represent all logical panels")
	return result.metadata
end

function FarmBuilderSelfCheck.run(): boolean
	local scale = FarmBuilder.VisualScale

	-- Default farm: bounded module grid preserves 500,000 logical panels.
	local defaultConfig = copyDefaults()
	local defaultResult = FarmBuilder.build(defaultConfig)
	local defaultMetadata = assertGenerated(defaultResult, "rectangular", 500000, 5.0, "default farm")
	assert(defaultMetadata.visualRepresentationCount == 736, "default rectangular farm module count")
	assert(defaultMetadata.instanceCount == 738, "default rectangular farm instance count")
	assert(defaultResult.model:FindFirstChild("PanelBand_0_Module_31") ~= nil, "default farm must contain 32 modules across a band")
	assert(defaultResult.model:FindFirstChild("PanelBand_0_Module_32") == nil, "default farm module count per band must be bounded")
	assert(defaultResult.model:FindFirstChild("PanelBand_22_Module_0") == nil, "default farm band count must be bounded")
	assert(defaultResult.model:FindFirstChild("PanelRow_176_Module_31") ~= nil, "partial final row modules missing")
	defaultResult.model:Destroy()

	-- Partial final row and grouped module geometry.
	local partialConfig = copyDefaults()
	partialConfig.panel_count = 35
	partialConfig.land_area_ha = 0.045
	partialConfig.array_spacing_m = 5.0
	local partialResult = FarmBuilder.build(partialConfig)
	local partialMetadata = assertGenerated(partialResult, "rectangular", 35, 5.0, "partial rectangular farm")
	assert(partialMetadata.visualRepresentationCount == 17, "partial farm should have 15 + 2 modules")
	local row0ModuleCount = 0
	local row1ModuleCount = 0
	for _, descendant in ipairs(partialResult.model:GetDescendants()) do
		if descendant:IsA("Part") then
			if string.match(descendant.Name, "^PanelBand_0_Module_%d+$") ~= nil then
				row0ModuleCount += 1
			elseif string.match(descendant.Name, "^PanelRow_1_Module_%d+$") ~= nil then
				row1ModuleCount += 1
			end
		end
	end
	assert(row0ModuleCount == 15, "full row module count mismatch")
	assert(row1ModuleCount == 2, "partial final row module count mismatch")

	local row0Module0 = getPart(partialResult.model, "PanelBand_0_Module_0", "partial farm")
	local row0Module1 = getPart(partialResult.model, "PanelBand_0_Module_1", "partial farm")
	local row1Module0 = getPart(partialResult.model, "PanelRow_1_Module_0", "partial farm")
	local rowPitchWorld = 5.0 * scale
	local bandDepthWorld = 5.0 * scale * (1 - FarmBuilder.VisualBandGapRatio)
	assertApprox(row0Module0.Size.Z, bandDepthWorld, "visual band depth")
	assert(row0Module0.Size.Z < rowPitchWorld, "visual band depth must be smaller than row pitch")
	assert(rowPitchWorld - row0Module0.Size.Z > 0, "visible ground gap between rows required")
	assertApprox(math.abs(row0Module0.Position.Z - row1Module0.Position.Z), rowPitchWorld, "row centre pitch")
	assertApprox(row0Module0.Size.X, 2.0 * LayoutMath.ColumnPitchM * (1 - FarmBuilder.VisualModuleGapRatio) * scale, "module width")
	assert(row0Module0.Color == FarmBuilder.PanelColor, "first module colour")
	assert(row0Module1.Color == FarmBuilder.PanelColorAlt, "alternating module colour")

	local expectedModuleGapWorld = 2.0 * LayoutMath.ColumnPitchM * FarmBuilder.VisualModuleGapRatio * scale
	local gapWorld = (row0Module1.Position.X - row0Module1.Size.X / 2) - (row0Module0.Position.X + row0Module0.Size.X / 2)
	assert(gapWorld > 0, "module gap must be positive")
	assertApprox(gapWorld, expectedModuleGapWorld, "module gap")

	local partialRepeat = FarmBuilder.build(partialConfig)
	assertGenerated(partialRepeat, "rectangular", 35, 5.0, "repeat partial rectangular farm")
	local row0Module0Repeat = getPart(partialRepeat.model, "PanelBand_0_Module_0", "repeat partial farm")
	assert(row0Module0Repeat.Position == row0Module0.Position, "module position must be deterministic")
	assert(row0Module0Repeat.Size == row0Module0.Size, "module size must be deterministic")
	assert(row0Module0Repeat.Color == row0Module0.Color, "module colour must be deterministic")
	partialRepeat.model:Destroy()
	partialResult.model:Destroy()

	-- Accepted spacing values keep single-row band depth below row pitch with a visible gap.
	for _, spacingValue in ipairs({ 1.0, 5.0, 20.0 }) do
		local spacingConfig = copyDefaults()
		spacingConfig.panel_count = 2829
		spacingConfig.array_spacing_m = spacingValue
		local spacingResult = FarmBuilder.build(spacingConfig)
		local spacingLabel = string.format("spacing %s farm", tostring(spacingValue))
		local spacingMetadata = assertGenerated(spacingResult, "rectangular", 2829, spacingValue, spacingLabel)
		assert(spacingMetadata.visualRepresentationCount == 33, spacingLabel .. ": expected 32 + 1 modules")
		local spacingRow0 = getPart(spacingResult.model, "PanelBand_0_Module_0", spacingLabel)
		local spacingRow1 = getPart(spacingResult.model, "PanelRow_1_Module_0", spacingLabel)
		local pitchWorld = spacingValue * scale
		local depthWorld = spacingValue * scale * (1 - FarmBuilder.VisualBandGapRatio)
		assertApprox(spacingRow0.Size.Z, depthWorld, spacingLabel .. " band depth")
		assert(spacingRow0.Size.Z < pitchWorld, spacingLabel .. ": band depth must be below row pitch")
		assert(pitchWorld - spacingRow0.Size.Z > 0, spacingLabel .. ": row gap must be positive")
		assertApprox(math.abs(spacingRow0.Position.Z - spacingRow1.Position.Z), pitchWorld, spacingLabel .. " row pitch")
		spacingResult.model:Destroy()
	end

	local landConfig = copyDefaults()
	landConfig.panel_count = 100
	landConfig.farm_layout = "land_fitted"
	local landResult = FarmBuilder.build(landConfig)
	assertGenerated(landResult, "land_fitted", 100, 5.0, "land_fitted farm")
	landResult.model:Destroy()

	local customConfig = copyDefaults()
	customConfig.panel_count = 5
	customConfig.land_area_ha = 0.045
	customConfig.array_spacing_m = 5.0
	customConfig.farm_layout = "custom"
	local customWithoutBlocks = FarmBuilder.build(customConfig)
	assert(customWithoutBlocks.isValid == false and customWithoutBlocks.model == nil, "custom without blocks must reject")
	assert(customWithoutBlocks.errors ~= nil and #customWithoutBlocks.errors > 0, "custom rejection should include errors")

	local customBlocks = {
		{ a = 0, b = 0, cols = 2, rows = 2 },
		{ a = 2, b = 0, cols = 2, rows = 2 },
	}
	local customResult = FarmBuilder.build(customConfig, customBlocks)
	local customMetadata = assertGenerated(customResult, "custom", 5, 5.0, "custom farm")
	assert(customMetadata.visualRepresentationCount == 3, "custom farm should have 3 grouped modules")
	local block0ModuleCount, block0Panels = summarizeModules(customResult.model, 5.0, "^Block_0_.*_Module_%d+$", "custom block 0")
	local block1ModuleCount, block1Panels = summarizeModules(customResult.model, 5.0, "^Block_1_.*_Module_%d+$", "custom block 1")
	assert(block0ModuleCount == 2 and block0Panels == 3, "custom block 0 must preserve its 3 assigned panels")
	assert(block1ModuleCount == 1 and block1Panels == 2, "custom block 1 must preserve its 2 assigned panels")
	local block0BandModule = getPart(customResult.model, "Block_0_Band_0_Module_0", "custom farm")
	local block0PartialModule = getPart(customResult.model, "Block_0_Row_1_Module_0", "custom farm")
	local block1BandModule = getPart(customResult.model, "Block_1_Band_0_Module_0", "custom farm")
	assertApprox(
		block1BandModule.Position.X - block0BandModule.Position.X,
		2 * LayoutMath.ColumnPitchM * scale,
		"custom block offset"
	)
	assertApprox(
		math.abs(block0PartialModule.Position.Z - block0BandModule.Position.Z),
		5.0 * scale,
		"custom block row offset"
	)
	customResult.model:Destroy()

	local invalidConfig = copyDefaults()
	invalidConfig.panel_count = 0
	local invalidResult = FarmBuilder.build(invalidConfig)
	assert(invalidResult.isValid == false and invalidResult.model == nil, "invalid config must reject visual generation")

	local insufficientConfig = copyDefaults()
	insufficientConfig.panel_count = 800000
	local insufficientResult = FarmBuilder.build(insufficientConfig)
	assert(
		insufficientResult.isValid == false and insufficientResult.model == nil and insufficientResult.metadata == nil,
		"insufficient capacity must reject without returning a partial model"
	)

	-- Atomic scene replacement: previous scene remains until new scene is installed.
	local screenParent = Instance.new("ScreenGui")
	local visualisation = VisualisationScreen.create(screenParent)
	local firstFarm = FarmBuilder.build(defaultConfig)
	local firstMetadata = assertGenerated(firstFarm, "rectangular", 500000, 5.0, "atomic first farm")
	local okFirst = visualisation.setFarm(firstFarm.model, firstMetadata)
	assert(okFirst == true, "initial farm installation failed")
	assert(firstFarm.model.Parent == visualisation._viewport, "initial farm not installed in viewport")
	local smallConfig = copyDefaults()
	smallConfig.panel_count = 10
	local secondFarm = FarmBuilder.build(smallConfig)
	local secondMetadata = assertGenerated(secondFarm, "rectangular", 10, 5.0, "atomic second farm")
	local okSecond = visualisation.setFarm(secondFarm.model, secondMetadata)
	assert(okSecond == true, "replacement farm installation failed")
	assert(secondFarm.model.Parent == visualisation._viewport, "replacement farm not installed in viewport")
	assert(firstFarm.model.Parent == nil, "previous farm was not removed after successful replacement")
	local invalidModel: any = {}
	local okFailed, failedMessage = pcall(function(): ()
		visualisation.setFarm(invalidModel, {})
	end)
	assert(okFailed == false and type(failedMessage) == "string", "invalid scene replacement should fail")
	assert(secondFarm.model.Parent == visualisation._viewport, "previous valid scene must be preserved on failed replacement")
	visualisation.clearFarm()
	screenParent:Destroy()

	local camera = Instance.new("Camera")
	local controller = CameraController.new(Vector3.new(0, 0, 0), 10)
	controller.apply(camera)
	assert(camera.CFrame ~= nil, "camera apply failed")
	local initialAzimuth = controller.getAzimuth()
	controller.orbit(math.rad(15))
	assert(controller.getAzimuth() ~= initialAzimuth, "camera orbit failed")
	controller.zoom(0.5)
	assert(controller.getDistance() == 5, "camera zoom failed")
	controller.reset(Vector3.new(0, 0, 0), 20)
	assert(controller.getDistance() == 20, "camera reset failed")
	controller.apply(camera)
	camera:Destroy()

	return true
end

return table.freeze(FarmBuilderSelfCheck)
