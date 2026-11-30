return function(api)
    local tab = api.CreateTab("Hitmarkers")
    
    local soundPanel = api.CreatePanel(tab, "SHOT SOUND", 250, 285)
    local visualPanel = api.CreatePanel(tab, "CLICK MARKER & LINE", 250, 285)


    local config = {
        -- Звук при каждом клике
        soundEnabled = true,
        soundId = "rbxassetid://77082587278347",
        volume = 2.0,
        duration = 0.22,
        rapidFire = true, -- Проигрывать звук при зажатой ЛКМ (автомат)
        fireRate = 0.11,  -- Скорострельность при зажатии (сек)

        -- Визуал при попадании в любой объект
        markerEnabled = true,
        showLine = true,
        showDots = true,
        dotRadius = 3,
        lifeTime = 0.35,
        color = api.Theme.Accent
    }

    local soundsList = {
        {name = "Hit (Default)", id = "rbxassetid://77082587278347"},
        {name = "Khrum (Crunch)", id = "rbxassetid://136650469995272"},
        {name = "Neverlose Style", id = "rbxassetid://139452805868562"},
        {name = "Osu!", id = "rbxassetid://123941247147792"},
        {name = "Jet", id = "rbxassetid://97113622160405"}
    }

    -- Предзагрузка звуков без задержек
    task.spawn(function()
        local ContentProvider = game:GetService("ContentProvider")
        local preloadObjs = {}
        for _, s in ipairs(soundsList) do
            local snd = Instance.new("Sound")
            snd.SoundId = s.id
            table.insert(preloadObjs, snd)
        end
        pcall(function() ContentProvider:PreloadAsync(preloadObjs) end)
        for _, obj in ipairs(preloadObjs) do obj:Destroy() end
    end)

    -- === ПАНЕЛЬ 1: ЗВУК ПРИ КЛИКЕ ===
    api.CreateCheckbox(soundPanel, "Enable Click Sound", config.soundEnabled, function(v) config.soundEnabled = v end)
    api.CreateCheckbox(soundPanel, "Hold LMB (Auto Fire)", config.rapidFire, function(v) config.rapidFire = v end)
    api.CreateSlider(soundPanel, "Volume", 1, 50, 20, function(v) config.volume = v / 10 end)
    api.CreateSlider(soundPanel, "Cut Length (ms)", 50, 600, 220, function(v) config.duration = v / 1000 end)

    for _, item in ipairs(soundsList) do
        api.CreateCheckbox(soundPanel, item.name, config.soundId == item.id, function(v)
            if v then config.soundId = item.id end
        end)
    end

    -- === ПАНЕЛЬ 2: ЛИНИЯ И МАРКЕР ПО ОБЪЕКТУ ===
    api.CreateCheckbox(visualPanel, "Enable Hit Visuals", config.markerEnabled, function(v) config.markerEnabled = v end)
    api.CreateCheckbox(visualPanel, "Bullet Line (Tracer)", config.showLine, function(v) config.showLine = v end)
    api.CreateCheckbox(visualPanel, "Neon Point Marker", config.showDots, function(v) config.showDots = v end)
    api.CreateSlider(visualPanel, "Dot Size", 2, 10, 3, function(v) config.dotRadius = v end)
    api.CreateSlider(visualPanel, "Fade Time (ms)", 150, 1000, 350, function(v) config.lifeTime = v / 1000 end)
    api.CreateColorPreset(visualPanel, "Neon Color", {
        api.Theme.Accent,
        Color3.fromRGB(0, 255, 180),
        Color3.fromRGB(255, 50, 100),
        Color3.fromRGB(0, 200, 255),
        Color3.fromRGB(255, 255, 255)
    }, function(c) config.color = c end)
    local Players = game:GetService("Players")
    local SoundService = game:GetService("SoundService")
    local UserInputService = game:GetService("UserInputService")
    local localPlayer = Players.LocalPlayer

    local activeEffects = {}
    local isMouseDown = false
    local lastShotTime = 0

    local function playClickSound()
        if not config.soundEnabled then return end
        local snd = Instance.new("Sound")
        snd.SoundId = config.soundId
        snd.Volume = config.volume
        snd.Parent = SoundService
        snd:Play()

        task.delay(config.duration, function()
            if snd and snd.Parent then
                snd:Stop()
                snd:Destroy()
            end
        end)
    end

    -- Выстрел: звук + проверка попадания в любой объект в мире
    local function fireShot()
        playClickSound()
        if not config.markerEnabled then return end

        local cam = api.Workspace.CurrentCamera
        if not cam then return end

        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {localPlayer and localPlayer.Character, cam}

        -- Пускаем луч из центра камеры вперед на 1500 студов
        local result = api.Workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 1500, params)
        if not result then return end -- Если выстрел в пустое небо, маркер не ставим

        local effect = {
            hitPos = result.Position,
            startTime = os.clock(),
            line = nil,
            glow = nil,
            dot = nil
        }

        if config.showLine then
            local line = api.Drawing.new("Line")
            line.Thickness = 2
            line.Color = config.color
            line.Transparency = 1
            line.Visible = true
            effect.line = line
        end

        if config.showDots then
            local glow = api.Drawing.new("Circle")
            glow.Filled = true
            glow.Color = config.color
            glow.Transparency = 0.45
            glow.Radius = config.dotRadius * 2.5
            glow.Visible = true
            effect.glow = glow

            local dot = api.Drawing.new("Circle")
            dot.Filled = true
            dot.Color = Color3.new(1, 1, 1)
            dot.Transparency = 1
            dot.Radius = config.dotRadius
            dot.Visible = true
            effect.dot = dot
        end

        table.insert(activeEffects, effect)
    end

    local inputBeganConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isMouseDown = true
            lastShotTime = os.clock()
            fireShot()
        end
    end)

    local inputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isMouseDown = false
        end
    end)

    -- Цикл зажатия ЛКМ и анимации затухания линий/точек
    local renderConn = api.RunService.RenderStepped:Connect(function()
        local now = os.clock()

        if isMouseDown and config.rapidFire and (now - lastShotTime >= config.fireRate) then
            lastShotTime = now
            fireShot()
        end

        if #activeEffects == 0 then return end
        local cam = api.Workspace.CurrentCamera
        if not cam then return end

        local screenCenter = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

        for i = #activeEffects, 1, -1 do
            local eff = activeEffects[i]
            local alpha = (now - eff.startTime) / config.lifeTime

            if alpha >= 1 then
                if eff.line then eff.line:Remove() end
                if eff.glow then eff.glow:Remove() end
                if eff.dot then eff.dot:Remove() end
                table.remove(activeEffects, i)
            else
                local screenPos, onScreen = cam:WorldToViewportPoint(eff.hitPos)
                local fade = 1 - alpha

                if not onScreen then
                    if eff.line then eff.line.Visible = false end
                    if eff.glow then eff.glow.Visible = false end
                    if eff.dot then eff.dot.Visible = false end
                else
                    local target2D = Vector2.new(screenPos.X, screenPos.Y)

                    if eff.line then
                        eff.line.Visible = true
                        eff.line.From = screenCenter
                        eff.line.To = target2D
                        eff.line.Transparency = fade
                    end

                    if eff.glow and eff.dot then
                        eff.glow.Visible = true
                        eff.glow.Position = target2D
                        eff.glow.Transparency = 0.45 * fade
                        eff.glow.Radius = (config.dotRadius * 2.5) * (1 + alpha * 0.6)

                        eff.dot.Visible = true
                        eff.dot.Position = target2D
                        eff.dot.Transparency = fade
                        eff.dot.Color = (alpha < 0.25) and Color3.new(1, 1, 1) or config.color
                    end
                end
            end
        end
    end)

    api.RegisterCleanup(function()
        renderConn:Disconnect()
        inputBeganConn:Disconnect()
        inputEndedConn:Disconnect()
        for _, eff in ipairs(activeEffects) do
            if eff.line then eff.line:Remove() end
            if eff.glow then eff.glow:Remove() end
            if eff.dot then eff.dot:Remove() end
        end
        table.clear(activeEffects)
    end)
end
