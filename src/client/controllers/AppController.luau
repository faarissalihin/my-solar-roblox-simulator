--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Contract = require(Shared:WaitForChild("Contract"))
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local Validation = require(Shared:WaitForChild("Validation"))
local ConfigRemote = require(Shared:WaitForChild("ConfigRemote"))
local ProjectRemote = require(Shared:WaitForChild("ProjectRemote"))
local FarmBuilder = require(script.Parent.Parent:WaitForChild("FarmBuilder"))

local AppController = {}

local function copyConfig(config: { [string]: any }): { [string]: any }
	local copy: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		copy[fieldId] = config[fieldId]
	end
	return copy
end

local function getRemoteInstance(instanceName: string): any
	local existing = ReplicatedStorage:FindFirstChild(instanceName)
	if existing ~= nil then
		return existing
	end
	local ok, remote = pcall(function(): any
		return ReplicatedStorage:WaitForChild(instanceName, 10)
	end)
	if ok then
		return remote
	end
	return nil
end

local function invokeRemote(remote: any, request: any, serviceLabel: string): (boolean, any)
	if remote == nil then
		return false, { success = false, message = serviceLabel .. " service is unavailable." }
	end
	local ok, response = pcall(function(): any
		return remote:InvokeServer(request)
	end)
	if not ok then
		return false, { success = false, message = serviceLabel .. " request failed." }
	end
	if type(response) ~= "table" then
		return false, { success = false, message = serviceLabel .. " service returned an invalid response." }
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

local function parseProjectList(data: any): { any }?
	if type(data) ~= "table" or type(data.projects) ~= "table" then
		return nil
	end
	local rawProjects = data.projects
	local count = 0
	for key in pairs(rawProjects) do
		if type(key) ~= "number" or key < 1 or math.floor(key) ~= key then
			return nil
		end
		count += 1
	end
	if count > ProjectRemote.MaxProjects then
		return nil
	end

	local projects: { any } = {}
	for index = 1, count do
		local item = rawget(rawProjects, index)
		if
			type(item) ~= "table"
			or type(rawget(item, "projectId")) ~= "string"
			or type(rawget(item, "projectName")) ~= "string"
			or type(rawget(item, "createdAt")) ~= "number"
			or type(rawget(item, "updatedAt")) ~= "number"
		then
			return nil
		end
		projects[index] = {
			projectId = rawget(item, "projectId"),
			projectName = rawget(item, "projectName"),
			createdAt = rawget(item, "createdAt"),
			updatedAt = rawget(item, "updatedAt"),
		}
	end
	return projects
end

local function getDuplicateConflict(response: any): (string?, string?)
	if type(response) ~= "table" or type(response.data) ~= "table" then
		return nil, nil
	end
	local projectId = rawget(response.data, "projectId")
	local projectName = rawget(response.data, "projectName")
	if type(projectId) == "string" and type(projectName) == "string" then
		return projectId, projectName
	end
	return nil, nil
end

