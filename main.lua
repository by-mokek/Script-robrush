--[[ by mokek | Rob Rush | v14.0 | Skeleton & Arrows ]]
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Lighting=game:GetService("Lighting")
local LP=Players.LocalPlayer
local Camera=workspace.CurrentCamera
local CORRECT_KEY="1234%"
local unlocked=false
local Lang="RU"

local Config={
    Aimbot=false,LockAim=true,WallCheck=false,TeamCheck=false,ShowFOV=true,
    FOV=250,Smoothness=0.5,TargetPart="Head",MaxDistance=400,
    NoRecoil=false,
    ESP=false,ShowBox=true,ShowName=true,ShowDist=true,ShowHealth=true,ShowSkeleton=false,ShowArrows=false,
    NoGrass=false,NoLeaves=false,NoEffects=false,NoParticles=false,NoShadows=false,
    MenuSize=1.0,MenuTransparency=0,
}

local T={
    RU={
        keyTitle="BY MOKEK",keySub="Введите ключ",keyPh="Ключ...",enter="ВОЙТИ",wrong="Неверный ключ!",
        aimTab="АИМ",espTab="ЕСП",wpnTab="ОРУЖИЕ",optTab="ОПТ",setTab="НАСТР",
        aimbot="Аимбот",lockAim="Жёсткий лок",wallCheck="Сквозь стены",teamCheck="Проверка команды",showFOV="FOV круг",
        fov="FOV",smooth="Плавность",target="Часть тела",noRecoil="Нет отдачи",
        playerESP="ЕСП игроков",showBox="Рамка",showName="Имя",showDist="Дистанция",showHealth="Здоровье",
        showSkeleton="Скелет",showArrows="Стрелки",
        noGrass="Убрать траву",noLeaves="Листья/кусты",noEffects="Эффекты",
        noParticles="Частицы",noShadows="Тени",
        menuSize="Размер меню",menuTransp="Прозрачность",language="Язык",maxDistance="Дальность (м)",
        saveCfg="Сохранить",loadCfg="Загрузить",resetCfg="Сброс",
    },
    EN={
        keyTitle="BY MOKEK",keySub="Enter key",keyPh="Key...",enter="ENTER",wrong="Wrong key!",
        aimTab="AIM",espTab="ESP",wpnTab="WEAPON",optTab="OPT",setTab="SETTINGS",
        aimbot="Aimbot",lockAim="Hard Lock",wallCheck="Through Walls",teamCheck="Team Check",showFOV="FOV Circle",
        fov="FOV",smooth="Smoothness",target="Target",noRecoil="No Recoil",
        playerESP="Player ESP",showBox="Box",showName="Name",showDist="Distance",showHealth="Health",
        showSkeleton="Skeleton",showArrows="Arrows",
        noGrass="No Grass",noLeaves="Leaves",noEffects="No Effects",
        noParticles="No Particles",noShadows="No Shadows",
        menuSize="Menu Size",menuTransp="Transparency",language="Language",maxDistance="Max Dist",
        saveCfg="Save",loadCfg="Load",resetCfg="Reset",
    },
}
local function L(k) return T[Lang][k] or k end
local hasDrawing=pcall(function() local t=Drawing.new("Circle"); t:Remove(); return true end)
local function safeRemove(o) if o then pcall(function() o:Remove() end) end end

local GUI=Instance.new("ScreenGui")
GUI.Name="MokekRR" GUI.ResetOnSpawn=false GUI.IgnoreGuiInset=true
GUI.Parent=LP:WaitForChild("PlayerGui")

local function corner(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 8); c.Parent=o; return c end
local function label(p,t,pos,sz,f,col,al,ts)
    local l=Instance.new("TextLabel")
    l.BackgroundTransparency=1 l.Position=pos l.Size=sz l.Text=t
    l.TextColor3=col or Color3.new(1,1,1) l.Font=f or Enum.Font.Gotham
    l.TextSize=ts or 13 l.TextXAlignment=al or Enum.TextXAlignment.Left
    l.Parent=p return l
end
local function makeDraggable(f,h)
    local dr,ds,sp=false,nil,nil
    h.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dr=true ds=i.Position sp=f.Position end
    end)
    UIS.InputChanged:Connect(function(i)
        if dr and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=i.Position-ds f.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dr=false end
    end)
