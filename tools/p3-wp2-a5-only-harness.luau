--!strict
-- P3-WP2 temporary A5-only capacity rejection harness (client LocalScript context).
-- This file is outside the Rojo project mappings and is not production code.
-- A5 expects rejection at LayoutMath preflight: panel_count = 800000, land_area_ha = 400.
-- When preflight rejects capacity, FarmBuilder.build is NOT called.
-- If preflight unexpectedly allows the configuration, that is FAIL/investigation (not success).
-- No other A/B stages, repeated tests or invalid-config test matrix are included.
-- It does not call remotes, modify server/player config, parent models anywhere, or modify production code.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local LayoutMath = require(Shared:WaitForChild("LayoutMath"))

local localPlayer = Players.LocalPlayer
if localPlayer == nil then
	error("P3-WP2 A5 harness requires a client LocalScript with LocalPlayer")
end
local PlayerScripts = localPlayer:WaitForChild("PlayerScripts")
local Client = PlayerScripts:WaitForChild("Client")
local FarmBuilder = require(Client:WaitForChild("FarmBuilder"))

local READINESS_TIMEOUT_SECONDS = 30
local A5_PANEL_COUNT = 800000
local A5_LAND_AREA_HA = 400

local function makeA5Config(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	config.panel_count = A5_PANEL_COUNT
	config.land_area_ha = A5_LAND_AREA_HA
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
	print(string.format("[P3-WP2 A5 harness] readiness waiting timeout_seconds=%.1f", READINESS_TIMEOUT_SECONDS))
	local waitStart = os.clock()
	while true do
		if findInitialFarmModel() ~= nil then
			print(string.format("[P3-WP2 A5 harness] readiness READY waited_seconds=%.6f", os.clock() - waitStart))
			return true
		end
		local waited = os.clock() - waitStart
		if waited >= READINESS_TIMEOUT_SECONDS then
			warn(string.format("[P3-WP2 A5 harness] readiness TIMEOUT waited_seconds=%.6f", waited))
			return false
		end
		task.wait(0.1)
	end
end

local function runA5(): boolean
	local config = makeA5Config()
	local preflight = LayoutMath.computeGridCapacity(config.land_area_ha, config.array_spacing_m)
	local margin: number? = nil
	if preflight.isValid == true and preflight.gridCapacity ~= nil then
		margin = preflight.gridCapacity - A5_PANEL_COUNT
	end
	local expectedCapacityExceeded = preflight.isValid == true
		and preflight.gridCapacity ~= nil
		and A5_PANEL_COUNT > preflight.gridCapacity
	print(
		string.format(
			"[P3-WP2 A5 harness] ST-01 preflight id=A5 panel_count=%d land_area_ha=%d grid_capacity=%s capacity_margin=%s cols_max=%s rows_max=%s capacity_valid=%s expected_capacity_exceeded=%s",
			A5_PANEL_COUNT,
			A5_LAND_AREA_HA,
			tostring(preflight.gridCapacity),
			tostring(margin),
			tostring(preflight.colsMax),
			tostring(preflight.rowsMax),
			tostring(preflight.isValid),
			tostring(expectedCapacityExceeded)
		)
	)

	if not preflight.isValid or preflight.gridCapacity == nil then
		warn("[P3-WP2 A5 harness] A5 FAIL unexpected_preflight_error requires_investigation build_started=false")
		return false
	end
	if expectedCapacityExceeded then
		print(
			string.format(
				"[P3-WP2 A5 harness] A5 expected_rejection=PASS reason=panel_count_exceeds_grid_capacity panel_count=%d grid_capacity=%s capacity_margin=%s build_started=false cleanup_required=false",
				A5_PANEL_COUNT,
				tostring(preflight.gridCapacity),
				tostring(margin)
			)
		)
		return true
	end

	warn(
		string.format(
			"[P3-WP2 A5 harness] A5 FAIL unexpected_preflight_allowed requires_investigation panel_count=%d grid_capacity=%s build_started=true",
			A5_PANEL_COUNT,
			tostring(preflight.gridCapacity)
		)
	)
	local startTime = os.clock()
	local ok, result = pcall(FarmBuilder.build, config)
	local elapsed = os.clock() - startTime
	if not ok then
		warn(string.format("[P3-WP2 A5 harness] A5 FAIL unexpected_preflight_allowed build_error=%s requires_investigation", tostring(result)))
		return false
	end
	local returnedModel: Instance? = nil
	if type(result) == "table" and result.model ~= nil and typeof(result.model) == "Instance" then
		returnedModel = result.model
	end
	local cleanupOk = true
	local cleanupError: any = nil
	if returnedModel ~= nil then
		local modelToClean = returnedModel
		cleanupOk, cleanupError = pcall(function(): ()
			modelToClean:Destroy()
		end)
	end
	if type(result) ~= "table" or result.isValid ~= true or result.model == nil or result.metadata == nil then
		local firstError = "none"
		if type(result) == "table" and type(result.errors) == "table" and result.errors[1] ~= nil then
			firstError = tostring(result.errors[1].code) .. ":" .. tostring(result.errors[1].message)
		end
		warn(
			string.format(
				"[P3-WP2 A5 harness] A5 FAIL unexpected_preflight_allowed_builder_rejected build_seconds=%.6f first_error=%s cleanup_ok=%s requires_investigation",
				elapsed,
				firstError,
				tostring(cleanupOk)
			)
		)
		return false
	end
	warn(
		string.format(
			"[P3-WP2 A5 harness] A5 FAIL unexpected_model_built build_seconds=%.6f logical_panels=%s visual_representations=%s cleanup_ok=%s requires_investigation",
			elapsed,
			tostring(result.metadata.logicalPanelCount),
			tostring(result.metadata.visualRepresentationCount),
			tostring(cleanupOk)
		)
	)
	if not cleanupOk then
		warn(string.format("[P3-WP2 A5 harness] A5 FAIL unexpected_model_build_cleanup_error=%s", tostring(cleanupError)))
	end
	return false
end

local function main(): boolean
	print(
		string.format(
			"[P3-WP2 A5 harness] start A5_only=true panel_count=%d land_area_ha=%d",
			A5_PANEL_COUNT,
			A5_LAND_AREA_HA
		)
	)
	if not waitForInitialFarmReadiness() then
		warn("[P3-WP2 A5 harness] FAIL readiness not satisfied; A5 not executed")
		return false
	end
	local a5Passed = runA5()
	print(string.format("[P3-WP2 A5 harness] complete a5_passed=%s", tostring(a5Passed)))
	return a5Passed
end

main()
