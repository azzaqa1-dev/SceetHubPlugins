return function(api)
    local tab = api.CreateTab("PartFinder")
    local panel = api.CreatePanel(tab, "ITEM ESP", 250, 160)
    local enabled = false
    local targetName = "Coin"
    local highlights = {}

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -10, 0, 25)
    textBox.BackgroundColor3 = api.Theme.Background
    textBox.TextColor3 = api.Theme.Text
    textBox.Text = "Coin"
    textBox.Font = Enum.Font.Gotham
    textBox.TextSize = 12
    textBox.Parent = panel
    
    textBox.FocusLost:Connect(function() targetName = textBox.Text end)

    api.CreateCheckbox(panel, "Enable Item ESP", false, function(v) enabled = v end)

    local connection = api.RunService.Heartbeat:Connect(function()
        if not enabled then return end
        
        -- Очистка старых, если объект исчез
        for part, hl in pairs(highlights) do
            if not part.Parent then
                hl:Destroy()
                highlights[part] = nil
            end
        end

        for _, obj in pairs(api.Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name:lower():find(targetName:lower()) then
                if not highlights[obj] then
                    highlights[obj] = api.CreateHighlight(obj, Color3.fromRGB(255, 255, 0), Color3.fromRGB(255, 255, 0))
                end
            end
        end
    end)

    api.RegisterCleanup(function()
        connection:Disconnect()
        for _, hl in pairs(highlights) do hl:Destroy() end
    end)
end