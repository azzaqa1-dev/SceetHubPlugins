return function(api)
    local pluginName = "FPSGraph"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Perf Graph")
    local panel = api.CreatePanel(tab, "PERFORMANCE", 250, 100)
    
    local config = { enabled = saved.enabled or false }
    local frames = {}
    local graph = api.Drawing.new("Square")
    graph.Size = Vector2.new(200, 50)
    graph.Position = Vector2.new(10, 100)
    graph.Filled = true
    graph.Visible = false
    
    api.CreateCheckbox(panel, "Show FPS Graph", config.enabled, function(v)
        config.enabled = v; graph.Visible = v; api.SaveData(pluginName, config)
    end)
    
    api.RunService.RenderStepped:Connect(function()
        if not config.enabled then graph.Visible = false return end
        graph.Visible = true
        local fps = 1 / api.RunService.RenderStepped:Wait()
        table.insert(frames, fps)
        if #frames > 60 then table.remove(frames, 1) end
        -- Здесь можно реализовать отрисовку линий графика через Drawing
    end)

    api.onLoad = function(data) config.enabled = data.enabled; graph.Visible = config.enabled end
    api.RegisterCleanup(function() graph:Remove() end)
end