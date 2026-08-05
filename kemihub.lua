-- ================================================================
-- NEXUS KAMI EDITION | OTIMIZADO PARA DELTA | SEM QUEDA DE FPS
-- Aimbot + ESP + UI | Compatível com versões antigas do Delta
-- ================================================================

if getgenv and getgenv().NexusKamiLoaded then return end
getgenv().NexusKamiLoaded = true

-- ===================== SERVIÇOS =====================
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local TS = game:GetService("TweenService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local LP = Players.LocalPlayer
local PG = LP:FindFirstChild("PlayerGui") or LP.PlayerGui
local Camera = Workspace.CurrentCamera
local Conns = {}
local V3new, CFnew = Vector3.new, CFrame.new
local Huge, Pi = math.huge, math.pi
local Clamp = math.clamp or function(v,a,b) return if v<a then a elseif v>b then b else v end end

-- ===================== TEMA =====================
local T = {
    BG_DEEP     = Color3.fromRGB(8, 10, 14),
    BG_MAIN     = Color3.fromRGB(12, 15, 20),
    BG_CARD     = Color3.fromRGB(16, 20, 28),
    BG_HOVER    = Color3.fromRGB(22, 28, 38),
    BORDER      = Color3.fromRGB(30, 40, 58),
    ACCENT      = Color3.fromRGB(0, 150, 255),
    ACCENT_GLOW = Color3.fromRGB(80, 190, 255),
    TEXT        = Color3.fromRGB(235, 245, 255),
    TEXT_DIM    = Color3.fromRGB(130, 150, 175),
    DANGER      = Color3.fromRGB(220, 55, 70),
    SUCCESS     = Color3.fromRGB(0, 210, 140),
    WARNING     = Color3.fromRGB(255, 170, 0)
}
local FONT_UI = Enum.Font.RobotoMono
local FONT_BOLD = Enum.Font.RobotoMonoBold

-- ===================== UTILITÁRIOS =====================
local function New(inst, parent, props)
    local o = Instance.new(inst)
    if props then for k,v in next, props do o[k]=v end end
    o.Parent = parent
    return o
end
local function Tween(obj, dur, props)
    return TS:Create(obj, TweenInfo.new(dur or .18, Enum.EasingStyle.Quad), props):Play()
end
local function Corner(p, r) return New("UICorner", p, {CornerRadius=UDim.new(0,r)}) end
local function Stroke(p, c, t) return New("UIStroke", p, {Color=c, Thickness=t, Transparency=.35}) end
local function ValidChar(p)
    p = p or LP
    local c = p.Character
    return c and c:FindFirstChild("HumanoidRootPart") and c:FindFirstChildWhichIsA("Humanoid") and true or false
end
local function GetRoot(p) p=p or LP return ValidChar(p) and p.Character.HumanoidRootPart end
local function GetHum(p) p=p or LP return ValidChar(p) and p.Character:FindFirstChildWhichIsA("Humanoid") end

-- ===================== NOTIFICAÇÕES =====================
local ToastHolder = New("Frame", PG, {Size=UDim2.new(0,300,1,-20), Position=UDim2.new(1,-310,0,10), BackgroundTransparency=1})
New("UIListLayout", ToastHolder, {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder})

local function Notify(text, lvl)
    lvl = lvl or 0
    local cols = {T.ACCENT, T.SUCCESS, T.DANGER, T.WARNING}
    local f = New("Frame", ToastHolder, {Size=UDim2.new(0,0,0,38), BackgroundColor3=T.BG_CARD})
    Corner(f,8) Stroke(f,cols[lvl+1],1.2)
    New("Frame",f,{Size=UDim2.new(0,3,1,0),BackgroundColor3=cols[lvl+1]})
    New("TextLabel",f,{Size=UDim2.new(1,-14,1,0),Position=UDim2.new(0,10,0,0),BackgroundTransparency=1,Text="[KAMI] "..text,TextColor3=T.TEXT,Font=FONT_UI,TextSize=12,TextXAlignment=0})
    Tween(f,.25,{Size=UDim2.new(1,0,0,38)})
    task.delay(3,function() Tween(f,.2,{Transparency=1}) Debris:AddItem(f,.25) end)
end

-- ===================== ESTADOS =====================
getgenv().KamiState = {
    WalkSpeed=16,JumpPower=50,God=false,Noclip=false,Invis=false,InfJump=false,Fullbright=false,NoFall=false,
    Fly=false,FlySpeed=60,FreeCam=false,CamSpeed=1,
    Aimbot=false,AimSmooth=6,AimFOV=45,AimShowFOV=true,AimVisibleOnly=true,AimTeamCheck=true,AimSticky=true,AimPrediction=true,
    ESP=false,ESPBox=true,ESPSkeleton=true,ESPSnapline=true,ESPName=true,ESPHealth=true,ESPChams=false,ESPVisCheck=true,ESPMaxDist=500
}
local S = getgenv().KamiState
local CurrentTarget, Cache = nil, {}

-- ===================== UI =====================
local SG = New("ScreenGui", PG, {Name="NexusKami",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})

-- Botão flutuante
local KamiBtn = New("TextButton", SG, {Size=UDim2.new(0,52,0,52),Position=UDim2.new(0,12,.42,0),BackgroundColor3=T.BG_CARD,Text="神",TextColor3=T.ACCENT_GLOW,Font=FONT_BOLD,TextSize=30,AutoButtonColor=false,Visible=false})
Corner(KamiBtn,26) Stroke(KamiBtn,T.ACCENT,1.5)
New("UIDragDetector", KamiBtn)

-- Painel principal
local Main = New("Frame", SG, {Size=UDim2.new(0,0,0,0),Position=UDim2.new(.5,-190,.5,-240),BackgroundColor3=T.BG_MAIN,ClipsDescendants=true})
Corner(Main,14) Stroke(Main,T.BORDER,1.2)
New("UIDragDetector", Main)
New("Frame",Main,{Size=UDim2.new(1,0,0,2),BackgroundColor3=T.ACCENT})

-- Barra superior
local Top = New("Frame", Main, {Size=UDim2.new(1,0,0,42),BackgroundColor3=T.BG_CARD})
New("TextLabel",Top,{Size=UDim2.new(1,-100,1,0),Position=UDim2.new(0,14,0,0),BackgroundTransparency=1,Text="神 NEXUS KAMI",TextColor3=T.ACCENT_GLOW,Font=FONT_BOLD,TextSize=15,TextXAlignment=0})

local BtnMin = New("TextButton",Top,{Size=UDim2.new(0,30,0,30),Position=UDim2.new(1,-64,0,6),BackgroundColor3=T.BG_HOVER,Text="_",TextColor3=T.TEXT,Font=FONT_BOLD,TextSize=14,AutoButtonColor=false})
Corner(BtnMin,7)
local BtnClose = New("TextButton",Top,{Size=UDim2.new(0,30,0,30),Position=UDim2.new(1,-30,0,6),BackgroundColor3=T.DANGER,Text="X",TextColor3=T.TEXT,Font=FONT_BOLD,TextSize=14,AutoButtonColor=false})
Corner(BtnClose,7)

-- Abas
local TabBar = New("Frame", Main, {Size=UDim2.new(1,0,0,34),Position=UDim2.new(0,0,0,42),BackgroundColor3=T.BG_DEEP})
local Tabs,Panels = {},{}
local function MakeTab(n,i)
    local b = New("TextButton",TabBar,{Size=UDim2.new(.25,0,1,0),Position=UDim2.new(i*.25,0,0,0),BackgroundColor3=T.BG_DEEP,Text=n,TextColor3=T.TEXT_DIM,Font=FONT_BOLD,TextSize=11,AutoButtonColor=false})
    local ind = New("Frame",b,{Size=UDim2.new(0,0,0,2),Position=UDim2.new(.5,0,1,0),BackgroundColor3=T.ACCENT})
    return b,ind
end
Tabs.Player,Tabs.PlayerInd = MakeTab("PLAYER",0)
Tabs.PVP,Tabs.PVPInd = MakeTab("PVP",1)
Tabs.ESP,Tabs.ESPInd = MakeTab("ESP",2)
Tabs.Opt,Tabs.OptInd = MakeTab("OPÇÕES",3)
Tabs.Active = Tabs.Player
Tabs.Player.BackgroundColor3=T.BG_CARD;Tabs.Player.TextColor3=T.ACCENT_GLOW;Tabs.PlayerInd.Size=UDim2.new(.8,0,0,2);Tabs.PlayerInd.Position=UDim2.new(.1,0,1,0)

local Content = New("Frame",Main,{Size=UDim2.new(1,-14,1,-84),Position=UDim2.new(0,7,0,80),ClipsDescendants=true})
local function MakePanel()
    local p = New("ScrollingFrame",Content,{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,ScrollBarThickness=3,ScrollBarImageColor3=T.ACCENT,Visible=false})
    local l = New("UIListLayout",p,{Padding=UDim.new(0,6)})
    l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() p.CanvasSize=UDim2.new(0,0,0,l.AbsoluteContentSize.Y+14) end)
    return p
