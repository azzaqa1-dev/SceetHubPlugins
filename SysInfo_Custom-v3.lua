return function(api)
    local pluginName = "SysInfo_Custom"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("SysInfo")
    local panel = api.CreatePanel(tab, "CUSTOM WATERMARK", 280, 620)

    local watermarkGui = Instance.new("ScreenGui")
    watermarkGui.Name = "SCEEThub_Plugin_Watermark_Custom"
    watermarkGui.ResetOnSpawn = false
    watermarkGui.Parent = (gethui and gethui()) or api.Player:WaitForChild("PlayerGui")

    -- Основной контейнер
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 200, 0, 28)
    mainFrame.Position = UDim2.new(0, 15, 0, 45)
    mainFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
    mainFrame.BackgroundTransparency = 0.2
    mainFrame.BorderSizePixel = 0
    mainFrame.Visible = false
    mainFrame.Active = true
    mainFrame.Parent = watermarkGui

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 6)
    uiCorner.Parent = mainFrame

    local uiStroke = Instance.new("UIStroke")
    uiStroke.Thickness = 1.5
    uiStroke.Color = Color3.fromRGB(255, 255, 255)
    uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    uiStroke.Parent = mainFrame

    local strokeGradient = Instance.new("UIGradient")
    strokeGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 210, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(170, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 170))
    })
    strokeGradient.Parent = uiStroke

    local topAccent = Instance.new("Frame")
    topAccent.Name = "TopAccent"
    topAccent.Size = UDim2.new(1, 0, 0, 2)
    topAccent.Position = UDim2.new(0, 0, 0, 0)
    topAccent.BackgroundColor3 = Color3.fromRGB(0, 210, 255)
    topAccent.BorderSizePixel = 0
    topAccent.Visible = false
    topAccent.Parent = mainFrame

    local topCorner = Instance.new("UICorner")
    topCorner.CornerRadius = UDim.new(0, 6)
    topCorner.Parent = topAccent

    local statusDot = Instance.new("Frame")
    statusDot.Name = "StatusDot"
    statusDot.Size = UDim2.new(0, 6, 0, 6)
    statusDot.Position = UDim2.new(0, 10, 0.5, -3)
    statusDot.BackgroundColor3 = Color3.fromRGB(0, 255, 140)
    statusDot.BorderSizePixel = 0
    statusDot.Visible = false
    statusDot.Parent = mainFrame

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = statusDot

    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "ContentLabel"
    textLabel.Size = UDim2.new(1, -20, 1, 0)
    textLabel.Position = UDim2.new(0, 10, 0, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.RichText = true
    textLabel.Font = Enum.Font.Code
    textLabel.TextSize = 13
    textLabel.TextColor3 = Color3.fromRGB(235, 240, 245)
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.Text = ""
    textLabel.Parent = mainFrame

    -- Состояние (с сохранением)
    local cfg = {
        Enabled = saved.Enabled or false,
        ShowCustomText = saved.ShowCustomText or false,
        CustomText = saved.CustomText or "MY CUSTOM HUB",
        ShowUsername = saved.ShowUsername or false,
        ShowFPS = saved.ShowFPS or false,
        ShowPing = saved.ShowPing or false,
        ShowPlayers = saved.ShowPlayers or false,
        ShowTime = saved.ShowTime or false,
        ShowServerRegion = saved.ShowServerRegion or false,
        ShowMemory = saved.ShowMemory or false,
        ShowSpeed = saved.ShowSpeed or false,
        ShowCoords = saved.ShowCoords or false,
        ShowStatusDot = saved.ShowStatusDot or false,
        ShowTopBar = saved.ShowTopBar or false,
        AnimatedRGB = saved.AnimatedRGB or false,
        Draggable = saved.Draggable or false,
        CenterTop = saved.CenterTop or false,
        BoldText = saved.BoldText or false,
        UseArrows = saved.UseArrows or false,
        CompactMode = saved.CompactMode or false,
        RainbowText = saved.RainbowText or false,
        GlassTransparency = saved.GlassTransparency or 20
    }
    
    mainFrame.Visible = cfg.Enabled
    statusDot.Visible = cfg.ShowStatusDot
    topAccent.Visible = cfg.ShowTopBar
    textLabel.Font = cfg.BoldText and Enum.Font.GothamBold or Enum.Font.Code
    
    if cfg.CenterTop then
        mainFrame.AnchorPoint = Vector2.new(0.5, 0)
        mainFrame.Position = UDim2.new(0.5, 0, 0, 12)
    else
        mainFrame.AnchorPoint = Vector2.new(0, 0)
        mainFrame.Position = UDim2.new(0, 15, 0, 45)
    end

    local UserInputService = game:GetService("UserInputService")
    local dragging, dragInput, dragStart, startPos

    local inputBeganConn = mainFrame.InputBegan:Connect(function(input)
        if not cfg.Draggable then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)

    local inputChangedConn = mainFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    local uisChangedConn = UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging and cfg.Draggable then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Обновление настроек
    api.CreateCheckbox(panel, "Enable Watermark", cfg.Enabled, function(v) cfg.Enabled = v; mainFrame.Visible = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show Custom Text", cfg.ShowCustomText, function(v) cfg.ShowCustomText = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show Username", cfg.ShowUsername, function(v) cfg.ShowUsername = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show FPS", cfg.ShowFPS, function(v) cfg.ShowFPS = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show Ping (ms)", cfg.ShowPing, function(v) cfg.ShowPing = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show Players", cfg.ShowPlayers, function(v) cfg.ShowPlayers = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show Local Time", cfg.ShowTime, function(v) cfg.ShowTime = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show Memory (MB)", cfg.ShowMemory, function(v) cfg.ShowMemory = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show WalkSpeed", cfg.ShowSpeed, function(v) cfg.ShowSpeed = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show XYZ Coords", cfg.ShowCoords, function(v) cfg.ShowCoords = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show JobId Short", cfg.ShowServerRegion, function(v) cfg.ShowServerRegion = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show Status Dot", cfg.ShowStatusDot, function(v) cfg.ShowStatusDot = v; statusDot.Visible = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Show Top Accent Bar", cfg.ShowTopBar, function(v) cfg.ShowTopBar = v; topAccent.Visible = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Animated RGB Border", cfg.AnimatedRGB, function(v) cfg.AnimatedRGB = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Rainbow Text Mode", cfg.RainbowText, function(v) cfg.RainbowText = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Bold Text Style", cfg.BoldText, function(v) cfg.BoldText = v; textLabel.Font = v and Enum.Font.GothamBold or Enum.Font.Code; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Arrow Separators (>>)", cfg.UseArrows, function(v) cfg.UseArrows = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Compact Height", cfg.CompactMode, function(v) cfg.CompactMode = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Draggable (Mouse)", cfg.Draggable, function(v) cfg.Draggable = v; api.SaveData(pluginName, cfg) end)
    api.CreateCheckbox(panel, "Snap Top-Center", cfg.CenterTop, function(v) 
        cfg.CenterTop = v
        if v then
            mainFrame.AnchorPoint = Vector2.new(0.5, 0)
            mainFrame.Position = UDim2.new(0.5, 0, 0, 12)
        else
            mainFrame.AnchorPoint = Vector2.new(0, 0)
            mainFrame.Position = UDim2.new(0, 15, 0, 45)
        end
        api.SaveData(pluginName, cfg)
    end)
    api.CreateCheckbox(panel, "Transparent Glass (50%)", cfg.GlassTransparency == 50, function(v) 
        cfg.GlassTransparency = v and 50 or 20
        mainFrame.BackgroundTransparency = v and 0.5 or 0.15
        api.SaveData(pluginName, cfg) 
    end)

    local fps, frames, lastTime, rot, hue = 0, 0, tick(), 0, 0
    
    local connection = api.RunService.RenderStepped:Connect(function(dt)
        frames = frames + 1
        if tick() - lastTime >= 1 then
            fps = frames; frames = 0; lastTime = tick()
        end

        if not cfg.Enabled then return end
        if cfg.AnimatedRGB then rot = (rot + dt * 120) % 360; strokeGradient.Rotation = rot end
        if cfg.RainbowText then hue = (hue + dt * 0.25) % 1; textLabel.TextColor3 = Color3.fromHSV(hue, 0.75, 1)
        else textLabel.TextColor3 = Color3.fromRGB(235, 240, 245) end

        local parts = {}
        if cfg.ShowCustomText then table.insert(parts, string.format("<font color='#00D2FF'>%s</font>", cfg.CustomText)) end
        if cfg.ShowUsername then table.insert(parts, api.Player.Name) end
        if cfg.ShowFPS then
            local fpsColor = fps >= 55 and "#55FF7F" or (fps >= 30 and "#FFD700" or "#FF5555")
            table.insert(parts, string.format("FPS: <font color='%s'>%d</font>", fpsColor, fps))
        end
        if cfg.ShowPing then
            local pingVal = 0
            pcall(function() pingVal = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            local pingColor = pingVal <= 80 and "#55FF7F" or (pingVal <= 150 and "#FFD700" or "#FF5555")
            table.insert(parts, string.format("Ping: <font color='%s'>%dms</font>", pingColor, pingVal))
        end
        if cfg.ShowPlayers then table.insert(parts, string.format("Players: %d/%d", #api.Players:GetPlayers(), api.Players.MaxPlayers)) end
        if cfg.ShowTime then table.insert(parts, os.date("%H:%M:%S")) end
        if cfg.ShowMemory then table.insert(parts, string.format("RAM: %dMB", math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))) end
        if cfg.ShowSpeed then
            local spd = 0
            pcall(function() local hum = api.Player.Character and api.Player.Character:FindFirstChildOfClass("Humanoid"); if hum then spd = math.floor(hum.WalkSpeed) end end)
            table.insert(parts, string.format("SPD: %d", spd))
        end
        if cfg.ShowCoords then
            local posStr = "0, 0, 0"
            pcall(function() local hrp = api.Player.Character and api.Player.Character:FindFirstChild("HumanoidRootPart"); if hrp then local p = hrp.Position; posStr = string.format("%d, %d, %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z)) end end)
            table.insert(parts, string.format("XYZ: %s", posStr))
        end
        if cfg.ShowServerRegion then table.insert(parts, string.format("ID: %s", game.JobId ~= "" and string.sub(game.JobId, 1, 6) or "Studio")) end

        local sep = cfg.UseArrows and " <font color='#6C7A89'>>></font> " or " <font color='#505A6E'>|</font> "
        textLabel.Text = #parts > 0 and table.concat(parts, sep) or "<font color='#7A8299'>Empty Watermark</font>"

        local leftOffset = cfg.ShowStatusDot and 22 or 10
        textLabel.Position = UDim2.new(0, leftOffset, 0, 0)
        textLabel.Size = UDim2.new(1, -(leftOffset + 10), 1, 0)
        mainFrame.Size = UDim2.new(0, math.max(130, textLabel.TextBounds.X + leftOffset + 14), 0, cfg.CompactMode and 22 or 28)
    end)

    api.onLoad = function(data) cfg = data; mainFrame.Visible = cfg.Enabled; statusDot.Visible = cfg.ShowStatusDot; topAccent.Visible = cfg.ShowTopBar end
    api.RegisterCleanup(function()
        connection:Disconnect(); inputBeganConn:Disconnect(); inputChangedConn:Disconnect(); uisChangedConn:Disconnect()
        watermarkGui:Destroy()
    end)
end