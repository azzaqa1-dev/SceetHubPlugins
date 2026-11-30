return function(api)
    local tab = api.CreateTab("Hitbox")
    local panel = api.CreatePanel(tab, "HITBOX EXPANDER", 250, 230)

    local config = {
        enabled = false,
        showVisual = true,
        size = 5,
        transparency = 0.7,
        color = api.Theme.Accent
    }

    local originalProps = {}
    local trackedHumanoids = {} -- Кэш всех найденных Humanoid в мире

    local Players = game:GetService("Players")
    local localPlayer = Players.LocalPlayer

    -- Функция сброса всех изменений к исходным значениям
    local function restoreAll()
        for part, props in pairs(originalProps) do
            if part and part.Parent then
                part.Size = props.Size
                part.Transparency = props.Transparency
                part.Color = props.Color
                part.Material = props.Material
                part.CanCollide = props.CanCollide
            end
        end
        table.clear(originalProps)
    end

    api.CreateCheckbox(panel, "Enable Expander", config.enabled, function(v)
        config.enabled = v
        if not v then
            restoreAll()
        end
    end)

    api.CreateCheckbox(panel, "Show Hitbox", config.showVisual, function(v) config.showVisual = v end)
    api.CreateSlider(panel, "Hitbox Size", 2, 25, config.size, function(v) config.size = v end)
    api.CreateSlider(panel, "Transparency", 0, 10, 7, function(v) config.transparency = v / 10 end)
    
    api.CreateColorPreset(panel, "Color", {
        api.Theme.Accent,
        Color3.fromRGB(255, 50, 50),
        Color3.fromRGB(0, 255, 0),
        Color3.fromRGB(255, 255, 255)
    }, function(c) config.color = c end)

    -- Универсальный поиск корневой части модели (даже для нестандартных ригов)
    local function getTargetPart(model, humanoid)
        return humanoid.RootPart 
            or model:FindFirstChild("HumanoidRootPart") 
            or model.PrimaryPart 
            or model:FindFirstChild("Torso") 
            or model:FindFirstChild("UpperTorso")
    end

    -- Регистрация нового Humanoid при появлении где угодно в Workspace
    local function registerHumanoid(descendant)
        if descendant:IsA("Humanoid") then
            trackedHumanoids[descendant] = true
        end
    end

    local function unregisterHumanoid(descendant)
        if descendant:IsA("Humanoid") then
            trackedHumanoids[descendant] = nil
        end
    end

    -- Первичное сканирование мира при запуске модуля
    for _, obj in ipairs(api.Workspace:GetDescendants()) do
        registerHumanoid(obj)
    end

    local addedConn = api.Workspace.DescendantAdded:Connect(registerHumanoid)
    local removedConn = api.Workspace.DescendantRemoving:Connect(unregisterHumanoid)

    -- Основной цикл применения хитбоксов по кэшу
    local renderConn = api.RunService.Heartbeat:Connect(function()
        if not config.enabled then return end

        for humanoid in pairs(trackedHumanoids) do
            local model = humanoid.Parent
            -- Пропускаем удаленные объекты и персонажа самого игрока
            if not model or (localPlayer and model == localPlayer.Character) then
                continue
            end

            local targetPart = getTargetPart(model, humanoid)
            if not targetPart then continue end

            if humanoid.Health > 0 then
                if not originalProps[targetPart] then
                    originalProps[targetPart] = {
                        Size = targetPart.Size,
                        Transparency = targetPart.Transparency,
                        Color = targetPart.Color,
                        Material = targetPart.Material,
                        CanCollide = targetPart.CanCollide
                    }
                end

                targetPart.Size = Vector3.new(config.size, config.size, config.size)
                targetPart.CanCollide = false

                if config.showVisual then
                    targetPart.Transparency = config.transparency
                    targetPart.Color = config.color
                    targetPart.Material = Enum.Material.Neon
                else
                    targetPart.Transparency = 1
                end
            elseif originalProps[targetPart] then
                -- Если NPC или игрок погиб, возвращаем стандартный размер до респавна
                local props = originalProps[targetPart]
                targetPart.Size = props.Size
                targetPart.Transparency = props.Transparency
                targetPart.Color = props.Color
                targetPart.Material = props.Material
                targetPart.CanCollide = props.CanCollide
                originalProps[targetPart] = nil
            end
        end
    end)

    -- Полная очистка при выгрузке модуля
    api.RegisterCleanup(function()
        renderConn:Disconnect()
        addedConn:Disconnect()
        removedConn:Disconnect()
        restoreAll()
        table.clear(trackedHumanoids)
    end)
end
