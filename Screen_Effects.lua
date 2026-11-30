return function(api)
    local pluginName = "ScreenFX"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Screen FX")
    local panel = api.CreatePanel(tab, "POST PROCESSING", 250, 200)
    
    local config = { vignette = saved.vignette or false, glitch = saved.glitch or false }

    local gui = Instance.new("ScreenGui")
    gui.Name = "SCEEThub_ScreenFX"
    gui.ResetOnSpawn = false
    gui.Parent = api.Player.PlayerGui

    local vignette = Instance.new("ImageLabel")
    vignette.Size = UDim2.new(1,0,1,0)
    vignette.BackgroundTransparency = 1
    vignette.Image = "rbxassetid://5553881277"
    vignette.ImageTransparency = 0.5
    vignette.Parent = gui
    vignette.Visible = config.vignette

    api.CreateCheckbox(panel, "Enable Vignette", config.vignette, function(v)
        config.vignette = v; vignette.Visible = v; api.SaveData(pluginName, config)
    end)
    api.CreateSlider(panel, "Vignette Opacity", 0, 100, 50, function(v)
        vignette.ImageTransparency = 1 - (v/100)
    end)
    
    api.CreateCheckbox(panel, "Glitch Effect", config.glitch, function(v)
        config.glitch = v; api.SaveData(pluginName, config)
    end)
    
    task.spawn(function()
        while true do
            task.wait(0.1)
            if config.glitch then
                local cc = api.Lighting:FindFirstChild("GlitchCC") or Instance.new("ColorCorrectionEffect", api.Lighting)
                cc.Name = "GlitchCC"
                cc.TintColor = Color3.new(math.random(), math.random(), math.random())
                task.wait(math.random(1, 5)/100)
                cc.TintColor = Color3.new(1,1,1)
            else
                local cc = api.Lighting:FindFirstChild("GlitchCC")
                if cc then cc:Destroy() end
            end
        end
    end)

    api.onLoad = function(data) config = data; vignette.Visible = config.vignette end
    api.RegisterCleanup(function() if gui then gui:Destroy() end; local cc = api.Lighting:FindFirstChild("GlitchCC"); if cc then cc:Destroy() end end)
end