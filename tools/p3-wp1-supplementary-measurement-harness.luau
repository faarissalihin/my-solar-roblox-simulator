--!strict
-- P3-WP1 supplementary Studio measurement harness (client context).
-- Copy into a temporary non-synced LocalScript in Roblox Studio Play Test client context.
-- This file is outside the Rojo project mappings and is not production code.
-- It only observes existing UI/state and prompts the Owner to perform valid Configuration UI edits.
-- It does not call remotes directly, modify server state, modify production code, or parent Models.

local Players = game:GetService("Players")
local Stats = game:GetService("Stats")

local localPlayer = Players.LocalPlayer
if localPlayer == nil then
	error("P3-WP1 supplementary harness requires a client LocalScript with LocalPlayer")
end

local HARNESS_TRIALS = 3
local READINESS_TIMEOUT_SECONDS = 30
local UI_START_TIMEOUT_SECONDS = 60
local UI_END_TIMEOUT_SECONDS = 60

type TestConfiguration = {
	name: string,
	panelCount: number,
}

type TrialAction = {
	description: string,
	field: string,
	value: number?,
}

type UiNodes = {
	statusLabel: TextLabel,
	farmInfoLabel: TextLabel,
	viewport: ViewportFrame,
}

local TEST_CONFIGURATIONS: { TestConfiguration } = {
	{ name = "Small", panelCount = 10000 },
	{ name = "Medium", panelCount = 100000 },
	{ name = "Phase2Default", panelCount = 500000 },
}
local TRIAL_ACTIONS: { TrialAction } = {
	{
		description = "Set panel_count to the test value and click Apply",
		field = "panel_count",
	},
	{
		description = "Set panel_tilt_deg to 16 and click Apply",
		field = "panel_tilt_deg",
		value = 16,
	},
	{
		description = "Set panel_tilt_deg to 15 and click Apply",
		field = "panel_tilt_deg",
		value = 15,
	},
}

local function findUiNodes(): (UiNodes?, string?)
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	if playerGui == nil then
		return nil, "PlayerGui"
	end
	local appGui = playerGui:FindFirstChild("MySolarSimulatorApp")
	if appGui == nil then
		return nil, "PlayerGui.MySolarSimulatorApp"
	end
	local root = appGui:FindFirstChild("Root")
	if root == nil then
		return nil, "MySolarSimulatorApp.Root"
	end
	local actionBar = root:FindFirstChild("ActionBar")
	if actionBar == nil then
		return nil, "Root.ActionBar"
	end
	local statusObject = actionBar:FindFirstChild("StatusMessage")
	if statusObject == nil or not statusObject:IsA("TextLabel") then
		return nil, "ActionBar.StatusMessage"
	end
	local content = root:FindFirstChild("Content")
	if content == nil then
		return nil, "Root.Content"
	end
	local visualisationScreen = content:FindFirstChild("VisualisationScreen")
	if visualisationScreen == nil then
		return nil, "Content.VisualisationScreen"
	end
	local viewport = visualisationScreen:FindFirstChild("FarmViewport")
	if viewport == nil or not viewport:IsA("ViewportFrame") then
		return nil, "VisualisationScreen.FarmViewport"
	end
	local infoObject = visualisationScreen:FindFirstChild("FarmInfo")
	if infoObject == nil or not infoObject:IsA("TextLabel") then
		return nil, "VisualisationScreen.FarmInfo"
	end
	return {
		statusLabel = statusObject,
		farmInfoLabel = infoObject,
		viewport = viewport,
	}, nil
end

local function inspectInitialFarmReadiness(nodes: UiNodes): (boolean, string?)
	local farmModel = nodes.viewport:FindFirstChild("SolarFarmVisual")
	if farmModel == nil or not farmModel:IsA("Model") then
		return false, "FarmViewport.SolarFarmVisual"
	end
	if string.find(nodes.farmInfoLabel.Text, "Logical panels:", 1, true) == nil then
		return false, "FarmInfo content"
	end
	return true, nil
end

local function waitForInitialFarmReadiness(): (UiNodes?, boolean, string?)
	print(string.format("[P3-WP1 ui-harness] readiness waiting timeout_seconds=%.1f", READINESS_TIMEOUT_SECONDS))
	local waitStart = os.clock()
	while true do
		local nodes, missingNode = findUiNodes()
		if nodes ~= nil then
			local ready, missingState = inspectInitialFarmReadiness(nodes)
			if ready then
				print(
					string.format(
						"[P3-WP1 ui-harness] readiness READY waited_seconds=%.6f info=%s",
						os.clock() - waitStart,
						nodes.farmInfoLabel.Text
					)
				)
				return nodes, true, nil
			end
			local waited = os.clock() - waitStart
			if waited >= READINESS_TIMEOUT_SECONDS then
				warn(
					string.format(
						"[P3-WP1 ui-harness] readiness TIMEOUT waited_seconds=%.6f missing=%s",
						waited,
						tostring(missingState)
					)
				)
				return nodes, false, missingState
			end
		else
			local waited = os.clock() - waitStart
			if waited >= READINESS_TIMEOUT_SECONDS then
				warn(
					string.format(
						"[P3-WP1 ui-harness] readiness TIMEOUT waited_seconds=%.6f missing=%s",
						waited,
						tostring(missingNode)
					)
				)
				return nil, false, missingNode
			end
		end
		task.wait(0.1)
	end
