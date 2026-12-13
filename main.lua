local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

local Config = {
    Aimbot = false,
    ESP = false,
    TeamCheck = true,
    WallCheck = true,
    FOV = 120,
    Smoothness = 0.2,
    TargetPart = "Head",
    AimKey = Enum.KeyCode.E, -- клавиша для ПК
    MobileAim = false,       -- для телефона
}

-- ===== ТВОЁ МЕНЮ =====
local GUI = Instance.new("ScreenGui")
GUI.Name = "MyMenu"
GUI.ResetOnSpawn = false
GUI.Parent = LP:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(260, 300)
Main.Position = UDim2.new(0.5, -130, 0.5, -150)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.Active = true
Main.Parent = GUI
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

-- Кнопка-переключатель (добавь свои по аналогии)
local function toggleButton(text, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 35)
    btn.Position = UDim2.fromOffset(10, 50 + (#Main:GetChildren() * 40))
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Parent = Main
    btn.Activated:Connect(function()
        Config[key] = not Config[key]
        btn.Text = text .. ": " .. (Config[key] and "ON" or "OFF")
        btn.BackgroundColor3 = Config[key] and Color3.fromRGB(180, 30, 40) or Color3.fromRGB(45, 45, 45)
    end)
end

toggleButton("Aimbot", "Aimbot")
toggleButton("ESP", "ESP")

-- ===== AIMBOT =====
local fovCircle = Drawing.new("Circle")
fovCircle.Visible = false
fovCircle.Thickness = 1
fovCircle.Color = Color3.fromRGB(200, 30, 30)

local function isVisible(char, part)
    if not Config.WallCheck then return true end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {char, Camera}
    params.FilterType = Enum.RaycastFilterType.Exclude
    return workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, params) == nil
end

local function getTarget()
    local best, bestScore = nil, math.huge
    local center = Camera.ViewportSize / 2
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP or (Config.TeamCheck and p.Team == LP.Team) then continue end
        local char = p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (char and hum and hum.Health > 0) then continue end
        local part = char:FindFirstChild(Config.TargetPart)
        if not part or not isVisible(char, part) then continue end
        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end
        local delta = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        if delta <= Config.FOV and delta < bestScore then
            bestScore, best = delta, part
        end
    end
    return best
end

-- ===== ESP =====
local espObjects = {}
local function drawESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP or (Config.TeamCheck and p.Team == LP.Team) then 
            if espObjects[p] then espObjects[p]:Remove() espObjects[p] = nil end
            continue 
        end
        local char = p.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not (char and hrp) then continue end

        local top = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2, 0))
        local bottom = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
        if not (top.Z > 0 and bottom.Z > 0) then continue end

        local height = bottom.Y - top.Y
        local width = height * 0.6
        if not espObjects[p] then
            espObjects[p] = Drawing.new("Square")
            espObjects[p].Thickness = 1
            espObjects[p].Color = Color3.fromRGB(200, 30, 30)
            espObjects[p].Filled = false
        end
        local box = espObjects[p]
        box.Size = Vector2.new(width, height)
        box.Position = Vector2.new(top.X - width/2, top.Y)
        box.Visible = Config.ESP
    end
end

-- ===== ГЛАВНЫЙ ЦИКЛ =====
RunService.RenderStepped:Connect(function()
    drawESP()
    fovCircle.Visible = Config.Aimbot
    fovCircle.Position = Camera.ViewportSize / 2
    fovCircle.Radius = Config.FOV

    if Config.Aimbot and (UIS:IsKeyDown(Config.AimKey) or Config.MobileAim) then
        local target = getTarget()
        if target then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), Config.Smoothness)
        end
    end
end)

-- Скрыть/показать меню (например, RightShift)
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)
