return function(api)
    local pluginName = "Hats"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Hats")
    local panel = api.CreatePanel(tab, "COSMETICS", 250, 300)
    
    local hats = {}
    local function createHat(name, meshId, offset, scale, color)
        local p = Instance.new("Part")
        p.Size = Vector3.new(1,1,1); p.Transparency = 0.5
        p.Material = Enum.Material.Neon; p.Color = color
        p.CanCollide = false; p.Anchored = true
        local m = Instance.new("SpecialMesh", p)
        m.MeshId = meshId; m.Scale = scale
        hats[name] = {part = p, offset = offset, enabled = saved[name] or false}
    end
    
    createHat("China Hat", "rbxassetid://1033714", Vector3.new(0,1,0), Vector3.new(2,2,2), api.Theme.Accent)
    createHat("Halo", "", Vector3.new(0,1.5,0), Vector3.new(1.5,0.2,1.5), Color3.new(1,1,0.5))
    
    for name, data in pairs(hats) do
        api.CreateCheckbox(panel, name, data.enabled, function(v)
            data.enabled = v
            if not v then data.part.Parent = nil end
            saved[name] = v
            api.SaveData(pluginName, saved)
        end)
    end
    
    api.RunService.RenderStepped:Connect(function()
        local char = api.Player.Character
        local head = char and char:FindFirstChild("Head")
        if not head then return end
        for _, data in pairs(hats) do
            if data.enabled then
                data.part.Parent = api.Workspace
                data.part.CFrame = head.CFrame * CFrame.new(data.offset)
            end
        end
    end)

    api.onLoad = function(data)
        for name, data2 in pairs(hats) do
            data2.enabled = data[name] or false
        end
    end
end