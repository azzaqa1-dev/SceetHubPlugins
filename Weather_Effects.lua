return function(api)
    local tab = api.CreateTab("Weather")
    local panel = api.CreatePanel(tab, "PARTICLES", 250, 200)
    
    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = "rbxassetid://241876428" -- Текстура дыма/снега
    emitter.Rate = 50
    emitter.Speed = NumberRange.new(5, 10)
    
    local att = Instance.new("Attachment")
    att.Parent = api.Player.Character:WaitForChild("HumanoidRootPart")
    emitter.Parent = att
    
    api.CreateCheckbox(panel, "Floating Embers", false, function(v)
        emitter.Enabled = v
        emitter.Color = ColorSequence.new(api.Theme.Accent)
    end)
    
    api.CreateCheckbox(panel, "Snow", false, function(v)
        if v then
            emitter.Texture = "rbxassetid://241876428" 
            emitter.Color = ColorSequence.new(Color3.new(1,1,1))
        end
        emitter.Enabled = v
    end)
end