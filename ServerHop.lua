return function(api)
    local tab = api.CreateTab("ServerHop")
    local panel = api.CreatePanel(tab, "SERVER HOPPER", 250, 100)

    api.CreateButton(panel, "Hop to Random Server", function()
        api.Log("Searching for servers...")
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
        
        local success, response = pcall(function()
            return game:HttpGet(url)
        end)
        
        if success then
            local data = api.HttpService:JSONDecode(response) -- Предполагается, что HttpService доступен в API, иначе используем game:GetService("HttpService")
            local servers = data.data
            local validServers = {}
            
            for _, srv in ipairs(servers) do
                if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
                    table.insert(validServers, srv.id)
                end
            end
            
            if #validServers > 0 then
                local target = validServers[math.random(1, #validServers)]
                api.Log("Joining " .. target)
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, target, api.Player)
            else
                api.Log("No servers found!")
            end
        else
            api.Log("Failed to fetch servers.")
        end
    end)
end