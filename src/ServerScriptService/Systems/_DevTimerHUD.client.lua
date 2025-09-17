-- TEMP: minimal on-screen label + event listeners
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Shared.Remotes.RemoteIndex)

-- quick label
local gui = Instance.new("ScreenGui")
gui.Name = "_DevTimerHUD"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Size = UDim2.fromOffset(280, 50)
label.Position = UDim2.fromScale(0.5, 0.1)
label.AnchorPoint = Vector2.new(0.5, 0.5)
label.BackgroundTransparency = 0.3
label.TextScaled = true
label.Text = "Waiting for ticks..."
label.Parent = gui

-- listeners
if Remotes and Remotes.Events then
	if Remotes.Events.TimerTick then
		Remotes.Events.TimerTick.OnClientEvent:Connect(function(secondsRemaining)
			label.Text = ("Time: %ss"):format(secondsRemaining)
			label.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		end)
	end
	if Remotes.Events.TimerLow then
		Remotes.Events.TimerLow.OnClientEvent:Connect(function()
			label.Text = label.Text .. "  (LOW)"
			label.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
		end)
	end
	if Remotes.Events.TimerExpired then
		Remotes.Events.TimerExpired.OnClientEvent:Connect(function()
			label.Text = "TIME EXPIRED"
			label.BackgroundColor3 = Color3.fromRGB(130, 0, 0)
		end)
	end
end
