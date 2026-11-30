return function(api)
    local tab = api.CreateTab("Desync")
    local panel = api.CreatePanel(tab, "DESYNC / FAKE LAG", 250, 220)

    local config = {
        enabled = false,
        interval = 0.14,
        lifeTime = 0.35,
        transparency = 0.45,
        color = api.Theme.Accent
    }

    api.CreateCheckbox(panel, "Enable Desync Ghost", config.enabled, function(v) config.enabled = v end)
    api.CreateSlider(panel, "Clone Interval (ms)", 50, 400, 140, function(v) config.interval = v / 1000 end)
    api.CreateSlider(panel, "Ghost Fade (ms)", 150, 900, 350, function(v) config.lifeTime = v / 1000 end)
    api.CreateSlider(panel, "Transparency", 1, 8, 5, function(v) config.transparency = v / 10 end)
    api.CreateColorPreset(panel, "Ghost Color", {
        api.Theme.Accent,
        Color3.fromRGB(0, 255, 180),
        Color3.fromRGB(255, 50, 100),
        Color3.fromRGB(140, 0, 255)
    }, function(c) config.color = c end)

    local TweenService = game:GetService("TweenService")
    local localPlayer = game:GetService("Players").LocalPlayer
    local folder = Instance.new("Folder")
    folder.Name = "HvH_DesyncGhosts"
    folder.Parent = api.Workspace

    local function spawnGhost(char)
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root or root.AssemblyLinearVelocity.Magnitude < 2 then return end

        local ghostModel = Instance.new("Model")
        ghostModel.Parent = folder
        local info = TweenInfo.new(config.lifeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
                local clone = Instance.new("Part")
                clone.Size = part.Size
                clone.CFrame = part.CFrame
                clone.Material = Enum.Material.ForceField
                clone.Color = config.color
                clone.Transparency = config.transparency
                clone.Anchored = true
                clone.CanCollide = false
                clone.CanQuery = false
                clone.CastShadow = false
                clone.Parent = ghostModel

                TweenService:Create(clone, info, {Transparency = 1}):Play()
            end
        end

        task.delay(config.lifeTime + 0.05, function()
            if ghostModel then ghostModel:Destroy() end
        end)
    end

    local lastSpawn = 0
    local renderConn = api.RunService.Heartbeat:Connect(function()
        if not config.enabled then return end
        local now = os.clock()
        if (now - lastSpawn) >= config.interval then
            local char = localPlayer and localPlayer.Character
            if char then
                lastSpawn = now
                spawnGhost(char)
            end
        end
    end)

    api.RegisterCleanup(function()
        renderConn:Disconnect()
        folder:Destroy()
    end)
end
