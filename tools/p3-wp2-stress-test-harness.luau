--!strict
-- P3-WP2 builder stress-test harness (client context, temporary non-synced LocalScript).
-- This file is outside the Rojo project mappings and is not production code.
-- Builder-only stress measurements: it does not call remotes, modify server/player config,
-- parent models anywhere, or modify production modules. Temporary models are destroyed.
-- UI regeneration/session recovery tests remain separate Owner Studio procedures.

local Players = game:GetService("Players")
local Stats = game:GetService("Stats")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local LayoutMath = require(Shared:WaitForChild("LayoutMath"))

local localPlayer = Players.LocalPlayer
if localPlayer == nil then
	error("P3-WP2 harness requires a client LocalScript with LocalPlayer")
end
local PlayerScripts = localPlayer:WaitForChild("PlayerScripts")
local Client = PlayerScripts:WaitForChild("Client")
local FarmBuilder = require(Client:WaitForChild("FarmBuilder"))

local READINESS_TIMEOUT_SECONDS = 30
local PROGRESSIVE_TESTS = {
	{ id = "A0", path = "A", panelCount = 500000, landAreaHa = 400, mode = "valid" },
	{ id = "A1", path = "A", panelCount = 600000, landAreaHa = 400, mode = "valid" },
	{ id = "A2", path = "A", panelCount = 700000, landAreaHa = 400, mode = "valid" },
	{ id = "A3", path = "A", panelCount = 750000, landAreaHa = 400, mode = "valid" },
	{ id = "A4", path = "A", panelCount = 790000, landAreaHa = 400, mode = "valid" },
	{ id = "A5", path = "A", panelCount = 800000, landAreaHa = 400, mode = "expect_capacity_rejection" },
	{ id = "B1", path = "B", panelCount = 850000, landAreaHa = 500, mode = "valid_preflight" },
	{ id = "B2", path = "B", panelCount = 900000, landAreaHa = 500, mode = "valid_preflight" },
	{ id = "B3", path = "B", panelCount = 950000, landAreaHa = 500, mode = "valid_preflight" },
	{ id = "B4", path = "B", panelCount = 1000000, landAreaHa = 501, mode = "valid_preflight" },
}
local REPEATED_TESTS = {
	{ id = "R500", panelCount = 500000, landAreaHa = 400, trials = 10 },
	{ id = "R750", panelCount = 750000, landAreaHa = 400, trials = 5 },
	{ id = "R900", panelCount = 900000, landAreaHa = 500, trials = 5 },
	{ id = "R1000", panelCount = 1000000, landAreaHa = 501, trials = 3 },
}
local INVALID_TESTS = {
	{ name = "zero_panel_count", panelCount = 0, landAreaHa = 400 },
	{ name = "fractional_panel_count", panelCount = 100.5, landAreaHa = 400 },
	{ name = "over_capacity_800000", panelCount = 800000, landAreaHa = 400 },
	{ name = "custom_without_blocks", panelCount = 500000, landAreaHa = 400, farmLayout = "custom" },
	{ name = "non_finite_land_area", panelCount = 500000, landAreaHa = math.huge },
	{ name = "nan_panel_count", panelCount = math.huge - math.huge, landAreaHa = 400 },
}

local function makeConfig(panelCount: number, landAreaHa: number?, farmLayout: string?): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	config.panel_count = panelCount
	if landAreaHa ~= nil then
		config.land_area_ha = landAreaHa
	end
	if farmLayout ~= nil then
		config.farm_layout = farmLayout
	end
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
	print(string.format("[P3-WP2 harness] readiness waiting timeout_seconds=%.1f", READINESS_TIMEOUT_SECONDS))
	local waitStart = os.clock()
	while true do
		if findInitialFarmModel() ~= nil then
			print(string.format("[P3-WP2 harness] readiness READY waited_seconds=%.6f", os.clock() - waitStart))
			return true
		end
		local waited = os.clock() - waitStart
		if waited >= READINESS_TIMEOUT_SECONDS then
			warn(string.format("[P3-WP2 harness] readiness TIMEOUT waited_seconds=%.6f", waited))
			return false
		end
		task.wait(0.1)
	end
end

local memoryTrackingOk, memoryTrackingEnabled = pcall(function(): any
	return Stats.MemoryTrackingEnabled
end)
local memoryTrackingAvailable = memoryTrackingOk and memoryTrackingEnabled == true

local function formatMemory(ok: boolean, value: any): string
	if not ok or type(value) ~= "number" then
		return "NOT_MEASURED(error=" .. tostring(value) .. ")"
	end
	return string.format("%.3f", value)
end

