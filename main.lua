--[[ by mokek | Rob Rush | Delta Android | v5.0 ]]

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Lighting   = game:GetService("Lighting")
local LP         = Players.LocalPlayer
local Camera     = workspace.CurrentCamera

local CORRECT_KEY = "1234%"
local unlocked    = false
local Lang        = "RU"

local Config = {
    Aimbot=false, MobileAim=false, WallCheck=true, TeamCheck=true, ShowFOV=true,
    FOV=140, Smoothness=0.18, TargetPart="Head", AimKey="E",
    ESP=false, ShowBox=true, ShowName=true, ShowDist=true, ShowHealth=true,
    NoGrass=false, NoLeaves=false, NoEffects=false, NoParticles=false, NoShadows=false, NoDecals=false,
    MenuSize=1.0, MenuTransparency=0,
}

local KeyOptions = {"E", "Q", "F", "V", "C", "MouseButton2"}
local KeyEnumMap = { E=Enum.KeyCode.E, Q=Enum.KeyCode.Q, F=Enum.KeyCode.F, V=Enum.KeyCode.V, C=Enum.KeyCode.C }

local T = {
    RU = {
        keyTitle="BY MOKEK", keySub="Введите ключ", keyPh="Ключ...", enter="ВОЙТИ", wrong="Неверный ключ!",
        aimTab="АИМ", espTab="ЕСП", optTab="ОПТ", setTab="НАСТР",
        aimbot="Аимбот", mobileAim="Мобильный аим", wallCheck="Проверка стен", teamCheck="Проверка команды",
        showFOV="FOV круг", fov="FOV", smooth="Плавность", target="Часть тела", aimKey="Клавиша аима",
        playerESP="ЕСП игроков", showBox="Рамка", showName="Имя", showDist="Дистанция", showHealth="Здоровье",
        noGrass="Убрать траву", noLeaves="Убрать листья", noEffects="Убрать эффекты",
        noParticles="Убрать частицы", noShadows="Убрать тени", noDecals="Убрать детали",
        menuSize="Размер меню", menuTransp="Прозрачность", language="Язык",
        saveCfg="Сохранить конфиг", loadCfg="Загрузить конфиг", resetCfg="Сбросить всё",
    },
    EN = {
        keyTitle="BY MOKEK", keySub="Enter key", keyPh="Key...", enter="ENTER", wrong="Wrong key!",
        aimTab="AIM", espTab="ESP", optTab="OPT", setTab="SETTINGS",
        aimbot="Aimbot", mobileAim="Mobile Aim", wallCheck="Wall Check", teamCheck="Team Check",
        showFOV="FOV Circle", fov="FOV", smooth="Smoothness", target="Target Part", aimKey="Aim Key",
        playerESP="Player ESP", showBox="Box", showName="Name", showDist="Distance", showHealth="Health",
        noGrass="No Grass", noLeaves="No Leaves", noEffects="No Effects",
        noParticles="No Particles", noShadows="No Shadows", noDecals="No Decals",
        menuSize="Menu Size", menuTransp="Transparency", language="Language",
        saveCfg="Save Config", loadCfg="Load Config", resetCfg="Reset All",
    },
}
local function L(k) return T[Lang][k] or k end

local hasDrawing = pcall(function() local t=Drawing.new("Circle"); t:Remove(); return true end)
local function safeRemove(o) if o then pcall(function() o:Remove() end) end end

local GUI = Instance.new("ScreenGui")
GUI.Name = "MokekRR"; GUI.ResetOnSpawn = false; GUI.IgnoreGuiInset = true
GUI.Parent = LP:WaitForChild("PlayerGui")

