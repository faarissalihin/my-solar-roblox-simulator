--!strict

local PhysicalConfig = require(script.Parent:WaitForChild("PhysicalConfig"))
local Validation = require(script.Parent:WaitForChild("Validation"))

local LayoutMath = {}

export type LayoutError = {
	field: string?,
	code: string,
	message: string,
	classification: string?,
}

export type GridCapacityResult = {
	isValid: boolean,
	errors: { LayoutError },
	colsMax: number?,
	rowsMax: number?,
	gridCapacity: number?,
}

export type CustomBlock = {
	index: number,
	a: number,
	b: number,
	cols: number,
	rows: number,
	capacity: number,
	assigned: number,
	startPanelIndex: number,
}

export type CustomBlocksResult = {
	isValid: boolean,
	errors: { LayoutError },
	blocks: { CustomBlock }?,
	totalCapacity: number?,
}

export type Layout = {
	layoutType: string,
	panelCount: number,
	colsMax: number,
	rowsMax: number,
	gridCapacity: number,
	cols: number?,
	rows: number?,
	blocks: { CustomBlock }?,
	arraySpacingM: number,
}

export type LayoutResult = {
	isValid: boolean,
	errors: { LayoutError },
	layout: Layout?,
}

export type PanelSlot = {
	panelIndex: number,
	blockIndex: number?,
	column: number,
	row: number,
	localColumn: number?,
	localRow: number?,
	x: number,
	y: number,
}

export type PanelSlotResult = {
	isValid: boolean,
	errors: { LayoutError },
	slot: PanelSlot?,
}

LayoutMath.ColumnPitchM = 1.0

LayoutMath.ErrorCodes = table.freeze({
	InvalidNumber = "invalid_number",
	InputTooLong = "input_too_long",
	ExponentOutOfRange = "exponent_out_of_range",
	InvalidExponent = "invalid_exponent",
	InvalidConfig = "invalid_config",
	InvalidGrid = "invalid_grid",
	CapacityOverflow = "capacity_overflow",
	InsufficientCapacity = "insufficient_capacity",
	InvalidBlock = "invalid_block",
	BlockOutOfBounds = "block_out_of_bounds",
	BlockOverlap = "block_overlap",
	MissingCustomBlocks = "missing_custom_blocks",
	InvalidPanelCount = "invalid_panel_count",
	InconsistentPanelCount = "inconsistent_panel_count",
	InvalidPanelIndex = "invalid_panel_index",
	InvalidLayoutState = "invalid_layout_state",
})

local BIG_BASE = 10000
local BIG_CHUNK_DIGITS = 4
local MAX_SAFE_INTEGER = 9007199254740991
local MAX_DECIMAL_INPUT_LENGTH = 256
local MAX_ABSOLUTE_EXPONENT = 308

local supportedFarmLayouts: { [string]: boolean } = {}
for _, layoutValue in ipairs(PhysicalConfig.FarmLayouts) do
	supportedFarmLayouts[layoutValue] = true
end

local function addError(errors: { LayoutError }, field: string?, code: string, message: string): ()
	table.insert(errors, {
		field = field,
		code = code,
		message = message,
		classification = nil,
	})
end

local function isFiniteNumber(value: any): boolean
	if type(value) ~= "number" then
		return false
	end
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isIntegerNumber(value: any): boolean
	return isFiniteNumber(value) and math.floor(value) == value
end

local function isSafeIntegerNumber(value: any): boolean
	return isIntegerNumber(value) and value >= -MAX_SAFE_INTEGER and value <= MAX_SAFE_INTEGER
end

-- Small unsigned decimal bigint implementation for exact rational comparisons.
local function bigFromDigits(digits: string): { number }
	local trimmed = (string.gsub(digits, "^0+", ""))
	if trimmed == "" then
		return { 0 }
	end
	local chunks: { number } = {}
	local index = #trimmed
	while index >= 1 do
		local start = math.max(1, index - BIG_CHUNK_DIGITS + 1)
		local chunk = tonumber(string.sub(trimmed, start, index))
		assert(chunk ~= nil, "invalid bigint chunk")
		table.insert(chunks, chunk)
		index = start - 1
	end
	return chunks
