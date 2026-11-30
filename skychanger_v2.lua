return function(api)
    local Lighting   = game:GetService("Lighting")
    local RunService = api.RunService or game:GetService("RunService")

    local tab   = api.CreateTab("Skyboxes")
    local panel = api.CreatePanel(tab, "ATMOSPHERE & SKY PRESETS", 340, 820)

    local orig = {
        Ambient        = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        ClockTime      = Lighting.ClockTime,
        FogEnd         = Lighting.FogEnd,
        FogStart       = Lighting.FogStart,
        FogColor       = Lighting.FogColor,
        Brightness     = Lighting.Brightness,
        GlobalShadows  = Lighting.GlobalShadows,
    }

    local activeConnection = nil

    local function stopEffects()
        if activeConnection then
            activeConnection:Disconnect()
            activeConnection = nil
        end
    end

    local function restoreAll()
        stopEffects()
        Lighting.Ambient        = orig.Ambient
        Lighting.OutdoorAmbient = orig.OutdoorAmbient
        Lighting.ClockTime      = orig.ClockTime
        Lighting.FogEnd         = orig.FogEnd
        Lighting.FogStart       = orig.FogStart
        Lighting.FogColor       = orig.FogColor
        Lighting.Brightness     = orig.Brightness
        Lighting.GlobalShadows  = orig.GlobalShadows
    end

    -- {Название, Ambient, OutdoorAmbient, ClockTime, FogEnd}
    local presets = {
        {"Default",        Color3.fromRGB(0,0,0),       Color3.fromRGB(128,128,128), 14,   100000},
        {"Midnight",       Color3.fromRGB(10,10,25),    Color3.fromRGB(20,20,60),     0,    200},
        {"Dawn",           Color3.fromRGB(255,180,120), Color3.fromRGB(255,220,180),  6,    3000},
        {"Noon",           Color3.fromRGB(180,180,180), Color3.fromRGB(255,255,255), 12,   10000},
        {"Golden Hour",    Color3.fromRGB(255,160,80),  Color3.fromRGB(255,200,120), 17,   4000},
        {"Sunset",         Color3.fromRGB(255,100,60),  Color3.fromRGB(255,150,90),  18,   2000},
        {"Dusk",           Color3.fromRGB(80,50,100),   Color3.fromRGB(120,80,150),  19,   1500},
        {"Night",          Color3.fromRGB(5,5,20),      Color3.fromRGB(10,10,30),     0,    300},
        {"Desert",         Color3.fromRGB(230,200,130), Color3.fromRGB(255,230,180), 13,   3000},
        {"Storm",          Color3.fromRGB(60,60,70),    Color3.fromRGB(90,90,100),    8,    400},
        {"Snow",           Color3.fromRGB(220,230,240), Color3.fromRGB(255,255,255), 11,   800},
        {"Deep Sea",       Color3.fromRGB(10,60,100),   Color3.fromRGB(20,100,180),   4,    400},

        {"Crimson",        Color3.fromRGB(200,20,20),   Color3.fromRGB(255,60,60),   10,   1000},
        {"Blood Moon",     Color3.fromRGB(130,0,10),    Color3.fromRGB(220,20,30),    0,    450},
        {"Purple",         Color3.fromRGB(120,50,180),  Color3.fromRGB(180,120,255), 22,   800},
        {"Synthwave",      Color3.fromRGB(170,20,140),  Color3.fromRGB(255,90,190),  19.5, 900},
        {"Vaporwave",      Color3.fromRGB(255,130,210), Color3.fromRGB(120,230,255), 17.5, 1600},
        {"Cyberpunk",      Color3.fromRGB(255,20,150),  Color3.fromRGB(0,200,255),    2,    500},
        {"Neon",           Color3.fromRGB(0,255,200),   Color3.fromRGB(200,0,255),    3,    1000},
        {"Neverlose Blue", Color3.fromRGB(10,45,95),    Color3.fromRGB(0,175,255),    1,    900},
        {"Skeet Emerald",  Color3.fromRGB(15,55,25),    Color3.fromRGB(130,230,50),   2,    850},
        {"Fatality Pink",  Color3.fromRGB(85,15,65),    Color3.fromRGB(240,40,145),   1.5,  800},
        {"Toxic",          Color3.fromRGB(0,180,80),    Color3.fromRGB(0,255,120),   10,   2000},
        {"Matrix",         Color3.fromRGB(0,50,0),      Color3.fromRGB(0,150,0),      1,    300},

        {"Fire",           Color3.fromRGB(255,80,0),    Color3.fromRGB(255,150,50),  16,   700},
        {"Retro",          Color3.fromRGB(255,120,60),  Color3.fromRGB(255,180,120), 15,   2000},
        {"Sakura",         Color3.fromRGB(255,185,210), Color3.fromRGB(255,225,235), 15.5, 2500},
        {"Arctic Aurora",  Color3.fromRGB(20,90,110),   Color3.fromRGB(80,255,200),   1,    1100},
        {"Void",           Color3.fromRGB(5,5,8),       Color3.fromRGB(15,15,25),     0,    120},
        {"Silent Hill",    Color3.fromRGB(140,145,150), Color3.fromRGB(180,185,190),  9,    140},
        {"Solar Eclipse",  Color3.fromRGB(45,25,15),    Color3.fromRGB(255,120,30),  12,   600},
        {"Golden Void",    Color3.fromRGB(60,45,10),    Color3.fromRGB(255,200,50),  23,   750},
        {"Amethyst",       Color3.fromRGB(70,25,110),   Color3.fromRGB(160,90,240),  21,   950},
        {"Obsidian",       Color3.fromRGB(18,18,24),    Color3.fromRGB(45,45,60),    23.5, 500},
        {"Fullbright",     Color3.fromRGB(255,255,255), Color3.fromRGB(255,255,255), 12,   100000},
    }

    local function applyPreset(p)
        stopEffects()
        api.SetSky(p[2], p[3], p[4], p[5])

        if p[1] == "Fullbright" then
            Lighting.Brightness    = 2
            Lighting.GlobalShadows = false
        else
            Lighting.Brightness    = orig.Brightness
            Lighting.GlobalShadows = orig.GlobalShadows
        end
        api.Log("Skybox -> " .. p[1])
    end

    for _, p in ipairs(presets) do
        api.CreateButton(panel, p[1], function()
            applyPreset(p)
        end)
    end

    api.CreateButton(panel, "[Dynamic] RGB Rainbow Sky", function()
        stopEffects()
        local hue = 0
        activeConnection = RunService.RenderStepped:Connect(function(dt)
            hue = (hue + dt * 0.15) % 1
            local c1 = Color3.fromHSV(hue, 0.85, 0.7)
            local c2 = Color3.fromHSV((hue + 0.15) % 1, 0.85, 1)
            api.SetSky(c1, c2, 1, 1200)
        end)
        api.Log("Skybox -> Dynamic RGB Rainbow")
    end)

    api.CreateButton(panel, "[Dynamic] Fast Day/Night Cycle", function()
        stopEffects()
        local t = Lighting.ClockTime
        activeConnection = RunService.RenderStepped:Connect(function(dt)
            t = (t + dt * 1.5) % 24
            Lighting.ClockTime = t
        end)
        api.Log("Skybox -> Fast Time Cycle")
    end)

    api.CreateButton(panel, "[Action] Random Preset", function()
        applyPreset(presets[math.random(1, #presets)])
    end)

    api.CreateButton(panel, "[Action] Remove Fog", function()
        Lighting.FogEnd   = 100000
        Lighting.FogStart = 100000
        api.Log("Skybox -> Fog Removed")
    end)

    api.CreateButton(panel, "[Action] Reset Original Lighting", function()
        restoreAll()
        api.Log("Skybox -> Restored Original")
    end)

    if api.RegisterCleanup then
        api.RegisterCleanup(restoreAll)
    end
end