local function corner(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = o; return c
end
local function label(parent, text, pos, size, font, color, align, tsize)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1; l.Position = pos; l.Size = size
    l.Text = text; l.TextColor3 = color or Color3.new(1,1,1)
    l.Font = font or Enum.Font.Gotham; l.TextSize = tsize or 13
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.Parent = parent; return l
end
local function makeDraggable(frame, handle)
    local dragging, ds, sp = false, nil, nil
    handle.InputBegan:Connect(function(i)
        if i.Target and i.Target:IsA("TextButton") then return end
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; ds = i.Position; sp = frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - ds
            frame.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end
local function makeTapDrag(btn, onTap)
    local dragging, ds, sp, moved = false, nil, nil, false
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; ds = i.Position; sp = btn.Position; moved = false
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - ds
            if math.abs(d.X) > 8 or math.abs(d.Y) > 8 then moved = true end
            if moved then
                btn.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
            end
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            if dragging and not moved and onTap then onTap() end
            dragging = false
        end
    end)
end

-- ================= KEY WINDOW =================
local KeyFrame = Instance.new("Frame")
KeyFrame.Size = UDim2.fromOffset(300, 240)
KeyFrame.Position = UDim2.new(0.5, -150, 0.5, -120)
KeyFrame.BackgroundColor3 = Color3.fromRGB(12, 10, 18)
KeyFrame.Active = true; KeyFrame.Parent = GUI
corner(KeyFrame, 12)

local keyStroke = Instance.new("UIStroke", KeyFrame)
keyStroke.Color = Color3.fromRGB(200, 20, 45); keyStroke.Thickness = 1.5
local keyGrad = Instance.new("UIGradient", KeyFrame)
keyGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 20, 45)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 10, 18)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 30, 150)),
}

label(KeyFrame, L("keyTitle"), UDim2.fromOffset(0,12), UDim2.new(1,0,0,32), Enum.Font.GothamBold, Color3.fromRGB(255,60,80), Enum.TextXAlignment.Center, 20)
local keySub = label(KeyFrame, L("keySub"), UDim2.fromOffset(0,46), UDim2.new(1,0,0,16), Enum.Font.Gotham, Color3.fromRGB(180,180,200), Enum.TextXAlignment.Center, 11)

local langRow = Instance.new("Frame")
langRow.Size = UDim2.new(1,-20,0,32); langRow.Position = UDim2.fromOffset(10,70)
langRow.BackgroundColor3 = Color3.fromRGB(22,20,30); langRow.Parent = KeyFrame
corner(langRow, 8)

local ruBtn = Instance.new("TextButton")
ruBtn.Size = UDim2.new(0.5,-4,1,-8); ruBtn.Position = UDim2.fromOffset(4,4)
ruBtn.BackgroundColor3 = Color3.fromRGB(200,20,45)
ruBtn.Text = "RU"; ruBtn.TextColor3 = Color3.new(1,1,1)
ruBtn.Font = Enum.Font.GothamBold; ruBtn.TextSize = 12; ruBtn.Parent = langRow
corner(ruBtn, 6)

local enBtn = Instance.new("TextButton")
enBtn.Size = UDim2.new(0.5,-4,1,-8); enBtn.Position = UDim2.new(0.5,0,0,4)
enBtn.BackgroundColor3 = Color3.fromRGB(40,35,50)
enBtn.Text = "EN"; enBtn.TextColor3 = Color3.new(1,1,1)
enBtn.Font = Enum.Font.GothamBold; enBtn.TextSize = 12; enBtn.Parent = langRow
corner(enBtn, 6)

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1,-20,0,36); keyBox.Position = UDim2.fromOffset(10,110)
keyBox.BackgroundColor3 = Color3.fromRGB(25,22,32)
keyBox.PlaceholderText = L("keyPh"); keyBox.PlaceholderColor3 = Color3.fromRGB(120,120,140)
keyBox.Text = ""; keyBox.TextColor3 = Color3.new(1,1,1)
keyBox.Font = Enum.Font.Gotham; keyBox.TextSize = 14
keyBox.ClearTextOnFocus = false; keyBox.Parent = KeyFrame
corner(keyBox, 8)

local keyBtn = Instance.new("TextButton")
keyBtn.Size = UDim2.new(1,-20,0,38); keyBtn.Position = UDim2.fromOffset(10,156)
keyBtn.BackgroundColor3 = Color3.fromRGB(200,20,45)
keyBtn.Text = L("enter"); keyBtn.TextColor3 = Color3.new(1,1,1)
keyBtn.Font = Enum.Font.GothamBold; keyBtn.TextSize = 14; keyBtn.Parent = KeyFrame
corner(keyBtn, 8)

local keyHint = label(KeyFrame, "", UDim2.fromOffset(0,202), UDim2.new(1,0,0,20), Enum.Font.Gotham, Color3.fromRGB(255,80,80), Enum.TextXAlignment.Center, 12)

local function refreshKeyLang()
    keySub.Text = L("keySub"); keyBox.PlaceholderText = L("keyPh"); keyBtn.Text = L("enter")
    ruBtn.BackgroundColor3 = (Lang=="RU") and Color3.fromRGB(200,20,45) or Color3.fromRGB(40,35,50)
    enBtn.BackgroundColor3 = (Lang=="EN") and Color3.fromRGB(200,20,45) or Color3.fromRGB(40,35,50)
