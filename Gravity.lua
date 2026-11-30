return function(api)
    local tab = api.CreateTab("Gravity")
    local panel = api.CreatePanel(tab, "GRAVITY CHANGER", 250, 100)
    local defaultGravity = api.Workspace.Gravity

    api.CreateSlider(panel, "Gravity Value", 0, 500, defaultGravity, function(v)
        api.Workspace.Gravity = v
    end)

    api.CreateButton(panel, "Reset Gravity", function()
        api.Workspace.Gravity = defaultGravity
    end)

    api.RegisterCleanup(function()
        api.Workspace.Gravity = defaultGravity
    end)
end