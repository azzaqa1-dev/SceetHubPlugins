return function(api)
    local tab = api.CreateTab("World & View")
    local panel = api.CreatePanel(tab, "ENVIRONMENT", 250, 200)
    
    -- World
    api.CreateSlider(panel, "Time of Day", 0, 24, 14, function(v) api.Lighting.ClockTime = v end)
    api.CreateCheckbox(panel, "Remove Fog", false, function(v) api.Lighting.FogEnd = v and 100000 or 1000 end)
    api.CreateCheckbox(panel, "Rainbow World", false, function(v) api.State.rainbowWorld = v end)
    
    -- Viewmodel (Универсальный)
    local vmPanel = api.CreatePanel(tab, "VIEWMODEL", 250, 100)
    api.CreateSlider(vmPanel, "Viewmodel FOV", 50, 120, 70, function(v) api.State.viewmodelFov = v end)
end