end
ruBtn.Activated:Connect(function() Lang="RU"; refreshKeyLang() end)
enBtn.Activated:Connect(function() Lang="EN"; refreshKeyLang() end)
makeDraggable(KeyFrame, keySub)

-- ================= MENU BUTTON (☰) =================
local MenuBtn = Instance.new("TextButton")
MenuBtn.Size = UDim2.fromOffset(56, 56)
MenuBtn.Position = UDim2.new(0, 12, 0.5, -28)
MenuBtn.BackgroundColor3 = Color3.fromRGB(25, 15, 35)
MenuBtn.Text = ""; MenuBtn.Visible = false; MenuBtn.Parent = GUI
corner(MenuBtn, 14)

local btnStroke = Instance.new("UIStroke", MenuBtn)
btnStroke.Color = Color3.fromRGB(200, 20, 45); btnStroke.Thickness = 1.5
local btnGrad = Instance.new("UIGradient", MenuBtn)
btnGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 20, 45)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 30, 150)),
}
btnGrad.Rotation = 45

local iconLayout = Instance.new("UIListLayout", MenuBtn)
iconLayout.FillDirection = Enum.FillDirection.Vertical
iconLayout.Padding = UDim.new(0, 3)
iconLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
iconLayout.VerticalAlignment = Enum.VerticalAlignment.Center

for i = 1, 3 do
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(26, 3)
    bar.BackgroundColor3 = Color3.new(1, 1, 1)
    bar.BorderSizePixel = 0; bar.Parent = MenuBtn
    corner(bar, 2)
end

-- ================= OPTIMIZATION =================
local saved = {
    grass = nil, shadows = nil, fogEnd = nil,
    effects = {}, particles = {}, decals = {}, leaves = {},
}

local function applyGrass(on)
    pcall(function()
        if on then
            if saved.grass == nil then saved.grass = workspace.Terrain.Decoration end
            workspace.Terrain.Decoration = false
        else
            if saved.grass ~= nil then workspace.Terrain.Decoration = saved.grass; saved.grass = nil end
        end
    end)
end
local function applyShadows(on)
    pcall(function()
        if on then
            if saved.shadows == nil then saved.shadows = Lighting.GlobalShadows end
            if saved.fogEnd == nil then saved.fogEnd = Lighting.FogEnd end
            Lighting.GlobalShadows = false; Lighting.FogEnd = 1e6
        else
            if saved.shadows ~= nil then Lighting.GlobalShadows = saved.shadows; saved.shadows = nil end
            if saved.fogEnd ~= nil then Lighting.FogEnd = saved.fogEnd; saved.fogEnd = nil end
        end
    end)
end
local function applyEffects(on)
    pcall(function()
        if on then
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") then
                    if saved.effects[v] == nil then saved.effects[v] = v.Enabled end
                    v.Enabled = false
                end
            end
        else
            for obj, was in pairs(saved.effects) do
                pcall(function() if obj.Parent then obj.Enabled = was end end)
            end
            saved.effects = {}
        end
    end)
end
local function applyParticles(on)
    pcall(function()
        if on then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire")
                or obj:IsA("Sparkles") or obj:IsA("Beam") or obj:IsA("Trail") then
                    if saved.particles[obj] == nil then saved.particles[obj] = obj.Enabled end
                    obj.Enabled = false
                end
            end
        else
            for obj, was in pairs(saved.particles) do
                pcall(function() if obj.Parent then obj.Enabled = was end end)
            end
            saved.particles = {}
        end
    end)
end
local function applyDecals(on)
    pcall(function()
        if on then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Decal") or obj:IsA("Texture") then
                    if saved.decals[obj] == nil then saved.decals[obj] = obj.Transparency end
                    obj.Transparency = 1
                end
            end
        else
            for obj, t in pairs(saved.decals) do
                pcall(function() if obj.Parent then obj.Transparency = t end end)
            end
            saved.decals = {}
        end
    end)
end
local function applyLeaves(on)
    pcall(function()
        if on then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") then
                    local n = obj.Name:lower()
                    if n:find("leaf") or n:find("leaves") or n:find("tree")
                    or n:find("foliage") or n:find("bush") then
                        if saved.leaves[obj] == nil then saved.leaves[obj] = obj.Transparency end
                        obj.Transparency = 1
                    end
                end
            end
        else
            for obj, t in pairs(saved.leaves) do
                pcall(function() if obj.Parent then obj.Transparency = t end end)
            end
            saved.leaves = {}
        end
    end)