end
local function makeTapDrag(btn,onTap)
    local dr,ds,sp,mv=false,nil,nil,false
    btn.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dr=true ds=i.Position sp=btn.Position mv=false end
    end)
    UIS.InputChanged:Connect(function(i)
        if dr and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=i.Position-ds
            if math.abs(d.X)>8 or math.abs(d.Y)>8 then mv=true end
            if mv then btn.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            if dr and not mv and onTap then onTap() end dr=false
        end
    end)
end

-- Окно ключа
local KeyFrame=Instance.new("Frame")
KeyFrame.Size=UDim2.fromOffset(300,240) KeyFrame.Position=UDim2.new(0.5,-150,0.5,-120)
KeyFrame.BackgroundColor3=Color3.fromRGB(12,10,18) KeyFrame.Active=true KeyFrame.Parent=GUI corner(KeyFrame,12)
local ks=Instance.new("UIStroke",KeyFrame) ks.Color=Color3.fromRGB(200,20,45) ks.Thickness=1.5
label(KeyFrame,L("keyTitle"),UDim2.fromOffset(0,12),UDim2.new(1,0,0,32),Enum.Font.GothamBold,Color3.fromRGB(255,60,80),Enum.TextXAlignment.Center,20)
local keySub=label(KeyFrame,L("keySub"),UDim2.fromOffset(0,46),UDim2.new(1,0,0,16),Enum.Font.Gotham,Color3.fromRGB(180,180,200),Enum.TextXAlignment.Center,11)
local langRow=Instance.new("Frame")
langRow.Size=UDim2.new(1,-20,0,32) langRow.Position=UDim2.fromOffset(10,70) langRow.BackgroundColor3=Color3.fromRGB(22,20,30) langRow.Parent=KeyFrame corner(langRow,8)
local ruBtn=Instance.new("TextButton") ruBtn.Size=UDim2.new(0.5,-4,1,-8) ruBtn.Position=UDim2.fromOffset(4,4)
ruBtn.BackgroundColor3=Color3.fromRGB(200,20,45) ruBtn.Text="RU" ruBtn.TextColor3=Color3.new(1,1,1) ruBtn.Font=Enum.Font.GothamBold ruBtn.TextSize=12 ruBtn.Parent=langRow corner(ruBtn,6)
local enBtn=Instance.new("TextButton") enBtn.Size=UDim2.new(0.5,-4,1,-8) enBtn.Position=UDim2.new(0.5,0,0,4)
enBtn.BackgroundColor3=Color3.fromRGB(40,35,50) enBtn.Text="EN" enBtn.TextColor3=Color3.new(1,1,1) enBtn.Font=Enum.Font.GothamBold enBtn.TextSize=12 enBtn.Parent=langRow corner(enBtn,6)
local keyBox=Instance.new("TextBox") keyBox.Size=UDim2.new(1,-20,0,36) keyBox.Position=UDim2.fromOffset(10,110)
keyBox.BackgroundColor3=Color3.fromRGB(25,22,32) keyBox.PlaceholderText=L("keyPh") keyBox.PlaceholderColor3=Color3.fromRGB(120,120,140)
keyBox.Text="" keyBox.TextColor3=Color3.new(1,1,1) keyBox.Font=Enum.Font.Gotham keyBox.TextSize=14 keyBox.ClearTextOnFocus=false keyBox.Parent=KeyFrame corner(keyBox,8)
local keyBtn=Instance.new("TextButton") keyBtn.Size=UDim2.new(1,-20,0,38) keyBtn.Position=UDim2.fromOffset(10,156)
keyBtn.BackgroundColor3=Color3.fromRGB(200,20,45) keyBtn.Text=L("enter") keyBtn.TextColor3=Color3.new(1,1,1) keyBtn.Font=Enum.Font.GothamBold keyBtn.TextSize=14 keyBtn.Parent=KeyFrame corner(keyBtn,8)
local keyHint=label(KeyFrame,"",UDim2.fromOffset(0,202),UDim2.new(1,0,0,20),Enum.Font.Gotham,Color3.fromRGB(255,80,80),Enum.TextXAlignment.Center,12)

local function refreshKeyLang()
    keySub.Text=L("keySub") keyBox.PlaceholderText=L("keyPh") keyBtn.Text=L("enter")
    ruBtn.BackgroundColor3=(Lang=="RU") and Color3.fromRGB(200,20,45) or Color3.fromRGB(40,35,50)
    enBtn.BackgroundColor3=(Lang=="EN") and Color3.fromRGB(200,20,45) or Color3.fromRGB(40,35,50)