end

local memoryTrackingOk, memoryTrackingEnabled = pcall(function(): any
	return Stats.MemoryTrackingEnabled
end)
local memoryTrackingAvailable = memoryTrackingOk and memoryTrackingEnabled == true

local function formatMemoryNumber(ok: boolean, value: any): string
	if not ok or type(value) ~= "number" then
		return "NOT_MEASURED(error=" .. tostring(value) .. ")"
	end
	return string.format("%.3f", value)
end

local function printMemoryPoint(pointName: string): ()
	if not memoryTrackingAvailable then
		print(
			string.format(
				"[P3-WP1 ui-harness] memory point=%s NOT_MEASURED memory_tracking_enabled=%s",
				pointName,
				tostring(if memoryTrackingOk then memoryTrackingEnabled else "unavailable")
			)
		)
		return
	end
	local totalOk, total = pcall(function(): any
		return Stats:GetTotalMemoryUsageMb()
	end)
	local instancesOk, instances = pcall(function(): any
		return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Instances)
	end)
	local luaOk, luaHeap = pcall(function(): any
		return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.LuaHeap)
	end)
	local graphicsOk, graphicsParts = pcall(function(): any
		return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsParts)
	end)
	print(
		string.format(
			"[P3-WP1 ui-harness] memory point=%s total_mb=%s instances_tag_mb=%s lua_heap_tag_mb=%s graphics_parts_tag_mb=%s",
			pointName,
			formatMemoryNumber(totalOk, total),
			formatMemoryNumber(instancesOk, instances),
			formatMemoryNumber(luaOk, luaHeap),
			formatMemoryNumber(graphicsOk, graphicsParts)
		)
	)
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

local function countNamedModels(container: Instance, modelName: string): number
	local count = 0
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("Model") and child.Name == modelName then
			count += 1
		end
	end
	return count
end

local function parseNumberFromInfo(infoText: string, prefix: string, suffix: string): string
	local pattern = prefix .. "([%d]+)" .. suffix
	local value = string.match(infoText, pattern)
	return if value ~= nil then value else "NOT_MEASURED"
end

local function promptForTrial(
	configName: string,
	panelCount: number,
	trial: number,
	action: TrialAction
): ()
	local actionDescription = action.description
	if action.field == "panel_count" then
		actionDescription = string.format("%s to %d and click Apply", action.description, panelCount)
	end
	print(
		string.format(
			"[P3-WP1 ui-harness] READY prompt config=%s panel_count=%d trial=%d action=%s",
			configName,
			panelCount,
			trial,
			actionDescription
		)
	)
end

local function waitForUiRegeneration(
	nodes: UiNodes,
	configName: string,
	panelCount: number,
	trial: number
): (boolean, number?, string?, Model?)
	local statusLabel = nodes.statusLabel
	local startTime: number? = nil
	local endTime: number? = nil
	local endText: string? = nil
	local started = false
	local finished = false
	local waitStart = os.clock()
	local connection = statusLabel:GetPropertyChangedSignal("Text"):Connect(function(): ()
		local text = statusLabel.Text
		if not started and text == "Saving configuration..." then
			started = true
			startTime = os.clock()
		elseif started and not finished and text ~= "Saving configuration..." then
			finished = true
			endTime = os.clock()
			endText = text
		end
	end)

	while true do
		if not started then
			if os.clock() - waitStart >= UI_START_TIMEOUT_SECONDS then
				connection:Disconnect()
				return false, nil, "start_timeout", nil
			end
		elseif finished then
			break
		elseif os.clock() - (startTime or waitStart) >= UI_END_TIMEOUT_SECONDS then
			connection:Disconnect()
			return false, nil, "end_timeout", nil
		end
		task.wait(0.01)
	end

	connection:Disconnect()
	local elapsed = (endTime or os.clock()) - (startTime or waitStart)
	local text = endText or statusLabel.Text
	if string.find(text, "Configuration updated.", 1, true) == nil then
		return false, elapsed, "unexpected_status=" .. text, nil
	end
	if string.find(text, "logical panels: " .. tostring(panelCount), 1, true) == nil then
		return false, elapsed, "status_panel_count_mismatch=" .. text, nil
	end
	local farmInfoText = nodes.farmInfoLabel.Text
	if string.find(farmInfoText, "Logical panels: " .. tostring(panelCount), 1, true) == nil then
		return false, elapsed, "farm_info_panel_count_mismatch=" .. farmInfoText, nil
	end
	local farmModel = nodes.viewport:FindFirstChild("SolarFarmVisual")
	if farmModel == nil or not farmModel:IsA("Model") then
		return false, elapsed, "missing_SolarFarmVisual", nil
	end
	return true, elapsed, text, farmModel
