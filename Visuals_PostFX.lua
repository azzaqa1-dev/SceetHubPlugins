return function(api)
    local pluginName = "PostFX"
    local saved = api.LoadData(pluginName) or {}
    local Lighting = game:GetService("Lighting")
    local RunService = api.RunService
    local Camera = workspace.CurrentCamera

    local tab = api.CreateTab("PostFX")
    local panel = api.CreatePanel(tab, "POST-PROCESSING & CAMERA", 320, 640)

    local config = {
        ccEnabled = saved.ccEnabled or false,
        bloomEnabled = saved.bloomEnabled or false,
        noFlash = saved.noFlash or false,
        lockFOV = saved.lockFOV or false,
        targetFOV = saved.targetFOV or 70,
        preset = saved.preset or "Clean / Neutral"
    }

    local origFOV = Camera and Camera.FieldOfView or 70

    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "SCEEthub_ColorCorrection"
    cc.Enabled = config.ccEnabled
    cc.Parent = Lighting

    local bloom = Instance.new("BloomEffect")
    bloom.Name = "SCEEthub_Bloom"
    bloom.Enabled = config.bloomEnabled
    bloom.Parent = Lighting

    local colorPresets = {
        {"Clean / Neutral", 0, 0, Color3.fromRGB(255, 255, 255)},
        {"Vibrant Boost", 0.45, 0.15, Color3.fromRGB(255, 250, 245)},
        {"Cold Steel", -0.25, 0.2, Color3.fromRGB(200, 225, 255)},
        {"Warm Cinema", 0.2, 0.15, Color3.fromRGB(255, 225, 190)},
        {"Noir (B&W)", -1.0, 0.35, Color3.fromRGB(240, 240, 240)},
        {"Deep Contrast", 0.15, 0.45, Color3.fromRGB(255, 255, 255)},
        {"Nightvision Green", -0.4, 0.3, Color3.fromRGB(110, 255, 130)},
        {"Crimson Rage", 0.3, 0.25, Color3.fromRGB(255, 150, 150)},
    }

    local function applyPreset(name)
        for _, p in ipairs(colorPresets) do
            if p[1] == name then
                cc.Saturation = p[2]
                cc.Contrast = p[3]
                cc.TintColor = p[4]
                config.preset = name
                api.SaveData(pluginName, config)
                break
            end
        end
    end

    api.CreateCheckbox(panel, "Enable Color Correction", config.ccEnabled, function(v)
        config.ccEnabled = v; cc.Enabled = v; api.SaveData(pluginName, config)
    end)

    for _, p in ipairs(colorPresets) do
        api.CreateButton(panel, "Filter: " .. p[1], function()
            cc.Enabled = true; config.ccEnabled = true; applyPreset(p[1])
        end)
    end

    api.CreateCheckbox(panel, "Enable Neon Bloom", config.bloomEnabled, function(v)
        config.bloomEnabled = v; bloom.Enabled = v; api.SaveData(pluginName, config)
    end)

    api.CreateCheckbox(panel, "Anti-Blind / No Blur", config.noFlash, function(v)
        config.noFlash = v; api.SaveData(pluginName, config)
    end)

    api.CreateCheckbox(panel, "Lock Custom FOV", config.lockFOV, function(v)
        config.lockFOV = v
        if not v and Camera then Camera.FieldOfView = origFOV end
        api.SaveData(pluginName, config)
    end)

    api.CreateSlider(panel, "Custom FOV", 50, 120, config.targetFOV, function(v)
        config.targetFOV = v
        if config.lockFOV and Camera then Camera.FieldOfView = v end
        api.SaveData(pluginName, config)
    end)

    local renderConn = RunService.RenderStepped:Connect(function()
        if config.lockFOV and Camera then Camera.FieldOfView = config.targetFOV end
        if config.noFlash then
            for _, obj in ipairs(Lighting:GetChildren()) do
                if obj ~= cc and obj ~= bloom and (obj:IsA("BlurEffect") or obj:IsA("ColorCorrectionEffect")) then
                    obj.Enabled = false
                end
            end
        end
    end)

    applyPreset(config.preset)

    api.onLoad = function(data)
        config = data
        cc.Enabled = config.ccEnabled
        bloom.Enabled = config.bloomEnabled
        applyPreset(config.preset)
    end

    api.RegisterCleanup(function()
        renderConn:Disconnect()
        cc:Destroy()
        bloom:Destroy()
        if Camera then Camera.FieldOfView = origFOV end
    end)
end