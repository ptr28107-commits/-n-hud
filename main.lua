--[[
    ân hud
    by ân cồ
]]

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Theme = {
    Scheme = "Dark",
    TextColor = Color3.fromRGB(235, 235, 245),
    ElementColor = Color3.fromRGB(24, 22, 34),
    BackgroundColor = Color3.fromRGB(14, 12, 20),
    MainColor = Color3.fromRGB(120, 80, 255),
    OutlineColor = Color3.fromRGB(60, 50, 90),
    ButtonColor = Color3.fromRGB(38, 34, 52),
    ButtonTextColor = Color3.fromRGB(240, 240, 250),
    ToggleColor = Color3.fromRGB(120, 80, 255),
    AccentColor = Color3.fromRGB(0, 200, 255)
}

local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local Lighting        = game:GetService("Lighting")
local VirtualUser     = game:GetService("VirtualUser")
local HttpService     = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local UserInput       = game:GetService("UserInputService")

local player = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "ân hud",
    LoadingTitle = "ân hud",
    LoadingSubtitle = "by ân cồ",
    Theme = Theme,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "anHud",
        FileName = "anhud_config"
    },
    KeySystem = false
})

local function notify(title, content, dur)
    Rayfield:Notify({ Title = title, Content = content, Duration = dur or 4 })
end

local function getChar() return player.Character or player.CharacterAdded:Wait() end
local function getHRP()
    local c = getChar()
    return c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar()
    return c:FindFirstChildOfClass("Humanoid")
end

-- ===================== BLOCK FRUIT =====================
local blockFruit = false
local blockedPrompts = {}

local function isFruitName(n)
    n = n:lower()
    return n:find("fruit") or n:find("devil")
end

task.spawn(function()
    while task.wait(1) do
        if blockFruit then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("ProximityPrompt") and isFruitName(o.Parent.Name) and o.Enabled then
                    o.Enabled = false
                    blockedPrompts[o] = true
                end
            end
        end
    end
end)

local function restoreFruitPrompts()
    for p in pairs(blockedPrompts) do
        if p and p.Parent then pcall(function() p.Enabled = true end) end
    end
    blockedPrompts = {}
end

-- ===================== FRUIT ESP =====================
local fruitEsp = false
local fruitGuis = {}

local function isGroundFruit(o)
    return isFruitName(o.Name) and not o:IsA("Tool")
end

local function makeBillboard(obj, text, color, offset)
    local bb = Instance.new("BillboardGui")
    bb.Adornee = obj
    bb.Size = UDim2.new(0, 160, 0, 32)
    bb.StudsOffset = offset or Vector3.new(0, 3.5, 0)
    bb.AlwaysOnTop = true
    bb.Parent = obj
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0
    lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.Parent = bb
    return bb
end

task.spawn(function()
    while task.wait(1) do
        if not fruitEsp then
            for _, bb in pairs(fruitGuis) do
                if bb and bb.Parent then bb:Destroy() end
            end
            fruitGuis = {}
            continue
        end
        for _, o in ipairs(workspace:GetDescendants()) do
            if isGroundFruit(o) and not fruitGuis[o] then
                pcall(function()
                    fruitGuis[o] = makeBillboard(o, o.Name, Color3.fromRGB(255, 210, 60))
                end)
            end
        end
        for f, bb in pairs(fruitGuis) do
            if not f or not f.Parent then
                if bb and bb.Parent then bb:Destroy() end
                fruitGuis[f] = nil
            end
        end
    end
end)

-- ===================== CHEST ESP + AUTO COLLECT =====================
local chestEsp = false
local chestGuis = {}
local autoCollect = false

local function isChest(o)
    local n = o.Name:lower()
    return n:find("chest") and not o:IsA("Tool")
end

