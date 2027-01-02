--!strict
-- P3-WP2 consolidated temporary stress-test harness (client LocalScript context).
-- Outside Rojo mappings / not production code. No remotes, server/player config edits or model parenting.
-- Classification: this script performs STUDIO_RUNTIME_TEST checks when executed by Owner in Roblox Studio.
-- Static checks alone are STATIC_CHECK_ONLY; not executing this script is NOT_RUN.
--
-- ST-01: progressive generation A0-A5, B1-B4 (A5 expected capacity rejection).
-- ST-02: repeated builder builds R500/R750/R900/R1000.
-- ST-03: invalid-configuration rejection cases (existing documented set only).
-- ST-04 failure recovery and ST-05 session stability remain separate Owner UI/session procedures.

local Players = game:GetService("Players")
local Stats = game:GetService("Stats")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local LayoutMath = require(Shared:WaitForChild("LayoutMath"))

local localPlayer = Players.LocalPlayer
if localPlayer == nil then
	error("P3-WP2 consolidated harness requires a client LocalScript with LocalPlayer")
end
local PlayerScripts = localPlayer:WaitForChild("PlayerScripts")
local Client = PlayerScripts:WaitForChild("Client")
local FarmBuilder = require(Client:WaitForChild("FarmBuilder"))

local READINESS_TIMEOUT_SECONDS = 30
local EXECUTION_CLASS = "STUDIO_RUNTIME_TEST"

local PROGRESSIVE_TESTS = {
	{ id = "A0", stage = "ST-01", panelCount = 500000, landAreaHa = 400, mode = "valid" },
	{ id = "A1", stage = "ST-01", panelCount = 600000, landAreaHa = 400, mode = "valid" },
	{ id = "A2", stage = "ST-01", panelCount = 700000, landAreaHa = 400, mode = "valid" },
	{ id = "A3", stage = "ST-01", panelCount = 750000, landAreaHa = 400, mode = "valid" },
	{ id = "A4", stage = "ST-01", panelCount = 790000, landAreaHa = 400, mode = "valid" },
	{ id = "A5", stage = "ST-01", panelCount = 800000, landAreaHa = 400, mode = "expect_capacity_rejection" },
	{ id = "B1", stage = "ST-01", panelCount = 850000, landAreaHa = 500, mode = "valid" },
	{ id = "B2", stage = "ST-01", panelCount = 900000, landAreaHa = 500, mode = "valid" },
	{ id = "B3", stage = "ST-01", panelCount = 950000, landAreaHa = 500, mode = "valid" },
	{ id = "B4", stage = "ST-01", panelCount = 1000000, landAreaHa = 501, mode = "valid" },
}
local REPEATED_TESTS = {
	{ id = "R500", stage = "ST-02", panelCount = 500000, landAreaHa = 400, trials = 10 },
	{ id = "R750", stage = "ST-02", panelCount = 750000, landAreaHa = 400, trials = 5 },
	{ id = "R900", stage = "ST-02", panelCount = 900000, landAreaHa = 500, trials = 5 },
	{ id = "R1000", stage = "ST-02", panelCount = 1000000, landAreaHa = 501, trials = 3 },
}
local INVALID_TESTS = {
	{ id = "zero_panel_count", stage = "ST-03", panelCount = 0, landAreaHa = 400 },
	{ id = "fractional_panel_count", stage = "ST-03", panelCount = 100.5, landAreaHa = 400 },
	{ id = "over_capacity_800000", stage = "ST-03", panelCount = 800000, landAreaHa = 400 },
	{ id = "custom_without_blocks", stage = "ST-03", panelCount = 500000, landAreaHa = 400, farmLayout = "custom" },
	{ id = "non_finite_land_area", stage = "ST-03", panelCount = 500000, landAreaHa = math.huge },
	{ id = "nan_panel_count", stage = "ST-03", panelCount = math.huge - math.huge, landAreaHa = 400 },
}
-- Groups: ST-01 stages (10) + ST-02 configuration groups (4) + ST-03 cases (6) = 20.
-- Execution cases: ST-01 stages (10) + ST-02 actual trials (10+5+5+3=23) + ST-03 cases (6) = 39.
local PLANNED_GROUP_COUNT = #PROGRESSIVE_TESTS + #REPEATED_TESTS + #INVALID_TESTS
local PLANNED_TRIAL_CASE_COUNT = 0
for _, repeatedTest in ipairs(REPEATED_TESTS) do
	PLANNED_TRIAL_CASE_COUNT += repeatedTest.trials
