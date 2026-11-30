return function(api)
    local tab = api.CreateTab("China Hat")
    local panel = api.CreatePanel(tab, "CHINA HAT / HALO", 250, 220)

    local config = {
        enabled = false,
        rainbow = false,
        radius = 2.2,
        transparency = 0.35,
        color = api.Theme.Accent
    }

    api.CreateCheckbox(panel, "Enable China Hat", config.enabled, function(v) config.enabled = v end)
    api.CreateCheckbox(panel, "Rainbow RGB", config.rainbow, function(v) config.rainbow = v end)
    api.CreateSlider(panel, "Hat Size", 15, 45, 22, function(v) config.radius = v / 10 end)
    api.CreateSlider(panel, "Transparency", 1, 8, 4, function(v) config.transparency = v / 10 end)
    api.CreateColorPreset(panel, "Hat Color", {
        api.Theme.Accent,
        Color3.fromRGB(0, 255, 180),
        Color3.fromRGB(255, 0, 120),
        Color3.fromRGB(255, 255, 255)
    }, function(c) config.color = c end)

    local localPlayer = game:GetService("Players").LocalPlayer
    local hat = Instance.new("Part")
    hat.Name = "HvH_ChinaHat"
    hat.Material = Enum.Material.Neon
    hat.Anchored = true
    hat.CanCollide = false
    hat.CanQuery = false
    hat.CastShadow = false

    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = "rbxassetid://1033714" -- Стандартный конус Roblox
    mesh.Parent = hat

    local renderConn = api.RunService.RenderStepped:Connect(function()
        local char = localPlayer and localPlayer.Character
        local head = char and char:FindFirstChild("Head")
        if not config.enabled or not head then
            hat.Parent = nil
            return
        end

        hat.Parent = api.Workspace
        hat.Transparency = config.transparency
        hat.Color = config.rainbow and Color3.fromHSV((os.clock() * 0.4) % 1, 1, 1) or config.color
        mesh.Scale = Vector3.new(config.radius, config.radius * 0.45, config.radius)
        hat.CFrame = head.CFrame * CFrame.new(0, 0.85, 0) * CFrame.Angles(0, os.clock() * 1.5, 0)
    end)

    api.RegisterCleanup(function()
        renderConn:Disconnect()
        hat:Destroy()
    end)
end