task.spawn(function()
    while task.wait(1) do
        if not chestEsp then
            for _, bb in pairs(chestGuis) do
                if bb and bb.Parent then bb:Destroy() end
            end
            chestGuis = {}
            continue
        end
        for _, o in ipairs(workspace:GetDescendants()) do
            if isChest(o) and not chestGuis[o] then
                pcall(function()
                    chestGuis[o] = makeBillboard(o, "CHEST", Color3.fromRGB(0, 220, 255))
                end)
            end
        end
        for c, bb in pairs(chestGuis) do
            if not c or not c.Parent then
                if bb and bb.Parent then bb:Destroy() end
                chestGuis[c] = nil
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if autoCollect then
            local hrp = getHRP()
            if hrp then
                for _, o in ipairs(workspace:GetDescendants()) do
                    if (o:IsA("MeshPart") or o:IsA("Part")) and o.Parent ~= player.Character then
                        local n = o.Name:lower()
                        if n:find("drop") or n:find("reward") or n:find("coin") then
                            pcall(function()
                                if (o.Position - hrp.Position).Magnitude < 200 then
                                    o.CFrame = hrp.CFrame
                                end
                            end)
                        end
                    end
                end
            end
        end
    end
end)

-- ===================== TELEPORT FRUIT =====================
local function teleportNearestFruit()
    local hrp = getHRP()
    if not hrp then return notify("Teleport", "Không có nhân vật.") end
    local best, bdist = nil, math.huge
    for _, o in ipairs(workspace:GetDescendants()) do
        if isGroundFruit(o) then
            local ok, pos = pcall(function() return o.Position end)
            if ok and pos then
                local d = (pos - hrp.Position).Magnitude
                if d < bdist then bdist, best = d, pos end
            end
        end
    end
    if best then
        hrp.CFrame = CFrame.new(best + Vector3.new(0, 4, 0))
        notify("Teleport", ("Đến fruit gần nhất (%.0f studs)."):format(bdist))
    else
        notify("Teleport", "Không thấy fruit quanh đây.")
    end
end

-- ===================== MOVEMENT =====================
local wsValue, jpValue = 16, 50

local function applyWalkSpeed(v)
    wsValue = v
    local h = getHum()
    if h then h.WalkSpeed = v end
end

local function applyJumpPower(v)
    jpValue = v
    local h = getHum()
    if h then
        h.UseJumpPower = true
        h.JumpPower = v
    end
end

player.CharacterAdded:Connect(function()
    task.wait(1)
    applyWalkSpeed(wsValue)
    applyJumpPower(jpValue)
end)

local flyOn = false
local flyConn
local flySpeed = 80

local function setFly(v)
    flyOn = v
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if not v then
        local hrp = getHRP()
        if hrp then
            hrp.Velocity = Vector3.zero
            local bv = hrp:FindFirstChild("ân_Fly")
            if bv then bv:Destroy() end
        end
        return
    end
    local hrp = getHRP()
    if not hrp then return end
    local bv = Instance.new("BodyVelocity")
    bv.Name = "ân_Fly"
    bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp

    local move = {F=false, B=false, L=false, R=false, U=false, D=false}
    local press = UserInput.InputBegan:Connect(function(i, g)
        if g then return end
        if i.KeyCode == Enum.KeyCode.W then move.F = true
        elseif i.KeyCode == Enum.KeyCode.S then move.B = true
        elseif i.KeyCode == Enum.KeyCode.A then move.L = true
        elseif i.KeyCode == Enum.KeyCode.D then move.R = true
        elseif i.KeyCode == Enum.KeyCode.Space then move.U = true
        elseif i.KeyCode == Enum.KeyCode.LeftControl then move.D = true
        end
    end)
    local release = UserInput.InputEnded:Connect(function(i)
        if i.KeyCode == Enum.KeyCode.W then move.F = false
        elseif i.KeyCode == Enum.KeyCode.S then move.B = false
        elseif i.KeyCode == Enum.KeyCode.A then move.L = false
        elseif i.KeyCode == Enum.KeyCode.D then move.R = false
        elseif i.KeyCode == Enum.KeyCode.Space then move.U = false
        elseif i.KeyCode == Enum.KeyCode.LeftControl then move.D = false
        end
    end)
    local cam = workspace.CurrentCamera
    flyConn = RunService.RenderStepped:Connect(function()
        local cf = cam.CFrame
        local dir = Vector3.zero
        if move.F then dir = dir + cf.LookVector end
        if move.B then dir = dir - cf.LookVector end
        if move.L then dir = dir - cf.RightVector end
        if move.R then dir = dir + cf.RightVector end
        if move.U then dir = dir + Vector3.new(0,1,0) end
        if move.D then dir = dir - Vector3.new(0,1,0) end
        bv.Velocity = dir * flySpeed
    end)
    _G.an_flyCleanup = function()
        press:Disconnect()
        release:Disconnect()
        if flyConn then flyConn:Disconnect() end
        if bv and bv.Parent then bv:Destroy() end
    end
