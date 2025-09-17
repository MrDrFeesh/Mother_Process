-- TEMP: boots TimerService so you can see ticks immediately in playtest
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimerService = require(script.Parent:WaitForChild("TimerService"))
local Balance = require(ReplicatedStorage.Shared.Config.Balance)

local timer = TimerService.new()
timer:init(30)         -- fast test: 30s round
timer:start()

-- Optional helpers for the Command Bar during playtest:
-- game.ServerStorage.Timer = timer  -- uncomment if you want to poke it from the Command Bar
