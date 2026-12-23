--[[
    NOTICE OF INTELLECTUAL PROPERTY PROTECTION
    THE REMOVAL OF CREDITS FROM HUNTER IS EXTREMELY PROHIBITED
    Hunter Hub - CDT Universal Edition (Fast Mobile)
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

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local START_TIME = os.time()
getgenv().HunterDisabled = false

local Libary
do
    local ok, res = pcall(function()
        return loadstring(game:HttpGet("https://api.rubis.app/v2/scrap/CxbLYclujQ7trDko/raw"))()
    end)
    if not ok or not res then warn("[Hunter Hub] Lib fail:", res); return end
    Libary = res
end

local Window = Libary:MakeWindow({
    Title = " Hunter Hub ",
    SubTitle = "Hunter",
    LoadText = "hi voldex",
    Flags = "Hunter Hub"
})

Window:AddMinimizeButton({
    Button = { Image = "rbxassetid://94197497057242", BackgroundTransparency = 1 },
    Corner = { CornerRadius = UDim.new(55, 1) }
})

task.delay(1, function()
    Window:Dialog({
        Title = "Hunter Admin",
        Text = "Compre agora o melhor painel admin do mercado pelo menor preco",
        Options = { { "Open", function() end } }
    })
end)

local State = { selected = nil, loops = {}, conns = {}, wp = nil, hl = {} }

local function notify(t, title)
    pcall(function() Libary:Notify({ Title = title or "Hunter Hub", Text = t or "", Duration = 3 }) end)
end

local function getChar(p) p = p or LP; return p and p.Character end
local function getHRP(p) local c = getChar(p); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum(p) local c = getChar(p); return c and c:FindFirstChildOfClass("Humanoid") end
local function getSel() return State.selected and Players:FindFirstChild(State.selected) or nil end

local function pNames()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then t[#t + 1] = p.Name end end
    return t
end

local function startLoop(k, fn, iv)
    if State.loops[k] then return end
    State.loops[k] = true
    task.spawn(function()
        while State.loops[k] do pcall(fn); task.wait(iv or 0.1) end
    end)
end

local function stopLoop(k) State.loops[k] = nil end
local function toggleLoop(k, s, fn, iv) if s then startLoop(k, fn, iv) else stopLoop(k) end end

local function addVal(inst, cls, props)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = inst
    return o
end

-- Busca rapida por partes proximas (sem lagar o mapa inteiro)
local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude
overlapParams.FilterDescendantsInstances = { getChar() }

local function nearbyParts(radius)
    local hrp = getHRP()
    if not hrp then return {} end
    return workspace:GetPartBoundsInRadius(hrp.Position, radius or 15, overlapParams)
end

local function getVehicle()
    local hum = getHum()
    if hum and hum.SeatPart then
        return hum.SeatPart:FindFirstAncestorOfClass("Model"), hum.SeatPart
    end
    return nil, nil
end

local function onVehicle(fn)
    local m, s = getVehicle()
    if not m then notify("Entre em um veiculo primeiro"); return false end
    fn(m, s)
    return true
end

local function firePrompts()
    local parts = nearbyParts(14)
    for _, part in ipairs(parts) do
        for _, d in ipairs(part:GetChildren()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                pcall(function() fireproximityprompt(d) end)
            end
        end
    end
end

local function flingModel(model)
    if not model then return end
    local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if not hrp then return end
    addVal(hrp, "BodyVelocity", {
        Velocity = Vector3.new(math.random(-1e5,1e5), 1e5, math.random(-1e5,1e5)),
        MaxForce = Vector3.new(1e30,1e30,1e30)
    })
    task.delay(0.45, function()
        for _, c in ipairs(hrp:GetChildren()) do
            if c:IsA("BodyVelocity") then c:Destroy() end
        end
    end)
end

local function waitUI() task.wait(0.04) end

-- ===== ABAS BASE =====
local OptTab = Window:MakeTab({ "Options News", "eye" })
waitUI()

local InfoTab = Window:MakeTab({ "Informations", "info" })
InfoTab:AddSection({ "Credits" })
InfoTab:AddParagraph({ "Owners", "Hunter" })
InfoTab:AddParagraph({ "Programmer", "Hunter" })
InfoTab:AddParagraph({ "functions", "Hunter" })
waitUI()

local TrollTab = Window:MakeTab({ Title = "Troll PLayers", Icon = "rbxassetid://17718995610" })
TrollTab:AddSection({ Name = "Target Player" })
local pDrop
pDrop = TrollTab:AddDropdown({
    Name = "Select Player", Options = pNames(), Default = "",
    Callback = function(v) State.selected = v end
})
TrollTab:AddButton({
    Name = "Refresh Players",
    Callback = function()
        if pDrop and pDrop.Refresh then pcall(function() pDrop:Refresh(pNames()) end) end
        notify("Lista atualizada (" .. #pNames() .. ")")
    end
})
waitUI()

local flyBV, flyBG, nocConn

-- ===== 01-10 MOVIMENTO =====
local Mov = Window:MakeTab({ "CDT Movement", "rbxassetid://17718995610" })
Mov:AddSection({ "01-10 | Movimento" })
Mov:AddToggle({ Name = "01. Speed Boost (80)", Callback = function(s) local h = getHum(); if h then h.WalkSpeed = s and 80 or 16 end end })
Mov:AddToggle({ Name = "02. Jump Boost (200)", Callback = function(s) local h = getHum(); if h then h.JumpPower = s and 200 or 50; h.UseJumpPower = true end end })
Mov:AddToggle({ Name = "03. Infinite Jump", Callback = function(s)
    if s then
        State.conns.infJ = UserInputService.JumpRequest:Connect(function()
            local h = getHum(); if h and State.loops.infJ then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        State.loops.infJ = true
    else
        State.loops.infJ = false
        if State.conns.infJ then pcall(function() State.conns.infJ:Disconnect() end) end
    end
end })
Mov:AddToggle({ Name = "04. Fly / Hover", Callback = function(s)
    local hrp = getHRP(); if not hrp then return end
    if s then
        flyBV = addVal(hrp, "BodyVelocity", { MaxForce = Vector3.new(1e5,1e5,1e5), Velocity = Vector3.zero })
        flyBG = addVal(hrp, "BodyGyro", { MaxTorque = Vector3.new(1e5,1e5,1e5), P = 1e4, D = 50, CFrame = hrp.CFrame })
        startLoop("fly", function()
            if not flyBV then return end
            local cam = workspace.CurrentCamera
            local mv = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then mv += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then mv -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then mv -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then mv += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then mv += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then mv -= Vector3.new(0,1,0) end
            flyBV.Velocity = mv * 60
            flyBG.CFrame = cam.CFrame
        end, 0.03)
    else
        stopLoop("fly")
        if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
        if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    end
end })
Mov:AddToggle({ Name = "05. No Clip", Callback = function(s)
    if s then
        if nocConn then pcall(function() nocConn:Disconnect() end) end
        nocConn = RunService.Stepped:Connect(function()
            local ch = getChar(); if not ch then return end
            for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        end)
    else
        if nocConn then pcall(function() nocConn:Disconnect() end); nocConn = nil end
        local ch = getChar()
        if ch then for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end
end })
Mov:AddButton({ Name = "06. TP Up +100", Callback = function() local r = getHRP(); if r then r.CFrame += Vector3.new(0,100,0) end end })
Mov:AddButton({ Name = "07. TP Down -100", Callback = function() local r = getHRP(); if r then r.CFrame -= Vector3.new(0,100,0) end end })
Mov:AddButton({ Name = "08. Respawn Character", Callback = function() local h = getHum(); if h then h.Health = 0 end end })
Mov:AddButton({ Name = "09. Reset WalkSpeed 16", Callback = function() local h = getHum(); if h then h.WalkSpeed = 16 end end })
Mov:AddButton({ Name = "10. Launch Up", Callback = function() local r = getHRP(); if r then r.AssemblyLinearVelocity = Vector3.new(0,500,0) end end })
waitUI()

-- ===== 11-20 VEICULOS =====
local Veh = Window:MakeTab({ "CDT Vehicles", "rbxassetid://17718995610" })
Veh:AddSection({ "11-20 | Veiculos" })
Veh:AddButton({ Name = "11. Vehicle Max Speed", Callback = function()
    onVehicle(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("VehicleSeat") then pcall(function() d.MaxSpeed = 300 end) end end; notify("Speed aplicado") end)
end })
Veh:AddButton({ Name = "12. Vehicle Torque Boost", Callback = function()
    onVehicle(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("VehicleSeat") then pcall(function() d.Torque = 5000 end) end end; notify("Torque aplicado") end)
end })
Veh:AddButton({ Name = "13. Vehicle Instant Stop", Callback = function()
    onVehicle(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.AssemblyLinearVelocity = Vector3.zero; d.AssemblyAngularVelocity = Vector3.zero end) end end end)
end })
Veh:AddButton({ Name = "14. Vehicle Flip Upright", Callback = function()
    onVehicle(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.CFrame = CFrame.new(p.Position + Vector3.new(0,4,0)) end end)
end })
Veh:AddButton({ Name = "15. Vehicle Jump", Callback = function()
    onVehicle(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.AssemblyLinearVelocity = Vector3.new(0,120,0) end end)
end })
Veh:AddButton({ Name = "16. Vehicle Spin 360", Callback = function()
    onVehicle(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.AssemblyAngularVelocity = Vector3.new(0,50,0) end end)
end })
Veh:AddButton({ Name = "17. Vehicle TP Forward 50", Callback = function()
    onVehicle(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.CFrame += p.CFrame.LookVector * 50 end end)
end })
Veh:AddToggle({ Name = "18. Vehicle Freeze", Callback = function(s)
    onVehicle(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.Anchored = s end) end end end)
end })
Veh:AddToggle({ Name = "19. Auto Collect Prompts", Callback = function(s) toggleLoop("aPrompt", s, firePrompts, 0.4) end })
Veh:AddButton({ Name = "20. Eject from Vehicle", Callback = function() local h = getHum(); if h and h.SeatPart then h.Sit = false; h.Jump = true end end })
waitUI()

-- ===== 21-30 AUTOFARM =====
local Farm = Window:MakeTab({ "CDT AutoFarm", "rbxassetid://17718995610" })
Farm:AddSection({ "21-30 | AutoFarm" })
Farm:AddToggle({ Name = "21. Auto Clicker", Callback = function(s)
    toggleLoop("aClick", s, function() if VirtualUser then VirtualUser:CaptureController(); VirtualUser:ClickButton1(Vector2.new(0,0)) end end, 0.08)
end })
Farm:AddToggle({ Name = "22. Auto Touch Around", Callback = function(s)
    toggleLoop("aTouch", s, function()
        local hrp = getHRP(); if not hrp then return end
        for _, p in ipairs(nearbyParts(15)) do
            if p.CanTouch then pcall(function() p.Touched:Fire(hrp) end) end
        end
    end, 0.35)
end })
Farm:AddToggle({ Name = "23. Auto Proximity Prompt", Callback = function(s) toggleLoop("aPP", s, firePrompts, 0.25) end })
Farm:AddToggle({ Name = "24. Auto Drive Forward (W)", Callback = function(s) toggleLoop("aW", s, function() if keypress then keypress(0x57) end end, 0.1) end })
Farm:AddToggle({ Name = "25. Auto Sprint (Shift)", Callback = function(s) toggleLoop("aShift", s, function() if keypress then keypress(0x10) end end, 0.1) end })
Farm:AddToggle({ Name = "26. Auto Interact E", Callback = function(s)
    toggleLoop("aE", s, function() if VirtualUser then VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end end, 0.2)
end })
Farm:AddToggle({ Name = "27. Auto Accept Popups", Callback = function(s)
    toggleLoop("aPop", s, function() if VirtualUser then VirtualUser:ClickButton2(Vector2.new()) end end, 0.5)
end })
Farm:AddToggle({ Name = "28. Anti-AFK", Callback = function(s) State.loops.antiAfk = s end })
Farm:AddButton({ Name = "29. Rejoin Server", Callback = function() TeleportService:Teleport(game.PlaceId, LP) end })
Farm:AddButton({ Name = "30. Rejoin Same JobId", Callback = function()
    if game.JobId ~= "" then TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) else notify("Sem JobId") end
end })
waitUI()

-- ===== 31-40 TELEPORT =====
local Tp = Window:MakeTab({ "CDT Teleport", "rbxassetid://17718995610" })
Tp:AddSection({ "31-40 | Teleportes" })
Tp:AddButton({ Name = "31. TP Random Player", Callback = function()
    local list = Players:GetPlayers(); local p = list[math.random(1,#list)]
    local r, tr = getHRP(), getHRP(p); if r and tr and p ~= LP then r.CFrame = tr.CFrame end
end })
Tp:AddButton({ Name = "32. TP SpawnLocation", Callback = function()
    local r, sp = getHRP(), workspace:FindFirstChildOfClass("SpawnLocation")
    if r and sp then r.CFrame = sp.CFrame + Vector3.new(0,4,0) end
end })
Tp:AddButton({ Name = "33. TP Highest Part", Callback = function()
    local r = getHRP(); if not r then return end
    local best, by = nil, -math.huge
    for _, p in ipairs(workspace:GetChildren()) do
        if p:IsA("BasePart") and p.Position.Y > by then by = p.Position.Y; best = p end
    end
    if best then r.CFrame = best.CFrame + Vector3.new(0,4,0) end
end })
Tp:AddButton({ Name = "34. TP Lowest Part", Callback = function()
    local r = getHRP(); if not r then return end
    local best, by = nil, math.huge
    for _, p in ipairs(workspace:GetChildren()) do
        if p:IsA("BasePart") and p.Position.Y < by then by = p.Position.Y; best = p end
    end
    if best then r.CFrame = best.CFrame + Vector3.new(0,4,0) end
end })
Tp:AddButton({ Name = "35. TP Nearest Vehicle", Callback = function()
    local r = getHRP(); if not r then return end
    for _, p in ipairs(nearbyParts(120)) do
        if p:IsA("VehicleSeat") then
            local m = p:FindFirstAncestorOfClass("Model")
            if m and m.PrimaryPart then r.CFrame = m.PrimaryPart.CFrame + Vector3.new(0,5,5); break end
        end
    end
end })
Tp:AddButton({ Name = "36. TP Nearest Prompt", Callback = function()
    local r = getHRP(); if not r then return end
    for _, p in ipairs(nearbyParts(120)) do
        if p:FindFirstChildOfClass("ProximityPrompt") then r.CFrame = p.CFrame + Vector3.new(0,4,0); break end
    end
end })
Tp:AddButton({ Name = "37. TP Nearest NPC", Callback = function()
    local r = getHRP(); if not r then return end
    for _, m in ipairs(workspace:GetChildren()) do
        if m:IsA("Model") and m ~= getChar() then
            local h = m:FindFirstChildOfClass("Humanoid"); local root = m:FindFirstChild("HumanoidRootPart")
            if h and root then r.CFrame = root.CFrame + Vector3.new(0,4,0); break end
        end
    end
end })
Tp:AddButton({ Name = "38. TP Mouse Hit", Callback = function()
    local r, m = getHRP(), LP:GetMouse(); if r and m.Hit then r.CFrame = CFrame.new(m.Hit + Vector3.new(0,4,0)) end
end })
Tp:AddButton({ Name = "39. Save Waypoint", Callback = function() local r = getHRP(); if r then State.wp = r.CFrame; notify("Waypoint salvo") end end })
Tp:AddButton({ Name = "40. Return Waypoint", Callback = function() local r = getHRP(); if r and State.wp then r.CFrame = State.wp; notify("Voltou") end end })
waitUI()

-- ===== 41-50 TROLL =====
local Tr = Window:MakeTab({ "CDT Troll", "rbxassetid://17718995610" })
Tr:AddSection({ "41-50 | Troll & Fisica" })
Tr:AddButton({ Name = "41. Fling Selected (Bus)", Callback = function() local p = getSel(); if p and p.Character then flingModel(p.Character) end end })
Tr:AddButton({ Name = "42. Fling Selected (Velocity)", Callback = function() local p = getSel(); local r = p and getHRP(p); if r then r.AssemblyLinearVelocity = Vector3.new(1e4,1e4,1e4) end end })
Tr:AddButton({ Name = "43. Fling Selected (Angular)", Callback = function() local p = getSel(); local r = p and getHRP(p); if r then r.AssemblyAngularVelocity = Vector3.new(1e4,1e4,1e4) end end })
Tr:AddButton({ Name = "44. Kill Selected (Fall)", Callback = function() local p = getSel(); local r = p and getHRP(p); if r then r.CFrame += Vector3.new(0,500,0) end end })
Tr:AddButton({ Name = "45. Freeze Selected", Callback = function() local p = getSel(); local r = p and getHRP(p); if r then r.Anchored = true end end })
Tr:AddToggle({ Name = "46. Freeze Local", Callback = function(s) local r = getHRP(); if r then r.Anchored = s end end })
Tr:AddButton({ Name = "47. Ragdoll Local", Callback = function() local c = getChar(); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("Motor6D") then d:Destroy() end end end end })
Tr:AddButton({ Name = "48. Reset Local Joints", Callback = function() local h = getHum(); if h then h.Health = 0 end end })
Tr:AddToggle({ Name = "49. Auto Fling Selected", Callback = function(s)
    toggleLoop("aFling", s, function() local p = getSel(); if p and p.Character then flingModel(p.Character) end end, 0.6)
end })
Tr:AddToggle({ Name = "50. Auto Freeze Selected", Callback = function(s)
    toggleLoop("aFrz", s, function() local p = getSel(); local r = p and getHRP(p); if r then r.Anchored = true end end, 0.4)
end })
waitUI()

-- ===== 51-60 VISUAL =====
local Vis = Window:MakeTab({ "CDT Visual", "rbxassetid://17718995610" })
Vis:AddSection({ "51-60 | Visual & ESP" })
Vis:AddButton({ Name = "51. Fullbright", Callback = function()
    Lighting.Brightness = 2; Lighting.Ambient = Color3.fromRGB(180,180,180); Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180); notify("Fullbright")
end })
Vis:AddToggle({ Name = "52. Night Vision", Callback = function(s)
    Lighting.Brightness = s and 3 or 1; Lighting.Ambient = s and Color3.new(1,1,1) or Color3.fromRGB(70,70,70)
end })
Vis:AddButton({ Name = "53. No Fog", Callback = function() Lighting.FogEnd = 1e9; Lighting.FogStart = 1e9 end })
Vis:AddButton({ Name = "54. FOV 120", Callback = function() workspace.CurrentCamera.FieldOfView = 120 end })
Vis:AddButton({ Name = "55. FOV 70", Callback = function() workspace.CurrentCamera.FieldOfView = 70 end })
Vis:AddToggle({ Name = "56. First Person Lock", Callback = function(s)
    LP.CameraMode = s and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
end })
Vis:AddToggle({ Name = "57. Spectate Selected", Callback = function(s)
    local cam = workspace.CurrentCamera
    if s then local p = getSel(); local h = p and getHum(p); if h then cam.CameraSubject = h end
    else local h = getHum(); if h then cam.CameraSubject = h end end
end })
Vis:AddToggle({ Name = "58. ESP Highlight Players", Callback = function(s)
    if s then
        startLoop("esp", function()
            for _, p in ipairs(Players:GetPlayers()) do
                local c = p.Character
                if c and p ~= LP and not State.hl[p] then
                    local h = Instance.new("Highlight"); h.FillColor = Color3.fromRGB(255,0,0); h.OutlineColor = Color3.new(1,1,1); h.Parent = c; State.hl[p] = h
                end
            end
        end, 1)
    else
        stopLoop("esp")
        for _, h in pairs(State.hl) do pcall(function() h:Destroy() end) end
        State.hl = {}
    end
end })
Vis:AddToggle({ Name = "59. X-Ray Nearby Walls", Callback = function(s)
    for _, p in ipairs(nearbyParts(60)) do
        if p:IsA("BasePart") then p.LocalTransparencyModifier = s and 0.7 or 0 end
    end
end })
Vis:AddButton({ Name = "60. Hide Local Accessories", Callback = function()
    local c = getChar(); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("Accessory") then d:Destroy() end end end
end })
waitUI()

-- ===== 61-70 PLAYERS =====
local Plr = Window:MakeTab({ "CDT Players", "rbxassetid://17718995610" })
Plr:AddSection({ "61-70 | Jogadores" })
Plr:AddButton({ Name = "61. Copy Username", Callback = function() local p = getSel(); if p and setclipboard then setclipboard(p.Name); notify("Copiado: " .. p.Name) end end })
Plr:AddButton({ Name = "62. Copy UserId", Callback = function() local p = getSel(); if p and setclipboard then setclipboard(tostring(p.UserId)); notify("UserId copiado") end end })
Plr:AddButton({ Name = "63. Follow Selected", Callback = function() local p = getSel(); local r, t = getHRP(), getHRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end })
Plr:AddToggle({ Name = "64. Auto Follow Selected", Callback = function(s)
    toggleLoop("aFollow", s, function() local p = getSel(); local r, t = getHRP(), getHRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end, 0.2)
end })
Plr:AddToggle({ Name = "65. Orbit Selected", Callback = function(s)
    local ang = 0
    toggleLoop("orbit", s, function()
        local p = getSel(); local r, t = getHRP(), getHRP(p)
        if r and t then ang += 0.2; r.CFrame = t.CFrame + Vector3.new(math.cos(ang)*8, 0, math.sin(ang)*8) end
    end, 0.05)
end })
Plr:AddButton({ Name = "66. Select Nearest Player", Callback = function()
    local r = getHRP(); if not r then return end
    local best, dist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        local pr = p ~= LP and getHRP(p)
        if pr then local d = (pr.Position - r.Position).Magnitude; if d < dist then dist = d; best = p end end
    end
    if best then State.selected = best.Name; notify("Alvo: " .. best.Name) end
end })
Plr:AddButton({ Name = "67. Select Random Player", Callback = function()
    local l = pNames(); if #l > 0 then State.selected = l[math.random(1,#l)]; notify("Alvo: " .. State.selected) end
end })
Plr:AddButton({ Name = "68. TP All to Me (Client)", Callback = function()
    local r = getHRP(); if not r then return end
    for _, p in ipairs(Players:GetPlayers()) do
        local pr = p ~= LP and getHRP(p)
        if pr then pcall(function() pr.CFrame = r.CFrame + Vector3.new(0,0,3) end) end
    end
end })
Plr:AddButton({ Name = "69. Inspect Selected HP", Callback = function()
    local p = getSel(); local h = p and getHum(p); if h then notify("HP: " .. math.floor(h.Health) .. "/" .. math.floor(h.MaxHealth)) end
end })
Plr:AddButton({ Name = "70. Copy Appearance", Callback = function()
    local p = getSel(); local mh = getHum(); local ph = p and getHum(p)
    if mh and ph then pcall(function() mh:ApplyDescription(ph:GetAppliedDescription()); notify("Aparencia copiada") end) end
end })
waitUI()

-- ===== 71-80 CHAT/SERVER =====
local Chat = Window:MakeTab({ "CDT Chat/Server", "rbxassetid://17718995610" })
Chat:AddSection({ "71-80 | Chat & Server" })
Chat:AddButton({ Name = "71. Copy JobId", Callback = function() if setclipboard then setclipboard(game.JobId); notify("JobId copiado") end end })
Chat:AddButton({ Name = "72. Copy PlaceId", Callback = function() if setclipboard then setclipboard(tostring(game.PlaceId)); notify("PlaceId copiado") end end })
Chat:AddButton({ Name = "73. Copy Server Link", Callback = function()
    if setclipboard then setclipboard("https://www.roblox.com/games/" .. game.PlaceId .. "/?gameInstanceId=" .. game.JobId); notify("Link copiado") end
end })
Chat:AddTextBox({ Name = "Chat Message", PlaceholderText = "Digite mensagem...", Callback = function(v) State.msg = v end })
local function sendMsg(m)
    pcall(function()
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            TextChatService.ChatInputBarConfiguration.TargetTextChannel:SendAsync(m)
        else
            game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(m, "All")
        end
    end)
end
Chat:AddButton({ Name = "74. Send Chat Message", Callback = function() if State.msg and State.msg ~= "" then sendMsg(State.msg) end end })
Chat:AddToggle({ Name = "75. Spam Chat", Callback = function(s) toggleLoop("spamChat", s, function() sendMsg(State.msg or "Hunter Hub!") end, 1) end })
Chat:AddButton({ Name = "76. Clear Chat (Local)", Callback = function()
    pcall(function() for _, d in ipairs(PG:GetDescendants()) do if d:IsA("TextLabel") and d.Name == "TextLabel" then d.Text = "" end end end)
end })
Chat:AddButton({ Name = "77. Show Server Info", Callback = function() notify("PlaceId: " .. game.PlaceId .. " | JobId: " .. game.JobId) end })
Chat:AddButton({ Name = "78. Copy Player List", Callback = function() if setclipboard then setclipboard(table.concat(pNames(), ", ")); notify("Lista copiada") end end })
Chat:AddButton({ Name = "79. My Coordinates", Callback = function()
    local r = getHRP(); if r then notify(string.format("X:%d Y:%d Z:%d", r.Position.X, r.Position.Y, r.Position.Z)) end
end })
Chat:AddButton({ Name = "80. FPS", Callback = function() notify("FPS aprox: " .. math.floor(1 / RunService.RenderStepped:Wait())) end })
waitUI()

-- ===== 81-90 UTILITY =====
local Util = Window:MakeTab({ "CDT Utility", "rbxassetid://17718995610" })
Util:AddSection({ "81-90 | Utilidades" })
Util:AddToggle({ Name = "81. Auto Respawn", Callback = function(s) toggleLoop("aResp", s, function() local h = getHum(); if h and h.Health <= 0 then task.wait(0.5) end end, 1) end })
Util:AddToggle({ Name = "82. Auto TP to Selected", Callback = function(s)
    toggleLoop("aTpSel", s, function() local p = getSel(); local r, t = getHRP(), getHRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end, 0.4)
end })
Util:AddToggle({ Name = "83. Auto Jump", Callback = function(s) toggleLoop("aJump", s, function() local h = getHum(); if h then h.Jump = true end end, 0.3) end })
Util:AddToggle({ Name = "84. Keep Vehicle Upright", Callback = function(s)
    toggleLoop("keepUp", s, function()
        onVehicle(function(m)
            local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
            if p and math.abs(p.CFrame.RightVector.Y) > 0.5 then p.CFrame = CFrame.new(p.Position + Vector3.new(0,1,0)) end
        end)
    end, 0.25)
end })
Util:AddToggle({ Name = "85. Auto Interact 0.5s", Callback = function(s) toggleLoop("aInt05", s, firePrompts, 0.5) end })
Util:AddToggle({ Name = "86. Auto Click 0.2s", Callback = function(s)
    toggleLoop("aClick2", s, function() if VirtualUser then VirtualUser:ClickButton1(Vector2.new(0,0)) end end, 0.2)
end })
Util:AddToggle({ Name = "87. Keep Alive", Callback = function(s) State.loops.keepAlive = s end })
Util:AddToggle({ Name = "88. Auto Rejoin on Kick", Callback = function(s)
    State.loops.autoRejoin = s
    if s then
        LP.OnTeleport:Connect(function() if State.loops.autoRejoin then task.wait(2); TeleportService:Teleport(game.PlaceId, LP) end end)
    end
end })
Util:AddButton({ Name = "89. Trigger Nearby Prompts", Callback = firePrompts })
Util:AddButton({ Name = "90. Cleanup All Loops", Callback = function() for k in pairs(State.loops) do State.loops[k] = nil end; notify("Loops limpos") end })
waitUI()

-- ===== 91-100 EXTRAS =====
local Ext = Window:MakeTab({ "CDT Extras", "rbxassetid://17718995610" })
Ext:AddSection({ "91-100 | Extras" })
Ext:AddToggle({ Name = "91. No Character Collision", Callback = function(s)
    local c = getChar(); if not c then return end
    for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.CanCollide = not s end) end end
end })
Ext:AddButton({ Name = "92. Invisible Local", Callback = function()
    local c = getChar(); if not c then return end
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") then d.Transparency = 1 end
        if d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 1 end
    end
end })
Ext:AddButton({ Name = "93. Visible Local", Callback = function()
    local c = getChar(); if not c then return end
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") then d.Transparency = 0 end
        if d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 0 end
    end
end })
Ext:AddToggle({ Name = "94. Rainbow Character", Callback = function(s)
    toggleLoop("rainbow", s, function()
        local c = getChar(); if not c then return end
        for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Color = Color3.fromHSV((tick() % 5) / 5, 1, 1) end end
    end, 0.1)
end })
Ext:AddButton({ Name = "95. Giant Character", Callback = function() local h = getHum(); if h then h.BodyHeightScale.Value = 2; h.BodyWidthScale.Value = 2; h.BodyDepthScale.Value = 2 end end })
Ext:AddButton({ Name = "96. Tiny Character", Callback = function() local h = getHum(); if h then h.BodyHeightScale.Value = 0.5; h.BodyWidthScale.Value = 0.5; h.BodyDepthScale.Value = 0.5 end end })
Ext:AddButton({ Name = "97. Normal Scale", Callback = function() local h = getHum(); if h then h.BodyHeightScale.Value = 1; h.BodyWidthScale.Value = 1; h.BodyDepthScale.Value = 1 end end })
Ext:AddButton({ Name = "98. Hide PlayerList", Callback = function() pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end) end })
Ext:AddButton({ Name = "99. Show PlayerList", Callback = function() pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true) end) end })
Ext:AddButton({ Name = "100. Destroy Local Effects", Callback = function()
    local c = getChar(); if not c then return end
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("Highlight") or d:IsA("BodyVelocity") or d:IsA("BodyGyro") then pcall(function() d:Destroy() end) end
    end
    notify("Efeitos limpos")
end })

