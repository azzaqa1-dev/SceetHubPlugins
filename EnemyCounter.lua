return function(api)
    local tab = api.CreateTab("Enemy Counter")
    local panel = api.CreatePanel(tab, "COUNTER", 250, 120)
    
    local enabled = false
    local textLabel = Drawing.new("Text")
    textLabel.Size = 20
    textLabel.Color = api.Theme.Accent
    textLabel.Outline = true
    textLabel.Center = true
    textLabel.Visible = false
    textLabel.Position = Vector2.new(api.Workspace.CurrentCamera.ViewportSize.X / 2, 100)

    api.CreateCheckbox(panel, "Enable Counter", false, function(v)
        enabled = v
        textLabel.Visible = v
    end)

    api.RunService.RenderStepped:Connect(function()
        if not enabled then return end
        
        local count = 0
        for _, obj in ipairs(api.Workspace:GetDescendants()) do
            if obj:IsA("Model") and not api.Players:GetPlayerFromCharacter(obj) then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    count = count + 1
                end
            end
        end
        
        textLabel.Text = "Enemies: " .. count
        textLabel.Position = Vector2.new(api.Workspace.CurrentCamera.ViewportSize.X / 2, 100)
    end)

    api.RegisterCleanup(function() textLabel:Remove() end)
end