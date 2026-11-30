return function(api)
    local Lighting = game:GetService("Lighting")
    local Players = api.Players or game:GetService("Players")
    local RunService = api.RunService or game:GetService("RunService")
    local Camera = workspace.CurrentCamera

    local tab = api.CreateTab("PostFX")
    local panel = api.CreatePanel(tab, "POST-PROCESSING & CAMERA", 320, 640)

    local origFOV = Camera and Camera.FieldOfView or 70
    local targetFOV = origFOV
    local lockFOV = false
    local noFlash = false

    -- Создаём собственные эффекты пост-обработки
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "SCEEThub_ColorCorrection"
    cc.Enabled = false
    cc.Parent = Lighting

    local bloom = Instance.new("BloomEffect")
    bloom.Name = "SCEEThub_Bloom"
    bloom.Enabled = false
    bloom.Intensity = 0.6
    bloom.Size = 24
    bloom.Threshold = 1.2
    bloom.Parent = Lighting

    -- Пресеты цветокоррекции (Saturation, Contrast, TintColor)
    local colorPresets = {
        {"Clean / Neutral",   0,     0,    Color3.fromRGB(255, 255, 255)},
        {"Vibrant Boost",     0.45,  0.15, Color3.fromRGB(255, 250, 245)},
        {"Cold Steel",       -0.25,  0.2,  Color3.fromRGB(200, 225, 255)},
        {"Warm Cinema",       0.2,   0.15, Color3.fromRGB(255, 225, 190)},
        {"Noir (B&W)",       -1.0,   0.35, Color3.fromRGB(240, 240, 240)},
        {"Deep Contrast",     0.15,  0.45, Color3.fromRGB(255, 255, 255)},
        {"Nightvision Green",-0.4,   0.3,  Color3.fromRGB(110, 255, 130)},
        {"Crimson Rage",      0.3,   0.25, Color3.fromRGB(255, 150, 150)},
    }

    api.CreateCheckbox(panel, "Enable Color Correction", false, function(v)
        cc.Enabled = v
        api.Log("PostFX -> ColorCorrection: " .. tostring(v))
    end)

    for _, p in ipairs(colorPresets) do
        api.CreateButton(panel, "Filter: " .. p[1], function()
            cc.Enabled = true
            cc.Saturation = p[2]
            cc.Contrast = p[3]
            cc.TintColor = p[4]
            api.Log("PostFX Filter -> " .. p[1])
        end)
    end

    api.CreateCheckbox(panel, "Enable Neon Bloom", false, function(v)
        bloom.Enabled = v
        api.Log("PostFX -> Bloom: " .. tostring(v))
    end)

    api.CreateCheckbox(panel, "Anti-Blind / No Blur", false, function(v)
        noFlash = v
        api.Log("PostFX -> Anti-Blind: " .. tostring(v))
    end)

    -- Управление углом обзора (FOV)
    api.CreateCheckbox(panel, "Lock Custom FOV", false, function(v)
        lockFOV = v
        if not v and workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = origFOV
        end
    end)

    local fovSteps = {70, 85, 95, 105, 120}
    for _, val in ipairs(fovSteps) do
        api.CreateButton(panel, string.format("Set FOV -> %d°", val), function()
            targetFOV = val
            lockFOV = true
            if workspace.CurrentCamera then
                workspace.CurrentCamera.FieldOfView = val
            end
            api.Log("Camera FOV -> " .. val)
        end)
    end

    api.CreateButton(panel, "[Action] Reset All PostFX", function()
        cc.Enabled = false
        bloom.Enabled = false
        lockFOV = false
        noFlash = false
        if workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = origFOV
        end
        api.Log("PostFX -> Restored Defaults")
    end)

    local renderConn = RunService.RenderStepped:Connect(function()
        if lockFOV and workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = targetFOV
        end

        if noFlash then
            for _, obj in ipairs(Lighting:GetChildren()) do
                if obj ~= cc and obj ~= bloom then
                    if obj:IsA("BlurEffect") or obj:IsA("ColorCorrectionEffect") then
                        obj.Enabled = false
                    end
                end
            end
        end
    end)

    if api.RegisterCleanup then
        api.RegisterCleanup(function()
            renderConn:Disconnect()
            if cc and cc.Parent then cc:Destroy() end
            if bloom and bloom.Parent then bloom:Destroy() end
            if workspace.CurrentCamera then
                workspace.CurrentCamera.FieldOfView = origFOV
            end
        end)
    end
end
