--!strict

local ProjectRemote = {}

ProjectRemote.InstanceName = "ProjectRemote"

ProjectRemote.MaxProjects = 20
ProjectRemote.MaxProjectNameLength = 40

ProjectRemote.Actions = table.freeze({
	Save = "Save",
	List = "List",
	Load = "Load",
	Delete = "Delete",
})

ProjectRemote.ResultCodes = table.freeze({
	Success = "SUCCESS",
	InvalidRequest = "INVALID_REQUEST",
	InvalidPlayer = "INVALID_PLAYER",
	InvalidName = "INVALID_NAME",
	InvalidConfiguration = "INVALID_CONFIGURATION",
	ProjectLimitReached = "PROJECT_LIMIT_REACHED",
	DuplicateName = "DUPLICATE_NAME",
	ReplacementRequired = "REPLACEMENT_REQUIRED",
	ProjectNotFound = "PROJECT_NOT_FOUND",
	IncompatibleData = "INCOMPATIBLE_DATA",
	StorageUnavailable = "STORAGE_UNAVAILABLE",
	Throttled = "THROTTLED",
	OutcomeUnconfirmed = "OUTCOME_UNCONFIRMED",
})

return table.freeze(ProjectRemote)
