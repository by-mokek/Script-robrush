--[[ by mokek | Rob Rush | v12.0 SILENT UPDATE ]]
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Lighting=game:GetService("Lighting")
local LP=Players.LocalPlayer
local Camera=workspace.CurrentCamera
local CORRECT_KEY="1234%"
local unlocked=false
local Lang="RU"

-- Переменные для хуков (объявлены заранее)
local silentTargetPos=nil
local silentTargetPart=nil
local lastAimTarget=nil

local Config={
    Aimbot=false,LockAim=true,SilentAim=false,WallCheck=false,TeamCheck=false,ShowFOV=true,
    FOV=250,Smoothness=0.5,TargetPart="Head",MaxDistance=400,
    NoRecoil=false,NoSpread=false,
    ESP=false,ShowBox=true,ShowName=true,ShowDist=true,ShowHealth=true,ShowSkeleton=false,ShowArrows=false,
    NoGrass=false,NoLeaves=false,NoEffects=false,NoParticles=false,NoShadows=false,NoDecals=false,
    MenuSize=1.0,MenuTransparency=0,
}

local T={
    RU={
        keyTitle="BY MOKEK",keySub="Введите ключ",keyPh="Ключ...",enter="ВОЙТИ",wrong="Неверный ключ!",
        aimTab="АИМ",espTab="ЕСП",wpnTab="ОРУЖИЕ",optTab="ОПТ",setTab="НАСТР",
        aimbot="Аимбот",lockAim="Жёсткий лок",silentAim="Магические пули",
        wallCheck="Сквозь стены",teamCheck="Проверка команды",showFOV="FOV круг",
        fov="FOV",smooth="Плавность",target="Часть тела",
        noRecoil="Нет отдачи",noSpread="Нет разброса",
        playerESP="ЕСП игроков",showBox="Рамка",showName="Имя",showDist="Дистанция",
        showHealth="Здоровье",showSkeleton="Скелет",showArrows="Стрелки",
        noGrass="Убрать траву",noLeaves="Листья/кусты",noEffects="Эффекты",
        noParticles="Частицы",noShadows="Тени",noDecals="Детали",
        menuSize="Размер меню",menuTransp="Прозрачность",language="Язык",maxDistance="Дальность (м)",
        saveCfg="Сохранить конфиг",loadCfg="Загрузить конфиг",resetCfg="Сбросить всё",
    },
    EN={
        keyTitle="BY MOKEK",keySub="Enter key",keyPh="Key...",enter="ENTER",wrong="Wrong key!",
        aimTab="AIM",espTab="ESP",wpnTab="WEAPON",optTab="OPT",setTab="SETTINGS",
        aimbot="Aimbot",lockAim="Hard Lock",silentAim="Silent Aim",
        wallCheck="Through Walls",teamCheck="Team Check",showFOV="FOV Circle",
        fov="FOV",smooth="Smoothness",target="Target Part",
        noRecoil="No Recoil",noSpread="No Spread",
        playerESP="Player ESP",showBox="Box",showName="Name",showDist="Distance",
        showHealth="Health",showSkeleton="Skeleton",showArrows="Arrows",
        noGrass="No Grass",noLeaves="Leaves/Bushes",noEffects="No Effects",
        noParticles="No Particles",noShadows="No Shadows",noDecals="No Decals",
        menuSize="Menu Size",menuTransp="Transparency",language="Language",maxDistance="Max Distance",
        saveCfg="Save Config",loadCfg="Load Config",resetCfg="Reset All",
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
        if i.Target and i.Target:IsA("TextButton") then return end
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            dr=true ds=i.Position sp=f.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dr and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=i.Position-ds
            f.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dr=false end
    end)
end
local function makeTapDrag(btn,onTap)
    local dr,ds,sp,mv=false,nil,nil,false
    btn.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            dr=true ds=i.Position sp=btn.Position mv=false
        end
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

-- ========== KEY WINDOW ==========
local KeyFrame=Instance.new("Frame")
KeyFrame.Size=UDim2.fromOffset(300,240)
KeyFrame.Position=UDim2.new(0.5,-150,0.5,-120)
KeyFrame.BackgroundColor3=Color3.fromRGB(12,10,18)
KeyFrame.Active=true KeyFrame.Parent=GUI
corner(KeyFrame,12)
local ks=Instance.new("UIStroke",KeyFrame) ks.Color=Color3.fromRGB(200,20,45) ks.Thickness=1.5
local kg=Instance.new("UIGradient",KeyFrame)
kg.Color=ColorSequence.new{
    ColorSequenceKeypoint.new(0,Color3.fromRGB(200,20,45)),
    ColorSequenceKeypoint.new(0.5,Color3.fromRGB(12,10,18)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(120,30,150)),
}
label(KeyFrame,L("keyTitle"),UDim2.fromOffset(0,12),UDim2.new(1,0,0,32),Enum.Font.GothamBold,Color3.fromRGB(255,60,80),Enum.TextXAlignment.Center,20)
local keySub=label(KeyFrame,L("keySub"),UDim2.fromOffset(0,46),UDim2.new(1,0,0,16),Enum.Font.Gotham,Color3.fromRGB(180,180,200),Enum.TextXAlignment.Center,11)
local langRow=Instance.new("Frame")
langRow.Size=UDim2.new(1,-20,0,32) langRow.Position=UDim2.fromOffset(10,70)
langRow.BackgroundColor3=Color3.fromRGB(22,20,30) langRow.Parent=KeyFrame
corner(langRow,8)
local ruBtn=Instance.new("TextButton")
ruBtn.Size=UDim2.new(0.5,-4,1,-8) ruBtn.Position=UDim2.fromOffset(4,4)
ruBtn.BackgroundColor3=Color3.fromRGB(200,20,45) ruBtn.Text="RU" ruBtn.TextColor3=Color3.new(1,1,1)
ruBtn.Font=Enum.Font.GothamBold ruBtn.TextSize=12 ruBtn.Parent=langRow
corner(ruBtn,6)
local enBtn=Instance.new("TextButton")
enBtn.Size=UDim2.new(0.5,-4,1,-8) enBtn.Position=UDim2.new(0.5,0,0,4)
enBtn.BackgroundColor3=Color3.fromRGB(40,35,50) enBtn.Text="EN" enBtn.TextColor3=Color3.new(1,1,1)
enBtn.Font=Enum.Font.GothamBold enBtn.TextSize=12 enBtn.Parent=langRow
corner(enBtn,6)
local keyBox=Instance.new("TextBox")
keyBox.Size=UDim2.new(1,-20,0,36) keyBox.Position=UDim2.fromOffset(10,110)
keyBox.BackgroundColor3=Color3.fromRGB(25,22,32)
keyBox.PlaceholderText=L("keyPh") keyBox.PlaceholderColor3=Color3.fromRGB(120,120,140)
keyBox.Text="" keyBox.TextColor3=Color3.new(1,1,1)
keyBox.Font=Enum.Font.Gotham keyBox.TextSize=14 keyBox.ClearTextOnFocus=false
keyBox.Parent=KeyFrame corner(keyBox,8)
local keyBtn=Instance.new("TextButton")
keyBtn.Size=UDim2.new(1,-20,0,38) keyBtn.Position=UDim2.fromOffset(10,156)
keyBtn.BackgroundColor3=Color3.fromRGB(200,20,45)
keyBtn.Text=L("enter") keyBtn.TextColor3=Color3.new(1,1,1)
keyBtn.Font=Enum.Font.GothamBold keyBtn.TextSize=14 keyBtn.Parent=KeyFrame
corner(keyBtn,8)
local keyHint=label(KeyFrame,"",UDim2.fromOffset(0,202),UDim2.new(1,0,0,20),Enum.Font.Gotham,Color3.fromRGB(255,80,80),Enum.TextXAlignment.Center,12)

local function refreshKeyLang()
    keySub.Text=L("keySub") keyBox.PlaceholderText=L("keyPh") keyBtn.Text=L("enter")
    ruBtn.BackgroundColor3=(Lang=="RU") and Color3.fromRGB(200,20,45) or Color3.fromRGB(40,35,50)
    enBtn.BackgroundColor3=(Lang=="EN") and Color3.fromRGB(200,20,45) or Color3.fromRGB(40,35,50)
end
ruBtn.Activated:Connect(function() Lang="RU"; refreshKeyLang() end)
enBtn.Activated:Connect(function() Lang="EN"; refreshKeyLang() end)
makeDraggable(KeyFrame,keySub)

-- ========== MENU BUTTON ==========
local MenuBtn=Instance.new("TextButton")
MenuBtn.Size=UDim2.fromOffset(56,56) MenuBtn.Position=UDim2.new(0,12,0.5,-28)
MenuBtn.BackgroundColor3=Color3.fromRGB(25,15,35) MenuBtn.Text=""
MenuBtn.Visible=false MenuBtn.Parent=GUI corner(MenuBtn,14)
local bs=Instance.new("UIStroke",MenuBtn) bs.Color=Color3.fromRGB(200,20,45) bs.Thickness=1.5
local bg=Instance.new("UIGradient",MenuBtn)
bg.Color=ColorSequence.new{
    ColorSequenceKeypoint.new(0,Color3.fromRGB(200,20,45)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(120,30,150)),
}
bg.Rotation=45
local il=Instance.new("UIListLayout",MenuBtn)
il.FillDirection=Enum.FillDirection.Vertical il.Padding=UDim.new(0,3)
il.HorizontalAlignment=Enum.HorizontalAlignment.Center
il.VerticalAlignment=Enum.VerticalAlignment.Center
for i=1,3 do
    local bar=Instance.new("Frame")
    bar.Size=UDim2.fromOffset(26,3) bar.BackgroundColor3=Color3.new(1,1,1)
    bar.BorderSizePixel=0 bar.Parent=MenuBtn corner(bar,2)
end

-- ========== TARGETS ==========
local cachedTargets={} local lastTargetScan=0
local function collectTargets()
    local list={} local myChar=LP.Character local myTeam=LP.Team
    local seen={} local camPos=Camera.CFrame.Position local maxDist=Config.MaxDistance
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP then
            local char=p.Character
            if char and not seen[char] then
                local hum=char:FindFirstChildOfClass("Humanoid")
                local root=char:FindFirstChild("HumanoidRootPart")
                local head=char:FindFirstChild("Head")
                if hum and hum.Health>0 and root then
                    local skip=Config.TeamCheck and myTeam and p.Team and p.Team==myTeam
                    if not skip and (root.Position-camPos).Magnitude<=maxDist then
                        table.insert(list,{character=char,humanoid=hum,root=root,head=head,player=p,name=p.Name,team=p.Team,isNPC=false})
                        seen[char]=true
                    end
                end
            end
        end
    end
    for _,obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and not seen[obj] and obj~=myChar then
            local hum=obj:FindFirstChildOfClass("Humanoid")
            local root=obj:FindFirstChild("HumanoidRootPart")
            local head=obj:FindFirstChild("Head")
            if hum and root and hum.Health>0 then
                local plr=Players:GetPlayerFromCharacter(obj)
                if not plr and (root.Position-camPos).Magnitude<=maxDist then
                    table.insert(list,{character=obj,humanoid=hum,root=root,head=head,player=nil,name=obj.Name,team=nil,isNPC=true})
                    seen[obj]=true
                end
            end
        end
    end
    return list
end
local function getTargets()
    local now=os.clock()
    if now-lastTargetScan>=0.25 then
        cachedTargets=collectTargets() lastTargetScan=now
    end
    return cachedTargets
end
local function isVisible(char,part)
    if not Config.WallCheck then return true end
    local params=RaycastParams.new()
    local ignore={char}
    local cp=workspace:FindFirstChild("CombatProjectiles"); if cp then table.insert(ignore,cp) end
    local wd=workspace:FindFirstChild("WeaponDisplays"); if wd then table.insert(ignore,wd) end
    local vh=workspace:FindFirstChild("Vehicles"); if vh then table.insert(ignore,vh) end
    params.FilterDescendantsInstances=ignore
    local ok,ft=pcall(function() return Enum.RaycastFilterType.Exclude end)
    params.FilterType=ok and ft or Enum.RaycastFilterType.Blacklist
    return workspace:Raycast(Camera.CFrame.Position,part.Position-Camera.CFrame.Position,params)==nil
end
local function getAimTarget()
    local best,bestScore=nil,math.huge
    local center=Camera.ViewportSize/2
    for _,t in ipairs(getTargets()) do
        local part=t.character:FindFirstChild(Config.TargetPart)
        if not part then part=t.head or t.root end
        if part and isVisible(t.character,part) then
            local pos,on=Camera:WorldToViewportPoint(part.Position)
            if on then
                local delta=(Vector2.new(pos.X,pos.Y)-center).Magnitude
                if delta<=Config.FOV and delta<bestScore then
                    bestScore=delta best={part=part,target=t}
                end
            end
        end
    end
    return best
end
local function getSilentTarget()
    local best,bestDist=nil,math.huge
    for _,t in ipairs(getTargets()) do
        local part=t.character:FindFirstChild(Config.TargetPart)
        if not part then part=t.head or t.root end
        if part and isVisible(t.character,part) then
            local d=(part.Position-Camera.CFrame.Position).Magnitude
            if d<bestDist then bestDist=d best={part=part,target=t} end
        end
    end
    return best
end

local function updateSilentTarget()
    if not Config.SilentAim then
        silentTargetPos=nil silentTargetPart=nil return
    end
    local best=getSilentTarget()
    if best then silentTargetPos=best.part.Position silentTargetPart=best.part
    else silentTargetPos=nil silentTargetPart=nil end
end

-- ========== FIRING ==========
local isFiring=false local lastShotTime=0
UIS.InputBegan:Connect(function(i,gpe)
    if gpe then return end
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        isFiring=true lastShotTime=os.clock()
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        isFiring=false
    end
end)

-- ========== MEGA HOOKS (Всё для Сайлент Аима) ==========
local hooksInstalled=false
local function installHooks()
    if hooksInstalled or not hookmetamethod or not checkcaller then return end
    hooksInstalled=true

    -- 1. Хук на камеру (отдача)
    pcall(function()
        local preShotCF=Camera.CFrame
        local oldNewIndex
        oldNewIndex=hookmetamethod(game,"__newindex",function(self,key,value)
            if not checkcaller() and self==Camera and key=="CFrame" and typeof(value)=="CFrame" then
                if unlocked and Config.NoRecoil and (isFiring or (os.clock()-lastShotTime)<0.15) then
                    return oldNewIndex(self,key,CFrame.new(value.Position)*preShotCF.Rotation)
                end
                preShotCF=value
            end
            return oldNewIndex(self,key,value)
        end)
    end)

    -- 2. Хук на мышь
    pcall(function()
        local mouse=LP:GetMouse()
        local oldIndex
        oldIndex=hookmetamethod(game,"__index",function(self,key)
            if not checkcaller() and unlocked and Config.SilentAim and silentTargetPos then
                if self==mouse then
                    if key=="Hit" then return CFrame.new(silentTargetPos) end
                    if key=="Target" then return silentTargetPart end
                end
            end
            return oldIndex(self,key)
        end)
    end)

    -- 3. Мега-хук на все вызовы (Ray, ScreenPointToRay, FireServer)
    pcall(function()
        local oldNamecall
        oldNamecall=hookmetamethod(game,"__namecall",function(self,...)
            if checkcaller() then return oldNamecall(self,...) end
            local method
            pcall(function() method=getnamecallmethod() end)

            -- САЙЛЕНТ АИМ
            if unlocked and Config.SilentAim and silentTargetPos then
                -- А) Лучи камеры
                if (method=="ScreenPointToRay" or method=="ViewportPointToRay") and self==Camera then
                    local origin = Camera.CFrame.Position
                    local dir = (silentTargetPos - origin).Unit
                    return Ray.new(origin, dir)
                end
                
                -- Б) Рейкаст воркспейса
                if method=="Raycast" and self==workspace then
                    local origin, direction, params = ...
                    local newDir = silentTargetPos - origin
                    if newDir.Magnitude > 0.1 then
                        return oldNamecall(self, origin, newDir.Unit * direction.Magnitude, params)
                    end
                end

                -- В) Старые методы поиска деталей (FindPartOnRay)
                if method=="FindPartOnRay" or method=="FindPartOnRayWithIgnoreList" or method=="FindPartOnRayWithWhitelist" then
                    local ray, ignoreList, ... = ...
                    if typeof(ray) == "Ray" then
                        local newRay = Ray.new(ray.Origin, (silentTargetPos - ray.Origin).Unit * ray.Direction.Magnitude)
                        return oldNamecall(self, newRay, ignoreList, ...)
                    end
                end

                -- Г) Серверные события (FireServer)
                if method=="FireServer" or method=="InvokeServer" then
                    local args={...}
                    local modified=false
                    for i,arg in ipairs(args) do
                        local tp=typeof(arg)
                        if tp=="CFrame" then args[i]=CFrame.new(silentTargetPos) modified=true
                        elseif tp=="Vector3" then args[i]=silentTargetPos modified=true end
                    end
                    if modified then return oldNamecall(self,table.unpack(args)) end
                end
            end

            -- NO SPREAD (Отдельный хук на рейкаст, если Сайлент выключен)
            if method=="Raycast" and self==workspace and unlocked and Config.NoSpread then
                local targetPos = silentTargetPos or (lastAimTarget and lastAimTarget.part and lastAimTarget.part.Position)
                if targetPos then
                    local origin, direction, params = ...
                    local newDir = targetPos - origin
                    if newDir.Magnitude > 0.1 then
                        return oldNamecall(self, origin, newDir.Unit * direction.Magnitude, params)
                    end
                end
            end

            return oldNamecall(self,...)
        end)
    end)
    print("[by mokek] Mega Hooks Installed")
