return function(api)
    local pluginName = "WorldView"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("World & View")
    local panel = api.CreatePanel(tab, "ENVIRONMENT", 250, 200)
    
    local config = { time = saved.time or 14, noFog = saved.noFog or false, rainbow = saved.rainbow or false }
    
    api.CreateSlider(panel, "Time of Day", 0, 24, config.time, function(v)
        api.Lighting.ClockTime = v; config.time = v; api.SaveData(pluginName, config)
    end)
    api.CreateCheckbox(panel, "Remove Fog", config.noFog, function(v)
        api.Lighting.FogEnd = v and 100000 or 1000
        config.noFog = v; api.SaveData(pluginName, config)
    end)
    api.CreateCheckbox(panel, "Rainbow World", config.rainbow, function(v)
        config.rainbow = v; api.SaveData(pluginName, config)
    end)
    
    local vmPanel = api.CreatePanel(tab, "VIEWMODEL", 250, 100)
    api.CreateSlider(vmPanel, "Viewmodel FOV", 50, 120, 70, function(v)
        api.State.viewmodelFov = v
    end)

    api.onLoad = function(data)
        config = data
        api.Lighting.ClockTime = config.time
        api.Lighting.FogEnd = config.noFog and 100000 or 1000
    end
end