return function(api)
    -- ════════════════════════════════════════════════════════════════
    -- IDLE CIVILIZATION — Idle/Management game
    -- 6 эпох, 36 зданий, 29 технологий, престиж, офлайн-прогресс
    -- ════════════════════════════════════════════════════════════════
    
    local UIS = game:GetService("UserInputService")
    local HS  = game:GetService("HttpService")
    local RS  = api.RunService or game:GetService("RunService")
    
    -- ════════════════════════════════════════════════════════════════
    -- 1. ДАННЫЕ: РЕСУРСЫ
    -- ════════════════════════════════════════════════════════════════
    
    local RES_ORDER = {"food", "wood", "stone", "gold", "science"}
    
    local RESOURCES = {
        food    = {name="Food",    icon="🍖", color=Color3.fromRGB(230,130,80)},
        wood    = {name="Wood",    icon="🪵", color=Color3.fromRGB(150,110,70)},
        stone   = {name="Stone",   icon="🪨", color=Color3.fromRGB(160,160,170)},
        gold    = {name="Gold",    icon="💰", color=Color3.fromRGB(240,200,60)},
        science = {name="Science", icon="🔬", color=Color3.fromRGB(100,180,255)},
    }
    
    -- ════════════════════════════════════════════════════════════════
    -- 2. ДАННЫЕ: ЗДАНИЯ (36 = 6 на эпоху)
    -- ════════════════════════════════════════════════════════════════
    
    local BUILDINGS = {
        -- Эпоха 1: Stone Age
        {id="forager",  name="Forager Hut",     epoch=1, cost={food=10,  wood=5},                  prod={food=0.5},              desc="Gathers berries and roots"},
        {id="woodcut",  name="Woodcutter Camp", epoch=1, cost={food=15,  wood=10},                 prod={wood=0.5},              desc="Chops trees for lumber"},
        {id="stonepit", name="Stone Pit",       epoch=1, cost={wood=20,  food=10},                 prod={stone=0.3},             desc="Digs up basic stones"},
        {id="tribe",    name="Tribal Circle",   epoch=1, cost={food=30,  stone=20},                prod={science=0.2},           desc="Elders share knowledge"},
        {id="trading",  name="Trading Post",    epoch=1, cost={wood=40,  stone=30},                prod={gold=0.3},              desc="Barters with nomads"},
        {id="hunters",  name="Hunters Lodge",   epoch=1, cost={wood=50,  stone=40},                prod={food=1},                desc="Organized hunting parties"},
        -- Эпоха 2: Bronze Age
        {id="farm",     name="Farm",            epoch=2, cost={wood=100, stone=50},                prod={food=2},                desc="Cultivated fields"},
        {id="lumber",   name="Lumber Mill",     epoch=2, cost={food=100, stone=80},                prod={wood=2},                desc="Processes raw timber"},
        {id="quarry",   name="Quarry",          epoch=2, cost={wood=150, gold=100},                prod={stone=1.5},             desc="Extracts building stone"},
        {id="smelter",  name="Smelter",         epoch=2, cost={stone=200, wood=100},               prod={gold=1},                desc="Smelts ore into gold"},
        {id="library",  name="Library",         epoch=2, cost={wood=200, gold=150},                prod={science=1},             desc="Stores scrolls and tablets"},
        {id="bazaar",   name="Bazaar",          epoch=2, cost={food=150, gold=200},                prod={gold=2},                desc="Bustling marketplace"},
        -- Эпоха 3: Iron Age
        {id="irrig",    name="Irrigation",      epoch=3, cost={stone=500, gold=300},               prod={food=5},                desc="Channels water to fields"},
        {id="sawmill",  name="Sawmill",         epoch=3, cost={food=500, gold=400},                prod={wood=5},                desc="Mass timber production"},
        {id="ironmine", name="Iron Mine",       epoch=3, cost={wood=600, gold=500},                prod={stone=4},               desc="Deep iron ore extraction"},
        {id="forge",    name="Forge",           epoch=3, cost={stone=800, wood=400},               prod={gold=4},                desc="Weapons and tools for sale"},
        {id="academy",  name="Academy",         epoch=3, cost={wood=800, gold=600},                prod={science=3},             desc="Formal education center"},
        {id="market",   name="Grand Market",    epoch=3, cost={food=700, gold=800},                prod={gold=5},                desc="Regional trade hub"},
        -- Эпоха 4: Medieval
        {id="windmill", name="Windmill",        epoch=4, cost={wood=2000, stone=1500},             prod={food=12},               desc="Grinds grain with wind"},
        {id="lumberyd", name="Lumberyard",      epoch=4, cost={food=2000, gold=1500},              prod={wood=12},               desc="Industrial timber yard"},
        {id="deepq",    name="Deep Quarry",     epoch=4, cost={wood=2500, gold=2000},              prod={stone=10},              desc="Mines deeper veins"},
        {id="mint",     name="Mint",            epoch=4, cost={stone=3000, gold=2500},             prod={gold=8},                desc="Coins currency"},
        {id="univ",     name="University",      epoch=4, cost={wood=3000, gold=2500},              prod={science=8},             desc="Higher learning"},
        {id="bank",     name="Bank",            epoch=4, cost={food=2500, gold=4000},              prod={gold=15},               desc="Stores and lends gold"},
        -- Эпоха 5: Industrial
        {id="facfarm",  name="Factory Farm",    epoch=5, cost={gold=10000, stone=8000},            prod={food=30},               desc="Mass food production"},
        {id="powersaw", name="Power Saw",       epoch=5, cost={food=10000, gold=8000},             prod={wood=30},               desc="Steam-powered sawing"},
        {id="coalmine", name="Coal Mine",       epoch=5, cost={wood=12000, gold=10000},            prod={stone=25},              desc="Coal for industry"},
        {id="steel",    name="Steel Works",     epoch=5, cost={stone=15000, gold=12000},           prod={gold=20},               desc="Steel production"},
        {id="lab",      name="Laboratory",      epoch=5, cost={wood=12000, gold=15000},            prod={science=20},            desc="Scientific research"},
        {id="stock",    name="Stock Exchange",  epoch=5, cost={food=15000, gold=20000},            prod={gold=35},               desc="Financial markets"},
        -- Эпоха 6: Digital
        {id="hydro",    name="Hydroponics",     epoch=6, cost={gold=50000, science=20000},         prod={food=80},               desc="Soilless farming"},
        {id="autolog",  name="Auto-Logger",     epoch=6, cost={food=50000, science=20000},         prod={wood=80},               desc="Automated forestry"},
        {id="diamond",  name="Diamond Drill",   epoch=6, cost={wood=60000, science=25000},         prod={stone=70},              desc="Ultra-hard drills"},
        {id="crypto",   name="Crypto Mine",     epoch=6, cost={stone=70000, science=30000},        prod={gold=60},               desc="Digital currency mining"},
        {id="ailab",    name="AI Lab",          epoch=6, cost={wood=70000, gold=50000},            prod={science=50},            desc="Machine learning research"},
        {id="quantum",  name="Quantum Fund",    epoch=6, cost={gold=100000, science=40000},        prod={gold=80},               desc="Algorithmic trading"},
    }
    
    -- Индекс по id
    local BUILDING_BY_ID = {}
    for _, b in ipairs(BUILDINGS) do BUILDING_BY_ID[b.id] = b end
    
    -- ════════════════════════════════════════════════════════════════
    -- 3. ДАННЫЕ: ТЕХНОЛОГИИ (29)
    -- ════════════════════════════════════════════════════════════════
    
    local TECHS = {
        -- Эпоха 1
        {id="fire",     name="Fire Mastery",         epoch=1, cost={science=50},    effects={food=1.25},                desc="+25% food production"},
        {id="tools",    name="Tool Crafting",        epoch=1, cost={science=80},    effects={wood=1.25},                desc="+25% wood production"},
        {id="trade1",   name="Primitive Trade",      epoch=1, cost={science=100},   effects={gold=1.25},                desc="+25% gold production"},
        {id="oral",     name="Oral Tradition",       epoch=1, cost={science=120},   effects={science=1.25},             desc="+25% science production"},
        {id="hunt",     name="Hunting Tactics",      epoch=1, cost={science=150},   effects={food=1.5, gold=1.1},       desc="+50% food, +10% gold"},
        -- Эпоха 2
        {id="bronze",   name="Bronze Working",       epoch=2, cost={science=300},   effects={stone=1.25},               desc="+25% stone production"},
        {id="writing",  name="Writing",              epoch=2, cost={science=500},   effects={science=1.5},              desc="+50% science production"},
        {id="math",     name="Mathematics",          epoch=2, cost={science=800},   effects={food=1.15, wood=1.15, stone=1.15, gold=1.15, science=1.15}, desc="+15% ALL production"},
        {id="wheel",    name="The Wheel",            epoch=2, cost={science=1000},  effects={wood=1.5, stone=1.3},      desc="+50% wood, +30% stone"},
        {id="irrig2",   name="Irrigation Methods",   epoch=2, cost={science=1200},  effects={food=1.5},                 desc="+50% food production"},
        -- Эпоха 3
        {id="iron",     name="Iron Working",         epoch=3, cost={science=3000},  effects={gold=1.5},                 desc="+50% gold production"},
        {id="philo",    name="Philosophy",           epoch=3, cost={science=5000},  effects={science=1.5},              desc="+50% science production"},
        {id="engin",    name="Engineering",          epoch=3, cost={science=7000},  effects={stone=1.5, wood=1.3},      desc="+50% stone, +30% wood"},
        {id="currency", name="Currency",             epoch=3, cost={science=9000},  effects={gold=1.75},                desc="+75% gold production"},
        {id="aqua",     name="Aqueducts",            epoch=3, cost={science=12000}, effects={food=1.75},                desc="+75% food production"},
        -- Эпоха 4
        {id="banking",  name="Banking",              epoch=4, cost={science=30000}, effects={gold=2},                   desc="+100% gold production"},
        {id="univ2",    name="Universities",         epoch=4, cost={science=40000}, effects={science=2},                desc="+100% science production"},
        {id="windmill2",name="Windmills",            epoch=4, cost={science=35000}, effects={food=2},                   desc="+100% food production"},
        {id="guilds",   name="Guilds",               epoch=4, cost={science=50000}, effects={food=1.5, wood=1.5, stone=1.5, gold=1.5, science=1.5}, desc="+50% ALL production"},
        {id="printing", name="Printing Press",       epoch=4, cost={science=70000}, effects={science=2.5, gold=1.25},   desc="+150% science, +25% gold"},
        -- Эпоха 5
        {id="steam",    name="Steam Power",          epoch=5, cost={science=200000}, effects={food=3, wood=3, stone=3, gold=3, science=3}, desc="+200% ALL production"},
        {id="electric", name="Electricity",          epoch=5, cost={science=300000}, effects={science=3},              desc="+200% science production"},
        {id="massprod", name="Mass Production",      epoch=5, cost={science=400000}, effects={food=3, wood=3},         desc="+200% food & wood"},
        {id="steelind", name="Steel Industry",       epoch=5, cost={science=500000}, effects={stone=3, gold=2},        desc="+200% stone, +100% gold"},
        {id="chem",     name="Chemistry",            epoch=5, cost={science=600000}, effects={food=2.5, wood=2.5, stone=2.5, gold=2.5, science=2.5}, desc="+150% ALL production"},
        -- Эпоха 6
        {id="comp",     name="Computers",            epoch=6, cost={science=2000000}, effects={science=4},             desc="+300% science production"},
        {id="internet", name="Internet",             epoch=6, cost={science=3000000}, effects={gold=4},                desc="+300% gold production"},
        {id="automat",  name="Automation",           epoch=6, cost={science=5000000}, effects={food=4, wood=4, stone=4, gold=4, science=4}, desc="+300% ALL production"},
        {id="ai",       name="Artificial Intelligence", epoch=6, cost={science=8000000}, effects={science=6},          desc="+500% science production"},
        {id="quantumc", name="Quantum Computing",    epoch=6, cost={science=15000000}, effects={food=5, wood=5, stone=5, gold=5, science=5}, desc="+400% ALL production"},
    }
    
    -- ════════════════════════════════════════════════════════════════
    -- 4. ДАННЫЕ: ЭПОХИ
    -- ════════════════════════════════════════════════════════════════
    
    local EPOCHS = {
        {id=1, name="Stone Age",    mult=1.0,  req=nil},
        {id=2, name="Bronze Age",   mult=1.5,  req={
            buildings={forager=5, woodcut=5, stonepit=3},
            resources={food=500, wood=500, stone=300, science=200}
        }},
        {id=3, name="Iron Age",     mult=2.5,  req={
            buildings={farm=10, lumber=10, quarry=5},
            resources={food=5000, wood=5000, stone=3000, gold=2000, science=2000}
        }},
        {id=4, name="Medieval",     mult=4.0,  req={
            buildings={irrig=15, sawmill=15, ironmine=10},
            resources={food=50000, wood=50000, stone=30000, gold=25000, science=20000}
        }},
        {id=5, name="Industrial",   mult=7.0,  req={
            buildings={windmill=20, lumberyd=20, deepq=15, mint=10},
            resources={food=500000, wood=500000, stone=300000, gold=250000, science=200000}
        }},
        {id=6, name="Digital Age",  mult=12.0, req={
            buildings={facfarm=25, powersaw=25, coalmine=20, steel=15, lab=10},
            resources={food=1e7, wood=1e7, stone=5e6, gold=5e6, science=3e6}
        }},
    }
    
    -- ════════════════════════════════════════════════════════════════
    -- 5. СОСТОЯНИЕ ИГРЫ
    -- ════════════════════════════════════════════════════════════════
    
    local function newState()
        local s = {
            resources    = {food=0, wood=0, stone=0, gold=0, science=0},
            buildings    = {},
            techs        = {},
            epoch        = 1,
            prestige     = 0,
            totalPrestige= 0,
            totalEarned  = {food=0, wood=0, stone=0, gold=0, science=0},
            playtime     = 0,
            clicks       = 0,
            _offlineDt   = nil,
        }
        for _, b in ipairs(BUILDINGS) do s.buildings[b.id] = 0 end
        return s
    end
    
    local state = newState()
    
    -- ════════════════════════════════════════════════════════════════
    -- 6. СОХРАНЕНИЕ / ЗАГРУЗКА
    -- ════════════════════════════════════════════════════════════════
    
    local SAVE_FILE = "idle_civ_v1.json"
    local hasFileAPI = (writefile and readfile and isfile)
    
    local function saveGame()
        if not hasFileAPI then return end
        local data = {
            resources     = state.resources,
            buildings     = state.buildings,
            techs         = state.techs,
            epoch         = state.epoch,
            prestige      = state.prestige,
            totalPrestige = state.totalPrestige,
            totalEarned   = state.totalEarned,
            playtime      = state.playtime,
            clicks        = state.clicks,
            savedAt       = tick(),
        }
        pcall(function() writefile(SAVE_FILE, HS:JSONEncode(data)) end)
    end
    
    local function loadGame()
        if not hasFileAPI then return end
        if not isfile(SAVE_FILE) then return end
        local ok, data = pcall(function() return HS:JSONDecode(readfile(SAVE_FILE)) end)
        if not ok or type(data) ~= "table" then return end
        
        state.resources     = data.resources     or state.resources
        state.buildings     = data.buildings     or state.buildings
        state.techs         = data.techs         or state.techs
        state.epoch         = data.epoch         or 1
        state.prestige      = data.prestige      or 0
        state.totalPrestige = data.totalPrestige or 0
        state.totalEarned   = data.totalEarned   or state.totalEarned
        state.playtime      = data.playtime      or 0
        state.clicks        = data.clicks        or 0
        
        -- Offline progress (capped at 4h)
        if data.savedAt then
            local dt = math.min(tick() - data.savedAt, 4 * 3600)
            if dt > 10 then state._offlineDt = dt end
        end
    end
    
    loadGame()
    
    -- ════════════════════════════════════════════════════════════════
    -- 7. УТИЛИТЫ И РАСЧЁТЫ
    -- ════════════════════════════════════════════════════════════════
    
    local SUFFIX = {"", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"}
    
    local function fmt(n)
        if n == nil then return "0" end
        if n == 0 then return "0" end
        local neg = n < 0
        if neg then n = -n end
        local i = 1
        while n >= 1000 and i < #SUFFIX do
            n = n / 1000
            i = i + 1
        end
        local s
        if i == 1 then s = string.format("%d", math.floor(n))
        else s = string.format("%.2f%s", n, SUFFIX[i]) end
        return (neg and "-" or "") .. s
    end
    
    local function getBuildingCount(id) return state.buildings[id] or 0 end
    
    local function totalBuildings()
        local t = 0
        for _, b in ipairs(BUILDINGS) do t = t + getBuildingCount(b.id) end
        return t
    end
    
    local function buildingCost(b, count)
        local mult = 1.15 ^ count
        local c = {}
        for k, v in pairs(b.cost) do c[k] = math.ceil(v * mult) end
        return c
    end
    
    local function canAfford(cost)
        for k, v in pairs(cost) do
            if (state.resources[k] or 0) < v then return false end
        end
        return true
    end
    
    local function payCost(cost)
        for k, v in pairs(cost) do state.resources[k] = state.resources[k] - v end
    end
    
    local function techMult(resId)
        local m = 1
        for _, t in ipairs(TECHS) do
            if state.techs[t.id] and t.effects[resId] then
                m = m * t.effects[resId]
            end
        end
        return m
    end
    
    local function epochMult()
        local e = EPOCHS[state.epoch] or EPOCHS[1]
        return e.mult
    end
    
    local function prestigeMult() return 1 + state.prestige * 0.02 end
    
    local function globalMult() return epochMult() * prestigeMult() end
    
    local function getProduction(resId)
        local perSec = 0
        for _, b in ipairs(BUILDINGS) do
            local count = getBuildingCount(b.id)
            if count > 0 and b.prod[resId] then
                perSec = perSec + b.prod[resId] * count
            end
        end
        return perSec * techMult(resId) * globalMult()
    end
    
    local function canAdvanceEpoch()
        local e = EPOCHS[state.epoch + 1]
        if not e or not e.req then return false end
        for id, n in pairs(e.req.buildings or {}) do
            if getBuildingCount(id) < n then return false end
        end
        for id, n in pairs(e.req.resources or {}) do
            if (state.resources[id] or 0) < n then return false end
        end
        return true
    end
    
    local function getPrestigeGain()
        local total = 0
        for _, v in pairs(state.totalEarned) do total = total + v end
        local base = math.floor(math.sqrt(total / 10000))
        return math.max(0, base - state.totalPrestige)
    end
    
    local function doPrestige()
        local gain = getPrestigeGain()
        if gain <= 0 then return false end
        local keep = {
            prestige = state.prestige + gain,
            totalPrestige = state.totalPrestige + gain,
            playtime = state.playtime,
            clicks = state.clicks,
        }
        state = newState()
        state.prestige = keep.prestige
        state.totalPrestige = keep.totalPrestige
        state.playtime = keep.playtime
        state.clicks = keep.clicks
        saveGame()
        return true
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 8. OFFLINE PROGRESS
    -- ════════════════════════════════════════════════════════════════
    
    if state._offlineDt then
        local dt = state._offlineDt
        for _, r in ipairs(RES_ORDER) do
            local rate = getProduction(r)
            local gain = rate * dt
            state.resources[r]   = (state.resources[r]   or 0) + gain
            state.totalEarned[r] = (state.totalEarned[r] or 0) + gain
        end
        state._offlineDt = nil
        api.Log(string.format("Idle Civ: Offline +%.0f sec of production", dt))
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 9. UI: ГЛАВНОЕ ОКНО
    -- ════════════════════════════════════════════════════════════════
    
    local parentGui = (gethui and gethui()) or (api.Player and api.Player:WaitForChild("PlayerGui")) or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "IdleCiv_Game"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Enabled = false
    gui.Parent = parentGui
    
    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.new(0, 900, 0, 650)
    main.Position = UDim2.new(0.5, -450, 0.5, -325)
    main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    main.BorderSizePixel = 0
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
    local mainStroke = Instance.new("UIStroke", main)
    mainStroke.Color = Color3.fromRGB(60, 60, 75)
    mainStroke.Thickness = 1
    
    -- Title bar
    local titleBar = Instance.new("Frame", main)
    titleBar.Size = UDim2.new(1, 0, 0, 36)
    titleBar.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    titleBar.BorderSizePixel = 0
    Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)
    local titleFill = Instance.new("Frame", titleBar)
    titleFill.Size = UDim2.new(1, 0, 0, 12)
    titleFill.Position = UDim2.new(0, 0, 1, -12)
    titleFill.BackgroundColor3 = titleBar.BackgroundColor3
    titleFill.BorderSizePixel = 0
    
    local titleLbl = Instance.new("TextLabel", titleBar)
    titleLbl.Size = UDim2.new(1, -90, 1, 0)
    titleLbl.Position = UDim2.new(0, 14, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "⚒ Idle Civilization"
    titleLbl.TextColor3 = Color3.fromRGB(230, 230, 240)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local closeBtn = Instance.new("TextButton", titleBar)
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -32, 0.5, -14)
    closeBtn.BackgroundColor3 = Color3.fromRGB(55, 30, 35)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.BorderSizePixel = 0
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)
    closeBtn.MouseButton1Click:Connect(function() gui.Enabled = false end)
    
    -- Drag
    local dragging, dragStart, startPos = false, nil, nil
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    
    -- ════════════════════════════════════════════════════════════════
    -- 10. UI: RESOURCES BAR
    -- ════════════════════════════════════════════════════════════════
    
    local resBar = Instance.new("Frame", main)
    resBar.Size = UDim2.new(1, -16, 0, 56)
    resBar.Position = UDim2.new(0, 8, 0, 44)
    resBar.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    resBar.BorderSizePixel = 0
    Instance.new("UICorner", resBar).CornerRadius = UDim.new(0, 6)
    
    local resLayout = Instance.new("UIListLayout", resBar)
    resLayout.FillDirection = Enum.FillDirection.Horizontal
    resLayout.Padding = UDim.new(0, 6)
    resLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    resLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    
    local resLabels = {}
    for _, rid in ipairs(RES_ORDER) do
        local r = RESOURCES[rid]
        local frame = Instance.new("Frame", resBar)
        frame.Size = UDim2.new(0, 155, 1, 0)
        frame.BackgroundTransparency = 1
        
        local icon = Instance.new("TextLabel", frame)
        icon.Size = UDim2.new(0, 30, 1, 0)
        icon.BackgroundTransparency = 1
        icon.Text = r.icon
        icon.TextSize = 22
        icon.Font = Enum.Font.Gotham
        
        local val = Instance.new("TextLabel", frame)
        val.Size = UDim2.new(1, -34, 1, 0)
        val.Position = UDim2.new(0, 34, 0, 0)
        val.BackgroundTransparency = 1
        val.Text = "0"
        val.TextColor3 = r.color
        val.Font = Enum.Font.GothamBold
        val.TextSize = 14
        val.TextXAlignment = Enum.TextXAlignment.Left
        
        resLabels[rid] = val
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 11. UI: TAB BAR
    -- ════════════════════════════════════════════════════════════════
    
    local tabBar = Instance.new("Frame", main)
    tabBar.Size = UDim2.new(1, -16, 0, 34)
    tabBar.Position = UDim2.new(0, 8, 0, 108)
    tabBar.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    tabBar.BorderSizePixel = 0
    Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 6)
    
    local tabLayout = Instance.new("UIListLayout", tabBar)
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    Instance.new("UIPadding", tabBar).PaddingLeft = UDim.new(0, 6)
    
    local TABS = {
        {id="buildings", name="🏗 Buildings"},
        {id="research",  name="🔬 Research"},
        {id="epoch",     name="🏛 Epoch"},
        {id="prestige",  name="✨ Prestige"},
        {id="stats",     name="📊 Stats"},
    }
    
    local tabButtons = {}
    local currentTab = "buildings"
    
    -- ════════════════════════════════════════════════════════════════
    -- 12. UI: CONTENT
    -- ════════════════════════════════════════════════════════════════
    
    local contentFrame = Instance.new("ScrollingFrame", main)
    contentFrame.Size = UDim2.new(1, -16, 1, -230)
    contentFrame.Position = UDim2.new(0, 8, 0, 148)
    contentFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    contentFrame.BorderSizePixel = 0
    contentFrame.ScrollBarThickness = 6
    contentFrame.ScrollBarImageColor3 = Color3.fromRGB(85, 85, 100)
    contentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    contentFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    contentFrame.ScrollingDirection = Enum.ScrollingDirection.Y
    Instance.new("UICorner", contentFrame).CornerRadius = UDim.new(0, 6)
    
    local contentLayout = Instance.new("UIListLayout", contentFrame)
    contentLayout.Padding = UDim.new(0, 6)
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    
    local contentPad = Instance.new("UIPadding", contentFrame)
    contentPad.PaddingLeft = UDim.new(0, 8)
    contentPad.PaddingRight = UDim.new(0, 8)
    contentPad.PaddingTop = UDim.new(0, 8)
    contentPad.PaddingBottom = UDim.new(0, 8)
    
    -- ════════════════════════════════════════════════════════════════
    -- 13. UI: STATUS BAR
    -- ════════════════════════════════════════════════════════════════
    
    local statusBar = Instance.new("Frame", main)
    statusBar.Size = UDim2.new(1, -16, 0, 30)
    statusBar.Position = UDim2.new(0, 8, 1, -38)
    statusBar.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    statusBar.BorderSizePixel = 0
    Instance.new("UICorner", statusBar).CornerRadius = UDim.new(0, 6)
    
    local statusLbl = Instance.new("TextLabel", statusBar)
    statusLbl.Size = UDim2.new(1, -16, 1, 0)
    statusLbl.Position = UDim2.new(0, 8, 0, 0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = ""
    statusLbl.TextColor3 = Color3.fromRGB(180, 180, 190)
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.TextSize = 12
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    -- ════════════════════════════════════════════════════════════════
    -- 14. КАРТОЧКИ / УТИЛИТЫ UI
    -- ════════════════════════════════════════════════════════════════
    
    local orderCounter = 0
    local function nextOrder() orderCounter = orderCounter + 1; return orderCounter end
    
    local function clearContent()
        for _, c in ipairs(contentFrame:GetChildren()) do
            if c:IsA("Frame") or c:IsA("TextButton") or c:IsA("TextLabel") then
                c:Destroy()
            end
        end
        orderCounter = 0
    end
    
    local function makeCard(height)
        local card = Instance.new("Frame", contentFrame)
        card.Size = UDim2.new(1, -6, 0, height)
        card.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
        card.BorderSizePixel = 0
        card.LayoutOrder = nextOrder()
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
        return card
    end
    
    local function makeLabel(parent, pos, size, text, color, font, textSize)
        local lbl = Instance.new("TextLabel", parent)
        lbl.Position = pos
        lbl.Size = size
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = color or Color3.fromRGB(220,220,230)
        lbl.Font = font or Enum.Font.Gotham
        lbl.TextSize = textSize or 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        return lbl
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 15. ССЫЛКИ ДЛЯ ОБНОВЛЕНИЯ (без полного re-render)
    -- ════════════════════════════════════════════════════════════════
    
    local refs = {
        buildings = {}, -- id -> {nameLbl, costLbl, buyBtn}
        techs     = {}, -- id -> {buyBtn, costLbl}
        epoch     = {}, -- {advBtn, reqLbl}
        prestige  = {}, -- {gainLbl, pBtn}
        stats     = {}, -- {lbl}
    }
    
    -- ════════════════════════════════════════════════════════════════
    -- 16. ДЕЙСТВИЯ
    -- ════════════════════════════════════════════════════════════════
    
    local fullRender -- forward
    
    local function tryBuyBuilding(b)
        local count = getBuildingCount(b.id)
        local cost = buildingCost(b, count)
        if canAfford(cost) then
            payCost(cost)
            state.buildings[b.id] = count + 1
            saveGame()
            -- update reference
            local r = refs.buildings[b.id]
            if r then
                r.nameLbl.Text = string.format("%s  (owned: %d)", b.name, getBuildingCount(b.id))
            end
            -- refund if needed; else no full re-render
        end
    end
    
    local function tryResearch(t)
        if state.techs[t.id] then return end
        if canAfford(t.cost) then
            payCost(t.cost)
            state.techs[t.id] = true
            saveGame()
            fullRender()
        end
    end
    
    local function tryAdvanceEpoch()
        if not canAdvanceEpoch() then return end
        state.epoch = state.epoch + 1
        saveGame()
        fullRender()
    end
    
    local function tryPrestige()
        if doPrestige() then fullRender() end
    end
    
    local function gather()
        local mult = (1 + totalBuildings() * 0.1) * globalMult()
        local gains = {
            food    = 1.0 * mult,
            wood    = 1.0 * mult,
            stone   = 0.5 * mult,
            gold    = 0.2 * mult,
            science = 0.1 * mult,
        }
        for k, v in pairs(gains) do
            state.resources[k]   = (state.resources[k]   or 0) + v
            state.totalEarned[k] = (state.totalEarned[k] or 0) + v
        end
        state.clicks = state.clicks + 1
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 17. RENDERERS
    -- ════════════════════════════════════════════════════════════════
    
    local function formatCost(cost)
        local parts = {}
        for _, rid in ipairs(RES_ORDER) do
            if cost[rid] then
                table.insert(parts, string.format("%s %s", fmt(cost[rid]), RESOURCES[rid].name))
            end
        end
        return table.concat(parts, " · ")
    end
    
    local function renderBuildings()
        refs.buildings = {}
        refs.techs = {}
        refs.epoch = {}
        refs.prestige = {}
        refs.stats = {}
        
        -- Gather card
        do
            local card = makeCard(60)
            local gl = makeLabel(card, UDim2.new(0,12,0,6), UDim2.new(0.6,0,0,22), "⛏ Gather manually", Color3.fromRGB(220,220,240), Enum.Font.GothamBold, 14)
            local gl2 = makeLabel(card, UDim2.new(0,12,0,26), UDim2.new(0.6,0,0,18), "Click to gain resources instantly", Color3.fromRGB(150,150,160), Enum.Font.Gotham, 11)
            local gb = Instance.new("TextButton", card)
            gb.Size = UDim2.new(0, 160, 0, 42)
            gb.Position = UDim2.new(1, -172, 0.5, -21)
            gb.BackgroundColor3 = Color3.fromRGB(40, 100, 60)
            gb.Text = "GATHER"
            gb.TextColor3 = Color3.fromRGB(220, 255, 220)
            gb.Font = Enum.Font.GothamBold
            gb.TextSize = 13
            gb.BorderSizePixel = 0
            Instance.new("UICorner", gb).CornerRadius = UDim.new(0, 4)
            gb.MouseButton1Click:Connect(gather)
        end
        
        -- Buildings
        for _, b in ipairs(BUILDINGS) do
            if state.epoch >= b.epoch or getBuildingCount(b.id) > 0 then
                local card = makeCard(64)
                local owned = getBuildingCount(b.id)
                
                local nl = makeLabel(card, UDim2.new(0,12,0,6), UDim2.new(1,-190,0,20),
                    string.format("%s  (owned: %d)", b.name, owned),
                    Color3.fromRGB(230,230,240), Enum.Font.GothamBold, 13)
                
                local dl = makeLabel(card, UDim2.new(0,12,0,26), UDim2.new(1,-190,0,16),
                    b.desc, Color3.fromRGB(150,150,160), Enum.Font.Gotham, 11)
                
                local prodParts = {}
                for res, amt in pairs(b.prod) do
                    table.insert(prodParts, string.format("+%.1f %s/s", amt, res))
                end
                local pl = makeLabel(card, UDim2.new(0,12,0,44), UDim2.new(1,-190,0,14),
                    table.concat(prodParts, ", "), Color3.fromRGB(120,200,120), Enum.Font.Gotham, 10)
                
                local cost = buildingCost(b, owned)
                local affordable = canAfford(cost)
                
                local costLbl = makeLabel(card, UDim2.new(1,-180,1,-18), UDim2.new(0,160,0,14),
                    formatCost(cost),
                    affordable and Color3.fromRGB(180,220,180) or Color3.fromRGB(220,150,150),
                    Enum.Font.Gotham, 10)
                costLbl.TextXAlignment = Enum.TextXAlignment.Center
                
                local buyBtn = Instance.new("TextButton", card)
                buyBtn.Size = UDim2.new(0, 160, 0, 46)
                buyBtn.Position = UDim2.new(1, -172, 0.5, -23)
                buyBtn.BackgroundColor3 = affordable and Color3.fromRGB(40,120,60) or Color3.fromRGB(60,40,40)
                buyBtn.Text = "BUY"
                buyBtn.TextColor3 = affordable and Color3.fromRGB(220,255,220) or Color3.fromRGB(255,200,200)
                buyBtn.Font = Enum.Font.GothamBold
                buyBtn.TextSize = 13
                buyBtn.BorderSizePixel = 0
                Instance.new("UICorner", buyBtn).CornerRadius = UDim.new(0, 4)
                buyBtn.MouseButton1Click:Connect(function() tryBuyBuilding(b) end)
                
                refs.buildings[b.id] = {nameLbl=nl, costLbl=costLbl, buyBtn=buyBtn}
            end
        end
        
        -- Locked preview
        for _, b in ipairs(BUILDINGS) do
            if b.epoch > state.epoch then
                local card = makeCard(44)
                makeLabel(card, UDim2.new(0,12,0,10), UDim2.new(1,-24,0,24),
                    string.format("🔒 Next unlock: %s (Epoch %d)", b.name, b.epoch),
                    Color3.fromRGB(120,120,130), Enum.Font.Gotham, 12)
                break
            end
        end
    end
    
    local function renderResearch()
        for _, t in ipairs(TECHS) do
            if state.epoch >= t.epoch then
                local researched = state.techs[t.id]
                local card = makeCard(56)
                
                makeLabel(card, UDim2.new(0,12,0,6), UDim2.new(1,-230,0,20),
                    t.name .. (researched and "  ✓" or ""),
                    researched and Color3.fromRGB(120,220,120) or Color3.fromRGB(230,230,240),
                    Enum.Font.GothamBold, 13)
                
                makeLabel(card, UDim2.new(0,12,0,26), UDim2.new(1,-230,0,16),
                    t.desc, Color3.fromRGB(150,150,160), Enum.Font.Gotham, 11)
                
                if not researched then
                    local affordable = canAfford(t.cost)
                    local btn = Instance.new("TextButton", card)
                    btn.Size = UDim2.new(0, 210, 0, 40)
                    btn.Position = UDim2.new(1, -222, 0.5, -20)
                    btn.BackgroundColor3 = affordable and Color3.fromRGB(40,80,140) or Color3.fromRGB(40,40,50)
                    btn.TextColor3 = affordable and Color3.fromRGB(220,230,255) or Color3.fromRGB(150,150,160)
                    btn.Font = Enum.Font.GothamBold
                    btn.TextSize = 11
                    btn.BorderSizePixel = 0
                    btn.Text = formatCost(t.cost)
                    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
                    btn.MouseButton1Click:Connect(function() tryResearch(t) end)
                    refs.techs[t.id] = {buyBtn=btn}
                end
            end
        end
    end
    
    local function renderEpoch()
        local epoch = EPOCHS[state.epoch]
        local nextE = EPOCHS[state.epoch + 1]
        
        do
            local card = makeCard(90)
            makeLabel(card, UDim2.new(0,12,0,10), UDim2.new(1,-24,0,22),
                string.format("Current: %s (×%.1f production)", epoch.name, epoch.mult),
                Color3.fromRGB(220,220,240), Enum.Font.GothamBold, 14)
            makeLabel(card, UDim2.new(0,12,0,36), UDim2.new(1,-24,0,16),
                string.format("Prestige bonus: ×%.2f", prestigeMult()),
                Color3.fromRGB(180,180,200), Enum.Font.Gotham, 12)
        end
        
        if nextE then
            local reqCount = 0
            for _ in pairs(nextE.req.buildings or {}) do reqCount = reqCount + 1 end
            for _ in pairs(nextE.req.resources or {}) do reqCount = reqCount + 1 end
            local cardHeight = 80 + reqCount * 18 + 20
            local card = makeCard(cardHeight)
            
            makeLabel(card, UDim2.new(0,12,0,10), UDim2.new(1,-24,0,22),
                string.format("Next: %s (×%.1f production)", nextE.name, nextE.mult),
                Color3.fromRGB(200,200,240), Enum.Font.GothamBold, 14)
            
            makeLabel(card, UDim2.new(0,12,0,34), UDim2.new(1,-24,0,16),
                "Requirements:", Color3.fromRGB(220,220,230), Enum.Font.GothamBold, 12)
            
            local lines = {}
            for id, n in pairs(nextE.req.buildings or {}) do
                local cur = getBuildingCount(id)
                table.insert(lines, string.format("  %s: %d / %d %s", id, cur, n, cur >= n and "✓" or ""))
            end
            for id, n in pairs(nextE.req.resources or {}) do
                local cur = state.resources[id] or 0
                table.insert(lines, string.format("  %s: %s / %s %s", id, fmt(cur), fmt(n), cur >= n and "✓" or ""))
            end
            
            local reqLbl = makeLabel(card, UDim2.new(0,12,0,52), UDim2.new(1,-24,0,14*reqCount),
                table.concat(lines, "\n"),
                Color3.fromRGB(180,180,190), Enum.Font.Gotham, 11)
            reqLbl.TextYAlignment = Enum.TextYAlignment.Top
            
            local canAdv = canAdvanceEpoch()
            local btn = Instance.new("TextButton", card)
            btn.Size = UDim2.new(0, 240, 0, 38)
            btn.Position = UDim2.new(1, -252, 1, -46)
            btn.BackgroundColor3 = canAdv and Color3.fromRGB(150,110,45) or Color3.fromRGB(50,50,60)
            btn.TextColor3 = canAdv and Color3.fromRGB(255,240,200) or Color3.fromRGB(150,150,160)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 12
            btn.BorderSizePixel = 0
            btn.Text = canAdv and "▶ ADVANCE EPOCH" or "Requirements not met"
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
            btn.MouseButton1Click:Connect(tryAdvanceEpoch)
            refs.epoch.advBtn = btn
        else
            local card = makeCard(80)
            makeLabel(card, UDim2.new(0,12,0,20), UDim2.new(1,-24,0,40),
                "🏆 Maximum epoch reached!\nKeep building, researching, and prestiging.",
                Color3.fromRGB(240,210,120), Enum.Font.GothamBold, 14)
        end
    end
    
    local function renderPrestige()
        local gain = getPrestigeGain()
        local card = makeCard(180)
        
        makeLabel(card, UDim2.new(0,12,0,10), UDim2.new(1,-24,0,22),
            "✨ Prestige System", Color3.fromRGB(220,180,255), Enum.Font.GothamBold, 15)
        
        makeLabel(card, UDim2.new(0,12,0,36), UDim2.new(1,-24,0,70),
            string.format(
                "Prestige points: %d (+%.0f%% all production)\nTotal prestige earned: %d\n\nPrestige resets all progress except prestige points.\nEach point = +2%% permanent bonus to ALL production.",
                state.prestige, state.prestige * 2, state.totalPrestige
            ),
            Color3.fromRGB(200,200,210), Enum.Font.Gotham, 12).TextYAlignment = Enum.TextYAlignment.Top
        
        local gainLbl = makeLabel(card, UDim2.new(0,12,0,130), UDim2.new(1,-24,0,20),
            string.format("Gain if reset: +%d points", gain),
            gain > 0 and Color3.fromRGB(150,255,150) or Color3.fromRGB(200,150,150),
            Enum.Font.GothamBold, 13)
        refs.prestige.gainLbl = gainLbl
        
        local pBtn = Instance.new("TextButton", card)
        pBtn.Size = UDim2.new(0, 220, 0, 36)
        pBtn.Position = UDim2.new(1, -232, 1, -44)
        pBtn.BackgroundColor3 = gain > 0 and Color3.fromRGB(100,40,140) or Color3.fromRGB(40,40,50)
        pBtn.TextColor3 = gain > 0 and Color3.fromRGB(240,220,255) or Color3.fromRGB(150,150,160)
        pBtn.Font = Enum.Font.GothamBold
        pBtn.TextSize = 13
        pBtn.BorderSizePixel = 0
        pBtn.Text = "PRESTIGE NOW"
        Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 4)
        pBtn.MouseButton1Click:Connect(tryPrestige)
        refs.prestige.pBtn = pBtn
    end
    
    local function renderStats()
        local lines = {}
        table.insert(lines, "📊 Game Statistics")
        table.insert(lines, "")
        table.insert(lines, string.format("Epoch: %s (×%.1f)", EPOCHS[state.epoch].name, EPOCHS[state.epoch].mult))
        table.insert(lines, string.format("Prestige: %d points (×%.2f)", state.prestige, prestigeMult()))
        local t = math.floor(state.playtime)
        local h, m, s = math.floor(t/3600), math.floor((t%3600)/60), t%60
        local timeStr = h > 0 and string.format("%dh %dm %ds", h, m, s) or
                        m > 0 and string.format("%dm %ds", m, s) or
                        string.format("%ds", s)
        table.insert(lines, string.format("Playtime: %s", timeStr))
        table.insert(lines, string.format("Manual clicks: %d", state.clicks))
        table.insert(lines, string.format("Total buildings: %d", totalBuildings()))
        table.insert(lines, "")
        table.insert(lines, "Production per second:")
        for _, rid in ipairs(RES_ORDER) do
            table.insert(lines, string.format("  %s %s: %.2f/s", RESOURCES[rid].icon, RESOURCES[rid].name, getProduction(rid)))
        end
        table.insert(lines, "")
        table.insert(lines, "Total earned (lifetime):")
        for _, rid in ipairs(RES_ORDER) do
            table.insert(lines, string.format("  %s %s: %s", RESOURCES[rid].icon, RESOURCES[rid].name, fmt(state.totalEarned[rid] or 0)))
        end
        
        local card = makeCard(22 * #lines + 20)
        local lbl = makeLabel(card, UDim2.new(0,12,0,10), UDim2.new(1,-24,1,-20),
            table.concat(lines, "\n"), Color3.fromRGB(200,200,215), Enum.Font.Gotham, 12)
        lbl.TextYAlignment = Enum.TextYAlignment.Top
        refs.stats.lbl = lbl
    end
    
    fullRender = function()
        clearContent()
        if currentTab == "buildings" then renderBuildings()
        elseif currentTab == "research" then renderResearch()
        elseif currentTab == "epoch" then renderEpoch()
        elseif currentTab == "prestige" then renderPrestige()
        elseif currentTab == "stats" then renderStats()
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 18. TAB SWITCHING
    -- ════════════════════════════════════════════════════════════════
    
    local function setTab(tabId)
        currentTab = tabId
        for id, btn in pairs(tabButtons) do
            if id == tabId then
                btn.BackgroundColor3 = Color3.fromRGB(50, 50, 62)
                btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                btn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
                btn.TextColor3 = Color3.fromRGB(150, 150, 160)
            end
        end
        fullRender()
    end
    
    for _, tdef in ipairs(TABS) do
        local btn = Instance.new("TextButton", tabBar)
        btn.Size = UDim2.new(0, 130, 0, 24)
        btn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
        btn.Text = tdef.name
        btn.TextColor3 = Color3.fromRGB(150, 150, 160)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.BorderSizePixel = 0
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        btn.MouseButton1Click:Connect(function() setTab(tdef.id) end)
        tabButtons[tdef.id] = btn
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 19. LIVE UPDATE (без полного re-render)
    -- ════════════════════════════════════════════════════════════════
    
    local function updateLive()
        -- Resource labels
        for _, rid in ipairs(RES_ORDER) do
            if resLabels[rid] then
                resLabels[rid].Text = fmt(state.resources[rid] or 0)
            end
        end
        
        -- Status bar
        local totalRate = 0
        for _, rid in ipairs(RES_ORDER) do totalRate = totalRate + getProduction(rid) end
        statusLbl.Text = string.format(
            "Epoch: %s (×%.1f)  ·  Prestige: %d (×%.2f)  ·  Total production: %.1f/s",
            EPOCHS[state.epoch].name,
            EPOCHS[state.epoch].mult,
            state.prestige,
            prestigeMult(),
            totalRate
        )
        
        -- Building button colors
        for id, r in pairs(refs.buildings) do
            local b = BUILDING_BY_ID[id]
            if b and r.buyBtn and r.buyBtn.Parent then
                local cost = buildingCost(b, getBuildingCount(id))
                local affordable = canAfford(cost)
                r.buyBtn.BackgroundColor3 = affordable and Color3.fromRGB(40,120,60) or Color3.fromRGB(60,40,40)
                r.buyBtn.TextColor3 = affordable and Color3.fromRGB(220,255,220) or Color3.fromRGB(255,200,200)
                r.costLbl.Text = formatCost(cost)
                r.costLbl.TextColor3 = affordable and Color3.fromRGB(180,220,180) or Color3.fromRGB(220,150,150)
            end
        end
        
        -- Tech buttons
        for _, t in ipairs(TECHS) do
            local r = refs.techs[t.id]
            if r and r.buyBtn and r.buyBtn.Parent and not state.techs[t.id] then
                local affordable = canAfford(t.cost)
                r.buyBtn.BackgroundColor3 = affordable and Color3.fromRGB(40,80,140) or Color3.fromRGB(40,40,50)
                r.buyBtn.TextColor3 = affordable and Color3.fromRGB(220,230,255) or Color3.fromRGB(150,150,160)
                r.buyBtn.Text = formatCost(t.cost)
            end
        end
        
        -- Epoch advance button
        if refs.epoch.advBtn and refs.epoch.advBtn.Parent then
            local canAdv = canAdvanceEpoch()
            refs.epoch.advBtn.BackgroundColor3 = canAdv and Color3.fromRGB(150,110,45) or Color3.fromRGB(50,50,60)
            refs.epoch.advBtn.TextColor3 = canAdv and Color3.fromRGB(255,240,200) or Color3.fromRGB(150,150,160)
            refs.epoch.advBtn.Text = canAdv and "▶ ADVANCE EPOCH" or "Requirements not met"
        end
        
        -- Prestige
        if refs.prestige.gainLbl and refs.prestige.gainLbl.Parent then
            local g = getPrestigeGain()
            refs.prestige.gainLbl.Text = string.format("Gain if reset: +%d points", g)
            refs.prestige.gainLbl.TextColor3 = g > 0 and Color3.fromRGB(150,255,150) or Color3.fromRGB(200,150,150)
            if refs.prestige.pBtn and refs.prestige.pBtn.Parent then
                refs.prestige.pBtn.BackgroundColor3 = g > 0 and Color3.fromRGB(100,40,140) or Color3.fromRGB(40,40,50)
                refs.prestige.pBtn.TextColor3 = g > 0 and Color3.fromRGB(240,220,255) or Color3.fromRGB(150,150,160)
            end
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 20. TICK
    -- ════════════════════════════════════════════════════════════════
    
    local lastTick = tick()
    local lastSave = 0
    local lastTabRefresh = 0
    
    local conn = RS.Heartbeat:Connect(function()
        local now = tick()
        local dt = now - lastTick
        lastTick = now
        if not gui.Enabled then return end
        
        dt = math.min(dt, 1)
        for _, rid in ipairs(RES_ORDER) do
            local rate = getProduction(rid)
            local gain = rate * dt
            state.resources[rid]   = (state.resources[rid]   or 0) + gain
            state.totalEarned[rid] = (state.totalEarned[rid] or 0) + gain
        end
        state.playtime = state.playtime + dt
        
        updateLive()
        
        -- Periodic save
        if now - lastSave > 15 then
            lastSave = now
            saveGame()
        end
        
        -- Refresh stats tab every 1s
        if currentTab == "stats" and now - lastTabRefresh > 1 then
            lastTabRefresh = now
            renderStats()
        end
    end)
    
    -- Initial tab
    setTab("buildings")
    
    -- ════════════════════════════════════════════════════════════════
    -- 21. ИНТЕГРАЦИЯ С API (кнопки в плагин-меню)
    -- ════════════════════════════════════════════════════════════════
    
    local tab = api.CreateTab("Civilization")
    local panel = api.CreatePanel(tab, "IDLE CIVILIZATION", 250, 240)
    
    api.CreateButton(panel, "Open Game", function()
        gui.Enabled = not gui.Enabled
        if gui.Enabled then
            lastTick = tick()
            updateLive()
        end
    end)
    
    api.CreateButton(panel, "Save Game", function()
        saveGame()
        api.Log("Idle Civ: Game saved")
    end)
    
    api.CreateButton(panel, "Reset Save (HARD)", function()
        if hasFileAPI and isfile and isfile(SAVE_FILE) then
            pcall(function() delfile(SAVE_FILE) end)
        end
        state = newState()
        fullRender()
        api.Log("Idle Civ: Save reset")
    end)
    
    -- ════════════════════════════════════════════════════════════════
    -- 22. CLEANUP
    -- ════════════════════════════════════════════════════════════════
    
    api.RegisterCleanup(function()
        pcall(function() conn:Disconnect() end)
        saveGame()
        pcall(function() gui:Destroy() end)
    end)
end