end
local PLANNED_CASE_COUNT = #PROGRESSIVE_TESTS + PLANNED_TRIAL_CASE_COUNT + #INVALID_TESTS

local groupStats = {
	passed = 0,
	failed = 0,
	skipped = 0,
}

local stats = {
	passed = 0,
	failed = 0,
	skipped = 0,
	cleanupFailures = 0,
}

local function recordGroupStatus(status: string): ()
	if status == "PASS" then
		groupStats.passed += 1
	elseif status == "FAIL" then
		groupStats.failed += 1
	elseif status == "SKIPPED" then
		groupStats.skipped += 1
	end
end

local function recordStatus(status: string): ()
	if status == "PASS" then
		stats.passed += 1
	elseif status == "FAIL" then
		stats.failed += 1
	elseif status == "SKIPPED" then
		stats.skipped += 1
	end
end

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
	print(string.format("[P3-WP2 consolidated] readiness waiting timeout_seconds=%.1f", READINESS_TIMEOUT_SECONDS))
	local waitStart = os.clock()
	while true do
		if findInitialFarmModel() ~= nil then
			print(string.format("[P3-WP2 consolidated] readiness READY waited_seconds=%.6f", os.clock() - waitStart))
			return true
		end
		local waited = os.clock() - waitStart
		if waited >= READINESS_TIMEOUT_SECONDS then
			warn(string.format("[P3-WP2 consolidated] readiness TIMEOUT waited_seconds=%.6f", waited))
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
				"[P3-WP2 consolidated] memory point=%s NOT_MEASURED memory_tracking_enabled=%s",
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
			"[P3-WP2 consolidated] memory point=%s total_mb=%s instances_tag_mb=%s lua_heap_tag_mb=%s graphics_parts_tag_mb=%s",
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
	local ok, capacityResult = pcall(LayoutMath.computeGridCapacity, config.land_area_ha, config.array_spacing_m)
	if not ok or type(capacityResult) ~= "table" then
		return {
			ok = false,
			capacity = nil,
			margin = nil,
			preflightPassed = false,
		}
	end
	local margin: number? = nil
	if capacityResult.isValid == true and capacityResult.gridCapacity ~= nil then
		margin = capacityResult.gridCapacity - test.panelCount
	end
	return {
		ok = true,
		capacity = capacityResult,
		margin = margin,
		preflightPassed = capacityResult.isValid == true
			and capacityResult.gridCapacity ~= nil
			and test.panelCount <= capacityResult.gridCapacity,
	}
end

local function printPreflight(test: any, check: { [string]: any }): ()
	local capacity = check.capacity
	if capacity == nil then
		print(
			string.format(
				"[P3-WP2 consolidated] test=%s stage=%s preflight=ERROR panel_count=%s land_area_ha=%s",
				test.id,
				test.stage,
				tostring(test.panelCount),
				tostring(test.landAreaHa)
			)
		)
		return
	end
	print(
		string.format(
			"[P3-WP2 consolidated] test=%s stage=%s preflight=%s panel_count=%s land_area_ha=%s grid_capacity=%s capacity_margin=%s cols_max=%s rows_max=%s capacity_valid=%s preflight_passed=%s",
			test.id,
			test.stage,
			if check.preflightPassed then "PASS" else "FAIL",
			tostring(test.panelCount),
			tostring(test.landAreaHa),
			tostring(capacity.gridCapacity),
			tostring(check.margin),
			tostring(capacity.colsMax),
			tostring(capacity.rowsMax),
			tostring(capacity.isValid),
			tostring(check.preflightPassed)
		)
	)
