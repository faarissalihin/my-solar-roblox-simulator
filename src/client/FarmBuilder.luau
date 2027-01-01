--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local LayoutMath = require(Shared:WaitForChild("LayoutMath"))

local FarmBuilder = {}

export type FarmMetadata = {
	layoutType: string,
	logicalPanelCount: number,
	visualRepresentationCount: number,
	instanceCount: number,
	gridCapacity: number,
	colsMax: number,
	rowsMax: number,
	visualScale: number,
	worldWidth: number,
	worldDepth: number,
}

export type FarmBuildResult = {
	isValid: boolean,
	errors: { any },
	model: Model?,
	metadata: FarmMetadata?,
}

FarmBuilder.VisualScale = 0.02
FarmBuilder.PanelHeight = 0.4
FarmBuilder.PanelColor = Color3.fromRGB(45, 132, 190)
FarmBuilder.PanelColorAlt = Color3.fromRGB(62, 150, 205)
FarmBuilder.LandColor = Color3.fromRGB(23, 64, 52)
FarmBuilder.MaxModuleColumns = 32
FarmBuilder.MaxRowBands = 24
FarmBuilder.MinCellsPerModule = 2
FarmBuilder.VisualBandGapRatio = 0.18
FarmBuilder.VisualModuleGapRatio = 0.12

