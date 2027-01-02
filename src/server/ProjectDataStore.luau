--!strict

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProjectRemote = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProjectRemote"))

local ProjectDataStore = {}

ProjectDataStore.DataStoreName = "MySolarProjects_v1"
ProjectDataStore.KeyPrefix = "user_"
ProjectDataStore.SchemaVersion = 1

ProjectDataStore.DefaultRetryPolicy = table.freeze({
	MaxAttempts = 3,
	BaseDelay = 0.25,
	MaxDelay = 2.0,
})

function ProjectDataStore.userKey(userId: number): string
	return string.format("%s%d", ProjectDataStore.KeyPrefix, userId)
end

function ProjectDataStore.getStore(): any?
	local ok, store = pcall(function(): any
		return DataStoreService:GetDataStore(ProjectDataStore.DataStoreName)
	end)
	if ok then
		return store
	end
	return nil
end

function ProjectDataStore.isThrottledError(errorText: string): boolean
	local text = string.lower(errorText)
	return string.find(text, "throttl", 1, true) ~= nil
		or string.find(text, "429", 1, true) ~= nil
		or string.find(text, "too many requests", 1, true) ~= nil
		or string.find(text, "rate limit", 1, true) ~= nil
end

function ProjectDataStore.isTransientError(errorText: string): boolean
	if ProjectDataStore.isThrottledError(errorText) then
		return true
	end
	local text = string.lower(errorText)
	return string.find(text, "timeout", 1, true) ~= nil
		or string.find(text, "timed out", 1, true) ~= nil
		or string.find(text, "temporarily", 1, true) ~= nil
		or string.find(text, "try again", 1, true) ~= nil
		or string.find(text, "502", 1, true) ~= nil
		or string.find(text, "503", 1, true) ~= nil
		or string.find(text, "504", 1, true) ~= nil
end

local function getPolicyNumber(policy: any, key: string, fallback: number): number
	if type(policy) == "table" and type(policy[key]) == "number" then
		return policy[key]
	end
	return fallback
end

function ProjectDataStore.readCollection(store: any, key: string, retryPolicy: any?): any
	if store == nil then
		return {
			success = false,
			code = ProjectRemote.ResultCodes.StorageUnavailable,
		}
	end

	local defaults = ProjectDataStore.DefaultRetryPolicy
	local maxAttempts = math.max(1, math.floor(getPolicyNumber(retryPolicy, "MaxAttempts", defaults.MaxAttempts)))
	local baseDelay = math.max(0, getPolicyNumber(retryPolicy, "BaseDelay", defaults.BaseDelay))
	local maxDelay = math.max(baseDelay, getPolicyNumber(retryPolicy, "MaxDelay", defaults.MaxDelay))
	local lastErrorText = ""

	for attempt = 1, maxAttempts do
		local ok, result = pcall(function(): any
			return store:GetAsync(key)
		end)
		if ok then
			return {
				success = true,
				code = ProjectRemote.ResultCodes.Success,
				collection = result,
			}
		end

		lastErrorText = string.lower(tostring(result))
		if attempt >= maxAttempts or not ProjectDataStore.isTransientError(lastErrorText) then
			break
		end

		local delay = math.min(maxDelay, baseDelay * (2 ^ (attempt - 1)))
		if delay > 0 then
			local jitter = 0.5 + math.random() * 0.5
			task.wait(delay * jitter)
		end
	end

	return {
		success = false,
		code = if ProjectDataStore.isThrottledError(lastErrorText)
			then ProjectRemote.ResultCodes.Throttled
			else ProjectRemote.ResultCodes.StorageUnavailable,
		errorText = lastErrorText,
	}
end

function ProjectDataStore.updateCollection(store: any, key: string, transform: (any) -> any?): any
	if store == nil then
		return {
			success = false,
			code = ProjectRemote.ResultCodes.StorageUnavailable,
		}
	end

	local ok, result = pcall(function(): any
		return store:UpdateAsync(key, transform)
	end)
	if not ok then
		return {
			success = false,
			code = ProjectRemote.ResultCodes.OutcomeUnconfirmed,
			errorText = string.lower(tostring(result)),
		}
	end

	return {
		success = true,
		code = ProjectRemote.ResultCodes.Success,
		collection = result,
	}
end

return table.freeze(ProjectDataStore)