end

local function destroyReturnedModel(result: any): (boolean, any)
	if type(result) == "table" and result.model ~= nil and typeof(result.model) == "Instance" then
		local returnedModel = result.model
		return pcall(function(): ()
			returnedModel:Destroy()
		end)
	end
	return true, nil
end

local function runBuildTrial(testId: string, test: any, config: { [string]: any }, trial: number?, totalTrials: number?): (boolean, number?, boolean)
	local trialText = if trial ~= nil then tostring(trial) else "1"
	local totalText = if totalTrials ~= nil then tostring(totalTrials) else "1"
	local startTime = os.clock()
	local ok, result = pcall(FarmBuilder.build, config)
	local elapsed = os.clock() - startTime

	if not ok then
		warn(
			string.format(
				"[P3-WP2 consolidated] test=%s trial=%s/%s build_seconds=%.6f status=FAIL reason=build_error error=%s",
				testId,
				trialText,
				totalText,
				elapsed,
				tostring(result)
			)
		)
		return false, elapsed, false
	end

	if type(result) ~= "table" or result.isValid ~= true or result.model == nil or result.metadata == nil then
		local cleanupOk, cleanupError = destroyReturnedModel(result)
		if not cleanupOk then
			stats.cleanupFailures += 1
		end
		local firstError = "none"
		if type(result) == "table" and type(result.errors) == "table" and result.errors[1] ~= nil then
			firstError = tostring(result.errors[1].code) .. ":" .. tostring(result.errors[1].message)
		end
		warn(
			string.format(
				"[P3-WP2 consolidated] test=%s trial=%s/%s build_seconds=%.6f status=FAIL reason=generation_rejected first_error=%s cleanup=%s",
				testId,
				trialText,
				totalText,
				elapsed,
				firstError,
				tostring(cleanupOk)
			)
		)
		if not cleanupOk then
			warn(string.format("[P3-WP2 consolidated] test=%s cleanup_error=%s", testId, tostring(cleanupError)))
		end
		return false, elapsed, cleanupOk
	end

	local model = result.model :: Model
	local metadata = result.metadata
	local reportOk, integrityOk = pcall(function(): boolean
		local descendants = #model:GetDescendants()
		local instanceCount = descendants + 1
		local landBoundaryOk = model:FindFirstChild("LandBoundary") ~= nil
		local modulePartCount = 0
		for _, descendant in ipairs(model:GetDescendants()) do
			if descendant:IsA("Part") and string.match(descendant.Name, "_Module_%d+$") ~= nil then
				modulePartCount += 1
			end
		end
		local logicalOk = metadata.logicalPanelCount == test.panelCount
		local instanceOk = metadata.instanceCount == instanceCount
		local descendantsOk = descendants == metadata.visualRepresentationCount + 1
		local modulesOk = modulePartCount == metadata.visualRepresentationCount and modulePartCount > 0
		local unparentedOk = model.Parent == nil
		local integrityPassed = landBoundaryOk and logicalOk and instanceOk and descendantsOk and modulesOk and unparentedOk
		local line = string.format(
			"[P3-WP2 consolidated] test=%s trial=%s/%s build_seconds=%.6f logical_panels=%s visual_representations=%s model_descendants=%d module_parts=%d instance_count=%d metadata_instance_count=%s grid_capacity=%s cols_max=%s rows_max=%s land_boundary=%s logical_match=%s descendants_match=%s modules_match=%s unparented=%s integrity=%s",
			testId,
			trialText,
			totalText,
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
			tostring(integrityPassed)
		)
		if integrityPassed then
			print(line)
		else
			warn(line .. " status=FAIL reason=integrity_failure")
		end
		return integrityPassed
	end)

	local destroyOk, destroyError = pcall(function(): ()
		model:Destroy()
	end)
	if not destroyOk then
		stats.cleanupFailures += 1
		warn(string.format("[P3-WP2 consolidated] test=%s cleanup_error=%s", testId, tostring(destroyError)))
	end
	print(string.format("[P3-WP2 consolidated] test=%s trial=%s/%s cleanup=%s", testId, trialText, totalText, tostring(destroyOk)))
	if not reportOk then
		warn(string.format("[P3-WP2 consolidated] test=%s report_error=%s", testId, tostring(integrityOk)))
		return false, elapsed, destroyOk
	end
	local passed = integrityOk == true and destroyOk
	return passed, elapsed, destroyOk
