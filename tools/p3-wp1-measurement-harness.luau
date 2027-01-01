--!strict
-- P3-WP1 temporary Studio measurement harness (client context).
-- Copy into a temporary non-synced LocalScript in Roblox Studio Play Test client context.
-- This file is outside the Rojo project mappings and is not production code.
-- It only builds local Models, measures them, prints results, and destroys them.
-- It does not call remotes, modify server state, modify player data, or parent Models anywhere.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))

local localPlayer = Players.LocalPlayer
if localPlayer == nil then
	error("P3-WP1 harness requires a client LocalScript with LocalPlayer")
end
local PlayerScripts = localPlayer:WaitForChild("PlayerScripts")
local Client = PlayerScripts:WaitForChild("Client")
local FarmBuilder = require(Client:WaitForChild("FarmBuilder"))

local HARNESS_TRIALS = 3
local READINESS_TIMEOUT_SECONDS = 30
local TEST_CONFIGURATIONS = {
	{ name = "Small", panelCount = 10000 },
	{ name = "Medium", panelCount = 100000 },
	{ name = "Phase2Default", panelCount = 500000 },
}

type TestConfiguration = {
	name: string,
	panelCount: number,
}

local function makeConfig(panelCount: number): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	config.panel_count = panelCount
	return config
end

local function median(values: { number }): number?
	if #values == 0 then
		return nil
	end
	local sorted: { number } = table.clone(values)
	table.sort(sorted)
	local middle = math.floor((#sorted + 1) / 2)
	if #sorted % 2 == 1 then
		return sorted[middle]
	end
	return (sorted[middle] + sorted[middle + 1]) / 2
end

local function countDescendants(instance: Instance): number
	return #instance:GetDescendants()
end

local function inspectInitialFarmReadiness(): (boolean, string?, string?)
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	if playerGui == nil then
		return false, "PlayerGui", nil
	end
	local appGui = playerGui:FindFirstChild("MySolarSimulatorApp")
	if appGui == nil then
		return false, "PlayerGui.MySolarSimulatorApp", nil
	end
	local root = appGui:FindFirstChild("Root")
	if root == nil then
		return false, "MySolarSimulatorApp.Root", nil
	end
	local content = root:FindFirstChild("Content")
	if content == nil then
		return false, "Root.Content", nil
	end
	local visualisationScreen = content:FindFirstChild("VisualisationScreen")
	if visualisationScreen == nil then
		return false, "Content.VisualisationScreen", nil
	end
	local viewport = visualisationScreen:FindFirstChild("FarmViewport")
	if viewport == nil then
		return false, "VisualisationScreen.FarmViewport", nil
	end
	local farmModel = viewport:FindFirstChild("SolarFarmVisual")
	if farmModel == nil or not farmModel:IsA("Model") then
		return false, "FarmViewport.SolarFarmVisual", nil
	end
	local infoLabel = visualisationScreen:FindFirstChild("FarmInfo")
	if infoLabel == nil or not infoLabel:IsA("TextLabel") then
		return false, "VisualisationScreen.FarmInfo", nil
	end
	if string.find(infoLabel.Text, "Logical panels:", 1, true) == nil then
		return false, "FarmInfo content", nil
	end
	return true, nil, infoLabel.Text
end

local function waitForInitialFarmReadiness(): boolean
	print(string.format("[P3-WP1 harness] readiness waiting timeout_seconds=%.1f", READINESS_TIMEOUT_SECONDS))
	local waitStart = os.clock()
	while true do
		local ready, missing, infoText = inspectInitialFarmReadiness()
		if ready then
			print(
				string.format(
					"[P3-WP1 harness] readiness READY waited_seconds=%.6f info=%s",
					os.clock() - waitStart,
					tostring(infoText)
				)
			)
			return true
		end
		local waited = os.clock() - waitStart
		if waited >= READINESS_TIMEOUT_SECONDS then
			warn(
				string.format(
					"[P3-WP1 harness] readiness TIMEOUT waited_seconds=%.6f missing=%s",
					waited,
					tostring(missing)
				)
			)
			return false
		end
		task.wait(0.1)
	end
end

local function runHarness(): boolean
	local allPassed = true

	for _, test in ipairs(TEST_CONFIGURATIONS) do
		local times: { number } = {}
		local failures = 0
		for trial = 1, HARNESS_TRIALS do
			local config = makeConfig(test.panelCount)
			local startTime = os.clock()
			local ok, result = pcall(FarmBuilder.build, config)
			local elapsed = os.clock() - startTime

			if not ok then
				failures += 1
				allPassed = false
				warn(
					string.format(
						"[P3-WP1 harness] config=%s panel_count=%d trial=%d FAIL build_error=%s",
						test.name,
						test.panelCount,
						trial,
						tostring(result)
					)
				)
			elseif type(result) ~= "table" or result.isValid ~= true or result.model == nil or result.metadata == nil then
				failures += 1
				allPassed = false
				warn(
					string.format(
						"[P3-WP1 harness] config=%s panel_count=%d trial=%d FAIL generation_rejected",
						test.name,
						test.panelCount,
						trial
					)
				)
			else
				local model = result.model :: Model
				local metadata = result.metadata
				local reportOk, reportError = pcall(function(): ()
					local descendants = countDescendants(model)
					local instanceCount = descendants + 1
					print(
						string.format(
							"[P3-WP1 harness] config=%s panel_count=%d trial=%d build_seconds=%.6f logical_panels=%s visual_representations=%s model_descendants=%d instance_count=%d metadata_instance_count=%s layout=%s grid_capacity=%s cols_max=%s rows_max=%s",
							test.name,
							test.panelCount,
							trial,
							elapsed,
							tostring(metadata.logicalPanelCount),
							tostring(metadata.visualRepresentationCount),
							descendants,
							instanceCount,
							tostring(metadata.instanceCount),
							tostring(metadata.layoutType),
							tostring(metadata.gridCapacity),
							tostring(metadata.colsMax),
							tostring(metadata.rowsMax)
						)
					)
					table.insert(times, elapsed)
				end)
				pcall(function(): ()
					model:Destroy()
				end)
				if not reportOk then
					failures += 1
					allPassed = false
					warn(
						string.format(
							"[P3-WP1 harness] config=%s panel_count=%d trial=%d FAIL report_error=%s",
							test.name,
							test.panelCount,
							trial,
							tostring(reportError)
						)
					)
				end
			end
			task.wait()
		end

		local medianTime = median(times)
		if medianTime ~= nil then
			print(
				string.format(
					"[P3-WP1 harness] config=%s panel_count=%d valid_trials=%d failures=%d median_build_seconds=%.6f",
					test.name,
					test.panelCount,
					#times,
					failures,
					medianTime
				)
			)
		else
			print(
				string.format(
					"[P3-WP1 harness] config=%s panel_count=%d valid_trials=0 failures=%d median_build_seconds=NOT_MEASURED",
					test.name,
					test.panelCount,
					failures
				)
			)
		end
	end

	print(string.format("[P3-WP1 harness] complete all_passed=%s", tostring(allPassed)))
	return allPassed
end

local function main(): boolean
	print(string.format("[P3-WP1 harness] start trials=%d configs=%d", HARNESS_TRIALS, #TEST_CONFIGURATIONS))
	if not waitForInitialFarmReadiness() then
		warn("[P3-WP1 harness] FAIL readiness not satisfied; measurement trials not started")
		return false
	end
	return runHarness()
end

main()
