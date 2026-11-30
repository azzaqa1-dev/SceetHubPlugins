return function(api)
    local tab = api.CreateTab("Waypoint")
    local panel = api.CreatePanel(tab, "SAVE POSITION", 250, 100)
    local savedCFrame = nil

    api.CreateButton(panel, "Save Current Position", function()
        local char = api.Player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            savedCFrame = char.HumanoidRootPart.CFrame
            api.Log("Position Saved!")
        end
    end)

    api.CreateButton(panel, "Teleport Back", function()
        if savedCFrame then
            local char = api.Player.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = savedCFrame
                api.Log("Teleported back!")
            end
        end
    end)
end