end
workspace.DescendantAdded:Connect(function(obj)
    if not unlocked then return end
    pcall(function()
        if Config.NoParticles and (obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire")
        or obj:IsA("Sparkles") or obj:IsA("Beam") or obj:IsA("Trail")) then
            if saved.particles[obj] == nil then saved.particles[obj] = obj.Enabled end
            obj.Enabled = false
        end
        if Config.NoDecals and (obj:IsA("Decal") or obj:IsA("Texture")) then
            if saved.decals[obj] == nil then saved.decals[obj] = obj.Transparency end
            obj.Transparency = 1
        end
        if Config.NoLeaves and obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("leaf") or n:find("leaves") or n:find("tree")
            or n:find("foliage") or n:find("bush") then
                if saved.leaves[obj] == nil then saved.leaves[obj] = obj.Transparency end
                obj.Transparency = 1
            end
        end
    end)
end)

-- ================= FOV CIRCLE =================
local fovCircle = nil
if hasDrawing then
    fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 1.2; fovCircle.NumSides = 48
    fovCircle.Transparency = 0.6
    fovCircle.Color = Color3.fromRGB(200,20,45)
    fovCircle.Filled = false; fovCircle.Visible = false
end

-- ================= AIM / ESP =================
local function isAimActive()
    if Config.AimKey == "MouseButton2" then
        return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    end
    local k = KeyEnumMap[Config.AimKey]
    return k and UIS:IsKeyDown(k) or false
end

local function isVisible(char, part)
    if not Config.WallCheck then return true end
    local params = RaycastParams.new()
    local ignore = {char}
    local cp = workspace:FindFirstChild("CombatProjectiles"); if cp then table.insert(ignore, cp) end
    local wd = workspace:FindFirstChild("WeaponDisplays"); if wd then table.insert(ignore, wd) end
    params.FilterDescendantsInstances = ignore
    local ok, ft = pcall(function() return Enum.RaycastFilterType.Exclude end)
    params.FilterType = ok and ft or Enum.RaycastFilterType.Blacklist
    return workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, params) == nil
end

local function getTarget()
    local best, bestScore = nil, math.huge
    local center = Camera.ViewportSize / 2
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        if Config.TeamCheck and p.Team == LP.Team then continue end
        local char = p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (char and hum and hum.Health > 0) then continue end
        local part = char:FindFirstChild(Config.TargetPart) or char:FindFirstChild("HumanoidRootPart")
        if not part or not isVisible(char, part) then continue end
        local pos, on = Camera:WorldToViewportPoint(part.Position)
        if not on then continue end
        local delta = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        if delta > Config.FOV then continue end
        if delta < bestScore then bestScore = delta; best = part end
    end
    return best
end

local espData = {}
local function clearESP(plr)
    local d = espData[plr]
    if d then for _, o in pairs(d) do safeRemove(o) end espData[plr] = nil end
end
local function updateESP()
    if not (Config.ESP and hasDrawing) then
        for plr in pairs(espData) do clearESP(plr) end
        return
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP or (Config.TeamCheck and p.Team == LP.Team) then clearESP(p); continue end
        local char = p.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        if not (char and hum and hum.Health > 0 and root and head) then clearESP(p); continue end
        local top, on1 = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
        local bot, on2 = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,3,0))
        if not (on1 and on2) then clearESP(p); continue end
        local h = math.abs(bot.Y - top.Y)
        local w = h * 0.55
        local x = top.X - w/2
        local y = top.Y
        local d = espData[p]
        if not d then
            d = {
                box = Drawing.new("Square"), name = Drawing.new("Text"),
                dist = Drawing.new("Text"), hpBg = Drawing.new("Square"),
                hpFill = Drawing.new("Square"),
            }
            d.box.Thickness = 1.5; d.box.Color = Color3.fromRGB(200,20,45); d.box.Filled = false
            d.name.Size = 12; d.name.Center = true; d.name.Outline = true; d.name.Color = Color3.new(1,1,1)
            d.dist.Size = 10; d.dist.Center = true; d.dist.Outline = true; d.dist.Color = Color3.fromRGB(220,220,220)
            d.hpBg.Color = Color3.fromRGB(20,20,20); d.hpBg.Filled = true
            d.hpFill.Filled = true
            espData[p] = d
        end
        d.box.Visible = Config.ShowBox
        if Config.ShowBox then d.box.Size = Vector2.new(w,h); d.box.Position = Vector2.new(x,y) end
        d.name.Visible = Config.ShowName
        if Config.ShowName then d.name.Text = p.Name; d.name.Position = Vector2.new(top.X, y-15) end
        d.dist.Visible = Config.ShowDist
        if Config.ShowDist then
            local dist = (root.Position - Camera.CFrame.Position).Magnitude
            d.dist.Text = string.format("[%d]", math.floor(dist))
            d.dist.Position = Vector2.new(top.X, y + h + 2)
        end
        d.hpBg.Visible = Config.ShowHealth; d.hpFill.Visible = Config.ShowHealth
        if Config.ShowHealth then
            d.hpBg.Size = Vector2.new(3,h); d.hpBg.Position = Vector2.new(x-5,y)
            local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            d.hpFill.Size = Vector2.new(3, h*hp)
            d.hpFill.Position = Vector2.new(x-5, y + h*(1-hp))
            d.hpFill.Color = Color3.fromRGB(math.floor(255*(1-hp)), math.floor(255*hp), 60)
        end
    end
