--[[
    NOTICE OF INTELLECTUAL PROPERTY PROTECTION
    THE REMOVAL OF CREDITS FROM HUNTER IS EXTREMELY PROHIBITED
    Hunter Hub - CDT Edition
]]

local Players = game:GetService("Players")
local UIS     = game:GetService("UserInputService")
local RS      = game:GetService("RunService")
local Lighting= game:GetService("Lighting")
local TPS     = game:GetService("TeleportService")
local Http    = game:GetService("HttpService")
local TCS     = game:GetService("TextChatService")
local VU      = game:GetService("VirtualUser")
local SG      = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local START = os.time()
getgenv().HunterDisabled = false

local Lib
do
    local ok, res = pcall(function()
        return loadstring(game:HttpGet("https://api.rubis.app/v2/scrap/CxbLYclujQ7trDko/raw"))()
    end)
    if not ok or not res then warn("[Hunter] Lib fail:", res); return end
    Lib = res
end

local Win = Lib:MakeWindow({ Title = " Hunter Hub ", SubTitle = "Hunter", LoadText = "hi voldex", Flags = "Hunter Hub" })
Win:AddMinimizeButton({ Button = { Image = "rbxassetid://94197497057242", BackgroundTransparency = 1 }, Corner = { CornerRadius = UDim.new(55, 1) } })

task.delay(1, function()
    pcall(function()
        Win:Dialog({ Title = "Hunter Admin", Text = "Compre agora o melhor painel admin do mercado pelo menor preco", Options = { { "Open", function() end } } })
    end)
end)

local State = { selected = nil, loops = {}, conns = {}, wp = nil, hl = {} }

