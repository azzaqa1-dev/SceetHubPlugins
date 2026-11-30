return function(api)
    local tab = api.CreateTab("SysInfo")
    local panel = api.CreatePanel(tab, "WATERMARK", 250, 100)

    local watermarkGui = Instance.new("ScreenGui")
    watermarkGui.Name = "SCEEThub_Plugin_Watermark_Fatality"
    watermarkGui.ResetOnSpawn = false
    watermarkGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    watermarkGui.Parent = (gethui and gethui()) or api.Player:WaitForChild("PlayerGui")

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "FatalityWatermark"
    mainFrame.Size = UDim2.new(0, 310, 0, 25)
    mainFrame.Position = UDim2.new(0, 14, 0, 42)
    mainFrame.BackgroundColor3 = Color3.fromRGB(24, 15, 36)
    mainFrame.BorderSizePixel = 0
    mainFrame.AutomaticSize = Enum.AutomaticSize.X
    mainFrame.Visible = false
    mainFrame.Parent = watermarkGui

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(48, 30, 72)
    stroke.Thickness = 1
    stroke.Parent = mainFrame

    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 2)
    topBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    topBar.BorderSizePixel = 0
    topBar.Parent = mainFrame

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 5, 90)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 40, 220))
    })
    grad.Parent = topBar

    local infoLabel = Instance.new("TextLabel")
    infoLabel.BackgroundTransparency = 1
    infoLabel.Position = UDim2.new(0, 0, 0, 2)
    infoLabel.Size = UDim2.new(0, 0, 1, -2)
    infoLabel.AutomaticSize = Enum.AutomaticSize.X
    infoLabel.Font = Enum.Font.GothamBold
    infoLabel.RichText = true
    infoLabel.TextColor3 = Color3.fromRGB(240, 235, 245)
    infoLabel.TextSize = 11
    infoLabel.Text = "FATALITY"
    infoLabel.Parent = mainFrame

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 9)
    pad.PaddingRight = UDim.new(0, 9)
    pad.Parent = infoLabel

    local isEnabled = false
    local fps = 0
    local frames = 0
    local lastTime = tick()

    api.CreateCheckbox(panel, "Show Plugin Watermark", false, function(v)
        isEnabled = v
        mainFrame.Visible = v
    end)

    local connection = api.RunService.RenderStepped:Connect(function()
        frames = frames + 1
        if tick() - lastTime >= 1 then
            fps = frames
            frames = 0
            lastTime = tick()
        end

        if isEnabled then
            local ping = 0
            pcall(function()
                ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            local players = #api.Players:GetPlayers()
            local playerName = (api.Player and api.Player.Name) or "User"
            local timeStr = os.date("%H:%M:%S")
            infoLabel.Text = string.format(
                "<font color='#EB055A'>FATALITY</font>  |  %s  |  %d FPS  |  %d MS  |  %d PLRS  |  %s",
                playerName, fps, ping, players, timeStr
            )
        end
    end)

    api.RegisterCleanup(function()
        if connection then
            connection:Disconnect()
        end
        if watermarkGui then
            watermarkGui:Destroy()
        end
    end)
end
