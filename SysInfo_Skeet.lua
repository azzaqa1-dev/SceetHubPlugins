return function(api)
    local tab   = api.CreateTab("SysInfo")
    local panel = api.CreatePanel(tab, "WATERMARK", 250, 100)

    local parentGui = (gethui and gethui()) or api.Player:WaitForChild("PlayerGui")

    local watermarkGui = Instance.new("ScreenGui")
    watermarkGui.Name         = "SCEEThub_Plugin_Watermark_Skeet"
    watermarkGui.ResetOnSpawn = false
    watermarkGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    watermarkGui.Parent       = parentGui

    local mainFrame = Instance.new("Frame")
    mainFrame.Name           = "SkeetWatermark"
    mainFrame.Size           = UDim2.new(0, 0, 0, 24)      -- ширина авто
    mainFrame.Position       = UDim2.new(0, 14, 0, 42)
    mainFrame.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
    mainFrame.BorderSizePixel  = 0
    mainFrame.AutomaticSize  = Enum.AutomaticSize.X
    mainFrame.Visible        = false
    mainFrame.Parent         = watermarkGui

    local outerStroke = Instance.new("UIStroke")
    outerStroke.Color     = Color3.fromRGB(48, 48, 48)
    outerStroke.Thickness = 1
    outerStroke.Parent    = mainFrame

    local innerFrame = Instance.new("Frame")
    innerFrame.Size           = UDim2.new(1, -2, 1, -2)
    innerFrame.Position       = UDim2.new(0, 1, 0, 1)
    innerFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    innerFrame.BorderSizePixel  = 0
    innerFrame.Parent         = mainFrame
    -- УБРАНО: innerFrame.AutomaticSize = X — конфликтовало с Size.Scale = 1

    local rainbowBar = Instance.new("Frame")
    rainbowBar.Size = UDim2.new(1, 0, 0, 2)
    rainbowBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    rainbowBar.BorderSizePixel  = 0
    rainbowBar.Parent = innerFrame

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(55, 177, 218)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(201, 84, 185)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(204, 227, 53)),
    })
    gradient.Parent = rainbowBar

    local infoLabel = Instance.new("TextLabel")
    infoLabel.BackgroundTransparency = 1
    infoLabel.Position = UDim2.new(0, 0, 0, 2)
    infoLabel.Size     = UDim2.new(0, 0, 1, -2)
    infoLabel.AutomaticSize = Enum.AutomaticSize.X
    infoLabel.Font      = Enum.Font.Code
    infoLabel.RichText  = true
    infoLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    infoLabel.TextSize  = 12
    infoLabel.Text      = " gamesense "
    infoLabel.Parent    = innerFrame

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft  = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = infoLabel

    local isEnabled    = false
    local frames, fps  = 0, 0
    local lastTime     = tick()
    local lastPing     = 0

    api.CreateCheckbox(panel, "Show Plugin Watermark", false, function(v)
        isEnabled = v
        mainFrame.Visible = v
    end)

    local conn = api.RunService.RenderStepped:Connect(function()
        frames = frames + 1
        if tick() - lastTime >= 1 then
            fps      = frames
            frames   = 0
            lastTime = tick()

            pcall(function()
                lastPing = math.floor(
                    game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
                )
            end)
        end

        if isEnabled then
            local playerName = (api.Player and api.Player.Name) or "User"
            local timeStr    = os.date("%H:%M:%S")
            infoLabel.Text = string.format(
                " game<font color='#95B806'>sense</font> | %s | %d fps | %dms | %d plrs | %s",
                playerName, fps, lastPing, #api.Players:GetPlayers(), timeStr
            )
        end
    end)

    api.RegisterCleanup(function()
        if conn then conn:Disconnect() end
        if watermarkGui then watermarkGui:Destroy() end
    end)
end