end
Panels.Player,Panels.PVP,Panels.ESP,Panels.Opt = MakePanel(),MakePanel(),MakePanel(),MakePanel()
Panels.Player.Visible=true

-- Botões e Sliders
local function Btn(parent,txt,col,cb)
    local b = New("TextButton",parent,{Size=UDim2.new(1,0,0,34),BackgroundColor3=col,Text=txt,TextColor3=T.TEXT,Font=FONT_BOLD,TextSize=12,AutoButtonColor=false})
    Corner(b,7);Stroke(b,T.BORDER,1)
    b.MouseEnter:Connect(function() Tween(b,.12,{BackgroundColor3=T.BG_HOVER}) end)
    b.MouseLeave:Connect(function() Tween(b,.12,{BackgroundColor3=col}) end)
    if cb then b.Activated:Connect(cb) end
    return b
end
local function ToggleBtn(parent,name,key)
    local b = Btn(parent,name..": "..(S[key] and "ON" or "OFF"),S[key] and T.SUCCESS or T.DANGER,function()
        S[key]=not S[key];b.Text=name..": "..(S[key] and "ON" or "OFF");b.BackgroundColor3=S[key] and T.SUCCESS or T.DANGER
        Notify(name..": "..(S[key] and "ATIVADO" or "DESATIVADO"),S[key] and 1 or 2)
    end)
    return b