end

-- ========== ESP ==========
local fovCircle=nil
if hasDrawing then
    fovCircle=Drawing.new("Circle")
    fovCircle.Thickness=1.2 fovCircle.NumSides=48 fovCircle.Transparency=0.6
    fovCircle.Color=Color3.fromRGB(200,20,45) fovCircle.Filled=false fovCircle.Visible=false
end
local espData={} local arrowData={}
local function clearESPFor(char)
    local d=espData[char]
    if d then for _,o in pairs(d) do safeRemove(o) end espData[char]=nil end
    local a=arrowData[char]
    if a then for _,o in pairs(a) do safeRemove(o) end arrowData[char]=nil end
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
    local alive={}
    for _,t in ipairs(getTargets()) do
        local char=t.character alive[char]=true
        local head=t.head local root=t.root
        if head and root then
            local top,o1=Camera:WorldToViewportPoint(head.Position+Vector3.new(0,0.5,0))
            local bot,o2=Camera:WorldToViewportPoint(root.Position-Vector3.new(0,3,0))
            if o1 and o2 then
                local h=math.abs(bot.Y-top.Y) local w=h*0.55
                local x=top.X-w/2 local y=top.Y
                local d=espData[char]
                if not d then
                    d={box=Drawing.new("Square"),name=Drawing.new("Text"),dist=Drawing.new("Text"),
                       hpBg=Drawing.new("Square"),hpFill=Drawing.new("Square"),skeleton=createSkel(char)}
                    d.box.Thickness=1.5 d.box.Color=Color3.fromRGB(200,20,45) d.box.Filled=false
                    d.name.Size=12 d.name.Center=true d.name.Outline=true d.name.Color=Color3.new(1,1,1)
                    d.dist.Size=10 d.dist.Center=true d.dist.Outline=true d.dist.Color=Color3.fromRGB(220,220,220)
                    d.hpBg.Color=Color3.fromRGB(20,20,20) d.hpBg.Filled=true
                    d.hpFill.Filled=true
                    espData[char]=d
                end
                d.box.Visible=Config.ShowBox
                if Config.ShowBox then d.box.Size=Vector2.new(w,h) d.box.Position=Vector2.new(x,y) end
                d.name.Visible=Config.ShowName
                if Config.ShowName then d.name.Text=t.name d.name.Position=Vector2.new(top.X,y-15) end
                d.dist.Visible=Config.ShowDist
                if Config.ShowDist then
                    local dist=(root.Position-Camera.CFrame.Position).Magnitude
                    d.dist.Text=string.format("[%d]",math.floor(dist))
                    d.dist.Position=Vector2.new(top.X,y+h+2)
                end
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
                            sk.line.Visible=true
                            sk.line.From=Vector2.new(s1.X,s1.Y) sk.line.To=Vector2.new(s2.X,s2.Y)
                        else sk.line.Visible=false end
                    else sk.line.Visible=false end
                end
            else clearESPFor(char) end
        end
    end
    for char in pairs(espData) do if not alive[char] then clearESPFor(char) end end
