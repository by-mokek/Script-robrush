--[[ by mokek | Rob Rush | Delta Android | v12.0 ]]
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Lighting=game:GetService("Lighting")
local LP=Players.LocalPlayer
local Camera=workspace.CurrentCamera
local CORRECT_KEY="1234%"
local unlocked=false
local Lang="RU"

local silentTargetPos=nil
local lastAimTarget=nil

local Config={
    Aimbot=false,LockAim=true,SilentAim=false,WallCheck=false,TeamCheck=false,ShowFOV=true,
    FOV=250,Smoothness=0.5,TargetPart="Head",MaxDistance=400,
    NoRecoil=false,NoSpread=false,
    ESP=false,ShowBox=true,ShowName=true,ShowDist=true,ShowHealth=true,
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
        playerESP="ЕСП игроков",showBox="Рамка",showName="Имя",showDist="Дистанция",showHealth="Здоровье",
        noGrass="Убрать траву",noLeaves="Листья/кусты",noEffects="Эффекты",
        noParticles="Частицы",noShadows="Тени",noDecals="Детали",
        menuSize="Размер меню",menuTransp="Прозрачность",language="Язык",maxDistance="Дальность",
        saveCfg="Сохранить",loadCfg="Загрузить",resetCfg="Сброс",
    },
    EN={
        keyTitle="BY MOKEK",keySub="Enter key",keyPh="Key...",enter="ENTER",wrong="Wrong key!",
        aimTab="AIM",espTab="ESP",wpnTab="WEAPON",optTab="OPT",setTab="SETTINGS",
        aimbot="Aimbot",lockAim="Hard Lock",silentAim="Silent Aim",
        wallCheck="Through Walls",teamCheck="Team Check",showFOV="FOV Circle",
        fov="FOV",smooth="Smoothness",target="Target",
        noRecoil="No Recoil",noSpread="No Spread",
        playerESP="Player ESP",showBox="Box",showName="Name",showDist="Distance",showHealth="Health",
        noGrass="No Grass",noLeaves="Leaves",noEffects="No Effects",
        noParticles="No Particles",noShadows="No Shadows",noDecals="No Decals",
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
local function getSilentTarget()
    local best,bestDist=nil,math.huge
    for _,t in ipairs(getTargets()) do
        local part=t.character:FindFirstChild(Config.TargetPart) or t.head or t.root
        if part then
            local d=(part.Position-Camera.CFrame.Position).Magnitude
            if d<bestDist then bestDist=d best={part=part,target=t} end
        end
    end
    return best
end

-- Хуки
local hooksInstalled=false
local lastShotTime=0
local function installHooks()
    if hooksInstalled or not hookmetamethod then return end
    hooksInstalled=true
    pcall(function()
        local mouse=LP:GetMouse() local preShotCF=Camera.CFrame
        local oldIndex
        oldIndex=hookmetamethod(game,"__index",function(self,key)
            if not checkcaller() and unlocked and Config.SilentAim and silentTargetPos then
                if self==mouse then
                    if key=="Hit" then return CFrame.new(silentTargetPos) end
                    if key=="Target" then return lastAimTarget and lastAimTarget.part end
                end
            end
            return oldIndex(self,key)
        end)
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
    pcall(function()
        local oldNamecall
        oldNamecall=hookmetamethod(game,"__namecall",function(self,...)
            if checkcaller() then return oldNamecall(self,...) end
            local method getnamecallmethod and pcall(function() method=getnamecallmethod() end)
            if unlocked and Config.SilentAim and silentTargetPos then
                if (method=="ScreenPointToRay" or method=="ViewportPointToRay") and self==Camera then
                    return Ray.new(Camera.CFrame.Position, (silentTargetPos-Camera.CFrame.Position).Unit)
                end
                if method=="Raycast" and self==workspace then
                    local origin, direction, params = ...
                    return oldNamecall(self, origin, (silentTargetPos - origin).Unit * direction.Magnitude, params)
                end
                if method=="FireServer" or method=="InvokeServer" then
                    local args={...} local modified=false
                    for i,arg in ipairs(args) do
                        if typeof(arg)=="CFrame" then args[i]=CFrame.new(silentTargetPos) modified=true
                        elseif typeof(arg)=="Vector3" then args[i]=silentTargetPos modified=true end
                    end
                    if modified then return oldNamecall(self,table.unpack(args)) end
                end
            end
            if method=="Raycast" and self==workspace and unlocked and Config.NoSpread then
                local targetPos = silentTargetPos or (lastAimTarget and lastAimTarget.part and lastAimTarget.part.Position)
                if targetPos then
                    local origin, direction, params = ...
                    return oldNamecall(self, origin, (targetPos - origin).Unit * direction.Magnitude, params)
                end
            end
            return oldNamecall(self,...)
        end)
    end)
end

-- ESP
local fovCircle=nil
if hasDrawing then fovCircle=Drawing.new("Circle") fovCircle.Thickness=1.2 fovCircle.NumSides=48 fovCircle.Transparency=0.6 fovCircle.Color=Color3.fromRGB(200,20,45) fovCircle.Filled=false fovCircle.Visible=false end
local espData={}
local function updateESP()
    if not (Config.ESP and hasDrawing) then return end
    local seen={}
    for _,t in ipairs(getTargets()) do
        local char=t.character seen[char]=true
        if t.head and t.root then
            local top,o1=Camera:WorldToViewportPoint(t.head.Position+Vector3.new(0,0.5,0))
            local bot,o2=Camera:WorldToViewportPoint(t.root.Position-Vector3.new(0,3,0))
            if o1 and o2 then
                local h=math.abs(bot.Y-top.Y) local w=h*0.55 local x=top.X-w/2 local y=top.Y
                if not espData[char] then
                    espData[char]={box=Drawing.new("Square"),name=Drawing.new("Text"),hpBg=Drawing.new("Square"),hpFill=Drawing.new("Square")}
                    espData[char].box.Thickness=1.5 espData[char].box.Color=Color3.fromRGB(200,20,45) espData[char].box.Filled=false
                    espData[char].name.Size=12 espData[char].name.Center=true espData[char].name.Outline=true espData[char].name.Color=Color3.new(1,1,1)
                    espData[char].hpBg.Color=Color3.fromRGB(20,20,20) espData[char].hpBg.Filled=true
                    espData[char].hpFill.Filled=true
                end
                local d=espData[char]
                d.box.Visible=Config.ShowBox if Config.ShowBox then d.box.Size=Vector2.new(w,h) d.box.Position=Vector2.new(x,y) end
                d.name.Visible=Config.ShowName if Config.ShowName then d.name.Text=t.name d.name.Position=Vector2.new(top.X,y-15) end
                d.hpBg.Visible=Config.ShowHealth d.hpFill.Visible=Config.ShowHealth
                if Config.ShowHealth then
                    local hp=math.clamp(t.humanoid.Health/t.humanoid.MaxHealth,0,1)
                    d.hpBg.Size=Vector2.new(3,h) d.hpBg.Position=Vector2.new(x-5,y)
                    d.hpFill.Size=Vector2.new(3,h*hp) d.hpFill.Position=Vector2.new(x-5,y+h*(1-hp))
                    d.hpFill.Color=Color3.fromRGB(math.floor(255*(1-hp)),math.floor(255*hp),60)
                end
            end
        end
    end
    for char,d in pairs(espData) do if not seen[char] then for _,o in pairs(d) do safeRemove(o) end espData[char]=nil end end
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
local Main, uiscale
local function buildMenu()
    if Main then Main:Destroy() end
    Main=Instance.new("Frame") Main.Size=UDim2.fromOffset(300,420) Main.Position=UDim2.new(0.5,-150,0.5,-210)
    Main.BackgroundColor3=Color3.fromRGB(12,10,18) Main.Active=true Main.ClipsDescendants=true Main.Visible=false Main.Parent=GUI corner(Main,12)
    local Header=Instance.new("Frame") Header.Size=UDim2.new(1,0,0,52) Header.BackgroundColor3=Color3.fromRGB(200,20,45) Header.Parent=Main corner(Header,12)
    label(Header,"BY MOKEK",UDim2.fromOffset(14,6),UDim2.new(1,-70,0,22),Enum.Font.GothamBold,Color3.new(1,1,1),Enum.TextXAlignment.Left,17)
    local closeBtn=Instance.new("TextButton") closeBtn.Size=UDim2.fromOffset(26,26) closeBtn.Position=UDim2.new(1,-34,0,13)
    closeBtn.BackgroundColor3=Color3.fromRGB(0,0,0) closeBtn.BackgroundTransparency=0.5 closeBtn.Text="X" closeBtn.TextColor3=Color3.new(1,1,1) closeBtn.Parent=Header corner(closeBtn,6)
    closeBtn.Activated:Connect(function() Main.Visible=false MenuBtn.Visible=true end)
    
    local TabBar=Instance.new("Frame") TabBar.Size=UDim2.new(1,-20,0,32) TabBar.Position=UDim2.fromOffset(10,60) TabBar.BackgroundColor3=Color3.fromRGB(20,17,28) TabBar.Parent=Main corner(TabBar,8)
    local pages={} local function makePage()
        local p=Instance.new("ScrollingFrame") p.Size=UDim2.new(1,-20,1,-110) p.Position=UDim2.fromOffset(10,100) p.BackgroundTransparency=1 p.CanvasSize=UDim2.new(0,0,0,0) p.Visible=false p.Parent=Main
        local l=Instance.new("UIListLayout",p) l.Padding=UDim.new(0,6) l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() p.CanvasSize=UDim2.new(0,0,0,l.AbsoluteContentSize.Y+12) end) return p
    end
    pages.AIM=makePage() pages.ESP=makePage() pages.OPT=makePage()
    local function selectTab(id) for pid,page in pairs(pages) do page.Visible=(pid==id) end end
    local b=Instance.new("TextButton") b.Size=UDim2.new(1,0,0,30) b.Text="ВКЛАДКИ" b.Parent=TabBar
    b.Activated:Connect(function() selectTab("AIM") end) selectTab("AIM")
    
    local function addToggle(parent,text,key,onChange)
        local row=Instance.new("Frame") row.Size=UDim2.new(1,-4,0,40) row.BackgroundColor3=Color3.fromRGB(20,17,28) row.Parent=parent corner(row,8)
        label(row,text,UDim2.fromOffset(12,0),UDim2.new(1,-70,1,0),Enum.Font.Gotham,Color3.new(1,1,1),Enum.TextXAlignment.Left,12)
        local btn=Instance.new("TextButton") btn.Size=UDim2.fromScale(1,1) btn.BackgroundTransparency=1 btn.Text="" btn.Parent=row
        local function refresh() btn.Text="" if Config[key] then row.BackgroundColor3=Color3.fromRGB(200,20,45) else row.BackgroundColor3=Color3.fromRGB(20,17,28) end end
        refresh() btn.Activated:Connect(function() Config[key]=not Config[key] refresh() if onChange then onChange(Config[key]) end end)
    end
    addToggle(pages.AIM,L("aimbot"),"Aimbot")
    addToggle(pages.AIM,L("lockAim"),"LockAim")
    addToggle(pages.AIM,L("silentAim"),"SilentAim")
    addToggle(pages.ESP,L("playerESP"),"ESP")
    addToggle(pages.ESP,L("showBox"),"ShowBox")
    addToggle(pages.OPT,L("noGrass"),"NoGrass",applyGrass)
    addToggle(pages.OPT,L("noShadows"),"NoShadows",applyShadows)
    addToggle(pages.OPT,L("noParticles"),"NoParticles",applyParticles)
    addToggle(pages.OPT,L("noLeaves"),"NoLeaves",applyLeaves)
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

UIS.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then lastShotTime=os.clock() end end)

-- Главный цикл
RunService.RenderStepped:Connect(function()
    if not unlocked then return end
    if Config.SilentAim then
        local st = getSilentTarget()
        silentTargetPos = st and st.part.Position or nil
    else
        silentTargetPos = nil
    end
    if Config.ESP then updateESP() end
    if Config.Aimbot then
        local target = getAimTarget()
        if target and target.part then
            local goal=CFrame.new(Camera.CFrame.Position,target.part.Position)
            if Config.LockAim then Camera.CFrame=goal else Camera.CFrame=Camera.CFrame:Lerp(goal,math.clamp(Config.Smoothness,0.01,1)) end
        end
    end
end)
print("Скрипт загружен!")
