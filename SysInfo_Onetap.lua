return function(api)
    local tab = api.CreateTab("SysInfo")
    local panel = api.CreatePanel(tab, "WATERMARK", 250, 100)

    local watermarkGui = Instance.new("ScreenGui")
    watermarkGui.Name = "SCEEThub_Plugin_Watermark_Onetap"
    watermarkGui.ResetOnSpawn = false
    watermarkGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    watermarkGui.Parent = (gethui and gethui()) or api.Player:WaitForChild("PlayerGui")

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "OnetapWatermark"
    mainFrame.Size = UDim2.new(0, 310, 0, 23)
    mainFrame.Position = UDim2.new(0, 14, 0, 42)
    mainFrame.BackgroundColor3 = Color3.fromRGB(32, 33, 38)
    mainFrame.BorderSizePixel = 0
    mainFrame.AutomaticSize = Enum.AutomaticSize.X
    mainFrame.Visible = false
    mainFrame.Parent = watermarkGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 3)
    corner.Parent = mainFrame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(52, 54, 62)
    stroke.Thickness = 1
    stroke.Parent = mainFrame

    local accentLine = Instance.new("Frame")
    accentLine.Size = UDim2.new(1, 0, 0, 2)
    accentLine.BackgroundColor3 = Color3.fromRGB(247, 158, 27)
    accentLine.BorderSizePixel = 0
    accentLine.Parent = mainFrame

    local infoLabel = Instance.new("TextLabel")
    infoLabel.BackgroundTransparency = 1
    infoLabel.Position = UDim2.new(0, 0, 0, 2)
    infoLabel.Size = UDim2.new(0, 0, 1, -2)
    infoLabel.AutomaticSize = Enum.AutomaticSize.X
    infoLabel.Font = Enum.Font.GothamSemibold
    infoLabel.RichText = true
    infoLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
    infoLabel.TextSize = 11
    infoLabel.Text = "onetap"
    infoLabel.Parent = mainFrame

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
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
                "<font color='#F79E1B'>onetap</font> | %s | fps: %d | ping: %dms | plrs: %d | %s",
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
