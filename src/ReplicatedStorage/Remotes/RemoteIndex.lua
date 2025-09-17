-- ReplicatedStorage/Remotes/RemoteIndex.lua
-- DEBUG-VERBOSE: creates/reads remote folders + prints lifecycle info

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local function dprint(...)
	print("[RemoteIndex]", ...)
end

-- Ensure folders exist
local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotesFolder.Name = "Remotes"
remotesFolder.Parent = ReplicatedStorage

local eventsFolder = remotesFolder:FindFirstChild("Events") or Instance.new("Folder")
eventsFolder.Name = "Events"
eventsFolder.Parent = remotesFolder

local functionsFolder = remotesFolder:FindFirstChild("Functions") or Instance.new("Folder")
functionsFolder.Name = "Functions"
functionsFolder.Parent = remotesFolder

local function getOrCreate(className: string, container: Instance, name: string)
	local inst = container:FindFirstChild(name)
	if inst and inst:IsA(className) then
		dprint("Found", className, name)
		return inst
	end

	if RunService:IsServer() then
		inst = Instance.new(className)
		inst.Name = name
		inst.Parent = container
		dprint("Created", className, name, "on server")
	else
		dprint("Waiting for", className, name, "on client...")
		inst = container:WaitForChild(name, 10)
		assert(inst and inst:IsA(className), ("Remote %s of class %s not found"):format(name, className))
		dprint("Got", className, name, "on client")
	end

	return inst
end

local Events = {
	DamageEvent  = getOrCreate("RemoteEvent",  eventsFolder,   "DamageEvent"),
	AbilityCast  = getOrCreate("RemoteEvent",  eventsFolder,   "AbilityCast"),
	TerrorPing   = getOrCreate("RemoteEvent",  eventsFolder,   "TerrorPing"),
	MatchStarted = getOrCreate("RemoteEvent",  eventsFolder,   "MatchStarted"),
	MatchEnded   = getOrCreate("RemoteEvent",  eventsFolder,   "MatchEnded"),
}

local Functions = {
	RequestAbility = getOrCreate("RemoteFunction", functionsFolder, "RequestAbility"),
	RequestLoadout = getOrCreate("RemoteFunction", functionsFolder, "RequestLoadout"),
}

dprint("Initialized. (Events:", #eventsFolder:GetChildren(), "Functions:", #functionsFolder:GetChildren() .. ")")

return { Events = Events, Functions = Functions }
