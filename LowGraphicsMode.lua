return function(api)
    local pluginName = "LowGraphics"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Low Graphics")
    local panel = api.CreatePanel(tab, "PERFORMANCE", 250, 150)
    
    local config = { enabled = saved.enabled or false }
    local originalShadows = api.Lighting.GlobalShadows
    local originalFog = api.Lighting.FogEnd

    local function setLowGraphics(state)
        if state then
            api.Lighting.GlobalShadows = false
            api.Lighting.FogEnd = 100000
            for _, fx in ipairs(api.Lighting:GetChildren()) do
                if fx:IsA("PostEffect") or fx:IsA("Atmosphere") then fx.Enabled = false end
            end
            for _, obj in ipairs(api.Workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") then obj.Enabled = false end
                if obj:IsA("BasePart") and obj.Material == Enum.Material.Neon then
                    obj.Material = Enum.Material.SmoothPlastic
                end
            end
        else
            api.Lighting.GlobalShadows = originalShadows
            api.Lighting.FogEnd = originalFog
        end
    end

    api.CreateCheckbox(panel, "Enable Low Graphics", config.enabled, function(v)
        config.enabled = v
        setLowGraphics(v)
        api.SaveData(pluginName, config)
    end)
    
    api.onLoad = function(data)
        config.enabled = data.enabled
        setLowGraphics(config.enabled)
    end
end