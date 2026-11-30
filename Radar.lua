return function(api)
    local pluginName = "Radar"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Radar")
    local panel = api.CreatePanel(tab, "RADAR & MINIMAP", 250, 200)
    
    local config = { enabled = saved.enabled or false }
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "SCEEThub_Radar"
    gui.ResetOnSpawn = false
    gui.Parent = api.Player.PlayerGui

    local radarFrame = Instance.new("Frame")
    radarFrame.Size = UDim2.new(0, 150, 0, 150)
    radarFrame.Position = UDim2.new(0, 20, 1, -170)
    radarFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    radarFrame.BackgroundTransparency = 0.5
    radarFrame.Parent = gui
    Instance.new("UIStroke", radarFrame).Color = api.Theme.Accent
    radarFrame.Visible = config.enabled

    api.CreateCheckbox(panel, "Enable Radar", config.enabled, function(v)
        config.enabled = v; radarFrame.Visible = v; api.SaveData(pluginName, config)
    end)

    api.RunService.RenderStepped:Connect(function()
        if not config.enabled then return end
        -- Тут логика отрисовки точек на радаре (можно добавить позже)
    end)

    api.onLoad = function(data) config.enabled = data.enabled; radarFrame.Visible = config.enabled end
    api.RegisterCleanup(function() if gui then gui:Destroy() end end)
end