end

local function runHarness(): boolean
	local allPassed = true
	local nodesOrNil, ready = waitForInitialFarmReadiness()
	if not ready or nodesOrNil == nil then
		warn("[P3-WP1 ui-harness] FAIL readiness not satisfied; UI measurement trials not started")
		return false
	end
	local nodes = nodesOrNil :: UiNodes
	printMemoryPoint("baseline_after_readiness")

	for _, test in ipairs(TEST_CONFIGURATIONS) do
		local times: { number } = {}
		local failures = 0
		for trial = 1, HARNESS_TRIALS do
			local action: TrialAction = TRIAL_ACTIONS[trial]
			local previousModel = nodes.viewport:FindFirstChild("SolarFarmVisual")
			promptForTrial(test.name, test.panelCount, trial, action)
			local ok, elapsed, detail, newModel = waitForUiRegeneration(nodes, test.name, test.panelCount, trial)
			if not ok or elapsed == nil or newModel == nil then
				failures += 1
				allPassed = false
				warn(
					string.format(
						"[P3-WP1 ui-harness] config=%s panel_count=%d trial=%d FAIL reason=%s",
						test.name,
						test.panelCount,
						trial,
						tostring(detail)
					)
				)
			else
				local descendants = #newModel:GetDescendants()
				local instanceCount = descendants + 1
				local modelCount = countNamedModels(nodes.viewport, "SolarFarmVisual")
				local previousDestroyed = previousModel == nil or previousModel ~= newModel
				if previousModel ~= nil and previousModel ~= newModel and previousModel.Parent ~= nil then
					previousDestroyed = false
				end
				local infoText = nodes.farmInfoLabel.Text
				local visualRepresentations = parseNumberFromInfo(infoText, "Visual representations: ", " · Roblox instances:")
				local farmInfoInstances = parseNumberFromInfo(infoText, "Roblox instances: ", "")
				if modelCount ~= 1 or not previousDestroyed then
					failures += 1
					allPassed = false
					warn(
						string.format(
							"[P3-WP1 ui-harness] config=%s panel_count=%d trial=%d FAIL cleanup model_count=%d previous_model_not_destroyed=%s",
							test.name,
							test.panelCount,
							trial,
							modelCount,
							tostring(not previousDestroyed)
						)
					)
				else
					table.insert(times, elapsed)
					print(
						string.format(
							"[P3-WP1 ui-harness] config=%s panel_count=%d trial=%d action_field=%s ui_regeneration_seconds=%.6f logical_panels=%s model_descendants=%d model_instance_count=%d farminfo_visual_representations=%s farminfo_instances=%s status=%s cleanup_model_count=%d previous_model_destroyed=true",
							test.name,
							test.panelCount,
							trial,
							action.field,
							elapsed,
							tostring(test.panelCount),
							descendants,
							instanceCount,
							tostring(visualRepresentations),
							tostring(farmInfoInstances),
							tostring(detail),
							modelCount
						)
					)
				end
			end
			printMemoryPoint(string.format("%s_trial_%d_after", test.name, trial))
			task.wait(0.2)
		end

		local medianTime = median(times)
		if medianTime ~= nil then
			print(
				string.format(
					"[P3-WP1 ui-harness] config=%s panel_count=%d valid_trials=%d failures=%d median_ui_regeneration_seconds=%.6f",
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
					"[P3-WP1 ui-harness] config=%s panel_count=%d valid_trials=0 failures=%d median_ui_regeneration_seconds=NOT_MEASURED",
					test.name,
					test.panelCount,
					failures
				)
			)
		end
	end

	task.wait(1)
	printMemoryPoint("final_after_settle_1s")
	print(string.format("[P3-WP1 ui-harness] complete all_passed=%s", tostring(allPassed)))
	return allPassed
end

local function main(): boolean
	print(string.format("[P3-WP1 ui-harness] start trials=%d configs=%d", HARNESS_TRIALS, #TEST_CONFIGURATIONS))
	return runHarness()
end

main()
