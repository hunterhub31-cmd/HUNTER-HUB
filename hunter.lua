local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local LP = Players.LocalPlayer

local ABACUS = "https://abacus.jasoncameron.dev/"
local NS = "hunterhub31-cmd"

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

-- Registra UserId na lista
local uid = tostring(LP.UserId)
local raw = abRaw("all_users")
if raw == "0" then raw = "" end
local found = false
for part in raw:gmatch("[^,]+") do
    if part == uid then found = true break end
end
if not found then
    abSet("all_users", raw == "" and uid or (raw .. "," .. uid))
end

abSet("name_" .. uid, LP.Name)
abHit("exec_count")
abSet("online_" .. uid, os.time())

-- Checa liberação
local allowRaw = abRaw("allow_" .. uid)
if allowRaw == "" then
    abSet("allow_" .. uid, 1)
    allowRaw = "1"
end

if tonumber(allowRaw) == 0 then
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
    t.Text = "Engine Sync BLOQUEADO\nUserId: " .. uid
    return
end

-- LIB + WINDOW (exatamente o visual que já funcionou)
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

-- Verifica bloqueio a cada 15s
task.spawn(function()
    while true do
        task.wait(15)
        pcall(function()
            abSet("online_" .. uid, os.time())
            local a = abRaw("allow_" .. uid)
            if tonumber(a) == 0 then
                pcall(function() Win:Destroy() end)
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
                t.Text = "Engine Sync BLOQUEADO\nUserId: " .. uid
                task.wait(9999)
            end
        end)
    end
end)
