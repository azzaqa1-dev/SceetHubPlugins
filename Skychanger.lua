return function(api)
    local pluginName = "Skychanger"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Skychanger")
    local panel = api.CreatePanel(tab, "SKY PRESETS", 250, 300)
    
    local skies = {
        ["Default"] = "",
        ["Anime Sky"] = "rbxassetid://1234567",
        ["Galaxy"] = "rbxassetid://7654321",
    }
    
    local function setSky(id)
        local sky = api.Lighting:FindFirstChildOfClass("Sky")
        if sky then
            if id == "" then
                sky.SkyboxBk = ""; sky.SkyboxDn = ""; sky.SkyboxFt = ""
                sky.SkyboxLf = ""; sky.SkyboxRt = ""; sky.SkyboxUp = ""
            else
                sky.SkyboxBk = id; sky.SkyboxDn = id; sky.SkyboxFt = id
                sky.SkyboxLf = id; sky.SkyboxRt = id; sky.SkyboxUp = id
            end
        end
    end

    for name, id in pairs(skies) do
        api.CreateButton(panel, name, function()
            setSky(id)
            api.SaveData(pluginName, {skyName = name})
        end)
    end

    api.onLoad = function(data)
        if data.skyName and skies[data.skyName] then setSky(skies[data.skyName]) end
    end
end