end
local function updateArrows()
    if not (Config.ESP and Config.ShowArrows and hasDrawing) then
        for char in pairs(arrowData) do for _,o in pairs(arrowData[char]) do safeRemove(o) end arrowData[char]=nil end
        return
    end
    local vs=Camera.ViewportSize local center=vs/2 local alive={}
    for _,t in ipairs(getTargets()) do
        local char=t.character local root=t.root
        if root then
            alive[char]=true
            local pos,on=Camera:WorldToViewportPoint(root.Position)
            local a=arrowData[char]
            if not a then
                a={tri=Drawing.new("Triangle")}
                a.tri.Filled=true a.tri.Color=Color3.fromRGB(255,60,80)
                arrowData[char]=a
            end
            if not on then
                local dir=Vector2.new(pos.X,pos.Y)-center
                if dir.Magnitude>0 then dir=dir.Unit else dir=Vector2.new(1,0) end
                local margin=40
                local maxX=vs.X/2-margin local maxY=vs.Y/2-margin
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

-- ========== OPTIMIZATION ==========
local saved={grass=nil,shadows=nil,fogEnd=nil,effects={},particles={},decals={},leaves={}}
local function applyGrass(on)
    pcall(function()
        if on then
            if saved.grass==nil then saved.grass=workspace.Terrain.Decoration end
            workspace.Terrain.Decoration=false
        else
            if saved.grass~=nil then workspace.Terrain.Decoration=saved.grass saved.grass=nil end
        end
    end)