end
Players.PlayerRemoving:Connect(clearESP)

-- ================= MENU BUILDER =================
local Main, uiscale, headerGrad
local refreshCbs = {}

local function refreshAll()
    for _,f in ipairs(refreshCbs) do pcall(f) end
    if uiscale then uiscale.Scale = Config.MenuSize end
    if Main then Main.BackgroundTransparency = Config.MenuTransparency end
end

local function buildMenu()
    if Main then Main:Destroy() end
    refreshCbs = {}

    Main = Instance.new("Frame")
    Main.Size = UDim2.fromOffset(300, 420)
    Main.Position = UDim2.new(0.5, -150, 0.5, -210)
    Main.BackgroundColor3 = Color3.fromRGB(12,10,18)
    Main.BackgroundTransparency = Config.MenuTransparency
    Main.Active = true; Main.ClipsDescendants = true
    Main.Visible = false; Main.Parent = GUI
    corner(Main, 12)

    uiscale = Instance.new("UIScale", Main); uiscale.Scale = Config.MenuSize
    local ms = Instance.new("UIStroke", Main)
    ms.Color = Color3.fromRGB(200,20,45); ms.Thickness = 1.5

    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1,0,0,52)
    Header.BackgroundColor3 = Color3.fromRGB(200,20,45)
    Header.BorderSizePixel = 0; Header.Parent = Main
    corner(Header, 12)
    local hfix = Instance.new("Frame")
    hfix.Size = UDim2.new(1,0,0,20); hfix.Position = UDim2.new(0,0,1,-20)
    hfix.BackgroundColor3 = Color3.fromRGB(200,20,45); hfix.BorderSizePixel = 0
    hfix.Parent = Header

    headerGrad = Instance.new("UIGradient", Header)
    headerGrad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(200,20,45)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12,10,18)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(120,30,150)),
    }

    label(Header, "BY MOKEK", UDim2.fromOffset(14,6), UDim2.new(1,-70,0,22), Enum.Font.GothamBold, Color3.new(1,1,1), Enum.TextXAlignment.Left, 17)
    label(Header, "ROB RUSH v5.0", UDim2.fromOffset(14,28), UDim2.new(1,-70,0,14), Enum.Font.Gotham, Color3.fromRGB(230,200,220), Enum.TextXAlignment.Left, 10)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(26,26); closeBtn.Position = UDim2.new(1,-34,0,13)
    closeBtn.BackgroundColor3 = Color3.fromRGB(0,0,0); closeBtn.BackgroundTransparency = 0.5
    closeBtn.Text = "X"; closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 14
    closeBtn.Parent = Header; corner(closeBtn, 6)
    closeBtn.Activated:Connect(function()
        Main.Visible = false; MenuBtn.Visible = true
    end)

    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(1,-20,0,32); TabBar.Position = UDim2.fromOffset(10,60)
    TabBar.BackgroundColor3 = Color3.fromRGB(20,17,28); TabBar.Parent = Main
    corner(TabBar, 8)
    local tbl = Instance.new("UIListLayout", TabBar)
    tbl.FillDirection = Enum.FillDirection.Horizontal
    tbl.Padding = UDim.new(0,3)
    tbl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    tbl.VerticalAlignment = Enum.VerticalAlignment.Center

    local pages, tabs = {}, {}
    local function makePage()
        local p = Instance.new("ScrollingFrame")
        p.Size = UDim2.new(1,-20,1,-110); p.Position = UDim2.fromOffset(10,100)
        p.BackgroundTransparency = 1; p.BorderSizePixel = 0
        p.ScrollBarThickness = 2
        p.ScrollBarImageColor3 = Color3.fromRGB(200,20,45)
        p.ScrollBarImageTransparency = 0.5
        p.CanvasSize = UDim2.new(0,0,0,0); p.Visible = false; p.Parent = Main
        local l = Instance.new("UIListLayout", p)
        l.Padding = UDim.new(0,6); l.SortOrder = Enum.SortOrder.LayoutOrder
        l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            p.CanvasSize = UDim2.new(0,0,0, l.AbsoluteContentSize.Y + 12)
        end)
        return p
    end
    pages.AIM = makePage(); pages.ESP = makePage(); pages.OPT = makePage(); pages.SET = makePage()

    local function selectTab(id)
        for tid, btn in pairs(tabs) do
            btn.BackgroundColor3 = (tid == id) and Color3.fromRGB(200,20,45) or Color3.fromRGB(20,17,28)
        end
        for pid, page in pairs(pages) do page.Visible = (pid == id) end
    end

    for _, tab in ipairs({{id="AIM",txt=L("aimTab")},{id="ESP",txt=L("espTab")},{id="OPT",txt=L("optTab")},{id="SET",txt=L("setTab")}}) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.25,-3,1,-6)
        b.BackgroundColor3 = Color3.fromRGB(20,17,28)
        b.Text = tab.txt; b.TextColor3 = Color3.new(1,1,1)
        b.Font = Enum.Font.GothamBold; b.TextSize = 10
        b.Parent = TabBar; corner(b, 6)
        tabs[tab.id] = b
        b.Activated:Connect(function() selectTab(tab.id) end)
    end
    selectTab("AIM")

    local function addToggle(parent, text, key, onChange)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1,-4,0,40)
        row.BackgroundColor3 = Color3.fromRGB(20,17,28); row.Parent = parent
        corner(row, 8)
        label(row, text, UDim2.fromOffset(12,0), UDim2.new(1,-70,1,0), Enum.Font.Gotham, Color3.new(1,1,1), Enum.TextXAlignment.Left, 12)

        local track = Instance.new("Frame")
        track.Size = UDim2.fromOffset(38,20); track.Position = UDim2.new(1,-50,0.5,-10)
        track.BackgroundColor3 = Color3.fromRGB(45,40,55); track.Parent = row
        corner(track, 10)
        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(16,16); knob.Position = UDim2.fromOffset(2,2)
        knob.BackgroundColor3 = Color3.new(1,1,1); knob.Parent = track
        corner(knob, 8)

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromScale(1,1); btn.BackgroundTransparency = 1
        btn.Text = ""; btn.Parent = row

        local function refresh()
            local on = Config[key]
            track.BackgroundColor3 = on and Color3.fromRGB(200,20,45) or Color3.fromRGB(45,40,55)
            knob.Position = on and UDim2.fromOffset(20,2) or UDim2.fromOffset(2,2)
        end
        refresh(); table.insert(refreshCbs, refresh)

        btn.Activated:Connect(function()
            Config[key] = not Config[key]; refresh()
            if onChange then onChange(Config[key]) end
        end)
    end

    local function addSlider(parent, text, key, min, max, step, fmt)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1,-4,0,56)
        row.BackgroundColor3 = Color3.fromRGB(20,17,28); row.Parent = parent
        corner(row, 8)
        label(row, text, UDim2.fromOffset(12,5), UDim2.new(1,-90,0,18), Enum.Font.Gotham, Color3.new(1,1,1), Enum.TextXAlignment.Left, 12)
        local valLbl = label(row, fmt and fmt(Config[key]) or tostring(Config[key]),
            UDim2.new(1,-90,0,18), UDim2.fromOffset(76,5), Enum.Font.GothamBold, Color3.fromRGB(230,60,100), Enum.TextXAlignment.Right, 12)

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1,-24,0,5); bar.Position = UDim2.new(0,12,1,-16)
        bar.BackgroundColor3 = Color3.fromRGB(45,40,55); bar.Parent = row
        corner(bar, 3)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((Config[key]-min)/(max-min),0,1,0)
        fill.BackgroundColor3 = Color3.fromRGB(200,20,45); fill.Parent = bar
        corner(fill, 3)

        local hit = Instance.new("TextButton")
        hit.Size = UDim2.new(1,0,0,24); hit.Position = UDim2.new(0,0,0.5,-12)
        hit.BackgroundTransparency = 1; hit.Text = ""; hit.Parent = bar

        local function setFromX(x)
            local ratio = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X,1), 0, 1)
            local v = min + (max-min)*ratio
            if step > 0 then v = math.floor(v/step + 0.5)*step end
            Config[key] = v
            fill.Size = UDim2.new(ratio,0,1,0)
            valLbl.Text = fmt and fmt(v) or tostring(v)
            if key == "MenuSize" and uiscale then uiscale.Scale = v end
            if key == "MenuTransparency" and Main then Main.BackgroundTransparency = v end
        end
        local function refresh()
            local ratio = (Config[key]-min)/(max-min)
            fill.Size = UDim2.new(ratio,0,1,0)
            valLbl.Text = fmt and fmt(Config[key]) or tostring(Config[key])
        end
        refresh(); table.insert(refreshCbs, refresh)

        local dragging = false
        hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true; setFromX(i.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
                setFromX(i.Position.X)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end)
    end

    local function addButton(parent, text, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1,-4,0,38)
        b.BackgroundColor3 = Color3.fromRGB(30,25,40)
        b.Text = text; b.TextColor3 = Color3.new(1,1,1)
        b.Font = Enum.Font.Gotham; b.TextSize = 12
        b.Parent = parent; corner(b, 8)
        b.Activated:Connect(function() callback(b) end)
        return b
    end

    -- AIM
    addToggle(pages.AIM, L("aimbot"), "Aimbot")
    addToggle(pages.AIM, L("mobileAim"), "MobileAim")
    addToggle(pages.AIM, L("wallCheck"), "WallCheck")
    addToggle(pages.AIM, L("teamCheck"), "TeamCheck")
    addToggle(pages.AIM, L("showFOV"), "ShowFOV")
    addSlider(pages.AIM, L("fov"), "FOV", 30, 300, 5)
    addSlider(pages.AIM, L("smooth"), "Smoothness", 0.05, 0.5, 0.01, function(v) return string.format("%.2f", v) end)
    addButton(pages.AIM, L("target") .. ": " .. Config.TargetPart, function(b)
        Config.TargetPart = Config.TargetPart == "Head" and "HumanoidRootPart" or "Head"
        b.Text = L("target") .. ": " .. Config.TargetPart
    end)
    addButton(pages.AIM, L("aimKey") .. ": " .. Config.AimKey, function(b)
        local idx = 1
        for i, k in ipairs(KeyOptions) do if k == Config.AimKey then idx = i; break end end
        idx = idx % #KeyOptions + 1
        Config.AimKey = KeyOptions[idx]
        b.Text = L("aimKey") .. ": " .. Config.AimKey
    end)

    -- ESP
    addToggle(pages.ESP, L("playerESP"), "ESP")
    addToggle(pages.ESP, L("showBox"), "ShowBox")
    addToggle(pages.ESP, L("showName"), "ShowName")
    addToggle(pages.ESP, L("showDist"), "ShowDist")
    addToggle(pages.ESP, L("showHealth"), "ShowHealth")

    -- OPT
    addToggle(pages.OPT, L("noGrass"), "NoGrass", applyGrass)
    addToggle(pages.OPT, L("noShadows"), "NoShadows", applyShadows)
    addToggle(pages.OPT, L("noEffects"), "NoEffects", applyEffects)
    addToggle(pages.OPT, L("noParticles"), "NoParticles", applyParticles)
    addToggle(pages.OPT, L("noDecals"), "NoDecals", applyDecals)
    addToggle(pages.OPT, L("noLeaves"), "NoLeaves", applyLeaves)

    -- SET
    addSlider(pages.SET, L("menuSize"), "MenuSize", 0.6, 1.4, 0.05, function(v) return string.format("%.2f", v) end)
    addSlider(pages.SET, L("menuTransp"), "MenuTransparency", 0, 0.7, 0.05, function(v) return string.format("%.2f", v) end)
    addButton(pages.SET, L("language") .. ": " .. Lang, function()
        local wasVisible = Main and Main.Visible
        Lang = (Lang == "RU") and "EN" or "RU"
        buildMenu()
        if Main then Main.Visible = wasVisible end
        MenuBtn.Visible = not (Main and Main.Visible)
    end)

    local CFG_PATH = "mokek_rr.cfg"
    local function saveConfig()
        if not writefile then return end
        local str = ""
        for k, v in pairs(Config) do
            if type(v) == "boolean" or type(v) == "number" or type(v) == "string" then
                str = str .. k .. "=" .. tostring(v) .. "\n"
            end
        end
        pcall(function() writefile(CFG_PATH, str) end)
    end
    local function loadConfig()
        if not readfile then return end
        local ok, data = pcall(readfile, CFG_PATH)
        if not ok or not data or data == "" then return end
        for k, v in data:gmatch("([^=]+)=([^\n]+)") do
            if Config[k] ~= nil then
                if v == "true" then Config[k] = true
                elseif v == "false" then Config[k] = false
                else Config[k] = tonumber(v) or v end
            end
        end
        refreshAll()
    end
    local function resetConfig()
        for k, v in pairs(Config) do
            if type(v) == "boolean" then Config[k] = false end
        end
        Config.TeamCheck = true; Config.WallCheck = true; Config.ShowFOV = true
        Config.FOV = 140; Config.Smoothness = 0.18; Config.TargetPart = "Head"; Config.AimKey = "E"
        Config.ShowBox = true; Config.ShowName = true; Config.ShowDist = true; Config.ShowHealth = true
        Config.MenuSize = 1.0; Config.MenuTransparency = 0
        refreshAll()
    end

    addButton(pages.SET, L("saveCfg"), saveConfig)
    addButton(pages.SET, L("loadCfg"), loadConfig)
    addButton(pages.SET, L("resetCfg"), resetConfig)

    makeDraggable(Main, Header)
