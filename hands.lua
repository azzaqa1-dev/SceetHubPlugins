return function(api)
    local tab = api.CreateTab("Hands & ESP")
    
    local handsPanel = api.CreatePanel(tab, "VIEWMODEL & HANDS", 250, 290)
    local espPanel = api.CreatePanel(tab, "PLAYERS & BOT ESP", 250, 320)

    local config = {
        -- Настройки рук и оружия
        handsEnabled = false,
        handsMaterial = Enum.Material.ForceField,
        handsColor = api.Theme.Accent,
        handsTrans = 0.2,
        weaponChams = true,
        removeSleeves = true,

        -- Фильтры и настройки ESP
        espEnabled = false,
        chamsEnabled = false,
        showEnemies = true,
        showTeammates = false,
        showNPCs = true,
        maxDistance = 1500,
        
        boxes = true,
        healthBar = true,
        names = true,
        weapon = true,
        distance = true,

        enemyColor = Color3.fromRGB(255, 60, 60),
        teamColor = Color3.fromRGB(0, 200, 255),
        npcColor = Color3.fromRGB(255, 180, 0),
        textColor = Color3.fromRGB(255, 255, 255)
    }

    local origHandsProps = {}
    local function restoreHands()
        for part, props in pairs(origHandsProps) do
            if part and part.Parent then
                part.Material = props.Material
                part.Color = props.Color
                part.Transparency = props.Transparency
                if part:IsA("MeshPart") and props.TextureID then
                    part.TextureID = props.TextureID
                end
            end
        end
        table.clear(origHandsProps)
    end

    -- === ПАНЕЛЬ 1: НАСТРОЙКИ РУК ===
    api.CreateCheckbox(handsPanel, "Enable Custom Hands", config.handsEnabled, function(v)
        config.handsEnabled = v
        if not v then restoreHands() end
    end)
    api.CreateCheckbox(handsPanel, "Apply to Weapon", config.weaponChams, function(v)
        config.weaponChams = v
        if not v then restoreHands() end
    end)
    api.CreateCheckbox(handsPanel, "Hide Sleeves/Texture", config.removeSleeves, function(v)
        config.removeSleeves = v
        if not v then restoreHands() end
    end)
    api.CreateSlider(handsPanel, "Transparency", 0, 9, 2, function(v)
        config.handsTrans = v / 10
    end)
    api.CreateColorPreset(handsPanel, "Hands Color", {
        api.Theme.Accent,
        Color3.fromRGB(0, 255, 180),
        Color3.fromRGB(255, 0, 120),
        Color3.fromRGB(140, 0, 255),
        Color3.fromRGB(255, 255, 255)
    }, function(c)
        config.handsColor = c
    end)

    local materials = {
        {name = "Mat: ForceField", mat = Enum.Material.ForceField},
        {name = "Mat: Neon", mat = Enum.Material.Neon},
        {name = "Mat: Glass", mat = Enum.Material.Glass},
        {name = "Mat: SmoothPlastic", mat = Enum.Material.SmoothPlastic}
    }
    for _, item in ipairs(materials) do
        api.CreateCheckbox(handsPanel, item.name, config.handsMaterial == item.mat, function(v)
            if v then config.handsMaterial = item.mat end
        end)
    end
    -- === ПАНЕЛЬ 2: НАСТРОЙКИ ESP И ФИЛЬТРОВ ===
    api.CreateCheckbox(espPanel, "Enable 2D ESP", config.espEnabled, function(v) config.espEnabled = v end)
    api.CreateCheckbox(espPanel, "Enable Chams", config.chamsEnabled, function(v) config.chamsEnabled = v end)
    api.CreateCheckbox(espPanel, "Show Enemies", config.showEnemies, function(v) config.showEnemies = v end)
    api.CreateCheckbox(espPanel, "Show Teammates", config.showTeammates, function(v) config.showTeammates = v end)
    api.CreateCheckbox(espPanel, "Show Bots / NPCs", config.showNPCs, function(v) config.showNPCs = v end)
    api.CreateSlider(espPanel, "Max Distance", 100, 3000, config.maxDistance, function(v) config.maxDistance = v end)
    api.CreateCheckbox(espPanel, "2D Box", config.boxes, function(v) config.boxes = v end)
    api.CreateCheckbox(espPanel, "Health Bar", config.healthBar, function(v) config.healthBar = v end)
    api.CreateCheckbox(espPanel, "Name & Weapon", config.names, function(v)
        config.names = v
        config.weapon = v
    end)
    api.CreateCheckbox(espPanel, "Distance", config.distance, function(v) config.distance = v end)

    -- === СЛУЖЕБНЫЕ ФУНКЦИИ ===
    local Players = game:GetService("Players")
    local localPlayer = Players.LocalPlayer
    local trackedModels = {}
    local espCache = {}
    local chamsCache = {}

    local function createEspObjects()
        local obj = {
            boxOutline = api.Drawing.new("Square"),
            box = api.Drawing.new("Square"),
            hpBg = api.Drawing.new("Line"),
            hpBar = api.Drawing.new("Line"),
            name = api.Drawing.new("Text"),
            weapon = api.Drawing.new("Text"),
            dist = api.Drawing.new("Text")
        }
        obj.boxOutline.Thickness = 3
        obj.boxOutline.Filled = false
        obj.boxOutline.Color = Color3.new(0, 0, 0)
        obj.box.Thickness = 1
        obj.box.Filled = false
        obj.hpBg.Thickness = 4
        obj.hpBg.Color = Color3.new(0, 0, 0)
        obj.hpBar.Thickness = 2
        for _, txt in ipairs({obj.name, obj.weapon, obj.dist}) do
            txt.Size = 12
            txt.Center = true
            txt.Outline = true
        end
        obj.name.Size = 13
        return obj
    end

    local function hideEsp(obj)
        for _, v in pairs(obj) do v.Visible = false end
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
    local function evaluateTarget(model)
        local player = Players:GetPlayerFromCharacter(model)
        if player then
            if player == localPlayer then return false end
            local isTeammate = (player.Team ~= nil and localPlayer.Team ~= nil and player.Team == localPlayer.Team)
            if isTeammate then
                return config.showTeammates, config.teamColor, player.DisplayName
            else
                return config.showEnemies, config.enemyColor, player.DisplayName
            end
        else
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
        hl.OutlineColor = Color3.new(1, 1, 1)
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
    end

    local armKeywords = {"arm", "hand", "glove", "sleeve", "viewmodel"}
    local function applyViewmodelStyle(cam)
        if not config.handsEnabled then return end
        local containers = {cam}
        if localPlayer and localPlayer.Character then
            table.insert(containers, localPlayer.Character)
        end

        for _, container in ipairs(containers) do
            for _, obj in ipairs(container:GetDescendants()) do
                if obj:IsA("BasePart") then
                    local lowerName = obj.Name:lower()
                    local isToolPart = obj:FindFirstAncestorOfClass("Tool") ~= nil
                    local isArm = (container == cam)
                    if not isArm then
                        for _, kw in ipairs(armKeywords) do
                            if lowerName:find(kw) then isArm = true break end
                        end
                    end

                    if isArm or (config.weaponChams and isToolPart) then
                        if not origHandsProps[obj] then
                            origHandsProps[obj] = {
                                Material = obj.Material,
                                Color = obj.Color,
                                Transparency = obj.Transparency,
                                TextureID = obj:IsA("MeshPart") and obj.TextureID or nil
                            }
                        end
                        obj.Material = config.handsMaterial
                        obj.Color = config.handsColor
                        obj.Transparency = config.handsTrans
                        if obj:IsA("MeshPart") and config.removeSleeves then
                            obj.TextureID = ""
                        end
                    end
                elseif config.removeSleeves and obj:IsA("Shirt") and obj.Parent == localPlayer.Character then
                    obj.ShirtTemplate = ""
                end
            end
        end
    end

    local renderConn = api.RunService.RenderStepped:Connect(function()
        local cam = api.Workspace.CurrentCamera
        if not cam then return end
        applyViewmodelStyle(cam)

        for model, hum in pairs(trackedModels) do
            if not model or not model.Parent then cleanupModel(model) continue end
            if not espCache[model] then espCache[model] = createEspObjects() end

            local obj = espCache[model]
            local hrp = hum.RootPart or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            if not hrp or hum.Health <= 0 then
                hideEsp(obj)
                updateChams(model, false)
                continue
            end

            local allowed, targetColor, displayName = evaluateTarget(model)
            local dist = (cam.CFrame.Position - hrp.Position).Magnitude
            if not allowed or dist > config.maxDistance then
                hideEsp(obj)
                updateChams(model, false)
                continue
            end

            updateChams(model, config.chamsEnabled, targetColor)

            if not config.espEnabled then hideEsp(obj) continue end
            local topPos, onTop = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
            local botPos, onBot = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.5, 0))
            if not onTop and not onBot then hideEsp(obj) continue end

            local height = math.abs(botPos.Y - topPos.Y)
            local width = height * 0.55
            local x, y = topPos.X - (width / 2), topPos.Y

            obj.boxOutline.Visible = config.boxes
            obj.box.Visible = config.boxes
            if config.boxes then
                obj.boxOutline.Position = Vector2.new(x, y)
                obj.boxOutline.Size = Vector2.new(width, height)
                obj.box.Color = targetColor
                obj.box.Position = Vector2.new(x, y)
                obj.box.Size = Vector2.new(width, height)
            end

            obj.hpBg.Visible = config.healthBar
            obj.hpBar.Visible = config.healthBar
            if config.healthBar then
                local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                obj.hpBg.From = Vector2.new(x - 5, y - 1)
                obj.hpBg.To = Vector2.new(x - 5, y + height + 1)
                obj.hpBar.From = Vector2.new(x - 5, (y + height) - (height * hp))
                obj.hpBar.To = Vector2.new(x - 5, y + height)
                obj.hpBar.Color = Color3.fromHSV(hp * 0.33, 1, 1)
            end

            obj.name.Visible = config.names
            if config.names then
                obj.name.Text = displayName
                obj.name.Color = config.textColor
                obj.name.Position = Vector2.new(x + width / 2, y - 16)
            end

            local bottomY = y + height + 2
            obj.weapon.Visible = config.weapon
            if config.weapon then
                local tool = model:FindFirstChildOfClass("Tool")
                obj.weapon.Text = tool and tool.Name:upper() or "NONE"
                obj.weapon.Color = config.textColor
                obj.weapon.Position = Vector2.new(x + width / 2, bottomY)
                bottomY = bottomY + 13
            end

            obj.dist.Visible = config.distance
            if config.distance then
                obj.dist.Text = math.floor(dist) .. "m"
                obj.dist.Color = Color3.fromRGB(180, 180, 180)
                obj.dist.Position = Vector2.new(x + width / 2, bottomY)
            end
        end
    end)

    api.RegisterCleanup(function()
        renderConn:Disconnect()
        descAddedConn:Disconnect()
        descRemovingConn:Disconnect()
        restoreHands()
        for model in pairs(trackedModels) do cleanupModel(model) end
    end)
end