end
local function applyShadows(on)
    pcall(function()
        if on then
            if saved.shadows==nil then saved.shadows=Lighting.GlobalShadows end
            if saved.fogEnd==nil then saved.fogEnd=Lighting.FogEnd end
            Lighting.GlobalShadows=false Lighting.FogEnd=1e6
        else
            if saved.shadows~=nil then Lighting.GlobalShadows=saved.shadows saved.shadows=nil end
            if saved.fogEnd~=nil then Lighting.FogEnd=saved.fogEnd saved.fogEnd=nil end
        end
    end)
end
local function applyEffects(on)
    pcall(function()
        if on then
            for _,v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") then
                    if saved.effects[v]==nil then saved.effects[v]=v.Enabled end
                    v.Enabled=false
                end
            end
        else
            for obj,was in pairs(saved.effects) do pcall(function() if obj.Parent then obj.Enabled=was end end) end
            saved.effects={}
        end
    end)
end
local function applyParticles(on)
    pcall(function()
        if on then
            for _,obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire")
                or obj:IsA("Sparkles") or obj:IsA("Beam") or obj:IsA("Trail") then
                    if saved.particles[obj]==nil then saved.particles[obj]=obj.Enabled end
                    obj.Enabled=false
                end
            end
        else
            for obj,was in pairs(saved.particles) do pcall(function() if obj.Parent then obj.Enabled=was end end) end
            saved.particles={}
        end
    end)
