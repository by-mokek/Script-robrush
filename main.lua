
--[[
    by mokek | Delta Android Edition 0.3
    Mobile Interface Prototype
]]

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove previous version
local old = playerGui:FindFirstChild("ByMokek")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "ByMokek"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(290, 350)
main.Position = UDim2.new(0, 20, 0.25, 0)
main.BackgroundColor3 = Color3.fromRGB(13, 13, 16)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(210, 40, 55)
border.Thickness = 1.5
border.Parent = main

-- Header
local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, 0, 0, 55)
header.BackgroundColor3 = Color3.fromRGB(25, 17, 20)
header.Text = "by mokek"
header.TextColor3 = Color3.fromRGB(240, 50, 65)
header.Font = Enum.Font.GothamBold
header.TextSize = 24
header.Parent = main

Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local subtitle = Instance.new("TextLabel")
subtitle.Position = UDim2.fromOffset(0, 57)
subtitle.Size = UDim2.new(1, 0, 0, 22)
subtitle.BackgroundTransparency = 1
subtitle.Text = "DELTA MOBILE | VERSION 0.3"
subtitle.TextColor3 = Color3.fromRGB(150, 150, 160)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 11
subtitle.Parent = main

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(12, 88)
content.Size = UDim2.new(1, -24, 1, -100)
content.BackgroundTransparency = 1
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 9)
layout.Parent = content

local function createButton(text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 43)
    button.BackgroundColor3 = Color3.fromRGB(35, 27, 31)
    button.TextColor3 = Color3.fromRGB(240, 240, 240)
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 14
    button.Text = text
    button.Parent = content

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 7)

    button.Activated:Connect(callback)
    return button
end

-- Settings
local aimEnabled = false
local espEnabled = false
local fov = 140
local smoothness = 0.15

-- Reopen button is created before callbacks
local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(110, 42)
reopen.Position = UDim2.new(0, 15, 0.8, 0)
reopen.BackgroundColor3 = Color3.fromRGB(25, 17, 20)
reopen.Text = "by mokek"
reopen.TextColor3 = Color3.fromRGB(240, 50, 65)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 16
reopen.Visible = false
reopen.Parent = gui

Instance.new("UICorner", reopen).CornerRadius =
    UDim.new(0, 8)

reopen.Activated:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

-- Combat UI
local aimButton
aimButton = createButton("Training Aim: OFF", function()
    aimEnabled = not aimEnabled
    aimButton.Text = "Training Aim: " ..
        (aimEnabled and "ON" or "OFF")
end)

local fovButton
fovButton = createButton("FOV: 140", function()
    fov = fov + 20
    if fov > 240 then fov = 60 end
    fovButton.Text = "FOV: " .. fov
end)

local smoothButton
smoothButton = createButton("Smoothness: 0.15", function()
    smoothness = smoothness + 0.1
    if smoothness > 0.8 then smoothness = 0.1 end
    smoothButton.Text = string.format(
        "Smoothness: %.2f", smoothness
    )
end)

-- Visual UI
local espButton
espButton = createButton("NPC ESP: OFF", function()
    espEnabled = not espEnabled
    espButton.Text = "NPC ESP: " ..
        (espEnabled and "ON" or "OFF")
end)

-- Hide
local hideButton
hideButton = createButton("Hide menu", function()
    main.Visible = false
    reopen.Visible = true
end)

print("by mokek 0.3 loaded")