end

local function runProgressive(): ()
	print("[P3-WP2 consolidated] ST-01 start")
	for _, test in ipairs(PROGRESSIVE_TESTS) do
		local check = preflight(test)
		printPreflight(test, check)
		if test.mode == "expect_capacity_rejection" then
			local capacity = check.capacity
			local capacityExceeded = capacity ~= nil
				and capacity.isValid == true
				and capacity.gridCapacity ~= nil
				and test.panelCount > capacity.gridCapacity
			if capacityExceeded then
				print(
					string.format(
						"[P3-WP2 consolidated] test=%s stage=%s expected_rejection=PASS reason=panel_count_exceeds_grid_capacity panel_count=%d land_area_ha=%d grid_capacity=%s capacity_margin=%s build_seconds=NOT_APPLICABLE build_started=false cleanup_required=false status=PASS",
						test.id,
						test.stage,
						test.panelCount,
						test.landAreaHa,
						tostring(capacity.gridCapacity),
						tostring(check.margin)
					)
				)
				recordStatus("PASS")
				recordGroupStatus("PASS")
			else
				warn(
					string.format(
						"[P3-WP2 consolidated] test=%s stage=%s expected_rejection=FAIL reason=preflight_did_not_reject_capacity build_started=false status=FAIL",
						test.id,
						test.stage
					)
				)
				recordStatus("FAIL")
				recordGroupStatus("FAIL")
			end
		elseif not check.preflightPassed then
			print(
				string.format(
					"[P3-WP2 consolidated] test=%s stage=%s status=SKIPPED reason=preflight_failed build_started=false",
					test.id,
					test.stage
				)
			)
			recordStatus("SKIPPED")
			recordGroupStatus("SKIPPED")
		else
			local config = makeConfig(test.panelCount, test.landAreaHa, nil)
			local ok, elapsed, cleanupOk = runBuildTrial(test.id, test, config)
			local passed = ok == true and cleanupOk == true
			print(
				string.format(
					"[P3-WP2 consolidated] case_result test=%s stage=%s trial=1/1 build_seconds=%.6f cleanup=%s status=%s",
					test.id,
					test.stage,
					elapsed or 0,
					tostring(cleanupOk),
					if passed then "PASS" else "FAIL"
				)
			)
			recordStatus(if passed then "PASS" else "FAIL")
			recordGroupStatus(if passed then "PASS" else "FAIL")
		end
		printMemoryPoint("ST-01_" .. test.id .. "_after")
		task.wait()
	end
end

