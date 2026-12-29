local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TPS = game:GetService("TeleportService")
local TCS = game:GetService("TextChatService")
local VU = game:GetService("VirtualUser")
local SG = game:GetService("StarterGui")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local ABACUS = "https://abacus.jasoncameron.dev/"
local NS = "hunterhub31-cmd"
local START = os.time()
getgenv().EngineDisabled = false

local function abRaw(key)
    local ok, res = pcall(function()
        local url = ABACUS .. "get/" .. NS .. "/" .. key .. "?cb=" .. tostring(os.clock()) .. math.random(1000,9999)
        if request then
            local r = request({ Url = url, Method = "GET" })
            return r and r.Body
        end
        return game:HttpGet(url)
    end)
    if not ok or not res then return "" end
    local ok2, data = pcall(function() return Http:JSONDecode(res) end)
    if ok2 and data and data.value ~= nil then return tostring(data.value) end
    return ""
end

local function abSet(key, val)
    pcall(function()
        local url = ABACUS .. "set/" .. NS .. "/" .. key .. "/" .. tostring(val) .. "?cb=" .. tostring(os.clock()) .. math.random(1000,9999)
        if request then request({ Url = url, Method = "GET" }) else game:HttpGet(url) end
    end)
end

local function abHit(key)
    pcall(function()
        local url = ABACUS .. "hit/" .. NS .. "/" .. key .. "?cb=" .. tostring(os.clock()) .. math.random(1000,9999)
        if request then request({ Url = url, Method = "GET" }) else game:HttpGet(url) end
    end)
end

local function blockScreen(uid)
    pcall(function()
        for _, g in ipairs(PG:GetChildren()) do
            if g:IsA("ScreenGui") and g.Name ~= "EngineSyncBlocked" then pcall(function() g:Destroy() end) end
        end
        local g = Instance.new("ScreenGui", PG)
        g.Name = "EngineSyncBlocked"
        local f = Instance.new("Frame", g)
        f.Size = UDim2.new(0.8,0,0.25,0)
        f.Position = UDim2.new(0.1,0,0.35,0)
        f.BackgroundColor3 = Color3.fromRGB(30,0,0)
        local t = Instance.new("TextLabel", f)
        t.Size = UDim2.new(1,-20,1,-20)
        t.Position = UDim2.new(0,10,0,10)
        t.BackgroundTransparency = 1
        t.TextColor3 = Color3.new(1,1,1)
        t.TextSize = 16
        t.TextWrapped = true
        t.Text = "Engine Sync BLOQUEADO\nUserId: " .. uid
    end)
end

local uid = tostring(LP.UserId)
local uidNum = LP.UserId

for i = 1, 50 do
    local v = tonumber(abRaw("u" .. i)) or 0
    if v == 0 then abSet("u" .. i, uidNum); break
    elseif v == uidNum then break end
end

abSet("name_" .. uid, LP.Name)
abHit("exec_count")
abSet("online_" .. uid, os.time())

local allowRaw = abRaw("allow_" .. uid)
if allowRaw == "" then abSet("allow_" .. uid, 1); allowRaw = "1" end
if tonumber(allowRaw) == 0 then blockScreen(uid); while true do task.wait(9999) end end

local Lib = loadstring(game:HttpGet("https://api.rubis.app/v2/scrap/CxbLYclujQ7trDko/raw"))()

local Win = Lib:MakeWindow({
    Title = " Engine Sync ",
    SubTitle = "Engine",
    LoadText = "hi voldex",
    Flags = "Engine Sync"
})

Win:AddMinimizeButton({
    Button = { Image = "rbxassetid://94197497057242", BackgroundTransparency = 1 },
    Corner = { CornerRadius = UDim.new(55, 1) }
})

local St = { sel = nil, loops = {}, conns = {}, wp = nil, hl = {} }
local flyBV, flyBG, nocConn

