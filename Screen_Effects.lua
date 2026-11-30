return function(api)
    local tab = api.CreateTab("Screen FX")
    local panel = api.CreatePanel(tab, "POST PROCESSING", 250, 200)
    
    local vignette = Instance.new("ImageLabel")
    vignette.Size = UDim2.new(1,0,1,0)
    vignette.BackgroundTransparency = 1
    vignette.Image = "rbxassetid://5553881277" -- Черная рамка (Vignette)
    vignette.ImageTransparency = 0.5
    vignette.Parent = api.Player.PlayerGui:FindFirstChildOfClass("ScreenGui")
    
    api.CreateCheckbox(panel, "Enable Vignette", false, function(v) vignette.Visible = v end)
    api.CreateSlider(panel, "Vignette Opacity", 0, 100, 50, function(v) vignette.ImageTransparency = 1 - (v/100) end)
    
    -- Glitch Effect
    local glitchEnabled = false
    api.CreateCheckbox(panel, "Glitch Effect", false, function(v) glitchEnabled = v end)
    
    task.spawn(function()
        while task.wait(0.1) do
            if glitchEnabled then
                local cc = api.Lighting:FindFirstChild("GlitchCC") or Instance.new("ColorCorrectionEffect", api.Lighting)
                cc.Name = "GlitchCC"
                cc.TintColor = Color3.new(math.random(), math.random(), math.random())
                task.wait(math.random(1, 5)/100)
                cc.TintColor = Color3.new(1,1,1)
            end
        end
    end)
end