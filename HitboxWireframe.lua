return function(api)
    local pluginName = "HitMatrix"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Hit Matrix")
    local panel = api.CreatePanel(tab, "HITBOX WIREFRAME", 250, 220)

    local config = {
        enabled = saved.enabled or false,
        lifeTime = saved.lifeTime or 1.5,
        lineThickness = saved.lineThickness or 0.04,
        fillTrans = saved.fillTrans or 0.75,
        color = saved.color or api.Theme.Accent
    }

    api.CreateCheckbox(panel, "Enable Hit Matrix", config.enabled, function(v) config.enabled = v; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Show Time (ms)", 300, 3000, config.lifeTime * 1000, function(v) config.lifeTime = v / 1000; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Fill Transparency", 3, 10, config.fillTrans * 10, function(v) config.fillTrans = v / 10; api.SaveData(pluginName, config) end)
    api.CreateColorPreset(panel, "Matrix Color", {api.Theme.Accent, Color3.fromRGB(0, 255, 180), Color3.fromRGB(255, 50, 100), Color3.fromRGB(255, 255, 255)}, function(c) config.color = c; api.SaveData(pluginName, config) end)

    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local localPlayer = game:GetService("Players").LocalPlayer
    local folder = Instance.new("Folder"); folder.Name = "HvH_HitMatrix"; folder.Parent = api.Workspace

    local function highlightPart(part)
        if not config.enabled or not part or not part:IsA("BasePart") then return end
        local ghost = Instance.new("Part")
        ghost.Size = part.Size; ghost.CFrame = part.CFrame; ghost.Material = Enum.Material.ForceField
        ghost.Color = config.color; ghost.Transparency = config.fillTrans; ghost.Anchored = true
        ghost.CanCollide = false; ghost.CanQuery = false; ghost.CastShadow = false; ghost.Parent = folder
        local box = Instance.new("SelectionBox"); box.Adornee = ghost; box.Color3 = config.color
        box.LineThickness = config.lineThickness; box.SurfaceTransparency = 1; box.Parent = ghost
        local info = TweenInfo.new(config.lifeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(ghost, info, {Transparency = 1}):Play()
        TweenService:Create(box, info, {Transparency = 1}):Play()
        task.delay(config.lifeTime + 0.05, function() if ghost then ghost:Destroy() end end)
    end

    local inputConn = UserInputService.InputBegan:Connect(function(input, gp)
        if gp or not config.enabled then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local cam = api.Workspace.CurrentCamera
            if not cam then return end
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {localPlayer and localPlayer.Character, cam, folder}
            local res = api.Workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 1500, params)
            if res and res.Instance then
                local model = res.Instance:FindFirstAncestorOfClass("Model")
                if model and model:FindFirstChildOfClass("Humanoid") then highlightPart(res.Instance) end
            end
        end
    end)

    api.onLoad = function(data) config = data end
    api.RegisterCleanup(function() inputConn:Disconnect(); folder:Destroy() end)
end