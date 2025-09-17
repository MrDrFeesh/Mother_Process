-- ServerScriptService/Services/MatchService.lua
-- DEBUG-VERBOSE: logs every phase transition and decision

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function log(...) print("[MatchService]", ...) end
local function warnlog(...) warn("[MatchService]", ...) end

-- Warm up remotes
local Remotes = require(ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RemoteIndex"))

local MatchService = {}

-- Config (will move to Shared/Config later)
local MIN_PLAYERS = 1            -- 1 Killer + 2 Survivors
local LOBBY_COUNTDOWN = 3        -- seconds
local ROUND_SECONDS = 20         -- shorten for testing

-- ======= State =======
local state = {
	phase = "Lobby",             -- Lobby | Starting | InMatch | Ending
	countdownRunning = false,
	currentMatch = nil,          -- { killerUserId, survivorUserIds = {}, startedAt }
}

-- Ensure ReplicatedStorage.Match/Status exists
local matchFolder = ReplicatedStorage:FindFirstChild("Match")
if not matchFolder then
	matchFolder = Instance.new("Folder")
	matchFolder.Name = "Match"
	matchFolder.Parent = ReplicatedStorage
	log("Created ReplicatedStorage.Match folder")
else
	log("Found existing ReplicatedStorage.Match folder")
end

local statusValue = matchFolder:FindFirstChild("Status")
if not statusValue then
	statusValue = Instance.new("StringValue")
	statusValue.Name = "Status"
	statusValue.Parent = matchFolder
	log("Created Match.Status StringValue")
end
statusValue.Value = "Lobby"

-- ======= Utils =======
local function broadcastStatus(text)
	statusValue.Value = text
	log("Status ->", text)
end

local function shuffle(list)
	local t = table.clone(list)
	for i = #t, 2, -1 do
		local j = math.random(i)
		t[i], t[j] = t[j], t[i]
	end
	return t
end

-- ======= API =======
function MatchService.assignTeams(playersNow: {Player})
	assert(#playersNow >= 1, "No players to assign")
	local order = shuffle(playersNow)
	local killer = order[1]
	local survivors = {}
	for i = 2, #order do table.insert(survivors, order[i]) end
	log("Assigned teams -> Killer:", killer and killer.Name or "nil", "Survivors:", (#survivors))
	return killer, survivors
end

function MatchService.startMatch(playersNow: {Player})
	log("startMatch() called. phase =", state.phase, "players =", #playersNow)
	if state.phase ~= "Starting" and state.phase ~= "Lobby" then
		warnlog("startMatch ignored; invalid phase:", state.phase)
		return
	end

	state.phase = "InMatch"
	local killer, survivors = MatchService.assignTeams(playersNow)

	local payload = {
		killerUserId = killer.UserId,
		survivorUserIds = {},
		roundSeconds = ROUND_SECONDS,
		serverTime = os.time(),
	}
	for _, p in ipairs(survivors) do table.insert(payload.survivorUserIds, p.UserId) end

	state.currentMatch = {
		killerUserId = payload.killerUserId,
		survivorUserIds = payload.survivorUserIds,
		startedAt = os.time(),
	}

	log("Firing MatchStarted to clients. KillerUserId =", payload.killerUserId, "Survivors =", #payload.survivorUserIds)
	Remotes.Events.MatchStarted:FireAllClients(payload)
	broadcastStatus("InMatch")

	-- Auto end after timer (for testing)
	task.delay(ROUND_SECONDS, function()
		if state.phase == "InMatch" then
			log("Auto end after timer reached")
			MatchService.endMatch({ result = "TimeUp" })
		end
	end)
end

function MatchService.endMatch(info: {result: string}? )
	log("endMatch() called. phase =", state.phase, "result =", info and info.result)
	if state.phase ~= "InMatch" then
		warnlog("endMatch ignored; not in InMatch phase")
		return
	end

	state.phase = "Ending"
	Remotes.Events.MatchEnded:FireAllClients({
		result = info and info.result or "Unknown",
		endedAt = os.time(),
	})
	broadcastStatus("Ending")

	state.currentMatch = nil

	task.delay(2, function()
		state.phase = "Lobby"
		broadcastStatus("Lobby")
		log("Back to Lobby")
		MatchService._maybeBeginCountdown()
	end)
end

function MatchService._maybeBeginCountdown()
	log("_maybeBeginCountdown() phase =", state.phase, "countdownRunning =", state.countdownRunning)
	if state.phase ~= "Lobby" or state.countdownRunning then
		broadcastStatus(("Waiting (%d/%d)"):format(#Players:GetPlayers(), MIN_PLAYERS))
		return
	end

	local playersNow = Players:GetPlayers()
	log("Players in lobby:", #playersNow)
	if #playersNow >= MIN_PLAYERS then
		state.phase = "Starting"
		state.countdownRunning = true
		log("Threshold met. Starting countdown:", LOBBY_COUNTDOWN, "seconds")

		for i = LOBBY_COUNTDOWN, 1, -1 do
			broadcastStatus(("Starting in %d"):format(i))
			task.wait(1)
			if state.phase ~= "Starting" then
				warnlog("Countdown aborted; phase changed to", state.phase)
				state.countdownRunning = false
				return
			end
		end

		state.countdownRunning = false
		MatchService.startMatch(Players:GetPlayers())
	else
		broadcastStatus(("Waiting (%d/%d)"):format(#playersNow, MIN_PLAYERS))
		log("Not enough players.")
	end
end

-- ======= Wiring =======
Players.PlayerAdded:Connect(function(p)
	log("PlayerAdded:", p.Name, "Total:", #Players:GetPlayers())
	if state.phase == "Lobby" or state.phase == "Starting" then
		MatchService._maybeBeginCountdown()
	end
end)

Players.PlayerRemoving:Connect(function(p)
	log("PlayerRemoving:", p.Name, "Remaining:", #Players:GetPlayers() - 1)
	if state.phase == "Starting" then
		local remaining = #Players:GetPlayers() - 1
		if remaining < MIN_PLAYERS then
			warnlog("Dropping below min during countdown. Back to Lobby.")
			state.phase = "Lobby"
			state.countdownRunning = false
			broadcastStatus(("Waiting (%d/%d)"):format(remaining, MIN_PLAYERS))
		end
	end
end)

log("Loaded. Initial phase:", state.phase)
broadcastStatus("Lobby")

return MatchService