end
ruBtn.Activated:Connect(function() Lang="RU" refreshKeyLang() end)
enBtn.Activated:Connect(function() Lang="EN" refreshKeyLang() end)
makeDraggable(KeyFrame,keySub)

-- Кнопка меню
local MenuBtn=Instance.new("TextButton") MenuBtn.Size=UDim2.fromOffset(56,56) MenuBtn.Position=UDim2.new(0,12,0.5,-28)
MenuBtn.BackgroundColor3=Color3.fromRGB(25,15,35) MenuBtn.Text="" MenuBtn.Visible=false MenuBtn.Parent=GUI corner(MenuBtn,14)
local il=Instance.new("UIListLayout",MenuBtn) il.FillDirection=Enum.FillDirection.Vertical il.Padding=UDim.new(0,3)
il.HorizontalAlignment=Enum.HorizontalAlignment.Center il.VerticalAlignment=Enum.VerticalAlignment.Center
for i=1,3 do local bar=Instance.new("Frame") bar.Size=UDim2.fromOffset(26,3) bar.BackgroundColor3=Color3.new(1,1,1) bar.BorderSizePixel=0 bar.Parent=MenuBtn corner(bar,2) end

-- Поиск целей
local function getTargets()
    local list={} local camPos=Camera.CFrame.Position
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP then
            local char=p.Character
            if char then
                local hum=char:FindFirstChildOfClass("Humanoid") local root=char:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health>0 and root and (root.Position-camPos).Magnitude<=Config.MaxDistance then
                    if not (Config.TeamCheck and LP.Team and p.Team==LP.Team) then
                        table.insert(list,{character=char,humanoid=hum,root=root,head=char:FindFirstChild("Head"),name=p.Name})
                    end
                end
            end
        end
    end
    return list
end
local function getAimTarget()
    local best,bestScore=nil,math.huge local center=Camera.ViewportSize/2
    for _,t in ipairs(getTargets()) do
        local part=t.character:FindFirstChild(Config.TargetPart) or t.head or t.root
        if part then
            local pos,on=Camera:WorldToViewportPoint(part.Position)
            if on then
                local delta=(Vector2.new(pos.X,pos.Y)-center).Magnitude
                if delta<=Config.FOV and delta<bestScore then bestScore=delta best={part=part,target=t} end
            end
        end
    end
    return best
end

-- Хук только на отдачу
local lastShotTime=0
UIS.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then lastShotTime=os.clock() end end)
local hooksInstalled=false
local function installHooks()
    if hooksInstalled or not hookmetamethod then return end
    hooksInstalled=true
    pcall(function()
        local preShotCF=Camera.CFrame
        local oldNewIndex
        oldNewIndex=hookmetamethod(game,"__newindex",function(self,key,value)
            if not checkcaller() and self==Camera and key=="CFrame" and typeof(value)=="CFrame" then
                if unlocked and Config.NoRecoil and (os.clock()-lastShotTime)<0.15 then
                    return oldNewIndex(self,key,CFrame.new(value.Position)*preShotCF.Rotation)
                end
                preShotCF=value
            end
            return oldNewIndex(self,key,value)
        end)
    end)
end

-- ESP
local fovCircle=nil
if hasDrawing then fovCircle=Drawing.new("Circle") fovCircle.Thickness=1.2 fovCircle.NumSides=48 fovCircle.Transparency=0.6 fovCircle.Color=Color3.fromRGB(200,20,45) fovCircle.Filled=false fovCircle.Visible=false end
local espData={} local arrowData={}

local function clearESPFor(char)
    local d=espData[char]
    if d then for _,o in pairs(d) do safeRemove(o) end espData[char]=nil end
end
local function clearArrows()
    for char,a in pairs(arrowData) do for _,o in pairs(a) do safeRemove(o) end arrowData[char]=nil end
end

