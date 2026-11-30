return function(api)
    local pluginName = "MotionTrail"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Motion Trail")
    local panel = api.CreatePanel(tab, "NEON MOTION TRAIL", 250, 220)

    local config = {
        enabled = saved.enabled or false,
        rainbow = saved.rainbow or false,
        length = saved.length or 0.28,
        width = saved.width or 1.6,
        color = saved.color or api.Theme.Accent
    }

    api.CreateCheckbox(panel, "Enable Trail", config.enabled, function(v) config.enabled = v; api.SaveData(pluginName, config) end)
    api.CreateCheckbox(panel, "Rainbow Mode", config.rainbow, function(v) config.rainbow = v; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Trail Length (ms)", 100, 800, config.length * 1000, function(v) config.length = v / 1000; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Trail Width", 5, 40, config.width * 10, function(v) config.width = v / 10; api.SaveData(pluginName, config) end)
    api.CreateColorPreset(panel, "Trail Color", {api.Theme.Accent, Color3.fromRGB(0, 255, 180), Color3.fromRGB(255, 50, 100), Color3.fromRGB(0, 200, 255)}, function(c) config.color = c; api.SaveData(pluginName, config) end)

    local localPlayer = game:GetService("Players").LocalPlayer
    local att0 = Instance.new("Attachment")
    local att1 = Instance.new("Attachment")
    local trail = Instance.new("Trail")
    trail.FaceCamera = true; trail.LightEmission = 1
    trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1)})
    trail.Attachment0 = att0; trail.Attachment1 = att1

    local renderConn = api.RunService.RenderStepped:Connect(function()
        local char = localPlayer and localPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not config.enabled or not root then trail.Enabled = false return end
        att0.Parent = root; att1.Parent = root
        att0.Position = Vector3.new(0, config.width * 0.5, 0)
        att1.Position = Vector3.new(0, -config.width * 0.5, 0)
        trail.Parent = root; trail.Enabled = true; trail.Lifetime = config.length
        trail.Color = ColorSequence.new(config.rainbow and Color3.fromHSV((os.clock() * 0.5) % 1, 1, 1) or config.color)
    end)

    api.onLoad = function(data) config = data end
    api.RegisterCleanup(function() renderConn:Disconnect(); trail:Destroy(); att0:Destroy(); att1:Destroy() end)
end