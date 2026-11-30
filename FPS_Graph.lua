return function(api)
    local tab = api.CreateTab("Perf Graph")
    local panel = api.CreatePanel(tab, "PERFORMANCE", 250, 100)
    
    local enabled = false
    api.CreateCheckbox(panel, "Show FPS Graph", false, function(v) enabled = v end)
    
    local frames = {}
    local graph = Drawing.new("Square")
    graph.Size = Vector2.new(200, 50)
    graph.Position = Vector2.new(10, 100)
    graph.Filled = true
    graph.Visible = false
    
    api.RunService.RenderStepped:Connect(function()
        if not enabled then graph.Visible = false return end
        graph.Visible = true
        table.insert(frames, 1 / api.RunService.RenderStepped:Wait())
        if #frames > 60 then table.remove(frames) end
        -- Логика отрисовки графика через Drawing
    end)
end