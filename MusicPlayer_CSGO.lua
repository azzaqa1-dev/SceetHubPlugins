return function(api)
    local tab = api.CreateTab("Music")
    local panel = api.CreatePanel(tab, "CS:GO MUSIC KIT", 290, 460)

    local TweenService = game:GetService("TweenService")
    local SoundService = game:GetService("SoundService")
    local UserInputService = game:GetService("UserInputService")

    -- Основной звук плеера
    local sound = Instance.new("Sound")
    sound.Name = "CSGO_MusicKit_Audio"
    sound.Parent = SoundService
    sound.Looped = true
    sound.Volume = 0.5

    -- Встроенные звуки интерфейса в стиле CS:GO (клик, наведение, MVP-уведомление)
    local function playUiSound(id, vol)
        pcall(function()
            local s = Instance.new("Sound")
            s.SoundId = "rbxassetid://" .. tostring(id)
            s.Volume = vol or 0.4
            s.Parent = SoundService
            s:Play()
            s.Ended:Connect(function()
                s:Destroy()
            end)
            task.delay(2, function()
                if s and s.Parent then s:Destroy() end
            end)
        end)
    end

    -- Пресеты треков (Избранные)
    local favorites = {
        { id = "110295185560828", name = "Но я люблю тебя очень" },
        { id = "129065471735391", name = "Если в сердце живёт любовь" },
        { id = "114714620814172", name = "on the floor (relax)" },
        { id = "98562734934611",  name = "дорадура" },
        { id = "108167433354708", name = "тело похудело" },
        { id = "102511691772726", name = "I love ice cream" },
    }

    local currentTrackName = "None"
    local isLooping = true

    -- Плашка MVP-уведомления в стиле CS:GO сверху экрана
    local mvpGui = Instance.new("ScreenGui")
    mvpGui.Name = "CSGO_MusicKit_Banner"
    mvpGui.ResetOnSpawn = false
    mvpGui.Parent = (gethui and gethui()) or api.Player:WaitForChild("PlayerGui")

    local banner = Instance.new("Frame")
    banner.Size = UDim2.new(0, 340, 0, 52)
    banner.Position = UDim2.new(0.5, -170, 0, -70)
    banner.BackgroundColor3 = Color3.fromRGB(18, 22, 29)
    banner.BackgroundTransparency = 0.1
    banner.BorderSizePixel = 0
    banner.Parent = mvpGui

    local bannerCorner = Instance.new("UICorner")
    bannerCorner.CornerRadius = UDim.new(0, 4)
    bannerCorner.Parent = banner

    local bannerStroke = Instance.new("UIStroke")
    bannerStroke.Color = Color3.fromRGB(228, 174, 57) -- Золотой акцент CS:GO
    bannerStroke.Thickness = 1.5
    bannerStroke.Parent = banner

    local leftStrip = Instance.new("Frame")
    leftStrip.Size = UDim2.new(0, 5, 1, 0)
    leftStrip.BackgroundColor3 = Color3.fromRGB(228, 174, 57)
    leftStrip.BorderSizePixel = 0
    leftStrip.Parent = banner

    local bannerHeader = Instance.new("TextLabel")
    bannerHeader.Size = UDim2.new(1, -18, 0, 20)
    bannerHeader.Position = UDim2.new(0, 12, 0, 4)
    bannerHeader.BackgroundTransparency = 1
    bannerHeader.Text = "★ MUSIC KIT // NOW PLAYING"
    bannerHeader.TextColor3 = Color3.fromRGB(228, 174, 57)
    bannerHeader.Font = Enum.Font.GothamBold
    bannerHeader.TextSize = 11
    bannerHeader.TextXAlignment = Enum.TextXAlignment.Left
    bannerHeader.Parent = banner

    local bannerTitle = Instance.new("TextLabel")
    bannerTitle.Size = UDim2.new(1, -18, 0, 22)
    bannerTitle.Position = UDim2.new(0, 12, 0, 24)
    bannerTitle.BackgroundTransparency = 1
    bannerTitle.Text = "No track selected"
    bannerTitle.TextColor3 = Color3.fromRGB(240, 244, 248)
    bannerTitle.Font = Enum.Font.GothamMedium
    bannerTitle.TextSize = 13
    bannerTitle.TextTruncate = Enum.TextTruncate.AtEnd
    bannerTitle.TextXAlignment = Enum.TextXAlignment.Left
    bannerTitle.Parent = banner

    local bannerTaskId = 0
    local function showMvpBanner(trackTitle)
        bannerTaskId = bannerTaskId + 1
        local myTask = bannerTaskId
        bannerTitle.Text = trackTitle
        TweenService:Create(banner, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, -170, 0, 24)
        }):Play()

        task.delay(3.2, function()
            if bannerTaskId == myTask and banner and banner.Parent then
                TweenService:Create(banner, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Position = UDim2.new(0.5, -170, 0, -70)
                }):Play()
            end
        end)
    end

    -- Контейнер интерфейса внутри панели
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -8, 0, 420)
    container.BackgroundColor3 = Color3.fromRGB(20, 24, 31)
    container.BorderSizePixel = 0
    container.Parent = panel

    local containerCorner = Instance.new("UICorner")
    containerCorner.CornerRadius = UDim.new(0, 4)
    containerCorner.Parent = container

    local containerStroke = Instance.new("UIStroke")
    containerStroke.Color = Color3.fromRGB(52, 62, 78)
    containerStroke.Thickness = 1
    containerStroke.Parent = container

    -- Верхний блок: Статус-карточка в стиле CS:GO
    local headerCard = Instance.new("Frame")
    headerCard.Size = UDim2.new(1, -12, 0, 46)
    headerCard.Position = UDim2.new(0, 6, 0, 6)
    headerCard.BackgroundColor3 = Color3.fromRGB(28, 34, 44)
    headerCard.BorderSizePixel = 0
    headerCard.Parent = container

    local hcCorner = Instance.new("UICorner")
    hcCorner.CornerRadius = UDim.new(0, 4)
    hcCorner.Parent = headerCard

    local hcAccent = Instance.new("Frame")
    hcAccent.Size = UDim2.new(0, 3, 1, 0)
    hcAccent.BackgroundColor3 = Color3.fromRGB(228, 174, 57)
    hcAccent.BorderSizePixel = 0
    hcAccent.Parent = headerCard

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, -14, 0, 16)
    statusLabel.Position = UDim2.new(0, 10, 0, 4)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "CS:GO AUDIO // STOPPED"
    statusLabel.TextColor3 = Color3.fromRGB(228, 174, 57)
    statusLabel.Font = Enum.Font.GothamBold
    statusLabel.TextSize = 10
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = headerCard

    local nowPlayingLabel = Instance.new("TextLabel")
    nowPlayingLabel.Size = UDim2.new(1, -14, 0, 20)
    nowPlayingLabel.Position = UDim2.new(0, 10, 0, 21)
    nowPlayingLabel.BackgroundTransparency = 1
    nowPlayingLabel.Text = "Select a track or enter ID"
    nowPlayingLabel.TextColor3 = Color3.fromRGB(225, 230, 235)
    nowPlayingLabel.Font = Enum.Font.Gotham
    nowPlayingLabel.TextSize = 12
    nowPlayingLabel.TextTruncate = Enum.TextTruncate.AtEnd
    nowPlayingLabel.TextXAlignment = Enum.TextXAlignment.Left
    nowPlayingLabel.Parent = headerCard

    -- Поле ввода своего ID
    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -12, 0, 28)
    textBox.Position = UDim2.new(0, 6, 0, 58)
    textBox.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
    textBox.TextColor3 = Color3.fromRGB(240, 240, 240)
    textBox.PlaceholderColor3 = Color3.fromRGB(120, 130, 145)
    textBox.PlaceholderText = "Enter Roblox Audio ID..."
    textBox.Text = ""
    textBox.Font = Enum.Font.Code
    textBox.TextSize = 12
    textBox.ClearTextOnFocus = false
    textBox.Parent = container

    local tbCorner = Instance.new("UICorner")
    tbCorner.CornerRadius = UDim.new(0, 4)
    tbCorner.Parent = textBox

    local tbStroke = Instance.new("UIStroke")
    tbStroke.Color = Color3.fromRGB(60, 70, 85)
    tbStroke.Thickness = 1
    tbStroke.Parent = textBox

    -- Функция запуска трека
    local function playTrack(rawId, displayName)
        local cleanId = tostring(rawId):gsub("%D", "")
        if cleanId == "" then
            statusLabel.Text = "CS:GO AUDIO // INVALID ID"
            return
        end
        textBox.Text = cleanId
        currentTrackName = displayName or ("Custom ID: " .. cleanId)
        pcall(function()
            sound:Stop()
            sound.SoundId = "rbxassetid://" .. cleanId
            sound.Looped = isLooping
            sound:Play()
        end)
        statusLabel.Text = "CS:GO AUDIO // PLAYING"
        nowPlayingLabel.Text = currentTrackName
        playUiSound("452267918", 0.35) -- Звук клика меню CS:GO
        showMvpBanner(currentTrackName)
        if api.Log then
            api.Log("CS:GO Music -> " .. currentTrackName)
        end
    end

    -- Кнопки управления: PLAY / STOP / LOOP
    local controlsRow = Instance.new("Frame")
    controlsRow.Size = UDim2.new(1, -12, 0, 28)
    controlsRow.Position = UDim2.new(0, 6, 0, 92)
    controlsRow.BackgroundTransparency = 1
    controlsRow.Parent = container

    local function createActionBtn(text, posScale, sizeScale, bgColor)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(sizeScale, -3, 1, 0)
        btn.Position = UDim2.new(posScale, posScale > 0 and 2 or 0, 0, 0)
        btn.BackgroundColor3 = bgColor
        btn.TextColor3 = Color3.fromRGB(245, 245, 245)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.Text = text
        btn.AutoButtonColor = true
        btn.Parent = controlsRow

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 4)
        c.Parent = btn
        return btn
    end

    local playBtn = createActionBtn("▶ PLAY", 0, 0.36, Color3.fromRGB(46, 125, 50))
    local stopBtn = createActionBtn("■ STOP", 0.36, 0.34, Color3.fromRGB(165, 48, 48))
    local loopBtn = createActionBtn("↻ LOOP: ON", 0.70, 0.30, Color3.fromRGB(45, 56, 72))

    playBtn.MouseButton1Click:Connect(function()
        local foundName = nil
        local clean = textBox.Text:gsub("%D", "")
        for _, item in ipairs(favorites) do
            if item.id == clean then
                foundName = item.name
                break
            end
        end
        playTrack(clean, foundName)
    end)

    stopBtn.MouseButton1Click:Connect(function()
        sound:Stop()
        statusLabel.Text = "CS:GO AUDIO // STOPPED"
        playUiSound("452267918", 0.25)
    end)

    loopBtn.MouseButton1Click:Connect(function()
        isLooping = not isLooping
        sound.Looped = isLooping
        loopBtn.Text = isLooping and "↻ LOOP: ON" or "↻ LOOP: OFF"
        loopBtn.BackgroundColor3 = isLooping and Color3.fromRGB(45, 56, 72) or Color3.fromRGB(32, 38, 48)
        playUiSound("452267918", 0.25)
    end)

    -- Блок регулировки громкости (Слайдер CS:GO)
    local volFrame = Instance.new("Frame")
    volFrame.Size = UDim2.new(1, -12, 0, 38)
    volFrame.Position = UDim2.new(0, 6, 0, 126)
    volFrame.BackgroundColor3 = Color3.fromRGB(26, 31, 40)
    volFrame.BorderSizePixel = 0
    volFrame.Parent = container

    local vfCorner = Instance.new("UICorner")
    vfCorner.CornerRadius = UDim.new(0, 4)
    vfCorner.Parent = volFrame

    local volLabel = Instance.new("TextLabel")
    volLabel.Size = UDim2.new(1, -16, 0, 16)
    volLabel.Position = UDim2.new(0, 8, 0, 3)
    volLabel.BackgroundTransparency = 1
    volLabel.Text = "MASTER VOLUME: 50%"
    volLabel.TextColor3 = Color3.fromRGB(200, 210, 220)
    volLabel.Font = Enum.Font.GothamBold
    volLabel.TextSize = 10
    volLabel.TextXAlignment = Enum.TextXAlignment.Left
    volLabel.Parent = volFrame

    local sliderBg = Instance.new("TextButton")
    sliderBg.Size = UDim2.new(1, -16, 0, 8)
    sliderBg.Position = UDim2.new(0, 8, 0, 23)
    sliderBg.BackgroundColor3 = Color3.fromRGB(14, 17, 22)
    sliderBg.Text = ""
    sliderBg.AutoButtonColor = false
    sliderBg.Parent = volFrame

    local sbCorner = Instance.new("UICorner")
    sbCorner.CornerRadius = UDim.new(1, 0)
    sbCorner.Parent = sliderBg

    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.new(0.5, 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(228, 174, 57)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg

    local sfCorner = Instance.new("UICorner")
    sfCorner.CornerRadius = UDim.new(1, 0)
    sfCorner.Parent = sliderFill

    local draggingSlider = false
    local function updateVolumeFromInput(inputPosX)
        local relX = math.clamp((inputPosX - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
        sliderFill.Size = UDim2.new(relX, 0, 1, 0)
        -- Громкость от 0.0 до 2.0 (200%)
        local volValue = math.floor(relX * 200)
        sound.Volume = volValue / 100
        volLabel.Text = string.format("MASTER VOLUME: %d%%", volValue)
    end

    sliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            updateVolumeFromInput(input.Position.X)
        end
    end)

    local inputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateVolumeFromInput(input.Position.X)
        end
    end)

    local inputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)

    -- Заголовок списка избранных треков
    local favHeader = Instance.new("TextLabel")
    favHeader.Size = UDim2.new(1, -12, 0, 18)
    favHeader.Position = UDim2.new(0, 6, 0, 170)
    favHeader.BackgroundTransparency = 1
    favHeader.Text = "★ FAVORITE MUSIC KITS (" .. #favorites .. ")"
    favHeader.TextColor3 = Color3.fromRGB(228, 174, 57)
    favHeader.Font = Enum.Font.GothamBold
    favHeader.TextSize = 11
    favHeader.TextXAlignment = Enum.TextXAlignment.Left
    favHeader.Parent = container

    -- Скролл-список избранных треков
    local favScroll = Instance.new("ScrollingFrame")
    favScroll.Size = UDim2.new(1, -12, 0, 222)
    favScroll.Position = UDim2.new(0, 6, 0, 190)
    favScroll.BackgroundColor3 = Color3.fromRGB(16, 20, 26)
    favScroll.BorderSizePixel = 0
    favScroll.ScrollBarThickness = 4
    favScroll.ScrollBarImageColor3 = Color3.fromRGB(228, 174, 57)
    favScroll.CanvasSize = UDim2.new(0, 0, 0, #favorites * 36 + 6)
    favScroll.Parent = container

    local fsCorner = Instance.new("UICorner")
    fsCorner.CornerRadius = UDim.new(0, 4)
    fsCorner.Parent = favScroll

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = favScroll

    local listPadding = Instance.new("UIPadding")
    listPadding.PaddingTop = UDim.new(0, 4)
    listPadding.PaddingLeft = UDim.new(0, 4)
    listPadding.PaddingRight = UDim.new(0, 4)
    listPadding.Parent = favScroll

    for idx, track in ipairs(favorites) do
        local itemBtn = Instance.new("TextButton")
        itemBtn.Size = UDim2.new(1, 0, 0, 32)
        itemBtn.BackgroundColor3 = Color3.fromRGB(26, 32, 42)
        itemBtn.Text = ""
        itemBtn.AutoButtonColor = false
        itemBtn.LayoutOrder = idx
        itemBtn.Parent = favScroll

        local ic = Instance.new("UICorner")
        ic.CornerRadius = UDim.new(0, 4)
        ic.Parent = itemBtn

        local rarityBar = Instance.new("Frame")
        rarityBar.Size = UDim2.new(0, 3, 1, -6)
        rarityBar.Position = UDim2.new(0, 3, 0, 3)
        rarityBar.BackgroundColor3 = Color3.fromRGB(228, 174, 57) -- StatTrak / Music Kit цвет
        rarityBar.BorderSizePixel = 0
        rarityBar.Parent = itemBtn

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -46, 0, 16)
        titleLbl.Position = UDim2.new(0, 11, 0, 2)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = track.name
        titleLbl.TextColor3 = Color3.fromRGB(235, 240, 245)
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextSize = 11
        titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = itemBtn

        local idLbl = Instance.new("TextLabel")
        idLbl.Size = UDim2.new(1, -46, 0, 12)
        idLbl.Position = UDim2.new(0, 11, 0, 18)
        idLbl.BackgroundTransparency = 1
        idLbl.Text = "ID: " .. track.id
        idLbl.TextColor3 = Color3.fromRGB(130, 142, 160)
        idLbl.Font = Enum.Font.Code
        idLbl.TextSize = 9
        idLbl.TextXAlignment = Enum.TextXAlignment.Left
        idLbl.Parent = itemBtn

        local playTag = Instance.new("TextLabel")
        playTag.Size = UDim2.new(0, 34, 1, 0)
        playTag.Position = UDim2.new(1, -38, 0, 0)
        playTag.BackgroundTransparency = 1
        playTag.Text = "▶"
        playTag.TextColor3 = Color3.fromRGB(228, 174, 57)
        playTag.Font = Enum.Font.GothamBold
        playTag.TextSize = 12
        playTag.Parent = itemBtn

        itemBtn.MouseEnter:Connect(function()
            itemBtn.BackgroundColor3 = Color3.fromRGB(36, 44, 58)
            playUiSound("452267918", 0.15)
        end)

        itemBtn.MouseLeave:Connect(function()
            itemBtn.BackgroundColor3 = Color3.fromRGB(26, 32, 42)
        end)

        itemBtn.MouseButton1Click:Connect(function()
            playTrack(track.id, track.name)
        end)
    end

    -- Очистка при выключении плагина
    api.RegisterCleanup(function()
        if inputChangedConn then inputChangedConn:Disconnect() end
        if inputEndedConn then inputEndedConn:Disconnect() end
        if sound then sound:Destroy() end
        if mvpGui then mvpGui:Destroy() end
    end)
end
