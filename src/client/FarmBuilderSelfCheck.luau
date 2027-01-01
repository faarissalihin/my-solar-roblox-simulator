--!strict
-- Call require(...).run() manually in Roblox Studio client context; this module does not auto-run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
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

local function assertGenerated(result: any, expectedLayout: string, expectedPanels: number, label: string): any
	assert(result.isValid == true, label .. ": expected valid farm generation")
	assert(result.model ~= nil, label .. ": missing model")
	assert(result.metadata ~= nil, label .. ": missing metadata")
	assert(result.metadata.layoutType == expectedLayout, label .. ": layout mismatch")
	assert(result.metadata.logicalPanelCount == expectedPanels, label .. ": logical panel count mismatch")
	assert(result.metadata.visualRepresentationCount > 0, label .. ": no visual representations")
	assert(result.metadata.visualRepresentationCount < result.metadata.logicalPanelCount, label .. ": visual representations must be grouped")
	assert(result.metadata.instanceCount > result.metadata.visualRepresentationCount, label .. ": instance count should include land and model")
	assert(result.model:FindFirstChild("LandBoundary") ~= nil, label .. ": missing land boundary")
	return result.metadata
end

function FarmBuilderSelfCheck.run(): boolean
	local defaultConfig = copyDefaults()
	local defaultResult = FarmBuilder.build(defaultConfig)
	local defaultMetadata = assertGenerated(defaultResult, "rectangular", 500000, "default farm")
	assert(defaultMetadata.visualRepresentationCount == 177, "default rectangular rows should produce 177 grouped row representations")
	defaultResult.model:Destroy()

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
	assert(customMetadata.visualRepresentationCount == 3, "custom rows should produce 3 grouped representations")
	customResult.model:Destroy()

	local invalidConfig = copyDefaults()
	invalidConfig.panel_count = 0
	local invalidResult = FarmBuilder.build(invalidConfig)
	assert(invalidResult.isValid == false and invalidResult.model == nil, "invalid config must reject visual generation")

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
