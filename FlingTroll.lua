return function(api)
    local tab = api.CreateTab("FlingTroll")
    local panel = api.CreatePanel(tab, "FLING EXPLOIT", 250, 180)
    
    local spinEnabled = false
    local noclipEnabled = false
    local spinSpeed = 1000
    local bodyAngular = nil

    api.CreateCheckbox(panel, "Enable Noclip", false, function(v) noclipEnabled = v end)
    api.CreateCheckbox(panel, "Enable Spin (Fling)", false, function(v) spinEnabled = v end)
    api.CreateSlider(panel, "Spin Speed", 500, 5000, 1000, function(v) spinSpeed = v end)

    local connection = api.RunService.Heartbeat:Connect(function()
        local char = api.Player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        
        if hrp then
            -- Noclip
            if noclipEnabled then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end

            -- Spin & Fling
            if spinEnabled then
                if not bodyAngular then
                    bodyAngular = Instance.new("BodyAngularVelocity", hrp)
                    bodyAngular.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                end
                bodyAngular.AngularVelocity = Vector3.new(0, spinSpeed, 0) -- Крутим вокруг оси Y
            elseif bodyAngular then
                bodyAngular:Destroy()
                bodyAngular = nil
            end
        end
    end)

    api.RegisterCleanup(function()
        connection:Disconnect()
        if bodyAngular then bodyAngular:Destroy() end
        local char = api.Player.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end)
end