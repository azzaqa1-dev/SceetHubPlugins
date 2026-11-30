return function(api)
    -- ════════════════════════════════════════════════════════════════
    -- TETRIS — Block Collapse
    -- 3 modes, 8 upgrades, save/load, PvP vs AI
    -- ════════════════════════════════════════════════════════════════
    
    local UIS = game:GetService("UserInputService")
    local HS  = game:GetService("HttpService")
    local RS  = api.RunService or game:GetService("RunService")
    local Players = game:GetService("Players")
    
    local COLS, ROWS = 10, 20
    local CELL_MAIN = 26
    local CELL_PVP  = 22
    
    -- ════════════════════════════════════════════════════════════════
    -- 1. PIECES (cells relative to top-left of bbox)
    -- ════════════════════════════════════════════════════════════════
    
    local PIECE_DEFS = {
        I = {size=4, cells={{0,1},{1,1},{2,1},{3,1}}, color=Color3.fromRGB(80,220,220)},
        O = {size=2, cells={{0,0},{1,0},{0,1},{1,1}}, color=Color3.fromRGB(240,220,80)},
        T = {size=3, cells={{1,0},{0,1},{1,1},{2,1}}, color=Color3.fromRGB(180,90,220)},
        S = {size=3, cells={{1,0},{2,0},{0,1},{1,1}}, color=Color3.fromRGB(100,220,100)},
        Z = {size=3, cells={{0,0},{1,0},{1,1},{2,1}}, color=Color3.fromRGB(230,90,90)},
        J = {size=3, cells={{0,0},{0,1},{1,1},{2,1}}, color=Color3.fromRGB(90,140,240)},
        L = {size=3, cells={{2,0},{0,1},{1,1},{2,1}}, color=Color3.fromRGB(240,160,80)},
    }
    local PIECE_KEYS = {"I","O","T","S","Z","J","L"}
    
    local function rotateCells(cells, size)
        local out = {}
        for _, c in ipairs(cells) do
            table.insert(out, {size - 1 - c[2], c[1]})
        end
        return out
    end
    
    local function getRotations(key)
        local def = PIECE_DEFS[key]
        local rot0 = def.cells
        local rot1 = rotateCells(rot0, def.size)
        local rot2 = rotateCells(rot1, def.size)
        local rot3 = rotateCells(rot2, def.size)
        return {rot0, rot1, rot2, rot3}
    end
    
    local PIECE_ROTATIONS = {}
    for _, k in ipairs(PIECE_KEYS) do
        PIECE_ROTATIONS[k] = getRotations(k)
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 2. SAVE / LOAD
    -- ════════════════════════════════════════════════════════════════
    
    local SAVE_FILE = "tetris_progress_v1.json"
    local hasFileAPI = (writefile and readfile and isfile)
    
    local function newMeta()
        return {
            coins = 0,
            totalCoins = 0,
            bestScore = {classic=0, marathon=0, pvp=0},
            totalLines = 0,
            totalGames = 0,
            upgrades = {},
            lastMode = "classic",
        }
    end
    
    local meta = newMeta()
    
    local function saveMeta()
        if not hasFileAPI then return end
        pcall(function() writefile(SAVE_FILE, HS:JSONEncode(meta)) end)
    end
    
    local function loadMeta()
        if not hasFileAPI or not isfile(SAVE_FILE) then return end
        pcall(function()
            local d = HS:JSONDecode(readfile(SAVE_FILE))
            if type(d) == "table" then
                for k, v in pairs(d) do meta[k] = v end
                meta.upgrades = meta.upgrades or {}
                meta.bestScore = meta.bestScore or {classic=0, marathon=0, pvp=0}
            end
        end)
    end
    
    loadMeta()
    
    -- ════════════════════════════════════════════════════════════════
    -- 3. UPGRADES
    -- ════════════════════════════════════════════════════════════════
    
    local UPGRADES = {
        {id="ghost",     name="Ghost Piece",     icon="👻", maxLevel=1, costBase=50,  costMult=1,  desc="Show landing position"},
        {id="hold",      name="Hold Slot",       icon="📥", maxLevel=1, costBase=80,  costMult=1,  desc="Swap current piece (C)"},
        {id="next3",     name="Next Preview +2", icon="👁",  maxLevel=2, costBase=40,  costMult=2,  desc="+2 extra next pieces"},
        {id="slowstart", name="Slow Start",      icon="🐢", maxLevel=3, costBase=60,  costMult=2,  desc="Start at lower level"},
        {id="bomb",      name="Bomb (per run)",  icon="💣", maxLevel=3, costBase=100, costMult=2,  desc="+1 bomb to clear a row"},
        {id="score",     name="Score Multiplier",icon="⭐", maxLevel=5, costBase=80,  costMult=2,  desc="+10% score per level"},
        {id="combo",     name="Combo Master",    icon="🔥", maxLevel=3, costBase=70,  costMult=2.5,desc="+50% combo bonus per level"},
        {id="startlvl",  name="Start Level",     icon="🚀", maxLevel=9, costBase=120, costMult=1.7,desc="+1 starting level"},
    }
    
    local function upgLevel(id) return meta.upgrades[id] or 0 end
    local function upgCost(upg)
        return math.floor(upg.costBase * (upg.costMult ^ upgLevel(upg.id)))
    end
    local function buyUpgrade(upg)
        local lvl = upgLevel(upg.id)
        if lvl >= upg.maxLevel then return false end
        local c = upgCost(upg)
        if meta.coins < c then return false end
        meta.coins = meta.coins - c
        meta.upgrades[upg.id] = lvl + 1
        saveMeta()
        return true
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 4. GAME STATE
    -- ════════════════════════════════════════════════════════════════
    
    local game = nil
    
    local function newBoard()
        local b = {}
        for y = 1, ROWS do
            b[y] = {}
            for x = 1, COLS do b[y][x] = nil end
        end
        return b
    end
    
    local function shuffleBag()
        local bag = {}
        for _, k in ipairs(PIECE_KEYS) do table.insert(bag, k) end
        for i = #bag, 2, -1 do
            local j = math.random(1, i)
            bag[i], bag[j] = bag[j], bag[i]
        end
        return bag
    end
    
    local function newGame(mode)
        local g = {
            mode = mode,
            board = newBoard(),
            score = 0,
            lines = 0,
            level = 1,
            combo = 0,
            b2b = false,
            paused = false,
            gameOver = false,
            won = false,
            startedAt = tick(),
            -- piece
            cur = nil,
            curRot = 1,
            curX = 0,
            curY = 0,
            -- next & bag & hold
            bag = {},
            nextQueue = {},
            hold = nil,
            holdUsed = false,
            -- timers
            dropTimer = 0,
            -- bomb charges
            bombs = upgLevel("bomb"),
            -- ghost toggle
            showGhost = upgLevel("ghost") > 0,
            -- PvP
            pvp = nil,
            -- clear animation
            clearRows = {},
            clearTimer = 0,
        }
        
        -- Starting level
        local slow = upgLevel("slowstart")
        local fast = upgLevel("startlvl")
        if mode == "marathon" then
            g.level = math.max(1, 1 + fast)
        else
            g.level = math.max(1, 1 + fast - slow)
        end
        
        -- Fill bag & next queue (next size = 3 + next3*2)
        local nextSize = 3 + upgLevel("next3") * 2
        for i = 1, nextSize + 1 do
            if #g.bag == 0 then
                local b2 = shuffleBag()
                for _, k in ipairs(b2) do table.insert(g.bag, k) end
            end
            table.insert(g.nextQueue, table.remove(g.bag, 1))
        end
        
        -- PvP init
        if mode == "pvp" then
            g.pvp = {
                aiHp = 100,
                aiMaxHp = 100,
                aiDamageTimer = 0,
                aiDamageInterval = 12,
                aiLineTimer = 0,
                aiLineInterval = 20,
                aiGarbageQueue = 0,
                playerGarbageQueue = 0,
            }
        end
        
        return g
    end
    
    local function drawNextPiece(g)
        if #g.nextQueue == 0 then
            if #g.bag == 0 then
                local b2 = shuffleBag()
                for _, k in ipairs(b2) do table.insert(g.bag, k) end
            end
            table.insert(g.nextQueue, table.remove(g.bag, 1))
        end
        local key = table.remove(g.nextQueue, 1)
        g.cur = key
        g.curRot = 1
        local def = PIECE_DEFS[key]
        g.curX = math.floor((COLS - def.size) / 2) + 1
        g.curY = 0
        g.holdUsed = false
        g.dropTimer = 0
        -- refill next queue
        local nextSize = 3 + upgLevel("next3") * 2
        while #g.nextQueue < nextSize do
            if #g.bag == 0 then
                local b2 = shuffleBag()
                for _, k in ipairs(b2) do table.insert(g.bag, k) end
            end
            table.insert(g.nextQueue, table.remove(g.bag, 1))
        end
        -- Check immediate collision → game over
        if collision(g, g.cur, g.curRot, g.curX, g.curY) then
            g.gameOver = true
        end
    end
    
    local function getCells(g, key, rot, px, py)
        local cells = PIECE_ROTATIONS[key][rot]
        local out = {}
        for _, c in ipairs(cells) do
            table.insert(out, {px + c[1], py + c[2]})
        end
        return out
    end
    
    function collision(g, key, rot, px, py)
        for _, c in ipairs(getCells(g, key, rot, px, py)) do
            local x, y = c[1], c[2]
            if x < 1 or x > COLS then return true end
            if y > ROWS then return true end
            if y >= 1 and g.board[y] and g.board[y][x] then return true end
        end
        return false
    end
    
    local function tryMove(g, dx, dy)
        if collision(g, g.cur, g.curRot, g.curX + dx, g.curY + dy) then return false end
        g.curX = g.curX + dx
        g.curY = g.curY + dy
        return true
    end
    
    local function tryRotate(g, dir)
        local newRot = ((g.curRot - 1 + dir) % 4) + 1
        local kicks = {0, -1, 1, -2, 2}
        for _, kx in ipairs(kicks) do
            if not collision(g, g.cur, newRot, g.curX + kx, g.curY) then
                g.curRot = newRot
                g.curX = g.curX + kx
                return true
            end
        end
        -- Try kicking up (for I piece near floor)
        for _, ky in ipairs({-1, -2}) do
            if not collision(g, g.cur, newRot, g.curX, g.curY + ky) then
                g.curRot = newRot
                g.curY = g.curY + ky
                return true
            end
        end
        return false
    end
    
    local function hardDrop(g)
        local dist = 0
        while not collision(g, g.cur, g.curRot, g.curX, g.curY + 1) do
            g.curY = g.curY + 1
            dist = dist + 1
        end
        g.score = g.score + dist * 2
        lockPiece(g)
    end
    
    local function softDrop(g)
        if tryMove(g, 0, 1) then
            g.score = g.score + 1
            g.dropTimer = 0
        else
            lockPiece(g)
        end
    end
    
    local function detectClears(g)
        local rows = {}
        for y = 1, ROWS do
            local full = true
            for x = 1, COLS do
                if not g.board[y][x] then full = false; break end
            end
            if full then table.insert(rows, y) end
        end
        return rows
    end
    
    local function clearRows(g, rows)
        -- animate then clear
        g.clearRows = rows
        g.clearTimer = 0.18
    end
    
    local function applyClear(g)
        local rows = g.clearRows
        if #rows == 0 then return end
        table.sort(rows)
        -- remove from bottom to top
        for i = #rows, 1, -1 do
            table.remove(g.board, rows[i])
        end
        for i = 1, #rows do
            table.insert(g.board, 1, (function()
                local r = {}
                for x = 1, COLS do r[x] = nil end
                return r
            end)())
        end
        g.clearRows = {}
    end
    
    local function scoreClear(g, n)
        local mult = 1 + upgLevel("score") * 0.1
        local comboMult = 1 + upgLevel("combo") * 0.5
        local base = ({0, 100, 300, 500, 800})[n] or 0
        local pts = base * g.level * mult
        if n == 4 then
            if g.b2b then
                pts = math.floor(pts * 1.5)
            end
            g.b2b = true
        else
            g.b2b = false
        end
        if g.combo > 0 then
            pts = pts + math.floor(50 * g.combo * g.level * comboMult)
        end
        g.score = g.score + math.floor(pts)
        
        -- PvP: send garbage to AI
        if g.pvp and n >= 2 then
            local sent = n - 1
            g.pvp.aiHp = math.max(0, g.pvp.aiHp - sent * 8)
            if g.pvp.aiHp <= 0 then
                g.won = true
                g.gameOver = true
            end
        end
    end
    
    local function lockPiece(g)
        for _, c in ipairs(getCells(g, g.cur, g.curRot, g.curX, g.curY)) do
            local x, y = c[1], c[2]
            if y >= 1 and y <= ROWS and x >= 1 and x <= COLS then
                g.board[y][x] = PIECE_DEFS[g.cur].color
            end
        end
        local rows = detectClears(g)
        if #rows > 0 then
            g.combo = g.combo + 1
            g.lines = g.lines + #rows
            meta.totalLines = meta.totalLines + #rows
            scoreClear(g, #rows)
            clearRows(g, rows)
        else
            g.combo = 0
        end
        
        -- Level up
        local newLevel = math.floor(g.lines / 10) + 1
        if g.mode == "marathon" then
            newLevel = math.max(newLevel, 1)
        end
        if newLevel > g.level then g.level = newLevel end
        
        -- Marathon win
        if g.mode == "marathon" and g.lines >= 40 then
            g.won = true
            g.gameOver = true
        end
        
        -- Refill spawn (delayed until clear animation ends)
        if not g.gameOver then
            -- We'll spawn after clear timer finishes
        end
    end
    
    local function spawnNextIfReady(g)
        if #g.clearRows > 0 then return end
        if g.cur == nil then
            drawNextPiece(g)
        end
    end
    
    local function checkPieceLanded(g)
        -- If current piece can't move down and just locked, g.cur == nil
        if not g.cur then
            drawNextPiece(g)
        end
    end
    
    local function tryHold(g)
        if upgLevel("hold") == 0 then return end
        if g.holdUsed then return end
        local swap = g.hold
        g.hold = g.cur
        if swap then
            g.cur = swap
            g.curRot = 1
            local def = PIECE_DEFS[swap]
            g.curX = math.floor((COLS - def.size) / 2) + 1
            g.curY = 0
        else
            drawNextPiece(g)
        end
        g.holdUsed = true
    end
    
    local function useBomb(g)
        if g.bombs <= 0 then return end
        -- Find lowest non-empty row
        local lowest = nil
        for y = ROWS, 1, -1 do
            local any = false
            for x = 1, COLS do
                if g.board[y][x] then any = true; break end
            end
            if any then lowest = y; break end
        end
        if lowest then
            g.bombs = g.bombs - 1
            table.remove(g.board, lowest)
            local newRow = {}
            for x = 1, COLS do newRow[x] = nil end
            table.insert(g.board, 1, newRow)
        end
    end
    
    local function addGarbageLine(g, count)
        for _ = 1, count do
            local hole = math.random(1, COLS)
            local newRow = {}
            for x = 1, COLS do
                newRow[x] = (x == hole) and nil or Color3.fromRGB(90, 90, 100)
            end
            table.insert(g.board, newRow)
            table.remove(g.board, 1)
        end
        -- push piece up
        while g.cur and collision(g, g.cur, g.curRot, g.curX, g.curY) do
            g.curY = g.curY - 1
            if g.curY < -2 then
                g.gameOver = true
                break
            end
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 5. UI SETUP
    -- ════════════════════════════════════════════════════════════════
    
    local parentGui = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "Tetris_BlockCollapse"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Enabled = false
    gui.Parent = parentGui
    
    local main = Instance.new("Frame", gui)
    main.Size = UDim2.new(0, 960, 0, 700)
    main.Position = UDim2.new(0.5, -480, 0.5, -350)
    main.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
    main.BorderSizePixel = 0
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
    local mStroke = Instance.new("UIStroke", main)
    mStroke.Color = Color3.fromRGB(90, 110, 140)
    mStroke.Thickness = 1
    
    -- Title bar
    local tBar = Instance.new("Frame", main)
    tBar.Size = UDim2.new(1, 0, 0, 36)
    tBar.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
    tBar.BorderSizePixel = 0
    Instance.new("UICorner", tBar).CornerRadius = UDim.new(0, 8)
    local tFill = Instance.new("Frame", tBar)
    tFill.Size = UDim2.new(1, 0, 0, 14)
    tFill.Position = UDim2.new(0, 0, 1, -14)
    tFill.BackgroundColor3 = tBar.BackgroundColor3
    tFill.BorderSizePixel = 0
    
    local tLbl = Instance.new("TextLabel", tBar)
    tLbl.Size = UDim2.new(1, -180, 1, 0)
    tLbl.Position = UDim2.new(0, 14, 0, 0)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = "🧱 Block Collapse"
    tLbl.TextColor3 = Color3.fromRGB(200, 220, 255)
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 14
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local coinLbl = Instance.new("TextLabel", tBar)
    coinLbl.Size = UDim2.new(0, 130, 1, 0)
    coinLbl.Position = UDim2.new(1, -170, 0, 0)
    coinLbl.BackgroundTransparency = 1
    coinLbl.Text = ""
    coinLbl.TextColor3 = Color3.fromRGB(255, 220, 100)
    coinLbl.Font = Enum.Font.GothamBold
    coinLbl.TextSize = 12
    coinLbl.TextXAlignment = Enum.TextXAlignment.Right
    
    local closeBtn = Instance.new("TextButton", tBar)
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -32, 0.5, -14)
    closeBtn.BackgroundColor3 = Color3.fromRGB(55, 30, 40)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.BorderSizePixel = 0
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)
    closeBtn.MouseButton1Click:Connect(function() gui.Enabled = false end)
    
    -- Drag
    local dragging, dragStart, startPos = false, nil, nil
    tBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = main.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local d = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    
    -- Tab bar
    local tabBar = Instance.new("Frame", main)
    tabBar.Size = UDim2.new(1, -16, 0, 34)
    tabBar.Position = UDim2.new(0, 8, 0, 44)
    tabBar.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    tabBar.BorderSizePixel = 0
    Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 6)
    local tabL = Instance.new("UIListLayout", tabBar)
    tabL.FillDirection = Enum.FillDirection.Horizontal
    tabL.Padding = UDim.new(0, 4)
    tabL.VerticalAlignment = Enum.VerticalAlignment.Center
    Instance.new("UIPadding", tabBar).PaddingLeft = UDim.new(0, 6)
    
    local TABS = {
        {id="play",    name="🎮 Play"},
        {id="upgrade", name="⭐ Upgrades"},
        {id="stats",   name="📊 Stats"},
    }
    local tabButtons = {}
    local currentTab = "play"
    
    local content = Instance.new("Frame", main)
    content.Size = UDim2.new(1, -16, 1, -100)
    content.Position = UDim2.new(0, 8, 0, 84)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    
    -- UI elements (rebuild on refresh)
    local boardFrame = nil
    local nextFrame = nil
    local holdFrame = nil
    local scoreLbl = nil
    local linesLbl = nil
    local levelLbl = nil
    local comboLbl = nil
    local pvpFrame = nil
    local logFrame = nil
    local logLines = {}
    
    -- ════════════════════════════════════════════════════════════════
    -- 6. RENDER HELPERS
    -- ════════════════════════════════════════════════════════════════
    
    local function mkLabel(parent, size, pos, text, color, font, textSize)
        local l = Instance.new("TextLabel", parent)
        l.Size = size; l.Position = pos; l.BackgroundTransparency = 1
        l.Text = text or ""; l.TextColor3 = color or Color3.fromRGB(220,220,230)
        l.Font = font or Enum.Font.Gotham; l.TextSize = textSize or 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        return l
    end
    
    local function mkButton(parent, size, pos, text, bg, txtColor, cb)
        local b = Instance.new("TextButton", parent)
        b.Size = size; b.Position = pos
        b.BackgroundColor3 = bg or Color3.fromRGB(45,45,60)
        b.Text = text or ""; b.TextColor3 = txtColor or Color3.fromRGB(240,240,250)
        b.Font = Enum.Font.GothamBold; b.TextSize = 12
        b.BorderSizePixel = 0
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        if cb then b.MouseButton1Click:Connect(cb) end
        return b
    end
    
    local function mkPanel(parent, size, pos, bg)
        local p = Instance.new("Frame", parent)
        p.Size = size; p.Position = pos
        p.BackgroundColor3 = bg or Color3.fromRGB(20, 22, 30)
        p.BorderSizePixel = 0
        Instance.new("UICorner", p).CornerRadius = UDim.new(0, 6)
        return p
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 7. BOARD RENDER
    -- ════════════════════════════════════════════════════════════════
    
    local boardCells = {}  -- boardCells[y][x] = frame
    
    local function createBoardFrame(parent, cellSize)
        boardFrame = Instance.new("Frame", parent)
        boardFrame.Size = UDim2.new(0, COLS * cellSize + 4, 0, ROWS * cellSize + 4)
        boardFrame.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
        boardFrame.BorderSizePixel = 0
        Instance.new("UICorner", boardFrame).CornerRadius = UDim.new(0, 4)
        local s = Instance.new("UIStroke", boardFrame)
        s.Color = Color3.fromRGB(60, 70, 90)
        s.Thickness = 1
        
        boardCells = {}
        for y = 1, ROWS do
            boardCells[y] = {}
            for x = 1, COLS do
                local cell = Instance.new("Frame", boardFrame)
                cell.Size = UDim2.new(0, cellSize - 2, 0, cellSize - 2)
                cell.Position = UDim2.new(0, (x-1)*cellSize + 3, 0, (y-1)*cellSize + 3)
                cell.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
                cell.BorderSizePixel = 0
                Instance.new("UICorner", cell).CornerRadius = UDim.new(0, 2)
                boardCells[y][x] = cell
            end
        end
    end
    
    local function renderBoard(g)
        if not boardFrame then return end
        -- Reset
        for y = 1, ROWS do
            for x = 1, COLS do
                local c = boardCells[y][x]
                c.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
                c.BackgroundTransparency = 0
            end
        end
        -- Board cells
        for y = 1, ROWS do
            for x = 1, COLS do
                if g.board[y] and g.board[y][x] then
                    boardCells[y][x].BackgroundColor3 = g.board[y][x]
                end
            end
        end
        -- Highlight clearing rows
        for _, row in ipairs(g.clearRows) do
            local flash = math.floor(g.clearTimer * 20) % 2 == 0
            for x = 1, COLS do
                if boardCells[row] and boardCells[row][x] then
                    boardCells[row][x].BackgroundColor3 = flash and Color3.fromRGB(255,255,255) or Color3.fromRGB(255,220,100)
                end
            end
        end
        -- Current piece
        if g.cur and not g.gameOver and #g.clearRows == 0 then
            local def = PIECE_DEFS[g.cur]
            -- Ghost
            if g.showGhost then
                local ghostY = g.curY
                while not collision(g, g.cur, g.curRot, g.curX, ghostY + 1) do ghostY = ghostY + 1 end
                for _, c in ipairs(getCells(g, g.cur, g.curRot, g.curX, ghostY)) do
                    local x, y = c[1], c[2]
                    if y >= 1 and y <= ROWS and x >= 1 and x <= COLS then
                        boardCells[y][x].BackgroundColor3 = def.color
                        boardCells[y][x].BackgroundTransparency = 0.75
                    end
                end
            end
            -- Actual piece
            for _, c in ipairs(getCells(g, g.cur, g.curRot, g.curX, g.curY)) do
                local x, y = c[1], c[2]
                if y >= 1 and y <= ROWS and x >= 1 and x <= COLS then
                    boardCells[y][x].BackgroundColor3 = def.color
                end
            end
        end
    end
    
    -- Mini piece preview
    local function renderMiniPiece(parent, key, posX, posY, cellSize, alpha)
        local def = PIECE_DEFS[key]
        local frame = Instance.new("Frame", parent)
        frame.Size = UDim2.new(0, def.size * cellSize, 0, def.size * cellSize)
        frame.Position = UDim2.new(0, posX, 0, posY)
        frame.BackgroundTransparency = 1
        for _, c in ipairs(def.cells) do
            local cc = Instance.new("Frame", frame)
            cc.Size = UDim2.new(0, cellSize - 2, 0, cellSize - 2)
            cc.Position = UDim2.new(0, c[1]*cellSize + 1, 0, c[2]*cellSize + 1)
            cc.BackgroundColor3 = def.color
            cc.BackgroundTransparency = alpha or 0
            cc.BorderSizePixel = 0
            Instance.new("UICorner", cc).CornerRadius = UDim.new(0, 2)
        end
        return frame
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 8. REFRESH HUD
    -- ════════════════════════════════════════════════════════════════
    
    local function updateHUD()
        if not game then return end
        coinLbl.Text = "🪙 " .. meta.coins
        if scoreLbl then scoreLbl.Text = "Score: " .. tostring(math.floor(game.score)) end
        if linesLbl then linesLbl.Text = "Lines: " .. game.lines .. (game.mode == "marathon" and " / 40" or "") end
        if levelLbl then levelLbl.Text = "Level: " .. game.level end
        if comboLbl then 
            if game.combo > 1 then
                comboLbl.Text = "🔥 Combo x" .. game.combo
                comboLbl.Visible = true
            else
                comboLbl.Visible = false
            end
        end
    end
    
    local function logMsg(text, color)
        table.insert(logLines, {text=text, color=color or Color3.fromRGB(200,200,210)})
        if #logLines > 6 then table.remove(logLines, 1) end
        if logFrame then
            for _, c in ipairs(logFrame:GetChildren()) do
                if c:IsA("TextLabel") then c:Destroy() end
            end
            for i, e in ipairs(logLines) do
                local l = Instance.new("TextLabel", logFrame)
                l.Size = UDim2.new(1, -8, 0, 16)
                l.Position = UDim2.new(0, 4, 0, (i-1)*16 + 4)
                l.BackgroundTransparency = 1
                l.Text = e.text
                l.TextColor3 = e.color
                l.Font = Enum.Font.Gotham
                l.TextSize = 11
                l.TextXAlignment = Enum.TextXAlignment.Left
            end
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 9. RENDER: PLAY TAB
    -- ════════════════════════════════════════════════════════════════
    
    local function clearContent()
        for _, c in ipairs(content:GetChildren()) do c:Destroy() end
        boardFrame = nil; nextFrame = nil; holdFrame = nil
        scoreLbl = nil; linesLbl = nil; levelLbl = nil; comboLbl = nil
        pvpFrame = nil; logFrame = nil
        boardCells = {}
    end
    
    local refreshUI -- forward
    local startGame -- forward
    
    local function renderPlay()
        -- Sidebar (left): stats + hold + next
        local sideL = mkPanel(content, UDim2.new(0, 240, 1, 0), UDim2.new(0, 0, 0, 0), Color3.fromRGB(18, 20, 28))
        
        mkLabel(sideL, UDim2.new(1,-20,0,20), UDim2.new(0,10,0,8),
            "🎮 Tetris — " .. (game and game.mode:upper() or "MENU"),
            Color3.fromRGB(220,220,240), Enum.Font.GothamBold, 14)
        
        -- HOLD
        mkLabel(sideL, UDim2.new(1,-20,0,16), UDim2.new(0,10,0,40),
            "Hold", Color3.fromRGB(150,150,170), Enum.Font.GothamBold, 11)
        holdFrame = mkPanel(sideL, UDim2.new(0, 100, 0, 100), UDim2.new(0, 10, 0, 60), Color3.fromRGB(12,14,20))
        
        -- NEXT
        mkLabel(sideL, UDim2.new(1,-20,0,16), UDim2.new(0,10,0,170),
            "Next", Color3.fromRGB(150,150,170), Enum.Font.GothamBold, 11)
        nextFrame = mkPanel(sideL, UDim2.new(0, 100, 0, 220), UDim2.new(0, 10, 0, 190), Color3.fromRGB(12,14,20))
        
        -- CONTROL hints
        mkLabel(sideL, UDim2.new(1,-20,0,16), UDim2.new(0,10,0,420),
            "─ Controls ─", Color3.fromRGB(150,150,170), Enum.Font.GothamBold, 11)
        local hints = {
            "← →   Move", "↓     Soft drop", "Space  Hard drop",
            "↑/X    Rotate", "Z     Rot CCW", "C/Shift  Hold",
            "P     Pause", "B     Bomb",
        }
        for i, h in ipairs(hints) do
            mkLabel(sideL, UDim2.new(1,-20,0,14), UDim2.new(0,10,0,440 + (i-1)*16),
                h, Color3.fromRGB(180,180,200), Enum.Font.Gotham, 10)
        end
        
        -- Main area: board + stats
        local mainArea = Instance.new("Frame", content)
        mainArea.Size = UDim2.new(1, -256, 1, 0)
        mainArea.Position = UDim2.new(0, 248, 0, 0)
        mainArea.BackgroundTransparency = 1
        mainArea.BorderSizePixel = 0
        
        -- Board centered
        local boardX = 40
        local boardY = 20
        createBoardFrame(mainArea, CELL_MAIN)
        boardFrame.Position = UDim2.new(0, boardX, 0, boardY)
        
        -- Sidebar right
        local sideR = mkPanel(mainArea, UDim2.new(0, 300, 1, 0), UDim2.new(1, -300, 0, 0), Color3.fromRGB(18, 20, 28))
        -- Position before board to overlay? No, board is 260 wide. mainArea ~ 960-256 = 704.
        -- boardX=40 + 260 = 300. sideR starts at 704-300 = 404. Should be fine.
        
        scoreLbl = mkLabel(sideR, UDim2.new(1,-20,0,22), UDim2.new(0,12,0,10),
            "Score: 0", Color3.fromRGB(220,220,240), Enum.Font.GothamBold, 14)
        linesLbl = mkLabel(sideR, UDim2.new(1,-20,0,20), UDim2.new(0,12,0,36),
            "Lines: 0", Color3.fromRGB(200,200,220), Enum.Font.Gotham, 13)
        levelLbl = mkLabel(sideR, UDim2.new(1,-20,0,20), UDim2.new(0,12,0,56),
            "Level: 1", Color3.fromRGB(200,200,220), Enum.Font.Gotham, 13)
        comboLbl = mkLabel(sideR, UDim2.new(1,-20,0,20), UDim2.new(0,12,0,78),
            "", Color3.fromRGB(255,200,100), Enum.Font.GothamBold, 14)
        comboLbl.Visible = false
        
        -- PvP bar
        if game and game.pvp then
            pvpFrame = mkPanel(sideR, UDim2.new(1,-24,0,80), UDim2.new(0,12,0,110), Color3.fromRGB(22,18,28))
            mkLabel(pvpFrame, UDim2.new(1,-16,0,18), UDim2.new(0,8,0,6),
                "🤖 AI Opponent", Color3.fromRGB(255,180,200), Enum.Font.GothamBold, 12)
            local hpBg = Instance.new("Frame", pvpFrame)
            hpBg.Size = UDim2.new(1,-16,0,20)
            hpBg.Position = UDim2.new(0,8,0,30)
            hpBg.BackgroundColor3 = Color3.fromRGB(50,20,30)
            hpBg.BorderSizePixel = 0
            Instance.new("UICorner", hpBg).CornerRadius = UDim.new(0,3)
            local hpFill = Instance.new("Frame", hpBg)
            local ratio = game.pvp.aiHp / game.pvp.aiMaxHp
            hpFill.Size = UDim2.new(ratio,0,1,0)
            hpFill.BackgroundColor3 = Color3.fromRGB(220,80,100)
            hpFill.BorderSizePixel = 0
            Instance.new("UICorner", hpFill).CornerRadius = UDim.new(0,3)
            mkLabel(pvpFrame, UDim2.new(1,-16,0,18), UDim2.new(0,8,0,54),
                string.format("%d / %d HP", game.pvp.aiHp, game.pvp.aiMaxHp),
                Color3.fromRGB(255,220,220), Enum.Font.Gotham, 11)
        end
        
        -- Log
        logFrame = mkPanel(sideR, UDim2.new(1,-24,0,130), UDim2.new(0,12,0,200), Color3.fromRGB(12,14,20))
        logLines = {}
        if game then
            logMsg("Mode: " .. game.mode)
        end
        
        -- Buttons below
        if not game or game.gameOver then
            -- mode select buttons
            mkLabel(sideR, UDim2.new(1,-20,0,20), UDim2.new(0,12,0,350),
                "Select Mode", Color3.fromRGB(180,180,200), Enum.Font.GothamBold, 13)
            local modes = {
                {id="classic",  name="Classic",   desc="Endless. Score as high as you can.",   color=Color3.fromRGB(70,130,200)},
                {id="marathon", name="Marathon",  desc="Clear 40 lines as fast as possible.",   color=Color3.fromRGB(200,140,60)},
                {id="pvp",      name="PvP vs AI", desc="Destroy the AI before you fall.",       color=Color3.fromRGB(180,70,90)},
            }
            for i, m in ipairs(modes) do
                local btn = mkButton(sideR, UDim2.new(1,-24,0,50), UDim2.new(0,12,0,370 + (i-1)*58),
                    string.format("%s\n%s", m.name, m.desc),
                    m.color, Color3.fromRGB(255,255,255),
                    function() startGame(m.id) end)
                btn.TextSize = 11
                btn.Font = Enum.Font.Gotham
            end
        else
            -- control buttons
            local ctrlY = 350
            mkButton(sideR, UDim2.new(0.3,-8,0,32), UDim2.new(0,12,0,ctrlY), "⟲", Color3.fromRGB(50,60,80), Color3.fromRGB(220,220,240), function() if game then tryRotate(game, -1) end end)
            mkButton(sideR, UDim2.new(0.3,-8,0,32), UDim2.new(0.35,0,0,ctrlY), "⟳", Color3.fromRGB(50,60,80), Color3.fromRGB(220,220,240), function() if game then tryRotate(game, 1) end end)
            mkButton(sideR, UDim2.new(0.3,-8,0,32), UDim2.new(0.7,-4,0,ctrlY), "⏸", Color3.fromRGB(50,60,80), Color3.fromRGB(220,220,240), function() if game then game.paused = not game.paused end end)
            
            mkButton(sideR, UDim2.new(0.48,-8,0,32), UDim2.new(0,12,0,ctrlY+38), "◀ Move", Color3.fromRGB(45,50,65), Color3.fromRGB(220,220,240), function() if game then tryMove(game,-1,0) end end)
            mkButton(sideR, UDim2.new(0.48,-8,0,32), UDim2.new(0.52,4,0,ctrlY+38), "Move ▶", Color3.fromRGB(45,50,65), Color3.fromRGB(220,220,240), function() if game then tryMove(game,1,0) end end)
            
            mkButton(sideR, UDim2.new(1,-24,0,32), UDim2.new(0,12,0,ctrlY+76), "▼ SOFT DROP", Color3.fromRGB(45,70,50), Color3.fromRGB(220,240,220), function() if game then softDrop(game) end end)
            mkButton(sideR, UDim2.new(1,-24,0,32), UDim2.new(0,12,0,ctrlY+114), "⤓ HARD DROP", Color3.fromRGB(90,60,40), Color3.fromRGB(255,240,220), function() if game then hardDrop(game) end end)
            mkButton(sideR, UDim2.new(1,-24,0,32), UDim2.new(0,12,0,ctrlY+152), 
                string.format("📥 Hold [C]", upgLevel("hold")), 
                upgLevel("hold") > 0 and Color3.fromRGB(70,50,100) or Color3.fromRGB(40,40,50), 
                Color3.fromRGB(220,220,255), 
                function() if game then tryHold(game) end end)
            mkButton(sideR, UDim2.new(1,-24,0,32), UDim2.new(0,12,0,ctrlY+190),
                string.format("💣 Bomb ×%d [B]", game and game.bombs or 0),
                (game and game.bombs > 0) and Color3.fromRGB(150,60,60) or Color3.fromRGB(50,40,45),
                Color3.fromRGB(255,220,220),
                function() if game then useBomb(game) end end)
            
            if game and game.gameOver then
                -- handled above
            end
        end
        
        -- Next pieces render
        if game and game.nextQueue then
            for i, k in ipairs(game.nextQueue) do
                if i > 5 then break end
                renderMiniPiece(nextFrame, k, 22, 14 + (i-1)*40, 14, 0)
            end
        end
        -- Hold render
        if game and game.hold then
            renderMiniPiece(holdFrame, game.hold, 22, 22, 14, game.holdUsed and 0.5 or 0)
        end
        
        if game then
            updateHUD()
            renderBoard(game)
        end
        
        -- Game over overlay
        if game and game.gameOver then
            local ov = mkPanel(mainArea, UDim2.new(0, 280, 0, 180), UDim2.new(0, boardX + 40, 0.5, -90), Color3.fromRGB(20,10,15))
            local s = Instance.new("UIStroke", ov); s.Color = Color3.fromRGB(200,80,100); s.Thickness = 2
            mkLabel(ov, UDim2.new(1,-20,0,30), UDim2.new(0,10,0,14),
                game.won and "🏆 VICTORY!" or "💀 GAME OVER",
                game.won and Color3.fromRGB(180,255,180) or Color3.fromRGB(255,150,150),
                Enum.Font.GothamBold, 18).TextXAlignment = Enum.TextXAlignment.Center
            local bonus = game.won and 30 or 0
            local coinsEarned = math.floor(game.score / 100) + game.lines * 2 + bonus
            mkLabel(ov, UDim2.new(1,-20,0,20), UDim2.new(0,10,0,52),
                "Score: " .. math.floor(game.score),
                Color3.fromRGB(220,220,240), Enum.Font.GothamBold, 13).TextXAlignment = Enum.TextXAlignment.Center
            mkLabel(ov, UDim2.new(1,-20,0,20), UDim2.new(0,10,0,72),
                "Lines: " .. game.lines .. "  ·  Level: " .. game.level,
                Color3.fromRGB(200,200,220), Enum.Font.Gotham, 12).TextXAlignment = Enum.TextXAlignment.Center
            mkLabel(ov, UDim2.new(1,-20,0,20), UDim2.new(0,10,0,96),
                "🪙 +" .. coinsEarned .. " coins earned",
                Color3.fromRGB(255,220,100), Enum.Font.GothamBold, 13).TextXAlignment = Enum.TextXAlignment.Center
            mkButton(ov, UDim2.new(1,-40,0,36), UDim2.new(0,20,1,-48),
                "Back to Menu", Color3.fromRGB(70,90,140), Color3.fromRGB(255,255,255),
                function()
                    -- collect coins once
                    if not game._coinsCollected then
                        meta.coins = meta.coins + coinsEarned
                        meta.totalCoins = meta.totalCoins + coinsEarned
                        meta.totalGames = meta.totalGames + 1
                        local best = meta.bestScore[game.mode] or 0
                        if game.score > best then
                            meta.bestScore[game.mode] = math.floor(game.score)
                        end
                        saveMeta()
                        game._coinsCollected = true
                    end
                    game = nil
                    refreshUI()
                end)
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 10. RENDER: UPGRADES
    -- ════════════════════════════════════════════════════════════════
    
    local function renderUpgrades()
        local wrap = mkPanel(content, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), Color3.fromRGB(18,20,28))
        
        mkLabel(wrap, UDim2.new(1,-40,0,30), UDim2.new(0,20,0,14),
            "⭐ Permanent Upgrades",
            Color3.fromRGB(255,220,150), Enum.Font.GothamBold, 18).TextXAlignment = Enum.TextXAlignment.Center
        
        mkLabel(wrap, UDim2.new(1,-40,0,20), UDim2.new(0,20,0,48),
            "🪙 Coins: " .. meta.coins .. "   ·   Earn coins by playing any mode",
            Color3.fromRGB(200,200,220), Enum.Font.Gotham, 12).TextXAlignment = Enum.TextXAlignment.Center
        
        local startY = 90
        local colW = (940 - 40) / 2
        local rowH = 100
        local gap = 12
        
        for i, upg in ipairs(UPGRADES) do
            local col = (i - 1) % 2
            local row = math.floor((i - 1) / 2)
            local x = 20 + col * (colW + gap)
            local y = startY + row * (rowH + gap)
            
            local card = mkPanel(wrap, UDim2.new(0, colW, 0, rowH), UDim2.new(0, x, 0, y), Color3.fromRGB(24, 26, 36))
            local lvl = upgLevel(upg.id)
            local maxed = lvl >= upg.maxLevel
            local cost = upgCost(upg)
            local canBuy = not maxed and meta.coins >= cost
            
            local stroke = Instance.new("UIStroke", card)
            stroke.Color = maxed and Color3.fromRGB(120,200,120) or Color3.fromRGB(70,80,110)
            stroke.Thickness = 1
            
            mkLabel(card, UDim2.new(0, 40, 0, 40), UDim2.new(0, 12, 0, 10),
                upg.icon, Color3.fromRGB(255,255,255), Enum.Font.GothamBold, 28)
            mkLabel(card, UDim2.new(1,-60,0,22), UDim2.new(0,58,0,8),
                upg.name, Color3.fromRGB(230,230,250), Enum.Font.GothamBold, 14)
            mkLabel(card, UDim2.new(1,-60,0,16), UDim2.new(0,58,0,30),
                string.format("Level %d / %d", lvl, upg.maxLevel),
                Color3.fromRGB(180,180,200), Enum.Font.Gotham, 11)
            
            -- Progress bar
            local pb = Instance.new("Frame", card)
            pb.Size = UDim2.new(1,-28,0,6)
            pb.Position = UDim2.new(0,14,0,52)
            pb.BackgroundColor3 = Color3.fromRGB(40,42,52)
            pb.BorderSizePixel = 0
            Instance.new("UICorner", pb).CornerRadius = UDim.new(0,3)
            local pbFill = Instance.new("Frame", pb)
            pbFill.Size = UDim2.new(lvl/upg.maxLevel, 0, 1, 0)
            pbFill.BackgroundColor3 = maxed and Color3.fromRGB(120,220,130) or Color3.fromRGB(100,140,220)
            pbFill.BorderSizePixel = 0
            Instance.new("UICorner", pbFill).CornerRadius = UDim.new(0,3)
            
            mkLabel(card, UDim2.new(1,-28,0,16), UDim2.new(0,14,0,64),
                upg.desc, Color3.fromRGB(180,180,200), Enum.Font.Gotham, 10)
            
            local btnText, btnBg, btnTxt
            if maxed then
                btnText = "✓ MAXED"; btnBg = Color3.fromRGB(30,70,40); btnTxt = Color3.fromRGB(180,240,180)
            elseif canBuy then
                btnText = "BUY  🪙 " .. cost; btnBg = Color3.fromRGB(70,90,140); btnTxt = Color3.fromRGB(255,255,255)
            else
                btnText = "🪙 " .. cost .. " (need more)"; btnBg = Color3.fromRGB(40,42,52); btnTxt = Color3.fromRGB(150,150,170)
            end
            
            mkButton(card, UDim2.new(1,-28,0,26), UDim2.new(0,14,1,-34),
                btnText, btnBg, btnTxt,
                function()
                    if buyUpgrade(upg) then refreshUI() end
                end)
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 11. RENDER: STATS
    -- ════════════════════════════════════════════════════════════════
    
    local function renderStats()
        local wrap = mkPanel(content, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), Color3.fromRGB(18,20,28))
        
        mkLabel(wrap, UDim2.new(1,-40,0,30), UDim2.new(0,20,0,14),
            "📊 Statistics",
            Color3.fromRGB(150,200,255), Enum.Font.GothamBold, 18).TextXAlignment = Enum.TextXAlignment.Center
        
        local lines = {
            "🪙 Total coins earned: " .. meta.totalCoins,
            "🎮 Games played: " .. meta.totalGames,
            "➖ Total lines cleared: " .. meta.totalLines,
            "",
            "🏆 Best scores:",
            "   Classic:  " .. (meta.bestScore.classic or 0),
            "   Marathon: " .. (meta.bestScore.marathon or 0),
            "   PvP:      " .. (meta.bestScore.pvp or 0),
            "",
            "⭐ Upgrades owned:",
        }
        for _, upg in ipairs(UPGRADES) do
            local lvl = upgLevel(upg.id)
            if lvl > 0 then
                table.insert(lines, string.format("   %s %s — Lv %d/%d", upg.icon, upg.name, lvl, upg.maxLevel))
            end
        end
        if #lines == 10 then
            table.insert(lines, "   (none yet)")
        end
        
        local lbl = mkLabel(wrap, UDim2.new(1,-40,0,#lines*22+10), UDim2.new(0,20,0,80),
            table.concat(lines, "\n"), Color3.fromRGB(210,210,230), Enum.Font.Gotham, 13)
        lbl.TextYAlignment = Enum.TextYAlignment.Top
        
        mkButton(wrap, UDim2.new(0, 240, 0, 34), UDim2.new(0.5,-120,1,-50),
            "Reset All Progress", Color3.fromRGB(100,40,50), Color3.fromRGB(255,220,220),
            function()
                if hasFileAPI and isfile and isfile(SAVE_FILE) then
                    pcall(function() delfile(SAVE_FILE) end)
                end
                meta = newMeta()
                saveMeta()
                refreshUI()
                api.Log("Tetris: Progress reset")
            end)
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 12. TAB SWITCHING
    -- ════════════════════════════════════════════════════════════════
    
    local function setTab(tabId)
        currentTab = tabId
        for id, btn in pairs(tabButtons) do
            if id == tabId then
                btn.BackgroundColor3 = Color3.fromRGB(60, 70, 100)
                btn.TextColor3 = Color3.fromRGB(255,255,255)
            else
                btn.BackgroundColor3 = Color3.fromRGB(20,22,30)
                btn.TextColor3 = Color3.fromRGB(150,150,170)
            end
        end
        refreshUI()
    end
    
    for _, t in ipairs(TABS) do
        local btn = Instance.new("TextButton", tabBar)
        btn.Size = UDim2.new(0, 120, 0, 24)
        btn.BackgroundColor3 = Color3.fromRGB(20,22,30)
        btn.Text = t.name
        btn.TextColor3 = Color3.fromRGB(150,150,170)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.BorderSizePixel = 0
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0,4)
        btn.MouseButton1Click:Connect(function() setTab(t.id) end)
        tabButtons[t.id] = btn
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 13. REFRESH
    -- ════════════════════════════════════════════════════════════════
    
    refreshUI = function()
        clearContent()
        coinLbl.Text = "🪙 " .. meta.coins
        if currentTab == "play" then
            renderPlay()
        elseif currentTab == "upgrade" then
            renderUpgrades()
        elseif currentTab == "stats" then
            renderStats()
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 14. START GAME
    -- ════════════════════════════════════════════════════════════════
    
    startGame = function(mode)
        game = newGame(mode)
        meta.lastMode = mode
        saveMeta()
        logLines = {}
        drawNextPiece(game)
        refreshUI()
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 15. TICK (game loop)
    -- ════════════════════════════════════════════════════════════════
    
    local lastTick = tick()
    
    local function dropInterval(g)
        local base = math.max(0.05, 0.8 - (g.level - 1) * 0.07)
        return base
    end
    
    local conn = RS.Heartbeat:Connect(function()
        local now = tick()
        local dt = now - lastTick
        lastTick = now
        if not gui.Enabled or not game or game.paused or game.gameOver then
            if game and game.gameOver then updateHUD() end
            return
        end
        dt = math.min(dt, 1)
        
        -- Handle clear animation
        if #game.clearRows > 0 then
            game.clearTimer = game.clearTimer - dt
            renderBoard(game)
            if game.clearTimer <= 0 then
                applyClear(game)
                -- Spawn next piece
                game.cur = nil
                drawNextPiece(game)
                renderBoard(game)
            end
            return
        end
        
        -- PvP: AI sends garbage
        if game.pvp then
            game.pvp.aiLineTimer = game.pvp.aiLineTimer + dt
            if game.pvp.aiLineTimer >= game.pvp.aiLineInterval then
                game.pvp.aiLineTimer = 0
                addGarbageLine(game, 1)
                logMsg("⚠ AI sent garbage line!", Color3.fromRGB(255,180,180))
                if game.pvp.aiLineInterval > 6 then
                    game.pvp.aiLineInterval = game.pvp.aiLineInterval - 0.5
                end
            end
        end
        
        -- Gravity
        game.dropTimer = game.dropTimer + dt
        local interval = dropInterval(game)
        if game.dropTimer >= interval then
            game.dropTimer = 0
            if not tryMove(game, 0, 1) then
                lockPiece(game)
                if game.cur and not game.gameOver and #game.clearRows == 0 then
                    -- couldn't place → spawn next
                end
            end
            renderBoard(game)
            updateHUD()
        end
    end)
    
    -- ════════════════════════════════════════════════════════════════
    -- 16. INPUT
    -- ════════════════════════════════════════════════════════════════
    
    local inputConn = UIS.InputBegan:Connect(function(input, gp)
        if gp or not gui.Enabled or not game or game.gameOver then return end
        if currentTab ~= "play" then return end
        if input.KeyCode == Enum.KeyCode.P then
            game.paused = not game.paused
            return
        end
        if game.paused then return end
        if #game.clearRows > 0 then return end
        
        if input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.A then
            tryMove(game, -1, 0)
        elseif input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.D then
            tryMove(game, 1, 0)
        elseif input.KeyCode == Enum.KeyCode.Down or input.KeyCode == Enum.KeyCode.S then
            softDrop(game)
        elseif input.KeyCode == Enum.KeyCode.Up or input.KeyCode == Enum.KeyCode.X then
            tryRotate(game, 1)
        elseif input.KeyCode == Enum.KeyCode.Z then
            tryRotate(game, -1)
        elseif input.KeyCode == Enum.KeyCode.Space then
            hardDrop(game)
        elseif input.KeyCode == Enum.KeyCode.C or input.KeyCode == Enum.KeyCode.LeftShift then
            tryHold(game)
        elseif input.KeyCode == Enum.KeyCode.B then
            useBomb(game)
        end
        renderBoard(game)
        updateHUD()
    end)
    
    -- ════════════════════════════════════════════════════════════════
    -- 17. API PANEL
    -- ════════════════════════════════════════════════════════════════
    
    local tab = api.CreateTab("Tetris")
    local panel = api.CreatePanel(tab, "BLOCK COLLAPSE", 250, 240)
    
    api.CreateButton(panel, "Open Game", function()
        gui.Enabled = not gui.Enabled
        if gui.Enabled then
            lastTick = tick()
            refreshUI()
        end
    end)
    
    api.CreateButton(panel, "Save Progress", function()
        saveMeta()
        api.Log("Tetris: Progress saved")
    end)
    
    api.CreateButton(panel, "Reset Progress (HARD)", function()
        if hasFileAPI and isfile and isfile(SAVE_FILE) then
            pcall(function() delfile(SAVE_FILE) end)
        end
        meta = newMeta()
        game = nil
        refreshUI()
        api.Log("Tetris: Progress reset")
    end)
    
    -- ════════════════════════════════════════════════════════════════
    -- 18. CLEANUP
    -- ════════════════════════════════════════════════════════════════
    
    api.RegisterCleanup(function()
        pcall(function() conn:Disconnect() end)
        pcall(function() inputConn:Disconnect() end)
        saveMeta()
        pcall(function() gui:Destroy() end)
    end)
end