end

local function bigFromNumber(value: number): { number }
	return bigFromDigits(string.format("%.0f", value))
end

local MAX_SAFE_BIG = bigFromDigits("9007199254740991")

local function bigCompare(a: { number }, b: { number }): number
	if #a ~= #b then
		if #a < #b then
			return -1
		end
		return 1
	end
	for index = #a, 1, -1 do
		if a[index] ~= b[index] then
			if a[index] < b[index] then
				return -1
			end
			return 1
		end
	end
	return 0
end

local function bigMul(a: { number }, b: { number }): { number }
	local product: { number } = {}
	local productLength = #a + #b
	for index = 1, productLength do
		product[index] = 0
	end
	for i = 1, #a do
		local ai = a[i]
		local carry = 0
		for j = 1, #b do
			local index = i + j - 1
			local current = ai * b[j] + product[index] + carry
			product[index] = current % BIG_BASE
			carry = math.floor(current / BIG_BASE)
		end
		local index = i + #b
		while carry > 0 do
			local current = product[index] + carry
			product[index] = current % BIG_BASE
			carry = math.floor(current / BIG_BASE)
			index += 1
		end
	end
	while #product > 1 and product[#product] == 0 do
		table.remove(product)
	end
	return product
end

local function safeMultiplyNonNegative(a: number, b: number): number?
	if not isSafeIntegerNumber(a) or not isSafeIntegerNumber(b) or a < 0 or b < 0 then
		return nil
	end
	local product = bigMul(bigFromNumber(a), bigFromNumber(b))
	if bigCompare(product, MAX_SAFE_BIG) > 0 then
		return nil
	end
	return a * b
end

local function safeAddNonNegative(a: number, b: number): number?
	if not isSafeIntegerNumber(a) or not isSafeIntegerNumber(b) or a < 0 or b < 0 then
		return nil
	end
	if a > MAX_SAFE_INTEGER - b then
		return nil
	end
	return a + b
end

local function numberToCanonicalDecimal(value: number): string?
	for precision = 1, 17 do
		local candidate = string.format("%." .. tostring(precision) .. "g", value)
		if tonumber(candidate) == value then
			return candidate
		end
	end
	return nil
end

