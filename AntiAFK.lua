return function(api)
    local tab = api.CreateTab("Anti-AFK")
    local panel = api.CreatePanel(tab, "AFK BYPASS", 250, 150)
    
    local mode = "Jump"
    api.CreateCheckbox(panel, "Enable Anti-AFK", true, function(v)
        if v then
            task.spawn(function()
                while task.wait(10) do
                    local vim = game:GetService("VirtualUser")
                    if mode == "Jump" then
                        vim:CaptureController()
                        vim:ClickButton2(Vector2.new())
                    elseif mode == "Camera" then
                        api.Workspace.CurrentCamera.CFrame = api.Workspace.CurrentCamera.CFrame * CFrame.Angles(0, 0.1, 0)
                    end
                end
            end)
        end
    end)
    -- Слайдер выбора метода
end