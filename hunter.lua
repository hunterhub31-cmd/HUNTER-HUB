--[[
    NOTICE OF INTELLECTUAL PROPERTY PROTECTION
    THE REMOVAL OF CREDITS FROM HUNTER IS EXTREMELY PROHIBITED
    Hunter Hub — CDT Universal Edition (100 Functions)
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Lighting         = game:GetService("Lighting")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")
local TextChatService  = game:GetService("TextChatService")
local VirtualUser      = game:GetService("VirtualUser")
local StarterGui       = game:GetService("StarterGui")

local LP        = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")
local SCRIPT_START_TIME = os.time()

getgenv().HunterDisabled = false

-- ======================================================
-- CARREGAR LIB
-- ======================================================
local Libary
do
    local ok, res = pcall(function()
        return loadstring(game:HttpGet("https://api.rubis.app/v2/scrap/CxbLYclujQ7trDko/raw"))()
    end)
    if not ok or not res then
        warn("[Hunter Hub] Falha ao carregar biblioteca:", res)
        return
    end
    Libary = res
end

-- ======================================================
-- WINDOW
-- ======================================================
local Window = Libary:MakeWindow({
    Title    = " Hunter Hub ",
    SubTitle = "Hunter",
    LoadText = "hi voldex",
    Flags    = "Hunter Hub"
})

Window:AddMinimizeButton({
    Button = { Image = "rbxassetid://94197497057242", BackgroundTransparency = 1 },
    Corner = { CornerRadius = UDim.new(55, 1) },
})

task.delay(1, function()
    Window:Dialog({
        Title = "Hunter Admin",
        Text  = "Compre agora o melhor painel admin do mercado pelo menor preço",
        Options = {
            { "Open", function() end }
        }
    })
end)

-- ======================================================
-- ESTADO GLOBAL & HELPERS
-- ======================================================
local State = {
    selectedPlayer = nil,
    loops = {},
    conns = {},
    waypoint = nil,
    espObjects = {},
    espOn = false,
    highlights = {},
}

local function notify(text, title)
    pcall(function()
        Libary:Notify({
            Title    = title or "Hunter Hub",
            Text     = text or "",
            Duration = 3
        })
    end)
end

local function getChar(plr)
    plr = plr or LP
    return plr and plr.Character
end

local function getHRP(plr)
    local ch = getChar(plr)
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function getHum(plr)
    local ch = getChar(plr)
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function getSelectedPlayer()
    local name = State.selectedPlayer
    if not name or name == "" then return nil end
    return Players:FindFirstChild(name)
end

local function playerNames()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then t[#t + 1] = p.Name end
    end
    return t
end

local function startLoop(key, fn, interval)
    if State.loops[key] then return end
    State.loops[key] = true
    task.spawn(function()
        while State.loops[key] do
            pcall(fn)
            task.wait(interval or 0.1)
        end
    end)
end

local function stopLoop(key)
    State.loops[key] = nil
end

local function toggleLoop(key, state, fn, interval)
    if state then
        startLoop(key, fn, interval)
    else
        stopLoop(key)
    end
end

local function findLocalVehicle()
    local ch = getChar()
    if not ch then return nil end
    local hum = getHum()
    if hum and hum.SeatPart then
        return hum.SeatPart:FindFirstAncestorOfClass("Model"), hum.SeatPart
    end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("VehicleSeat") and v.Occupant == hum then
            return v:FindFirstAncestorOfClass("Model"), v
        end
    end
    return nil, nil
end

local function applyToVehicle(fn)
    local model, seat = findLocalVehicle()
    if not model then
        notify("Entre em um veículo primeiro")
        return false
    end
    fn(model, seat)
    return true
end

local function addValue(instance, className, props)
    local obj = Instance.new(className)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = instance
    return obj
end

local function fireProximityPrompts()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local hrp = getHRP()
            if hrp and (d.Parent:IsA("BasePart") and (d.Parent.Position - hrp.Position).Magnitude < 12) then
                pcall(function() fireproximityprompt(d) end)
            end
        end
    end
end

-- ======================================================
-- ABAS BASE
-- ======================================================
local OptionsTab = Window:MakeTab({ "Options News", "eye" })

local InfoTab = Window:MakeTab({ "Informations", "info" })
InfoTab:AddSection({ "Credits" })
InfoTab:AddParagraph({ "Owners",     "Hunter" })
InfoTab:AddParagraph({ "Programmer", "Hunter" })
InfoTab:AddParagraph({ "functions",  "Hunter" })

local TrollTab = Window:MakeTab({
    Title = "Troll PLayers",
    Icon  = "rbxassetid://17718995610"
})

TrollTab:AddSection({ Name = "Target Player" })
local playerDropdown
playerDropdown = TrollTab:AddDropdown({
    Name     = "Select Player",
    Options  = playerNames(),
    Default  = "",
    Callback = function(v) State.selectedPlayer = v end
})
TrollTab:AddButton({
    Name = "Refresh Players",
    Callback = function()
        if playerDropdown and playerDropdown.Refresh then
            pcall(function() playerDropdown:Refresh(playerNames()) end)
        end
        notify("Lista atualizada (" .. #playerNames() .. " jogadores)")
    end
})

-- ======================================================
-- NOVA ABA: CDT MOVIMENTO (10 funções)
-- ======================================================
local MovTab = Window:MakeTab({ "CDT Movement", "rbxassetid://17718995610" })
MovTab:AddSection({ "01-10 | Movimento & Personagem" })

local flyBV, flyBG
local noclipConn

-- 1
MovTab:AddToggle({ Name = "01. Speed Boost (80)", Callback = function(s)
    local h = getHum(); if h then h.WalkSpeed = s and 80 or 16 end
end })
-- 2
MovTab:AddToggle({ Name = "02. Jump Boost (200)", Callback = function(s)
    local h = getHum(); if h then h.JumpPower = s and 200 or 50; h.UseJumpPower = true end
end })
-- 3
MovTab:AddToggle({ Name = "03. Infinite Jump", Callback = function(s)
    if s then
        local c; c = UserInputService.JumpRequest:Connect(function()
            local h = getHum(); if h and State.loops.infJump then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        State.conns.infJump = c; State.loops.infJump = true
    else
        State.loops.infJump = false
        if State.conns.infJump then pcall(function() State.conns.infJump:Disconnect() end) end
    end
end })
-- 4
MovTab:AddToggle({ Name = "04. Fly / Hover", Callback = function(s)
    local hrp = getHRP(); if not hrp then return end
    if s then
        flyBV = addValue(hrp, "BodyVelocity", { MaxForce = Vector3.new(1e5,1e5,1e5), Velocity = Vector3.zero })
        flyBG = addValue(hrp, "BodyGyro", { MaxTorque = Vector3.new(1e5,1e5,1e5), P = 1e4, D = 50, CFrame = hrp.CFrame })
        startLoop("fly", function()
            if not flyBV then return end
            local cam = workspace.CurrentCamera
            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
            flyBV.Velocity = move * 60
            flyBG.CFrame = cam.CFrame
        end, 0.03)
    else
        stopLoop("fly")
        if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
        if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    end
end })
-- 5
MovTab:AddToggle({ Name = "05. No Clip", Callback = function(s)
    if s then
        if noclipConn then pcall(function() noclipConn:Disconnect() end) end
        noclipConn = RunService.Stepped:Connect(function()
            local ch = getChar(); if not ch then return end
            for _, p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end)
    else
        if noclipConn then pcall(function() noclipConn:Disconnect() end); noclipConn = nil end
        local ch = getChar(); if ch then
            for _, p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end })
-- 6
MovTab:AddButton({ Name = "06. TP Up +100", Callback = function()
    local hrp = getHRP(); if hrp then hrp.CFrame += Vector3.new(0,100,0) end
end })
-- 7
MovTab:AddButton({ Name = "07. TP Down -100", Callback = function()
    local hrp = getHRP(); if hrp then hrp.CFrame -= Vector3.new(0,100,0) end
end })
-- 8
MovTab:AddButton({ Name = "08. Respawn Character", Callback = function()
    local h = getHum(); if h then h.Health = 0 end
end })
-- 9
MovTab:AddButton({ Name = "09. Reset WalkSpeed 16", Callback = function()
    local h = getHum(); if h then h.WalkSpeed = 16 end
end })
-- 10
MovTab:AddButton({ Name = "10. Launch Up (Fling Local)", Callback = function()
    local hrp = getHRP(); if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, 500, 0) end
end })

-- ======================================================
-- NOVA ABA: CDT VEÍCULOS (10 funções)
-- ======================================================
local VehTab = Window:MakeTab({ "CDT Vehicles", "rbxassetid://17718995610" })
VehTab:AddSection({ "11-20 | Veículos & Física" })

-- 11
VehTab:AddButton({ Name = "11. Vehicle Max Speed Boost", Callback = function()
    applyToVehicle(function(m)
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("VehicleSeat") then
                pcall(function() d.MaxSpeed = 300 end)
            end
        end
        notify("Speed Boost aplicado")
    end)
end })
-- 12
VehTab:AddButton({ Name = "12. Vehicle Torque Boost", Callback = function()
    applyToVehicle(function(m)
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("VehicleSeat") then pcall(function() d.Torque = 5000 end) end
        end
        notify("Torque aplicado")
    end)
end })
-- 13
VehTab:AddButton({ Name = "13. Vehicle Instant Stop", Callback = function()
    applyToVehicle(function(m)
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then
                pcall(function() d.AssemblyLinearVelocity = Vector3.zero; d.AssemblyAngularVelocity = Vector3.zero end)
            end
        end
    end)
end })
-- 14
VehTab:AddButton({ Name = "14. Vehicle Flip Upright", Callback = function()
    applyToVehicle(function(m)
        local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
        if p then p.CFrame = CFrame.new(p.Position + Vector3.new(0,4,0)) end
    end)
end })
-- 15
VehTab:AddButton({ Name = "15. Vehicle Jump", Callback = function()
    applyToVehicle(function(m)
        local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
        if p then p.AssemblyLinearVelocity = Vector3.new(0, 120, 0) end
    end)
end })
-- 16
VehTab:AddButton({ Name = "16. Vehicle Spin 360", Callback = function()
    applyToVehicle(function(m)
        local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
        if p then p.AssemblyAngularVelocity = Vector3.new(0, 50, 0) end
    end)
end })
-- 17
VehTab:AddButton({ Name = "17. Vehicle TP Forward 50", Callback = function()
    applyToVehicle(function(m)
        local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
        if p then p.CFrame += p.CFrame.LookVector * 50 end
    end)
end })
-- 18
VehTab:AddToggle({ Name = "18. Vehicle Anchored (Freeze)", Callback = function(s)
    applyToVehicle(function(m)
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then pcall(function() d.Anchored = s end) end
        end
    end)
end })
-- 19
VehTab:AddToggle({ Name = "19. Auto Collect (Prompts)", Callback = function(s)
    toggleLoop("autoPrompt", s, function()
        fireProximityPrompts()
    end, 0.4)
end })
-- 20
VehTab:AddButton({ Name = "20. Eject from Vehicle", Callback = function()
    local h = getHum()
    if h and h.SeatPart then h.Sit = false; h.Jump = true end
end })

-- ======================================================
-- NOVA ABA: CDT AUTOFARM (10 funções)
-- ======================================================
local FarmTab = Window:MakeTab({ "CDT AutoFarm", "rbxassetid://17718995610" })
FarmTab:AddSection({ "21-30 | Farm & Interação Automática" })

-- 21
FarmTab:AddToggle({ Name = "21. Auto Clicker (Fast)", Callback = function(s)
    toggleLoop("autoClick", s, function()
        if VirtualUser then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0,0))
        end
    end, 0.05)
end })
-- 22
FarmTab:AddToggle({ Name = "22. Auto Touch Around", Callback = function(s)
    toggleLoop("autoTouch", s, function()
        local hrp = getHRP(); if not hrp then return end
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and d.CanTouch and (d.Position - hrp.Position).Magnitude < 15 then
                pcall(function() d.Touched:Fire(hrp) end)
            end
        end
    end, 0.3)
end })
-- 23
FarmTab:AddToggle({ Name = "23. Auto Proximity Prompt", Callback = function(s)
    toggleLoop("autoPP", s, fireProximityPrompts, 0.25)
end })
-- 24
FarmTab:AddToggle({ Name = "24. Auto Drive Forward (W)", Callback = function(s)
    toggleLoop("autoW", s, function()
        if not getChar() then return end
        if keypress then keypress(0x57) end
    end, 0.1)
end })
-- 25
FarmTab:AddToggle({ Name = "25. Auto Sprint (Shift)", Callback = function(s)
    toggleLoop("autoShift", s, function()
        if keypress then keypress(0x10) end
    end, 0.1)
end })
-- 26
FarmTab:AddToggle({ Name = "26. Auto Interact Key E", Callback = function(s)
    toggleLoop("autoE", s, function()
        if VirtualUser then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end
    end, 0.2)
end })
-- 27
FarmTab:AddToggle({ Name = "27. Auto Accept Popups", Callback = function(s)
    toggleLoop("autoPopup", s, function()
        if VirtualUser then VirtualUser:ClickButton2(Vector2.new()) end
    end, 0.5)
end })
-- 28
FarmTab:AddToggle({ Name = "28. Anti-AFK", Callback = function(s)
    State.loops.antiAfk = s
end })
-- 29
FarmTab:AddButton({ Name = "29. Rejoin Server", Callback = function()
    TeleportService:Teleport(game.PlaceId, LP)
end })
-- 30
FarmTab:AddButton({ Name = "30. Rejoin Same JobId", Callback = function()
    if game.JobId ~= "" then
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
    else
        notify("Sem JobId (servidor privado)")
    end
end })

-- ======================================================
-- NOVA ABA: CDT TELEPORTES (10 funções)
-- ======================================================
local TpTab = Window:MakeTab({ "CDT Teleport", "rbxassetid://17718995610" })
TpTab:AddSection({ "31-40 | Teleportes & Localização" })

-- 31
TpTab:AddButton({ Name = "31. TP Random Player", Callback = function()
    local list = Players:GetPlayers()
    local p = list[math.random(1, #list)]
    local hrp, thrp = getHRP(), getHRP(p)
    if hrp and thrp and p ~= LP then hrp.CFrame = thrp.CFrame end
end })
-- 32
TpTab:AddButton({ Name = "32. TP SpawnLocation", Callback = function()
    local hrp = getHRP()
    local sp = workspace:FindFirstChildOfClass("SpawnLocation")
    if hrp and sp then hrp.CFrame = sp.CFrame + Vector3.new(0,4,0) end
end })
-- 33
TpTab:AddButton({ Name = "33. TP Highest Part", Callback = function()
    local hrp = getHRP(); if not hrp then return end
    local best, bestY = nil, -math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") and d.Position.Y > bestY and d ~= hrp then
            bestY = d.Position.Y; best = d
        end
    end
    if best then hrp.CFrame = best.CFrame + Vector3.new(0,4,0) end
end })
-- 34
TpTab:AddButton({ Name = "34. TP Lowest Part", Callback = function()
    local hrp = getHRP(); if not hrp then return end
    local best, bestY = nil, math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") and d.Position.Y < bestY and d ~= hrp then
            bestY = d.Position.Y; best = d
        end
    end
    if best then hrp.CFrame = best.CFrame + Vector3.new(0,4,0) end
end })
-- 35
TpTab:AddButton({ Name = "35. TP Nearest Vehicle", Callback = function()
    local hrp = getHRP(); if not hrp then return end
    local best, dist = nil, math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("VehicleSeat") then
            local m = d:FindFirstAncestorOfClass("Model")
            if m and m.PrimaryPart then
                local dd = (m.PrimaryPart.Position - hrp.Position).Magnitude
                if dd < dist then dist = dd; best = m.PrimaryPart end
            end
        end
    end
    if best then hrp.CFrame = best.CFrame + Vector3.new(0,5,5) end
end })
-- 36
TpTab:AddButton({ Name = "36. TP Nearest ProximityPrompt", Callback = function()
    local hrp = getHRP(); if not hrp then return end
    local best, dist = nil, math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Parent:IsA("BasePart") then
            local dd = (d.Parent.Position - hrp.Position).Magnitude
            if dd < dist then dist = dd; best = d.Parent end
        end
    end
    if best then hrp.CFrame = best.CFrame + Vector3.new(0,4,0) end
end })
-- 37
TpTab:AddButton({ Name = "37. TP Nearest NPC", Callback = function()
    local hrp = getHRP(); if not hrp then return end
    local best, dist = nil, math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Humanoid") and d.Parent ~= getChar() then
            local r = d.Parent:FindFirstChild("HumanoidRootPart")
            if r then
                local dd = (r.Position - hrp.Position).Magnitude
                if dd < dist then dist = dd; best = r end
            end
        end
    end
    if best then hrp.CFrame = best.CFrame + Vector3.new(0,4,0) end
end })
-- 38
TpTab:AddButton({ Name = "38. TP Mouse Hit", Callback = function()
    local hrp = getHRP(); local m = LP:GetMouse()
    if hrp and m.Hit then hrp.CFrame = CFrame.new(m.Hit + Vector3.new(0,4,0)) end
end })
-- 39
TpTab:AddButton({ Name = "39. Save Waypoint", Callback = function()
    local hrp = getHRP()
    if hrp then State.waypoint = hrp.CFrame; notify("Waypoint salvo") end
end })
-- 40
TpTab:AddButton({ Name = "40. Return to Waypoint", Callback = function()
    local hrp = getHRP()
    if hrp and State.waypoint then hrp.CFrame = State.waypoint; notify("Voltou ao waypoint") end
end })

-- ======================================================
-- NOVA ABA: CDT TROLL / FÍSICA (10 funções)
-- ======================================================
local PhysTab = Window:MakeTab({ "CDT Troll", "rbxassetid://17718995610" })
PhysTab:AddSection({ "41-50 | Fling, Freeze & Troll" })

local function flingModel(model)
    if not model then return end
    local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not hrp then return end
    addValue(hrp, "BodyVelocity", {
        Velocity = Vector3.new(math.random(-1e5,1e5), 1e5, math.random(-1e5,1e5)),
        MaxForce = Vector3.new(1e30,1e30,1e30)
    })
    task.delay(0.5, function()
        for _, c in ipairs(hrp:GetChildren()) do
            if c:IsA("BodyVelocity") then c:Destroy() end
        end
    end)
end

-- 41
PhysTab:AddButton({ Name = "41. Fling Selected (Bus)", Callback = function()
    local p = getSelectedPlayer(); if p and p.Character then flingModel(p.Character) end
end })
-- 42
PhysTab:AddButton({ Name = "42. Fling Selected (Velocity)", Callback = function()
    local p = getSelectedPlayer(); local hrp = p and getHRP(p)
    if hrp then hrp.AssemblyLinearVelocity = Vector3.new(1e4,1e4,1e4) end
end })
-- 43
PhysTab:AddButton({ Name = "43. Fling Selected (Angular)", Callback = function()
    local p = getSelectedPlayer(); local hrp = p and getHRP(p)
    if hrp then hrp.AssemblyAngularVelocity = Vector3.new(1e4,1e4,1e4) end
end })
-- 44
PhysTab:AddButton({ Name = "44. Kill Selected (Fall)", Callback = function()
    local p = getSelectedPlayer(); local hrp = p and getHRP(p)
    if hrp then hrp.CFrame += Vector3.new(0, 500, 0) end
end })
-- 45
PhysTab:AddButton({ Name = "45. Freeze Selected", Callback = function()
    local p = getSelectedPlayer(); local hrp = p and getHRP(p)
    if hrp then hrp.Anchored = true end
end })
-- 46
PhysTab:AddToggle({ Name = "46. Freeze Local", Callback = function(s)
    local hrp = getHRP(); if hrp then hrp.Anchored = s end
end })
-- 47
PhysTab:AddButton({ Name = "47. Ragdoll Local", Callback = function()
    local ch = getChar(); if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("Motor6D") then d:Destroy() end
    end
end })
-- 48
PhysTab:AddButton({ Name = "48. Reset Local Joints", Callback = function()
    local h = getHum(); if h then h.Health = 0 end
end })
-- 49
PhysTab:AddToggle({ Name = "49. Auto Fling Selected", Callback = function(s)
    toggleLoop("autoFlingT", s, function()
        local p = getSelectedPlayer(); if p and p.Character then flingModel(p.Character) end
    end, 0.6)
end })
-- 50
PhysTab:AddToggle({ Name = "50. Auto Freeze Selected", Callback = function(s)
    toggleLoop("autoFreezeT", s, function()
        local p = getSelectedPlayer(); local hrp = p and getHRP(p)
        if hrp then hrp.Anchored = true end
    end, 0.4)
end })

-- ======================================================
-- NOVA ABA: CDT VISUAL / ESP (10 funções)
-- ======================================================
local VisTab = Window:MakeTab({ "CDT Visual", "rbxassetid://17718995610" })
VisTab:AddSection({ "51-60 | Visual, Câmera & ESP" })

-- 51
VisTab:AddButton({ Name = "51. Fullbright", Callback = function()
    Lighting.Brightness = 2
    Lighting.Ambient = Color3.fromRGB(180,180,180)
    Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180)
    notify("Fullbright ativado")
end })
-- 52
VisTab:AddToggle({ Name = "52. Night Vision", Callback = function(s)
    Lighting.Brightness = s and 3 or 1
    Lighting.Ambient = s and Color3.new(1,1,1) or Color3.fromRGB(70,70,70)
end })
-- 53
VisTab:AddButton({ Name = "53. No Fog", Callback = function()
    Lighting.FogEnd = 1e9; Lighting.FogStart = 1e9
end })
-- 54
VisTab:AddButton({ Name = "54. FOV 120", Callback = function()
    workspace.CurrentCamera.FieldOfView = 120
end })
-- 55
VisTab:AddButton({ Name = "55. FOV 70", Callback = function()
    workspace.CurrentCamera.FieldOfView = 70
end })
-- 56
VisTab:AddToggle({ Name = "56. First Person Lock", Callback = function(s)
    LP.CameraMode = s and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
end })
-- 57
VisTab:AddToggle({ Name = "57. Spectate Selected", Callback = function(s)
    local cam = workspace.CurrentCamera
    if s then
        local p = getSelectedPlayer(); local h = p and getHum(p)
        if h then cam.CameraSubject = h end
    else
        local h = getHum(); if h then cam.CameraSubject = h end
    end
end })
-- 58
VisTab:AddToggle({ Name = "58. ESP Highlight Players", Callback = function(s)
    if s then
        State.espOn = true
        startLoop("esp", function()
            for _, p in ipairs(Players:GetPlayers()) do
                local ch = p.Character
                if ch and p ~= LP and not State.highlights[p] then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(255,0,0)
                    h.OutlineColor = Color3.fromRGB(255,255,255)
                    h.Parent = ch
                    State.highlights[p] = h
                end
            end
        end, 1)
    else
        stopLoop("esp")
        for p, h in pairs(State.highlights) do
            pcall(function() h:Destroy() end)
        end
        State.highlights = {}
        State.espOn = false
    end
end })
-- 59
VisTab:AddToggle({ Name = "59. X-Ray Local Walls (Transp)", Callback = function(s)
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") and d.Parent ~= getChar() then
            if s then d.LocalTransparencyModifier = 0.7 else d.LocalTransparencyModifier = 0 end
        end
    end
end })
-- 60
VisTab:AddButton({ Name = "60. Hide Local Accessories", Callback = function()
    local ch = getChar()
    if ch then
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("Accessory") then d:Destroy() end
        end
    end
end })

-- ======================================================
-- NOVA ABA: CDT JOGADORES (10 funções)
-- ======================================================
local PlrTab = Window:MakeTab({ "CDT Players", "rbxassetid://17718995610" })
PlrTab:AddSection({ "61-70 | Jogadores & Alvos" })

-- 61
PlrTab:AddButton({ Name = "61. Copy Selected Username", Callback = function()
    local p = getSelectedPlayer()
    if p and setclipboard then setclipboard(p.Name); notify("Copiado: " .. p.Name) end
end })
-- 62
PlrTab:AddButton({ Name = "62. Copy Selected UserId", Callback = function()
    local p = getSelectedPlayer()
    if p and setclipboard then setclipboard(tostring(p.UserId)); notify("UserId copiado") end
end })
-- 63
PlrTab:AddButton({ Name = "63. Follow Selected", Callback = function()
    local p = getSelectedPlayer(); local hrp, t = getHRP(), getHRP(p)
    if hrp and t then hrp.CFrame = t.CFrame + Vector3.new(0,0,3) end
end })
-- 64
PlrTab:AddToggle({ Name = "64. Auto Follow Selected", Callback = function(s)
    toggleLoop("autoFollow", s, function()
        local p = getSelectedPlayer(); local hrp, t = getHRP(), getHRP(p)
        if hrp and t then hrp.CFrame = t.CFrame + Vector3.new(0,0,3) end
    end, 0.2)
end })
-- 65
PlrTab:AddToggle({ Name = "65. Orbit Selected", Callback = function(s)
    local ang = 0
    toggleLoop("orbit", s, function()
        local p = getSelectedPlayer(); local hrp, t = getHRP(), getHRP(p)
        if hrp and t then
            ang += 0.2
            hrp.CFrame = t.CFrame + Vector3.new(math.cos(ang)*8, 0, math.sin(ang)*8)
        end
    end, 0.05)
end })
-- 66
PlrTab:AddButton({ Name = "66. Select Nearest Player", Callback = function()
    local hrp = getHRP(); if not hrp then return end
    local best, dist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and getHRP(p) then
            local dd = (getHRP(p).Position - hrp.Position).Magnitude
            if dd < dist then dist = dd; best = p end
        end
    end
    if best then State.selectedPlayer = best.Name; notify("Selecionado: " .. best.Name) end
end })
-- 67
PlrTab:AddButton({ Name = "67. Select Random Player", Callback = function()
    local list = playerNames()
    if #list > 0 then
        State.selectedPlayer = list[math.random(1,#list)]
        notify("Selecionado: " .. State.selectedPlayer)
    end
end })
-- 68
PlrTab:AddButton({ Name = "68. TP All to Me (Client)", Callback = function()
    local hrp = getHRP(); if not hrp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and getHRP(p) then
            pcall(function() getHRP(p).CFrame = hrp.CFrame + Vector3.new(0,0,3) end)
        end
    end
end })
-- 69
PlrTab:AddButton({ Name = "69. Inspect Selected Health", Callback = function()
    local p = getSelectedPlayer(); local h = p and getHum(p)
    if h then notify("HP: " .. math.floor(h.Health) .. "/" .. math.floor(h.MaxHealth)) end
end })
-- 70
PlrTab:AddButton({ Name = "70. Copy Appearance from Target", Callback = function()
    local p = getSelectedPlayer()
    local myHum = getHum()
    if p and getHum(p) and myHum then
        pcall(function()
            myHum:ApplyDescription(getHum(p):GetAppliedDescription())
            notify("Aparência copiada")
        end)
    end
end })

-- ======================================================
-- NOVA ABA: CDT CHAT & SERVIDOR (10 funções)
-- ======================================================
local ChatTab = Window:MakeTab({ "CDT Chat/Server", "rbxassetid://17718995610" })
ChatTab:AddSection({ "71-80 | Chat, Server & Info" })

-- 71
ChatTab:AddButton({ Name = "71. Copy JobId", Callback = function()
    if setclipboard then setclipboard(game.JobId); notify("JobId copiado") end
end })
-- 72
ChatTab:AddButton({ Name = "72. Copy PlaceId", Callback = function()
    if setclipboard then setclipboard(tostring(game.PlaceId)); notify("PlaceId copiado") end
end })
-- 73
ChatTab:AddButton({ Name = "73. Copy Server Link", Callback = function()
    local url = "https://www.roblox.com/games/" .. game.PlaceId .. "/?gameInstanceId=" .. game.JobId
    if setclipboard then setclipboard(url); notify("Link copiado") end
end })
-- 74
ChatTab:AddTextBox({ Name = "Chat Message", PlaceholderText = "Digite mensagem...", Callback = function(v)
    State.chatMsg = v
end })
ChatTab:AddButton({ Name = "74. Send Chat Message", Callback = function()
    local msg = State.chatMsg or ""
    if msg ~= "" then
        pcall(function()
            if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                TextChatService.ChatInputBarConfiguration.TargetTextChannel:SendAsync(msg)
            else
                game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All")
            end
        end)
    end
end })
-- 75
ChatTab:AddToggle({ Name = "75. Spam Chat Selected Msg", Callback = function(s)
    toggleLoop("spamChat", s, function()
        local msg = State.chatMsg or "Hunter Hub!"
        pcall(function()
            if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                TextChatService.ChatInputBarConfiguration.TargetTextChannel:SendAsync(msg)
            else
                game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All")
            end
        end)
    end, 1)
end })
-- 76
ChatTab:AddButton({ Name = "76. Clear Chat History (Local)", Callback = function()
    pcall(function()
        for _, d in ipairs(PlayerGui:GetDescendants()) do
            if d:IsA("TextLabel") and d.Name == "TextLabel" then d.Text = "" end
        end
    end)
end })
-- 77
ChatTab:AddButton({ Name = "77. Show Server Info", Callback = function()
    notify("PlaceId: " .. game.PlaceId .. " | JobId: " .. game.JobId)
end })
-- 78
ChatTab:AddButton({ Name = "78. Copy Player List", Callback = function()
    if setclipboard then
        setclipboard(table.concat(playerNames(), ", "))
        notify("Lista copiada")
    end
end })
-- 79
ChatTab:AddButton({ Name = "79. Show My Coordinates", Callback = function()
    local hrp = getHRP()
    if hrp then
        local p = hrp.Position
        notify(string.format("X: %d Y: %d Z: %d", p.X, p.Y, p.Z))
    end
end })
-- 80
ChatTab:AddButton({ Name = "80. Show Ping / FPS", Callback = function()
    local fps = math.floor(1 / RunService.RenderStepped:Wait())
    notify("FPS aprox: " .. fps)
end })

-- ======================================================
-- NOVA ABA: CDT LOOPS & UTILIDADES (10 funções)
-- ======================================================
local UtilTab = Window:MakeTab({ "CDT Utility", "rbxassetid://17718995610" })
UtilTab:AddSection({ "81-90 | Loops & Utilidades" })

-- 81
UtilTab:AddToggle({ Name = "81. Auto Respawn", Callback = function(s)
    toggleLoop("autoRespawn", s, function()
        local h = getHum()
        if h and h.Health <= 0 then task.wait(0.5) end
    end, 1)
end })
-- 82
UtilTab:AddToggle({ Name = "82. Auto TP to Selected", Callback = function(s)
    toggleLoop("autoTpSel", s, function()
        local p = getSelectedPlayer(); local hrp, t = getHRP(), getHRP(p)
        if hrp and t then hrp.CFrame = t.CFrame + Vector3.new(0,0,3) end
    end, 0.4)
end })
-- 83
UtilTab:AddToggle({ Name = "83. Auto Jump", Callback = function(s)
    toggleLoop("autoJump", s, function()
        local h = getHum(); if h then h.Jump = true end
    end, 0.3)
end })
-- 84
UtilTab:AddToggle({ Name = "84. Keep Vehicle Upright", Callback = function(s)
    toggleLoop("keepUpright", s, function()
        applyToVehicle(function(m)
            local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
            if p and math.abs(p.CFrame.RightVector.Y) > 0.5 then
                p.CFrame = CFrame.new(p.Position + Vector3.new(0,1,0))
            end
        end)
    end, 0.2)
end })
-- 85
UtilTab:AddToggle({ Name = "85. Auto Interact 0.5s", Callback = function(s)
    toggleLoop("autoInt05", s, fireProximityPrompts, 0.5)
end })
-- 86
UtilTab:AddToggle({ Name = "86. Auto Click 0.2s", Callback = function(s)
    toggleLoop("autoClick2", s, function()
        if VirtualUser then VirtualUser:ClickButton1(Vector2.new(0,0)) end
    end, 0.2)
end })
-- 87
UtilTab:AddToggle({ Name = "87. Heartbeat Keep Alive", Callback = function(s)
    State.loops.keepAlive = s
end })
-- 88
UtilTab:AddToggle({ Name = "88. Auto Rejoin on Kick (Best-Effort)", Callback = function(s)
    State.loops.autoRejoin = s
    if s then
        LP.OnTeleport:Connect(function()
            if State.loops.autoRejoin then
                task.wait(2)
                TeleportService:Teleport(game.PlaceId, LP)
            end
        end)
    end
end })
-- 89
UtilTab:AddButton({ Name = "89. Trigger All Prompts Nearby", Callback = fireProximityPrompts })
-- 90
UtilTab:AddButton({ Name = "90. Cleanup All Loops", Callback = function()
    for k in pairs(State.loops) do State.loops[k] = nil end
    notify("Loops limpos")
end })

-- ======================================================
-- NOVA ABA: CDT EXTRAS (10 funções)
-- ======================================================
local ExtTab = Window:MakeTab({ "CDT Extras", "rbxassetid://17718995610" })
ExtTab:AddSection({ "91-100 | Extras & Experimentais" })

-- 91
ExtTab:AddToggle({ Name = "91. No Character Collision", Callback = function(s)
    local ch = getChar(); if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") then pcall(function() d.CanCollide = not s end) end
    end
end })
-- 92
ExtTab:AddButton({ Name = "92. Invisible Local", Callback = function()
    local ch = getChar(); if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") then d.Transparency = 1 end
        if d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 1 end
    end
end })
-- 93
ExtTab:AddButton({ Name = "93. Visible Local", Callback = function()
    local ch = getChar(); if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") then d.Transparency = 0 end
        if d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 0 end
    end
end })
-- 94
ExtTab:AddToggle({ Name = "94. Rainbow Character", Callback = function(s)
    toggleLoop("rainbow", s, function()
        local ch = getChar(); if not ch then return end
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Color = Color3.fromHSV((tick() % 5) / 5, 1, 1)
            end
        end
    end, 0.1)
end })
-- 95
ExtTab:AddButton({ Name = "95. Giant Character", Callback = function()
    local h = getHum(); if h then h.BodyHeightScale.Value = 2; h.BodyWidthScale.Value = 2; h.BodyDepthScale.Value = 2 end
end })
-- 96
ExtTab:AddButton({ Name = "96. Tiny Character", Callback = function()
    local h = getHum(); if h then h.BodyHeightScale.Value = 0.5; h.BodyWidthScale.Value = 0.5; h.BodyDepthScale.Value = 0.5 end
end })
-- 97
ExtTab:AddButton({ Name = "97. Normal Scale Character", Callback = function()
    local h = getHum(); if h then h.BodyHeightScale.Value = 1; h.BodyWidthScale.Value = 1; h.BodyDepthScale.Value = 1 end
end })
-- 98
ExtTab:AddButton({ Name = "98. Hide Core Gui (Best-Effort)", Callback = function()
    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end)
end })
-- 99
ExtTab:AddButton({ Name = "99. Show Core Gui", Callback = function()
    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true) end)
end })
-- 100
ExtTab:AddButton({ Name = "100. Destroy Local Effects", Callback = function()
    local ch = getChar(); if not ch then return end
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("Highlight") or d:IsA("BodyVelocity") or d:IsA("BodyGyro") then
            pcall(function() d:Destroy() end)
        end
    end
    notify("Efeitos locais limpos")
end })

-- ======================================================
-- ANTI-AFK GLOBAL
-- ======================================================
LP.Idled:Connect(function()
    if not State.loops.antiAfk then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- ======================================================
-- CONTADOR DE EXECUÇÕES
-- ======================================================
task.spawn(function()
    pcall(function()
        local url = "https://abacus.jasoncameron.dev/hit/hunterhub31-cmd/hunter-hub?cb="
            .. tostring(os.clock()) .. math.random(1000, 9999)
        if request then
            request({ Url = url, Method = "GET" })
        else
            game:HttpGet(url)
        end
    end)
end)

-- ======================================================
-- DESLIGAR SCRIPT + LISTA DE QUEM ESTÁ USANDO
-- ======================================================
local NTFY_TOPIC = "hunterhub31_cmd_online_v1"
local NTFY_URL   = "https://ntfy.sh/" .. NTFY_TOPIC

task.spawn(function()
    while not getgenv().HunterDisabled do
        pcall(function()
            local body = LP.Name .. "|" .. LP.UserId .. "|" .. (game.JobId ~= "" and game.JobId or "privado") .. "|" .. os.time()
            if request then
                request({
                    Url = NTFY_URL,
                    Method = "POST",
                    Body = body,
                    Headers = { ["Content-Type"] = "text/plain" }
                })
            end
        end)
        task.wait(25)
    end
end)

function getgenv().HunterStop()
    if getgenv().HunterDisabled then return end
    getgenv().HunterDisabled = true

    for k in pairs(State.loops) do State.loops[k] = nil end
    for _, c in pairs(State.conns) do pcall(function() c:Disconnect() end) end
    State.conns = {}

    for _, h in pairs(State.highlights or {}) do pcall(function() h:Destroy() end) end
    State.highlights = {}

    local h = getHum()
    if h then pcall(function() h.WalkSpeed = 16; h.JumpPower = 50 end) end

    local hrp = getHRP()
    if hrp then
        pcall(function()
            hrp.Anchored = false
            for _, c in ipairs(hrp:GetChildren()) do
                if c:IsA("BodyVelocity") or c:IsA("BodyGyro") then c:Destroy() end
            end
        end)
    end

    pcall(function()
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end)

    local function fecharGui(cont)
        if not cont then return end
        for _, g in ipairs(cont:GetChildren()) do
            if g:IsA("ScreenGui") then
                local achou = string.lower(g.Name):find("hunter") ~= nil
                if not achou then
                    for _, d in ipairs(g:GetDescendants()) do
                        local txt = tostring(d.Text or "")
                        if txt:find("Hunter Hub") or txt:find("Troll PLayers") or txt:find("Options News") then
                            achou = true
                            break
                        end
                    end
                end
                if achou then pcall(function() g:Destroy() end) end
            end
        end
    end

    fecharGui(PlayerGui)
    pcall(function() fecharGui(game:GetService("CoreGui")) end)
    if gethui then pcall(function() fecharGui(gethui()) end) end
end

getgenv().HunterCleanup = function()
    pcall(function() getgenv().HunterStop() end)
    for k in pairs(State.loops) do State.loops[k] = nil end
    for _, c in pairs(State.conns) do pcall(function() c:Disconnect() end) end
    for _, h in pairs(State.highlights) do pcall(function() h:Destroy() end) end
end

task.spawn(function()
    while not getgenv().HunterDisabled do
        task.wait(2)
        pcall(function()
            local url = "https://abacus.jasoncameron.dev/get/hunterhub31-cmd/rc_stop?cb=" .. tostring(os.clock())
            local res
            if request then
                local r = request({ Url = url, Method = "GET" })
                res = r and r.Body
            else
                res = game:HttpGet(url)
            end
            if res then
                local data = HttpService:JSONDecode(res)
                local v = data and tonumber(data.value) or 0
                if v > 100000000000 then
                    v = math.floor(v / 1000)
                end
                if v > 0 and v >= (SCRIPT_START_TIME - 5) then
                    getgenv().HunterStop()
                end
            end
        end)
    end
end)

if OptionsTab and OptionsTab.AddButton then
    OptionsTab:AddSection({ "👥 Jogadores Usando" })

    OptionsTab:AddButton({
        Name = "Ver quem está usando agora",
        Callback = function()
            pcall(function()
                local res = game:HttpGet(NTFY_URL .. "/json?poll=1&since=90s&cb=" .. tostring(os.clock()))
                local nomes, vistos = {}, {}
                for linha in res:gmatch("[^\r\n]+") do
                    local ok, d = pcall(function() return HttpService:JSONDecode(linha) end)
                    if ok and d and d.message then
                        local name, uid = d.message:match("([^|]+)|(%d+)")
                        if name and uid and not vistos[uid] then
                            vistos[uid] = true
                            nomes[#nomes + 1] = name
                        end
                    end
                end
                notify(#nomes > 0 and ("Usando: " .. table.concat(nomes, ", ")) or "Ninguém usando agora")
            end)
        end
    })

    OptionsTab:AddButton({
        Name = "🛑 DESLIGAR SCRIPT",
        Callback = function()
            getgenv().HunterStop()
        end
    })
end
