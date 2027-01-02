--!strict
-- P3-WP2 temporary A4-only builder stress-test harness (client LocalScript context).
-- This file is outside the Rojo project mappings and is not production code.
-- It runs ONLY A4: panel_count = 790000, land_area_ha = 400, other fields from PhysicalConfig.Defaults.
-- It does not run A0, A1, A2, A3, A5, B1-B4, ST-02 repeated tests or ST-03 invalid configuration tests.
-- It does not call remotes, modify server/player config, parent models anywhere, or modify production code.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local LayoutMath = require(Shared:WaitForChild("LayoutMath"))

local localPlayer = Players.LocalPlayer
if localPlayer == nil then
	error("P3-WP2 A4 harness requires a client LocalScript with LocalPlayer")
end
local PlayerScripts = localPlayer:WaitForChild("PlayerScripts")
local Client = PlayerScripts:WaitForChild("Client")
local FarmBuilder = require(Client:WaitForChild("FarmBuilder"))

local READINESS_TIMEOUT_SECONDS = 30
local A4_PANEL_COUNT = 790000
local A4_LAND_AREA_HA = 400

local function makeA4Config(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	config.panel_count = A4_PANEL_COUNT
	config.land_area_ha = A4_LAND_AREA_HA
	return config
end

local function findInitialFarmModel(): Model?
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	if playerGui == nil then
		return nil
	end
	local appGui = playerGui:FindFirstChild("MySolarSimulatorApp")
	if appGui == nil then
		return nil
	end
	local root = appGui:FindFirstChild("Root")
	if root == nil then
		return nil
	end
	local content = root:FindFirstChild("Content")
	if content == nil then
		return nil
	end
	local visualisationScreen = content:FindFirstChild("VisualisationScreen")
	if visualisationScreen == nil then
		return nil
	end
	local viewport = visualisationScreen:FindFirstChild("FarmViewport")
	if viewport == nil then
		return nil
	end
	local farmModel = viewport:FindFirstChild("SolarFarmVisual")
	if farmModel ~= nil and farmModel:IsA("Model") then
		return farmModel
	end
	return nil
end

local function waitForInitialFarmReadiness(): boolean
	print(string.format("[P3-WP2 A4 harness] readiness waiting timeout_seconds=%.1f", READINESS_TIMEOUT_SECONDS))
	local waitStart = os.clock()
	while true do
		if findInitialFarmModel() ~= nil then
			print(string.format("[P3-WP2 A4 harness] readiness READY waited_seconds=%.6f", os.clock() - waitStart))
			return true
		end
		local waited = os.clock() - waitStart
		if waited >= READINESS_TIMEOUT_SECONDS then
			warn(string.format("[P3-WP2 A4 harness] readiness TIMEOUT waited_seconds=%.6f", waited))
			return false
		end
		task.wait(0.1)
	end
end

local function runA4(): boolean
	local config = makeA4Config()
	local preflight = LayoutMath.computeGridCapacity(config.land_area_ha, config.array_spacing_m)
	local margin: number? = nil
	if preflight.isValid == true and preflight.gridCapacity ~= nil then
		margin = preflight.gridCapacity - A4_PANEL_COUNT
	end
	local preflightValid = preflight.isValid == true
		and preflight.gridCapacity ~= nil
		and A4_PANEL_COUNT <= preflight.gridCapacity
	print(
		string.format(
			"[P3-WP2 A4 harness] ST-01 preflight id=A4 panel_count=%d land_area_ha=%d grid_capacity=%s capacity_margin=%s cols_max=%s rows_max=%s capacity_valid=%s preflight_valid=%s",
			A4_PANEL_COUNT,
			A4_LAND_AREA_HA,
			tostring(preflight.gridCapacity),
			tostring(margin),
			tostring(preflight.colsMax),
			tostring(preflight.rowsMax),
			tostring(preflight.isValid),
			tostring(preflightValid)
		)
	)
	if not preflightValid then
		warn("[P3-WP2 A4 harness] ST-01 preflight FAIL; A4 build not started")
		return false
	end

	local startTime = os.clock()
	local ok, result = pcall(FarmBuilder.build, config)
	local elapsed = os.clock() - startTime
	if not ok then
		warn(string.format("[P3-WP2 A4 harness] A4 FAIL build_error=%s", tostring(result)))
		return false
	end
	if type(result) ~= "table" or result.isValid ~= true or result.model == nil or result.metadata == nil then
		if type(result) == "table" and result.model ~= nil and typeof(result.model) == "Instance" then
			local cleanupOk, cleanupError = pcall(function(): ()
				result.model:Destroy()
			end)
			if not cleanupOk then
				warn(string.format("[P3-WP2 A4 harness] A4 FAIL defensive_cleanup_error=%s", tostring(cleanupError)))
			end
		end
		local firstError = "none"
		if type(result) == "table" and type(result.errors) == "table" and result.errors[1] ~= nil then
			firstError = tostring(result.errors[1].code) .. ":" .. tostring(result.errors[1].message)
		end
		warn(string.format("[P3-WP2 A4 harness] A4 FAIL generation_rejected first_error=%s", firstError))
		return false
	end

	local model = result.model :: Model
	local metadata = result.metadata
	local reportOk, reportDetail = pcall(function(): boolean
		local descendants = #model:GetDescendants()
		local instanceCount = descendants + 1
		local landBoundaryOk = model:FindFirstChild("LandBoundary") ~= nil
		local modulePartCount = 0
		for _, descendant in ipairs(model:GetDescendants()) do
			if descendant:IsA("Part") and string.match(descendant.Name, "_Module_%d+$") ~= nil then
				modulePartCount += 1
			end
		end
		local logicalOk = metadata.logicalPanelCount == A4_PANEL_COUNT
		local instanceOk = metadata.instanceCount == instanceCount
		local descendantsOk = descendants == metadata.visualRepresentationCount + 1
		local modulesOk = modulePartCount == metadata.visualRepresentationCount and modulePartCount > 0
		local unparentedOk = model.Parent == nil
		local integrityOk = landBoundaryOk and logicalOk and instanceOk and descendantsOk and modulesOk and unparentedOk
		local resultText = string.format(
			"[P3-WP2 A4 harness] A4 build_seconds=%.6f logical_panels=%s visual_representations=%s model_descendants=%d module_parts=%d instance_count=%d metadata_instance_count=%s grid_capacity=%s cols_max=%s rows_max=%s land_boundary=%s logical_match=%s descendants_match=%s modules_match=%s unparented=%s integrity_check=%s",
			elapsed,
			tostring(metadata.logicalPanelCount),
			tostring(metadata.visualRepresentationCount),
			descendants,
			modulePartCount,
			instanceCount,
			tostring(metadata.instanceCount),
			tostring(metadata.gridCapacity),
			tostring(metadata.colsMax),
			tostring(metadata.rowsMax),
			tostring(landBoundaryOk),
			tostring(logicalOk),
			tostring(descendantsOk),
			tostring(modulesOk),
			tostring(unparentedOk),
			tostring(integrityOk)
		)
		if integrityOk then
			print(resultText)
		else
			warn(resultText .. " FAIL integrity_check")
		end
		return integrityOk
	end)
	local destroyOk, destroyError = pcall(function(): ()
		model:Destroy()
	end)
	if not destroyOk then
		warn(string.format("[P3-WP2 A4 harness] A4 FAIL cleanup_error=%s", tostring(destroyError)))
	end
	print(string.format("[P3-WP2 A4 harness] A4 cleanup_ok=%s", tostring(destroyOk)))
	if not reportOk then
		warn(string.format("[P3-WP2 A4 harness] A4 FAIL report_error=%s", tostring(reportDetail)))
		return false
	end
	return destroyOk
end

local function main(): boolean
	print(
		string.format(
			"[P3-WP2 A4 harness] start A4_only=true panel_count=%d land_area_ha=%d",
			A4_PANEL_COUNT,
			A4_LAND_AREA_HA
		)
	)
	if not waitForInitialFarmReadiness() then
		warn("[P3-WP2 A4 harness] FAIL readiness not satisfied; A4 not executed")
		return false
	end
	local a4Passed = runA4()
	print(string.format("[P3-WP2 A4 harness] complete a4_passed=%s", tostring(a4Passed)))
	return a4Passed
end

main()