local function N(t) pcall(function() Lib:Notify({ Title = "Hunter Hub", Text = tostring(t or ""), Duration = 3 }) end) end
local function Char(p) p = p or LP; return p and p.Character end
local function HRP(p) local c = Char(p); return c and c:FindFirstChild("HumanoidRootPart") end
local function Hum(p) local c = Char(p); return c and c:FindFirstChildOfClass("Humanoid") end
local function Sel() return State.selected and Players:FindFirstChild(State.selected) or nil end
local function Names() local t = {}; for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then t[#t+1] = p.Name end end; return t end

local function Loop(k, fn, iv)
    if State.loops[k] then return end
    State.loops[k] = true
    task.spawn(function() while State.loops[k] do pcall(fn); task.wait(iv or 0.15) end end)
end
local function TLoop(k, s, fn, iv) if s then Loop(k, fn, iv) else State.loops[k] = nil end end

local function addVal(inst, cls, props)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = inst
    return o
end

local ov = OverlapParams.new()
ov.FilterType = Enum.RaycastFilterType.Exclude
ov.FilterDescendantsInstances = { Char() }
local function Near(r) local h = HRP(); if not h then return {} end; return workspace:GetPartBoundsInRadius(h.Position, r or 15, ov) end

local function getVeh() local h = Hum(); if h and h.SeatPart then return h.SeatPart:FindFirstAncestorOfClass("Model"), h.SeatPart end end
local function OnVeh(fn) local m, s = getVeh(); if not m then N("Entre em um veiculo primeiro"); return false end; fn(m, s); return true end

local function FirePP()
    for _, p in ipairs(Near(14)) do
        for _, d in ipairs(p:GetChildren()) do
            if d:IsA("ProximityPrompt") and d.Enabled then pcall(function() fireproximityprompt(d) end) end
        end
    end
end

local function Fling(m)
    if not m then return end
    local h = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
    if not h then return end
    addVal(h, "BodyVelocity", { Velocity = Vector3.new(math.random(-1e5,1e5), 1e5, math.random(-1e5,1e5)), MaxForce = Vector3.new(1e30,1e30,1e30) })
    task.delay(0.45, function() for _, c in ipairs(h:GetChildren()) do if c:IsA("BodyVelocity") then c:Destroy() end end end)
end

local U = {
    N = N, Char = Char, HRP = HRP, Hum = Hum, Sel = Sel, Names = Names,
    Loop = Loop, TLoop = TLoop, addVal = addVal, Near = Near, OnVeh = OnVeh,
    FirePP = FirePP, Fling = Fling, UIS = UIS, RS = RS, Lighting = Lighting,
    TPS = TPS, TCS = TCS, VU = VU, SG = SG, flyBV = nil, flyBG = nil, nocConn = nil
}

local OptT = Win:MakeTab({ "Options News", "eye" }); task.wait(0.03)
local InfT = Win:MakeTab({ "Informations", "info" })
InfT:AddSection({ "Credits" })
InfT:AddParagraph({ "Owners", "Hunter" })
InfT:AddParagraph({ "Programmer", "Hunter" })
InfT:AddParagraph({ "functions", "Hunter" }); task.wait(0.03)

local TrT = Win:MakeTab({ Title = "Troll PLayers", Icon = "rbxassetid://17718995610" })
TrT:AddSection({ Name = "Target Player" })
local pDrop = TrT:AddDropdown({ Name = "Select Player", Options = Names(), Default = "", Callback = function(v) State.selected = v end })
TrT:AddButton({ Name = "Refresh Players", Callback = function() if pDrop and pDrop.Refresh then pcall(function() pDrop:Refresh(Names()) end) end; N("Lista atualizada: " .. #Names()) end }); task.wait(0.03)

local okF, LoadFuncs = pcall(function()
    local src = game:HttpGet("https://raw.githubusercontent.com/hunterhub31-cmd/HUNTER-HUB/main/funcs.lua")
    return loadstring(src)()
end)
if okF and type(LoadFuncs) == "function" then
    pcall(LoadFuncs, Win, Lib, State, U, LP, PG)
else
    N("Erro ao carregar funcs.lua")
end

LP.Idled:Connect(function()
    if not State.loops.antiAfk then return end
    pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end)
end)

task.spawn(function()
    pcall(function()
        local url = "https://abacus.jasoncameron.dev/hit/hunterhub31-cmd/hunter-hub?cb=" .. tostring(os.clock()) .. math.random(1000,9999)
        if request then request({ Url = url, Method = "GET" }) else game:HttpGet(url) end
    end)
end)

local NTFY = "https://ntfy.sh/hunterhub31_cmd_online_v1"
task.spawn(function()
    while not getgenv().HunterDisabled do
        pcall(function()
            local body = LP.Name .. "|" .. LP.UserId .. "|" .. (game.JobId ~= "" and game.JobId or "privado") .. "|" .. os.time()
            if request then request({ Url = NTFY, Method = "POST", Body = body, Headers = { ["Content-Type"] = "text/plain" } }) end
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
    local h = Hum(); if h then pcall(function() h.WalkSpeed = 16; h.JumpPower = 50 end) end
    local r = HRP()
    if r then
        pcall(function()
            r.Anchored = false
            for _, c in ipairs(r:GetChildren()) do if c:IsA("BodyVelocity") or c:IsA("BodyGyro") then c:Destroy() end end
        end)
    end
    pcall(function() Lighting.Brightness = 1; Lighting.Ambient = Color3.fromRGB(70,70,70); Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70) end)
    local function CloseG(cont)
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
    CloseG(PG)
    pcall(function() CloseG(game:GetService("CoreGui")) end)
    if gethui then pcall(function() CloseG(gethui()) end) end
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
                local d = Http:JSONDecode(res)
                local v = d and tonumber(d.value) or 0
                if v > 100000000000 then v = math.floor(v / 1000) end
                if v > 0 and v >= (START - 5) then getgenv().HunterStop() end
            end
        end)
    end
end)

if OptT and OptT.AddButton then
    OptT:AddSection({ "Jogadores Usando" })
    OptT:AddButton({ Name = "Ver quem esta usando", Callback = function()
        pcall(function()
            local res = game:HttpGet(NTFY .. "/json?poll=1&since=90s&cb=" .. tostring(os.clock()))
            local nomes, vistos = {}, {}
            for l in res:gmatch("[^\r\n]+") do
                local ok, d = pcall(function() return Http:JSONDecode(l) end)
                if ok and d and d.message then
                    local name, uid = d.message:match("([^|]+)|(%d+)")
                    if name and uid and not vistos[uid] then vistos[uid] = true; nomes[#nomes+1] = name end
                end
            end
            N(#nomes > 0 and ("Usando: " .. table.concat(nomes, ", ")) or "Ninguem usando agora")
        end)
    end })
    OptT:AddButton({ Name = "DESLIGAR SCRIPT", Callback = function() getgenv().HunterStop() end })
end
