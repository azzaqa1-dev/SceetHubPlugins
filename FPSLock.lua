return function(api)
    local tab = api.CreateTab("FPS Lock")
    local panel = api.CreatePanel(tab, "CAP FPS", 250, 100)
    
    local enabled = false
    local targetFps = 60
    local lastFrameTime = 0

    api.CreateCheckbox(panel, "Enable FPS Lock", false, function(v) enabled = v end)
    api.CreateSlider(panel, "Target FPS", 30, 144, 60, function(v) targetFps = v end)

    api.RunService.RenderStepped:Connect(function()
        if not enabled then return end
        local currentTime = tick()
        local frameTime = 1 / targetFps
        if currentTime - lastFrameTime < frameTime then
            task.wait(frameTime - (currentTime - lastFrameTime))
        end
        lastFrameTime = tick()
    end)
end