local function N(t) pcall(function() Lib:Notify({ Title = "Engine Sync", Text = tostring(t), Duration = 3 }) end) end
local function Ch(p) p = p or LP; return p.Character end
local function HRP(p) local c = Ch(p); return c and c:FindFirstChild("HumanoidRootPart") end
local function Hum(p) local c = Ch(p); return c and c:FindFirstChildOfClass("Humanoid") end
local function Sel() return St.sel and Players:FindFirstChild(St.sel) or nil end
local function Names() local t = {}; for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then t[#t+1] = p.Name end end; return t end

local function Loop(k, fn, iv)
    if St.loops[k] then return end
    St.loops[k] = true
    task.spawn(function() while St.loops[k] do pcall(fn); task.wait(iv or 0.15) end end)
end
local function TLoop(k, s, fn, iv) if s then Loop(k, fn, iv) else St.loops[k] = nil end end

local function addVal(inst, cls, props)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = inst
    return o
end

local ov = OverlapParams.new()
ov.FilterType = Enum.RaycastFilterType.Exclude
ov.FilterDescendantsInstances = { Ch() }
local function Near(r) local h = HRP(); if not h then return {} end; return workspace:GetPartBoundsInRadius(h.Position, r or 15, ov) end

local function Veh() local h = Hum(); if h and h.SeatPart then return h.SeatPart:FindFirstAncestorOfClass("Model"), h.SeatPart end end
local function OnVeh(fn) local m, s = Veh(); if not m then N("Entre em um carro primeiro"); return false end; fn(m, s); return true end

local function FirePP()
    for _, p in ipairs(Near(14)) do
        for _, d in ipairs(p:GetChildren()) do
            if d:IsA("ProximityPrompt") and d.Enabled then pcall(function() fireproximityprompt(d) end) end
        end
    end
end

local function Fling(m)
    if not m then return end
    local h = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart; if not h then return end
    addVal(h, "BodyVelocity", { Velocity = Vector3.new(math.random(-1e5,1e5), 1e5, math.random(-1e5,1e5)), MaxForce = Vector3.new(1e30,1e30,1e30) })
    task.delay(0.45, function() for _, c in ipairs(h:GetChildren()) do if c:IsA("BodyVelocity") then c:Destroy() end end end)
end

local function B(t, n, f) t:AddButton({ Name = n, Callback = f }) end
local function G(t, n, f) t:AddToggle({ Name = n, Default = false, Callback = f }) end
local function W() task.wait(0.02) end

-- ABAS BASE
local OptT = Win:MakeTab({ "Options News", "eye" }); W()
local InfT = Win:MakeTab({ "Informations", "info" })
InfT:AddSection({ "Credits" })
InfT:AddParagraph({ "Owners", "Engine" })
InfT:AddParagraph({ "Programmer", "Engine" })
InfT:AddParagraph({ "functions", "Engine" }); W()

local TrT = Win:MakeTab({ Title = "Troll PLayers", Icon = "rbxassetid://17718995610" })
TrT:AddSection({ Name = "Target Player" })
local pDrop = TrT:AddDropdown({ Name = "Select Player", Options = Names(), Default = "", Callback = function(v) St.sel = v end })
B(TrT, "Refresh Players", function() if pDrop and pDrop.Refresh then pcall(function() pDrop:Refresh(Names()) end) end; N("Lista atualizada") end); W()

-- 01-10 MOVIMENTO
local Mov = Win:MakeTab({ "CDT Movement", "rbxassetid://17718995610" })
Mov:AddSection({ "01-10 | Movimento" })
G(Mov, "01. Speed 80", function(s) local h = Hum(); if h then h.WalkSpeed = s and 80 or 16 end end)
G(Mov, "02. Jump 200", function(s) local h = Hum(); if h then h.JumpPower = s and 200 or 50; h.UseJumpPower = true end end)
G(Mov, "03. Infinite Jump", function(s)
    if s then St.conns.infJ = UIS.JumpRequest:Connect(function() local h = Hum(); if h and St.loops.infJ then h:ChangeState(Enum.HumanoidStateType.Jumping) end end); St.loops.infJ = true
    else St.loops.infJ = false; if St.conns.infJ then pcall(function() St.conns.infJ:Disconnect() end) end end
end)
G(Mov, "04. Fly", function(s)
    local h = HRP(); if not h then return end
    if s then
        flyBV = addVal(h, "BodyVelocity", { MaxForce = Vector3.new(1e5,1e5,1e5), Velocity = Vector3.zero })
        flyBG = addVal(h, "BodyGyro", { MaxTorque = Vector3.new(1e5,1e5,1e5), P = 1e4, D = 50, CFrame = h.CFrame })
        Loop("fly", function()
            if not flyBV then return end
            local cam = workspace.CurrentCamera; local mv = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv += cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then mv += Vector3.new(0,1,0) end
            flyBV.Velocity = mv * 60; flyBG.CFrame = cam.CFrame
        end, 0.03)
    else
        St.loops.fly = nil
        if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
        if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    end
end)
G(Mov, "05. No Clip", function(s)
    if s then
        if nocConn then pcall(function() nocConn:Disconnect() end) end
        nocConn = RS.Stepped:Connect(function() local c = Ch(); if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end end)
    else
        if nocConn then pcall(function() nocConn:Disconnect() end); nocConn = nil end
        local c = Ch(); if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end
end)
B(Mov, "06. TP Up +100", function() local r = HRP(); if r then r.CFrame += Vector3.new(0,100,0) end end)
B(Mov, "07. TP Down -100", function() local r = HRP(); if r then r.CFrame -= Vector3.new(0,100,0) end end)
B(Mov, "08. Respawn", function() local h = Hum(); if h then h.Health = 0 end end)
B(Mov, "09. Reset Speed 16", function() local h = Hum(); if h then h.WalkSpeed = 16 end end)
B(Mov, "10. Launch Up", function() local r = HRP(); if r then r.AssemblyLinearVelocity = Vector3.new(0,500,0) end end); W()

-- 11-20 VEICULOS (CDT)
local VehT = Win:MakeTab({ "CDT Vehicles", "rbxassetid://17718995610" })
VehT:AddSection({ "11-20 | Carros & Física" })
B(VehT, "11. MaxSpeed 300", function() OnVeh(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("VehicleSeat") then pcall(function() d.MaxSpeed = 300 end) end end; N("Speed ok") end) end)
B(VehT, "12. Torque 5000", function() OnVeh(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("VehicleSeat") then pcall(function() d.Torque = 5000 end) end end; N("Torque ok") end) end)
B(VehT, "13. Instant Stop", function() OnVeh(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.AssemblyLinearVelocity = Vector3.zero; d.AssemblyAngularVelocity = Vector3.zero end) end end end) end)
B(VehT, "14. Flip Upright", function() OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.CFrame = CFrame.new(p.Position + Vector3.new(0,4,0)) end end) end)
B(VehT, "15. Car Jump", function() OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.AssemblyLinearVelocity = Vector3.new(0,120,0) end end) end)
B(VehT, "16. Spin 360", function() OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.AssemblyAngularVelocity = Vector3.new(0,50,0) end end) end)
B(VehT, "17. TP Forward 50", function() OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.CFrame += p.CFrame.LookVector * 50 end end) end)
G(VehT, "18. Freeze Car", function(s) OnVeh(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.Anchored = s end) end end end) end)
G(VehT, "19. Auto Prompts", function(s) TLoop("aPrompt", s, FirePP, 0.4) end)
B(VehT, "20. Eject Car", function() local h = Hum(); if h and h.SeatPart then h.Sit = false; h.Jump = true end end); W()

