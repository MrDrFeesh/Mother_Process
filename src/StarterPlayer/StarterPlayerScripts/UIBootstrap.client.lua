--!strict
-- UIBootstrap.client.lua — Day 1 HUD smoke test (single entrypoint)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

-- Wait for PlayerGui robustly (Studio can be weird on first frame)
local function waitForPlayerGui(player: Player, timeout: number?): PlayerGui
	local t0 = os.clock()
	repeat
		local pg = player:FindFirstChildOfClass("PlayerGui") :: PlayerGui?
		if pg then return pg end
		player.ChildAdded:Wait()
		if timeout and (os.clock() - t0) > timeout then break end
	until false
	return player:WaitForChild("PlayerGui") :: PlayerGui
end

local pg = waitForPlayerGui(lp, 5)

-- Always create (or re-use) a single HUD ScreenGui
local hud = pg:FindFirstChild("HUD")
if not hud then
	hud = Instance.new("ScreenGui")
	hud.Name = "HUD"
	hud.IgnoreGuiInset = true
	hud.ResetOnSpawn = false
	hud.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	hud.Parent = pg
end
-- Defensive: ensure types for Luau
local HUD = hud :: ScreenGui

----------------------------------------------------------------
-- Health/Stamina bars (top-left)
----------------------------------------------------------------
local root = Instance.new("Frame")
root.Name = "Bars"
root.AnchorPoint = Vector2.new(0, 0)
root.Position = UDim2.fromOffset(20, 20)
root.Size = UDim2.fromOffset(280, 64)
root.BackgroundTransparency = 1
root.Parent = HUD

local function makeBar(name: string, y: number, color: Color3)
	local bg = Instance.new("Frame")
	bg.Name = name .. "BG"
	bg.Position = UDim2.fromOffset(0, y)
	bg.Size = UDim2.new(0, 280, 0, 24)
	bg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	bg.BorderSizePixel = 0
	bg.Parent = root

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 6)
	uiCorner.Parent = bg

	local fill = Instance.new("Frame")
	fill.Name = name .. "Fill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = bg

	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0, 6)
	uiCorner2.Parent = fill

	local label = Instance.new("TextLabel")
	label.Name = name .. "Label"
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(8, 0)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.Font.Gotham
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(240, 240, 240)
	label.Text = name
	label.Parent = bg

	return fill
end

local healthFill = makeBar("HEALTH", 0, Color3.fromRGB(200, 70, 70))
local staminaFill = makeBar("STAMINA", 36, Color3.fromRGB(70, 160, 220))

----------------------------------------------------------------
-- Terror overlay (fullscreen pulse)
----------------------------------------------------------------
local overlay = Instance.new("Frame")
overlay.Name = "TerrorOverlay"
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.fromRGB(200, 25, 25)
overlay.BorderSizePixel = 0
overlay.BackgroundTransparency = 1
overlay.ZIndex = 50
overlay.Parent = HUD

local uiStroke = Instance.new("UIStroke")
uiStroke.Thickness = 4
uiStroke.Color = Color3.fromRGB(255, 80, 80)
uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
uiStroke.Transparency = 1
uiStroke.Parent = overlay

----------------------------------------------------------------
-- Self-animate so you can see it working
----------------------------------------------------------------
local t = 0
RunService.RenderStepped:Connect(function(dt)
	t += dt
	-- 0.35..1.0 wave for health
	local hp = 0.675 + 0.325 * math.sin(t * 1.0)
	-- 0..1 abs wave for stamina
	local st = 0.50 + 0.50 * math.abs(math.sin(t * 1.8))
	healthFill.Size = UDim2.new(hp, 0, 1, 0)
	staminaFill.Size = UDim2.new(st, 0, 1, 0)

	local pulse = (math.sin(t * 2.2) + 1) * 0.5 -- 0..1
	local alpha = 0.6 + (1 - pulse) * 0.3      -- 0.6..0.9
	overlay.BackgroundTransparency = alpha
	uiStroke.Transparency = math.clamp(alpha + 0.05, 0, 1)
end)
