return function(api)
    local tab = api.CreateTab("FastReload")
    local panel = api.CreatePanel(tab, "FAST RELOAD", 250, 100)

    api.CreateCheckbox(panel, "Enable Fast Reload", false, function(v)
        if v then
            for _, tool in pairs(api.Player.Backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    -- Некоторые игры используют разные названия свойств
                    pcall(function() tool.ReloadTime = 0 end) 
                    pcall(function() tool.Configuration.ReloadTime.Value = 0 end)
                end
            end
            -- Также проверяем экипированный инструмент
            if api.Player.Character then
                local equipped = api.Player.Character:FindFirstChildOfClass("Tool")
                if equipped then
                    pcall(function() equipped.ReloadTime = 0 end)
                end
            end
        end
    end)
end