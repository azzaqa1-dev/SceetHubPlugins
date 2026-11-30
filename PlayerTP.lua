return function(api)
    local tab = api.CreateTab("PlayerTP")
    local panel = api.CreatePanel(tab, "TELEPORT TO PLAYER", 250, 150)
    
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -10, 0, 25)
    textBox.BackgroundColor3 = api.Theme.Background
    textBox.TextColor3 = api.Theme.Text
    textBox.PlaceholderText = "Enter player name..."
    textBox.Font = Enum.Font.Gotham
    textBox.TextSize = 12
    textBox.Parent = panel

    api.CreateButton(panel, "Teleport", function()
        local targetName = textBox.Text:lower()
        local char = api.Player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        for _, plr in ipairs(api.Players:GetPlayers()) do
            if plr ~= api.Player and plr.Name:lower():find(targetName) then
                if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    hrp.CFrame = plr.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
                    api.Log("Teleported to: " .. plr.Name)
                    break
                end
            end
        end
    end)
end