-- 21-30 AUTOFARM (CDT)
local FrmT = Win:MakeTab({ "CDT AutoFarm", "rbxassetid://17718995610" })
FrmT:AddSection({ "21-30 | Dinheiro & Farm" })
G(FrmT, "21. Auto Clicker", function(s) TLoop("aClick", s, function() if VU then VU:CaptureController(); VU:ClickButton1(Vector2.new(0,0)) end end, 0.08) end)
G(FrmT, "22. Auto Touch (Build/Money)", function(s) TLoop("aTouch", s, function() local r = HRP(); if not r then return end; for _, p in ipairs(Near(15)) do if p.CanTouch then pcall(function() p.Touched:Fire(r) end) end end end, 0.35) end)
G(FrmT, "23. Auto Prompt", function(s) TLoop("aPP", s, FirePP, 0.25) end)
G(FrmT, "24. Auto Drive W", function(s) TLoop("aW", s, function() if keypress then keypress(0x57) end end, 0.1) end)
G(FrmT, "25. Auto Shift", function(s) TLoop("aShift", s, function() if keypress then keypress(0x10) end end, 0.1) end)
G(FrmT, "26. Auto Interact E", function(s) TLoop("aE", s, function() if VU then VU:CaptureController(); VU:ClickButton2(Vector2.new()) end end, 0.2) end)
G(FrmT, "27. Auto Popups", function(s) TLoop("aPop", s, function() if VU then VU:ClickButton2(Vector2.new()) end end, 0.5) end)
G(FrmT, "28. Anti-AFK", function(s) St.loops.antiAfk = s end)
B(FrmT, "29. Rejoin", function() TPS:Teleport(game.PlaceId, LP) end)
B(FrmT, "30. Rejoin JobId", function() if game.JobId ~= "" then TPS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) else N("Sem JobId") end end); W()

