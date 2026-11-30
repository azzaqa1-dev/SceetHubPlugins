return function(api)
    local pluginName = "EnemyCounter"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Enemy Counter")
    local panel = api.CreatePanel(tab, "COUNTER", 250, 120)
    
    local config = { enabled = saved.enabled or false }
    local textLabel = api.Drawing.new("Text")
    textLabel.Size = 20
    textLabel.Color = api.Theme.Accent
    textLabel.Outline = true
    textLabel.Center = true
    textLabel.Visible = config.enabled

    local function updateLabel()
        if not config.enabled then textLabel.Visible = false return end
        textLabel.Visible = true
        
        local count = 0
        for _, obj in ipairs(api.Workspace:GetDescendants()) do
            if obj:IsA("Model") and not api.Players:GetPlayerFromCharacter(obj) then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then count = count + 1 end
            end
        end
        
        textLabel.Text = "Enemies: " .. count
        textLabel.Position = Vector2.new(api.Workspace.CurrentCamera.ViewportSize.X / 2, 100)
    end

    api.CreateCheckbox(panel, "Enable Counter", config.enabled, function(v)
        config.enabled = v
        updateLabel()
        api.SaveData(pluginName, config)
    end)

    api.RunService.RenderStepped:Connect(updateLabel)
    api.onLoad = function(data) config.enabled = data.enabled; updateLabel() end
    api.RegisterCleanup(function() textLabel:Remove() end)
end