return function(api)
    local tab = api.CreateTab("Killfeed")
    local panel = api.CreatePanel(tab, "KILLFEED BANNER", 250, 220)

    local config = {
        enabled = false,
        lifeTime = 4.0,
        maxItems = 5,
        yOffset = 45,
        accentColor = api.Theme.Accent
    }

    api.CreateCheckbox(panel, "Enable Killfeed", config.enabled, function(v) config.enabled = v end)
    api.CreateSlider(panel, "Banner Time (sec)", 2, 10, 4, function(v) config.lifeTime = v end)
    api.CreateSlider(panel, "Max Banners", 3, 8, 5, function(v) config.maxItems = v end)
    api.CreateSlider(panel, "Top Offset", 20, 200, 45, function(v) config.yOffset = v end)
    api.CreateColorPreset(panel, "Accent Strip", {
        api.Theme.Accent,
        Color3.fromRGB(255, 50, 80),
        Color3.fromRGB(0, 255, 180),
        Color3.fromRGB(0, 200, 255)
    }, function(c) config.accentColor = c end)

    local Players = game:GetService("Players")
    local localPlayer = Players.LocalPlayer
    local banners = {}

    local function pushKill(victimName, dist)
        if not config.enabled then return end
        local killerName = localPlayer and localPlayer.DisplayName or "Player"
        local textStr = string.format("%s  [KILL]  %s (%dm)", killerName, victimName, math.floor(dist))

        local bg = api.Drawing.new("Square")
        bg.Filled = true
        bg.Color = Color3.fromRGB(15, 15, 20)
        bg.Transparency = 0.85

        local strip = api.Drawing.new("Square")
        strip.Filled = true
        strip.Color = config.accentColor
        strip.Transparency = 1

        local txt = api.Drawing.new("Text")
        txt.Text = textStr
        txt.Size = 13
        txt.Color = Color3.new(1, 1, 1)
        txt.Outline = true

        table.insert(banners, 1, {
            bg = bg,
            strip = strip,
            txt = txt,
            width = math.max(180, #textStr * 7.2),
            startTime = os.clock()
        })

        if #banners > config.maxItems then
            local old = table.remove(banners)
            old.bg:Remove()
            old.strip:Remove()
            old.txt:Remove()
        end
    end

    local hooked = {}
    local function hookHum(hum)
        if not hum:IsA("Humanoid") or hooked[hum] then return end
        hooked[hum] = hum.Died:Connect(function()
            local model = hum.Parent
            if not model or (localPlayer and model == localPlayer.Character) then return end
            local plr = Players:GetPlayerFromCharacter(model)
            local name = plr and plr.DisplayName or model.Name
            local myRoot = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
            local targetRoot = hum.RootPart or model:FindFirstChild("HumanoidRootPart")
            local dist = (myRoot and targetRoot) and (myRoot.Position - targetRoot.Position).Magnitude or 0
            pushKill(name, dist)
        end)
    end

    for _, d in ipairs(api.Workspace:GetDescendants()) do hookHum(d) end
    local addConn = api.Workspace.DescendantAdded:Connect(hookHum)

    local renderConn = api.RunService.RenderStepped:Connect(function()
        local cam = api.Workspace.CurrentCamera
        if not cam then return end
        local now = os.clock()
        local screenW = cam.ViewportSize.X

        for i = #banners, 1, -1 do
            local b = banners[i]
            local age = now - b.startTime
            if age >= config.lifeTime or not config.enabled then
                b.bg:Remove()
                b.strip:Remove()
                b.txt:Remove()
                table.remove(banners, i)
            else
                local alpha = math.clamp((config.lifeTime - age) * 2, 0, 1)
                local x = screenW - b.width - 20
                local y = config.yOffset + (i - 1) * 28

                b.bg.Visible = true
                b.bg.Position = Vector2.new(x, y)
                b.bg.Size = Vector2.new(b.width, 22)
                b.bg.Transparency = 0.85 * alpha

                b.strip.Visible = true
                b.strip.Color = config.accentColor
                b.strip.Position = Vector2.new(x + b.width - 3, y)
                b.strip.Size = Vector2.new(3, 22)
                b.strip.Transparency = alpha

                b.txt.Visible = true
                b.txt.Position = Vector2.new(x + 8, y + 4)
                b.txt.Transparency = alpha
            end
        end
    end)

    api.RegisterCleanup(function()
        renderConn:Disconnect()
        addConn:Disconnect()
        for _, c in pairs(hooked) do c:Disconnect() end
        for _, b in ipairs(banners) do
            b.bg:Remove()
            b.strip:Remove()
            b.txt:Remove()
        end
        table.clear(banners)
    end)
end
