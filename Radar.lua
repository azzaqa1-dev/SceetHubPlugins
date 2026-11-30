return function(api)
    local tab = api.CreateTab("Radar")
    local panel = api.CreatePanel(tab, "RADAR & MINIMAP", 250, 200)
    local enabled = false
    api.CreateCheckbox(panel, "Enable Radar", false, function(v) enabled = v end)
    
    local radarFrame = Instance.new("Frame")
    radarFrame.Size = UDim2.new(0, 150, 0, 150)
    radarFrame.Position = UDim2.new(0, 20, 1, -170)
    radarFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    radarFrame.BackgroundTransparency = 0.5
    radarFrame.Parent = api.Player.PlayerGui:FindFirstChildOfClass("ScreenGui") or api.Player.PlayerGui
    Instance.new("UIStroke", radarFrame).Color = api.Theme.Accent

    api.RunService.RenderStepped:Connect(function()
        radarFrame.Visible = enabled
        if not enabled then return end
        for _, p in ipairs(api.Players:GetPlayers()) do
            if p ~= api.Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                -- Упрощенная логика: точки на радаре относительно игрока
            end
        end
    end)
    api.RegisterCleanup(function() radarFrame:Destroy() end)
end