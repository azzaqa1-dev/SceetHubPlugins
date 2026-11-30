return function(api)
    local pluginName = "Footsteps"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Footsteps")
    local panel = api.CreatePanel(tab, "FOOTSTEP RINGS", 250, 220)

    local config = {
        enabled = saved.enabled or false,
        ignoreLocal = saved.ignoreLocal ~= false,
        maxRadius = saved.maxRadius or 7,
        lifeTime = saved.lifeTime or 0.6,
        color = saved.color or api.Theme.Accent
    }

    api.CreateCheckbox(panel, "Enable Step Rings", config.enabled, function(v) config.enabled = v; api.SaveData(pluginName, config) end)
    api.CreateCheckbox(panel, "Ignore Local Player", config.ignoreLocal, function(v) config.ignoreLocal = v; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Ring Radius", 3, 15, config.maxRadius, function(v) config.maxRadius = v; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Fade Time (ms)", 300, 1200, config.lifeTime * 1000, function(v) config.lifeTime = v / 1000; api.SaveData(pluginName, config) end)
    api.CreateColorPreset(panel, "Ring Color", {api.Theme.Accent, Color3.fromRGB(0, 255, 180), Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 255, 255)}, function(c) config.color = c; api.SaveData(pluginName, config) end)

    local TweenService = game:GetService("TweenService")
    local localPlayer = game:GetService("Players").LocalPlayer
    local folder = Instance.new("Folder")
    folder.Name = "HvH_StepRings"; folder.Parent = api.Workspace

    local function spawnRing(pos)
        local ring = Instance.new("Part")
        ring.Shape = Enum.PartType.Cylinder; ring.Material = Enum.Material.Neon
        ring.Color = config.color; ring.Size = Vector3.new(0.08, 1, 1)
        ring.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
        ring.Anchored = true; ring.CanCollide = false; ring.CanQuery = false
        ring.Parent = folder
        local info = TweenInfo.new(config.lifeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(ring, info, {Size = Vector3.new(0.05, config.maxRadius * 2, config.maxRadius * 2), Transparency = 1}):Play()
        task.delay(config.lifeTime + 0.05, function() if ring then ring:Destroy() end end)
    end

    local humeList, lastStep = {}, {}
    for _, d in ipairs(api.Workspace:GetDescendants()) do if d:IsA("Humanoid") then humeList[d] = true end end
    local addConn = api.Workspace.DescendantAdded:Connect(function(d) if d:IsA("Humanoid") then humeList[d] = true end end)

    local renderConn = api.RunService.Heartbeat:Connect(function()
        if not config.enabled then return end
        local now = os.clock()
        for hum in pairs(humeList) do
            local model = hum.Parent
            if not model or not model.Parent then humeList[hum] = nil continue end
            if config.ignoreLocal and localPlayer and model == localPlayer.Character then continue end
            if hum.Health <= 0 or hum.MoveDirection.Magnitude < 0.1 then continue end
            local root = hum.RootPart or model:FindFirstChild("HumanoidRootPart")
            if root and (now - (lastStep[hum] or 0)) >= 0.38 then
                lastStep[hum] = now
                spawnRing(root.Position - Vector3.new(0, hum.HipHeight + 0.9, 0))
            end
        end
    end)

    api.onLoad = function(data) config = data end
    api.RegisterCleanup(function() renderConn:Disconnect(); addConn:Disconnect(); table.clear(humeList); folder:Destroy() end)
end