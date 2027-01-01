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

local function summarizeSections(model: Model, label: string): (number, number)
	local sectionCount = 0
	local representedCells = 0
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("Part") and string.match(descendant.Name, "_Section_%d+$") ~= nil then
			local part = descendant :: Part
			local widthLogic = part.Size.X / FarmBuilder.VisualScale
			local cells = math.floor((widthLogic + FarmBuilder.VisualSegmentGapM) / LayoutMath.ColumnPitchM + 0.5)
			assert(cells >= 1, label .. ": section must represent at least one logical cell")
			sectionCount += 1
			representedCells += cells
		end
	end
	return sectionCount, representedCells
end

local function assertGenerated(result: any, expectedLayout: string, expectedPanels: number, label: string): any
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

	local sectionCount, representedCells = summarizeSections(result.model, label)
	assert(sectionCount == result.metadata.visualRepresentationCount, label .. ": visual representation count mismatch")
	assert(representedCells == expectedPanels, label .. ": visual sections must represent all logical panels")
	return result.metadata
end

function FarmBuilderSelfCheck.run(): boolean
	local scale = FarmBuilder.VisualScale

	-- Default farm: grouped sections preserve 500,000 logical panels while keeping Part count bounded.
	local defaultConfig = copyDefaults()
	local defaultResult = FarmBuilder.build(defaultConfig)
	local defaultMetadata = assertGenerated(defaultResult, "rectangular", 500000, "default farm")
	assert(defaultMetadata.visualRepresentationCount == 177 * FarmBuilder.MaxRowSections, "default rectangular farm section count")
	assert(defaultMetadata.instanceCount == defaultMetadata.visualRepresentationCount + 2, "default farm instance count")
	defaultResult.model:Destroy()

	-- Partial final row and grouped-section geometry.
	local partialConfig = copyDefaults()
	partialConfig.panel_count = 35
	partialConfig.land_area_ha = 0.045
	partialConfig.array_spacing_m = 5.0
	local partialResult = FarmBuilder.build(partialConfig)
	local partialMetadata = assertGenerated(partialResult, "rectangular", 35, "partial rectangular farm")
	assert(partialMetadata.visualRepresentationCount == 13, "partial farm should have 8 + 5 grouped sections")
	local row0SectionCount = 0
	local row1SectionCount = 0
	for _, descendant in ipairs(partialResult.model:GetDescendants()) do
		if descendant:IsA("Part") then
			if string.match(descendant.Name, "^PanelRow_0_Section_%d+$") ~= nil then
				row0SectionCount += 1
			elseif string.match(descendant.Name, "^PanelRow_1_Section_%d+$") ~= nil then
				row1SectionCount += 1
			end
		end
	end
	assert(row0SectionCount == FarmBuilder.MaxRowSections, "full row must be divided into at most eight sections")
	assert(row1SectionCount == 5, "partial final row must use one section per logical cell when fewer than eight")

	local row0Section0 = getPart(partialResult.model, "PanelRow_0_Section_0", "partial farm")
	local row0Section1 = getPart(partialResult.model, "PanelRow_0_Section_1", "partial farm")
	local row1Section0 = getPart(partialResult.model, "PanelRow_1_Section_0", "partial farm")
	local rowPitchWorld = 5.0 * scale
	local rowDepthWorld = FarmBuilder.getVisualRowDepthM(5.0) * scale
	assertApprox(row0Section0.Size.Z, rowDepthWorld, "visual row depth")
	assert(row0Section0.Size.Z < rowPitchWorld, "visual row depth must be smaller than logical row pitch")
	assert(rowPitchWorld - row0Section0.Size.Z > 0, "visible ground gap between rows required")
	assertApprox(math.abs(row0Section0.Position.Z - row1Section0.Position.Z), rowPitchWorld, "row centre pitch")
	assert(row0Section0.Color == FarmBuilder.PanelColor, "first section colour")
	assert(row0Section1.Color == FarmBuilder.PanelColorAlt, "alternating section colour")

	local expectedSectionGapWorld = FarmBuilder.VisualSegmentGapM * scale
	for sectionIndex = 0, FarmBuilder.MaxRowSections - 2 do
		local current = getPart(partialResult.model, string.format("PanelRow_0_Section_%d", sectionIndex), "partial farm")
		local nextPart = getPart(partialResult.model, string.format("PanelRow_0_Section_%d", sectionIndex + 1), "partial farm")
		local gapWorld = (nextPart.Position.X - nextPart.Size.X / 2) - (current.Position.X + current.Size.X / 2)
		assert(gapWorld > 0, "section gap must be positive")
		assertApprox(gapWorld, expectedSectionGapWorld, "section gap")
	end

	local partialRepeat = FarmBuilder.build(partialConfig)
	assertGenerated(partialRepeat, "rectangular", 35, "repeat partial rectangular farm")
	local row0Section0Repeat = getPart(partialRepeat.model, "PanelRow_0_Section_0", "repeat partial farm")
	assert(row0Section0Repeat.Position == row0Section0.Position, "section position must be deterministic")
	assert(row0Section0Repeat.Size == row0Section0.Size, "section size must be deterministic")
	assert(row0Section0Repeat.Color == row0Section0.Color, "section colour must be deterministic")
	partialRepeat.model:Destroy()
	partialResult.model:Destroy()

	-- Accepted spacing values keep row depth below row pitch with a visible ground gap.
	for _, spacingValue in ipairs({ 1.0, 5.0, 20.0 }) do
		local spacingConfig = copyDefaults()
		spacingConfig.panel_count = 2829
		spacingConfig.array_spacing_m = spacingValue
		local spacingResult = FarmBuilder.build(spacingConfig)
		local spacingLabel = string.format("spacing %s farm", tostring(spacingValue))
		local spacingMetadata = assertGenerated(spacingResult, "rectangular", 2829, spacingLabel)
		assert(spacingMetadata.visualRepresentationCount == 9, spacingLabel .. ": expected 8 + 1 sections")
		local spacingRow0 = getPart(spacingResult.model, "PanelRow_0_Section_0", spacingLabel)
		local spacingRow1 = getPart(spacingResult.model, "PanelRow_1_Section_0", spacingLabel)
		local pitchWorld = spacingValue * scale
		local depthWorld = FarmBuilder.getVisualRowDepthM(spacingValue) * scale
		assertApprox(spacingRow0.Size.Z, depthWorld, spacingLabel .. " row depth")
		assert(spacingRow0.Size.Z < pitchWorld, spacingLabel .. ": row depth must be below row pitch")
		assert(pitchWorld - spacingRow0.Size.Z > 0, spacingLabel .. ": row gap must be positive")
		assertApprox(math.abs(spacingRow0.Position.Z - spacingRow1.Position.Z), pitchWorld, spacingLabel .. " row pitch")
		spacingResult.model:Destroy()
	end

	local landConfig = copyDefaults()
	landConfig.panel_count = 100
	landConfig.farm_layout = "land_fitted"
	local landResult = FarmBuilder.build(landConfig)
	assertGenerated(landResult, "land_fitted", 100, "land_fitted farm")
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
	local customMetadata = assertGenerated(customResult, "custom", 5, "custom farm")
	assert(customMetadata.visualRepresentationCount == 5, "custom farm should have 5 grouped sections")
	local block0SectionCount = 0
	local block1SectionCount = 0
	for _, descendant in ipairs(customResult.model:GetDescendants()) do
		if descendant:IsA("Part") then
			if string.match(descendant.Name, "^Block_0_Row_%d+_Section_%d+$") ~= nil then
				block0SectionCount += 1
			elseif string.match(descendant.Name, "^Block_1_Row_%d+_Section_%d+$") ~= nil then
				block1SectionCount += 1
			end
		end
	end
	assert(block0SectionCount == 3, "custom block 0 must preserve its 3 assigned panels")
	assert(block1SectionCount == 2, "custom block 1 must preserve its 2 assigned panels")
	local block0Row0Section0 = getPart(customResult.model, "Block_0_Row_0_Section_0", "custom farm")
	local block0Row0Section1 = getPart(customResult.model, "Block_0_Row_0_Section_1", "custom farm")
	local block0Row1Section0 = getPart(customResult.model, "Block_0_Row_1_Section_0", "custom farm")
	local block1Row0Section0 = getPart(customResult.model, "Block_1_Row_0_Section_0", "custom farm")
	getPart(customResult.model, "Block_1_Row_0_Section_1", "custom farm")
	assertApprox(
		block1Row0Section0.Position.X - block0Row0Section1.Position.X,
		LayoutMath.ColumnPitchM * scale,
		"custom block offset"
	)
	assertApprox(
		math.abs(block0Row1Section0.Position.Z - block0Row0Section0.Position.Z),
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
	local firstMetadata = assertGenerated(firstFarm, "rectangular", 500000, "atomic first farm")
	local okFirst = visualisation.setFarm(firstFarm.model, firstMetadata)
	assert(okFirst == true, "initial farm installation failed")
	assert(firstFarm.model.Parent == visualisation._viewport, "initial farm not installed in viewport")
	local smallConfig = copyDefaults()
	smallConfig.panel_count = 10
	local secondFarm = FarmBuilder.build(smallConfig)
	local secondMetadata = assertGenerated(secondFarm, "rectangular", 10, "atomic second farm")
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
