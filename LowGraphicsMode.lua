return function(api)
    local tab = api.CreateTab("Low Graphics")
    local panel = api.CreatePanel(tab, "PERFORMANCE", 250, 150)
    
    local enabled = false
    
    api.CreateCheckbox(panel, "Enable Low Graphics", false, function(v)
        enabled = v
        if v then
            api.Lighting.GlobalShadows = false
            api.Lighting.FogEnd = 100000
            for _, fx in ipairs(api.Lighting:GetChildren()) do
                if fx:IsA("PostEffect") or fx:IsA("Atmosphere") then
                    fx.Enabled = false
                end
            end
            for _, obj in ipairs(api.Workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") then obj.Enabled = false end
                if obj:IsA("BasePart") and obj.Material == Enum.Material.Neon then
                    obj.Material = Enum.Material.SmoothPlastic
                end
            end
        end
    end)
end