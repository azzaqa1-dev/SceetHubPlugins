return function(api)
    local tab = api.CreateTab("Script Launcher")
    local panel = api.CreatePanel(tab, "USEFUL SCRIPTS", 260, 200)

    -- Список скриптов (Имя = Ссылка на Raw)
    local scripts = {
        ["Infinite Yield (Admin)"] = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source",
        ["Owl Hub (Universal)"] = "https://raw.githubusercontent.com/CriShoux/OwlHub/master/OwlHub.txt",
        -- Сюда можно добавить другие, например Dark Dex или Hydroxide
    }

    for name, url in pairs(scripts) do
        api.CreateButton(panel, "Load: " .. name, function()
            api.Log("Loading " .. name .. "...")
            
            -- Используем pcall, чтобы ошибка одного скрипта не сломала ХУД
            local success, err = pcall(function()
                loadstring(game:HttpGet(url))()
            end)
            
            if not success then
                api.Log("Failed to load " .. name .. ": " .. tostring(err))
            end
        end)
    end
end