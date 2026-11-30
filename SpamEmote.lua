return function(api)
    local tab = api.CreateTab("Emotes")
    local panel = api.CreatePanel(tab, "EMOTE SPAMMER", 250, 160)
    local enabled = false
    local animId = "rbxassetid://507771019" -- Default dance
    
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -10, 0, 25)
    textBox.BackgroundColor3 = api.Theme.Background
    textBox.TextColor3 = api.Theme.Text
    textBox.Text = animId
    textBox.Font = Enum.Font.Gotham
    textBox.TextSize = 12
    textBox.Parent = panel

    api.CreateCheckbox(panel, "Spam Animation", false, function(v) enabled = v end)

    task.spawn(function()
        while true do
            task.wait(0.5)
            if enabled then
                local char = api.Player.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        pcall(function()
                            local anim = Instance.new("Animation")
                            anim.AnimationId = textBox.Text
                            local track = hum:LoadAnimation(anim)
                            track:Play()
                            task.delay(2, function() track:Stop() end)
                        end)
                    end
                end
            end
        end
    end)
end