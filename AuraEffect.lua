return function(api)
    local tab = api.CreateTab("Aura Effect")
    local panel = api.CreatePanel(tab, "AURA", 250, 150)
    
    local enabled = false
    local color = api.Theme.Accent
    local auraPart = nil

    api.CreateCheckbox(panel, "Enable Aura", false, function(v)
        enabled = v
        if v and api.Player.Character then
            if not auraPart then
                auraPart = Instance.new("Part")
                auraPart.Size = Vector3.new(4, 4, 4)
                auraPart.Shape = Enum.PartType.Ball
                auraPart.Material = Enum.Material.Neon
                auraPart.Transparency = 0.5
                auraPart.CanCollide = false
                auraPart.Parent = api.Workspace
            end
        elseif auraPart then
            auraPart:Destroy()
            auraPart = nil
        end
    end)
    
    api.CreateColorPreset(panel, "Aura Color", {api.Theme.Accent, Color3.new(0,1,0), Color3.new(1,1,0)}, function(c) color = c end)

    api.RunService.RenderStepped:Connect(function()
        if enabled and auraPart and api.Player.Character then
            local hrp = api.Player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                auraPart.CFrame = hrp.CFrame
                auraPart.Color = color
            end
        end
    end)

    api.RegisterCleanup(function()
        if auraPart then auraPart:Destroy() end
    end)
end