function AppController.start(view: any, options: any?): ()
	local opts: any = options or {}
	local remote = opts.configRemote
	local projectRemote = opts.projectRemote
	local farmBuilder = opts.farmBuilder or FarmBuilder
	local currentConfig: { [string]: any }? = nil
	local lastGeneratedConfig: { [string]: any }? = nil
	local requestPending = false
	local requestCounter = 0

	local function nextRequestId(prefix: string): string
		requestCounter += 1
		return string.format("%s-%d", prefix, requestCounter)
	end

	local function showScreen(screenId: string): ()
		view.setActiveScreen(screenId)
	end

	local function setBusy(busy: boolean): ()
		requestPending = busy
		view.setConfigurationLoading(busy)
	end

	local function beginProjectRequest(): ()
		requestPending = true
		view.setConfigurationLoading(true)
		view.setProjectLoading(true)
		view.clearProjectConfirmations()
	end

	local function endProjectRequest(): ()
		requestPending = false
		view.setConfigurationLoading(false)
		view.setProjectLoading(false)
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
			return farmBuilder.build(config)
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
			remote = getRemoteInstance(ConfigRemote.InstanceName)
		end
		local ok, response = invokeRemote(remote, { action = ConfigRemote.Actions.Get }, "Configuration")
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
		}, "Configuration")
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
			remote = getRemoteInstance(ConfigRemote.InstanceName)
		end
		local ok, response = invokeRemote(remote, { action = ConfigRemote.Actions.Reset }, "Configuration")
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

	local function refreshProjects(completionMessage: string?): ()
		if requestPending then
			return
		end
		requestPending = true
		view.setConfigurationLoading(true)
		view.setProjectLoading(true)
		view.clearProjectConfirmations()
		view.setProjectStatus("Loading saved projects...", false)
		if projectRemote == nil then
			projectRemote = getRemoteInstance(ProjectRemote.InstanceName)
		end
		local ok, response = invokeRemote(projectRemote, {
			action = ProjectRemote.Actions.List,
			requestId = nextRequestId("project-list"),
			payload = {},
		}, "Saved-project")
		requestPending = false
		view.setConfigurationLoading(false)
		view.setProjectLoading(false)

		if ok and response.success == true then
			local projects = parseProjectList(response.data)
			if projects ~= nil then
				view.setProjects(projects)
				view.setProjectStatus(completionMessage or "Saved projects loaded.", false)
				return
			end
			local invalidMessage = "Saved-project service returned an invalid project list."
			view.setProjectListError(invalidMessage)
			view.setStatusMessage(invalidMessage, true)
			return
		end

		local message = if ok and type(response.message) == "string" and response.message ~= ""
			then response.message
			else "Unable to access saved projects."
		view.setProjectListError(message)
		if completionMessage == nil then
			view.setStatusMessage(message, true)
		end
	end

	local function handleProjectRefresh(): ()
		if requestPending then
			return
		end
		refreshProjects("Saved projects loaded.")
	end

	local function handleProjectSave(rawName: any, replaceProjectId: any): ()
		if requestPending or currentConfig == nil then
			return
		end
		beginProjectRequest()
		view.setProjectStatus("Saving project...", false)
		if projectRemote == nil then
			projectRemote = getRemoteInstance(ProjectRemote.InstanceName)
		end
		local payload: any = { projectName = rawName }
		if replaceProjectId ~= nil then
			payload.replaceProjectId = replaceProjectId
		end
		local ok, response = invokeRemote(projectRemote, {
			action = ProjectRemote.Actions.Save,
			requestId = nextRequestId("project-save"),
			payload = payload,
		}, "Saved-project")
		endProjectRequest()

		if ok and response.success == true then
			view.setStatusMessage("Project saved.", false)
			refreshProjects("Project saved.")
			return
		end
		if ok and response.code == ProjectRemote.ResultCodes.DuplicateName then
			local existingId, existingName = getDuplicateConflict(response)
			if existingId ~= nil and existingName ~= nil then
				local message = "Project name already exists. Confirm replacement or cancel."
				view.setProjectStatus(message, true)
				view.setStatusMessage(message, true)
				view.showReplaceConfirmation(rawName, existingId, existingName)
				return
			end
		end
		local message = if ok and type(response.message) == "string" and response.message ~= ""
			then response.message
			else "Unable to save project."
		view.setProjectStatus(message, true)
		view.setStatusMessage(message, true)
	end

	local function handleProjectLoad(projectId: any): ()
		if requestPending or currentConfig == nil then
			return
		end
		beginProjectRequest()
		view.setProjectStatus("Loading project...", false)
		if projectRemote == nil then
			projectRemote = getRemoteInstance(ProjectRemote.InstanceName)
		end
		local ok, response = invokeRemote(projectRemote, {
			action = ProjectRemote.Actions.Load,
			requestId = nextRequestId("project-load"),
			payload = { projectId = projectId },
		}, "Saved-project")
		endProjectRequest()

		if ok and response.success == true then
			local data = response.data
			local snapshot = if type(data) == "table" and rawget(data, "projectId") == projectId
				then validateSnapshot(rawget(data, "config"))
				else nil
			if snapshot == nil then
				local invalidMessage = "Saved-project service returned an invalid configuration snapshot."
				view.setProjectStatus(invalidMessage, true)
				view.setStatusMessage(invalidMessage, true)
				return
			end
			currentConfig = snapshot
			view.setConfigurationState(snapshot)
			view.clearConfigurationErrors()
			view.setProjectStatus("Project loaded.", false)
			view.setStatusMessage("Project loaded. Select Generate Solar Farm to update the visualisation.", false)
			return
		end
		local message = if ok and type(response.message) == "string" and response.message ~= ""
			then response.message
			else "Unable to load project."
		view.setProjectStatus(message, true)
		view.setStatusMessage(message, true)
	end

	local function handleProjectDelete(projectId: any): ()
		if requestPending or currentConfig == nil then
			return
		end
		beginProjectRequest()
		view.setProjectStatus("Deleting project...", false)
		if projectRemote == nil then
			projectRemote = getRemoteInstance(ProjectRemote.InstanceName)
		end
		local ok, response = invokeRemote(projectRemote, {
			action = ProjectRemote.Actions.Delete,
			requestId = nextRequestId("project-delete"),
			payload = { projectId = projectId },
		}, "Saved-project")
		endProjectRequest()

		if ok and response.success == true then
			view.setStatusMessage("Project deleted.", false)
			refreshProjects("Project deleted.")
			return
		end
		local message = if ok and type(response.message) == "string" and response.message ~= ""
			then response.message
			else "Unable to delete project."
		view.setProjectStatus(message, true)
		view.setStatusMessage(message, true)
	end

	view.setConfigurationHandlers({
		onFieldSubmit = handleFieldSubmit,
		onReset = handleReset,
		onReload = loadConfiguration,
		onProjectSave = handleProjectSave,
		onProjectRefresh = handleProjectRefresh,
		onProjectLoad = handleProjectLoad,
		onProjectDelete = handleProjectDelete,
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
	refreshProjects()
end

return table.freeze(AppController)