local SKEL_R15={
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"LowerTorso","HumanoidRootPart"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local SKEL_R6={
    {"Head","Torso"},{"Torso","HumanoidRootPart"},
    {"Torso","Left Arm"},{"Torso","Right Arm"},
    {"Torso","Left Leg"},{"Torso","Right Leg"},
}

local function createSkel(char)
    local lines={}
    local skel=char:FindFirstChild("UpperTorso") and SKEL_R15 or SKEL_R6
    for i=1,#skel do
        local l=Drawing.new("Line")
        l.Thickness=1.5 l.Color=Color3.fromRGB(255,60,80) l.Transparency=1 l.Visible=false
        table.insert(lines,{line=l,parts=skel[i]})
    end
    return lines
end

local function updateESP()
    if not (Config.ESP and hasDrawing) then
        for char in pairs(espData) do clearESPFor(char) end return
    end
    local seen={}
    for _,t in ipairs(getTargets()) do
        local char=t.character seen[char]=true
        if t.head and t.root then
            local top,o1=Camera:WorldToViewportPoint(t.head.Position+Vector3.new(0,0.5,0))
            local bot,o2=Camera:WorldToViewportPoint(t.root.Position-Vector3.new(0,3,0))
            if o1 and o2 then
                local h=math.abs(bot.Y-top.Y) local w=h*0.55 local x=top.X-w/2 local y=top.Y
                
                local d=espData[char]
                if not d then
                    d={box=Drawing.new("Square"),name=Drawing.new("Text"),hpBg=Drawing.new("Square"),hpFill=Drawing.new("Square"),skeleton=createSkel(char)}
                    d.box.Thickness=1.5 d.box.Color=Color3.fromRGB(200,20,45) d.box.Filled=false
                    d.name.Size=12 d.name.Center=true d.name.Outline=true d.name.Color=Color3.new(1,1,1)
                    d.hpBg.Color=Color3.fromRGB(20,20,20) d.hpBg.Filled=true
                    d.hpFill.Filled=true
                    espData[char]=d
                end
                
                d.box.Visible=Config.ShowBox if Config.ShowBox then d.box.Size=Vector2.new(w,h) d.box.Position=Vector2.new(x,y) end
                d.name.Visible=Config.ShowName if Config.ShowName then d.name.Text=t.name d.name.Position=Vector2.new(top.X,y-15) end
                
                d.hpBg.Visible=Config.ShowHealth d.hpFill.Visible=Config.ShowHealth
                if Config.ShowHealth then
                    local hp=math.clamp(t.humanoid.Health/t.humanoid.MaxHealth,0,1)
                    d.hpBg.Size=Vector2.new(3,h) d.hpBg.Position=Vector2.new(x-5,y)
                    d.hpFill.Size=Vector2.new(3,h*hp) d.hpFill.Position=Vector2.new(x-5,y+h*(1-hp))
                    d.hpFill.Color=Color3.fromRGB(math.floor(255*(1-hp)),math.floor(255*hp),60)
                end
                
                for _,sk in ipairs(d.skeleton) do
                    local p1=char:FindFirstChild(sk.parts[1]) local p2=char:FindFirstChild(sk.parts[2])
                    if Config.ShowSkeleton and p1 and p2 then
                        local s1,so1=Camera:WorldToViewportPoint(p1.Position)
                        local s2,so2=Camera:WorldToViewportPoint(p2.Position)
                        if so1 and so2 then
                            sk.line.Visible=true sk.line.From=Vector2.new(s1.X,s1.Y) sk.line.To=Vector2.new(s2.X,s2.Y)
                        else sk.line.Visible=false end
                    else sk.line.Visible=false end
                end
            else
                clearESPFor(char)
            end
        end
    end
    for char in pairs(espData) do if not seen[char] then clearESPFor(char) end end
end

local function updateArrows()
    if not (Config.ESP and Config.ShowArrows and hasDrawing) then
        clearArrows() return
    end
    local vs=Camera.ViewportSize local center=vs/2 local alive={}
    for _,t in ipairs(getTargets()) do
        local char=t.character local root=t.root
        if root then
            alive[char]=true
            local pos,on=Camera:WorldToViewportPoint(root.Position)
            local a=arrowData[char]
            if not a then
                a={tri=Drawing.new("Triangle")} a.tri.Filled=true a.tri.Color=Color3.fromRGB(255,60,80) arrowData[char]=a
            end
            if not on then
                local dir=Vector2.new(pos.X,pos.Y)-center
                if dir.Magnitude>0 then dir=dir.Unit else dir=Vector2.new(1,0) end
                local margin=40 local maxX=vs.X/2-margin local maxY=vs.Y/2-margin
                local sc=math.min(maxX/math.max(math.abs(dir.X),0.001),maxY/math.max(math.abs(dir.Y),0.001))
                local ap=center+dir*sc local perp=Vector2.new(-dir.Y,dir.X)
                a.tri.Visible=true
                a.tri.PointA=ap+dir*14
                a.tri.PointB=ap-dir*2+perp*9
                a.tri.PointC=ap-dir*2-perp*9
            else a.tri.Visible=false end
        end
    end
    for char in pairs(arrowData) do if not alive[char] then for _,o in pairs(arrowData[char]) do safeRemove(o) end arrowData[char]=nil end end
end

-- Оптимизация
local function applyGrass(on) pcall(function() workspace.Terrain.Decoration = not on end) end
local function applyShadows(on) pcall(function() Lighting.GlobalShadows = not on if on then Lighting.FogEnd=1e6 end end) end
local function applyParticles(on)
    pcall(function()
        for _,obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Beam") or obj:IsA("Trail") then obj.Enabled = not on end
        end
    end)
end
local function applyEffects(on)
    pcall(function()
        for _,v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") then v.Enabled = not on end
        end
    end)
end
local function applyLeaves(on)
    pcall(function()
        for _,obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local n=obj.Name:lower()
                if n:find("leaf") or n:find("bush") or n:find("shrub") or n:find("plant") then obj.Transparency = on and 1 or 0 end
            end
        end
    end)
end

-- Меню
local Main
local function buildMenu()
    if Main then Main:Destroy() end
    Main=Instance.new("Frame") Main.Size=UDim2.fromOffset(300,420) Main.Position=UDim2.new(0.5,-150,0.5,-210)
    Main.BackgroundColor3=Color3.fromRGB(12,10,18) Main.Active=true Main.ClipsDescendants=true Main.Visible=false Main.Parent=GUI corner(Main,12)
    local Header=Instance.new("Frame") Header.Size=UDim2.new(1,0,0,52) Header.BackgroundColor3=Color3.fromRGB(200,20,45) Header.Parent=Main corner(Header,12)
    label(Header,"BY MOKEK | V14 SKELETON",UDim2.fromOffset(14,6),UDim2.new(1,-70,0,22),Enum.Font.GothamBold,Color3.new(1,1,1),Enum.TextXAlignment.Left,15)
    local closeBtn=Instance.new("TextButton") closeBtn.Size=UDim2.fromOffset(26,26) closeBtn.Position=UDim2.new(1,-34,0,13)
    closeBtn.BackgroundColor3=Color3.fromRGB(0,0,0) closeBtn.BackgroundTransparency=0.5 closeBtn.Text="X" closeBtn.TextColor3=Color3.new(1,1,1) closeBtn.Parent=Header corner(closeBtn,6)
    closeBtn.Activated:Connect(function() Main.Visible=false MenuBtn.Visible=true end)
    
    local TabBar=Instance.new("Frame") TabBar.Size=UDim2.new(1,-20,0,32) TabBar.Position=UDim2.fromOffset(10,60) TabBar.BackgroundColor3=Color3.fromRGB(20,17,28) TabBar.Parent=Main corner(TabBar,8)
    local tbl=Instance.new("UIListLayout",TabBar) tbl.FillDirection=Enum.FillDirection.Horizontal tbl.Padding=UDim.new(0,2) tbl.HorizontalAlignment=Enum.HorizontalAlignment.Center tbl.VerticalAlignment=Enum.VerticalAlignment.Center
    
    local pages={} local tabs={}
    local function makePage()
        local p=Instance.new("ScrollingFrame") p.Size=UDim2.new(1,-20,1,-110) p.Position=UDim2.fromOffset(10,100) p.BackgroundTransparency=1 p.BorderSizePixel=0 p.CanvasSize=UDim2.new(0,0,0,0) p.Visible=false p.Parent=Main
        local l=Instance.new("UIListLayout",p) l.Padding=UDim.new(0,6) l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() p.CanvasSize=UDim2.new(0,0,0,l.AbsoluteContentSize.Y+12) end) return p
    end
    pages.AIM=makePage() pages.ESP=makePage() pages.WPN=makePage() pages.OPT=makePage() pages.SET=makePage()
    local function selectTab(id)
        for tid,btn in pairs(tabs) do btn.BackgroundColor3=(tid==id) and Color3.fromRGB(200,20,45) or Color3.fromRGB(20,17,28) end
        for pid,page in pairs(pages) do page.Visible=(pid==id) end
    end
    for _,tab in ipairs({{id="AIM",txt=L("aimTab")},{id="ESP",txt=L("espTab")},{id="WPN",txt=L("wpnTab")},{id="OPT",txt=L("optTab")},{id="SET",txt=L("setTab")}}) do
        local b=Instance.new("TextButton") b.Size=UDim2.new(0.2,-2,1,-6) b.BackgroundColor3=Color3.fromRGB(20,17,28) b.Text=tab.txt b.TextColor3=Color3.new(1,1,1) b.Font=Enum.Font.GothamBold b.TextSize=9 b.Parent=TabBar corner(b,6)
        tabs[tab.id]=b b.Activated:Connect(function() selectTab(tab.id) end)
    end
    selectTab("AIM")
    
    local function addToggle(parent,text,key,onChange)
        local row=Instance.new("Frame") row.Size=UDim2.new(1,-4,0,40) row.BackgroundColor3=Color3.fromRGB(20,17,28) row.Parent=parent corner(row,8)
        label(row,text,UDim2.fromOffset(12,0),UDim2.new(1,-70,1,0),Enum.Font.Gotham,Color3.new(1,1,1),Enum.TextXAlignment.Left,12)
        local track=Instance.new("Frame") track.Size=UDim2.fromOffset(38,20) track.Position=UDim2.new(1,-50,0.5,-10) track.BackgroundColor3=Color3.fromRGB(45,40,55) track.Parent=row corner(track,10)
        local knob=Instance.new("Frame") knob.Size=UDim2.fromOffset(16,16) knob.Position=UDim2.fromOffset(2,2) knob.BackgroundColor3=Color3.new(1,1,1) knob.Parent=track corner(knob,8)
        local btn=Instance.new("TextButton") btn.Size=UDim2.fromScale(1,1) btn.BackgroundTransparency=1 btn.Text="" btn.Parent=row
        local function refresh() local on=Config[key] track.BackgroundColor3=on and Color3.fromRGB(200,20,45) or Color3.fromRGB(45,40,55) knob.Position=on and UDim2.fromOffset(20,2) or UDim2.fromOffset(2,2) end
        refresh() btn.Activated:Connect(function() Config[key]=not Config[key] refresh() if onChange then onChange(Config[key]) end end)
    end
    local function addSlider(parent,text,key,min,max,step,fmt)
        local row=Instance.new("Frame") row.Size=UDim2.new(1,-4,0,56) row.BackgroundColor3=Color3.fromRGB(20,17,28) row.Parent=parent corner(row,8)
        label(row,text,UDim2.fromOffset(12,5),UDim2.new(1,-90,0,18),Enum.Font.Gotham,Color3.new(1,1,1),Enum.TextXAlignment.Left,12)
        local valLbl=label(row,fmt and fmt(Config[key]) or tostring(Config[key]),UDim2.new(1,-90,0,18),UDim2.fromOffset(76,5),Enum.Font.GothamBold,Color3.fromRGB(230,60,100),Enum.TextXAlignment.Right,12)
        local bar=Instance.new("Frame") bar.Size=UDim2.new(1,-24,0,5) bar.Position=UDim2.new(0,12,1,-16) bar.BackgroundColor3=Color3.fromRGB(45,40,55) bar.Parent=row corner(bar,3)
        local fill=Instance.new("Frame") fill.Size=UDim2.new((Config[key]-min)/(max-min),0,1,0) fill.BackgroundColor3=Color3.fromRGB(200,20,45) fill.Parent=bar corner(fill,3)
        local hit=Instance.new("TextButton") hit.Size=UDim2.new(1,0,0,24) hit.Position=UDim2.new(0,0,0.5,-12) hit.BackgroundTransparency=1 hit.Text="" hit.Parent=bar
        local function setFromX(x)
            local ratio=math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1) local v=min+(max-min)*ratio
            if step>0 then v=math.floor(v/step+0.5)*step end
            Config[key]=v fill.Size=UDim2.new(ratio,0,1,0) valLbl.Text=fmt and fmt(v) or tostring(v)
            if key=="MenuSize" and Main then Main.Size=UDim2.new(0,300*v,0,420*v) end
            if key=="MenuTransparency" and Main then Main.BackgroundTransparency=v end
        end
        local dragging=false
        hit.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true setFromX(i.Position.X) end end)
        UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then setFromX(i.Position.X) end end)
        UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
    end
    local function addButton(parent,text,cb)
        local b=Instance.new("TextButton") b.Size=UDim2.new(1,-4,0,38) b.BackgroundColor3=Color3.fromRGB(30,25,40) b.Text=text b.TextColor3=Color3.new(1,1,1) b.Font=Enum.Font.Gotham b.TextSize=12 b.Parent=parent corner(b,8)
        b.Activated:Connect(function() cb(b) end) return b
    end

    addToggle(pages.AIM,L("aimbot"),"Aimbot")
    addToggle(pages.AIM,L("lockAim"),"LockAim")
    addToggle(pages.AIM,L("wallCheck"),"WallCheck")
    addToggle(pages.AIM,L("teamCheck"),"TeamCheck")
    addToggle(pages.AIM,L("showFOV"),"ShowFOV")
    addSlider(pages.AIM,L("fov"),"FOV",30,400,5)
    addSlider(pages.AIM,L("smooth"),"Smoothness",0.05,0.6,0.01,function(v) return string.format("%.2f",v) end)
    addButton(pages.AIM,L("target")..": "..Config.TargetPart,function(b)
        local opts={"Head","HumanoidRootPart","UpperTorso","Torso"} local i=1
        for j,k in ipairs(opts) do if k==Config.TargetPart then i=j break end end
        i=i%#opts+1 Config.TargetPart=opts[i] b.Text=L("target")..": "..Config.TargetPart
    end)
    
    addToggle(pages.ESP,L("playerESP"),"ESP")
    addToggle(pages.ESP,L("showBox"),"ShowBox")
    addToggle(pages.ESP,L("showName"),"ShowName")
    addToggle(pages.ESP,L("showDist"),"ShowDist")
    addToggle(pages.ESP,L("showHealth"),"ShowHealth")
    addToggle(pages.ESP,L("showSkeleton"),"ShowSkeleton")
    addToggle(pages.ESP,L("showArrows"),"ShowArrows")
    
    addToggle(pages.WPN,L("noRecoil"),"NoRecoil")
    addToggle(pages.OPT,L("noGrass"),"NoGrass",applyGrass)
    addToggle(pages.OPT,L("noShadows"),"NoShadows",applyShadows)
    addToggle(pages.OPT,L("noEffects"),"NoEffects",applyEffects)
    addToggle(pages.OPT,L("noParticles"),"NoParticles",applyParticles)
    addToggle(pages.OPT,L("noLeaves"),"NoLeaves",applyLeaves)
    addSlider(pages.SET,L("maxDistance"),"MaxDistance",50,1000,25)
    addSlider(pages.SET,L("menuSize"),"MenuSize",0.6,1.4,0.05,function(v) return string.format("%.2f",v) end)
    addButton(pages.SET,L("language")..": "..Lang,function()
        Lang=(Lang=="RU") and "EN" or "RU" buildMenu() Main.Visible=true MenuBtn.Visible=false
    end)
    makeDraggable(Main,Header)
