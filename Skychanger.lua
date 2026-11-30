return function(api)
    local tab = api.CreateTab("Skychanger")
    local panel = api.CreatePanel(tab, "SKY PRESETS", 250, 300)
    
    local skies = {
        ["Default"] = "",
        ["Anime Sky"] = "rbxassetid://1234567", -- Вставь ID
        ["Galaxy"] = "rbxassetid://7654321",    -- Вставь ID
    }
    
    for name, id in pairs(skies) do
        api.CreateButton(panel, name, function()
            local sky = api.Lighting:FindFirstChild("Sky")
            if sky then
                if id == "" then
                    sky.Parent = game:GetService("Lighting")
                    -- Восстановление дефолта...
                else
                    sky.SkyboxBk = id; sky.SkyboxDn = id; sky.SkyboxFt = id; sky.SkyboxLf = id; sky.SkyboxRt = id; sky.SkyboxUp = id
                end
            end
        end)
    end
end