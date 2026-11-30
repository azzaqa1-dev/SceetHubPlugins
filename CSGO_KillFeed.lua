return function(api)
    local pluginName = "KillFeed"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Kill Feed")
    local panel = api.CreatePanel(tab, "KILLFEED SETTINGS", 250, 150)
    
    local config = { enabled = saved.enabled ~= false }
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "SCEEThub_KillFeed"
    gui.ResetOnSpawn = false
    gui.Parent = api.Player.PlayerGui

    local feedFrame = Instance.new("Frame")
    feedFrame.Size = UDim2.new(0, 300, 0, 200)
    feedFrame.Position = UDim2.new(1, -310, 0, 50)
    feedFrame.BackgroundTransparency = 1
    feedFrame.Parent = gui
    
    local list = Instance.new("UIListLayout", feedFrame)
    list.VerticalAlignment = Enum.VerticalAlignment.Top
    list.HorizontalAlignment = Enum.HorizontalAlignment.Right
    
    local function addKill(killer, victim, weapon)
        if not config.enabled then return end
        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 0, 20)
        text.BackgroundTransparency = 1
        text.TextColor3 = Color3.new(1,1,1)
        text.Font = Enum.Font.Code
        text.Text = killer .. " [" .. weapon .. "] " .. victim
        text.Parent = feedFrame
        task.delay(5, function() text:Destroy() end)
    end
    
    api.State.addKill = addKill

    api.CreateCheckbox(panel, "Enable Kill Feed", config.enabled, function(v)
        config.enabled = v; api.SaveData(pluginName, config)
    end)

    api.onLoad = function(data) config.enabled = data.enabled end
    api.RegisterCleanup(function() if gui then gui:Destroy() end end)
end