end
local function applyDecals(on)
    pcall(function()
        if on then
            for _,obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Decal") or obj:IsA("Texture") then
                    if saved.decals[obj]==nil then saved.decals[obj]=obj.Transparency end
                    obj.Transparency=1
                end
            end
        else
            for obj,t in pairs(saved.decals) do pcall(function() if obj.Parent then obj.Transparency=t end end) end
            saved.decals={}
        end
    end)
end
local function isLeafOrBush(obj)
    if not (obj:IsA("BasePart") or obj:IsA("UnionOperation") or obj:IsA("MeshPart")) then return false end
    local n=obj.Name:lower()
    if n:find("trunk") or n:find("wood") or n:find("branch") or n:find("log") then return false end
    if n:find("leaf") or n:find("leaves") or n:find("foliage") or n:find("bush")
    or n:find("shrub") or n:find("hedge") or n:find("plant") or n:find("fern") or n:find("vine") then
        return true
    end
    return false
end
local function applyLeaves(on)
    pcall(function()
        if on then
            if saved.grass==nil then saved.grass=workspace.Terrain.Decoration end
            workspace.Terrain.Decoration=false
            for _,obj in ipairs(workspace:GetDescendants()) do
                if isLeafOrBush(obj) then
                    if saved.leaves[obj]==nil then saved.leaves[obj]=obj.Transparency end
                    obj.Transparency=1
                end
            end
        else
            if saved.grass~=nil then workspace.Terrain.Decoration=saved.grass saved.grass=nil end
            for obj,t in pairs(saved.leaves) do pcall(function() if obj.Parent then obj.Transparency=t end end) end
            saved.leaves={}
        end
    end)
end
workspace.DescendantAdded:Connect(function(obj)
    if not unlocked then return end
    pcall(function()
        if Config.NoParticles and (obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire")
        or obj:IsA("Sparkles") or obj:IsA("Beam") or obj:IsA("Trail")) then
            if saved.particles[obj]==nil then saved.particles[obj]=obj.Enabled end
            obj.Enabled=false
        end
        if Config.NoDecals and (obj:IsA("Decal") or obj:IsA("Texture")) then
            if saved.decals[obj]==nil then saved.decals[obj]=obj.Transparency end
            obj.Transparency=1
        end
        if Config.NoLeaves and isLeafOrBush(obj) then
            if saved.leaves[obj]==nil then saved.leaves[obj]=obj.Transparency end
            obj.Transparency=1
        end
    end)
end)

-- ========== WEAPON MODS ==========
local function applyWeaponMods()
    if not (Config.NoRecoil or Config.NoSpread) then return end
    local char=LP.Character if not char then return end
    for _,tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") then
            for _,sn in ipairs({"Settings","Setting","Config"}) do
                local so=tool:FindFirstChild(sn)
                if so and so:IsA("ModuleScript") then
                    pcall(function()
                        local s=require(so)
                        if type(s)~="table" then return end
                        if Config.NoRecoil then
                            if s.Recoil~=nil then s.Recoil=0 end
                            if s.Kick~=nil then s.Kick=0 end
                            if s.CameraShake~=nil then s.CameraShake=0 end
                        end
                        if Config.NoSpread then
                            if s.Spread~=nil then s.Spread=0 end
                            if s.SpreadX~=nil then s.SpreadX=0 end
                            if s.SpreadY~=nil then s.SpreadY=0 end
                            if s.Accuracy~=nil then s.Accuracy=100 end
                            if s.Scatter~=nil then s.Scatter=0 end
                        end
                    end)
                end
            end
            for _,obj in ipairs(tool:GetDescendants()) do
                pcall(function()
                    if obj:IsA("NumberValue") then
                        local n=obj.Name:lower()
                        if Config.NoRecoil and (n:find("recoil") or n:find("kick") or n:find("camera")) then obj.Value=0 end
                        if Config.NoSpread and (n:find("spread") or n:find("scatter")) then obj.Value=0 end
                    end
                    if obj:IsA("Vector3Value") then
                        local n=obj.Name:lower()
                        if Config.NoRecoil and (n:find("recoil") or n:find("kick")) then obj.Value=Vector3.zero end
                        if Config.NoSpread and (n:find("spread") or n:find("scatter")) then obj.Value=Vector3.zero end
                    end
                end)
            end
        end
    end
end

-- ========== MENU ==========
local Main,uiscale,headerGrad
local refreshCbs={}
local function refreshAll()
    for _,f in ipairs(refreshCbs) do pcall(f) end
    if uiscale then uiscale.Scale=Config.MenuSize end
    if Main then Main.BackgroundTransparency=Config.MenuTransparency end