-- ANTI-AFK
LP.Idled:Connect(function()
    if not State.loops.antiAfk then return end
    pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
end)

-- CONTADOR DE EXECUCOES
task.spawn(function()
    pcall(function()
        local url = "https://abacus.jasoncameron.dev/hit/hunterhub31-cmd/hunter-hub?cb=" .. tostring(os.clock()) .. math.random(1000,9999)
        if request then request({ Url = url, Method = "GET" }) else game:HttpGet(url) end
    end)
end)

-- LISTA QUEM ESTA USANDO + DESLIGAR
local NTFY_URL = "https://ntfy.sh/hunterhub31_cmd_online_v1"

task.spawn(function()
    while not getgenv().HunterDisabled do
        pcall(function()
            local body = LP.Name .. "|" .. LP.UserId .. "|" .. (game.JobId ~= "" and game.JobId or "privado") .. "|" .. os.time()
            if request then
                request({ Url = NTFY_URL, Method = "POST", Body = body, Headers = { ["Content-Type"] = "text/plain" } })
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
    for _, h in pairs(State.hl or {}) do pcall(function() h:Destroy() end) end
    State.hl = {}
    local h = getHum(); if h then pcall(function() h.WalkSpeed = 16; h.JumpPower = 50 end) end
    local r = getHRP()
    if r then
        pcall(function()
            r.Anchored = false
            for _, c in ipairs(r:GetChildren()) do
                if c:IsA("BodyVelocity") or c:IsA("BodyGyro") then c:Destroy() end
            end
        end)
    end
    pcall(function() Lighting.Brightness = 1; Lighting.Ambient = Color3.fromRGB(70,70,70); Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70) end)
    local function closeGui(cont)
        if not cont then return end
        for _, g in ipairs(cont:GetChildren()) do
            if g:IsA("ScreenGui") then
                local hit = string.lower(g.Name):find("hunter") ~= nil
                if not hit then
                    for _, d in ipairs(g:GetDescendants()) do
                        local txt = tostring(d.Text or "")
                        if txt:find("Hunter Hub") or txt:find("Troll PLayers") or txt:find("Options News") then hit = true; break end
                    end
                end
                if hit then pcall(function() g:Destroy() end) end
            end
        end
    end
    closeGui(PG)
    pcall(function() closeGui(game:GetService("CoreGui")) end)
    if gethui then pcall(function() closeGui(gethui()) end) end
end

getgenv().HunterCleanup = function() pcall(function() getgenv().HunterStop() end) end

task.spawn(function()
    while not getgenv().HunterDisabled do
        task.wait(2)
        pcall(function()
            local url = "https://abacus.jasoncameron.dev/get/hunterhub31-cmd/rc_stop?cb=" .. tostring(os.clock())
            local res
            if request then local r = request({ Url = url, Method = "GET" }); res = r and r.Body
            else res = game:HttpGet(url) end
            if res then
                local d = HttpService:JSONDecode(res)
                local v = d and tonumber(d.value) or 0
                if v > 100000000000 then v = math.floor(v / 1000) end
                if v > 0 and v >= (START_TIME - 5) then getgenv().HunterStop() end
            end
        end)
    end
end)

if OptTab and OptTab.AddButton then
    OptTab:AddSection({ "Jogadores Usando" })
    OptTab:AddButton({
        Name = "Ver quem esta usando",
        Callback = function()
            pcall(function()
                local res = game:HttpGet(NTFY_URL .. "/json?poll=1&since=90s&cb=" .. tostring(os.clock()))
                local nomes, vistos = {}, {}
                for l in res:gmatch("[^\r\n]+") do
                    local ok, d = pcall(function() return HttpService:JSONDecode(l) end)
                    if ok and d and d.message then
                        local name, uid = d.message:match("([^|]+)|(%d+)")
                        if name and uid and not vistos[uid] then vistos[uid] = true; nomes[#nomes+1] = name end
                    end
                end
                notify(#nomes > 0 and ("Usando: " .. table.concat(nomes, ", ")) or "Ninguem usando agora")
            end)
        end
    })
    OptTab:AddButton({
        Name = "DESLIGAR SCRIPT",
        Callback = function() getgenv().HunterStop() end
    })
end
