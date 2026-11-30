return function(api)
    local pluginName = "Chams"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Chams")
    local panel = api.CreatePanel(tab, "CHAMS SETTINGS", 250, 300)
    
    local config = {
        enabled = saved.enabled or false,
        rainbow = saved.rainbow or false,
        color = saved.color or api.Theme.Accent,
        mat = Enum.Material.ForceField,
        trans = saved.trans or 0
    }
    
    api.CreateCheckbox(panel, "Enable Chams", config.enabled, function(v) config.enabled = v; api.SaveData(pluginName, config) end)
    api.CreateCheckbox(panel, "Rainbow Mode", config.rainbow, function(v) config.rainbow = v; api.SaveData(pluginName, config) end)
    api.CreateColorPreset(panel, "Color", {api.Theme.Accent, Color3.new(1,1,1)}, function(c) config.color = c; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Transparency %", 0, 100, config.trans * 100, function(v) config.trans = v / 100; api.SaveData(pluginName, config) end)
    
    local function applyChams(char)
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Material = config.mat
                part.Color = config.color
                part.Transparency = config.trans
            end
        end
    end

    api.RunService.RenderStepped:Connect(function()
        if not config.enabled then return end
        if config.rainbow then config.color = Color3.fromHSV((os.clock()*0.5)%1,1,1) end
        for _, p in ipairs(api.Players:GetPlayers()) do
            if p ~= api.Player and p.Character then applyChams(p.Character) end
        end
    end)

    api.onLoad = function(data) config = data end
end