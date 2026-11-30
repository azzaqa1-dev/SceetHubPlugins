return function(api)
    local pluginName = "HitboxVisualizer"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Hitbox Visualizer")
    local panel = api.CreatePanel(tab, "HITBOXES", 250, 100)
    
    local config = { enabled = saved.enabled or false, color = saved.color or api.Theme.Accent }
    local boxes = {}

    local function clearBoxes()
        for _, box in pairs(boxes) do box:Destroy() end
        table.clear(boxes)
    end

    api.CreateCheckbox(panel, "Enable Visualizer", config.enabled, function(v)
        config.enabled = v
        if not v then clearBoxes() end
        api.SaveData(pluginName, config)
    end)
    
    api.CreateColorPreset(panel, "Hitbox Color", {api.Theme.Accent, Color3.new(0,1,0)}, function(c)
        config.color = c
        for _, box in pairs(boxes) do box.Color3 = c end
        api.SaveData(pluginName, config)
    end)

    api.RunService.RenderStepped:Connect(function()
        if not config.enabled then return end
        local currentChars = {}
        for _, obj in ipairs(api.Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
                local hrp = obj:FindFirstChild("HumanoidRootPart")
                if hrp then
                    currentChars[obj] = true
                    if not boxes[obj] then
                        local b = Instance.new("BoxHandleAdornment")
                        b.Adornee = hrp; b.Size = hrp.Size; b.Color3 = config.color
                        b.Transparency = 0.5; b.AlwaysOnTop = true; b.ZIndex = 10
                        b.Parent = api.Workspace
                        boxes[obj] = b
                    else
                        boxes[obj].Adornee = hrp; boxes[obj].Size = hrp.Size; boxes[obj].Color3 = config.color
                    end
                end
            end
        end
        for char, box in pairs(boxes) do
            if not currentChars[char] or not char.Parent then box:Destroy(); boxes[char] = nil end
        end
    end)

    api.onLoad = function(data) config.enabled = data.enabled; config.color = data.color end
    api.RegisterCleanup(clearBoxes)
end