local function printMemoryPoint(pointName: string): ()
	if not memoryTrackingAvailable then
		print(
			string.format(
				"[P3-WP2 harness] memory point=%s NOT_MEASURED memory_tracking_enabled=%s",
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
			"[P3-WP2 harness] memory point=%s total_mb=%s instances_tag_mb=%s lua_heap_tag_mb=%s graphics_parts_tag_mb=%s",
			pointName,
			formatMemory(totalOk, total),
			formatMemory(instancesOk, instances),
			formatMemory(luaOk, luaHeap),
			formatMemory(graphicsOk, graphicsParts)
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

local function preflight(test: any): { [string]: any }
	local config = makeConfig(test.panelCount, test.landAreaHa)
	local capacity = LayoutMath.computeGridCapacity(config.land_area_ha, config.array_spacing_m)
	local margin: number? = nil
	if capacity.isValid == true and capacity.gridCapacity ~= nil then
		margin = capacity.gridCapacity - test.panelCount
	end
	return {
		capacity = capacity,
		margin = margin,
		valid = capacity.isValid == true and capacity.gridCapacity ~= nil and test.panelCount <= capacity.gridCapacity,
	}
end

local function runBuilderTrial(testId: string, test: any, trial: number?, totalTrials: number?): (boolean, number?)
	local trialText = if trial ~= nil then tostring(trial) else "1"
	local totalText = if totalTrials ~= nil then tostring(totalTrials) else "1"
	local config = makeConfig(test.panelCount, test.landAreaHa, test.farmLayout)
	local startTime = os.clock()
	local ok, result = pcall(FarmBuilder.build, config)
	local elapsed = os.clock() - startTime

	if not ok then
		warn(
			string.format(
				"[P3-WP2 harness] test=%s panel_count=%d trial=%s/%s FAIL build_error=%s",
				testId,
				test.panelCount,
				trialText,
				totalText,
				tostring(result)
			)
		)
		return false, elapsed
	end
	if type(result) ~= "table" or result.isValid ~= true or result.model == nil or result.metadata == nil then
		local firstError = "none"
		if type(result) == "table" and type(result.errors) == "table" and result.errors[1] ~= nil then
			firstError = tostring(result.errors[1].code) .. ":" .. tostring(result.errors[1].message)
		end
		warn(
			string.format(
				"[P3-WP2 harness] test=%s panel_count=%d trial=%s/%s FAIL generation_rejected first_error=%s",
				testId,
				test.panelCount,
				trialText,
				totalText,
				firstError
			)
		)
		return false, elapsed
	end

	local model = result.model :: Model
	local metadata = result.metadata
	local reportOk, reportDetail = pcall(function(): boolean
		local descendants = #model:GetDescendants()
		local instanceCount = descendants + 1
		local landBoundaryOk = model:FindFirstChild("LandBoundary") ~= nil
		local logicalOk = metadata.logicalPanelCount == test.panelCount
		local instanceOk = metadata.instanceCount == instanceCount
		local descendantsOk = descendants == metadata.visualRepresentationCount + 1
		local modelOk = metadata.visualRepresentationCount > 0 and landBoundaryOk and logicalOk and instanceOk and descendantsOk
		local resultText = string.format(
			"[P3-WP2 harness] test=%s panel_count=%d trial=%s/%s build_seconds=%.6f logical_panels=%s visual_representations=%s model_descendants=%d instance_count=%d metadata_instance_count=%s grid_capacity=%s cols_max=%s rows_max=%s land_boundary=%s logical_match=%s descendants_match=%s",
			testId,
			test.panelCount,
			trialText,
			totalText,
			elapsed,
			tostring(metadata.logicalPanelCount),
			tostring(metadata.visualRepresentationCount),
			descendants,
			instanceCount,
			tostring(metadata.instanceCount),
			tostring(metadata.gridCapacity),
			tostring(metadata.colsMax),
			tostring(metadata.rowsMax),
			tostring(landBoundaryOk),
			tostring(logicalOk),
			tostring(descendantsOk)
		)
		if modelOk then
			print(resultText)
		else
			warn(resultText .. " FAIL integrity_check")
		end
		return modelOk
	end)
	local destroyOk, destroyError = pcall(function(): ()
		model:Destroy()
	end)
	if not destroyOk then
		warn(
			string.format(
				"[P3-WP2 harness] test=%s panel_count=%d trial=%s/%s FAIL cleanup_error=%s",
				testId,
				test.panelCount,
				trialText,
				totalText,
				tostring(destroyError)
			)
		)
	end
	if not reportOk then
		warn(
			string.format(
				"[P3-WP2 harness] test=%s panel_count=%d trial=%s/%s FAIL report_error=%s",
				testId,
				test.panelCount,
				trialText,
				totalText,
				tostring(reportDetail)
			)
		)
		return false, elapsed
	end
	return destroyOk, elapsed
end

local function runExpectedRejection(test: any): boolean
	local config = makeConfig(test.panelCount, test.landAreaHa, test.farmLayout)
	local ok, result = pcall(FarmBuilder.build, config)
	local rejected = ok and type(result) == "table" and result.isValid == false and result.model == nil and result.metadata == nil and type(result.errors) == "table" and #result.errors > 0
	local firstError = "none"
	if ok and type(result) == "table" and type(result.errors) == "table" and result.errors[1] ~= nil then
		firstError = tostring(result.errors[1].code) .. ":" .. tostring(result.errors[1].message)
	end
	if ok and type(result) == "table" and result.model ~= nil then
		local unexpectedModel = result.model
		if typeof(unexpectedModel) == "Instance" then
			pcall(function(): ()
				unexpectedModel:Destroy()
			end)
		end
	end
	local testName = test.name or test.id or "capacity_rejection"
	if rejected then
		print(
			string.format(
				"[P3-WP2 harness] ST-03 test=%s expected_rejection=PASS errors_count=%d first_error=%s",
				testName,
				#result.errors,
				firstError
			)
		)
	else
		warn(
			string.format(
				"[P3-WP2 harness] ST-03 test=%s expected_rejection=FAIL first_error=%s",
				testName,
				firstError
			)
		)
	end
	return rejected
end

local function runProgressive(): (number, number)
	local failures = 0
	local skipped = 0
	for _, test in ipairs(PROGRESSIVE_TESTS) do
		local check = preflight(test)
		local capacity = check.capacity
		print(
			string.format(
				"[P3-WP2 harness] ST-01 preflight id=%s panel_count=%d land_area_ha=%s grid_capacity=%s capacity_margin=%s cols_max=%s rows_max=%s capacity_valid=%s",
				test.id,
				test.panelCount,
				tostring(test.landAreaHa),
				tostring(capacity.gridCapacity),
				tostring(check.margin),
				tostring(capacity.colsMax),
				tostring(capacity.rowsMax),
				tostring(capacity.isValid)
			)
		)
		if test.mode == "expect_capacity_rejection" then
			if not runExpectedRejection(test) then
				failures += 1
			end
		elseif not check.valid then
			skipped += 1
			print(
				string.format(
					"[P3-WP2 harness] ST-01 SKIP id=%s panel_count=%d reason=panel_count_exceeds_grid_capacity capacity=%s",
					test.id,
					test.panelCount,
					tostring(capacity.gridCapacity)
				)
			)
		else
			local ok = runBuilderTrial(test.id, test)
			if not ok then
				failures += 1
			end
		end
		printMemoryPoint("ST-01_" .. test.id .. "_after")
		task.wait()
	end
	return failures, skipped
end

local function runRepeated(): (number, number)
	local failures = 0
	local skipped = 0
	for _, test in ipairs(REPEATED_TESTS) do
		local check = preflight(test)
		local capacity = check.capacity
		if not check.valid then
			skipped += 1
			print(
				string.format(
					"[P3-WP2 harness] ST-02 SKIP id=%s panel_count=%d trials=%d reason=panel_count_exceeds_grid_capacity capacity=%s",
					test.id,
					test.panelCount,
					test.trials,
					tostring(capacity.gridCapacity)
				)
			)
		else
			local times: { number } = {}
			local testFailures = 0
			for trial = 1, test.trials do
				local ok, elapsed = runBuilderTrial(test.id, test, trial, test.trials)
				if ok and elapsed ~= nil then
					table.insert(times, elapsed)
				else
					testFailures += 1
					failures += 1
				end
				task.wait()
			end
			local medianTime = median(times)
			print(
				string.format(
					"[P3-WP2 harness] ST-02 summary id=%s panel_count=%d trials=%d valid=%d failures=%d median_build_seconds=%s",
					test.id,
					test.panelCount,
					test.trials,
					#times,
					testFailures,
					if medianTime ~= nil then string.format("%.6f", medianTime) else "NOT_MEASURED"
				)
			)
		end
		printMemoryPoint("ST-02_" .. test.id .. "_after")
		task.wait()
	end
	return failures, skipped
end

local function runInvalidConfigurations(): number
	local failures = 0
	for _, test in ipairs(INVALID_TESTS) do
		if not runExpectedRejection(test) then
			failures += 1
		end
		task.wait()
	end
	return failures
end

local function main(): boolean
	print("[P3-WP2 harness] start builder-only stress preparation run")
	if not waitForInitialFarmReadiness() then
		warn("[P3-WP2 harness] FAIL readiness not satisfied; stress trials not started")
		return false
	end
	printMemoryPoint("baseline_after_readiness")

	local progressiveFailures, progressiveSkipped = runProgressive()
	local repeatedFailures, repeatedSkipped = runRepeated()
	local invalidFailures = runInvalidConfigurations()
	local totalFailures = progressiveFailures + repeatedFailures + invalidFailures

	task.wait(1)
	printMemoryPoint("final_after_settle_1s")
	local allPassed = totalFailures == 0 and progressiveSkipped == 0 and repeatedSkipped == 0
	print(
		string.format(
			"[P3-WP2 harness] complete total_failures=%d progressive_skipped=%d repeated_skipped=%d all_passed=%s",
			totalFailures,
			progressiveSkipped,
			repeatedSkipped,
			tostring(allPassed)
		)
	)
	return allPassed
end

main()
