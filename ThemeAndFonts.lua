return function(api)
    local pluginName = "ThemeAndFonts"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Themes & Fonts")
    local panelTheme = api.CreatePanel(tab, "COLOR THEMES", 260, 220)
    local panelFont = api.CreatePanel(tab, "FONT SETTINGS", 260, 180)

    local themes = {
        {name = "Default Red", accent = Color3.fromRGB(255, 75, 75), bg = Color3.fromRGB(12, 12, 14)},
        {name = "Cyberpunk", accent = Color3.fromRGB(0, 255, 255), bg = Color3.fromRGB(15, 5, 25)},
        {name = "Matrix", accent = Color3.fromRGB(0, 255, 0), bg = Color3.fromRGB(5, 15, 5)},
        {name = "Blood Moon", accent = Color3.fromRGB(200, 0, 0), bg = Color3.fromRGB(20, 5, 5)},
        {name = "Sunset", accent = Color3.fromRGB(255, 150, 50), bg = Color3.fromRGB(20, 10, 5)},
        {name = "Ocean", accent = Color3.fromRGB(50, 150, 255), bg = Color3.fromRGB(5, 10, 20)},
        {name = "Purple Haze", accent = Color3.fromRGB(180, 50, 255), bg = Color3.fromRGB(15, 5, 20)},
        {name = "Gold", accent = Color3.fromRGB(255, 215, 0), bg = Color3.fromRGB(10, 10, 5)}
    }

    local fontList = {
        {name = "Gotham (Default)", enum = Enum.Font.Gotham},
        {name = "Gotham Bold", enum = Enum.Font.GothamBold},
        {name = "Gotham Black", enum = Enum.Font.GothamBlack},
        {name = "Code (Monospace)", enum = Enum.Font.Code},
        {name = "SourceSans", enum = Enum.Font.SourceSans},
        {name = "Arial", enum = Enum.Font.Arial},
        {name = "Impact", enum = Enum.Font.Impact}
    }

    local function ApplyFont(newFont)
        local parentGui = api.Player:WaitForChild("PlayerGui")
        for _, gui in ipairs(parentGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
                for _, obj in ipairs(gui:GetDescendants()) do
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                        pcall(function() obj.Font = newFont end)
                    end
                end
            end
        end
    end

    local function ApplyTheme(accent, bg)
        api.Theme.Accent = accent
        api.Theme.Background = bg
        api.State.uiAccent = accent
        if _G.ApplyTheme then _G.ApplyTheme() end
        for _, btn in pairs(api.State.tabButtons or {}) do
            local ind = btn:FindFirstChild("Indicator")
            if ind then ind.BackgroundColor3 = accent end
        end
    end

    for _, t in ipairs(themes) do
        api.CreateButton(panelTheme, t.name, function()
            ApplyTheme(t.accent, t.bg)
            api.SaveData(pluginName, {themeName = t.name, fontName = saved.fontName})
        end)
    end

    for _, f in ipairs(fontList) do
        api.CreateButton(panelFont, f.name, function()
            ApplyFont(f.enum)
            api.SaveData(pluginName, {themeName = saved.themeName, fontName = f.name})
        end)
    end

    api.CreateButton(panelFont, "Reset to Default", function()
        ApplyTheme(Color3.fromRGB(255, 75, 75), Color3.fromRGB(12, 12, 14))
        ApplyFont(Enum.Font.Gotham)
        api.SaveData(pluginName, {})
    end)

    api.onLoad = function(data)
        if data.themeName then
            for _, t in ipairs(themes) do
                if t.name == data.themeName then ApplyTheme(t.accent, t.bg) break end
            end
        end
        if data.fontName then
            for _, f in ipairs(fontList) do
                if f.name == data.fontName then ApplyFont(f.enum) break end
            end
        end
    end

    api.RegisterCleanup(function() ApplyFont(Enum.Font.Gotham) end)
end