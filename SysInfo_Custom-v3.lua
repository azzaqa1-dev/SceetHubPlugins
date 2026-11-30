return function(api)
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

    -- Верхняя полоска акцента (включается отдельно)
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

    -- Индикатор статуса (точка слева)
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

    -- Текстовый блок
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

    -- Состояние всех настроек (ВСЁ ВЫКЛЮЧЕНО ПО УМОЛЧАНИЮ)
    local cfg = {
        Enabled = false,
        ShowCustomText = false,
        CustomText = "MY CUSTOM HUB",
        ShowUsername = false,
        ShowFPS = false,
        ShowPing = false,
        ShowPlayers = false,
        ShowTime = false,
        ShowServerRegion = false,
        ShowMemory = false,
        ShowSpeed = false,
        ShowCoords = false,
        ShowStatusDot = false,
        ShowTopBar = false,
        AnimatedRGB = false,
        Draggable = false,
        CenterTop = false,
        BoldText = false,
        UseArrows = false,
        CompactMode = false,
        RainbowText = false,
        GlassTransparency = 20
    }

    -- Перетаскивание мышкой
    local UserInputService = game:GetService("UserInputService")
    local dragging, dragInput, dragStart, startPos

    local inputBeganConn = mainFrame.InputBegan:Connect(function(input)
        if not cfg.Draggable then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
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
            mainFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    -- 1. Главный переключатель
    api.CreateCheckbox(panel, "Enable Watermark", false, function(v)
        cfg.Enabled = v
        mainFrame.Visible = v
    end)

    -- 2. Поле ввода своего текста + переключатель
    api.CreateCheckbox(panel, "Show Custom Text", false, function(v)
        cfg.ShowCustomText = v
    end)

    if api.CreateTextbox then
        api.CreateTextbox(panel, "Custom Text", "MY CUSTOM HUB", function(txt)
            if txt and txt ~= "" then
                cfg.CustomText = txt
            end
        end)
    elseif api.CreateInput then
        api.CreateInput(panel, "Custom Text", "MY CUSTOM HUB", function(txt)
            if txt and txt ~= "" then
                cfg.CustomText = txt
            end
        end)
    else
        -- Резервное поле ввода прямо в панели, если в API хаба нет Textbox
        local inputBox = Instance.new("TextBox")
        inputBox.Size = UDim2.new(1, -16, 0, 24)
        inputBox.Position = UDim2.new(0, 8, 1, -32)
        inputBox.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
        inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        inputBox.PlaceholderText = "Впиши свой текст сюда..."
        inputBox.Text = cfg.CustomText
        inputBox.Font = Enum.Font.Code
        inputBox.TextSize = 12
        inputBox.ClearTextOnFocus = false
        inputBox.Parent = panel
        Instance.new("UIStroke", inputBox).Color = Color3.fromRGB(60, 65, 80)

        inputBox.FocusLost:Connect(function()
            if inputBox.Text ~= "" then
                cfg.CustomText = inputBox.Text
            end
        end)
    end

    -- Основные модули информации (1-10)
    api.CreateCheckbox(panel, "Show Username", false, function(v) cfg.ShowUsername = v end)
    api.CreateCheckbox(panel, "Show FPS", false, function(v) cfg.ShowFPS = v end)
    api.CreateCheckbox(panel, "Show Ping (ms)", false, function(v) cfg.ShowPing = v end)
    api.CreateCheckbox(panel, "Show Players", false, function(v) cfg.ShowPlayers = v end)
    api.CreateCheckbox(panel, "Show Local Time", false, function(v) cfg.ShowTime = v end)
    api.CreateCheckbox(panel, "Show Memory (MB)", false, function(v) cfg.ShowMemory = v end)
    api.CreateCheckbox(panel, "Show WalkSpeed", false, function(v) cfg.ShowSpeed = v end)
    api.CreateCheckbox(panel, "Show XYZ Coords", false, function(v) cfg.ShowCoords = v end)
    api.CreateCheckbox(panel, "Show JobId Short", false, function(v) cfg.ShowServerRegion = v end)

    -- Дополнительные 10 настроек оформления и поведения (11-20)
    api.CreateCheckbox(panel, "Show Status Dot", false, function(v)
        cfg.ShowStatusDot = v
        statusDot.Visible = v
    end)
    api.CreateCheckbox(panel, "Show Top Accent Bar", false, function(v)
        cfg.ShowTopBar = v
        topAccent.Visible = v
    end)
    api.CreateCheckbox(panel, "Animated RGB Border", false, function(v) cfg.AnimatedRGB = v end)
    api.CreateCheckbox(panel, "Rainbow Text Mode", false, function(v) cfg.RainbowText = v end)
    api.CreateCheckbox(panel, "Bold Text Style", false, function(v)
        cfg.BoldText = v
        textLabel.Font = v and Enum.Font.GothamBold or Enum.Font.Code
    end)
    api.CreateCheckbox(panel, "Arrow Separators (>>)", false, function(v) cfg.UseArrows = v end)
    api.CreateCheckbox(panel, "Compact Height", false, function(v) cfg.CompactMode = v end)
    api.CreateCheckbox(panel, "Draggable (Mouse)", false, function(v) cfg.Draggable = v end)
    api.CreateCheckbox(panel, "Snap Top-Center", false, function(v)
        cfg.CenterTop = v
        if v then
            mainFrame.AnchorPoint = Vector2.new(0.5, 0)
            mainFrame.Position = UDim2.new(0.5, 0, 0, 12)
        else
            mainFrame.AnchorPoint = Vector2.new(0, 0)
            mainFrame.Position = UDim2.new(0, 15, 0, 45)
        end
    end)
    api.CreateCheckbox(panel, "Transparent Glass (50%)", false, function(v)
        mainFrame.BackgroundTransparency = v and 0.5 or 0.15
    end)

    -- Цикл обновления
    local fps = 0
    local frames = 0
    local lastTime = tick()
    local rot = 0
    local hue = 0

    local connection = api.RunService.RenderStepped:Connect(function(dt)
        frames = frames + 1
        if tick() - lastTime >= 1 then
            fps = frames
            frames = 0
            lastTime = tick()
        end

        if not cfg.Enabled then return end

        if cfg.AnimatedRGB then
            rot = (rot + dt * 120) % 360
            strokeGradient.Rotation = rot
        end

        if cfg.RainbowText then
            hue = (hue + dt * 0.25) % 1
            textLabel.TextColor3 = Color3.fromHSV(hue, 0.75, 1)
        else
            textLabel.TextColor3 = Color3.fromRGB(235, 240, 245)
        end

        local parts = {}

        if cfg.ShowCustomText then
            table.insert(parts, string.format("<font color='#00D2FF'>%s</font>", cfg.CustomText))
        end

        if cfg.ShowUsername then
            table.insert(parts, api.Player.Name)
        end

        if cfg.ShowFPS then
            local fpsColor = fps >= 55 and "#55FF7F" or (fps >= 30 and "#FFD700" or "#FF5555")
            table.insert(parts, string.format("FPS: <font color='%s'>%d</font>", fpsColor, fps))
        end

        if cfg.ShowPing then
            local pingVal = 0
            pcall(function()
                pingVal = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            local pingColor = pingVal <= 80 and "#55FF7F" or (pingVal <= 150 and "#FFD700" or "#FF5555")
            table.insert(parts, string.format("Ping: <font color='%s'>%dms</font>", pingColor, pingVal))
        end

        if cfg.ShowPlayers then
            local currentPlayers = #api.Players:GetPlayers()
            local maxPlayers = api.Players.MaxPlayers
            table.insert(parts, string.format("Players: %d/%d", currentPlayers, maxPlayers))
        end

        if cfg.ShowTime then
            table.insert(parts, os.date("%H:%M:%S"))
        end

        if cfg.ShowMemory then
            local mem = math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb())
            table.insert(parts, string.format("RAM: %dMB", mem))
        end

        if cfg.ShowSpeed then
            local spd = 0
            pcall(function()
                local hum = api.Player.Character and api.Player.Character:FindFirstChildOfClass("Humanoid")
                if hum then spd = math.floor(hum.WalkSpeed) end
            end)
            table.insert(parts, string.format("SPD: %d", spd))
        end

        if cfg.ShowCoords then
            local posStr = "0, 0, 0"
            pcall(function()
                local hrp = api.Player.Character and api.Player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local p = hrp.Position
                    posStr = string.format("%d, %d, %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
                end
            end)
            table.insert(parts, string.format("XYZ: %s", posStr))
        end

        if cfg.ShowServerRegion then
            local jid = game.JobId ~= "" and string.sub(game.JobId, 1, 6) or "Studio"
            table.insert(parts, string.format("ID: %s", jid))
        end

        local sep = cfg.UseArrows and " <font color='#6C7A89'>>></font> " or " <font color='#505A6E'>|</font> "
        local finalStr = #parts > 0 and table.concat(parts, sep) or "<font color='#7A8299'>Empty Watermark</font>"
        textLabel.Text = finalStr

        -- Автоподстройка ширины и высоты плашки под выбранные модули
        local leftOffset = cfg.ShowStatusDot and 22 or 10
        textLabel.Position = UDim2.new(0, leftOffset, 0, 0)
        textLabel.Size = UDim2.new(1, -(leftOffset + 10), 1, 0)

        local textBoundsX = textLabel.TextBounds.X
        local targetWidth = math.max(130, textBoundsX + leftOffset + 14)
        local targetHeight = cfg.CompactMode and 22 or 28
        mainFrame.Size = UDim2.new(0, targetWidth, 0, targetHeight)
    end)

    api.RegisterCleanup(function()
        connection:Disconnect()
        inputBeganConn:Disconnect()
        inputChangedConn:Disconnect()
        uisChangedConn:Disconnect()
        watermarkGui:Destroy()
    end)
end
