return function(api)
    local tab = api.CreateTab("SysInfo")
    local panel = api.CreatePanel(tab, "WATERMARK", 250, 100)

    local watermarkGui = Instance.new("ScreenGui")
    watermarkGui.Name = "SCEEThub_Plugin_Watermark_NL"
    watermarkGui.ResetOnSpawn = false
    watermarkGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    watermarkGui.Parent = (gethui and gethui()) or api.Player:WaitForChild("PlayerGui")

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "NeverloseWatermark"
    mainFrame.Size = UDim2.new(0, 310, 0, 28)
    mainFrame.Position = UDim2.new(0, 14, 0, 42)
    mainFrame.BackgroundColor3 = Color3.fromRGB(13, 18, 28)
    mainFrame.BackgroundTransparency = 0.08
    mainFrame.BorderSizePixel = 0
    mainFrame.AutomaticSize = Enum.AutomaticSize.X
    mainFrame.Visible = false
    mainFrame.Parent = watermarkGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = mainFrame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(28, 45, 70)
    stroke.Thickness = 1
    stroke.Parent = mainFrame

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = mainFrame

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.Parent = mainFrame

    local brand = Instance.new("TextLabel")
    brand.LayoutOrder = 1
    brand.BackgroundTransparency = 1
    brand.AutomaticSize = Enum.AutomaticSize.XY
    brand.Font = Enum.Font.GothamBlack
    brand.Text = "NL"
    brand.TextColor3 = Color3.fromRGB(3, 169, 244)
    brand.TextSize = 14
    brand.Parent = mainFrame

    local sep = Instance.new("Frame")
    sep.LayoutOrder = 2
    sep.Size = UDim2.new(0, 1, 0, 14)
    sep.BackgroundColor3 = Color3.fromRGB(35, 55, 85)
    sep.BorderSizePixel = 0
    sep.Parent = mainFrame

    local infoLabel = Instance.new("TextLabel")
    infoLabel.LayoutOrder = 3
    infoLabel.BackgroundTransparency = 1
    infoLabel.AutomaticSize = Enum.AutomaticSize.XY
    infoLabel.Font = Enum.Font.GothamMedium
    infoLabel.RichText = true
    infoLabel.TextColor3 = Color3.fromRGB(235, 242, 250)
    infoLabel.TextSize = 12
    infoLabel.Text = "Loading..."
    infoLabel.Parent = mainFrame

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
                "%s  <font color='#03A9F4'>|</font>  %d fps  <font color='#03A9F4'>|</font>  %dms  <font color='#03A9F4'>|</font>  %d plrs  <font color='#03A9F4'>|</font>  %s",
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