local function runRepeated(): ()
	print("[P3-WP2 consolidated] ST-02 start")
	for _, test in ipairs(REPEATED_TESTS) do
		local check = preflight(test)
		printPreflight(test, check)
		if not check.preflightPassed then
			for trial = 1, test.trials do
				print(
					string.format(
						"[P3-WP2 consolidated] test=%s stage=%s trial=%d/%d status=SKIPPED reason=preflight_failed build_started=false",
						test.id,
						test.stage,
						trial,
						test.trials
					)
				)
				recordStatus("SKIPPED")
			end
			recordGroupStatus("SKIPPED")
		else
			local config = makeConfig(test.panelCount, test.landAreaHa, nil)
			local times: { number } = {}
			local trialFailures = 0
			for trial = 1, test.trials do
				local ok, elapsed, cleanupOk = runBuildTrial(test.id, test, config, trial, test.trials)
				local trialPassed = ok == true and cleanupOk == true and elapsed ~= nil
				print(
					string.format(
						"[P3-WP2 consolidated] case_result test=%s stage=%s trial=%d/%d build_seconds=%s cleanup=%s status=%s",
						test.id,
						test.stage,
						trial,
						test.trials,
						if elapsed ~= nil then string.format("%.6f", elapsed) else "NOT_MEASURED",
						tostring(cleanupOk),
						if trialPassed then "PASS" else "FAIL"
					)
				)
				recordStatus(if trialPassed then "PASS" else "FAIL")
				if trialPassed then
					table.insert(times, elapsed :: number)
				else
					trialFailures += 1
				end
				task.wait()
			end
			local medianTime = median(times)
			local passed = trialFailures == 0 and #times == test.trials
			print(
				string.format(
					"[P3-WP2 consolidated] summary test=%s stage=%s panel_count=%d land_area_ha=%d trials=%d valid_trials=%d failed_trials=%d median_build_seconds=%s group_status=%s",
					test.id,
					test.stage,
					test.panelCount,
					test.landAreaHa,
					test.trials,
					#times,
					trialFailures,
					if medianTime ~= nil then string.format("%.6f", medianTime) else "NOT_MEASURED",
					if passed then "PASS" else "FAIL"
				)
			)
			recordGroupStatus(if passed then "PASS" else "FAIL")
		end
		printMemoryPoint("ST-02_" .. test.id .. "_after")
		task.wait()
	end
end

