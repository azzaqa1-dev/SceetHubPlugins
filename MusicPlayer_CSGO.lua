return function(api)
    local pluginName = "VK_MusicPlayer"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("VK Music")
    local panel = api.CreatePanel(tab, "VK MUSIC PLAYER", 320, 500)

    local SoundService = game:GetService("SoundService")
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")

    -- =========================================
    -- ЗВУК
    -- =========================================
    local sound = Instance.new("Sound")
    sound.Name = "VK_MusicPlayer_Audio"
    sound.Parent = SoundService
    sound.Volume = saved.volume or 0.5
    sound.Looped = false

    -- =========================================
    -- ДАННЫЕ (с сохранением)
    -- =========================================
    local playlists = saved.playlists or {
        { name = "Избранное", tracks = {
            { id = "110295185560828", name = "Но я люблю тебя очень", artist = "Unknown" },
            { id = "129065471735391", name = "Если в сердце живёт любовь", artist = "Unknown" },
        }},
        { name = "Chill", tracks = {} }
    }
    local activePlaylistIndex = saved.activePlaylistIndex or 1
    local queue = saved.queue or {} -- очередь воспроизведения
    local currentQueueIndex = saved.currentQueueIndex or 1
    local isPlaying = false
    local shuffleMode = saved.shuffleMode or false
    local repeatMode = saved.repeatMode or "off" -- "off", "all", "one"
    local currentTrack = nil
    local trackStartTime = 0

    local function saveState()
        api.SaveData(pluginName, {
            playlists = playlists,
            activePlaylistIndex = activePlaylistIndex,
            queue = queue,
            currentQueueIndex = currentQueueIndex,
            shuffleMode = shuffleMode,
            repeatMode = repeatMode,
            volume = sound.Volume
        })
    end

    -- =========================================
    -- ДИЗАЙН (VK Style)
    -- =========================================
    local VK_BLUE = Color3.fromRGB(39, 135, 245)
    local BG_DARK = Color3.fromRGB(25, 25, 30)
    local BG_CARD = Color3.fromRGB(35, 35, 42)
    local TEXT_WHITE = Color3.fromRGB(240, 240, 240)
    local TEXT_GRAY = Color3.fromRGB(150, 150, 160)

    -- Контейнер
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(1, -8, 0, 490)
    mainFrame.BackgroundColor3 = BG_DARK
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = panel
    local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 8); mc.Parent = mainFrame

    -- =========================================
    -- NOW PLAYING (Верхняя панель)
    -- =========================================
    local nowPlayingFrame = Instance.new("Frame")
    nowPlayingFrame.Size = UDim2.new(1, -12, 0, 100)
    nowPlayingFrame.Position = UDim2.new(0, 6, 0, 6)
    nowPlayingFrame.BackgroundColor3 = BG_CARD
    nowPlayingFrame.BorderSizePixel = 0
    nowPlayingFrame.Parent = mainFrame
    local npc = Instance.new("UICorner"); npc.CornerRadius = UDim.new(0, 6); npc.Parent = nowPlayingFrame

    -- Обложка (плейсхолдер)
    local coverFrame = Instance.new("Frame")
    coverFrame.Size = UDim2.new(0, 76, 0, 76)
    coverFrame.Position = UDim2.new(0, 12, 0.5, -38)
    coverFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    coverFrame.BorderSizePixel = 0
    coverFrame.Parent = nowPlayingFrame
    local coverCorner = Instance.new("UICorner"); coverCorner.CornerRadius = UDim.new(0, 4); coverCorner.Parent = coverFrame

    local coverIcon = Instance.new("TextLabel")
    coverIcon.Size = UDim2.new(1, 0, 1, 0)
    coverIcon.BackgroundTransparency = 1
    coverIcon.Text = "🎵"
    coverIcon.TextColor3 = VK_BLUE
    coverIcon.Font = Enum.Font.GothamBold
    coverIcon.TextSize = 32
    coverIcon.Parent = coverFrame

    -- Название и автор
    local trackTitle = Instance.new("TextLabel")
    trackTitle.Size = UDim2.new(1, -110, 0, 22)
    trackTitle.Position = UDim2.new(0, 100, 0, 12)
    trackTitle.BackgroundTransparency = 1
    trackTitle.Text = "Ничего не играет"
    trackTitle.TextColor3 = TEXT_WHITE
    trackTitle.Font = Enum.Font.GothamBold
    trackTitle.TextSize = 14
    trackTitle.TextXAlignment = Enum.TextXAlignment.Left
    trackTitle.TextTruncate = Enum.TextTruncate.AtEnd
    trackTitle.Parent = nowPlayingFrame

    local trackArtist = Instance.new("TextLabel")
    trackArtist.Size = UDim2.new(1, -110, 0, 16)
    trackArtist.Position = UDim2.new(0, 100, 0, 34)
    trackArtist.BackgroundTransparency = 1
    trackArtist.Text = "—"
    trackArtist.TextColor3 = TEXT_GRAY
    trackArtist.Font = Enum.Font.Gotham
    trackArtist.TextSize = 12
    trackArtist.TextXAlignment = Enum.TextXAlignment.Left
    trackArtist.TextTruncate = Enum.TextTruncate.AtEnd
    trackArtist.Parent = nowPlayingFrame

    -- Прогресс-бар
    local progressBg = Instance.new("Frame")
    progressBg.Size = UDim2.new(1, -110, 0, 4)
    progressBg.Position = UDim2.new(0, 100, 0, 56)
    progressBg.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    progressBg.BorderSizePixel = 0
    progressBg.Parent = nowPlayingFrame
    local pbCorner = Instance.new("UICorner"); pbCorner.CornerRadius = UDim.new(1, 0); pbCorner.Parent = progressBg

    local progressFill = Instance.new("Frame")
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    progressFill.BackgroundColor3 = VK_BLUE
    progressFill.BorderSizePixel = 0
    progressFill.Parent = progressBg
    local pfCorner = Instance.new("UICorner"); pfCorner.CornerRadius = UDim.new(1, 0); pfCorner.Parent = progressFill

    local timeText = Instance.new("TextLabel")
    timeText.Size = UDim2.new(0, 80, 0, 14)
    timeText.Position = UDim2.new(0, 100, 0, 64)
    timeText.BackgroundTransparency = 1
    timeText.Text = "0:00 / 0:00"
    timeText.TextColor3 = TEXT_GRAY
    timeText.Font = Enum.Font.Code
    timeText.TextSize = 10
    timeText.TextXAlignment = Enum.TextXAlignment.Left
    timeText.Parent = nowPlayingFrame

    -- =========================================
    -- КНОПКИ УПРАВЛЕНИЯ
    -- =========================================
    local controlsFrame = Instance.new("Frame")
    controlsFrame.Size = UDim2.new(1, -12, 0, 40)
    controlsFrame.Position = UDim2.new(0, 6, 0, 112)
    controlsFrame.BackgroundTransparency = 1
    controlsFrame.Parent = mainFrame

    local function createControlBtn(text, posX, width, color)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, width, 1, 0)
        btn.Position = UDim2.new(0.5, posX - width/2, 0, 0)
        btn.BackgroundColor3 = color or Color3.fromRGB(40, 40, 50)
        btn.Text = text
        btn.TextColor3 = TEXT_WHITE
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 14
        btn.Parent = controlsFrame
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 20); c.Parent = btn
        return btn
    end

    local shuffleBtn = createControlBtn("🔀", -120, 32, shuffleMode and VK_BLUE or Color3.fromRGB(40, 40, 50))
    local prevBtn = createControlBtn("⏮", -70, 32)
    local playBtn = createControlBtn("▶", -28, 56, VK_BLUE)
    local nextBtn = createControlBtn("⏭", 30, 32)
    local repeatBtn = createControlBtn(repeatMode == "off" and "🔁" or (repeatMode == "all" and "🔁" or "🔂"), 80, 32, repeatMode ~= "off" and VK_BLUE or Color3.fromRGB(40, 40, 50))
    local addToQueueBtn = createControlBtn("＋", 130, 32)

    -- =========================================
    -- ВКЛАДКИ (Плейлисты / Очередь)
    -- =========================================
    local tabsFrame = Instance.new("Frame")
    tabsFrame.Size = UDim2.new(1, -12, 0, 30)
    tabsFrame.Position = UDim2.new(0, 6, 0, 158)
    tabsFrame.BackgroundTransparency = 1
    tabsFrame.Parent = mainFrame

    local playlistTabBtn = Instance.new("TextButton")
    playlistTabBtn.Size = UDim2.new(0.5, -3, 1, 0)
    playlistTabBtn.Position = UDim2.new(0, 0, 0, 0)
    playlistTabBtn.BackgroundColor3 = VK_BLUE
    playlistTabBtn.Text = "Плейлисты"
    playlistTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    playlistTabBtn.Font = Enum.Font.GothamBold
    playlistTabBtn.TextSize = 12
    playlistTabBtn.Parent = tabsFrame
    local ptc = Instance.new("UICorner"); ptc.CornerRadius = UDim.new(0, 4); ptc.Parent = playlistTabBtn

    local queueTabBtn = Instance.new("TextButton")
    queueTabBtn.Size = UDim2.new(0.5, -3, 1, 0)
    queueTabBtn.Position = UDim2.new(0.5, 3, 0, 0)
    queueTabBtn.BackgroundColor3 = BG_CARD
    queueTabBtn.Text = "Очередь (" .. #queue .. ")"
    queueTabBtn.TextColor3 = TEXT_GRAY
    queueTabBtn.Font = Enum.Font.GothamBold
    queueTabBtn.TextSize = 12
    queueTabBtn.Parent = tabsFrame
    local qtc = Instance.new("UICorner"); qtc.CornerRadius = UDim.new(0, 4); qtc.Parent = queueTabBtn

    -- Контейнер для контента
    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, -12, 0, 220)
    contentFrame.Position = UDim2.new(0, 6, 0, 194)
    contentFrame.BackgroundColor3 = BG_CARD
    contentFrame.BorderSizePixel = 0
    contentFrame.Parent = mainFrame
    local cfc = Instance.new("UICorner"); cfc.CornerRadius = UDim.new(0, 6); cfc.Parent = contentFrame

    -- =========================================
    -- ПЛЕЙЛИСТЫ (UI)
    -- =========================================
    local playlistsFrame = Instance.new("Frame")
    playlistsFrame.Size = UDim2.new(1, 0, 1, 0)
    playlistsFrame.BackgroundTransparency = 1
    playlistsFrame.Parent = contentFrame

    -- Левая панель: список плейлистов
    local plListFrame = Instance.new("ScrollingFrame")
    plListFrame.Size = UDim2.new(0, 120, 1, -8)
    plListFrame.Position = UDim2.new(0, 4, 0, 4)
    plListFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    plListFrame.BorderSizePixel = 0
    plListFrame.ScrollBarThickness = 2
    plListFrame.ScrollBarImageColor3 = VK_BLUE
    plListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    plListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    plListFrame.Parent = playlistsFrame
    local pllc = Instance.new("UICorner"); pllc.CornerRadius = UDim.new(0, 4); pllc.Parent = plListFrame
    local plListLayout = Instance.new("UIListLayout"); plListLayout.Padding = UDim.new(0, 2); plListLayout.Parent = plListFrame

    -- Правая панель: треки плейлиста
    local tracksFrame = Instance.new("Frame")
    tracksFrame.Size = UDim2.new(1, -132, 1, -8)
    tracksFrame.Position = UDim2.new(0, 128, 0, 4)
    tracksFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    tracksFrame.BorderSizePixel = 0
    tracksFrame.Parent = playlistsFrame
    local tfc = Instance.new("UICorner"); tfc.CornerRadius = UDim.new(0, 4); tfc.Parent = tracksFrame

    local tracksScroll = Instance.new("ScrollingFrame")
    tracksScroll.Size = UDim2.new(1, 0, 1, -30)
    tracksScroll.Position = UDim2.new(0, 0, 0, 0)
    tracksScroll.BackgroundTransparency = 1
    tracksScroll.ScrollBarThickness = 2
    tracksScroll.ScrollBarImageColor3 = VK_BLUE
    tracksScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    tracksScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tracksScroll.Parent = tracksFrame
    local tsLayout = Instance.new("UIListLayout"); tsLayout.Padding = UDim.new(0, 2); tsLayout.Parent = tracksScroll

    -- Кнопка добавления трека
    local addTrackFrame = Instance.new("Frame")
    addTrackFrame.Size = UDim2.new(1, -8, 0, 26)
    addTrackFrame.Position = UDim2.new(0, 4, 1, -28)
    addTrackFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    addTrackFrame.BorderSizePixel = 0
    addTrackFrame.Parent = tracksFrame
    local atfc = Instance.new("UICorner"); atfc.CornerRadius = UDim.new(0, 4); atfc.Parent = addTrackFrame

    local addIdInput = Instance.new("TextBox")
    addIdInput.Size = UDim2.new(1, -60, 1, 0)
    addIdInput.Position = UDim2.new(0, 0, 0, 0)
    addIdInput.BackgroundTransparency = 1
    addIdInput.PlaceholderText = "Audio ID..."
    addIdInput.PlaceholderColor3 = TEXT_GRAY
    addIdInput.Text = ""
    addIdInput.TextColor3 = TEXT_WHITE
    addIdInput.Font = Enum.Font.Gotham
    addIdInput.TextSize = 11
    addIdInput.ClearTextOnFocus = false
    addIdInput.Parent = addTrackFrame

    local addTrackBtn = Instance.new("TextButton")
    addTrackBtn.Size = UDim2.new(0, 56, 1, 0)
    addTrackBtn.Position = UDim2.new(1, -56, 0, 0)
    addTrackBtn.BackgroundColor3 = VK_BLUE
    addTrackBtn.Text = "Добавить"
    addTrackBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    addTrackBtn.Font = Enum.Font.GothamBold
    addTrackBtn.TextSize = 10
    addTrackBtn.Parent = addTrackFrame
    local atbc = Instance.new("UICorner"); atbc.CornerRadius = UDim.new(0, 4); atbc.Parent = addTrackBtn

    -- =========================================
    -- ОЧЕРЕДЬ (UI)
    -- =========================================
    local queueFrame = Instance.new("ScrollingFrame")
    queueFrame.Size = UDim2.new(1, 0, 1, 0)
    queueFrame.BackgroundTransparency = 1
    queueFrame.ScrollBarThickness = 2
    queueFrame.ScrollBarImageColor3 = VK_BLUE
    queueFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    queueFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    queueFrame.Visible = false
    queueFrame.Parent = contentFrame
    local qLayout = Instance.new("UIListLayout"); qLayout.Padding = UDim.new(0, 2); qLayout.Parent = queueFrame

    -- =========================================
    -- ФУНКЦИИ
    -- =========================================
    local function formatTime(seconds)
        if not seconds or seconds ~= seconds then return "0:00" end
        local m = math.floor(seconds / 60)
        local s = math.floor(seconds % 60)
        return string.format("%d:%02d", m, s)
    end

    local function updateNowPlaying(track)
        if track then
            trackTitle.Text = track.name
            trackArtist.Text = track.artist or "Unknown"
        else
            trackTitle.Text = "Ничего не играет"
            trackArtist.Text = "—"
        end
    end

    local function updatePlayButton()
        playBtn.Text = isPlaying and "⏸" or "▶"
    end

    local function playTrack(track, queueIdx)
        if not track then return end
        currentTrack = track
        currentQueueIndex = queueIdx or currentQueueIndex
        sound:Stop()
        sound.SoundId = "rbxassetid://" .. track.id
        sound:Play()
        isPlaying = true
        trackStartTime = tick()
        updateNowPlaying(track)
        updatePlayButton()
    end

    local function togglePlay()
        if not currentTrack then
            if #queue > 0 then playTrack(queue[1], 1) end
            return
        end
        if isPlaying then
            sound:Pause()
            isPlaying = false
        else
            sound:Resume()
            isPlaying = true
        end
        updatePlayButton()
    end

    local function nextTrack()
        if #queue == 0 then return end
        if shuffleMode then
            local newIdx = math.random(1, #queue)
            playTrack(queue[newIdx], newIdx)
        else
            currentQueueIndex = currentQueueIndex % #queue + 1
            playTrack(queue[currentQueueIndex], currentQueueIndex)
        end
    end

    local function prevTrack()
        if #queue == 0 then return end
        currentQueueIndex = currentQueueIndex - 1
        if currentQueueIndex < 1 then currentQueueIndex = #queue end
        playTrack(queue[currentQueueIndex], currentQueueIndex)
    end

    -- =========================================
    -- РЕНДЕР СПИСКОВ
    -- =========================================
    local function renderPlaylists()
        for _, child in ipairs(plListFrame:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        for i, pl in ipairs(playlists) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 24)
            btn.BackgroundColor3 = (i == activePlaylistIndex) and VK_BLUE or Color3.fromRGB(40, 40, 50)
            btn.Text = "  " .. pl.name
            btn.TextColor3 = TEXT_WHITE
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 10
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.Parent = plListFrame
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 3); c.Parent = btn
            btn.MouseButton1Click:Connect(function()
                activePlaylistIndex = i
                renderPlaylists()
                renderTracks()
                saveState()
            end)
        end
    end

    local function renderTracks()
        for _, child in ipairs(tracksScroll:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        local pl = playlists[activePlaylistIndex]
        if not pl then return end
        for i, track in ipairs(pl.tracks) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -4, 0, 26)
            btn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
            btn.Text = ""
            btn.Parent = tracksScroll
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 3); c.Parent = btn

            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, -60, 1, 0); nameLbl.Position = UDim2.new(0, 6, 0, 0)
            nameLbl.BackgroundTransparency = 1; nameLbl.Text = track.name
            nameLbl.TextColor3 = TEXT_WHITE; nameLbl.Font = Enum.Font.Gotham
            nameLbl.TextSize = 10; nameLbl.TextXAlignment = Enum.TextXAlignment.Left
            nameLbl.TextTruncate = Enum.TextTruncate.AtEnd; nameLbl.Parent = btn

            local playLbl = Instance.new("TextButton")
            playLbl.Size = UDim2.new(0, 24, 1, 0); playLbl.Position = UDim2.new(1, -24, 0, 0)
            playLbl.BackgroundTransparency = 1; playLbl.Text = "▶"
            playLbl.TextColor3 = VK_BLUE; playLbl.Font = Enum.Font.GothamBold
            playLbl.TextSize = 12; playLbl.Parent = btn
            playLbl.MouseButton1Click:Connect(function()
                if not table.find(queue, track) then table.insert(queue, track) end
                playTrack(track)
                saveState()
            end)

            local delLbl = Instance.new("TextButton")
            delLbl.Size = UDim2.new(0, 20, 1, 0); delLbl.Position = UDim2.new(1, -46, 0, 0)
            delLbl.BackgroundTransparency = 1; delLbl.Text = "X"
            delLbl.TextColor3 = Color3.fromRGB(255, 100, 100); delLbl.Font = Enum.Font.GothamBold
            delLbl.TextSize = 10; delLbl.Parent = btn
            delLbl.MouseButton1Click:Connect(function()
                table.remove(pl.tracks, i)
                renderTracks()
                saveState()
            end)
        end
    end

    local function renderQueue()
        for _, child in ipairs(queueFrame:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        for i, track in ipairs(queue) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -4, 0, 26)
            btn.BackgroundColor3 = (i == currentQueueIndex) and Color3.fromRGB(40, 60, 100) or Color3.fromRGB(35, 35, 42)
            btn.Text = ""
            btn.Parent = queueFrame
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 3); c.Parent = btn

            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, -60, 1, 0); nameLbl.Position = UDim2.new(0, 6, 0, 0)
            nameLbl.BackgroundTransparency = 1; nameLbl.Text = (i == currentQueueIndex and "▶ " or "") .. track.name
            nameLbl.TextColor3 = TEXT_WHITE; nameLbl.Font = Enum.Font.Gotham
            nameLbl.TextSize = 10; nameLbl.TextXAlignment = Enum.TextXAlignment.Left
            nameLbl.TextTruncate = Enum.TextTruncate.AtEnd; nameLbl.Parent = btn

            local delLbl = Instance.new("TextButton")
            delLbl.Size = UDim2.new(0, 20, 1, 0); delLbl.Position = UDim2.new(1, -24, 0, 0)
            delLbl.BackgroundTransparency = 1; delLbl.Text = "X"
            delLbl.TextColor3 = Color3.fromRGB(255, 100, 100); delLbl.Font = Enum.Font.GothamBold
            delLbl.TextSize = 10; delLbl.Parent = btn
            delLbl.MouseButton1Click:Connect(function()
                table.remove(queue, i)
                renderQueue()
                saveState()
            end)

            btn.MouseButton1Click:Connect(function()
                playTrack(track, i)
                saveState()
            end)
        end
        queueTabBtn.Text = "Очередь (" .. #queue .. ")"
    end

    -- =========================================
    -- ОБНОВЛЕНИЕ ПРОГРЕССА
    -- =========================================
    api.RunService.RenderStepped:Connect(function()
        if isPlaying and sound.TimeLength > 0 then
            local pct = math.clamp(sound.TimePosition / sound.TimeLength, 0, 1)
            progressFill.Size = UDim2.new(pct, 0, 1, 0)
            timeText.Text = formatTime(sound.TimePosition) .. " / " .. formatTime(sound.TimeLength)
        end
    end)

    -- =========================================
    -- СОБЫТИЯ
    -- =========================================
    addTrackBtn.MouseButton1Click:Connect(function()
        local clean = addIdInput.Text:gsub("%D", "")
        if clean == "" then return end
        local pl = playlists[activePlaylistIndex]
        if not pl then return end
        table.insert(pl.tracks, { id = clean, name = "Custom Track", artist = "Unknown" })
        addIdInput.Text = ""
        renderTracks()
        saveState()
    end)

    playBtn.MouseButton1Click:Connect(function()
        togglePlay()
    end)

    nextBtn.MouseButton1Click:Connect(function()
        nextTrack()
    end)

    prevBtn.MouseButton1Click:Connect(function()
        prevTrack()
    end)

    shuffleBtn.MouseButton1Click:Connect(function()
        shuffleMode = not shuffleMode
        shuffleBtn.BackgroundColor3 = shuffleMode and VK_BLUE or Color3.fromRGB(40, 40, 50)
        saveState()
    end)

    repeatBtn.MouseButton1Click:Connect(function()
        if repeatMode == "off" then
            repeatMode = "all"; repeatBtn.Text = "🔁"; repeatBtn.BackgroundColor3 = VK_BLUE
        elseif repeatMode == "all" then
            repeatMode = "one"; repeatBtn.Text = "🔂"
        else
            repeatMode = "off"; repeatBtn.Text = "🔁"; repeatBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        end
        saveState()
    end)

    addToQueueBtn.MouseButton1Click:Connect(function()
        local clean = addIdInput.Text:gsub("%D", "")
        if clean == "" then return end
        table.insert(queue, { id = clean, name = "Custom Track", artist = "Unknown" })
        addIdInput.Text = ""
        renderQueue()
        saveState()
    end)

    -- Переключение вкладок
    playlistTabBtn.MouseButton1Click:Connect(function()
        playlistsFrame.Visible = true; queueFrame.Visible = false
        playlistTabBtn.BackgroundColor3 = VK_BLUE; queueTabBtn.BackgroundColor3 = BG_CARD
    end)

    queueTabBtn.MouseButton1Click:Connect(function()
        playlistsFrame.Visible = false; queueFrame.Visible = true
        queueTabBtn.BackgroundColor3 = VK_BLUE; playlistTabBtn.BackgroundColor3 = BG_CARD
        renderQueue()
    end)

    -- Автовоспроизведение следующего
    sound.Ended:Connect(function()
        if repeatMode == "one" then
            sound:Play()
        elseif repeatMode == "all" then
            nextTrack()
        else
            if currentQueueIndex < #queue then
                nextTrack()
            else
                isPlaying = false
                updatePlayButton()
            end
        end
    end)

    -- =========================================
    -- ИНИЦИАЛИЗАЦИЯ
    -- =========================================
    renderPlaylists()
    renderTracks()
    renderQueue()

    api.onLoad = function(data)
        playlists = data.playlists or playlists
        activePlaylistIndex = data.activePlaylistIndex or 1
        queue = data.queue or {}
        currentQueueIndex = data.currentQueueIndex or 1
        shuffleMode = data.shuffleMode or false
        repeatMode = data.repeatMode or "off"
        sound.Volume = data.volume or 0.5
        renderPlaylists()
        renderTracks()
        renderQueue()
    end

    api.RegisterCleanup(function()
        if sound then sound:Destroy() end
    end)
end