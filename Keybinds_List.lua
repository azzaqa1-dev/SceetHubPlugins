return function(api)
    local UserInputService = game:GetService("UserInputService")
    local RunService = api.RunService or game:GetService("RunService")

    local tab = api.CreateTab("Visuals")
    local panel = api.CreatePanel(tab, "KEYBINDS LIST", 280, 560)

    local bindGui = Instance.new("ScreenGui")
    bindGui.Name = "SCEEThub_Plugin_Keybinds"
    bindGui.ResetOnSpawn = false
    bindGui.Parent = (gethui and gethui()) or api.Player:WaitForChild("PlayerGui")

    -- Основной контейнер
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "KeybindsFrame"
    mainFrame.Size = UDim2.new(0, 190, 0, 26)
    mainFrame.Position = UDim2.new(0, 15, 0.4, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
    mainFrame.BackgroundTransparency = 0.2
    mainFrame.BorderSizePixel = 0
    mainFrame.Visible = false
    mainFrame.Active = true
    mainFrame.Parent = bindGui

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

    -- Заголовок
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -16, 0, 24)
    titleLabel.Position = UDim2.new(0, 8, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.Code
    titleLabel.TextSize = 13
    titleLabel.TextColor3 = Color3.fromRGB(0, 210, 255)
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Text = "⌨ keybinds"
    titleLabel.Parent = mainFrame

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, -12, 0, 1)
    divider.Position = UDim2.new(0, 6, 0, 24)
    divider.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
    divider.BorderSizePixel = 0
    divider.Parent = mainFrame

    -- Список активных биндов
    local listLabel = Instance.new("TextLabel")
    listLabel.Size = UDim2.new(1, -16, 1, -28)
    listLabel.Position = UDim2.new(0, 8, 0, 26)
    listLabel.BackgroundTransparency = 1
    listLabel.RichText = true
    listLabel.Font = Enum.Font.Code
    listLabel.TextSize = 12
    listLabel.TextColor3 = Color3.fromRGB(235, 240, 245)
    listLabel.TextXAlignment = Enum.TextXAlignment.Left
    listLabel.TextYAlignment = Enum.TextYAlignment.Top
    listLabel.Text = ""
    listLabel.Parent = mainFrame

    local cfg = {
        Enabled = false,
        AlwaysShow = true,
        Draggable = true,
        AnimatedRGB = false,
        ShowKeyName = true,
        Compact = false
    }

    -- Отслеживаемые бинды (можно расширить под любые клавиши)
    local trackedBinds = {
        { Name = "Third Person", Key = Enum.KeyCode.V, Mode = "toggle", Active = false },
        { Name = "Fake Duck",    Key = Enum.KeyCode.C, Mode = "hold",   Active = false },
        { Name = "Double Tap",   Key = Enum.KeyCode.T, Mode = "toggle", Active = false },
        { Name = "Speed Boost",  Key = Enum.KeyCode.LeftShift, Mode = "hold", Active = false },
        { Name = "Auto Peek",    Key = Enum.KeyCode.X, Mode = "toggle", Active = false },
    }

    -- Перетаскивание
    local dragging, dragInput, dragStart, startPos
    local inputBeganConn = mainFrame.InputBegan:Connect(function(input)
        if not cfg.Draggable then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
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
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)

    local uisChangedConn = UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging and cfg.Draggable then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    -- Обработка нажатий клавиш для биндов
    local keyBeganConn = UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        for _, b in ipairs(trackedBinds) do
            if input.KeyCode == b.Key then
                if b.Mode == "toggle" then
                    b.Active = not b.Active
                    api.Log(string.format("[Keybind] %s -> %s", b.Name, b.Active and "ON" or "OFF"))
                elseif b.Mode == "hold" then
                    b.Active = true
                end
            end
        end
    end)

    local keyEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        for _, b in ipairs(trackedBinds) do
            if input.KeyCode == b.Key and b.Mode == "hold" then
                b.Active = false
            end
        end
    end)

    -- Элементы управления в панели
    api.CreateCheckbox(panel, "Enable Keybinds HUD", false, function(v)
        cfg.Enabled = v
        mainFrame.Visible = v
    end)
    api.CreateCheckbox(panel, "Always Show Window", true, function(v) cfg.AlwaysShow = v end)
    api.CreateCheckbox(panel, "Show Key Name [Key]", true, function(v) cfg.ShowKeyName = v end)
    api.CreateCheckbox(panel, "Animated RGB Border", false, function(v) cfg.AnimatedRGB = v end)
    api.CreateCheckbox(panel, "Draggable (Mouse)", true, function(v) cfg.Draggable = v end)

    api.CreateButton(panel, "Reset All Binds", function()
        for _, b in ipairs(trackedBinds) do
            b.Active = false
        end
        api.Log("Keybinds -> All reset")
    end)

    local rot = 0
    local renderConn = RunService.RenderStepped:Connect(function(dt)
        if not cfg.Enabled then return end

        if cfg.AnimatedRGB then
            rot = (rot + dt * 120) % 360
            strokeGradient.Rotation = rot
        end

        local lines = {}
        for _, b in ipairs(trackedBinds) do
            if b.Active then
                local keyTag = cfg.ShowKeyName and string.format(" <font color='#7A8299'>[%s]</font>", b.Key.Name) or ""
                local stateTag = b.Mode == "toggle"
                    and "<font color='#55FF7F'>[toggled]</font>"
                    or "<font color='#FFD700'>[holding]</font>"
                table.insert(lines, string.format("%s%s  %s", b.Name, keyTag, stateTag))
            end
        end

        if #lines == 0 and not cfg.AlwaysShow then
            mainFrame.Visible = false
            return
        else
            mainFrame.Visible = true
        end

        listLabel.Text = #lines > 0
            and table.concat(lines, "\n")
            or "<font color='#6C7A89'>no active binds</font>"

        local lineCount = math.max(1, #lines)
        local targetHeight = 32 + (lineCount * 16)
        local targetWidth = math.max(195, listLabel.TextBounds.X + 20)
        mainFrame.Size = UDim2.new(0, targetWidth, 0, targetHeight)
    end)

    if api.RegisterCleanup then
        api.RegisterCleanup(function()
            renderConn:Disconnect()
            inputBeganConn:Disconnect()
            inputChangedConn:Disconnect()
            uisChangedConn:Disconnect()
            keyBeganConn:Disconnect()
            keyEndedConn:Disconnect()
            bindGui:Destroy()
        end)
    end
end