local function parsePositiveDecimal(value: any): (any?, string?, string?)
	local text: string
	if type(value) == "number" then
		if not isFiniteNumber(value) or value <= 0 then
			return nil, "must be a positive finite number", LayoutMath.ErrorCodes.InvalidNumber
		end
		local canonical = numberToCanonicalDecimal(value)
		if canonical == nil then
			return nil, "cannot be represented as an exact canonical decimal", LayoutMath.ErrorCodes.InvalidNumber
		end
		text = canonical
	elseif type(value) == "string" then
		if #value > MAX_DECIMAL_INPUT_LENGTH then
			return nil, "is too long", LayoutMath.ErrorCodes.InputTooLong
		end
		text = value
	else
		return nil, "must be a positive decimal number", LayoutMath.ErrorCodes.InvalidNumber
	end

	local mantissa = text
	local exponent = 0
	local exponentStart = string.find(text, "[eE]")
	if exponentStart ~= nil then
		mantissa = string.sub(text, 1, exponentStart - 1)
		local exponentText = string.sub(text, exponentStart + 1)
		if string.match(exponentText, "^[+-]?%d+$") == nil then
			return nil, "has an invalid exponent", LayoutMath.ErrorCodes.InvalidExponent
		end
		local parsedExponent = tonumber(exponentText)
		if parsedExponent == nil or not isFiniteNumber(parsedExponent) or math.floor(parsedExponent) ~= parsedExponent then
			return nil, "has an invalid exponent", LayoutMath.ErrorCodes.InvalidExponent
		end
		if parsedExponent > MAX_ABSOLUTE_EXPONENT or parsedExponent < -MAX_ABSOLUTE_EXPONENT then
			return nil, "has an exponent outside supported range", LayoutMath.ErrorCodes.ExponentOutOfRange
		end
		exponent = parsedExponent
	end

	if string.sub(mantissa, 1, 1) == "-" then
		return nil, "must not be negative", LayoutMath.ErrorCodes.InvalidNumber
	end
	if string.sub(mantissa, 1, 1) == "+" then
		mantissa = string.sub(mantissa, 2)
	end
	if mantissa == "" then
		return nil, "is not a valid decimal", LayoutMath.ErrorCodes.InvalidNumber
	end

	local digits = ""
	local seenDot = false
	local fractionalDigits = 0
	for index = 1, #mantissa do
		local char = string.sub(mantissa, index, index)
		if char == "." then
			if seenDot then
				return nil, "is not a valid decimal", LayoutMath.ErrorCodes.InvalidNumber
			end
			seenDot = true
		elseif char >= "0" and char <= "9" then
			digits ..= char
			if seenDot then
				fractionalDigits += 1
			end
		else
			return nil, "is not a valid decimal", LayoutMath.ErrorCodes.InvalidNumber
		end
	end
	if digits == "" then
		return nil, "is not a valid decimal", LayoutMath.ErrorCodes.InvalidNumber
	end

	digits = (string.gsub(digits, "^0+", ""))
	if digits == "" then
		return nil, "must be greater than zero", LayoutMath.ErrorCodes.InvalidNumber
	end

	local scale = exponent - fractionalDigits
	local numeratorDigits = digits
	local denominatorDigits = "1"
	if scale > 0 then
		numeratorDigits = digits .. string.rep("0", scale)
	elseif scale < 0 then
		denominatorDigits = "1" .. string.rep("0", -scale)
	end

	return {
		num = bigFromDigits(numeratorDigits),
		den = bigFromDigits(denominatorDigits),
	}
end

local function computeMaxInteger(fits: (number) -> boolean): number?
	if fits(MAX_SAFE_INTEGER) then
		if fits(MAX_SAFE_INTEGER + 1) then
			return nil
		end
		return MAX_SAFE_INTEGER
	end
	local low = 0
	local high = 1
	while high <= MAX_SAFE_INTEGER and fits(high) do
		low = high
		local nextHigh = high * 2
		if nextHigh > MAX_SAFE_INTEGER then
			high = MAX_SAFE_INTEGER
			break
		end
		high = nextHigh
	end
	while high - low > 1 do
		local mid = low + math.floor((high - low) / 2)
		if fits(mid) then
			low = mid
		else
			high = mid
		end
	end
	return low
end

function LayoutMath.computeGridCapacity(landAreaHa: any, arraySpacingM: any): GridCapacityResult
	local errors: { LayoutError } = {}
	local land, landError, landErrorCode = parsePositiveDecimal(landAreaHa)
	if land == nil then
		addError(errors, "land_area_ha", landErrorCode or LayoutMath.ErrorCodes.InvalidNumber, "land_area_ha " .. tostring(landError))
	end
	local spacing, spacingError, spacingErrorCode = parsePositiveDecimal(arraySpacingM)
	if spacing == nil then
		addError(errors, "array_spacing_m", spacingErrorCode or LayoutMath.ErrorCodes.InvalidNumber, "array_spacing_m " .. tostring(spacingError))
	end
	if #errors > 0 then
		return { isValid = false, errors = errors }
	end

	local two = bigFromDigits("2")
	-- A = land_area_ha * 10000 = aNum / aDen.
	local aNum = bigMul(land.num, bigFromDigits("10000"))
	local aDen = land.den

	-- C_max condition: C^2 * aDen <= 2 * aNum.
	local cRhs = bigMul(two, aNum)
	local function fitsC(c: number): boolean
		local cBig = bigFromNumber(c)
		local lhs = bigMul(bigMul(cBig, cBig), aDen)
		return bigCompare(lhs, cRhs) <= 0
	end

	-- R_max condition: R^2 * sNum^2 * 2 * aDen <= aNum * sDen^2.
	local sSquared = bigMul(spacing.num, spacing.num)
	local rLhsFactor = bigMul(sSquared, bigMul(two, aDen))
	local rRhs = bigMul(aNum, bigMul(spacing.den, spacing.den))
	local function fitsR(r: number): boolean
		local rBig = bigFromNumber(r)
		local lhs = bigMul(bigMul(rBig, rBig), rLhsFactor)
		return bigCompare(lhs, rRhs) <= 0
	end

	local colsMax = computeMaxInteger(fitsC)
	local rowsMax = computeMaxInteger(fitsR)
	if colsMax == nil or rowsMax == nil then
		addError(errors, nil, LayoutMath.ErrorCodes.CapacityOverflow, "Grid dimensions exceed safe integer precision.")
		return { isValid = false, errors = errors }
	end

	local gridCapacity = safeMultiplyNonNegative(colsMax, rowsMax)
	if gridCapacity == nil then
		addError(errors, nil, LayoutMath.ErrorCodes.CapacityOverflow, "Grid capacity exceeds exact integer representation.")
		return { isValid = false, errors = errors }
	end

	return {
		isValid = true,
		errors = errors,
		colsMax = colsMax,
		rowsMax = rowsMax,
		gridCapacity = gridCapacity,
	}
