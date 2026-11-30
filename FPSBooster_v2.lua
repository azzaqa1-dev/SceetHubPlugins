return function(api)
    local tab = api.CreateTab("FPS Boost")
    local panel = api.CreatePanel(tab, "OPTIMIZATION", 320, 480)

    local Lighting = api.Lighting
    local Workspace = api.Workspace
    local RunService = api.RunService
    local Players = api.Players
    local LocalPlayer = api.Player

    local autoCleanEnabled = false
    local antiLagLoopEnabled = false
    local hideOtherPlayers = false
    local lowGraphicsEnabled = false
    local connection = nil

    -- Проверка, относится ли объект к персонажу игрока
    local function IsCharacterPart(obj)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character and obj:IsDescendantOf(plr.Character) then
                return true
            end
        end
        return false
    end

    -- 1. Базовая очистка эффектов и теней
    local function CleanEnvironment()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Trail") or v:IsA("Beam") then
                v.Enabled = false
            elseif v:IsA("Explosion") then
                v:Destroy()
            end
        end
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        api.Log("Environment Cleaned (Particles, Beams, Shadows Off)")
    end

    -- 2. Режим "Картошка" (SmoothPlastic + удаление текстур)
    local function ApplyPotatoGraphics()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if not IsCharacterPart(v) then
                if v:IsA("BasePart") then
                    v.Material = Enum.Material.SmoothPlastic
                    v.CastShadow = false
                    v.Reflectance = 0
                elseif v:IsA("Decal") or v:IsA("Texture") or v:IsA("SurfaceAppearance") then
                    v:Destroy()
                elseif v:IsA("MeshPart") then
                    v.TextureID = ""
                end
            end
        end
        for _, eff in ipairs(Lighting:GetChildren()) do
            if eff:IsA("PostEffect") or eff:IsA("Atmosphere") or eff:IsA("Clouds") then
                eff.Enabled = false
            end
        end
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        api.Log("Potato Graphics Applied (SmoothPlastic + No Textures)")
    end

    -- 3. Упрощение воды и рельефа (Terrain)
    local function OptimizeTerrain()
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0
            terrain.Decoration = false
            api.Log("Terrain & Water Optimized")
        end
    end

    -- 4. Удаление мелкого мусора и незакрепленных деталей
    local function DestroyFallenAndDebris()
        local count = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v.Anchored and not IsCharacterPart(v) then
                v:Destroy()
                count = count + 1
            end
        end
        api.Log("Destroyed " .. tostring(count) .. " Unanchored Parts")
    end

    -- 5. Скрытие аксессуаров и одежды других игроков (помогает на забитых серверах)
    local function StripPlayerAccessories()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, item in ipairs(plr.Character:GetChildren()) do
                    if item:IsA("Accessory") or item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("CharacterMesh") then
                        item:Destroy()
                    end
                end
            end
        end
        api.Log("Stripped Accessories from Other Players")
    end

    -- 6. Очистка кэша звуков и мусора памяти
    local function ClearMemoryAndSounds()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("Sound") and not v.IsPlaying then
                v:Destroy()
            end
        end
        collectgarbage("collect")
        api.Log("Memory & Idle Sounds Cleared")
    end

    -- 7. Ультра-пресет (всё сразу)
    local function ApplyUltraFPS()
        CleanEnvironment()
        ApplyPotatoGraphics()
        OptimizeTerrain()
        DestroyFallenAndDebris()
        StripPlayerAccessories()
        ClearMemoryAndSounds()
        api.Log("ULTRA FPS BOOST ACTIVATED!")
    end

    -- Кнопки действий
    api.CreateButton(panel, "[Preset] ULTRA FPS BOOST (All-in-One)", ApplyUltraFPS)
    api.CreateButton(panel, "Clear World Effects & Shadows", CleanEnvironment)
    api.CreateButton(panel, "Potato Graphics (No Textures/Materials)", ApplyPotatoGraphics)
    api.CreateButton(panel, "Optimize Terrain & Water", OptimizeTerrain)
    api.CreateButton(panel, "Destroy Fallen / Unanchored Parts", DestroyFallenAndDebris)
    api.CreateButton(panel, "Remove Other Players Accessories", StripPlayerAccessories)
    api.CreateButton(panel, "Clear Memory & Idle Sounds", ClearMemoryAndSounds)

    -- Переключатели (чекбоксы)
    api.CreateCheckbox(panel, "Auto-Block New Effects & Particles", false, function(v)
        autoCleanEnabled = v
        api.Log("Auto-Block Effects: " .. tostring(v))
    end)

    api.CreateCheckbox(panel, "Auto-Clean Debris Loop (Every 5s)", false, function(v)
        antiLagLoopEnabled = v
        api.Log("Auto-Clean Debris Loop: " .. tostring(v))
    end)

    api.CreateCheckbox(panel, "Hide Other Players (Max HvH FPS)", false, function(v)
        hideOtherPlayers = v
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("Decal") then
                        part.LocalTransparencyModifier = v and 1 or 0
                    end
                end
            end
        end
        api.Log("Hide Other Players: " .. tostring(v))
    end)

    -- Отслеживание новых эффектов в реальном времени
    local descendantConn = Workspace.DescendantAdded:Connect(function(v)
        if autoCleanEnabled then
            if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Trail") or v:IsA("Beam") then
                v.Enabled = false
            elseif v:IsA("Explosion") then
                task.defer(function()
                    if v and v.Parent then v:Destroy() end
                end)
            end
        end
    end)

    -- Фоновый цикл очистки мусора и скрытия игроков
    local lastClean = tick()
    connection = RunService.Heartbeat:Connect(function()
        if antiLagLoopEnabled and (tick() - lastClean >= 5) then
            lastClean = tick()
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("BasePart") and not v.Anchored and not IsCharacterPart(v) then
                    v:Destroy()
                end
            end
        end

        if hideOtherPlayers then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    for _, part in ipairs(plr.Character:GetDescendants()) do
                        if part:IsA("BasePart") or part:IsA("Decal") then
                            part.LocalTransparencyModifier = 1
                        end
                    end
                end
            end
        end
    end)

    -- Очистка при выгрузке плагина
    if api.RegisterCleanup then
        api.RegisterCleanup(function()
            if connection then connection:Disconnect() end
            if descendantConn then descendantConn:Disconnect() end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    for _, part in ipairs(plr.Character:GetDescendants()) do
                        if part:IsA("BasePart") or part:IsA("Decal") then
                            part.LocalTransparencyModifier = 0
                        end
                    end
                end
            end
        end)
    end
end
