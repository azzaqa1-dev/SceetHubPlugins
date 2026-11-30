return function(api)
    local tab = api.CreateTab("Visuals")
    
    -- Три панели для удобной группировки: Фильтр целей, 2D ESP и Chams/World
    local targetPanel = api.CreatePanel(tab, "TARGET FILTER", 250, 230)
    local espPanel = api.CreatePanel(tab, "PLAYERS & NPC ESP", 250, 360)
    local chamsPanel = api.CreatePanel(tab, "CHAMS & WORLD", 250, 340)

    local config = {
        -- Фильтры выбора целей (кого вырисовывать)
        showEnemies = true,
        showTeammates = false,
        showNPCs = true,
        showLocal = false,

        -- Настройки 2D ESP
        espEnabled = false,
        espDistance = 1500, -- Дистанция отрисовки 2D элементов
        boxes = true,
        healthBar = true,
        healthText = true,
        names = true,
        weapon = true,
        distance = true,
        snaplines = false,
        
        enemyColor = Color3.fromRGB(255, 60, 60),
        teamColor = Color3.fromRGB(0, 200, 255),
        npcColor = Color3.fromRGB(255, 180, 0),
        textColor = Color3.fromRGB(255, 255, 255),

        -- Настройки Chams (Highlight)
        chamsEnabled = false,
        chamsDistance = 800, -- Отдельная дистанция для Chams
        chamsFillTrans = 0.5,
        chamsOutlineColor = Color3.fromRGB(255, 255, 255),

        -- Настройки World & Local
        customFov = false,
        fovValue = 90,
        fullbright = false,
        noFog = false
    }

    -- === ПАНЕЛЬ 1: ВЫБОР ЦЕЛЕЙ (TARGET FILTER) ===
    api.CreateCheckbox(targetPanel, "Draw Enemies", config.showEnemies, function(v) config.showEnemies = v end)
    api.CreateCheckbox(targetPanel, "Draw Teammates", config.showTeammates, function(v) config.showTeammates = v end)
    api.CreateCheckbox(targetPanel, "Draw NPCs / Bots", config.showNPCs, function(v) config.showNPCs = v end)
    api.CreateCheckbox(targetPanel, "Draw Local Player", config.showLocal, function(v) config.showLocal = v end)
    
    api.CreateColorPreset(targetPanel, "Enemy Color", {
        Color3.fromRGB(255, 60, 60),
        api.Theme.Accent,
        Color3.fromRGB(255, 0, 150),
        Color3.fromRGB(255, 255, 255)
    }, function(c) config.enemyColor = c end)

    -- === ПАНЕЛЬ 2: НАСТРОЙКИ 2D ESP И ДИСТАНЦИИ ===
    api.CreateCheckbox(espPanel, "Enable 2D ESP", config.espEnabled, function(v) config.espEnabled = v end)
    api.CreateSlider(espPanel, "ESP Max Distance", 50, 3000, config.espDistance, function(v) config.espDistance = v end)
    api.CreateCheckbox(espPanel, "Bounding Box", config.boxes, function(v) config.boxes = v end)
    api.CreateCheckbox(espPanel, "Health Bar", config.healthBar, function(v) config.healthBar = v end)
    api.CreateCheckbox(espPanel, "Health Number", config.healthText, function(v) config.healthText = v end)
    api.CreateCheckbox(espPanel, "Name / Type", config.names, function(v) config.names = v end)
    api.CreateCheckbox(espPanel, "Active Weapon", config.weapon, function(v) config.weapon = v end)
    api.CreateCheckbox(espPanel, "Distance (m)", config.distance, function(v) config.distance = v end)
    api.CreateCheckbox(espPanel, "Snaplines", config.snaplines, function(v) config.snaplines = v end)

    -- === ПАНЕЛЬ 3: CHAMS (С ОТДЕЛЬНОЙ ДИСТАНЦИЕЙ) & WORLD ===
    local Lighting = game:GetService("Lighting")
    local origLighting = {
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness,
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart
    }
    local origFov = api.Workspace.CurrentCamera and api.Workspace.CurrentCamera.FieldOfView or 70

    api.CreateCheckbox(chamsPanel, "Enable Chams", config.chamsEnabled, function(v) config.chamsEnabled = v end)
    api.CreateSlider(chamsPanel, "Chams Max Distance", 50, 3000, config.chamsDistance, function(v) config.chamsDistance = v end)
    api.CreateSlider(chamsPanel, "Chams Transparency", 0, 10, 5, function(v) config.chamsFillTrans = v / 10 end)
    
    api.CreateCheckbox(chamsPanel, "Override FOV", config.customFov, function(v)
        config.customFov = v
        if not v and api.Workspace.CurrentCamera then
            api.Workspace.CurrentCamera.FieldOfView = origFov
        end
    end)
    api.CreateSlider(chamsPanel, "Camera FOV", 70, 120, config.fovValue, function(v) config.fovValue = v end)
    api.CreateCheckbox(chamsPanel, "Fullbright", config.fullbright, function(v)
        config.fullbright = v
        if not v then
            Lighting.Ambient = origLighting.Ambient
            Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
            Lighting.Brightness = origLighting.Brightness
        end
    end)
    api.CreateCheckbox(chamsPanel, "Disable Fog", config.noFog, function(v)
        config.noFog = v
        if not v then
            Lighting.FogEnd = origLighting.FogEnd
            Lighting.FogStart = origLighting.FogStart
        end
    end)

    -- === КЭШИРОВАНИЕ И ПОИСК ВСЕХ СУЩНОСТЕЙ (ИГРОКИ + NPC) ===
    local Players = game:GetService("Players")
    local localPlayer = Players.LocalPlayer
    local trackedModels = {} -- [Model] = Humanoid
    local espCache = {}
    local chamsCache = {}

    local function createEspObjects()
        local obj = {
            boxOutline = api.Drawing.new("Square"),
            box = api.Drawing.new("Square"),
            hpBg = api.Drawing.new("Line"),
            hpBar = api.Drawing.new("Line"),
            hpText = api.Drawing.new("Text"),
            name = api.Drawing.new("Text"),
            weapon = api.Drawing.new("Text"),
            dist = api.Drawing.new("Text"),
            tracer = api.Drawing.new("Line")
        }

        obj.boxOutline.Thickness = 3
        obj.boxOutline.Filled = false
        obj.boxOutline.Color = Color3.new(0, 0, 0)

        obj.box.Thickness = 1
        obj.box.Filled = false

        obj.hpBg.Thickness = 4
        obj.hpBg.Color = Color3.new(0, 0, 0)
        obj.hpBar.Thickness = 2

        for _, txt in ipairs({obj.hpText, obj.name, obj.weapon, obj.dist}) do
            txt.Size = 12
            txt.Center = true
            txt.Outline = true
        end
        obj.name.Size = 13
        obj.tracer.Thickness = 1

        return obj
    end

    local function hideEsp(obj)
        for _, v in pairs(obj) do
            v.Visible = false
        end
    end

    local function cleanupModel(model)
        if espCache[model] then
            for _, v in pairs(espCache[model]) do v:Remove() end
            espCache[model] = nil
        end
        if chamsCache[model] then
            chamsCache[model]:Destroy()
            chamsCache[model] = nil
        end
        trackedModels[model] = nil
    end

    -- Отслеживание всех моделей с Humanoid в мире (включая ботов в Workspace)
    local function onDescendantAdded(desc)
        if desc:IsA("Humanoid") and desc.Parent and desc.Parent:IsA("Model") then
            trackedModels[desc.Parent] = desc
        end
    end

    local function onDescendantRemoving(desc)
        if desc:IsA("Model") and trackedModels[desc] then
            cleanupModel(desc)
        elseif desc:IsA("Humanoid") and desc.Parent and trackedModels[desc.Parent] then
            cleanupModel(desc.Parent)
        end
    end

    for _, obj in ipairs(api.Workspace:GetDescendants()) do
        onDescendantAdded(obj)
    end

    local descAddedConn = api.Workspace.DescendantAdded:Connect(onDescendantAdded)
    local descRemovingConn = api.Workspace.DescendantRemoving:Connect(onDescendantRemoving)

    -- Определение категории цели (Враг, Тиммейт, Бот или Сам игрок) и её цвета
    local function evaluateTarget(model)
        local player = Players:GetPlayerFromCharacter(model)
        
        if player then
            if player == localPlayer then
                return config.showLocal, config.teamColor, player.DisplayName
            end
            
            local isTeammate = (player.Team ~= nil and localPlayer.Team ~= nil and player.Team == localPlayer.Team)
            if isTeammate then
                return config.showTeammates, config.teamColor, player.DisplayName
            else
                return config.showEnemies, config.enemyColor, player.DisplayName
            end
        else
            -- Это NPC или бот из Workspace
            return config.showNPCs, config.npcColor, "[BOT] " .. model.Name
        end
    end

    local function updateChams(model, shouldShow, fillColor)
        local hl = chamsCache[model]
        if not shouldShow then
            if hl then
                hl:Destroy()
                chamsCache[model] = nil
            end
            return
        end

        if not hl or hl.Parent ~= model then
            if hl then hl:Destroy() end
            hl = Instance.new("Highlight")
            hl.Name = "HvH_Chams"
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = model
            chamsCache[model] = hl
        end

        hl.FillColor = fillColor
        hl.OutlineColor = config.chamsOutlineColor
        hl.FillTransparency = config.chamsFillTrans
        hl.OutlineTransparency = 0
    end

    -- Основной цикл рендеринга
    local renderConn = api.RunService.RenderStepped:Connect(function()
        local cam = api.Workspace.CurrentCamera
        if not cam then return end

        if config.customFov then cam.FieldOfView = config.fovValue end
        if config.fullbright then
            Lighting.Ambient = Color3.fromRGB(200, 200, 200)
            Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
            Lighting.Brightness = 2
        end
        if config.noFog then
            Lighting.FogEnd = 100000
            Lighting.FogStart = 100000
        end

        local screenBottomCenter = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)

        for model, hum in pairs(trackedModels) do
            if not model or not model.Parent then
                cleanupModel(model)
                continue
            end
            if not espCache[model] then
                espCache[model] = createEspObjects()
            end

            local obj = espCache[model]
            local hrp = hum.RootPart or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            local isAlive = hrp and hum.Health > 0

            if not isAlive then
                hideEsp(obj)
                updateChams(model, false)
                continue
            end

            -- Проверяем, выбрана ли эта категория целей игроком
            local isAllowedTarget, targetColor, displayName = evaluateTarget(model)
            if not isAllowedTarget then
                hideEsp(obj)
                updateChams(model, false)
                continue
            end

            -- Вычисляем дистанцию от камеры до цели
            local distanceStuds = (cam.CFrame.Position - hrp.Position).Magnitude

            -- 1. Обработка Chams с учетом своей дистанции (config.chamsDistance)
            local showChamsNow = config.chamsEnabled and (distanceStuds <= config.chamsDistance)
            updateChams(model, showChamsNow, targetColor)

            -- 2. Обработка 2D ESP с учетом своей дистанции (config.espDistance)
            if not config.espEnabled or distanceStuds > config.espDistance then
                hideEsp(obj)
                continue
            end

            local topPos, onTop = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
            local botPos, onBot = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.5, 0))

            if not onTop and not onBot then
                hideEsp(obj)
                continue
            end

            local height = math.abs(botPos.Y - topPos.Y)
            local width = height * 0.55
            local x = topPos.X - (width / 2)
            local y = topPos.Y

            -- Бокс
            if config.boxes then
                obj.boxOutline.Visible = true
                obj.boxOutline.Position = Vector2.new(x, y)
                obj.boxOutline.Size = Vector2.new(width, height)

                obj.box.Visible = true
                obj.box.Color = targetColor
                obj.box.Position = Vector2.new(x, y)
                obj.box.Size = Vector2.new(width, height)
            else
                obj.boxOutline.Visible = false
                obj.box.Visible = false
            end

            -- Полоска здоровья
            local hpPercent = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            if config.healthBar then
                local barX = x - 5
                local barBottom = y + height
                local fillTop = barBottom - (height * hpPercent)

                obj.hpBg.Visible = true
                obj.hpBg.From = Vector2.new(barX, y - 1)
                obj.hpBg.To = Vector2.new(barX, barBottom + 1)

                obj.hpBar.Visible = true
                obj.hpBar.From = Vector2.new(barX, fillTop)
                obj.hpBar.To = Vector2.new(barX, barBottom)
                obj.hpBar.Color = Color3.fromHSV(hpPercent * 0.33, 1, 1)

                if config.healthText and hpPercent < 1 then
                    obj.hpText.Visible = true
                    obj.hpText.Text = tostring(math.floor(hum.Health))
                    obj.hpText.Color = config.textColor
                    obj.hpText.Position = Vector2.new(barX - 10, fillTop - 6)
                else
                    obj.hpText.Visible = false
                end
            else
                obj.hpBg.Visible = false
                obj.hpBar.Visible = false
                obj.hpText.Visible = false
            end

            -- Имя
            if config.names then
                obj.name.Visible = true
                obj.name.Text = displayName
                obj.name.Color = config.textColor
                obj.name.Position = Vector2.new(x + (width / 2), y - 16)
            else
                obj.name.Visible = false
            end

            -- Оружие и дистанция
            local bottomOffset = y + height + 2
            if config.weapon then
                local tool = model:FindFirstChildOfClass("Tool")
                obj.weapon.Visible = true
                obj.weapon.Text = tool and tool.Name:upper() or "NONE"
                obj.weapon.Color = config.textColor
                obj.weapon.Position = Vector2.new(x + (width / 2), bottomOffset)
                bottomOffset = bottomOffset + 13
            else
                obj.weapon.Visible = false
            end

            if config.distance then
                obj.dist.Visible = true
                obj.dist.Text = math.floor(distanceStuds) .. "m"
                obj.dist.Color = Color3.fromRGB(180, 180, 180)
                obj.dist.Position = Vector2.new(x + (width / 2), bottomOffset)
            else
                obj.dist.Visible = false
            end

            -- Трассеры
            if config.snaplines then
                obj.tracer.Visible = true
                obj.tracer.Color = targetColor
                obj.tracer.From = screenBottomCenter
                obj.tracer.To = Vector2.new(x + (width / 2), y + height)
            else
                obj.tracer.Visible = false
            end
        end
    end)

    api.RegisterCleanup(function()
        renderConn:Disconnect()
        descAddedConn:Disconnect()
        descRemovingConn:Disconnect()
        for model in pairs(trackedModels) do
            cleanupModel(model)
        end
        if api.Workspace.CurrentCamera then
            api.Workspace.CurrentCamera.FieldOfView = origFov
        end
        Lighting.Ambient = origLighting.Ambient
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        Lighting.Brightness = origLighting.Brightness
        Lighting.FogEnd = origLighting.FogEnd
        Lighting.FogStart = origLighting.FogStart
    end)
end