end

local function ceilDiv(n: number, d: number): number
	local quotient = math.floor(n / d)
	if n - quotient * d > 0 then
		return quotient + 1
	end
	return quotient
end

function LayoutMath.validateCustomBlocks(
	blocks: any,
	colsMax: number,
	rowsMax: number,
	panelCount: any
): CustomBlocksResult
	local errors: { LayoutError } = {}
	if not isIntegerNumber(colsMax) or colsMax < 1 or not isIntegerNumber(rowsMax) or rowsMax < 1 then
		addError(errors, nil, LayoutMath.ErrorCodes.InvalidGrid, "Grid dimensions must be positive integers.")
		return { isValid = false, errors = errors }
	end
	if not isSafeIntegerNumber(colsMax) or not isSafeIntegerNumber(rowsMax) then
		addError(errors, nil, LayoutMath.ErrorCodes.CapacityOverflow, "Grid dimensions exceed exact integer representation.")
		return { isValid = false, errors = errors }
	end
	if not isIntegerNumber(panelCount) or panelCount < 1 then
		addError(errors, "panel_count", LayoutMath.ErrorCodes.InvalidPanelCount, "panel_count must be a positive integer.")
		return { isValid = false, errors = errors }
	end
	if not isSafeIntegerNumber(panelCount) then
		addError(errors, "panel_count", LayoutMath.ErrorCodes.CapacityOverflow, "panel_count exceeds exact integer representation.")
		return { isValid = false, errors = errors }
	end
	if type(blocks) ~= "table" then
		addError(errors, "custom_blocks", LayoutMath.ErrorCodes.MissingCustomBlocks, "Custom layout requires a block list.")
		return { isValid = false, errors = errors }
	end

	local blockCount = #blocks
	if blockCount < 1 then
		addError(errors, "custom_blocks", LayoutMath.ErrorCodes.MissingCustomBlocks, "Custom layout requires at least one block.")
		return { isValid = false, errors = errors }
	end
	local seenKeys = 0
	for key in pairs(blocks) do
		if type(key) ~= "number" or not isIntegerNumber(key) or key < 1 or key > blockCount then
			addError(errors, "custom_blocks", LayoutMath.ErrorCodes.InvalidBlock, "Custom block list must be a dense array.")
			return { isValid = false, errors = errors }
		end
		seenKeys += 1
	end
	if seenKeys ~= blockCount then
		addError(errors, "custom_blocks", LayoutMath.ErrorCodes.InvalidBlock, "Custom block list must be a dense array.")
		return { isValid = false, errors = errors }
	end

	local normalizedBlocks: { CustomBlock } = {}
	for index = 1, blockCount do
		local block = blocks[index]
		if type(block) ~= "table" then
			addError(errors, string.format("custom_blocks[%d]", index), LayoutMath.ErrorCodes.InvalidBlock, "Block must be a table.")
		else
			local a = rawget(block, "a")
			local b = rawget(block, "b")
			local cols = rawget(block, "cols")
			local rows = rawget(block, "rows")
			local fieldPrefix = string.format("custom_blocks[%d]", index)
			if not isIntegerNumber(a) or a < 0 then
				addError(errors, fieldPrefix .. ".a", LayoutMath.ErrorCodes.InvalidBlock, "Block origin a must be a non-negative integer.")
			elseif not isIntegerNumber(b) or b < 0 then
				addError(errors, fieldPrefix .. ".b", LayoutMath.ErrorCodes.InvalidBlock, "Block origin b must be a non-negative integer.")
			elseif not isIntegerNumber(cols) or cols < 1 then
				addError(errors, fieldPrefix .. ".cols", LayoutMath.ErrorCodes.InvalidBlock, "Block cols must be a positive integer.")
			elseif not isIntegerNumber(rows) or rows < 1 then
				addError(errors, fieldPrefix .. ".rows", LayoutMath.ErrorCodes.InvalidBlock, "Block rows must be a positive integer.")
			elseif not isSafeIntegerNumber(a) or not isSafeIntegerNumber(b) or not isSafeIntegerNumber(cols) or not isSafeIntegerNumber(rows) then
				addError(errors, fieldPrefix, LayoutMath.ErrorCodes.CapacityOverflow, "Block coordinates or dimensions exceed exact integer representation.")
			elseif a > colsMax - cols or b > rowsMax - rows then
				addError(errors, fieldPrefix, LayoutMath.ErrorCodes.BlockOutOfBounds, "Block lies outside the logical grid bounds.")
			else
				local capacity = safeMultiplyNonNegative(cols, rows)
				if capacity == nil then
					addError(errors, fieldPrefix, LayoutMath.ErrorCodes.CapacityOverflow, "Block capacity exceeds exact integer representation.")
				else
					table.insert(normalizedBlocks, {
						index = index - 1,
						a = a,
						b = b,
						cols = cols,
						rows = rows,
						capacity = capacity,
						assigned = 0,
						startPanelIndex = 0,
					})
				end
			end
		end
	end
	if #errors > 0 then
		return { isValid = false, errors = errors }
	end

	for i = 1, #normalizedBlocks do
		local first = normalizedBlocks[i]
		for j = i + 1, #normalizedBlocks do
			local second = normalizedBlocks[j]
			local overlapsX = first.a < second.a + second.cols and second.a < first.a + first.cols
			local overlapsY = first.b < second.b + second.rows and second.b < first.b + first.rows
			if overlapsX and overlapsY then
				addError(
					errors,
					"custom_blocks",
					LayoutMath.ErrorCodes.BlockOverlap,
					string.format("Blocks %d and %d overlap in logical cells.", first.index, second.index)
				)
			end
		end
	end
	if #errors > 0 then
		return { isValid = false, errors = errors }
	end

	local base = math.floor(panelCount / blockCount)
	local remainder = panelCount - base * blockCount
	local totalCapacity = 0
	local totalAssigned = 0
	for index = 1, #normalizedBlocks do
		local block = normalizedBlocks[index]
		local assigned = base
		if index <= remainder then
			assigned += 1
		end
		block.assigned = assigned
		block.startPanelIndex = totalAssigned
		local newTotalCapacity = safeAddNonNegative(totalCapacity, block.capacity)
		if newTotalCapacity == nil then
			addError(errors, "custom_blocks", LayoutMath.ErrorCodes.CapacityOverflow, "Aggregate custom block capacity exceeds exact integer representation.")
		else
			totalCapacity = newTotalCapacity
		end
		local newTotalAssigned = safeAddNonNegative(totalAssigned, assigned)
		if newTotalAssigned == nil then
			addError(errors, "panel_count", LayoutMath.ErrorCodes.CapacityOverflow, "Aggregate assigned panel count exceeds exact integer representation.")
		else
			totalAssigned = newTotalAssigned
		end
		if assigned > block.capacity then
			addError(
				errors,
				string.format("custom_blocks[%d]", index),
				LayoutMath.ErrorCodes.InsufficientCapacity,
				string.format("Block %d is assigned %d panels but capacity is %d.", index - 1, assigned, block.capacity)
			)
		end
	end
	if totalAssigned ~= panelCount then
		addError(errors, "panel_count", LayoutMath.ErrorCodes.InconsistentPanelCount, "Assigned logical panel count does not equal panel_count.")
	end
	if #errors > 0 then
		return { isValid = false, errors = errors }
	end

	return {
		isValid = true,
		errors = errors,
		blocks = normalizedBlocks,
		totalCapacity = totalCapacity,
	}
