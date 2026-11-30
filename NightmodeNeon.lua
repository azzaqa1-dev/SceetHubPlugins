return function(api)
    local tab = api.CreateTab("Nightmode")
    local panel = api.CreatePanel(tab, "WORLD NIGHTMODE", 250, 240)

    local config = {
        enabled = false,
        brightness = 45,       -- 0..150, выше = светлее (Ambient)
        neonProps = true,
        neonColor = api.Theme.Accent
    }

    local Lighting = game:GetService("Lighting")
    local Workspace = api.Workspace
    local Players = api.Players
    local LocalPlayer = api.Player

    local orig = {
        Ambient        = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness     = Lighting.Brightness,
        ClockTime      = Lighting.ClockTime,
    }
    local savedParts = {}

    -- Возвращает true, если part принадлежит персонажу (любому Humanoid-модели)
    local function isCharacterPart(part)
        local model = part:FindFirstAncestorWhichIsA("Model")
        if not model then return false end
        if model:FindFirstChildOfClass("Humanoid") then return true end
        -- на случай Character без Humanoid (бывает в кривых играх)
        if Players:GetPlayerFromCharacter(model) then return true end
        return false
    end

    local function restoreWorld()
        Lighting.Ambient        = orig.Ambient
        Lighting.OutdoorAmbient = orig.OutdoorAmbient
        Lighting.Brightness     = orig.Brightness
        Lighting.ClockTime      = orig.ClockTime

        for part, props in pairs(savedParts) do
            if part and part.Parent then
                part.Color    = props.Color
                part.Material = props.Material
            end
        end
        table.clear(savedParts)
    end

    local function applyWorld()
        if not config.enabled then
            restoreWorld()
            return
        end

        Lighting.ClockTime  = 0
        Lighting.Brightness = 0.5
        local shade = math.clamp(config.brightness, 0, 150)
        Lighting.Ambient        = Color3.fromRGB(shade, shade, shade + 10)
        Lighting.OutdoorAmbient = Color3.fromRGB(shade, shade, shade + 15)

        local mult = shade / 150

        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Parent and not isCharacterPart(obj) then
                if obj.Name ~= "Baseplate" then
                    if not savedParts[obj] then
                        savedParts[obj] = { Color = obj.Color, Material = obj.Material }
                    end

                    local hasLight = obj:FindFirstChildOfClass("PointLight")
                                  or obj:FindFirstChildOfClass("SurfaceLight")
                                  or obj:FindFirstChildOfClass("SpotLight")

                    local wasNeon = savedParts[obj].Material == Enum.Material.Neon

                    if config.neonProps and (wasNeon or hasLight) then
                        obj.Material = Enum.Material.Neon
                        obj.Color    = config.neonColor
                    else
                        local c = savedParts[obj].Color
                        obj.Color = Color3.new(c.R * mult, c.G * mult, c.B * mult)
                    end
                end
            end
        end
    end

    api.CreateCheckbox(panel, "Enable Nightmode", config.enabled, function(v)
        config.enabled = v
        applyWorld()
    end)

    api.CreateCheckbox(panel, "Recolor Neon Lights", config.neonProps, function(v)
        config.neonProps = v
        if config.enabled then applyWorld() end
    end)

    api.CreateSlider(panel, "Ambient Brightness", 0, 150, config.brightness, function(v)
        config.brightness = v
        if config.enabled then applyWorld() end
    end)

    api.CreateColorPreset(panel, "Neon Props Color", {
        api.Theme.Accent,
        Color3.fromRGB(0, 255, 180),
        Color3.fromRGB(140, 0, 255),
        Color3.fromRGB(255, 50, 100)
    }, function(c)
        config.neonColor = c
        if config.enabled then applyWorld() end
    end)

    api.RegisterCleanup(function()
        restoreWorld()
    end)
end