end
local function buildMenu()
    if Main then Main:Destroy() end
    refreshCbs={}
    Main=Instance.new("Frame")
    Main.Size=UDim2.fromOffset(300,420) Main.Position=UDim2.new(0.5,-150,0.5,-210)
    Main.BackgroundColor3=Color3.fromRGB(12,10,18) Main.BackgroundTransparency=Config.MenuTransparency
    Main.Active=true Main.ClipsDescendants=true Main.Visible=false Main.Parent=GUI
    corner(Main,12)
    uiscale=Instance.new("UIScale",Main) uiscale.Scale=Config.MenuSize
    local ms=Instance.new("UIStroke",Main) ms.Color=Color3.fromRGB(200,20,45) ms.Thickness=1.5
    local Header=Instance.new("Frame")
    Header.Size=UDim2.new(1,0,0,52) Header.BackgroundColor3=Color3.fromRGB(200,20,45)
    Header.BorderSizePixel=0 Header.Parent=Main corner(Header,12)
    local hfix=Instance.new("Frame")
    hfix.Size=UDim2.new(1,0,0,20) hfix.Position=UDim2.new(0,0,1,-20)
    hfix.BackgroundColor3=Color3.fromRGB(200,20,45) hfix.BorderSizePixel=0 hfix.Parent=Header
    headerGrad=Instance.new("UIGradient",Header)
    headerGrad.Color=ColorSequence.new{
        ColorSequenceKeypoint.new(0,Color3.fromRGB(200,20,45)),
        ColorSequenceKeypoint.new(0.5,Color3.fromRGB(12,10,18)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(120,30,150)),
    }
    label(Header,"BY MOKEK",UDim2.fromOffset(14,6),UDim2.new(1,-70,0,22),Enum.Font.GothamBold,Color3.new(1,1,1),Enum.TextXAlignment.Left,17)
    label(Header,"ROB RUSH v12.0",UDim2.fromOffset(14,28),UDim2.new(1,-70,0,14),Enum.Font.Gotham,Color3.fromRGB(230,200,220),Enum.TextXAlignment.Left,10)
    local closeBtn=Instance.new("TextButton")
    closeBtn.Size=UDim2.fromOffset(26,26) closeBtn.Position=UDim2.new(1,-34,0,13)
    closeBtn.BackgroundColor3=Color3.fromRGB(0,0,0) closeBtn.BackgroundTransparency=0.5
    closeBtn.Text="X" closeBtn.TextColor3=Color3.new(1,1,1)
    closeBtn.Font=Enum.Font.GothamBold closeBtn.TextSize=14 closeBtn.Parent=Header
    corner(closeBtn,6)
    closeBtn.Activated:Connect(function() Main.Visible=false MenuBtn.Visible=true end)
    local TabBar=Instance.new("Frame")
    TabBar.Size=UDim2.new(1,-20,0,32) TabBar.Position=UDim2.fromOffset(10,60)
    TabBar.BackgroundColor3=Color3.fromRGB(20,17,28) TabBar.Parent=Main
    corner(TabBar,8)
    local tbl=Instance.new("UIListLayout",TabBar)
    tbl.FillDirection=Enum.FillDirection.Horizontal tbl.Padding=UDim.new(0,2)
    tbl.HorizontalAlignment=Enum.HorizontalAlignment.Center
    tbl.VerticalAlignment=Enum.VerticalAlignment.Center
    local pages,tabs={},{}
    local function makePage()
        local p=Instance.new("ScrollingFrame")
        p.Size=UDim2.new(1,-20,1,-110) p.Position=UDim2.fromOffset(10,100)
        p.BackgroundTransparency=1 p.BorderSizePixel=0
        p.ScrollBarThickness=2 p.ScrollBarImageColor3=Color3.fromRGB(200,20,45)
        p.ScrollBarImageTransparency=0.5 p.CanvasSize=UDim2.new(0,0,0,0)
        p.Visible=false p.Parent=Main
        local l=Instance.new("UIListLayout",p)
        l.Padding=UDim.new(0,6) l.SortOrder=Enum.SortOrder.LayoutOrder
        l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            p.CanvasSize=UDim2.new(0,0,0,l.AbsoluteContentSize.Y+12)
        end)
        return p
    end
    pages.AIM=makePage() pages.ESP=makePage() pages.WPN=makePage()
    pages.OPT=makePage() pages.SET=makePage()
    local function selectTab(id)
        for tid,btn in pairs(tabs) do
            btn.BackgroundColor3=(tid==id) and Color3.fromRGB(200,20,45) or Color3.fromRGB(20,17,28)
        end
        for pid,page in pairs(pages) do page.Visible=(pid==id) end
    end
    for _,tab in ipairs({{id="AIM",txt=L("aimTab")},{id="ESP",txt=L("espTab")},
        {id="WPN",txt=L("wpnTab")},{id="OPT",txt=L("optTab")},{id="SET",txt=L("setTab")}}) do
        local b=Instance.new("TextButton")
        b.Size=UDim2.new(0.2,-3,1,-6)
        b.BackgroundColor3=Color3.fromRGB(20,17,28)
        b.Text=tab.txt b.TextColor3=Color3.new(1,1,1)
        b.Font=Enum.Font.GothamBold b.TextSize=9 b.Parent=TabBar
        corner(b,6) tabs[tab.id]=b
        b.Activated:Connect(function() selectTab(tab.id) end)
    end
    selectTab("AIM")
    local function addToggle(parent,text,key,onChange)
        local row=Instance.new("Frame")
        row.Size=UDim2.new(1,-4,0,40) row.BackgroundColor3=Color3.fromRGB(20,17,28)
        row.Parent=parent corner(row,8)
        label(row,text,UDim2.fromOffset(12,0),UDim2.new(1,-70,1,0),Enum.Font.Gotham,Color3.new(1,1,1),Enum.TextXAlignment.Left,12)
        local track=Instance.new("Frame")
        track.Size=UDim2.fromOffset(38,20) track.Position=UDim2.new(1,-50,0.5,-10)
        track.BackgroundColor3=Color3.fromRGB(45,40,55) track.Parent=row
        corner(track,10)
        local knob=Instance.new("Frame")
        knob.Size=UDim2.fromOffset(16,16) knob.Position=UDim2.fromOffset(2,2)
        knob.BackgroundColor3=Color3.new(1,1,1) knob.Parent=track
        corner(knob,8)
        local btn=Instance.new("TextButton")
        btn.Size=UDim2.fromScale(1,1) btn.BackgroundTransparency=1 btn.Text="" btn.Parent=row
        local function refresh()
            local on=Config[key]
            track.BackgroundColor3=on and Color3.fromRGB(200,20,45) or Color3.fromRGB(45,40,55)
            knob.Position=on and UDim2.fromOffset(20,2) or UDim2.fromOffset(2,2)
        end
        refresh() table.insert(refreshCbs,refresh)
        btn.Activated:Connect(function()
            Config[key]=not Config[key] refresh()
            if onChange then onChange(Config[key]) end
        end)
    end
    local function addSlider(parent,text,key,min,max,step,fmt)
        local row=Instance.new("Frame")
        row.Size=UDim2.new(1,-4,0,56) row.BackgroundColor3=Color3.fromRGB(20,17,28)
        row.Parent=parent corner(row,8)
        label(row,text,UDim2.fromOffset(12,5),UDim2.new(1,-90,0,18),Enum.Font.Gotham,Color3.new(1,1,1),Enum.TextXAlignment.Left,12)
        local valLbl=label(row,fmt and fmt(Config[key]) or tostring(Config[key]),
            UDim2.new(1,-90,0,18),UDim2.fromOffset(76,5),Enum.Font.GothamBold,Color3.fromRGB(230,60,100),Enum.TextXAlignment.Right,12)
        local bar=Instance.new("Frame")
        bar.Size=UDim2.new(1,-24,0,5) bar.Position=UDim2.new(0,12,1,-16)
        bar.BackgroundColor3=Color3.fromRGB(45,40,55) bar.Parent=row
        corner(bar,3)
        local fill=Instance.new("Frame")
        fill.Size=UDim2.new((Config[key]-min)/(max-min),0,1,0)
        fill.BackgroundColor3=Color3.fromRGB(200,20,45) fill.Parent=bar
        corner(fill,3)
        local hit=Instance.new("TextButton")
        hit.Size=UDim2.new(1,0,0,24) hit.Position=UDim2.new(0,0,0.5,-12)
        hit.BackgroundTransparency=1 hit.Text="" hit.Parent=bar
        local function setFromX(x)
            local ratio=math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1)
            local v=min+(max-min)*ratio
            if step>0 then v=math.floor(v/step+0.5)*step end
            Config[key]=v fill.Size=UDim2.new(ratio,0,1,0)
            valLbl.Text=fmt and fmt(v) or tostring(v)
            if key=="MenuSize" and uiscale then uiscale.Scale=v end
            if key=="MenuTransparency" and Main then Main.BackgroundTransparency=v end
        end
        local function refresh()
            local ratio=(Config[key]-min)/(max-min)
            fill.Size=UDim2.new(ratio,0,1,0)
            valLbl.Text=fmt and fmt(Config[key]) or tostring(Config[key])
        end
        refresh() table.insert(refreshCbs,refresh)
        local dragging=false
        hit.InputBegan:Connect(function(i)
            if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
                dragging=true setFromX(i.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
                setFromX(i.Position.X)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
        end)
    end
    local function addButton(parent,text,cb)
        local b=Instance.new("TextButton")
        b.Size=UDim2.new(1,-4,0,38) b.BackgroundColor3=Color3.fromRGB(30,25,40)
        b.Text=text b.TextColor3=Color3.new(1,1,1)
        b.Font=Enum.Font.Gotham b.TextSize=12 b.Parent=parent
        corner(b,8)
        b.Activated:Connect(function() cb(b) end)
        return b
    end
    addToggle(pages.AIM,L("aimbot"),"Aimbot")
    addToggle(pages.AIM,L("lockAim"),"LockAim")
    addToggle(pages.AIM,L("silentAim"),"SilentAim")
    addToggle(pages.AIM,L("wallCheck"),"WallCheck")
    addToggle(pages.AIM,L("teamCheck"),"TeamCheck")
    addToggle(pages.AIM,L("showFOV"),"ShowFOV")
    addSlider(pages.AIM,L("fov"),"FOV",30,400,5)
    addSlider(pages.AIM,L("smooth"),"Smoothness",0.05,0.6,0.01,function(v) return string.format("%.2f",v) end)
    addButton(pages.AIM,L("target")..": "..Config.TargetPart,function(b)
        local opts={"Head","HumanoidRootPart","UpperTorso","Torso"}
        local i=1 for j,k in ipairs(opts) do if k==Config.TargetPart then i=j break end end
        i=i%#opts+1 Config.TargetPart=opts[i]
        b.Text=L("target")..": "..Config.TargetPart
    end)
    addToggle(pages.ESP,L("playerESP"),"ESP")
    addToggle(pages.ESP,L("showBox"),"ShowBox")
    addToggle(pages.ESP,L("showName"),"ShowName")
    addToggle(pages.ESP,L("showDist"),"ShowDist")
    addToggle(pages.ESP,L("showHealth"),"ShowHealth")
    addToggle(pages.ESP,L("showSkeleton"),"ShowSkeleton")
    addToggle(pages.ESP,L("showArrows"),"ShowArrows")
    addToggle(pages.WPN,L("noRecoil"),"NoRecoil",function() applyWeaponMods() end)
    addToggle(pages.WPN,L("noSpread"),"NoSpread",function() applyWeaponMods() end)
    addToggle(pages.OPT,L("noGrass"),"NoGrass",applyGrass)
    addToggle(pages.OPT,L("noShadows"),"NoShadows",applyShadows)
    addToggle(pages.OPT,L("noEffects"),"NoEffects",applyEffects)
    addToggle(pages.OPT,L("noParticles"),"NoParticles",applyParticles)
    addToggle(pages.OPT,L("noDecals"),"NoDecals",applyDecals)
    addToggle(pages.OPT,L("noLeaves"),"NoLeaves",applyLeaves)
    addSlider(pages.SET,L("maxDistance"),"MaxDistance",50,1000,25)
    addSlider(pages.SET,L("menuSize"),"MenuSize",0.6,1.4,0.05,function(v) return string.format("%.2f",v) end)
    addSlider(pages.SET,L("menuTransp"),"MenuTransparency",0,0.7,0.05,function(v) return string.format("%.2f",v) end)
    addButton(pages.SET,L("language")..": "..Lang,function()
        local wasVisible=Main and Main.Visible
        Lang=(Lang=="RU") and "EN" or "RU"
        buildMenu()
        if Main then Main.Visible=wasVisible end
        MenuBtn.Visible=not (Main and Main.Visible)
    end)
    local CFG_PATH="mokek_rr.cfg"
    local function saveConfig()
        if not writefile then return end
        local str=""
        for k,v in pairs(Config) do
            if type(v)=="boolean" or type(v)=="number" or type(v)=="string" then
                str=str..k.."="..tostring(v).."\n"
            end
        end
        pcall(function() writefile(CFG_PATH,str) end)
    end
    local function loadConfig()
        if not readfile then return end
        local ok,data=pcall(readfile,CFG_PATH)
        if not ok or not data or data=="" then return end
        for k,v in data:gmatch("([^=]+)=([^\n]+)") do
            if Config[k]~=nil then
                if v=="true" then Config[k]=true
                elseif v=="false" then Config[k]=false
                else Config[k]=tonumber(v) or v end
            end
        end
        refreshAll()
    end
    local function resetConfig()
        for k,v in pairs(Config) do if type(v)=="boolean" then Config[k]=false end end
        Config.LockAim=true Config.ShowFOV=true Config.ShowBox=true Config.ShowName=true
        Config.ShowDist=true Config.ShowHealth=true
        Config.FOV=250 Config.Smoothness=0.5 Config.TargetPart="Head" Config.MaxDistance=400
        Config.MenuSize=1.0 Config.MenuTransparency=0
        refreshAll()
    end
    addButton(pages.SET,L("saveCfg"),saveConfig)
    addButton(pages.SET,L("loadCfg"),loadConfig)
    addButton(pages.SET,L("resetCfg"),resetConfig)
    makeDraggable(Main,Header)
end

makeTapDrag(MenuBtn,function()
    if not unlocked or not Main then return end
    Main.Visible=true MenuBtn.Visible=false
end)

local function tryUnlock()
    if keyBox.Text==CORRECT_KEY then
        unlocked=true KeyFrame:Destroy() buildMenu() MenuBtn.Visible=true
        installHooks()
    else
        keyBox.Text="" keyHint.Text=L("wrong")
        task.delay(2,function() if keyHint and keyHint.Parent then keyHint.Text="" end end)
    end
end
keyBtn.Activated:Connect(tryUnlock)
keyBox.FocusLost:Connect(function(e) if e then tryUnlock() end end)

-- ========== MAIN LOOP ==========
local frame=0 local lastWeaponCheck=0
RunService.RenderStepped:Connect(function()
    if not unlocked then return end
    frame=frame+1
    if frame%6==0 and headerGrad then
        local t=(math.sin(os.clock()*1.2)+1)/2
        local R=Color3.fromRGB(200,20,45) local B=Color3.fromRGB(12,10,18) local P=Color3.fromRGB(120,30,150)
        headerGrad.Color=ColorSequence.new{
            ColorSequenceKeypoint.new(0,R:Lerp(P,t)),
            ColorSequenceKeypoint.new(0.5,B),
            ColorSequenceKeypoint.new(1,P:Lerp(R,t)),
        }
    end
    if fovCircle then
        fovCircle.Visible=Config.Aimbot and Config.ShowFOV
        if fovCircle.Visible then
            fovCircle.Position=Camera.ViewportSize/2 fovCircle.Radius=Config.FOV
        end
    end
    if frame%2==0 then updateESP() updateArrows() end

    if Config.SilentAim then
        if frame%2==0 then updateSilentTarget() end
    else silentTargetPos=nil silentTargetPart=nil end

    if Config.Aimbot then
        local keep=lastAimTarget and lastAimTarget.part and lastAimTarget.part.Parent
            and lastAimTarget.target.humanoid.Health>0
            and (lastAimTarget.part.Position-Camera.CFrame.Position).Magnitude<=Config.MaxDistance
        if not keep then
            if frame%2==0 then lastAimTarget=getAimTarget() end
        end
        if lastAimTarget and lastAimTarget.part and lastAimTarget.part.Parent then
            pcall(function()
                local goal=CFrame.new(Camera.CFrame.Position,lastAimTarget.part.Position)
                if Config.LockAim then Camera.CFrame=goal
                else Camera.CFrame=Camera.CFrame:Lerp(goal,math.clamp(Config.Smoothness,0.01,1)) end
            end)
        end
    else lastAimTarget=nil end

    if (Config.NoRecoil or Config.NoSpread) and os.clock()-lastWeaponCheck>1 then
        lastWeaponCheck=os.clock() applyWeaponMods()
    end
end)

UIS.InputBegan:Connect(function(i,gpe)
    if gpe or not unlocked or not Main then return end
    if i.KeyCode==Enum.KeyCode.RightShift then
        Main.Visible=not Main.Visible MenuBtn.Visible=not Main.Visible
    end
end)
