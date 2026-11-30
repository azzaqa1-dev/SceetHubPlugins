return function(api)
    local pluginName = "AntiAFK"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Anti-AFK")
    local panel = api.CreatePanel(tab, "AFK BYPASS", 250, 150)
    
    local config = { enabled = saved.enabled or false }
    local running = false

    local function afkLoop()
        if running then return end
        running = true
        task.spawn(function()
            while config.enabled do
                local vim = game:GetService("VirtualUser")
                pcall(function()
                    vim:CaptureController()
                    vim:ClickButton2(Vector2.new())
                end)
                task.wait(10)
            end
            running = false
        end)
    end

    api.CreateCheckbox(panel, "Enable Anti-AFK", config.enabled, function(v)
        config.enabled = v
        if v then afkLoop() end
        api.SaveData(pluginName, config)
    end)

    api.onLoad = function(data) config.enabled = data.enabled; if config.enabled then afkLoop() end end
    api.RegisterCleanup(function() config.enabled = false end)
end