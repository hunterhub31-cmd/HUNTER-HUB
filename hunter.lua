local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Lib = loadstring(game:HttpGet("https://api.rubis.app/v2/scrap/CxbLYclujQ7trDko/raw"))()

local Win = Lib:MakeWindow({
    Title = " Hunter Hub ",
    SubTitle = "Hunter",
    LoadText = "hi voldex",
    Flags = "Hunter Hub"
})

Win:AddMinimizeButton({
    Button = { Image = "rbxassetid://94197497057242", BackgroundTransparency = 1 },
    Corner = { CornerRadius = UDim.new(55, 1) }
})

local OptT = Win:MakeTab({ "Options News", "eye" })
local InfT = Win:MakeTab({ "Informations", "info" })

InfT:AddSection({ "Credits" })
InfT:AddParagraph({ "Owners", "Hunter" })
InfT:AddParagraph({ "Programmer", "Hunter" })
InfT:AddParagraph({ "functions", "Hunter" })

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
