--!strict
-- Call require(...).run() manually in Roblox Studio/Luau context; this module does not auto-run.

local PhysicalConfig = require(script.Parent:WaitForChild("PhysicalConfig"))
local LayoutMath = require(script.Parent:WaitForChild("LayoutMath"))

local LayoutMathSelfCheck = {}

local function copyDefaults(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

local function makeConfig(overrides: { [string]: any }?): { [string]: any }
	local config = copyDefaults()
	if overrides ~= nil then
		for fieldId, value in pairs(overrides) do
			config[fieldId] = value
		end
	end
	return config
end

local function hasErrorCode(errors: { any }, code: string): boolean
	for _, err in ipairs(errors) do
		if type(err) == "table" and err.code == code then
			return true
		end
	end
	return false
end

local function assertCapacity(
	landAreaHa: any,
	arraySpacingM: any,
	expectedCols: number,
	expectedRows: number,
	expectedGrid: number,
	label: string
): ()
	local result = LayoutMath.computeGridCapacity(landAreaHa, arraySpacingM)
	assert(result.isValid == true, label .. ": expected valid grid capacity")
	assert(#result.errors == 0, label .. ": expected no grid errors")
	assert(result.colsMax == expectedCols, label .. ": colsMax mismatch")
	assert(result.rowsMax == expectedRows, label .. ": rowsMax mismatch")
	assert(result.gridCapacity == expectedGrid, label .. ": gridCapacity mismatch")
end

function LayoutMathSelfCheck.run(): boolean
	-- Exact rational/integer boundary cases.
	local capacityCases = {
		{ land = 0.045, spacing = 5.0, cols = 30, rows = 3, grid = 90, label = "exact boundary 0.045 ha" },
		{ land = 0.044999, spacing = 5.0, cols = 29, rows = 2, grid = 58, label = "just below boundary" },
		{ land = 0.045001, spacing = 5.0, cols = 30, rows = 3, grid = 90, label = "just above boundary" },
		{ land = 400, spacing = 5.0, cols = 2828, rows = 282, grid = 797496, label = "default land/spacing" },
		{ land = 400, spacing = 1.0, cols = 2828, rows = 1414, grid = 3998792, label = "minimum spacing" },
		{ land = 400, spacing = 20.0, cols = 2828, rows = 70, grid = 197960, label = "maximum spacing" },
		{ land = 400, spacing = 2.5, cols = 2828, rows = 565, grid = 1597820, label = "decimal spacing 2.5" },
		{ land = 0.001, spacing = 5.0, cols = 4, rows = 0, grid = 0, label = "zero row capacity" },
		{ land = 0.001, spacing = 1.0, cols = 4, rows = 2, grid = 8, label = "small valid capacity" },
		{ land = "0.04499999999999999", spacing = "5.0", cols = 29, rows = 2, grid = 58, label = "precision-sensitive decimal string" },
		{ land = "0.045", spacing = "5.0", cols = 30, rows = 3, grid = 90, label = "exact decimal strings" },
	}
	for _, case in ipairs(capacityCases) do
		assertCapacity(case.land, case.spacing, case.cols, case.rows, case.grid, case.label)
	end

	-- Numeric inputs and equivalent decimal strings must produce identical boundaries.
	local numericBoundary = LayoutMath.computeGridCapacity(0.045, 5.0)
	local stringBoundary = LayoutMath.computeGridCapacity("0.045", "5.0")
	assert(numericBoundary.isValid and stringBoundary.isValid)
	assert(numericBoundary.colsMax == 30 and numericBoundary.rowsMax == 3 and numericBoundary.gridCapacity == 90)
	assert(stringBoundary.colsMax == 30 and stringBoundary.rowsMax == 3 and stringBoundary.gridCapacity == 90)
	local numericBelow = LayoutMath.computeGridCapacity(0.044999, 5.0)
	local stringBelow = LayoutMath.computeGridCapacity("0.044999", "5.0")
	assert(numericBelow.isValid and stringBelow.isValid)
	assert(numericBelow.colsMax == 29 and numericBelow.rowsMax == 2 and numericBelow.gridCapacity == 58)
	assert(stringBelow.colsMax == 29 and stringBelow.rowsMax == 2 and stringBelow.gridCapacity == 58)
	local numericAbove = LayoutMath.computeGridCapacity(0.045001, 5.0)
	local stringAbove = LayoutMath.computeGridCapacity("0.045001", "5.0")
	assert(numericAbove.isValid and stringAbove.isValid)
	assert(numericAbove.colsMax == 30 and numericAbove.rowsMax == 3 and numericAbove.gridCapacity == 90)
	assert(stringAbove.colsMax == 30 and stringAbove.rowsMax == 3 and stringAbove.gridCapacity == 90)
	local numericPrecisionBoundary = LayoutMath.computeGridCapacity(0.04499999999999999, 5.0)
	local stringPrecisionBoundary = LayoutMath.computeGridCapacity("0.04499999999999999", "5.0")
	assert(numericPrecisionBoundary.isValid and stringPrecisionBoundary.isValid)
	assert(numericPrecisionBoundary.colsMax == 29 and numericPrecisionBoundary.rowsMax == 2 and numericPrecisionBoundary.gridCapacity == 58)
	assert(stringPrecisionBoundary.colsMax == 29 and stringPrecisionBoundary.rowsMax == 2 and stringPrecisionBoundary.gridCapacity == 58)

	-- Grid capacity near and beyond exact integer representation limit.
	local nearLimit = LayoutMath.computeGridCapacity(900000000000, 1.0)
	assert(nearLimit.isValid == true, "capacity just below MAX_SAFE_INTEGER should be valid")
	assert(nearLimit.colsMax == 134164078 and nearLimit.rowsMax == 67082039)
	assert(nearLimit.gridCapacity == 8999999912795042)
	local beyondLimit = LayoutMath.computeGridCapacity(1000000000000, 1.0)
	assert(beyondLimit.isValid == false, "capacity beyond MAX_SAFE_INTEGER must reject")
	assert(hasErrorCode(beyondLimit.errors, LayoutMath.ErrorCodes.CapacityOverflow))

	-- Dimensions above 2^52 but below MAX_SAFE_INTEGER must still be found exactly.
	local above2Pow52Land = "1014120480183260862581319200"
	local above2Pow52Spacing = "2000000000000000"
	local above2Pow52 = LayoutMath.computeGridCapacity(above2Pow52Land, above2Pow52Spacing)
	assert(above2Pow52.isValid == true, "safe dimension above 2^52 should be accepted")
	assert(above2Pow52.colsMax == 4503599627372000)
	assert(above2Pow52.colsMax > 4503599627370496)
	assert(above2Pow52.rowsMax == 1)
	assert(above2Pow52.gridCapacity == 4503599627372000)
	local aboveMaxSafeDimension = LayoutMath.computeGridCapacity("4056481920730341290548854050", above2Pow52Spacing)
	assert(aboveMaxSafeDimension.isValid == false, "dimension beyond MAX_SAFE_INTEGER must reject")
	assert(hasErrorCode(aboveMaxSafeDimension.errors, LayoutMath.ErrorCodes.CapacityOverflow))

	-- Exact maximum dimension equal to MAX_SAFE_INTEGER must be accepted.
	local maxSafeDimensionLand = "4056481920730333184069524783.10405"
	local maxSafeDimensionSpacing = "3000000000000000"
	local exactMaxSafeDimension = LayoutMath.computeGridCapacity(maxSafeDimensionLand, maxSafeDimensionSpacing)
	assert(exactMaxSafeDimension.isValid == true, "exact MAX_SAFE_INTEGER dimension should be accepted")
	assert(exactMaxSafeDimension.colsMax == 9007199254740991)
	assert(exactMaxSafeDimension.rowsMax == 1)
	assert(exactMaxSafeDimension.gridCapacity == 9007199254740991)
	local beyondMaxSafeExact = LayoutMath.computeGridCapacity("4056481920730334084789450257.2032", maxSafeDimensionSpacing)
	assert(beyondMaxSafeExact.isValid == false, "dimension above MAX_SAFE_INTEGER must reject")
	assert(hasErrorCode(beyondMaxSafeExact.errors, LayoutMath.ErrorCodes.CapacityOverflow))

	-- Decimal input parser protection.
	local hugePositiveExponent = LayoutMath.computeGridCapacity("1e309", "5")
	assert(hugePositiveExponent.isValid == false)
	assert(hasErrorCode(hugePositiveExponent.errors, LayoutMath.ErrorCodes.ExponentOutOfRange))
	local hugeNegativeExponent = LayoutMath.computeGridCapacity("1e-309", "5")
	assert(hugeNegativeExponent.isValid == false)
	assert(hasErrorCode(hugeNegativeExponent.errors, LayoutMath.ErrorCodes.ExponentOutOfRange))
	local tooLongInput = LayoutMath.computeGridCapacity(string.rep("9", 257), "5")
	assert(tooLongInput.isValid == false)
	assert(hasErrorCode(tooLongInput.errors, LayoutMath.ErrorCodes.InputTooLong))
	for _, invalidExponentText in ipairs({ "1e", "1e+", "1e-", "1e1.5", "1e2e3" }) do
		local invalidExponent = LayoutMath.computeGridCapacity(invalidExponentText, "5")
		assert(invalidExponent.isValid == false)
		assert(hasErrorCode(invalidExponent.errors, LayoutMath.ErrorCodes.InvalidExponent))
	end
	local invalidDecimal = LayoutMath.computeGridCapacity("1..2", "5")
	assert(invalidDecimal.isValid == false)
	assert(hasErrorCode(invalidDecimal.errors, LayoutMath.ErrorCodes.InvalidNumber))

	-- Default rectangular layout and slot mapping.
	local defaultConfig = copyDefaults()
	local defaultLayout = LayoutMath.buildLayout(defaultConfig)
	assert(defaultLayout.isValid == true, "default rectangular layout should be valid")
	assert(defaultLayout.layout ~= nil, "default layout missing")
	local layout = defaultLayout.layout :: any
	assert(layout.layoutType == "rectangular")
	assert(layout.colsMax == 2828 and layout.rowsMax == 282)
	assert(layout.cols == 2828 and layout.rows == 177)
	assert(layout.gridCapacity == 797496)
	assert(layout.panelCount == 500000)
	local firstSlot = LayoutMath.getPanelSlot(layout, 0)
	assert(firstSlot.isValid == true and firstSlot.slot ~= nil)
	assert(firstSlot.slot.column == 0 and firstSlot.slot.row == 0)
	assert(firstSlot.slot.x == 0.5 and firstSlot.slot.y == 2.5)
	local secondRowFirst = LayoutMath.getPanelSlot(layout, 2828)
	assert(secondRowFirst.isValid == true and secondRowFirst.slot ~= nil)
	assert(secondRowFirst.slot.column == 0 and secondRowFirst.slot.row == 1)
	assert(LayoutMath.getPanelSlot(layout, -1).isValid == false)
	assert(LayoutMath.getPanelSlot(layout, 500000).isValid == false)

	-- Insufficient grid capacity rejects without a layout.
	local overflowConfig = makeConfig({ panel_count = 800000 })
	local overflow = LayoutMath.buildLayout(overflowConfig)
	assert(overflow.isValid == false and overflow.layout == nil, "overflow should reject")
	assert(hasErrorCode(overflow.errors, LayoutMath.ErrorCodes.InsufficientCapacity), "overflow error code")
	assert(LayoutMath.getPanelSlot({}, 0).isValid == false)

	-- Rectangular and land_fitted coincide on full rectangular capacity.
	local fullConfig = makeConfig({ panel_count = 797496 })
	local fullRect = LayoutMath.buildLayout(fullConfig)
	local fullLand = LayoutMath.buildLayout(makeConfig({ panel_count = 797496, farm_layout = "land_fitted" }))
	assert(fullRect.isValid and fullLand.isValid)
	assert(fullRect.layout.cols == 2828 and fullRect.layout.rows == 282)
	assert(fullLand.layout.cols == 2828 and fullLand.layout.rows == 282)
	local rectSlot = LayoutMath.getPanelSlot(fullRect.layout, 797495)
	local landSlot = LayoutMath.getPanelSlot(fullLand.layout, 797495)
	assert(rectSlot.isValid and landSlot.isValid)
	assert(rectSlot.slot.column == landSlot.slot.column and rectSlot.slot.row == landSlot.slot.row)

	-- Custom allocation, remainder order and global-grid slot mapping.
	local customConfig = makeConfig({ panel_count = 5, land_area_ha = 0.045, array_spacing_m = 5.0, farm_layout = "custom" })
	local customBlocks = {
		{ a = 0, b = 0, cols = 2, rows = 2 },
		{ a = 2, b = 0, cols = 2, rows = 2 },
	}
	local blocksBefore = {
		{ a = 0, b = 0, cols = 2, rows = 2 },
		{ a = 2, b = 0, cols = 2, rows = 2 },
	}
	local customResult = LayoutMath.buildLayout(customConfig, customBlocks)
	assert(customResult.isValid == true, "custom layout should be valid")
	assert(customResult.layout ~= nil)
	local customLayout = customResult.layout :: any
	assert(#customLayout.blocks == 2)
	assert(customLayout.blocks[1].index == 0 and customLayout.blocks[1].assigned == 3)
	assert(customLayout.blocks[2].index == 1 and customLayout.blocks[2].assigned == 2)
	assert(customLayout.blocks[1].capacity == 4 and customLayout.blocks[2].capacity == 4)
	assert(customLayout.blocks[1].startPanelIndex == 0 and customLayout.blocks[2].startPanelIndex == 3)
	local totalAssigned = 0
	for _, block in ipairs(customLayout.blocks) do
		totalAssigned += block.assigned
	end
	assert(totalAssigned == 5, "custom logical panel count must be preserved")
	local customSlot0 = LayoutMath.getPanelSlot(customLayout, 0)
	assert(customSlot0.isValid and customSlot0.slot.blockIndex == 0)
	assert(customSlot0.slot.column == 0 and customSlot0.slot.row == 0)
	local customSlot3 = LayoutMath.getPanelSlot(customLayout, 3)
	assert(customSlot3.isValid and customSlot3.slot.blockIndex == 1)
	assert(customSlot3.slot.column == 2 and customSlot3.slot.row == 0)
	local customSlot4 = LayoutMath.getPanelSlot(customLayout, 4)
	assert(customSlot4.isValid and customSlot4.slot.blockIndex == 1)
	assert(customSlot4.slot.column == 3 and customSlot4.slot.row == 0)
	assert(LayoutMath.getPanelSlot(customLayout, 5).isValid == false)
	for i = 1, #blocksBefore do
		assert(customBlocks[i].a == blocksBefore[i].a and customBlocks[i].b == blocksBefore[i].b)
		assert(customBlocks[i].cols == blocksBefore[i].cols and customBlocks[i].rows == blocksBefore[i].rows)
	end

	-- B > panel_count permits zero-assigned valid empty blocks.
	local emptyBlocksConfig = makeConfig({ panel_count = 1, land_area_ha = 0.045, array_spacing_m = 5.0, farm_layout = "custom" })
	local emptyBlockResult = LayoutMath.buildLayout(emptyBlocksConfig, {
		{ a = 0, b = 0, cols = 1, rows = 1 },
		{ a = 1, b = 0, cols = 1, rows = 1 },
		{ a = 2, b = 0, cols = 1, rows = 1 },
	})
	assert(emptyBlockResult.isValid == true)
	assert(emptyBlockResult.layout.blocks[1].assigned == 1)
	assert(emptyBlockResult.layout.blocks[2].assigned == 0 and emptyBlockResult.layout.blocks[3].assigned == 0)
	assert(LayoutMath.getPanelSlot(emptyBlockResult.layout, 0).slot.blockIndex == 0)
	assert(LayoutMath.getPanelSlot(emptyBlockResult.layout, 1).isValid == false)

	-- Per-block capacity rejection.
	local capacityReject = LayoutMath.buildLayout(
		makeConfig({ panel_count = 3, land_area_ha = 0.045, array_spacing_m = 5.0, farm_layout = "custom" }),
		{
			{ a = 0, b = 0, cols = 1, rows = 1 },
			{ a = 1, b = 0, cols = 1, rows = 1 },
		}
	)
	assert(capacityReject.isValid == false and capacityReject.layout == nil)
	assert(hasErrorCode(capacityReject.errors, LayoutMath.ErrorCodes.InsufficientCapacity))

	-- Geometry validation and touching-vs-overlap behavior.
	local overlapReject = LayoutMath.buildLayout(customConfig, {
		{ a = 0, b = 0, cols = 2, rows = 2 },
		{ a = 1, b = 0, cols = 2, rows = 1 },
	})
	assert(overlapReject.isValid == false)
	assert(hasErrorCode(overlapReject.errors, LayoutMath.ErrorCodes.BlockOverlap))
	local touchingValid = LayoutMath.buildLayout(
		makeConfig({ panel_count = 2, land_area_ha = 0.045, array_spacing_m = 5.0, farm_layout = "custom" }),
		{
			{ a = 0, b = 0, cols = 2, rows = 1 },
			{ a = 2, b = 0, cols = 2, rows = 1 },
		}
	)
	assert(touchingValid.isValid == true, "touching blocks should be allowed")
	local fractionalBlock = LayoutMath.buildLayout(customConfig, {
		{ a = 0.5, b = 0, cols = 2, rows = 2 },
		{ a = 2, b = 0, cols = 2, rows = 2 },
	})
	assert(fractionalBlock.isValid == false)
	assert(hasErrorCode(fractionalBlock.errors, LayoutMath.ErrorCodes.InvalidBlock))
	local outOfBounds = LayoutMath.buildLayout(customConfig, {
		{ a = 29, b = 0, cols = 2, rows = 1 },
		{ a = 0, b = 0, cols = 1, rows = 1 },
	})
	assert(outOfBounds.isValid == false)
	assert(hasErrorCode(outOfBounds.errors, LayoutMath.ErrorCodes.BlockOutOfBounds))
	local missingBlocks = LayoutMath.buildLayout(customConfig)
	assert(missingBlocks.isValid == false)
	assert(hasErrorCode(missingBlocks.errors, LayoutMath.ErrorCodes.MissingCustomBlocks))

	-- Custom block capacity overflow.
	local blockCapacityOverflow = LayoutMath.validateCustomBlocks(
		{
			{ a = 0, b = 0, cols = 4000000000, rows = 4000000000 },
		},
		4000000000,
		4000000000,
		1
	)
	assert(blockCapacityOverflow.isValid == false)
	assert(hasErrorCode(blockCapacityOverflow.errors, LayoutMath.ErrorCodes.CapacityOverflow))

	-- Aggregate custom capacity overflow.
	local aggregateCapacityOverflow = LayoutMath.validateCustomBlocks(
		{
			{ a = 0, b = 0, cols = 50000000, rows = 100000000 },
			{ a = 50000000, b = 0, cols = 50000000, rows = 100000000 },
		},
		100000000,
		100000000,
		1
	)
	assert(aggregateCapacityOverflow.isValid == false)
	assert(hasErrorCode(aggregateCapacityOverflow.errors, LayoutMath.ErrorCodes.CapacityOverflow))

	-- Custom block origins must be safe integers.
	local unsafeOriginA = LayoutMath.validateCustomBlocks(
		{
			{ a = 9007199254740992, b = 0, cols = 1, rows = 1 },
		},
		100,
		100,
		1
	)
	assert(unsafeOriginA.isValid == false)
	assert(hasErrorCode(unsafeOriginA.errors, LayoutMath.ErrorCodes.CapacityOverflow))
	local unsafeOriginB = LayoutMath.validateCustomBlocks(
		{
			{ a = 0, b = 9007199254740992, cols = 1, rows = 1 },
		},
		100,
		100,
		1
	)
	assert(unsafeOriginB.isValid == false)
	assert(hasErrorCode(unsafeOriginB.errors, LayoutMath.ErrorCodes.CapacityOverflow))

	-- WP2 config validation remains authoritative.
	local invalidConfig = LayoutMath.buildLayout(makeConfig({ panel_count = 0, panel_rating_wp = 99 }))
	assert(invalidConfig.isValid == false and invalidConfig.layout == nil)
	assert(#invalidConfig.errors > 0)

	-- Grid capacity invalid inputs.
	local invalidGrid = LayoutMath.computeGridCapacity(0, -5)
	assert(invalidGrid.isValid == false and #invalidGrid.errors == 2)

	return true
end

return table.freeze(LayoutMathSelfCheck)
