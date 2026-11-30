return function(api)
    local tab = api.CreateTab("Hitbox Visualizer")
    local panel = api.CreatePanel(tab, "HITBOXES", 250, 100)
    
    local enabled = false
    local color = api.Theme.Accent
    local boxes = {}

    api.CreateCheckbox(panel, "Enable Visualizer", false, function(v)
        enabled = v
        if not v then
            for _, box in pairs(boxes) do box:Destroy() end
            table.clear(boxes)
        end
    end)
    
    api.CreateColorPreset(panel, "Hitbox Color", {api.Theme.Accent, Color3.new(0,1,0)}, function(c) color = c end)

    api.RunService.RenderStepped:Connect(function()
        if not enabled then return end
        
        local currentChars = {}
        
        -- Игроки и NPC
        for _, obj in ipairs(api.Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and not obj:FindFirstChild("HitboxVisual") then
                local hrp = obj:FindFirstChild("HumanoidRootPart")
                if hrp then
                    currentChars[obj] = true
                    if not boxes[obj] then
                        local b = Instance.new("BoxHandleAdornment")
                        b.Name = "HitboxVisual"
                        b.Adornee = hrp
                        b.Size = hrp.Size
                        b.Color3 = color
                        b.Transparency = 0.5
                        b.AlwaysOnTop = true
                        b.ZIndex = 10
                        b.Parent = api.Workspace
                        boxes[obj] = b
                    else
                        boxes[obj].Adornee = hrp
                        boxes[obj].Size = hrp.Size
                        boxes[obj].Color3 = color
                    end
                end
            end
        end
        
        -- Удаляем боксы умерших или исчезнувших
        for char, box in pairs(boxes) do
            if not currentChars[char] or not char.Parent then
                box:Destroy()
                boxes[char] = nil
            end
        end
    end)

    api.RegisterCleanup(function()
        for _, box in pairs(boxes) do box:Destroy() end
    end)
end