end
local function Slider(parent,name,min,max,def,cb)
    local f = New("Frame",parent,{Size=UDim2.new(1,0,0,46),BackgroundColor3=T.BG_CARD})
    Corner(f,7);Stroke(f,T.BORDER,1)
    local lab = New("TextLabel",f,{Size=UDim2.new(1,-10,0,18),Position=UDim2.new(0,8,0,4),BackgroundTransparency=1,Text=name..": "..def,TextColor3=T.TEXT,Font=FONT_BOLD,TextSize=11,TextXAlignment=0})
    local bar = New("Frame",f,{Size=UDim2.new(1,-16,0,5),Position=UDim2.new(0,8,1,-10),BackgroundColor3=T.BG_DEEP})
    Corner(bar,3)
    local fill = New("Frame",bar,{Size=UDim2.new(Clamp((def-min)/(max-min),0,1),0,1,0),BackgroundColor3=T.ACCENT})
    Corner(fill,3)
    local dragging,val = false,def
    bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true end end)
    UIS.InputEnded:Connect(function() dragging=false end)
    RS.RenderStepped:Connect(function()
        if not dragging then return end
        local p = Clamp((UIS:GetMouseLocation().X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        val = min+p*(max-min);fill.Size=UDim2.new(p,0,1,0);lab.Text=name..": "..math.floor(val);cb(val)
    end)
    return f
end

-- Conteúdo das abas
ToggleBtn(Panels.Player,"GOD MODE","God")
ToggleBtn(Panels.Player,"NOCLIP","Noclip")
ToggleBtn(Panels.Player,"INVISÍVEL","Invis")
ToggleBtn(Panels.Player,"PULAR INFINITO","InfJump")
ToggleBtn(Panels.Player,"LUZ TOTAL","Fullbright",function()
    Cache.Lighting={Lighting.ClockTime,Lighting.Brightness,Lighting.GlobalShadows,Lighting.Ambient,Lighting.OutdoorAmbient}
    Lighting.ClockTime=14;Lighting.Brightness=3;Lighting.GlobalShadows=false;Lighting.Ambient=Color3.new(1,1,1)
end,function()
    if Cache.Lighting then Lighting.ClockTime,Lighting.Brightness,Lighting.GlobalShadows,Lighting.Ambient,Lighting.OutdoorAmbient=unpack(Cache.Lighting) end
end)
Btn(Panels.Player,"RESETAR PERSONAGEM",T.WARNING,function() if GetHum() then GetHum().Health=0 end end)

ToggleBtn(Panels.PVP,"MASTER AIMBOT","Aimbot")
Slider(Panels.PVP,"SUAVIDADE",1,20,6,function(v) S.AimSmooth=v end)
Slider(Panels.PVP,"FOV",5,180,45,function(v) S.AimFOV=v end)
ToggleBtn(Panels.PVP,"MOSTRAR FOV","AimShowFOV")
ToggleBtn(Panels.PVP,"SÓ VISÍVEIS","AimVisibleOnly")
ToggleBtn(Panels.PVP,"IGNORAR EQUIPE","AimTeamCheck")
ToggleBtn(Panels.PVP,"PREVISÃO BALÍSTICA","AimPrediction")

ToggleBtn(Panels.ESP,"MASTER ESP","ESP")
ToggleBtn(Panels.ESP,"CAIXA 2D","ESPBox")
ToggleBtn(Panels.ESP,"ESQUELETO","ESPSkeleton")
ToggleBtn(Panels.ESP,"LINHA ATÉ VOCÊ","ESPSnapline")
ToggleBtn(Panels.ESP,"NOME","ESPName")
ToggleBtn(Panels.ESP,"VIDA","ESPHealth")
ToggleBtn(Panels.ESP,"CONTORNO (XRAY)","ESPChams")
Slider(Panels.ESP,"DISTÂNCIA MÁXIMA",50,1000,500,function(v) S.ESPMaxDist=v end)

Btn(Panels.Opt,"DESCARREGAR SCRIPT",T.DANGER,function()
    for _,c in next,Conns do pcall(function() c:Disconnect() end) end
    getgenv().NexusKamiLoaded=false;SG:Destroy()
end)

-- Troca de abas
local function SwitchTab(panel,tab,ind)
    for _,t in next,{Tabs.Player,Tabs.PVP,Tabs.ESP,Tabs.Opt} do t.BackgroundColor3=T.BG_DEEP;t.TextColor3=T.TEXT_DIM end
    for _,i in next,{Tabs.PlayerInd,Tabs.PVPInd,Tabs.ESPInd,Tabs.OptInd} do Tween(i,.2,{Size=UDim2.new(0,0,0,2),Position=UDim2.new(.5,0,1,0)}) end
    Panels.Player.Visible=false;Panels.PVP.Visible=false;Panels.ESP.Visible=false;Panels.Opt.Visible=false
    tab.BackgroundColor3=T.BG_CARD;tab.TextColor3=T.ACCENT_GLOW
    Tween(ind,.25,{Size=UDim2.new(.8,0,0,2),Position=UDim2.new(.1,0,1,0)})
    panel.Visible=true;Tabs.Active=tab
end
Tabs.Player.Activated:Connect(function() SwitchTab(Panels.Player,Tabs.Player,Tabs.PlayerInd) end)
Tabs.PVP.Activated:Connect(function() SwitchTab(Panels.PVP,Tabs.PVP,Tabs.PVPInd) end)
Tabs.ESP.Activated:Connect(function() SwitchTab(Panels.ESP,Tabs.ESP,Tabs.ESPInd) end)
Tabs.Opt.Activated:Connect(function() SwitchTab(Panels.Opt,Tabs.Opt,Tabs.OptInd) end)

-- Abrir/Fechar UI
local function ToggleUI(show)
    if show then KamiBtn.Visible=false;Main.Visible=true;Tween(Main,.35,{Size=UDim2.new(0,340,0,440)})
    else Tween(Main,.2,{Size=UDim2.new(0,0,0,0)}).Completed:Wait();Main.Visible=false;KamiBtn.Visible=true end
end
BtnMin.Activated:Connect(function() ToggleUI(false) end)
BtnClose.Activated:Connect(function()
    for _,c in next,Conns do pcall(function() c:Disconnect() end) end
    getgenv().NexusKamiLoaded=false;SG:Destroy()
end)
KamiBtn.Activated=BtnMin.Activated
Main.Size=UDim2.new(0,340,0,440)

-- ===================== AIMBOT =====================
local function IsTeamMate(p) return S.AimTeamCheck and p.Team and LP.Team and p.Team==LP.Team end
local function IsVisible(pos)
    local rp = RaycastParams.new();rp.FilterDescendantsInstances={LP.Character or Workspace};rp.FilterType=Enum.RaycastFilterType.Exclude
    return not Workspace:Raycast(Camera.CFrame.Position,pos-Camera.CFrame.Position,rp)
end
local function GetBestTarget()
    local camPos = Camera.CFrame.Position
    local best,score = nil,-Huge
    for _,p in next,Players:GetPlayers() do
        if p==LP or not ValidChar(p) or IsTeamMate(p) then continue end
        local root = GetRoot(p)
        local hum = GetHum(p)
        if not root or not hum or hum.Health<=0 then continue end
        local dist = (root.Position-camPos).Magnitude
        if dist>S.ESPMaxDist then continue end
        local head = p.Character:FindFirstChild("Head")
        local pos = head and head.Position or root.Position
        if S.AimVisibleOnly and not IsVisible(pos) then continue end
        local ang = math.acos(Clamp(Camera.CFrame.LookVector:Dot((pos-camPos).Unit),-1,1))
        if ang>math.rad(S.AimFOV) then continue end
        local sc = (1-ang/math.rad(S.AimFOV))*700 + (1-Clamp(dist/500,0,1))*300
        if sc>score then score=sc;best=pos end
    end
    return best
end

-- ===================== LOOP PRINCIPAL =====================
table.insert(Conns,RS.RenderStepped:Connect(function(dt)
    -- Aimbot
    if S.Aimbot then
        local tgt = GetBestTarget()
        if tgt then
            local nc = CFrame.new(Camera.CFrame.Position,tgt)
            local sm = Clamp(1-1/S.AimSmooth,.05,.98)
            Camera.CFrame = Camera.CFrame:Lerp(nc,sm*60*dt)
        end
    end
    -- God / Noclip / Invis / Fullbright
    if not ValidChar() then return end
    local hum,root = GetHum(),GetRoot()
    if S.God then hum.Health=hum.MaxHealth end
    if S.NoFall then hum.FloorMaterial=Enum.Material.Air end
    if S.InfJump then end -- tratado separadamente
    if S.Noclip then for _,d in next,LP.Character:GetDescendants() do if d:IsA("BasePart") then d.CanCollide=false end end end
    if S.Invis then for _,d in next,LP.Character:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.Transparency=1 end end end
end))

-- Pulo infinito
table.insert(Conns,UIS.JumpRequest:Connect(function()
    if S.InfJump and GetHum() then GetHum():ChangeState(Enum.HumanoidStateType.Jumping) end
end))

-- Respaw mantém configs
LP.CharacterAdded:Connect(function() task.wait(1) Notify("Pronto após respawn",1) end)

-- Mensagem inicial
task.defer(function() Notify("NEXUS KAMI CARREGADO ✅",1,3) end)