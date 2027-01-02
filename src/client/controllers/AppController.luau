--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Contract = require(Shared:WaitForChild("Contract"))
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local Validation = require(Shared:WaitForChild("Validation"))
local ConfigRemote = require(Shared:WaitForChild("ConfigRemote"))
local FarmBuilder = require(script.Parent.Parent:WaitForChild("FarmBuilder"))

local AppController = {}

local function copyConfig(config: { [string]: any }): { [string]: any }
	local copy: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		copy[fieldId] = config[fieldId]
	end
	return copy
end

local function getRemoteInstance(): any
	local existing = ReplicatedStorage:FindFirstChild(ConfigRemote.InstanceName)
	if existing ~= nil then
		return existing
	end
	local ok, remote = pcall(function(): any
		return ReplicatedStorage:WaitForChild(ConfigRemote.InstanceName, 10)
	end)
	if ok then
		return remote
	end
	return nil
end

local function invokeRemote(remote: any, request: any): (boolean, any)
	if remote == nil then
		return false, { success = false, message = "Configuration service is unavailable." }
	end
	local ok, response = pcall(function(): any
		return remote:InvokeServer(request)
	end)
	if not ok then
		return false, { success = false, message = "Configuration service request failed." }
	end
	if type(response) ~= "table" then
		return false, { success = false, message = "Configuration service returned an invalid response." }
	end
	return true, response
end

local function validateSnapshot(snapshot: any): { [string]: any }?
	if type(snapshot) ~= "table" then
		return nil
	end
	local result = Validation.validate(snapshot)
	if result.isValid and result.normalizedConfig ~= nil then
		return copyConfig(result.normalizedConfig)
	end
	return nil
end