end

local noclipOn = false
local noclipConn
local function setNoclip(v)
    noclipOn = v
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    if v then
        noclipConn = RunService.Stepped:Connect(function()
            local c = player.Character
            if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    end
end

local infJumpOn = false
UserInput.JumpRequest:Connect(function()
    if not infJumpOn then return end
    local h = getHum()
    if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

-- ===================== VIEW =====================
local fullbrightOn = false
local fbConn
local function setFullbright(v)
    fullbrightOn = v
    if fbConn then fbConn:Disconnect() fbConn = nil end
    if v then
        local c = Instance.new("ColorCorrectionEffect")
        c.Name = "ân_FB"
        c.Brightness = 0.35
        c.Contrast = 0.15
        c.Parent = Lighting
        fbConn = RunService.RenderStepped:Connect(function()
            Lighting.Ambient = Color3.new(1,1,1)
            Lighting.OutdoorAmbient = Color3.new(1,1,1)
        end)
    else
        local c = Lighting:FindFirstChild("ân_FB")
        if c then c:Destroy() end
    end
end

local perfOn = false
local savedLighting = {}
local function setPerformance(v)
    if v and not perfOn then
        savedLighting = {
            Brightness = Lighting.Brightness,
            GlobalShadows = Lighting.GlobalShadows,
            FogEnd = Lighting.FogEnd
        }
        Lighting.Brightness = 0
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1e6
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("ParticleEmitter") or o:IsA("Smoke") or o:IsA("Fire")
            or o:IsA("Sparkles") or o:IsA("Trail") then
                pcall(function() o.Enabled = false end)
            end
        end
        perfOn = true
    elseif not v and perfOn then
        for k, val in pairs(savedLighting) do
            pcall(function() Lighting[k] = val end)
        end
        perfOn = false
    end
end

local fpsConn, fpsSg
local function setFpsCounter(v)
    if fpsConn then fpsConn:Disconnect() fpsConn = nil end
    if fpsSg then fpsSg:Destroy() fpsSg = nil end
    if not v then return end
    local sg = Instance.new("ScreenGui")
    sg.Name = "ân_FPS"
    sg.Parent = player:WaitForChild("PlayerGui")
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 130, 0, 32)
    lbl.Position = UDim2.new(0, 12, 0, 12)
    lbl.BackgroundColor3 = Color3.fromRGB(14, 12, 20)
    lbl.BackgroundTransparency = 0.35
    lbl.BorderSizePixel = 0
    lbl.TextColor3 = Color3.fromRGB(0, 220, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 16
    lbl.Text = "FPS: --"
    lbl.Parent = sg
    fpsSg = sg
    local frames, acc = 0, 0
    fpsConn = RunService.RenderStepped:Connect(function(dt)
        frames = frames + 1
        acc = acc + dt
        if acc >= 0.5 then
            lbl.Text = "FPS: " .. math.floor(frames / acc)
            frames, acc = 0, 0
        end
    end)
end

local freecamOn = false
local freecamConn
local cam = workspace.CurrentCamera

local function setFreecam(v)
    freecamOn = v
    if freecamConn then freecamConn:Disconnect() freecamConn = nil end
    if not v then
        local h = getHum()
        if h then cam.CameraSubject = h end
        return
    end
    local speed = 2
    local move = {F=false, B=false, L=false, R=false, U=false, D=false}
    local pi = UserInput.InputBegan:Connect(function(i, g)
        if g then return end
        if i.KeyCode == Enum.KeyCode.W then move.F = true
        elseif i.KeyCode == Enum.KeyCode.S then move.B = true
        elseif i.KeyCode == Enum.KeyCode.A then move.L = true
        elseif i.KeyCode == Enum.KeyCode.D then move.R = true
        elseif i.KeyCode == Enum.KeyCode.E then move.U = true
        elseif i.KeyCode == Enum.KeyCode.Q then move.D = true
        end
    end)
    local pe = UserInput.InputEnded:Connect(function(i)
        if i.KeyCode == Enum.KeyCode.W then move.F = false
        elseif i.KeyCode == Enum.KeyCode.S then move.B = false
        elseif i.KeyCode == Enum.KeyCode.A then move.L = false
        elseif i.KeyCode == Enum.KeyCode.D then move.R = false
        elseif i.KeyCode == Enum.KeyCode.E then move.U = false
        elseif i.KeyCode == Enum.KeyCode.Q then move.D = false
        end
    end)
    local h = getHum()
    if h then cam.CameraSubject = nil end
    freecamConn = RunService.RenderStepped:Connect(function(dt)
        local cf = cam.CFrame
        local dir = Vector3.zero
        if move.F then dir = dir + cf.LookVector end
        if move.B then dir = dir - cf.LookVector end
        if move.L then dir = dir - cf.RightVector end
        if move.R then dir = dir + cf.RightVector end
        if move.U then dir = dir + cf.UpVector end
        if move.D then dir = dir - cf.UpVector end
        cam.CFrame = cf + dir * (speed * 60 * dt)
    end)
    _G.an_freecamCleanup = function()
        pi:Disconnect()
        pe:Disconnect()
        if freecamConn then freecamConn:Disconnect() end
    end
end

-- ===================== UTIL =====================
local antiAfkConn
local function setAntiAfk(v)
    if antiAfkConn then antiAfkConn:Disconnect() antiAfkConn = nil end
    if v then
        antiAfkConn = player.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end

local autoClickOn = false
local autoClickConn
local autoClickDelay = 0.1
local function setAutoClick(v)
    autoClickOn = v
    if autoClickConn then autoClickConn:Disconnect() autoClickConn = nil end
    if v then
        autoClickConn = task.spawn(function()
            while autoClickOn do
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(0, 0))
                end)
                task.wait(autoClickDelay)
            end
        end)
    end
