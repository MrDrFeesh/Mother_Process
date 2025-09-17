local Players = game:GetService("Players")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Create HUD ScreenGui
local screen = Instance.new("ScreenGui")
screen.Name = "HUD"
screen.ResetOnSpawn = false
screen.Parent = playerGui

-- Timer label
local label = Instance.new("TextLabel")
label.Name = "TimerLabel"
label.Size = UDim2.fromScale(0.2, 0.06)
label.Position = UDim2.fromScale(0.4, 0.02)
label.TextScaled = true
label.BackgroundTransparency = 1
label.Text = "00:00"
label.Parent = screen

-- Module API
local module = {}

function module.setTime(seconds: number)
	local minutes = math.floor(seconds / 60)
	local secs = seconds % 60
	label.Text = string.format("%02d:%02d", minutes, secs)
end

function module.setLow(isLow: boolean)
	label.TextColor3 = isLow and Color3.new(1, 0, 0) or Color3.new(1, 1, 1)
end

-- 🔹 Smoke test loop: countdown from 10
task.spawn(function()
	for t = 10, 0, -1 do
		module.setTime(t)
		if t <= 3 then module.setLow(true) else module.setLow(false) end
		task.wait(1)
	end
end)

return module
