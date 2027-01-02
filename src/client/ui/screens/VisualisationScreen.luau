--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PhysicalConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PhysicalConfig"))
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Components = require(script.Parent.Parent:WaitForChild("Components"))
local CameraController = require(script.Parent.Parent.Parent:WaitForChild("CameraController"))

local VisualisationScreen = {}

local function buildConfigurationSummaryText(config: any, metadata: any): string
	if type(config) ~= "table" then
		local logicalPanelCount = if type(metadata) == "table" then tostring(metadata.logicalPanelCount) else "0"
		local visualRepresentationCount = if type(metadata) == "table" then tostring(metadata.visualRepresentationCount) else "0"
		local instanceCount = if type(metadata) == "table" then tostring(metadata.instanceCount) else "0"
		local layoutType = if type(metadata) == "table" and type(metadata.layoutType) == "string" then metadata.layoutType else "unknown"
		return string.format(
			"Layout: %s · Logical panels: %s · Visual representations: %s · Roblox instances: %s",
			layoutType,
			logicalPanelCount,
			visualRepresentationCount,
			instanceCount
		)
	end

	local fields: any = PhysicalConfig.Fields
	local fieldParts: { string } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		local field = fields[fieldId]
		local label = if type(field) == "table" and type(field.label) == "string" then field.label else fieldId
		local value = config[fieldId]
		local valueText = if value == nil then "unavailable" else tostring(value)
		local unit = if type(field) == "table" and type(field.unit) == "string" and field.unit ~= "enum" then " " .. field.unit else ""
		table.insert(fieldParts, string.format("%s: %s%s", label, valueText, unit))
	end

	local lines: { string } = {}
	local firstLineParts: { string } = {}
	for index = 1, math.min(4, #fieldParts) do
		table.insert(firstLineParts, fieldParts[index])
	end
	if #firstLineParts > 0 then
		table.insert(lines, table.concat(firstLineParts, " · "))
	end
	local secondLineParts: { string } = {}
	for index = 5, #fieldParts do
		table.insert(secondLineParts, fieldParts[index])
	end
	if #secondLineParts > 0 then
		table.insert(lines, table.concat(secondLineParts, " · "))
	end
	if type(metadata) == "table" and type(metadata.visualRepresentationCount) == "number" then
		local metadataParts = { "Visual representations: " .. tostring(metadata.visualRepresentationCount) }
		if type(metadata.instanceCount) == "number" then
			table.insert(metadataParts, "Roblox instances: " .. tostring(metadata.instanceCount))
		end
		table.insert(lines, table.concat(metadataParts, " · "))
	end
	return table.concat(lines, "\n")
end

function VisualisationScreen.create(parent: Instance): any
	local screen = Instance.new("Frame")
	screen.Name = "VisualisationScreen"
	screen.Size = UDim2.fromScale(1, 1)
	screen.BackgroundTransparency = 1
	screen.BorderSizePixel = 0
	screen.Parent = parent

	Components.createLabel(screen, "Title", "Solar Farm Visualisation", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 32), {
		textSize = 28,
		bold = true,
	})
	local infoLabel = Components.createLabel(
		screen,
		"FarmInfo",
		"No farm generated yet.",
		UDim2.fromOffset(0, 34),
		UDim2.new(1, 0, 0, 66),
		{ textSize = 13, color = Theme.TextSecondary, wrapped = true }
	)

	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "FarmViewport"
	viewport.Position = UDim2.fromOffset(0, 110)
	viewport.Size = UDim2.new(1, 0, 1, -184)
	viewport.BackgroundColor3 = Theme.Background
	viewport.BackgroundTransparency = 0
	viewport.BorderSizePixel = 0
	viewport.Ambient = Color3.fromRGB(145, 155, 165)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(-1, -2, -1)
	viewport.Parent = screen
	Components.addCorner(viewport, 12)
	Components.addBorder(viewport)

	local camera = Instance.new("Camera")
	camera.Name = "FarmCamera"
	camera.FieldOfView = 60
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local controls = Components.createPanel(screen, "CameraControls", UDim2.new(0, 0, 1, -64), UDim2.new(1, 0, 0, 52), Theme.SurfaceMuted)
	Components.addCorner(controls, 10)
	Components.addBorder(controls)

	local cameraController = CameraController.new(Vector3.new(0, 0, 0), 20)
	local defaultCameraDistance = 20
	local function applyCamera(): ()
		cameraController.apply(camera)
	end

	local buttons = {
		{ name = "OrbitLeft", text = "Orbit Left", action = function(): ()
			cameraController.orbit(math.rad(-15))
			applyCamera()
		end },
		{ name = "OrbitRight", text = "Orbit Right", action = function(): ()
			cameraController.orbit(math.rad(15))
			applyCamera()
		end },
		{ name = "ZoomIn", text = "Zoom In", action = function(): ()
			cameraController.zoom(0.85)
			applyCamera()
		end },
		{ name = "ZoomOut", text = "Zoom Out", action = function(): ()
			cameraController.zoom(1.18)
			applyCamera()
		end },
		{ name = "ResetView", text = "Reset View", action = function(): ()
			cameraController.reset(Vector3.new(0, 0, 0), defaultCameraDistance)
			applyCamera()
		end },
	}
	for index, definition in ipairs(buttons) do
		local button = Components.createButton(
			controls,
			definition.name,
			definition.text,
			UDim2.fromOffset(12 + (index - 1) * 116, 10),
			UDim2.fromOffset(108, 32),
			{ textSize = 14 }
		)
		button.Activated:Connect(definition.action)
	end

	local currentFarm: Instance? = nil
	local view: any = {
		frame = screen,
		_viewport = viewport,
		_camera = camera,
		_cameraController = cameraController,
	}

	function view.setFarm(model: Instance, metadata: any, config: any?): boolean
		if typeof(model) ~= "Instance" then
			error("Invalid visual scene model.", 0)
		end
		local previousFarm = currentFarm
		local previousInfoText = infoLabel.Text
		local previousDefaultDistance = defaultCameraDistance
		local previousCameraDistance = cameraController.getDistance()

		local infoText = buildConfigurationSummaryText(config, metadata)
		local worldWidth = if type(metadata) == "table" and type(metadata.worldWidth) == "number" then metadata.worldWidth else 20
		local worldDepth = if type(metadata) == "table" and type(metadata.worldDepth) == "number" then metadata.worldDepth else 20
		local distance = math.max(worldWidth, worldDepth) * 1.4 + 4

		local parentOk = pcall(function(): ()
			model.Parent = viewport
		end)
		if not parentOk or model.Parent ~= viewport then
			pcall(function(): ()
				if model.Parent == viewport then
					model.Parent = nil
				end
				model:Destroy()
			end)
			error("Visual scene installation failed; previous scene retained.", 0)
		end

		local updateOk = pcall(function(): ()
			infoLabel.Text = infoText
			defaultCameraDistance = distance
			cameraController.reset(Vector3.new(0, 0, 0), distance)
			applyCamera()
		end)
		if not updateOk then
			pcall(function(): ()
				model.Parent = nil
				model:Destroy()
			end)
			infoLabel.Text = previousInfoText
			defaultCameraDistance = previousDefaultDistance
			cameraController.reset(Vector3.new(0, 0, 0), previousCameraDistance)
			pcall(applyCamera)
			error("Visual scene installation failed; previous scene retained.", 0)
		end

		currentFarm = model
		if previousFarm ~= nil and previousFarm ~= model then
			pcall(function(): ()
				previousFarm:Destroy()
			end)
		end
		return true
	end

	function view.clearFarm(): ()
		if currentFarm ~= nil then
			currentFarm:Destroy()
			currentFarm = nil
		end
		infoLabel.Text = "No farm generated yet."
	end

	return view
end

return table.freeze(VisualisationScreen)
