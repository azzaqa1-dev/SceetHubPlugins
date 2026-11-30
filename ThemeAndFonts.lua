return function(api)
    local tab = api.CreateTab("Themes & Fonts")
    local panelTheme = api.CreatePanel(tab, "COLOR THEMES", 260, 220)
    local panelFont = api.CreatePanel(tab, "FONT SETTINGS", 260, 180)

    -- =========================================
    -- 1. ГОТОВЫЕ ТЕМЫ
    -- =========================================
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

    for _, t in ipairs(themes) do
        api.CreateButton(panelTheme, t.name, function()
            -- Меняем цвета
            api.Theme.Accent = t.accent
            api.Theme.Background = t.bg
            api.State.uiAccent = t.accent
            
            -- Применяем тему
            if _G.ApplyTheme then _G.ApplyTheme() end
            
            -- Обновляем все кнопки/слайдеры (если нужно)
            for _, btn in pairs(api.State.tabButtons or {}) do
                local ind = btn:FindFirstChild("Indicator")
                if ind then ind.BackgroundColor3 = t.accent end
            end
        end)
    end

    -- =========================================
    -- 2. НАСТРОЙКА ШРИФТОВ
    -- =========================================
    local fontList = {
        {name = "Gotham (Default)", enum = Enum.Font.Gotham},
        {name = "Gotham Bold", enum = Enum.Font.GothamBold},
        {name = "Gotham Black", enum = Enum.Font.GothamBlack},
        {name = "Code (Monospace)", enum = Enum.Font.Code},
        {name = "SourceSans", enum = Enum.Font.SourceSans},
        {name = "Arial", enum = Enum.Font.Arial},
        {name = "Impact (Заголовки)", enum = Enum.Font.Impact}
    }

    local currentFont = Enum.Font.Gotham

    local function ApplyFont(newFont)
        currentFont = newFont
        -- Проходим по всем элементам GUI ХУДа
        local parentGui = api.Player:WaitForChild("PlayerGui")
        for _, gui in ipairs(parentGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= "SCEEThub_HotkeyOverlay" then
                for _, obj in ipairs(gui:GetDescendants()) do
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                        -- Пропускаем кнопки вкладок, чтобы они не стали слишком широкими
                        if obj.Parent and obj.Parent:IsA("TextButton") then
                            obj.Font = newFont
                        elseif obj.Parent and obj.Parent:IsA("Frame") and obj.Parent.Parent and obj.Parent.Parent.Name == "Sidebar" then
                            obj.Font = newFont
                        else
                            pcall(function() obj.Font = newFont end)
                        end
                    end
                end
            end
        end
    end

    for _, f in ipairs(fontList) do
        api.CreateButton(panelFont, f.name, function()
            ApplyFont(f.enum)
            print("[ThemeManager] Font applied: " .. f.name)
        end)
    end

    -- =========================================
    -- 3. СБРОС НАСТРОЕК
    -- =========================================
    api.CreateButton(panelFont, "Reset to Default", function()
        api.Theme.Accent = Color3.fromRGB(255, 75, 75)
        api.Theme.Background = Color3.fromRGB(12, 12, 14)
        api.State.uiAccent = Color3.fromRGB(255, 75, 75)
        if _G.ApplyTheme then _G.ApplyTheme() end
        ApplyFont(Enum.Font.Gotham)
    end)

    -- Очистка при выгрузке плагина
    api.RegisterCleanup(function()
        -- Возвращаем дефолтный шрифт при выгрузке
        ApplyFont(Enum.Font.Gotham)
    end)
end