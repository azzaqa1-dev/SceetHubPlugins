return function(api)
    local tab = api.CreateTab("Orbit")
    local panel = api.CreatePanel(tab, "ORBIT TARGET", 250, 120)
    local enabled = false
    local speed = 5
    local distance = 10
    local angle = 0

    api.CreateCheckbox(panel, "Enable Orbit", false, function(v) enabled = v end)
    api.CreateSlider(panel, "Orbit Speed", 1, 20, 5, function(v) speed = v end)
    api.CreateSlider(panel, "Orbit Distance", 5, 50, 10, function(v) distance = v end)

    local connection = api.RunService.Heartbeat:Connect(function()
        if not enabled then return end
        local char = api.Player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local targetPart = nil
        local zombies = api.Workspace:FindFirstChild("ZY_Zombies")
        
        if zombies and #zombies:GetChildren() > 0 then
            targetPart = zombies:GetChildren()[1]:FindFirstChild("HumanoidRootPart")
        else
            for _, plr in ipairs(api.Players:GetPlayers()) do
                if plr ~= api.Player and plr.Character then
                    targetPart = plr.Character:FindFirstChild("HumanoidRootPart")
                    break
                end
            end
        end

        if targetPart then
            angle = angle + (speed * 0.1)
            local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
            hrp.CFrame = CFrame.new(targetPart.Position + offset, targetPart.Position)
        end
    end)

    api.RegisterCleanup(function() connection:Disconnect() end)
end