function AppController.start(view: any): ()
	local remote = getRemoteInstance()
	local currentConfig: { [string]: any }? = nil
	local lastGeneratedConfig: { [string]: any }? = nil
	local requestPending = false

	local function showScreen(screenId: string): ()
		view.setActiveScreen(screenId)
	end

	local function setBusy(busy: boolean): ()
		requestPending = busy
		view.setConfigurationLoading(busy)
	end

	local function reportFailure(message: string, errors: { any }?): ()
		if currentConfig ~= nil then
			view.setConfigurationState(currentConfig)
		end
		view.setConfigurationErrors(errors)
		view.setStatusMessage(message, true)
	end

	local function regenerateVisualisation(config: { [string]: any }, successPrefix: string): boolean
		local ok, result = pcall(function(): any
			return FarmBuilder.build(config)
		end)
		if not ok or type(result) ~= "table" or result.isValid ~= true or result.model == nil or result.metadata == nil then
			local message = "Visual generation rejected — last valid scene retained."
			if ok and type(result) == "table" and type(result.errors) == "table" then
				for _, err in ipairs(result.errors) do
					if type(err) == "table" and type(err.message) == "string" then
						message ..= " " .. err.message
						break
					end
				end
			end
			view.setStatusMessage(message, true)
			return false
		end

		local generatedSnapshot = copyConfig(config)
		local installOk, installResult = pcall(function(): any
			return view.setVisualisationFarm(result.model, result.metadata, generatedSnapshot)
		end)
		if not installOk or installResult ~= true then
			pcall(function(): ()
				result.model:Destroy()
			end)
			local message = "Visual generation rejected — last valid scene retained."
			if not installOk and type(installResult) == "string" and installResult ~= "" then
				message ..= " " .. installResult
			end
			view.setStatusMessage(message, true)
			return false
		end

		lastGeneratedConfig = generatedSnapshot
		local metadata = result.metadata
		view.setStatusMessage(
			string.format(
				"%s Layout: %s · logical panels: %s · visual representations: %s.",
				successPrefix,
				tostring(metadata.layoutType),
				tostring(metadata.logicalPanelCount),
				tostring(metadata.visualRepresentationCount)
			),
			false
		)
		return true
	end

	local function loadConfiguration(): ()
		if requestPending then
			return
		end
		setBusy(true)
		view.clearConfigurationErrors()
		view.setStatusMessage("Loading configuration...", false)
		if remote == nil then
			remote = getRemoteInstance()
		end
		local ok, response = invokeRemote(remote, { action = ConfigRemote.Actions.Get })
		setBusy(false)
		if ok and response.success == true then
			local snapshot = validateSnapshot(response.config)
			if snapshot ~= nil then
				currentConfig = snapshot
				view.setConfigurationState(snapshot)
				view.clearConfigurationErrors()
				regenerateVisualisation(snapshot, if type(response.message) == "string" then response.message else "Configuration loaded.")
				return
			end
			reportFailure("Configuration service returned an invalid configuration snapshot.", nil)
			return
		end
		local message = if ok and type(response.message) == "string" then response.message else "Configuration service is unavailable."
		reportFailure("Unable to load configuration. " .. message, nil)
	end

	local function handleFieldSubmit(fieldId: string, rawValue: any): ()
		if requestPending or currentConfig == nil then
			return
		end
		local fields: any = PhysicalConfig.Fields
		local field = fields[fieldId]
		if field == nil then
			return
		end
		local candidate = copyConfig(currentConfig)
		if field.valueType == "integer" or field.valueType == "number" then
			if type(rawValue) == "string" then
				local parsed = tonumber(rawValue)
				candidate[fieldId] = if parsed ~= nil then parsed else rawValue
			else
				candidate[fieldId] = rawValue
			end
		else
			candidate[fieldId] = rawValue
		end

		local localResult = Validation.validate(candidate)
		if not localResult.isValid or localResult.normalizedConfig == nil then
			reportFailure("Input rejected — saved configuration unchanged.", localResult.errors)
			return
		end

		setBusy(true)
		view.clearConfigurationErrors()
		view.setStatusMessage("Saving configuration...", false)
		local ok, response = invokeRemote(remote, {
			action = ConfigRemote.Actions.UpdateField,
			field = fieldId,
			value = candidate[fieldId],
		})
		setBusy(false)
		if ok and response.success == true then
			local snapshot = validateSnapshot(response.config)
			if snapshot ~= nil then
				currentConfig = snapshot
				view.setConfigurationState(snapshot)
				view.clearConfigurationErrors()
				regenerateVisualisation(snapshot, if type(response.message) == "string" then response.message else "Configuration updated.")
				return
			end
			reportFailure("Configuration service returned an invalid configuration snapshot.", nil)
			return
		end
		local errors = if ok and type(response.errors) == "table" then response.errors else nil
		local message = if ok and type(response.message) == "string" then response.message else "Configuration update failed."
		reportFailure(message, errors)
	end

	local function handleReset(): ()
		if requestPending or currentConfig == nil then
			return
		end
		setBusy(true)
		view.clearConfigurationErrors()
		view.setStatusMessage("Resetting configuration...", false)
		if remote == nil then
			remote = getRemoteInstance()
		end
		local ok, response = invokeRemote(remote, { action = ConfigRemote.Actions.Reset })
		setBusy(false)
		if ok and response.success == true then
			local snapshot = validateSnapshot(response.config)
			if snapshot ~= nil then
				currentConfig = snapshot
				view.setConfigurationState(snapshot)
				view.clearConfigurationErrors()
				regenerateVisualisation(snapshot, if type(response.message) == "string" then response.message else "Configuration reset to defaults.")
				return
			end
			reportFailure("Configuration service returned an invalid configuration snapshot.", nil)
			return
		end
		local errors = if ok and type(response.errors) == "table" then response.errors else nil
		local message = if ok and type(response.message) == "string" then response.message else "Configuration reset failed."
		reportFailure(message, errors)
	end

	view.setConfigurationHandlers({
		onFieldSubmit = handleFieldSubmit,
		onReset = handleReset,
		onReload = loadConfiguration,
	})

	view.setHandlers({
		onNavigate = function(screenId: string): ()
			showScreen(screenId)
		end,
		onGenerate = function(): ()
			if currentConfig == nil then
				view.setStatusMessage("Configuration is not loaded; cannot generate visualisation.", true)
				return
			end
			regenerateVisualisation(currentConfig, "Visualisation regenerated.")
		end,
	})

	showScreen(Contract.Screens.Configuration)
	loadConfiguration()
end

return table.freeze(AppController)
