return function(api)
    local pluginName = "Weather"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Weather")
    local panel = api.CreatePanel(tab, "PARTICLES", 250, 200)
    
    local config = { embers = saved.embers or false, snow = saved.snow or false }
    
    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = "rbxassetid://241876428"
    emitter.Rate = 50
    emitter.Speed = NumberRange.new(5, 10)
    
    local function updateEmitter()
        local char = api.Player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            emitter.Parent = hrp
        end
        emitter.Enabled = config.embers or config.snow
        if config.snow then
            emitter.Color = ColorSequence.new(Color3.new(1,1,1))
        elseif config.embers then
            emitter.Color = ColorSequence.new(api.Theme.Accent)
        end
    end

    api.CreateCheckbox(panel, "Floating Embers", config.embers, function(v)
        config.embers = v; updateEmitter(); api.SaveData(pluginName, config)
    end)
    api.CreateCheckbox(panel, "Snow", config.snow, function(v)
        config.snow = v; updateEmitter(); api.SaveData(pluginName, config)
    end)

    api.onLoad = function(data) config = data; updateEmitter() end
    api.RegisterCleanup(function() if emitter then emitter:Destroy() end end)
end