end

local function serverHop()
    local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if not ok then return notify("Server Hop", "Không lấy được server list.") end
    local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok2 or not data.data then return notify("Server Hop", "Dữ liệu lỗi.") end
    local ids = {}
    for _, s in ipairs(data.data) do
        if s.playing < s.maxPlayers and s.id ~= game.JobId then
            table.insert(ids, s.id)
        end
    end
    if #ids == 0 then return notify("Server Hop", "Hết server trống.") end
    TeleportService:TeleportToPlaceInstance(game.PlaceId, ids[math.random(1, #ids)], player)
end

local function rejoin() TeleportService:Teleport(game.PlaceId, player) end
local function resetChar()
    local h = getHum()
    if h then h.Health = 0 end
end

-- ===================== WAYPOINTS =====================
local waypoints = {}
local function saveWp(name)
    local hrp = getHRP()
    if hrp and name and name ~= "" then
        waypoints[name] = hrp.CFrame
        notify("Waypoint", "Đã lưu: " .. name)
    end
end
local function gotoWp(name)
    local cf = waypoints[name]
    local hrp = getHRP()
    if cf and hrp then
        hrp.CFrame = cf
        notify("Waypoint", "Đến: " .. name)
    end
end

-- ===================== UI =====================
local FruitTab = Window:CreateTab("Fruit", nil)
FruitTab:CreateToggle({
    Name = "Block Fruit",
    CurrentValue = false, Flag = "BlockFruit",
    Callback = function(v)
        blockFruit = v
        if not v then restoreFruitPrompts() end
    end
})
FruitTab:CreateToggle({
    Name = "ESP Fruit",
    CurrentValue = false, Flag = "FruitESP",
    Callback = function(v) fruitEsp = v end
})
FruitTab:CreateButton({ Name = "Teleport tới fruit gần nhất", Callback = teleportNearestFruit })

local FarmTab = Window:CreateTab("Farm", nil)
FarmTab:CreateToggle({
    Name = "ESP Chest",
    CurrentValue = false, Flag = "ChestESP",
    Callback = function(v) chestEsp = v end
})
FarmTab:CreateToggle({
    Name = "Auto-collect item rơi",
    CurrentValue = false, Flag = "AutoCollect",
    Callback = function(v) autoCollect = v end
})
FarmTab:CreateToggle({
    Name = "Auto-click tool",
    CurrentValue = false, Flag = "AutoClick",
    Callback = setAutoClick
})
FarmTab:CreateSlider({
    Name = "Auto-click delay",
    Range = {0.05, 1.0}, Increment = 0.05, Suffix = "s",
    CurrentValue = 0.1, Flag = "AutoClickDelay",
    Callback = function(v) autoClickDelay = v end
})

local PlayerTab = Window:CreateTab("Nhân vật", nil)
PlayerTab:CreateSlider({
    Name = "WalkSpeed", Range = {16, 250}, Increment = 1, Suffix = "studs/s",
    CurrentValue = 16, Flag = "WS", Callback = applyWalkSpeed
})
PlayerTab:CreateSlider({
    Name = "JumpPower", Range = {50, 400}, Increment = 1, Suffix = "studs",
    CurrentValue = 50, Flag = "JP", Callback = applyJumpPower
})
PlayerTab:CreateToggle({
    Name = "Fly (WASD + Space/Ctrl)",
    CurrentValue = false, Flag = "Fly",
    Callback = setFly
})
PlayerTab:CreateSlider({
    Name = "Fly speed", Range = {20, 300}, Increment = 5, Suffix = "studs/s",
    CurrentValue = 80, Flag = "FlySpeed",
    Callback = function(v) flySpeed = v end
})
PlayerTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false, Flag = "Noclip",
    Callback = setNoclip
})
PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false, Flag = "InfJump",
    Callback = function(v) infJumpOn = v end
})
PlayerTab:CreateButton({ Name = "Reset nhân vật", Callback = resetChar })

