return function(api)
    local tab = api.CreateTab("Kill Feed")
    local panel = api.CreatePanel(tab, "KILLFEED SETTINGS", 250, 150)
    
    local enabled = true
    local style = "CS:GO"
    api.CreateCheckbox(panel, "Enable Kill Feed", true, function(v) enabled = v end)
    
    local feedFrame = Instance.new("Frame")
    feedFrame.Size = UDim2.new(0, 300, 0, 200)
    feedFrame.Position = UDim2.new(1, -310, 0, 50)
    feedFrame.BackgroundTransparency = 1
    feedFrame.Parent = api.Player.PlayerGui:FindFirstChildOfClass("ScreenGui")
    
    local list = Instance.new("UIListLayout", feedFrame)
    list.VerticalAlignment = Enum.VerticalAlignment.Top
    list.HorizontalAlignment = Enum.HorizontalAlignment.Right
    
    -- Пример добавления записи (вызывать при убийстве)
    local function addKill(killer, victim, weapon)
        if not enabled then return end
        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 0, 20)
        text.BackgroundTransparency = 1
        text.TextColor3 = Color3.new(1,1,1)
        text.Font = Enum.Font.Code
        text.Text = killer .. " [" .. weapon .. "] " .. victim
        text.Parent = feedFrame
        task.delay(5, function() text:Destroy() end)
    end
    
    api.State.addKill = addKill -- Экспорт для других плагинов
    api.RegisterCleanup(function() feedFrame:Destroy() end)
end