end

makeTapDrag(MenuBtn,function() if unlocked and Main then Main.Visible=true MenuBtn.Visible=false end end)

local function tryUnlock()
    if keyBox.Text==CORRECT_KEY then
        unlocked=true KeyFrame:Destroy() buildMenu() MenuBtn.Visible=true installHooks()
    else
        keyBox.Text="" keyHint.Text=L("wrong") task.delay(2,function() if keyHint then keyHint.Text="" end end)
    end
end
keyBtn.Activated:Connect(tryUnlock) keyBox.FocusLost:Connect(function(e) if e then tryUnlock() end end)

-- Главный цикл
local lastTarget=nil
RunService.RenderStepped:Connect(function()
    if not unlocked then return end
    
    if fovCircle then
        fovCircle.Visible=Config.Aimbot and Config.ShowFOV
        if fovCircle.Visible then fovCircle.Position=Camera.ViewportSize/2 fovCircle.Radius=Config.FOV end
    end
    
    if Config.ESP then
        updateESP()
        updateArrows()
    else
        clearArrows()
    end
    
    if Config.Aimbot then
        local keep = lastTarget and lastTarget.part and lastTarget.part.Parent and lastTarget.target.humanoid.Health > 0
        if not keep then lastTarget = getAimTarget() end
        if lastTarget and lastTarget.part then
            local goal=CFrame.new(Camera.CFrame.Position,lastTarget.part.Position)
            if Config.LockAim then Camera.CFrame=goal else Camera.CFrame=Camera.CFrame:Lerp(goal,math.clamp(Config.Smoothness,0.01,1)) end
        end
    else
        lastTarget = nil
    end
end)
