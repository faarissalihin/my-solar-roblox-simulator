--!strict
-- Call require(...).run() manually in Roblox Studio client context; this module does not auto-run.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local PhysicalConfig = require(Shared:WaitForChild("PhysicalConfig"))
local AppController = require(script.Parent:WaitForChild("AppController"))

local AppControllerSelfCheck = {}

local function copyDefaults(): { [string]: any }
	local config: { [string]: any } = {}
	for _, fieldId in ipairs(PhysicalConfig.FieldOrder) do
		config[fieldId] = PhysicalConfig.Defaults[fieldId]
	end
	return config
end

local function newFakeView(): any
	local view: any = {
		activeScreen = nil,
		configurationStates = {},
		projectList = nil,
		projectListError = nil,
		projectStatus = nil,
		projectStatusIsError = false,
		lastStatus = nil,
		lastStatusIsError = false,
		visualisationFarmCalls = 0,
		configurationLoading = false,
		projectLoading = false,
		confirmationsCleared = 0,
		replaceConfirmation = nil,
		deleteConfirmation = nil,
		configurationHandlers = nil,
		handlers = nil,
	}
	function view.setActiveScreen(screenId: string): ()
		view.activeScreen = screenId
	end
	function view.setConfigurationLoading(isLoading: boolean): ()
		view.configurationLoading = isLoading
	end
	function view.setProjectLoading(isLoading: boolean): ()
		view.projectLoading = isLoading
	end
	function view.setConfigurationState(config: { [string]: any }): ()
		table.insert(view.configurationStates, config)
	end
	function view.clearConfigurationErrors(): ()
		view.configurationErrors = nil
	end
	function view.setConfigurationErrors(errors: any): ()
		view.configurationErrors = errors
	end
	function view.setStatusMessage(message: string, isError: boolean?): ()
		view.lastStatus = message
		view.lastStatusIsError = isError == true
	end
	function view.setVisualisationFarm(_model: any, _metadata: any, _config: any): boolean
		view.visualisationFarmCalls += 1
		return true
	end
	function view.setConfigurationHandlers(handlers: any): ()
		view.configurationHandlers = handlers
	end
	function view.setHandlers(handlers: any): ()
		view.handlers = handlers
	end
	function view.setProjects(projects: { any }): ()
		view.projectList = projects
	end
	function view.setProjectListError(message: string): ()
		view.projectListError = message
		view.setProjectStatus(message, true)
	end
	function view.setProjectStatus(message: string, isError: boolean?): ()
		view.projectStatus = message
		view.projectStatusIsError = isError == true
	end
	function view.showReplaceConfirmation(projectName: string, existingProjectId: string, existingProjectName: string): ()
		view.replaceConfirmation = {
			projectName = projectName,
			projectId = existingProjectId,
			existingProjectName = existingProjectName,
		}
	end
	function view.showDeleteConfirmation(projectId: string, projectName: string): ()
		view.deleteConfirmation = {
			projectId = projectId,
			projectName = projectName,
		}
	end
	function view.clearProjectConfirmations(): ()
		view.confirmationsCleared += 1
		view.replaceConfirmation = nil
		view.deleteConfirmation = nil
	end
	return view
end