local ViewTab = Window:CreateTab("Hiển thị", nil)
ViewTab:CreateToggle({
    Name = "Fullbright", CurrentValue = false, Flag = "FB",
    Callback = setFullbright
})
ViewTab:CreateToggle({
    Name = "Performance mode", CurrentValue = false, Flag = "Perf",
    Callback = setPerformance
})
ViewTab:CreateToggle({
    Name = "FPS counter", CurrentValue = false, Flag = "FPS",
    Callback = setFpsCounter
})
ViewTab:CreateToggle({
    Name = "Freecam (WASD + QE)", CurrentValue = false, Flag = "Freecam",
    Callback = setFreecam
})

local UtilTab = Window:CreateTab("Tiện ích", nil)
UtilTab:CreateToggle({
    Name = "Anti-AFK", CurrentValue = false, Flag = "AntiAfk",
    Callback = setAntiAfk
})
UtilTab:CreateButton({ Name = "Server hop", Callback = serverHop })
UtilTab:CreateButton({ Name = "Rejoin", Callback = rejoin })

local WpTab = Window:CreateTab("Waypoint", nil)
local wpInput = WpTab:CreateInput({
    Name = "Tên waypoint",
    PlaceholderText = "vd: spawn, shop, boss...",
    RemoveTextAfterFocusLost = false,
    Flag = "WpName",
    Callback = function() end
})
WpTab:CreateButton({
    Name = "Lưu waypoint",
    Callback = function() saveWp(wpInput.Value) end
})
WpTab:CreateButton({
    Name = "Đi tới waypoint",
    Callback = function() gotoWp(wpInput.Value) end
})

Rayfield:LoadConfiguration()
notify("ân hud", "Đã load — by ân cồ")
