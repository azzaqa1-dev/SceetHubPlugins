return function(api)
    local tab = api.CreateTab("Anti-Lag")
    local panel = api.CreatePanel(tab, "CLEANER", 250, 120)
    
    local function Clean()
        local count = 0
        for _, obj in ipairs(api.Workspace:GetDescendants()) do
            if obj.Name == "Debris" or obj.Name == "Effect" or obj.Name == "Sound" then
                if obj:IsA("BasePart") or obj:IsA("Sound") then
                    obj:Destroy()
                    count = count + 1
                end
            end
        end
        return count
    end

    api.CreateButton(panel, "Clean Now", function()
        local removed = Clean()
        api.Log("Removed " .. removed .. " junk objects.")
    end)
end