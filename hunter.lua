local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local LP = Players.LocalPlayer

local ABACUS = "https://abacus.jasoncameron.dev/"
local NS = "hunterhub31-cmd"
getgenv().EngineDisabled = false

-- HWID automático
local HWID = "unknown"
pcall(function()
    if getgenv().get_hwid then
        HWID = tostring(getgenv().get_hwid())
    else
        local ok, cid = pcall(function()
            return game:GetService("RbxAnalyticsService"):GetClientId()
        end)
        if ok and cid then HWID = tostring(cid) end
    end
end)

local function abGetRaw(key)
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

local function abGet(key)
    local raw = abGetRaw(key)
    return tonumber(raw) or 0
end

local function abHit(key)
    pcall(function()
        local url = ABACUS .. "hit/" .. NS .. "/" .. key .. "?cb=" .. tostring(os.clock()) .. math.random(1000,9999)
        if request then request({ Url = url, Method = "GET" }) else game:HttpGet(url) end
    end)
end

local function abSet(key, val)
    pcall(function()
        local url = ABACUS .. "set/" .. NS .. "/" .. key .. "/" .. tostring(val) .. "?cb=" .. tostring(os.clock()) .. math.random(1000,9999)
        if request then request({ Url = url, Method = "GET" }) else game:HttpGet(url) end
    end)
end

-- Registra UserId automaticamente na lista geral
local function addToList(uid)
    local raw = abGetRaw("all_users")
    if raw == "" or raw == "0" then raw = "" end
    local found = false
    for part in raw:gmatch("[^,]+") do
        if part == uid then found = true; break end
    end
    if not found then
        local novo = raw == "" and uid or (raw .. "," .. uid)
        abSet("all_users", novo)
    end
end

local userId = tostring(LP.UserId)
local allowKey = "allow_" .. userId
local hwidKey  = "hwid_"  .. userId

-- Checa se já existe registro
local allowRaw = abGetRaw(allowKey)
local savedHwidRaw = abGetRaw(hwidKey)
local allow = tonumber(allowRaw) or -1
local savedHwid = savedHwidRaw

if allow == -1 or allowRaw == "" then
    -- primeira vez: libera e registra HWID
    abSet(allowKey, 1)
    abSet(hwidKey, HWID)
    allow = 1
else
    -- já existe: confere HWID
    if savedHwid ~= "" and savedHwid ~= "0" and tostring(savedHwid) ~= HWID then
        allow = 0
    end
end

-- Sempre registra o nome e o UserId na lista geral
addToList(userId)
abSet("name_" .. userId, LP.Name)
abHit("exec_count")
abSet("online_" .. userId, os.time())

if allow == 0 then
    local PG = LP:WaitForChild("PlayerGui")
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
    t.Text = "Engine Sync BLOQUEADO\nSeu UserId: " .. userId .. "\nFale com o admin para liberar."
    return
end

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

local OptT = Win:MakeTab({ "Options News", "eye" })
local InfT = Win:MakeTab({ "Informations", "info" })

InfT:AddSection({ "Credits" })
InfT:AddParagraph({ "Owners", "Engine" })
InfT:AddParagraph({ "Programmer", "Engine" })
InfT:AddParagraph({ "functions", "Engine" })

local TrT = Win:MakeTab({ Title = "Troll PLayers", Icon = "rbxassetid://17718995610" })
TrT:AddSection({ Name = "Target Player" })

local names = {}
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP then names[#names + 1] = p.Name end
end

TrT:AddDropdown({
    Name = "Select Player",
    Options = names,
    Default = "",
    Callback = function(v) end
})

task.spawn(function()
    while not getgenv().EngineDisabled do
        task.wait(15)
        pcall(function()
            abSet("online_" .. userId, os.time())
            local a = abGet(allowKey)
            if a == 0 then
                getgenv().EngineDisabled = true
                pcall(function() Win:Destroy() end)
            end
        end)
    end
end)
