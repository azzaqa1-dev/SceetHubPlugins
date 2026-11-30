return function(api)
    local tab = api.CreateTab("Bullet Prediction")
    local panel = api.CreatePanel(tab, "BALLISTIC TRAJECTORY", 260, 180)

    local config = {
        enabled = false,
        gravity = 196.2, -- Стандартная гравитация Roblox
        bulletSpeed = 500, -- Скорость пули (настраивается под игру)
        color = api.Theme.Accent,
        maxDist = 1000
    }

    -- Создаем линию для отрисовки траектории
    local trajectoryLine = api.Drawing.new("Line")
    trajectoryLine.Thickness = 2
    trajectoryLine.Color = config.color
    trajectoryLine.Transparency = 0.5
    trajectoryLine.Visible = false

    api.CreateCheckbox(panel, "Enable Prediction", false, function(v)
        config.enabled = v
        if not v then trajectoryLine.Visible = false end
    end)

    api.CreateSlider(panel, "Bullet Speed", 100, 2000, 500, function(v)
        config.bulletSpeed = v
    end)

    api.CreateSlider(panel, "Gravity (Drop)", 50, 500, 196, function(v)
        config.gravity = v
    end)

    api.CreateColorPreset(panel, "Line Color", {api.Theme.Accent, Color3.new(0,1,0), Color3.new(1,1,0)}, function(c)
        config.color = c
        trajectoryLine.Color = c
    end)

    -- Основной цикл предсказания
    api.RunService.RenderStepped:Connect(function()
        if not config.enabled then return end
        
        local cam = api.Workspace.CurrentCamera
        local char = api.Player.Character
        if not cam or not char then return end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        if not hrp or not head then return end

        -- 1. Находим цель (ближайшего игрока или NPC в прицеле)
        local targetPart = nil
        local mouse = api.Player:GetMouse()
        if mouse and mouse.Target and mouse.Target.Parent then
            local model = mouse.Target:FindFirstAncestorOfClass("Model")
            if model and model:FindFirstChildOfClass("Humanoid") and model ~= char then
                targetPart = mouse.Target
            end
        end

        if not targetPart then
            -- Если мышь не на цели, ищем ближайшего врага
            local closestDist = math.huge
            for _, obj in ipairs(api.Workspace:GetDescendants()) do
                if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and obj ~= char then
                    local hum = obj:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        local part = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart")
                        if part then
                            local dist = (cam.CFrame.Position - part.Position).Magnitude
                            if dist < config.maxDist and dist < closestDist then
                                -- Проверяем, находится ли цель в поле зрения (близко к центру)
                                local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                                if onScreen then
                                    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                                    local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                                    if screenDist < 150 then -- Радиус поиска (в пикселях)
                                        closestDist = dist
                                        targetPart = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        if targetPart then
            -- 2. Рассчитываем траекторию с учетом гравитации
            local startPos = head.Position
            local targetPos = targetPart.Position
            local direction = (targetPos - startPos).Unit
            local distance = (targetPos - startPos).Magnitude
            
            -- Время полета пули
            local time = distance / config.bulletSpeed
            
            -- Учет падения (гравитация)
            local drop = 0.5 * config.gravity * (time ^ 2)
            
            -- Итоговая точка прицеливания
            local finalPos = targetPos + Vector3.new(0, drop, 0)
            
            -- 3. Отрисовка линии на экране
            local screenStart, _ = cam:WorldToViewportPoint(startPos)
            local screenEnd, onScreen = cam:WorldToViewportPoint(finalPos)
            
            if onScreen then
                trajectoryLine.From = Vector2.new(screenStart.X, screenStart.Y)
                trajectoryLine.To = Vector2.new(screenEnd.X, screenEnd.Y)
                trajectoryLine.Visible = true
            else
                trajectoryLine.Visible = false
            end
        else
            trajectoryLine.Visible = false
        end
    end)

    api.RegisterCleanup(function()
        trajectoryLine:Remove()
    end)
end