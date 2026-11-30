return function(api)
    local pluginName = "KillEffect"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Kill Effect")
    local panel = api.CreatePanel(tab, "KILL EFFECT", 250, 220)

    local config = {
        enabled = saved.enabled or false,
        beam = saved.beam ~= false,
        orb = saved.orb ~= false,
        lifeTime = saved.lifeTime or 0.7,
        color = saved.color or api.Theme.Accent
    }

    api.CreateCheckbox(panel, "Enable Kill Effect", config.enabled, function(v) config.enabled = v; api.SaveData(pluginName, config) end)
    api.CreateCheckbox(panel, "Sky Light Beam", config.beam, function(v) config.beam = v; api.SaveData(pluginName, config) end)
    api.CreateCheckbox(panel, "Soul Orb Explosion", config.orb, function(v) config.orb = v; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Duration (ms)", 300, 1500, config.lifeTime * 1000, function(v) config.lifeTime = v / 1000; api.SaveData(pluginName, config) end)
    api.CreateColorPreset(panel, "Effect Color", {api.Theme.Accent, Color3.fromRGB(0, 255, 180), Color3.fromRGB(255, 50, 100), Color3.fromRGB(150, 0, 255)}, function(c) config.color = c; api.SaveData(pluginName, config) end)

    local TweenService = game:GetService("TweenService")
    local localPlayer = game:GetService("Players").LocalPlayer
    local folder = Instance.new("Folder")
    folder.Name = "HvH_KillEffects"; folder.Parent = api.Workspace

    local function spawnEffect(pos)
        if not config.enabled then return end
        local info = TweenInfo.new(config.lifeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        if config.orb then
            local orb = Instance.new("Part")
            orb.Shape = Enum.PartType.Ball; orb.Material = Enum.Material.Neon
            orb.Color = config.color; orb.Size = Vector3.new(1, 1, 1)
            orb.Position = pos; orb.Anchored = true; orb.CanCollide = false; orb.CanQuery = false; orb.Parent = folder
            TweenService:Create(orb, info, {Size = Vector3.new(9, 9, 9), Transparency = 1}):Play()
            task.delay(config.lifeTime + 0.05, function() if orb then orb:Destroy() end end)
        end
        if config.beam then
            local beam = Instance.new("Part")
            beam.Material = Enum.Material.Neon; beam.Color = config.color
            beam.Size = Vector3.new(1.2, 40, 1.2); beam.Position = pos + Vector3.new(0, 18, 0)
            beam.Anchored = true; beam.CanCollide = false; beam.CanQuery = false; beam.Parent = folder
            TweenService:Create(beam, info, {Size = Vector3.new(0.1, 60, 0.1), Transparency = 1}):Play()
            task.delay(config.lifeTime + 0.05, function() if beam then beam:Destroy() end end)
        end
    end

    local hooked = {}
    local function hookHum(hum)
        if not hum:IsA("Humanoid") or hooked[hum] then return end
        hooked[hum] = hum.Died:Connect(function()
            local model = hum.Parent
            if not model or (localPlayer and model == localPlayer.Character) then return end
            local root = hum.RootPart or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            if root then spawnEffect(root.Position) end
        end)
    end

    for _, d in ipairs(api.Workspace:GetDescendants()) do hookHum(d) end
    local addConn = api.Workspace.DescendantAdded:Connect(hookHum)

    api.onLoad = function(data) config = data end
    api.RegisterCleanup(function()
        addConn:Disconnect()
        for _, c in pairs(hooked) do c:Disconnect() end
        table.clear(hooked); folder:Destroy()
    end)
end