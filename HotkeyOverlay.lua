return function(api)
    local pluginName = "HotkeyOverlay"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Hotkey Overlay")
    local panel = api.CreatePanel(tab, "VISUAL BINDS", 250, 200)

    local config = {
        enabled = saved.enabled ~= false,
        posX = saved.posX or 20,
        posY = saved.posY or 200,
        colorOn = saved.colorOn or api.Theme.Accent,
        colorOff = saved.colorOff or Color3.fromRGB(150, 150, 150),
        showUnbound = saved.showUnbound or false
    }

    local parentGui = api.Player:WaitForChild("PlayerGui")
    local overlayGui = Instance.new("ScreenGui")
    overlayGui.Name = "SCEEThub_HotkeyOverlay"
    overlayGui.ResetOnSpawn = false
    overlayGui.IgnoreGuiInset = true
    overlayGui.DisplayOrder = 999998
    overlayGui.Parent = parentGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 200, 0, 20)
    frame.Position = UDim2.new(0, config.posX, 0, config.posY)
    frame.BackgroundTransparency = 1
    frame.Parent = overlayGui
    Instance.new("UIListLayout", frame).Padding = UDim.new(0, 4)

    api.CreateCheckbox(panel, "Enable Overlay", config.enabled, function(v)
        config.enabled = v; frame.Visible = v; api.SaveData(pluginName, config)
    end)
    api.CreateSlider(panel, "X Position", 0, 1000, config.posX, function(v)
        config.posX = v; frame.Position = UDim2.new(0, v, 0, config.posY); api.SaveData(pluginName, config)
    end)
    api.CreateSlider(panel, "Y Position", 0, 1000, config.posY, function(v)
        config.posY = v; frame.Position = UDim2.new(0, config.posX, 0, v); api.SaveData(pluginName, config)
    end)
    api.CreateCheckbox(panel, "Show Unbound", config.showUnbound, function(v)
        config.showUnbound = v; api.SaveData(pluginName, config)
    end)

    local availableKeys = {
        {name = "Ragebot", stateKey = "rageEnabled"},
        {name = "ESP", stateKey = "espEnabled"},
        {name = "Silent Aim", stateKey = "silentAim"},
        {name = "Noclip", stateKey = "noclip"},
        {name = "Anti-AFK", stateKey = "antiAfk"},
        {name = "Bhop", stateKey = "bhop"}
    }

    local labels = {}
    for i, data in ipairs(availableKeys) do
        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 0, 20)
        text.BackgroundTransparency = 0.3
        text.BackgroundColor3 = api.Theme.Background
        text.TextColor3 = config.colorOff
        text.Font = Enum.Font.GothamBold
        text.TextSize = 12
        text.TextXAlignment = Enum.TextXAlignment.Left
        text.LayoutOrder = i
        text.Parent = frame
        Instance.new("UIPadding", text).PaddingLeft = UDim.new(0, 5)
        labels[data.stateKey] = {label = text, data = data}
    end

    local function UpdateOverlay()
        for stateKey, obj in pairs(labels) do
            local isEnabled = api.State[stateKey]
            local bind = api.State.keybinds[stateKey]
            if bind then
                local keyStr = tostring(bind.key):gsub("Enum.KeyCode.", "")
                obj.label.Text = string.format("[%s] %s", keyStr, obj.data.name)
                obj.label.TextColor3 = isEnabled and config.colorOn or config.colorOff
                obj.label.Visible = true
            else
                obj.label.Text = string.format("[NONE] %s", obj.data.name)
                obj.label.TextColor3 = Color3.fromRGB(80, 80, 80)
                obj.label.Visible = config.showUnbound
            end
        end
    end

    api.RunService.RenderStepped:Connect(function()
        if config.enabled then UpdateOverlay() end
    end)

    api.onLoad = function(data)
        config = data
        frame.Position = UDim2.new(0, config.posX, 0, config.posY)
        frame.Visible = config.enabled
    end

    api.RegisterCleanup(function() if overlayGui then overlayGui:Destroy() end end)
end