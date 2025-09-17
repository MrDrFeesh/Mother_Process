print("[Init] Bootstrapping (should print on server).")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- Warm Remotes
local ok, err = pcall(function()
	require(ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RemoteIndex"))
end)
print("[Init] RemoteIndex require:", ok, err or "ok")

-- Load MatchService and kick lobby
local ok2, matchOrErr = pcall(function()
	return require(ServerScriptService.Services.MatchService)
end)
print("[Init] MatchService require:", ok2, matchOrErr or "ok")

if ok2 and matchOrErr and matchOrErr._maybeBeginCountdown then
	print("[Init] Calling _maybeBeginCountdown()")
	matchOrErr._maybeBeginCountdown()
else
	warn("[Init] MatchService missing or no _maybeBeginCountdown")
end