function AppControllerSelfCheck.run(): boolean
	local configRemote: any = {}
	function configRemote.InvokeServer(_self: any, request: any): any
		if request.action == "get" then
			return {
				success = true,
				code = "ok",
				message = "Configuration loaded.",
				revision = 0,
				config = copyDefaults(),
			}
		end
		return { success = false, code = "invalid_request", message = "Unexpected configuration request." }
	end

	local loadedConfig = copyDefaults()
	loadedConfig.panel_count = 600001
	loadedConfig.farm_layout = "land_fitted"

	local projects = {
		{ projectId = "project-1", projectName = "Saved Project", createdAt = 1, updatedAt = 1 },
	}
	local loadShouldFail = false
	local listCalls = 0
	local saveCalls = 0
	local projectRemote: any = {}
	function projectRemote.InvokeServer(_self: any, request: any): any
		if request.action == "List" then
			listCalls += 1
			return {
				success = true,
				code = "SUCCESS",
				requestId = request.requestId,
				data = { projects = projects },
			}
		end
		if request.action == "Load" then
			if loadShouldFail or request.payload.projectId ~= "project-1" then
				return {
					success = false,
					code = "PROJECT_NOT_FOUND",
					requestId = request.requestId,
					message = "Saved project was not found.",
				}
			end
			return {
				success = true,
				code = "SUCCESS",
				requestId = request.requestId,
				data = {
					projectId = "project-1",
					projectName = "Saved Project",
					config = loadedConfig,
				},
			}
		end
		if request.action == "Save" then
			saveCalls += 1
			if request.payload.replaceProjectId == nil and request.payload.projectName == "Duplicate" then
				return {
					success = false,
					code = "DUPLICATE_NAME",
					requestId = request.requestId,
					message = "A project with this name already exists.",
					data = { projectId = "project-1", projectName = "Saved Project" },
				}
			end
			return {
				success = true,
				code = "SUCCESS",
				requestId = request.requestId,
				data = { projectId = "project-new", projectName = request.payload.projectName },
			}
		end
		if request.action == "Delete" then
			return {
				success = true,
				code = "SUCCESS",
				requestId = request.requestId,
				data = { projectId = request.payload.projectId },
			}
		end
		return { success = false, code = "INVALID_REQUEST", requestId = request.requestId, message = "Unexpected." }
	end

	local buildCalls = 0
	local farmBuilder: any = {}
	function farmBuilder.build(_config: any): any
		buildCalls += 1
		return {
			isValid = true,
			errors = {},
			model = { Destroy = function(): () end },
			metadata = {
				layoutType = "rectangular",
				logicalPanelCount = 1,
				visualRepresentationCount = 1,
			},
		}
	end

	local view = newFakeView()
	AppController.start(view, {
		configRemote = configRemote,
		projectRemote = projectRemote,
		farmBuilder = farmBuilder,
	})

	assert(view.activeScreen == "Configuration", "initial screen mismatch")
	assert(buildCalls == 1, "initial configuration load should generate once")
	assert(view.visualisationFarmCalls == 1, "initial farm should be installed once")
	assert(view.projectList ~= nil and #view.projectList == 1, "initial project list not loaded")
	assert(listCalls == 1, "initial List request count")
	assert(view.configurationHandlers ~= nil and view.configurationHandlers.onProjectLoad ~= nil, "missing project load handler")

	-- Successful project load updates fields/current config but never regenerates or replaces the displayed farm.
	local stateCountBeforeLoad = #view.configurationStates
	local buildBeforeLoad = buildCalls
	local farmBeforeLoad = view.visualisationFarmCalls
	view.configurationHandlers.onProjectLoad("project-1")
	assert(#view.configurationStates == stateCountBeforeLoad + 1, "load did not update configuration state")
	local loadedState = view.configurationStates[#view.configurationStates]
	assert(loadedState.panel_count == 600001, "loaded config not applied to UI")
	assert(loadedState.farm_layout == "land_fitted", "loaded layout not applied to UI")
	assert(buildCalls == buildBeforeLoad, "project load must not call FarmBuilder")
	assert(view.visualisationFarmCalls == farmBeforeLoad, "project load must not replace displayed farm")
	assert(view.lastStatusIsError == false, "load success should not be error")
	assert(string.find(view.lastStatus, "Project loaded", 1, true) ~= nil, "load success status missing")
	assert(string.find(view.lastStatus, "Generate Solar Farm", 1, true) ~= nil, "load status must require explicit Generate")

	-- Failed project load preserves current configuration and displayed farm.
	local stateCountBeforeFailure = #view.configurationStates
	loadShouldFail = true
	view.configurationHandlers.onProjectLoad("project-1")
	assert(#view.configurationStates == stateCountBeforeFailure, "failed load must not update configuration state")
	assert(buildCalls == buildBeforeLoad, "failed load must not generate")
	assert(view.visualisationFarmCalls == farmBeforeLoad, "failed load must not replace displayed farm")
	assert(view.lastStatusIsError == true, "failed load should report error")
	assert(view.lastStatus == "Saved project was not found.", "failed load message mismatch")
	loadShouldFail = false

	-- Delete only affects the saved record; it does not alter configuration or displayed farm.
	local stateCountBeforeDelete = #view.configurationStates
	view.configurationHandlers.onProjectDelete("project-1")
	assert(#view.configurationStates == stateCountBeforeDelete, "delete must not alter configuration state")
	assert(buildCalls == buildBeforeLoad, "delete must not generate")
	assert(view.visualisationFarmCalls == farmBeforeLoad, "delete must not replace displayed farm")
	assert(view.lastStatus == "Project deleted.", "delete status mismatch")

	-- Duplicate Save requires confirmation and does not claim success.
	local stateCountBeforeDuplicate = #view.configurationStates
	view.configurationHandlers.onProjectSave("Duplicate", nil)
	assert(view.replaceConfirmation ~= nil, "duplicate save should show replacement confirmation")
	assert(view.replaceConfirmation.projectId == "project-1", "replacement confirmation id mismatch")
	assert(view.replaceConfirmation.projectName == "Duplicate", "replacement confirmation name mismatch")
	assert(view.replaceConfirmation.existingProjectName == "Saved Project", "replacement confirmation existing name")
	assert(#view.configurationStates == stateCountBeforeDuplicate, "duplicate save must not change config state")
	assert(buildCalls == buildBeforeLoad and view.visualisationFarmCalls == farmBeforeLoad, "duplicate save changed visual state")
	assert(view.lastStatusIsError == true, "duplicate save should not report success")

	-- Confirmed replacement Save updates list and retains visual state.
	view.configurationHandlers.onProjectSave("Duplicate", "project-1")
	assert(saveCalls == 2, "save call count mismatch")
	assert(view.lastStatus == "Project saved.", "save success status mismatch")
	assert(view.lastStatusIsError == false, "save success should not be error")
	assert(buildCalls == buildBeforeLoad, "save must not generate")
	assert(view.visualisationFarmCalls == farmBeforeLoad, "save must not replace displayed farm")
	assert(listCalls >= 3, "save should refresh project list")

	-- Generate remains explicit and uses loaded configuration.
	view.handlers.onGenerate()
	assert(buildCalls == buildBeforeLoad + 1, "explicit Generate did not regenerate")
	assert(view.visualisationFarmCalls == farmBeforeLoad + 1, "explicit Generate did not install farm")

	return true
end

return table.freeze(AppControllerSelfCheck)
