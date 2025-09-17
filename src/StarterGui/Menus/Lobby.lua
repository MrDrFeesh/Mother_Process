-- StarterGui/Menus/Lobby.lua
-- Minimal status banner that mirrors ReplicatedStorage.Match.Status

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Build a lightweight UI
local screen = Instance.new("ScreenGui")
screen.Name = "LobbyStatusGui"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local holder = Instance.new("Frame")
holder.Name = "Holder"
holder.AnchorPoint = Vector2.new(0.5, 0)
holder.Position = UDim2.new(0.5, 0, 0, 20)
holder.Size = UDim2.new(0, 480, 0, 60)
holder.BackgroundTransparency = 0.25
holder.Parent = screen

local text = Instance.new("TextLabel")
text.Name = "Status"
text.Size = UDim2.new(1, -20, 1, -20)
text.Position = UDim2.new(0, 10, 0, 10)
text.BackgroundTransparency = 1
text.TextScaled = true
text.Font = Enum.Font.GothamBold
text.Parent = holder

-- Colors (no strings, real Color3)
holder.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
text.TextColor3 = Color3.fromRGB(240, 240, 240)

-- Hook into replicated status
local match = ReplicatedStorage:WaitForChild("Match")
local status = match:WaitForChild("Status")

local function update()
	text.Text = status.Value
	-- show during Lobby/Starting; hide during InMatch/Ending
	local v = status.Value
	local show = (v:find("Waiting") or v:find("Starting") or v == "Lobby") ~= nil
	holder.Visible = show
end

status:GetPropertyChangedSignal("Value"):Connect(update)
update()

-- Also hide when MatchStarted arrives (belt & suspenders)
local Remotes = require(ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("RemoteIndex"))
Remotes.Events.MatchStarted.OnClientEvent:Connect(function()
	holder.Visible = false
end)
