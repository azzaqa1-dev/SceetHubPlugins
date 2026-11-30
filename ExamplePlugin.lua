return function(api)
    local tab = api.CreateTab("ExamplePlugin")
    api.CreateButton(api.CreatePanel(tab, "TEST", 250, 60), "Click!", function() print("OK") end)
end