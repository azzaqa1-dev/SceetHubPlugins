return function(api)
    local tab = api.CreateTab("Hotkey Overlay")
    local panel = api.CreatePanel(tab, "VISUAL BINDS", 250, 200)

    local config = {
        enabled = true,
        posX = 20,
        posY = 200,
        colorOn = api.Theme.Accent,
        colorOff = Color3.fromRGB(150, 150, 150),
        showUnbound = false -- Показывать ли функции без бинда
    }

    -- Создаем GUI для оверлея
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

    local layout = Instance.new("UIListLayout", frame)
    layout.Padding = UDim.new(0, 4)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    -- Настройки в меню ХУДа
    api.CreateCheckbox(panel, "Enable Overlay", true, function(v) config.enabled = v; frame.Visible = v end)
    api.CreateSlider(panel, "X Position", 0, 1000, 20, function(v) config.posX = v; frame.Position = UDim2.new(0, v, 0, config.posY) end)
    api.CreateSlider(panel, "Y Position", 0, 1000, 200, function(v) config.posY = v; frame.Position = UDim2.new(0, config.posX, 0, v) end)
    api.CreateCheckbox(panel, "Show Unbound", false, function(v) config.showUnbound = v end)

    -- База всех доступных функций (можно расширять)
    local availableKeys = {
        {name = "Ragebot", stateKey = "rageEnabled"},
        {name = "ESP", stateKey = "espEnabled"},
        {name = "Silent Aim", stateKey = "silentAim"},
        {name = "Noclip", stateKey = "noclip"},
        {name = "Anti-AFK", stateKey = "antiAfk"},
        {name = "Bhop", stateKey = "bhop"}
    }

    local labels = {}

    -- Создаем текстовые плашки для каждой функции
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
        
        local padding = Instance.new("UIPadding", text)
        padding.PaddingLeft = UDim.new(0, 5)
        
        labels[data.stateKey] = {label = text, data = data}
    end

    -- Функция обновления текста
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
                if config.showUnbound then
                    obj.label.Text = string.format("[NONE] %s", obj.data.name)
                    obj.label.TextColor3 = Color3.fromRGB(80, 80, 80)
                    obj.label.Visible = true
                else
                    obj.label.Visible = false
                end
            end
        end
    end

    -- Обновляем оверлей каждый кадр (чтобы реагировал на включение/выключение)
    api.RunService.RenderStepped:Connect(function()
        if config.enabled then
            UpdateOverlay()
        end
    end)

    -- Очистка при выгрузке плагина
    api.RegisterCleanup(function()
        if overlayGui then overlayGui:Destroy() end
    end)
end