end

function LayoutMath.buildLayout(config: any, customBlocks: any?): LayoutResult
	local validationResult = Validation.validate(config)
	if not validationResult.isValid or validationResult.normalizedConfig == nil then
		return { isValid = false, errors = validationResult.errors }
	end
	local normalized = validationResult.normalizedConfig
	local capacityResult = LayoutMath.computeGridCapacity(normalized.land_area_ha, normalized.array_spacing_m)
	if not capacityResult.isValid or capacityResult.colsMax == nil or capacityResult.rowsMax == nil or capacityResult.gridCapacity == nil then
		return { isValid = false, errors = capacityResult.errors }
	end

	local colsMax = capacityResult.colsMax
	local rowsMax = capacityResult.rowsMax
	local gridCapacity = capacityResult.gridCapacity
	local panelCount = normalized.panel_count
	local layoutType = normalized.farm_layout
	local errors: { LayoutError } = {}

	if type(layoutType) ~= "string" or supportedFarmLayouts[layoutType] ~= true then
		addError(errors, "farm_layout", LayoutMath.ErrorCodes.InvalidConfig, "Unsupported farm_layout value.")
		return { isValid = false, errors = errors }
	end

	if not isSafeIntegerNumber(panelCount) then
		addError(errors, "panel_count", LayoutMath.ErrorCodes.CapacityOverflow, "panel_count exceeds exact integer representation.")
		return { isValid = false, errors = errors }
	end

	if colsMax < 1 or rowsMax < 1 or panelCount > gridCapacity then
		addError(errors, "panel_count", LayoutMath.ErrorCodes.InsufficientCapacity, "Logical grid cannot fit panel_count within land boundary.")
		return { isValid = false, errors = errors }
	end

	if layoutType == "rectangular" then
		local cols = math.min(panelCount, colsMax)
		local rows = ceilDiv(panelCount, cols)
		if rows > rowsMax then
			addError(errors, "panel_count", LayoutMath.ErrorCodes.InsufficientCapacity, "Rectangular layout cannot fit panel_count within grid height.")
			return { isValid = false, errors = errors }
		end
		return {
			isValid = true,
			errors = errors,
			layout = {
				layoutType = layoutType,
				panelCount = panelCount,
				colsMax = colsMax,
				rowsMax = rowsMax,
				gridCapacity = gridCapacity,
				cols = cols,
				rows = rows,
				arraySpacingM = normalized.array_spacing_m,
			},
		}
	elseif layoutType == "land_fitted" then
		return {
			isValid = true,
			errors = errors,
			layout = {
				layoutType = layoutType,
				panelCount = panelCount,
				colsMax = colsMax,
				rowsMax = rowsMax,
				gridCapacity = gridCapacity,
				cols = colsMax,
				rows = rowsMax,
				arraySpacingM = normalized.array_spacing_m,
			},
		}
	elseif layoutType == "custom" then
		if customBlocks == nil then
			addError(errors, "custom_blocks", LayoutMath.ErrorCodes.MissingCustomBlocks, "Custom layout requires a block list.")
			return { isValid = false, errors = errors }
		end
		local customResult = LayoutMath.validateCustomBlocks(customBlocks, colsMax, rowsMax, panelCount)
		if not customResult.isValid or customResult.blocks == nil then
			return { isValid = false, errors = customResult.errors }
		end
		return {
			isValid = true,
			errors = errors,
			layout = {
				layoutType = layoutType,
				panelCount = panelCount,
				colsMax = colsMax,
				rowsMax = rowsMax,
				gridCapacity = gridCapacity,
				blocks = customResult.blocks,
				arraySpacingM = normalized.array_spacing_m,
			},
		}
	end

	addError(errors, "farm_layout", LayoutMath.ErrorCodes.InvalidConfig, "Unsupported farm_layout value.")
	return { isValid = false, errors = errors }
