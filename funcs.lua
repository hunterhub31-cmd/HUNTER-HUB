local function LoadFuncs(Win, Lib, State, U, LP, PG)
    local Mov = Win:MakeTab({ "CDT Movement", "rbxassetid://17718995610" })
    Mov:AddSection({ "01-10 | Movimento" })
    Mov:AddToggle({ Name = "01. Speed 80", Callback = function(s) local h = U.Hum(); if h then h.WalkSpeed = s and 80 or 16 end end })
    Mov:AddToggle({ Name = "02. Jump 200", Callback = function(s) local h = U.Hum(); if h then h.JumpPower = s and 200 or 50; h.UseJumpPower = true end end })
    Mov:AddToggle({ Name = "03. Infinite Jump", Callback = function(s)
        if s then
            State.conns.infJ = U.UIS.JumpRequest:Connect(function()
                local h = U.Hum(); if h and State.loops.infJ then h:ChangeState(Enum.HumanoidStateType.Jumping) end
            end)
            State.loops.infJ = true
        else
            State.loops.infJ = false
            if State.conns.infJ then pcall(function() State.conns.infJ:Disconnect() end) end
        end
    end })
    Mov:AddToggle({ Name = "04. Fly", Callback = function(s)
        local h = U.HRP(); if not h then return end
        if s then
            U.flyBV = U.addVal(h, "BodyVelocity", { MaxForce = Vector3.new(1e5,1e5,1e5), Velocity = Vector3.zero })
            U.flyBG = U.addVal(h, "BodyGyro", { MaxTorque = Vector3.new(1e5,1e5,1e5), P = 1e4, D = 50, CFrame = h.CFrame })
            U.Loop("fly", function()
                if not U.flyBV then return end
                local cam = workspace.CurrentCamera; local mv = Vector3.zero
                if U.UIS:IsKeyDown(Enum.KeyCode.W) then mv += cam.CFrame.LookVector end
                if U.UIS:IsKeyDown(Enum.KeyCode.S) then mv -= cam.CFrame.LookVector end
                if U.UIS:IsKeyDown(Enum.KeyCode.A) then mv -= cam.CFrame.RightVector end
                if U.UIS:IsKeyDown(Enum.KeyCode.D) then mv += cam.CFrame.RightVector end
                if U.UIS:IsKeyDown(Enum.KeyCode.Space) then mv += Vector3.new(0,1,0) end
                if U.UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv -= Vector3.new(0,1,0) end
                U.flyBV.Velocity = mv * 60; U.flyBG.CFrame = cam.CFrame
            end, 0.03)
        else
            State.loops.fly = nil
            if U.flyBV then pcall(function() U.flyBV:Destroy() end); U.flyBV = nil end
            if U.flyBG then pcall(function() U.flyBG:Destroy() end); U.flyBG = nil end
        end
    end })
    Mov:AddToggle({ Name = "05. No Clip", Callback = function(s)
        if s then
            U.nocConn = U.RS.Stepped:Connect(function()
                local c = U.Char(); if not c then return end
                for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
            end)
        else
            if U.nocConn then pcall(function() U.nocConn:Disconnect() end); U.nocConn = nil end
            local c = U.Char(); if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
        end
    end })
    Mov:AddButton({ Name = "06. TP Up +100", Callback = function() local r = U.HRP(); if r then r.CFrame += Vector3.new(0,100,0) end end })
    Mov:AddButton({ Name = "07. TP Down -100", Callback = function() local r = U.HRP(); if r then r.CFrame -= Vector3.new(0,100,0) end end })
    Mov:AddButton({ Name = "08. Respawn", Callback = function() local h = U.Hum(); if h then h.Health = 0 end end })
    Mov:AddButton({ Name = "09. Reset Speed", Callback = function() local h = U.Hum(); if h then h.WalkSpeed = 16 end end })
    Mov:AddButton({ Name = "10. Launch Up", Callback = function() local r = U.HRP(); if r then r.AssemblyLinearVelocity = Vector3.new(0,500,0) end end })

    local Veh = Win:MakeTab({ "CDT Vehicles", "rbxassetid://17718995610" })
    Veh:AddSection({ "11-20 | Veiculos" })
    Veh:AddButton({ Name = "11. MaxSpeed 300", Callback = function() U.OnVeh(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("VehicleSeat") then pcall(function() d.MaxSpeed = 300 end) end end end) end })
    Veh:AddButton({ Name = "12. Torque 5000", Callback = function() U.OnVeh(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("VehicleSeat") then pcall(function() d.Torque = 5000 end) end end end) end })
    Veh:AddButton({ Name = "13. Stop Vehicle", Callback = function() U.OnVeh(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.AssemblyLinearVelocity = Vector3.zero; d.AssemblyAngularVelocity = Vector3.zero end) end end end) end })
    Veh:AddButton({ Name = "14. Flip Upright", Callback = function() U.OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.CFrame = CFrame.new(p.Position + Vector3.new(0,4,0)) end end) end })
    Veh:AddButton({ Name = "15. Vehicle Jump", Callback = function() U.OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.AssemblyLinearVelocity = Vector3.new(0,120,0) end end) end })
    Veh:AddButton({ Name = "16. Spin 360", Callback = function() U.OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.AssemblyAngularVelocity = Vector3.new(0,50,0) end end) end })
    Veh:AddButton({ Name = "17. TP Forward 50", Callback = function() U.OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p then p.CFrame += p.CFrame.LookVector * 50 end end) end })
    Veh:AddToggle({ Name = "18. Freeze Vehicle", Callback = function(s) U.OnVeh(function(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.Anchored = s end) end end end) end })
    Veh:AddToggle({ Name = "19. Auto Prompts", Callback = function(s) U.TLoop("aPrompt", s, U.FirePP, 0.4) end })
    Veh:AddButton({ Name = "20. Eject", Callback = function() local h = U.Hum(); if h and h.SeatPart then h.Sit = false; h.Jump = true end end })

    local Frm = Win:MakeTab({ "CDT AutoFarm", "rbxassetid://17718995610" })
    Frm:AddSection({ "21-30 | AutoFarm" })
    Frm:AddToggle({ Name = "21. Auto Clicker", Callback = function(s) U.TLoop("aClick", s, function() if U.VU then U.VU:CaptureController(); U.VU:ClickButton1(Vector2.new(0,0)) end end, 0.08) end })
    Frm:AddToggle({ Name = "22. Auto Touch", Callback = function(s) U.TLoop("aTouch", s, function() local r = U.HRP(); if not r then return end; for _, p in ipairs(U.Near(15)) do if p.CanTouch then pcall(function() p.Touched:Fire(r) end) end end end, 0.35) end })
    Frm:AddToggle({ Name = "23. Auto Prompt", Callback = function(s) U.TLoop("aPP", s, U.FirePP, 0.25) end })
    Frm:AddToggle({ Name = "24. Auto W", Callback = function(s) U.TLoop("aW", s, function() if keypress then keypress(0x57) end end, 0.1) end })
    Frm:AddToggle({ Name = "25. Auto Shift", Callback = function(s) U.TLoop("aShift", s, function() if keypress then keypress(0x10) end end, 0.1) end })
    Frm:AddToggle({ Name = "26. Auto E", Callback = function(s) U.TLoop("aE", s, function() if U.VU then U.VU:CaptureController(); U.VU:ClickButton2(Vector2.new()) end end, 0.2) end })
    Frm:AddToggle({ Name = "27. Auto Popups", Callback = function(s) U.TLoop("aPop", s, function() if U.VU then U.VU:ClickButton2(Vector2.new()) end end, 0.5) end })
    Frm:AddToggle({ Name = "28. Anti-AFK", Callback = function(s) State.loops.antiAfk = s end })
    Frm:AddButton({ Name = "29. Rejoin", Callback = function() U.TPS:Teleport(game.PlaceId, LP) end })
    Frm:AddButton({ Name = "30. Rejoin JobId", Callback = function() if game.JobId ~= "" then U.TPS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) else U.N("Sem JobId") end end })

    local Tp = Win:MakeTab({ "CDT Teleport", "rbxassetid://17718995610" })
    Tp:AddSection({ "31-40 | Teleportes" })
    Tp:AddButton({ Name = "31. Random Player", Callback = function() local l = LP.Parent:GetPlayers(); local p = l[math.random(1,#l)]; local r, tr = U.HRP(), U.HRP(p); if r and tr and p ~= LP then r.CFrame = tr.CFrame end end })
    Tp:AddButton({ Name = "32. Spawn", Callback = function() local r, sp = U.HRP(), workspace:FindFirstChildOfClass("SpawnLocation"); if r and sp then r.CFrame = sp.CFrame + Vector3.new(0,4,0) end end })
    Tp:AddButton({ Name = "33. Highest Part", Callback = function() local r = U.HRP(); if not r then return end; local best, by = nil, -math.huge; for _, p in ipairs(workspace:GetChildren()) do if p:IsA("BasePart") and p.Position.Y > by then by = p.Position.Y; best = p end end; if best then r.CFrame = best.CFrame + Vector3.new(0,4,0) end end })
    Tp:AddButton({ Name = "34. Lowest Part", Callback = function() local r = U.HRP(); if not r then return end; local best, by = nil, math.huge; for _, p in ipairs(workspace:GetChildren()) do if p:IsA("BasePart") and p.Position.Y < by then by = p.Position.Y; best = p end end; if best then r.CFrame = best.CFrame + Vector3.new(0,4,0) end end })
    Tp:AddButton({ Name = "35. Nearest Vehicle", Callback = function() local r = U.HRP(); if not r then return end; for _, p in ipairs(U.Near(120)) do if p:IsA("VehicleSeat") then local m = p:FindFirstAncestorOfClass("Model"); if m and m.PrimaryPart then r.CFrame = m.PrimaryPart.CFrame + Vector3.new(0,5,5); break end end end end })
    Tp:AddButton({ Name = "36. Nearest Prompt", Callback = function() local r = U.HRP(); if not r then return end; for _, p in ipairs(U.Near(120)) do if p:FindFirstChildOfClass("ProximityPrompt") then r.CFrame = p.CFrame + Vector3.new(0,4,0); break end end end })
    Tp:AddButton({ Name = "37. Nearest NPC", Callback = function() local r = U.HRP(); if not r then return end; for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and m ~= U.Char() then local h = m:FindFirstChildOfClass("Humanoid"); local root = m:FindFirstChild("HumanoidRootPart"); if h and root then r.CFrame = root.CFrame + Vector3.new(0,4,0); break end end end end })
    Tp:AddButton({ Name = "38. Mouse Hit", Callback = function() local r, m = U.HRP(), LP:GetMouse(); if r and m.Hit then r.CFrame = CFrame.new(m.Hit + Vector3.new(0,4,0)) end end })
    Tp:AddButton({ Name = "39. Save Waypoint", Callback = function() local r = U.HRP(); if r then State.wp = r.CFrame; U.N("Waypoint salvo") end end })
    Tp:AddButton({ Name = "40. Return Waypoint", Callback = function() local r = U.HRP(); if r and State.wp then r.CFrame = State.wp; U.N("Voltou") end end })

    local Trl = Win:MakeTab({ "CDT Troll", "rbxassetid://17718995610" })
    Trl:AddSection({ "41-50 | Troll" })
    Trl:AddButton({ Name = "41. Fling Bus", Callback = function() local p = U.Sel(); if p and p.Character then U.Fling(p.Character) end end })
    Trl:AddButton({ Name = "42. Fling Velocity", Callback = function() local p = U.Sel(); local r = p and U.HRP(p); if r then r.AssemblyLinearVelocity = Vector3.new(1e4,1e4,1e4) end end })
    Trl:AddButton({ Name = "43. Fling Angular", Callback = function() local p = U.Sel(); local r = p and U.HRP(p); if r then r.AssemblyAngularVelocity = Vector3.new(1e4,1e4,1e4) end end })
    Trl:AddButton({ Name = "44. Kill Fall", Callback = function() local p = U.Sel(); local r = p and U.HRP(p); if r then r.CFrame += Vector3.new(0,500,0) end end })
    Trl:AddButton({ Name = "45. Freeze Target", Callback = function() local p = U.Sel(); local r = p and U.HRP(p); if r then r.Anchored = true end end })
    Trl:AddToggle({ Name = "46. Freeze Local", Callback = function(s) local r = U.HRP(); if r then r.Anchored = s end end })
    Trl:AddButton({ Name = "47. Ragdoll Local", Callback = function() local c = U.Char(); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("Motor6D") then d:Destroy() end end end end })
    Trl:AddButton({ Name = "48. Reset Joints", Callback = function() local h = U.Hum(); if h then h.Health = 0 end end })
    Trl:AddToggle({ Name = "49. Auto Fling", Callback = function(s) U.TLoop("aFling", s, function() local p = U.Sel(); if p and p.Character then U.Fling(p.Character) end end, 0.6) end })
    Trl:AddToggle({ Name = "50. Auto Freeze", Callback = function(s) U.TLoop("aFrz", s, function() local p = U.Sel(); local r = p and U.HRP(p); if r then r.Anchored = true end end, 0.4) end })

    local Vis = Win:MakeTab({ "CDT Visual", "rbxassetid://17718995610" })
    Vis:AddSection({ "51-60 | Visual" })
    Vis:AddButton({ Name = "51. Fullbright", Callback = function() U.Lighting.Brightness = 2; U.Lighting.Ambient = Color3.fromRGB(180,180,180); U.Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180); U.N("Fullbright") end })
    Vis:AddToggle({ Name = "52. Night Vision", Callback = function(s) U.Lighting.Brightness = s and 3 or 1; U.Lighting.Ambient = s and Color3.new(1,1,1) or Color3.fromRGB(70,70,70) end })
    Vis:AddButton({ Name = "53. No Fog", Callback = function() U.Lighting.FogEnd = 1e9; U.Lighting.FogStart = 1e9 end })
    Vis:AddButton({ Name = "54. FOV 120", Callback = function() workspace.CurrentCamera.FieldOfView = 120 end })
    Vis:AddButton({ Name = "55. FOV 70", Callback = function() workspace.CurrentCamera.FieldOfView = 70 end })
    Vis:AddToggle({ Name = "56. First Person", Callback = function(s) LP.CameraMode = s and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic end })
    Vis:AddToggle({ Name = "57. Spectate Target", Callback = function(s) local cam = workspace.CurrentCamera; if s then local p = U.Sel(); local h = p and U.Hum(p); if h then cam.CameraSubject = h end else local h = U.Hum(); if h then cam.CameraSubject = h end end end })
    Vis:AddToggle({ Name = "58. ESP Players", Callback = function(s)
        if s then
            U.Loop("esp", function()
                for _, p in ipairs(LP.Parent:GetPlayers()) do
                    local c = p.Character
                    if c and p ~= LP and not State.hl[p] then
                        local h = Instance.new("Highlight"); h.FillColor = Color3.fromRGB(255,0,0); h.OutlineColor = Color3.new(1,1,1); h.Parent = c; State.hl[p] = h
                    end
                end
            end, 1)
        else
            State.loops.esp = nil
            for _, h in pairs(State.hl) do pcall(function() h:Destroy() end) end
            State.hl = {}
        end
    end })
    Vis:AddToggle({ Name = "59. X-Ray Nearby", Callback = function(s) for _, p in ipairs(U.Near(60)) do if p:IsA("BasePart") then p.LocalTransparencyModifier = s and 0.7 or 0 end end end })
    Vis:AddButton({ Name = "60. Hide Accessories", Callback = function() local c = U.Char(); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("Accessory") then d:Destroy() end end end end })

    local Plr = Win:MakeTab({ "CDT Players", "rbxassetid://17718995610" })
    Plr:AddSection({ "61-70 | Jogadores" })
    Plr:AddButton({ Name = "61. Copy Name", Callback = function() local p = U.Sel(); if p and setclipboard then setclipboard(p.Name); U.N("Copiado") end end })
    Plr:AddButton({ Name = "62. Copy UserId", Callback = function() local p = U.Sel(); if p and setclipboard then setclipboard(tostring(p.UserId)); U.N("UserId copiado") end end })
    Plr:AddButton({ Name = "63. Follow Target", Callback = function() local p = U.Sel(); local r, t = U.HRP(), U.HRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end })
    Plr:AddToggle({ Name = "64. Auto Follow", Callback = function(s) U.TLoop("aFol", s, function() local p = U.Sel(); local r, t = U.HRP(), U.HRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end, 0.2) end })
    Plr:AddToggle({ Name = "65. Orbit Target", Callback = function(s) local ang = 0; U.TLoop("orbit", s, function() local p = U.Sel(); local r, t = U.HRP(), U.HRP(p); if r and t then ang += 0.2; r.CFrame = t.CFrame + Vector3.new(math.cos(ang)*8, 0, math.sin(ang)*8) end end, 0.05) end })
    Plr:AddButton({ Name = "66. Nearest Player", Callback = function() local r = U.HRP(); if not r then return end; local best, dist = nil, math.huge; for _, p in ipairs(LP.Parent:GetPlayers()) do local pr = p ~= LP and U.HRP(p); if pr then local d = (pr.Position - r.Position).Magnitude; if d < dist then dist = d; best = p end end end; if best then State.selected = best.Name; U.N("Alvo: " .. best.Name) end end })
    Plr:AddButton({ Name = "67. Random Player", Callback = function() local l = U.Names(); if #l > 0 then State.selected = l[math.random(1,#l)]; U.N("Alvo: " .. State.selected) end end })
    Plr:AddButton({ Name = "68. TP All to Me", Callback = function() local r = U.HRP(); if not r then return end; for _, p in ipairs(LP.Parent:GetPlayers()) do local pr = p ~= LP and U.HRP(p); if pr then pcall(function() pr.CFrame = r.CFrame + Vector3.new(0,0,3) end) end end end })
    Plr:AddButton({ Name = "69. Inspect HP", Callback = function() local p = U.Sel(); local h = p and U.Hum(p); if h then U.N("HP: " .. math.floor(h.Health) .. "/" .. math.floor(h.MaxHealth)) end end })
    Plr:AddButton({ Name = "70. Copy Appearance", Callback = function() local p = U.Sel(); local mh = U.Hum(); local ph = p and U.Hum(p); if mh and ph then pcall(function() mh:ApplyDescription(ph:GetAppliedDescription()); U.N("Aparencia copiada") end) end end })

    local Chat = Win:MakeTab({ "CDT Chat/Server", "rbxassetid://17718995610" })
    Chat:AddSection({ "71-80 | Chat & Server" })
    Chat:AddButton({ Name = "71. Copy JobId", Callback = function() if setclipboard then setclipboard(game.JobId); U.N("JobId copiado") end end })
    Chat:AddButton({ Name = "72. Copy PlaceId", Callback = function() if setclipboard then setclipboard(tostring(game.PlaceId)); U.N("PlaceId copiado") end end })
    Chat:AddButton({ Name = "73. Copy Server Link", Callback = function() if setclipboard then setclipboard("https://www.roblox.com/games/" .. game.PlaceId .. "/?gameInstanceId=" .. game.JobId); U.N("Link copiado") end end })
    Chat:AddTextBox({ Name = "Chat Message", PlaceholderText = "Digite mensagem...", Callback = function(v) State.msg = v end })
    local function sendM(m) pcall(function() if U.TCS.ChatVersion == Enum.ChatVersion.TextChatService then U.TCS.ChatInputBarConfiguration.TargetTextChannel:SendAsync(m) else game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(m, "All") end end) end
    Chat:AddButton({ Name = "74. Send Chat", Callback = function() if State.msg and State.msg ~= "" then sendM(State.msg) end end })
    Chat:AddToggle({ Name = "75. Spam Chat", Callback = function(s) U.TLoop("spamC", s, function() sendM(State.msg or "Hunter Hub!") end, 1) end })
    Chat:AddButton({ Name = "76. Clear Chat", Callback = function() pcall(function() for _, d in ipairs(PG:GetDescendants()) do if d:IsA("TextLabel") and d.Name == "TextLabel" then d.Text = "" end end end) end })
    Chat:AddButton({ Name = "77. Server Info", Callback = function() U.N("PlaceId: " .. game.PlaceId .. " | JobId: " .. game.JobId) end })
    Chat:AddButton({ Name = "78. Copy Player List", Callback = function() if setclipboard then setclipboard(table.concat(U.Names(), ", ")); U.N("Lista copiada") end end })
    Chat:AddButton({ Name = "79. My Coordinates", Callback = function() local r = U.HRP(); if r then U.N(string.format("X:%d Y:%d Z:%d", r.Position.X, r.Position.Y, r.Position.Z)) end end })
    Chat:AddButton({ Name = "80. FPS", Callback = function() U.N("FPS aprox: " .. math.floor(1 / U.RS.RenderStepped:Wait())) end })

    local Ut = Win:MakeTab({ "CDT Utility", "rbxassetid://17718995610" })
    Ut:AddSection({ "81-90 | Utilidades" })
    Ut:AddToggle({ Name = "81. Auto Respawn", Callback = function(s) U.TLoop("aResp", s, function() local h = U.Hum(); if h and h.Health <= 0 then task.wait(0.5) end end, 1) end })
    Ut:AddToggle({ Name = "82. Auto TP Target", Callback = function(s) U.TLoop("aTpSel", s, function() local p = U.Sel(); local r, t = U.HRP(), U.HRP(p); if r and t then r.CFrame = t.CFrame + Vector3.new(0,0,3) end end, 0.4) end })
    Ut:AddToggle({ Name = "83. Auto Jump", Callback = function(s) U.TLoop("aJump", s, function() local h = U.Hum(); if h then h.Jump = true end end, 0.3) end })
    Ut:AddToggle({ Name = "84. Keep Upright", Callback = function(s) U.TLoop("keepUp", s, function() U.OnVeh(function(m) local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"); if p and math.abs(p.CFrame.RightVector.Y) > 0.5 then p.CFrame = CFrame.new(p.Position + Vector3.new(0,1,0)) end end) end, 0.25) end })
    Ut:AddToggle({ Name = "85. Auto Interact", Callback = function(s) U.TLoop("aInt05", s, U.FirePP, 0.5) end })
    Ut:AddToggle({ Name = "86. Auto Click", Callback = function(s) U.TLoop("aClick2", s, function() if U.VU then U.VU:ClickButton1(Vector2.new(0,0)) end end, 0.2) end })
    Ut:AddToggle({ Name = "87. Keep Alive", Callback = function(s) State.loops.keepAlive = s end })
    Ut:AddToggle({ Name = "88. Auto Rejoin", Callback = function(s) State.loops.autoRejoin = s; if s then LP.OnTeleport:Connect(function() if State.loops.autoRejoin then task.wait(2); U.TPS:Teleport(game.PlaceId, LP) end end) end end })
    Ut:AddButton({ Name = "89. Trigger Prompts", Callback = U.FirePP })
    Ut:AddButton({ Name = "90. Cleanup Loops", Callback = function() for k in pairs(State.loops) do State.loops[k] = nil end; U.N("Loops limpos") end })

    local Ex = Win:MakeTab({ "CDT Extras", "rbxassetid://17718995610" })
    Ex:AddSection({ "91-100 | Extras" })
    Ex:AddToggle({ Name = "91. No Collision", Callback = function(s) local c = U.Char(); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then pcall(function() d.CanCollide = not s end) end end end end })
    Ex:AddButton({ Name = "92. Invisible Local", Callback = function() local c = U.Char(); if not c then return end; for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 1 end end end })
    Ex:AddButton({ Name = "93. Visible Local", Callback = function() local c = U.Char(); if not c then return end; for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 0 end end end })
    Ex:AddToggle({ Name = "94. Rainbow", Callback = function(s) U.TLoop("rain", s, function() local c = U.Char(); if not c then return end; for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Color = Color3.fromHSV((tick() % 5) / 5, 1, 1) end end end, 0.1) end })
    local function setScale(v) local h = U.Hum(); if not h then return end; pcall(function() h.BodyHeightScale.Value = v; h.BodyWidthScale.Value = v; h.BodyDepthScale.Value = v end) end
    Ex:AddButton({ Name = "95. Giant", Callback = function() setScale(2) end })
    Ex:AddButton({ Name = "96. Tiny", Callback = function() setScale(0.5) end })
    Ex:AddButton({ Name = "97. Normal Scale", Callback = function() setScale(1) end })
    Ex:AddButton({ Name = "98. Hide PlayerList", Callback = function() pcall(function() U.SG:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end) end })
    Ex:AddButton({ Name = "99. Show PlayerList", Callback = function() pcall(function() U.SG:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true) end) end })
    Ex:AddButton({ Name = "100. Destroy Effects", Callback = function()
        local c = U.Char(); if not c then return end
        for _, d in ipairs(c:GetDescendants()) do if d:IsA("Highlight") or d:IsA("BodyVelocity") or d:IsA("BodyGyro") then pcall(function() d:Destroy() end) end end
        U.N("Efeitos limpos")
    end })
end

return LoadFuncs