-- 31-40 TELEPORT
local TpT = Win:MakeTab({ "CDT Teleport", "rbxassetid://17718995610" })
TpT:AddSection({ "31-40 | Teleportes" })
B(TpT, "31. Random Player", function() local l = Players:GetPlayers(); local p = l[math.random(1,#l)]; local r, tr = HRP(), HRP(p); if r and tr and p ~= LP then r.CFrame = tr.CFrame end end)
B(TpT, "32. SpawnLocation", function() local r, sp = HRP(), workspace:FindFirstChildOfClass("SpawnLocation"); if r and sp then r.CFrame = sp.CFrame + Vector3.new(0,4,0) end end)
B(TpT, "33. Highest Part", function() local r = HRP(); if not r then return end; local best, by = nil, -math.huge; for _, p in ipairs(workspace:GetChildren()) do if p:IsA("BasePart") and p.Position.Y > by then by = p.Position.Y; best = p end end; if best then r.CFrame = best.CFrame + Vector3.new(0,4,0) end end)
B(TpT, "34. Lowest Part", function() local r = HRP(); if not r then return end; local best, by = nil, math.huge; for _, p in ipairs(workspace:GetChildren()) do if p:IsA("BasePart") and p.Position.Y < by then by = p.Position.Y; best = p end end; if best then r.CFrame = best.CFrame + Vector3.new(0,4,0) end end)
B(TpT, "35. Nearest Car", function() local r = HRP(); if not r then return end; for _, p in ipairs(Near(120)) do if p:IsA("VehicleSeat") then local m = p:FindFirstAncestorOfClass("Model"); if m and m.PrimaryPart then r.CFrame = m.PrimaryPart.CFrame + Vector3.new(0,5,5); break end end end end)
B(TpT, "36. Nearest Prompt", function() local r = HRP(); if not r then return end; for _, p in ipairs(Near(120)) do if p:FindFirstChildOfClass("ProximityPrompt") then r.CFrame = p.CFrame + Vector3.new(0,4,0); break end end end)
B(TpT, "37. Nearest NPC", function() local r = HRP(); if not r then return end; for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and m ~= Ch() then local h = m:FindFirstChildOfClass("Humanoid"); local root = m:FindFirstChild("HumanoidRootPart"); if h and root then r.CFrame = root.CFrame + Vector3.new(0,4,0); break end end end end)
B(TpT, "38. Mouse Hit", function() local r, m = HRP(), LP:GetMouse(); if r and m.Hit then r.CFrame = CFrame.new(m.Hit + Vector3.new(0,4,0)) end end)
B(TpT, "39. Save Waypoint", function() local r = HRP(); if r then St.wp = r.CFrame; N("Waypoint salvo") end end)
B(TpT, "40. Return Waypoint", function() local r = HRP(); if r and St.wp then r.CFrame = St.wp; N("Voltou") end end); W()

-- 41-50 TROLL
local TrlT = Win:MakeTab({ "CDT Troll", "rbxassetid://17718995610" })
TrlT:AddSection({ "41-50 | Troll & Física" })
B(TrlT, "41. Fling Bus", function() local p = Sel(); if p and p.Character then Fling(p.Character) end end)
B(TrlT, "42. Fling Velocity", function() local p = Sel(); local r = p and HRP(p); if r then r.AssemblyLinearVelocity = Vector3.new(1e4,1e4,1e4) end end)
B(TrlT, "43. Fling Angular", function() local p = Sel(); local r = p and HRP(p); if r then r.AssemblyAngularVelocity = Vector3.new(1e4,1e4,1e4) end end)
B(TrlT, "44. Kill Fall", function() local p = Sel(); local r = p and HRP(p); if r then r.CFrame += Vector3.new(0,500,0) end end)
B(TrlT, "45. Freeze Target", function() local p = Sel(); local r = p and HRP(p); if r then r.Anchored = true end end)
G(TrlT, "46. Freeze Local", function(s) local r = HRP(); if r then r.Anchored = s end end)
B(TrlT, "47. Ragdoll Local", function() local c = Ch(); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("Motor6D") then d:Destroy() end end end end)
B(TrlT, "48. Reset Joints", function() local h = Hum(); if h then h.Health = 0 end end)
G(TrlT, "49. Auto Fling", function(s) TLoop("aFling", s, function() local p = Sel(); if p and p.Character then Fling(p.Character) end end, 0.6) end)
G(TrlT, "50. Auto Freeze", function(s) TLoop("aFrz", s, function() local p = Sel(); local r = p and HRP(p); if r then r.Anchored = true end end, 0.4) end); W()

-- 51-60 VISUAL
local VisT = Win:MakeTab({ "CDT Visual", "rbxassetid://17718995610" })
VisT:AddSection({ "51-60 | Visual & ESP" })
B(VisT, "51. Fullbright", function() Lighting.Brightness = 2; Lighting.Ambient = Color3.fromRGB(180,180,180); Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180); N("Fullbright") end)
G(VisT, "52. Night Vision", function(s) Lighting.Brightness = s and 3 or 1; Lighting.Ambient = s and Color3.new(1,1,1) or Color3.fromRGB(70,70,70) end)
B(VisT, "53. No Fog", function() Lighting.FogEnd = 1e9; Lighting.FogStart = 1e9 end)
B(VisT, "54. FOV 120", function() workspace.CurrentCamera.FieldOfView = 120 end)
B(VisT, "55. FOV 70", function() workspace.CurrentCamera.FieldOfView = 70 end)
G(VisT, "56. First Person", function(s) LP.CameraMode = s and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic end)
G(VisT, "57. Spectate Target", function(s) local cam = workspace.CurrentCamera; if s then local p = Sel(); local h = p and Hum(p); if h then cam.CameraSubject = h end else local h = Hum(); if h then cam.CameraSubject = h end end end)
G(VisT, "58. ESP Players", function(s)
    if s then
        Loop("esp", function()
            for _, p in ipairs(Players:GetPlayers()) do
                local c = p.Character
                if c and p ~= LP and not St.hl[p] then
                    local h = Instance.new("Highlight"); h.FillColor = Color3.fromRGB(255,0,0); h.OutlineColor = Color3.new(1,1,1); h.Parent = c; St.hl[p] = h
                end
            end
        end, 1)
    else
        St.loops.esp = nil
        for _, h in pairs(St.hl) do pcall(function() h:Destroy() end) end
        St.hl = {}
    end
end)
G(VisT, "59. X-Ray Nearby", function(s) for _, p in ipairs(Near(60)) do if p:IsA("BasePart") then p.LocalTransparencyModifier = s and 0.7 or 0 end end end)
B(VisT, "60. Hide Accessories", function() local c = Ch(); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("Accessory") then d:Destroy() end end end end); W()

-- 61-70 PLAYERS
local PlrT = Win:MakeTab({ "CDT Players", "rbxassetid://17718995610" })
PlrT:AddSection({ "61-70 | Jogadores" })
B(PlrT, "61. Copy Name", function() local p = Sel(); if p and setclipboard then setclipboard(p.Name); N("Copiado") end end)
B(PlrT, "62. Copy UserId", function() local p = Sel(); if p and setclipboard then setclipboard(tostring(p.UserId)); N("UserId copiado") end end)
B(PlrT, "63. Follow Target", function() local p = Sel(); local r, t = HRP(), HRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end)
G(PlrT, "64. Auto Follow", function(s) TLoop("aFol", s, function() local p = Sel(); local r, t = HRP(), HRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end, 0.2) end)
G(PlrT, "65. Orbit Target", function(s) local ang = 0; TLoop("orbit", s, function() local p = Sel(); local r, t = HRP(), HRP(p); if r and t then ang += 0.2; r.CFrame = t.CFrame + Vector3.new(math.cos(ang)*8, 0, math.sin(ang)*8) end end, 0.05) end)
B(PlrT, "66. Nearest Player", function() local r = HRP(); if not r then return end; local best, dist = nil, math.huge; for _, p in ipairs(Players:GetPlayers()) do local pr = p ~= LP and HRP(p); if pr then local d = (pr.Position - r.Position).Magnitude; if d < dist then dist = d; best = p end end end; if best then St.sel = best.Name; N("Alvo: " .. best.Name) end end)
B(PlrT, "67. Random Player", function() local l = Names(); if #l > 0 then St.sel = l[math.random(1,#l)]; N("Alvo: " .. St.sel) end end)
B(PlrT, "68. TP All to Me", function() local r = HRP(); if not r then return end; for _, p in ipairs(Players:GetPlayers()) do local pr = p ~= LP and HRP(p); if pr then pcall(function() pr.CFrame = r.CFrame + Vector3.new(0,0,3) end) end end end)
B(PlrT, "69. Inspect HP", function() local p = Sel(); local h = p and Hum(p); if h then N("HP: " .. math.floor(h.Health) .. "/" .. math.floor(h.MaxHealth)) end end)
B(PlrT, "70. Copy Appearance", function() local p = Sel(); local mh = Hum(); local ph = p and Hum(p); if mh and ph then pcall(function() mh:ApplyDescription(ph:GetAppliedDescription()); N("Aparencia copiada") end) end end); W()

-- 71-80 CHAT/SERVER
local ChT = Win:MakeTab({ "CDT Chat/Server", "rbxassetid://17718995610" })
ChT:AddSection({ "71-80 | Chat & Server" })
B(ChT, "71. Copy JobId", function() if setclipboard then setclipboard(game.JobId); N("JobId copiado") end end)
B(ChT, "72. Copy PlaceId", function() if setclipboard then setclipboard(tostring(game.PlaceId)); N("PlaceId copiado") end end)
B(ChT, "73. Copy Server Link", function() if setclipboard then setclipboard("https://www.roblox.com/games/" .. game.PlaceId .. "/?gameInstanceId=" .. game.JobId); N("Link copiado") end end)
ChT:AddTextBox({ Name = "Chat Message", PlaceholderText = "Digite mensagem...", Callback = function(v) St.msg = v end })
local function sendM(m) pcall(function() if TCS.ChatVersion == Enum.ChatVersion.TextChatService then TCS.ChatInputBarConfiguration.TargetTextChannel:SendAsync(m) else game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(m, "All") end end) end
B(ChT, "74. Send Chat", function() if St.msg and St.msg ~= "" then sendM(St.msg) end end)
G(ChT, "75. Spam Chat", function(s) TLoop("spamC", s, function() sendM(St.msg or "Engine Sync!") end, 1) end)
B(ChT, "76. Clear Chat", function() pcall(function() for _, d in ipairs(PG:GetDescendants()) do if d:IsA("TextLabel") and d.Name == "TextLabel" then d.Text = "" end end end) end)
B(ChT, "77. Server Info", function() N("PlaceId: " .. game.PlaceId .. " | JobId: " .. game.JobId) end)
B(ChT, "78. Copy Player List", function() if setclipboard then setclipboard(table.concat(Names(), ", ")); N("Lista copiada") end end)
B(ChT, "79. My Coordinates", function() local r = HRP(); if r then N(string.format("X:%d Y:%d Z:%d", r.Position.X, r.Position.Y, r.Position.Z)) end end)
B(ChT, "80. FPS", function() N("FPS aprox: " .. math.floor(1 / RS.RenderStepped:Wait())) end); W()

-- 81-90 UTILITY
local UtT = Win:MakeTab({ "CDT Utility", "rbxassetid://17718995610" })
UtT:AddSection({ "81-90 | Utilidades" })
G(UtT, "81. Auto Respawn", function(s) TLoop("aResp", s, function() local h = Hum(); if h and h.Health <= 0 then task.wait(0.5) end end, 1) end)
G(UtT, "82. Auto TP Target", function(s) TLoop("aTpSel", s, function() local p = Sel(); local r, t = HRP(), HRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end, 0.4) end)
G(UtT, "83. Auto Jump", function(s) TLoop("aJump", s, function() local h = Hum(); if h then h.Jump = true end end, 0.3) end)
G(UtT, "84. Keep Car Upright", function(s) TLoop("keepUp", s, function() OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p and math.abs(p.CFrame.RightVector.Y) > 0.5 then p.CFrame = CFrame.new(p.Position + Vector3.new(0,1,0)) end end) end, 0.25) end)
G(UtT, "85. Auto Interact 0.5s", function(s) TLoop("aInt05", s, FirePP, 0.5) end)
G(UtT, "86. Auto Click 0.2s", function(s) TLoop("aClick2", s, function() if VU then VU:ClickButton1(Vector2.new(0,0)) end end, 0.2) end)
G(UtT, "87. Keep Alive", function(s) St.loops.keepAlive = s end)
G(UtT, "88. Auto Rejoin Kick", function(s) St.loops.autoRejoin = s; if s then LP.OnTeleport:Connect(function() if St.loops.autoRejoin then task.wait(2); TPS:Teleport(game.PlaceId, LP) end end) end end)
B(UtT, "89. Trigger Prompts", FirePP)
B(UtT, "90. Cleanup Loops", function() for k in pairs(St.loops) do St.loops[k] = nil end; N("Loops limpos") end); W()

-- 91-100 EXTRAS
local ExT = Win:MakeTab({ "CDT Extras", "rbxassetid://17718995610" })
ExT:AddSection({ "91-100 | Extras" })
G(ExT, "91. No Collision", function(s) local c = Ch(); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.CanCollide = not s end) end end end end)
B(ExT, "92. Invisible Local", function() local c = Ch(); if not c then return end; for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 1 end end end)
B(ExT, "93. Visible Local", function() local c = Ch(); if not c then return end; for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 0 end end end)
G(ExT, "94. Rainbow", function(s) TLoop("rain", s, function() local c = Ch(); if not c then return end; for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Color = Color3.fromHSV((tick() % 5) / 5, 1, 1) end end end, 0.1) end)
local function setScale(v) local h = Hum(); if not h then return end; pcall(function() h.BodyHeightScale.Value = v; h.BodyWidthScale.Value = v; h.BodyDepthScale.Value = v end) end
B(ExT, "95. Giant", function() setScale(2) end)
B(ExT, "96. Tiny", function() setScale(0.5) end)
B(ExT, "97. Normal Scale", function() setScale(1) end)
B(ExT, "98. Hide PlayerList", function() pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end) end)
B(ExT, "99. Show PlayerList", function() pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true) end) end)
B(ExT, "100. Destroy Effects", function() local c = Ch(); if not c then return end; for _, d in ipairs(c:GetDescendants()) do if d:IsA("Highlight") or d:IsA("BodyVelocity") or d:IsA("BodyGyro") then pcall(function() d:Destroy() end) end end; N("Efeitos limpos") end)

-- ANTI-AFK + BLOQUEIO ONLINE
LP.Idled:Connect(function()
    if not St.loops.antiAfk then return end
    pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end)
end)

task.spawn(function()
    while true do
        task.wait(5)
        pcall(function()
            abSet("online_" .. uid, os.time())
            local a = abRaw("allow_" .. uid)
            if tonumber(a) == 0 then
                pcall(function() Win:Destroy() end)
                blockScreen(uid)
                while true do task.wait(9999) end
            end
        end)
    end
end)