local function createPart(model: Model, name: string, size: Vector3, cframe: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = color
	part.Size = size
	part.CFrame = cframe
	part.Parent = model
	return part
end

local function distribute(total: number, groups: number): { number }
	if total < 1 or groups < 1 then
		return {}
	end
	local groupCount = math.min(groups, total)
	local base = math.floor(total / groupCount)
	local remainder = total - base * groupCount
	local result: { number } = {}
	for index = 1, groupCount do
		result[index] = base
		if index <= remainder then
			result[index] += 1
		end
	end
	return result
end

local function getModuleCount(cells: number): number
	return math.max(1, math.min(FarmBuilder.MaxModuleColumns, math.floor(cells / FarmBuilder.MinCellsPerModule)))
end

local function addModuleBand(
	model: Model,
	namePrefix: string,
	startColumn: number,
	centerRow: number,
	bandRows: number,
	cells: number,
	spacingM: number,
	logicalLength: number,
	logicalWidth: number
): number
	local scale = FarmBuilder.VisualScale
	local columnPitchM = LayoutMath.ColumnPitchM
	local moduleCellsList = distribute(cells, getModuleCount(cells))
	local bandDepthM = bandRows * spacingM * (1 - FarmBuilder.VisualBandGapRatio)
	local centerYLogical = centerRow * spacingM
	local worldZ = (logicalWidth / 2 - centerYLogical) * scale
	local columnOffset = 0

	for index, moduleCells in ipairs(moduleCellsList) do
		local moduleExtentM = moduleCells * columnPitchM
		local moduleWidthM = moduleExtentM * (1 - FarmBuilder.VisualModuleGapRatio)
		local centerColumn = startColumn + columnOffset + moduleCells / 2
		local worldX = (centerColumn * columnPitchM - logicalLength / 2) * scale
		local color = if index % 2 == 1 then FarmBuilder.PanelColor else FarmBuilder.PanelColorAlt
		createPart(
			model,
			string.format("%s_Module_%d", namePrefix, index - 1),
			Vector3.new(moduleWidthM * scale, FarmBuilder.PanelHeight, bandDepthM * scale),
			CFrame.new(worldX, FarmBuilder.PanelHeight / 2, worldZ),
			color
		)
		columnOffset += moduleCells
	end

	return #moduleCellsList
end

local function addOccupiedRegion(
	model: Model,
	bandPrefix: string,
	rowPrefix: string,
	startColumn: number,
	rowOffset: number,
	cols: number,
	panelCells: number,
	spacingM: number,
	logicalLength: number,
	logicalWidth: number
): number
	if cols < 1 or panelCells < 1 then
		return 0
	end
	local fullRows = math.floor(panelCells / cols)
	local partialCells = panelCells - fullRows * cols
	local created = 0

	if fullRows > 0 then
		local rowsPerBand = math.max(1, math.ceil(fullRows / FarmBuilder.MaxRowBands))
		local bandCount = math.ceil(fullRows / rowsPerBand)
		for bandIndex = 0, bandCount - 1 do
			local rowStart = rowOffset + bandIndex * rowsPerBand
			local bandRows = math.min(rowsPerBand, fullRows - bandIndex * rowsPerBand)
			created += addModuleBand(
				model,
				string.format("%s_%d", bandPrefix, bandIndex),
				startColumn,
				rowStart + bandRows / 2,
				bandRows,
				cols,
				spacingM,
				logicalLength,
				logicalWidth
			)
		end
	end

	if partialCells > 0 then
		local row = rowOffset + fullRows
		created += addModuleBand(
			model,
			string.format("%s_%d", rowPrefix, row),
			startColumn,
			row + 0.5,
			1,
			partialCells,
			spacingM,
			logicalLength,
			logicalWidth
		)
	end

	return created
end

function FarmBuilder.build(config: any, customBlocks: any?): FarmBuildResult
	local layoutResult = LayoutMath.buildLayout(config, customBlocks)
	if not layoutResult.isValid or layoutResult.layout == nil then
		return { isValid = false, errors = layoutResult.errors }
	end
	local layout = layoutResult.layout
	local logicalLength = math.sqrt(2 * config.land_area_ha * 10000)
	local logicalWidth = math.sqrt((config.land_area_ha * 10000) / 2)
	local scale = FarmBuilder.VisualScale
	local model = Instance.new("Model")
	model.Name = "SolarFarmVisual"

	local visualRepresentationCount = 0
	local ok, buildError = pcall(function(): ()
		createPart(
			model,
			"LandBoundary",
			Vector3.new(logicalLength * scale, 0.2, logicalWidth * scale),
			CFrame.new(0, -0.1, 0),
			FarmBuilder.LandColor
		)
		if layout.layoutType == "rectangular" or layout.layoutType == "land_fitted" then
			visualRepresentationCount += addOccupiedRegion(
				model,
				"PanelBand",
				"PanelRow",
				0,
				0,
				layout.cols or 0,
				layout.panelCount,
				layout.arraySpacingM,
				logicalLength,
				logicalWidth
			)
		elseif layout.layoutType == "custom" then
			for _, block in ipairs(layout.blocks or {}) do
				if block.assigned > 0 then
					visualRepresentationCount += addOccupiedRegion(
						model,
						string.format("Block_%d_Band", block.index),
						string.format("Block_%d_Row", block.index),
						block.a,
						block.b,
						block.cols,
						block.assigned,
						layout.arraySpacingM,
						logicalLength,
						logicalWidth
					)
				end
			end
		end
	end)

	if not ok then
		model:Destroy()
		local message = "Visual generation failed; last valid scene retained."
		if type(buildError) == "string" then
			message = "Visual generation failed."
		end
		return {
			isValid = false,
			errors = {
				{
					field = nil,
					code = "visual_generation_failed",
					message = message,
					classification = nil,
				},
			},
		}
	end

	local instanceCount = #model:GetDescendants() + 1
	return {
		isValid = true,
		errors = {},
		model = model,
		metadata = {
			layoutType = layout.layoutType,
			logicalPanelCount = layout.panelCount,
			visualRepresentationCount = visualRepresentationCount,
			instanceCount = instanceCount,
			gridCapacity = layout.gridCapacity,
			colsMax = layout.colsMax,
			rowsMax = layout.rowsMax,
			visualScale = scale,
			worldWidth = logicalLength * scale,
			worldDepth = logicalWidth * scale,
		},
	}
end

return table.freeze(FarmBuilder)