end

function LayoutMath.getPanelSlot(layout: any, panelIndex: any): PanelSlotResult
	local errors: { LayoutError } = {}
	if type(layout) ~= "table" then
		addError(errors, nil, LayoutMath.ErrorCodes.InvalidLayoutState, "Layout state must be a table.")
		return { isValid = false, errors = errors }
	end
	if not isSafeIntegerNumber(panelIndex) or panelIndex < 0 then
		addError(errors, "panel_index", LayoutMath.ErrorCodes.InvalidPanelIndex, "panel_index must be a non-negative integer.")
		return { isValid = false, errors = errors }
	end
	local panelCount = layout.panelCount
	if not isSafeIntegerNumber(panelCount) or panelIndex >= panelCount then
		addError(errors, "panel_index", LayoutMath.ErrorCodes.InvalidPanelIndex, "panel_index is outside the logical panel range.")
		return { isValid = false, errors = errors }
	end
	local pitch = LayoutMath.ColumnPitchM
	local spacing = layout.arraySpacingM
	if not isFiniteNumber(spacing) or spacing <= 0 then
		addError(errors, nil, LayoutMath.ErrorCodes.InvalidLayoutState, "Layout spacing metadata is invalid.")
		return { isValid = false, errors = errors }
	end

	if layout.layoutType == "rectangular" or layout.layoutType == "land_fitted" then
		local cols = layout.cols
		if not isIntegerNumber(cols) or cols < 1 then
			addError(errors, nil, LayoutMath.ErrorCodes.InvalidLayoutState, "Layout columns metadata is invalid.")
			return { isValid = false, errors = errors }
		end
		local column = panelIndex % cols
		local row = math.floor(panelIndex / cols)
		return {
			isValid = true,
			errors = errors,
			slot = {
				panelIndex = panelIndex,
				column = column,
				row = row,
				x = (column + 0.5) * pitch,
				y = (row + 0.5) * spacing,
			},
		}
	elseif layout.layoutType == "custom" then
		local blocks = layout.blocks
		if type(blocks) ~= "table" then
			addError(errors, nil, LayoutMath.ErrorCodes.InvalidLayoutState, "Custom layout blocks metadata is invalid.")
			return { isValid = false, errors = errors }
		end
		for _, block in ipairs(blocks) do
			local startIndex = block.startPanelIndex
			local assigned = block.assigned
			if panelIndex >= startIndex and panelIndex < startIndex + assigned then
				local localIndex = panelIndex - startIndex
				local localColumn = localIndex % block.cols
				local localRow = math.floor(localIndex / block.cols)
				local column = block.a + localColumn
				local row = block.b + localRow
				return {
					isValid = true,
					errors = errors,
					slot = {
						panelIndex = panelIndex,
						blockIndex = block.index,
						column = column,
						row = row,
						localColumn = localColumn,
						localRow = localRow,
						x = (column + 0.5) * pitch,
						y = (row + 0.5) * spacing,
					},
				}
			end
		end
		addError(errors, "panel_index", LayoutMath.ErrorCodes.InvalidPanelIndex, "panel_index is not assigned to any custom block.")
		return { isValid = false, errors = errors }
	end

	addError(errors, nil, LayoutMath.ErrorCodes.InvalidLayoutState, "Unsupported layout state.")
	return { isValid = false, errors = errors }
end

return table.freeze(LayoutMath)