end

-- ================= MENU BUTTON TAP =================
makeTapDrag(MenuBtn, function()
    if not unlocked or not Main then return end
    Main.Visible = true
    MenuBtn.Visible = false
end)

-- ================= UNLOCK =================
local function tryUnlock()
    if keyBox.Text == CORRECT_KEY then
        unlocked = true
        KeyFrame:Destroy()
        buildMenu()
        MenuBtn.Visible = true
    else
        keyBox.Text = ""
        keyHint.Text = L("wrong")
        task.delay(2, function() if keyHint and keyHint.Parent then keyHint.Text = "" end end)
    end
end
keyBtn.Activated:Connect(tryUnlock)
keyBox.FocusLost:Connect(function(e) if e then tryUnlock() end end)

-- ================= MAIN LOOP =================
local frame = 0
local lastTarget, lastTargetFrame = nil, 0

RunService.RenderStepped:Connect(function()
    if not unlocked then return end
    frame = frame + 1

    if frame % 6 == 0 and headerGrad then
        local t = (math.sin(os.clock() * 1.2) + 1) / 2
        local RED = Color3.fromRGB(200, 20, 45)
        local BLACK = Color3.fromRGB(12, 10, 18)
        local PURPLE = Color3.fromRGB(120, 30, 150)
        headerGrad.Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, RED:Lerp(PURPLE, t)),
            ColorSequenceKeypoint.new(0.5, BLACK),
            ColorSequenceKeypoint.new(1, PURPLE:Lerp(RED, t)),
        }
    end

    if fovCircle then
        fovCircle.Visible = Config.Aimbot and Config.ShowFOV
        if fovCircle.Visible then
            fovCircle.Position = Camera.ViewportSize / 2
            fovCircle.Radius = Config.FOV
        end
    end

    if frame % 3 == 0 then updateESP() end

    if Config.Aimbot and (isAimActive() or Config.MobileAim) then
        if frame - lastTargetFrame >= 2 then
            lastTarget = getTarget()
            lastTargetFrame = frame
        end
        if lastTarget and lastTarget.Parent then
            pcall(function()
                Camera.CFrame = Camera.CFrame:Lerp(
                    CFrame.new(Camera.CFrame.Position, lastTarget.Position),
                    math.clamp(Config.Smoothness, 0.01, 1)
                )
            end)
        end
    end
end)

-- RightShift
UIS.InputBegan:Connect(function(i, gpe)
    if gpe or not unlocked or not Main then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
        MenuBtn.Visible = not Main.Visible
    end
end)

print("[by mokek] Rob Rush v5.0 loaded")