local function runInvalidConfigurations(): ()
	print("[P3-WP2 consolidated] ST-03 start")
	for _, test in ipairs(INVALID_TESTS) do
		local check = preflight(test)
		printPreflight(test, check)
		local config = makeConfig(test.panelCount, test.landAreaHa, test.farmLayout)
		local startTime = os.clock()
		local ok, result = pcall(FarmBuilder.build, config, nil)
		local elapsed = os.clock() - startTime
		local cleanupOk = true
		if ok and type(result) == "table" and result.model ~= nil and typeof(result.model) == "Instance" then
			local returnedModel = result.model
			cleanupOk = pcall(function(): ()
				returnedModel:Destroy()
			end)
			if not cleanupOk then
				stats.cleanupFailures += 1
			end
		end
		local rejected = ok
			and type(result) == "table"
			and result.isValid == false
			and result.model == nil
			and result.metadata == nil
			and type(result.errors) == "table"
			and #result.errors > 0
		local firstError = if ok then "none" else tostring(result)
		if ok and type(result) == "table" and type(result.errors) == "table" and result.errors[1] ~= nil then
			firstError = tostring(result.errors[1].code) .. ":" .. tostring(result.errors[1].message)
		end
		local passed = rejected == true and cleanupOk == true
		if passed then
			print(
				string.format(
					"[P3-WP2 consolidated] test=%s stage=%s panel_count=%s land_area_ha=%s build_seconds=%.6f expected_rejection=PASS errors_count=%d first_error=%s cleanup=%s status=PASS",
					test.id,
					test.stage,
					tostring(test.panelCount),
					tostring(test.landAreaHa),
					elapsed,
					#result.errors,
					firstError,
					tostring(cleanupOk)
				)
			)
		else
			warn(
				string.format(
					"[P3-WP2 consolidated] test=%s stage=%s panel_count=%s land_area_ha=%s build_seconds=%.6f expected_rejection=FAIL errors_count=%s first_error=%s cleanup=%s status=FAIL",
					test.id,
					test.stage,
					tostring(test.panelCount),
					tostring(test.landAreaHa),
					elapsed,
					tostring(if ok and type(result) == "table" and type(result.errors) == "table" then #result.errors else "n/a"),
					firstError,
					tostring(cleanupOk)
				)
			)
		end
		recordStatus(if passed then "PASS" else "FAIL")
		recordGroupStatus(if passed then "PASS" else "FAIL")
		printMemoryPoint("ST-03_" .. test.id .. "_after")
		task.wait()
	end
end

local function printAllSkipped(reason: string): ()
	for _, test in ipairs(PROGRESSIVE_TESTS) do
		print(string.format("[P3-WP2 consolidated] test=%s stage=%s trial=1/1 status=SKIPPED reason=%s", test.id, test.stage, reason))
		recordStatus("SKIPPED")
		recordGroupStatus("SKIPPED")
	end
	for _, test in ipairs(REPEATED_TESTS) do
		for trial = 1, test.trials do
			print(
				string.format(
					"[P3-WP2 consolidated] test=%s stage=%s trial=%d/%d status=SKIPPED reason=%s",
					test.id,
					test.stage,
					trial,
					test.trials,
					reason
				)
			)
			recordStatus("SKIPPED")
		end
		recordGroupStatus("SKIPPED")
	end
	for _, test in ipairs(INVALID_TESTS) do
		print(string.format("[P3-WP2 consolidated] test=%s stage=%s trial=1/1 status=SKIPPED reason=%s", test.id, test.stage, reason))
		recordStatus("SKIPPED")
		recordGroupStatus("SKIPPED")
	end
end

local function main(): boolean
	print(
		string.format(
			"[P3-WP2 consolidated] start execution_class=%s planned_groups=%d planned_cases=%d expected_trial_cases=%d",
			EXECUTION_CLASS,
			PLANNED_GROUP_COUNT,
			PLANNED_CASE_COUNT,
			PLANNED_TRIAL_CASE_COUNT
		)
	)
	if not waitForInitialFarmReadiness() then
		warn("[P3-WP2 consolidated] readiness FAILED; all cases skipped")
		printAllSkipped("readiness_failed")
	else
		printMemoryPoint("baseline_after_readiness")
		runProgressive()
		runRepeated()
		runInvalidConfigurations()
		task.wait(1)
		printMemoryPoint("final_after_settle_1s")
	end

	local totalGroups = groupStats.passed + groupStats.failed + groupStats.skipped
	local total = stats.passed + stats.failed + stats.skipped
	local overallPassed = totalGroups == PLANNED_GROUP_COUNT
		and total == PLANNED_CASE_COUNT
		and stats.failed == 0
		and stats.skipped == 0
		and stats.cleanupFailures == 0
		and groupStats.failed == 0
		and groupStats.skipped == 0
	print(
		string.format(
			"[P3-WP2 consolidated] aggregate execution_class=%s planned_groups=%d planned_cases=%d groups_total=%d groups_passed=%d groups_failed=%d groups_skipped=%d total=%d passed=%d failed=%d skipped=%d cleanup_failures=%d overall=%s",
			EXECUTION_CLASS,
			PLANNED_GROUP_COUNT,
			PLANNED_CASE_COUNT,
			totalGroups,
			groupStats.passed,
			groupStats.failed,
			groupStats.skipped,
			total,
			stats.passed,
			stats.failed,
			stats.skipped,
			stats.cleanupFailures,
			if overallPassed then "PASS" else "FAIL"
		)
	)
	print(
		string.format(
			"[P3-WP2 consolidated] complete overall=%s execution_class=%s planned_cases=%d passed=%d failed=%d skipped=%d",
			if overallPassed then "PASS" else "FAIL",
			EXECUTION_CLASS,
			PLANNED_CASE_COUNT,
			stats.passed,
			stats.failed,
			stats.skipped
		)
	)
	return overallPassed
end

main()
