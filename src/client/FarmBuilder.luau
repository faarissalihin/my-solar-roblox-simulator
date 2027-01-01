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
FarmBuilder.MaxRowSections = 8
FarmBuilder.VisualRowDepthMaxM = 1.0
FarmBuilder.VisualRowDepthPitchRatio = 0.8
FarmBuilder.VisualSegmentGapM = 0.15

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

function FarmBuilder.getVisualRowDepthM(arraySpacingM: number): number
	return math.min(FarmBuilder.VisualRowDepthMaxM, arraySpacingM * FarmBuilder.VisualRowDepthPitchRatio)
end

local function getRowSectionCells(cells: number): { number }
	if cells < 1 then
		return {}
	end
	local sectionCount = math.min(FarmBuilder.MaxRowSections, cells)
	local base = math.floor(cells / sectionCount)
	local remainder = cells - base * sectionCount
	local sectionCells: { number } = {}
	for index = 1, sectionCount do
		sectionCells[index] = base
		if index <= remainder then
			sectionCells[index] += 1
		end
	end
	return sectionCells
end

local function addPanelRowSections(
	model: Model,
	baseName: string,
	startColumn: number,
	row: number,
	cells: number,
	spacingM: number,
	logicalLength: number,
	logicalWidth: number
): number
	local scale = FarmBuilder.VisualScale
	local columnPitchM = LayoutMath.ColumnPitchM
	local rowDepthM = FarmBuilder.getVisualRowDepthM(spacingM)
	local rowCenterYLogical = (row + 0.5) * spacingM
	local worldZ = (logicalWidth / 2 - rowCenterYLogical) * scale
	local sectionCellsList = getRowSectionCells(cells)
	local columnOffset = 0

	for index, sectionCells in ipairs(sectionCellsList) do
		local centerColumn = startColumn + columnOffset + sectionCells / 2
		local worldX = (centerColumn * columnPitchM - logicalLength / 2) * scale
		local sectionWidthM = sectionCells * columnPitchM - FarmBuilder.VisualSegmentGapM
		local color = if index % 2 == 1 then FarmBuilder.PanelColor else FarmBuilder.PanelColorAlt
		createPart(
			model,
			string.format("%s_Section_%d", baseName, index - 1),
			Vector3.new(sectionWidthM * scale, FarmBuilder.PanelHeight, rowDepthM * scale),
			CFrame.new(worldX, FarmBuilder.PanelHeight / 2, worldZ),
			color
		)
		columnOffset += sectionCells
	end

	return #sectionCellsList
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
			local cols = layout.cols or 0
			local rows = layout.rows or 0
			for row = 0, rows - 1 do
				local firstPanel = row * cols
				if firstPanel >= layout.panelCount then
					break
				end
				local cells = math.min(cols, layout.panelCount - firstPanel)
				visualRepresentationCount += addPanelRowSections(
					model,
					string.format("PanelRow_%d", row),
					0,
					row,
					cells,
					layout.arraySpacingM,
					logicalLength,
					logicalWidth
				)
			end
		elseif layout.layoutType == "custom" then
			local blocks = layout.blocks or {}
			for _, block in ipairs(blocks) do
				local assigned = block.assigned
				if assigned > 0 then
					local blockRowCount = math.floor((assigned - 1) / block.cols) + 1
					for localRow = 0, blockRowCount - 1 do
						local firstLocal = localRow * block.cols
						local cells = math.min(block.cols, assigned - firstLocal)
						visualRepresentationCount += addPanelRowSections(
							model,
							string.format("Block_%d_Row_%d", block.index, localRow),
							block.a,
							block.b + localRow,
							cells,
							layout.arraySpacingM,
							logicalLength,
							logicalWidth
						)
					end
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
