return function(api)
    local tab = api.CreateTab("Chams")
    local panel = api.CreatePanel(tab, "CHAMS SETTINGS", 250, 300)
    
    local config = { enabled = false, rainbow = false, color = api.Theme.Accent, mat = Enum.Material.ForceField, trans = 0 }
    
    api.CreateCheckbox(panel, "Enable Chams", false, function(v) config.enabled = v end)
    api.CreateCheckbox(panel, "Rainbow Mode", false, function(v) config.rainbow = v end)
    api.CreateColorPreset(panel, "Color", {api.Theme.Accent, Color3.new(1,1,1)}, function(c) config.color = c end)
    api.CreateSlider(panel, "Transparency %", 0, 100, 0, function(v) config.trans = v / 100 end)
    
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
end