return function(api)
    -- ════════════════════════════════════════════════════════════════
    -- ROGUELIKE DUNGEON — Turn-based roguelike with rebirths
    -- ════════════════════════════════════════════════════════════════
    
    local UIS = game:GetService("UserInputService")
    local HS  = game:GetService("HttpService")
    local Players = game:GetService("Players")
    
    local GRID_SIZE = 9
    local TILE_SIZE = 42
    
    -- ════════════════════════════════════════════════════════════════
    -- 1. DATA: CLASSES
    -- ════════════════════════════════════════════════════════════════
    
    local CLASSES = {
        warrior = {
            id = "warrior", name = "Warrior", icon = "⚔",
            color = Color3.fromRGB(220,120,80),
            baseHp = 130, baseAtk = 8, baseDef = 6, baseLck = 3,
            hpPerLevel = 15, atkPerLevel = 2, defPerLevel = 1.5,
            desc = "Tanky fighter. High HP & DEF.",
            skill = { id="bash", name="Shield Bash", cd=5,
                desc="2.5x dmg + stun adjacent enemy" },
        },
        mage = {
            id = "mage", name = "Mage", icon = "✨",
            color = Color3.fromRGB(120,160,240),
            baseHp = 85, baseAtk = 6, baseDef = 3, baseLck = 5,
            hpPerLevel = 10, atkPerLevel = 3, defPerLevel = 1,
            desc = "Squishy nuker. Hits ALL enemies.",
            skill = { id="fireball", name="Fireball", cd=6,
                desc="1.5x dmg to ALL enemies" },
        },
        rogue = {
            id = "rogue", name = "Rogue", icon = "🗡",
            color = Color3.fromRGB(140,220,140),
            baseHp = 95, baseAtk = 7, baseDef = 4, baseLck = 10,
            hpPerLevel = 11, atkPerLevel = 2.5, defPerLevel = 1,
            desc = "Lucky assassin. High crit chance.",
            skill = { id="backstab", name="Backstab", cd=4,
                desc="3.5x dmg, ignores DEF, adjacent" },
        },
    }
    local CLASS_ORDER = {"warrior", "mage", "rogue"}
    
    -- ════════════════════════════════════════════════════════════════
    -- 2. DATA: ENEMIES & BOSSES
    -- ════════════════════════════════════════════════════════════════
    
    local ENEMIES = {
        {id="slime",    name="Slime",      icon="🟢", hp=25,  atk=4,  def=0, xp=6,  gold=3},
        {id="rat",      name="Giant Rat",  icon="🐀", hp=22,  atk=4,  def=1, xp=6,  gold=5},
        {id="bat",      name="Bat",        icon="🦇", hp=18,  atk=5,  def=1, xp=7,  gold=4},
        {id="goblin",   name="Goblin",     icon="👹", hp=35,  atk=6,  def=2, xp=10, gold=7},
        {id="skeleton", name="Skeleton",   icon="💀", hp=45,  atk=8,  def=3, xp=14, gold=9},
        {id="ghost",    name="Ghost",      icon="👻", hp=55,  atk=10, def=6, xp=20, gold=12},
        {id="orc",      name="Orc",        icon="👺", hp=70,  atk=11, def=4, xp=22, gold=15},
        {id="darkmage", name="Dark Mage",  icon="🧙", hp=50,  atk=15, def=2, xp=24, gold=18},
    }
    
    local BOSSES = {
        {name="Slime King",    icon="🟩", hp=250,  atk=14, def=4,  xp=150,  gold=120},
        {name="Bone Lord",     icon="☠",  hp=400,  atk=20, def=6,  xp=250,  gold=200},
        {name="Demon Prince",  icon="😈", hp=700,  atk=28, def=9,  xp=500,  gold=400},
        {name="Void Wraith",   icon="🌑", hp=1200, atk=38, def=13, xp=900,  gold=700},
        {name="Lich King",     icon="🧛", hp=2000, atk=50, def=18, xp=1500, gold=1200},
    }
    
    -- ════════════════════════════════════════════════════════════════
    -- 3. DATA: ITEMS
    -- ════════════════════════════════════════════════════════════════
    
    local RARITIES = {
        {id="common",    name="Common",    color=Color3.fromRGB(170,170,175), mult=1.0, weight=100},
        {id="uncommon",  name="Uncommon",  color=Color3.fromRGB(100,220,120), mult=1.5, weight=50},
        {id="rare",      name="Rare",      color=Color3.fromRGB(90,160,255),  mult=2.2, weight=20},
        {id="epic",      name="Epic",      color=Color3.fromRGB(190,110,255), mult=3.2, weight=8},
        {id="legendary", name="Legendary", color=Color3.fromRGB(255,180,60),  mult=5.0, weight=3},
        {id="mythic",    name="Mythic",    color=Color3.fromRGB(255,80,90),   mult=7.5, weight=1},
    }
    
    local WEAPONS = {
        {name="Dagger",      atk=4},
        {name="Short Sword", atk=6},
        {name="Sword",       atk=8},
        {name="Spear",       atk=9},
        {name="Axe",         atk=10},
        {name="Greatsword",  atk=13},
    }
    local ARMORS = {
        {name="Leather Armor", def=2},
        {name="Chainmail",     def=4},
        {name="Plate Armor",   def=7},
        {name="Mithril Mail",  def=9},
    }
    local ACCESSORIES = {
        {name="Ring",     hp=12},
        {name="Amulet",   hp=20},
        {name="Talisman", hp=15, lck=2},
        {name="Charm",    hp=8,  lck=4},
        {name="Pendant",  def=2, hp=5},
    }
    
    -- ════════════════════════════════════════════════════════════════
    -- 4. DATA: META UPGRADES
    -- ════════════════════════════════════════════════════════════════
    
    local META_UPGRADES = {
        {id="hp",      name="Vitality",     icon="❤", maxLevel=20, costBase=5,  costMult=1.5, perLevel=10, desc="+10 Max HP / level"},
        {id="atk",     name="Strength",     icon="💪", maxLevel=20, costBase=5,  costMult=1.5, perLevel=1,  desc="+1 ATK / level"},
        {id="def",     name="Fortitude",    icon="🛡", maxLevel=20, costBase=5,  costMult=1.5, perLevel=1,  desc="+1 DEF / level"},
        {id="lck",     name="Luck",         icon="🍀", maxLevel=15, costBase=8,  costMult=1.6, perLevel=1,  desc="+1 LCK / level"},
        {id="gold",    name="Greed",        icon="💰", maxLevel=10, costBase=10, costMult=1.8, perLevel=15, desc="+15 starting gold"},
        {id="potions", name="Alchemist",    icon="🧪", maxLevel=5,  costBase=20, costMult=2.0, perLevel=1,  desc="+1 starting potion"},
        {id="start",   name="Head Start",   icon="🚪", maxLevel=5,  costBase=50, costMult=3.0, perLevel=1,  desc="Start at floor N+1"},
        {id="revive",  name="Second Chance",icon="⚱",  maxLevel=1,  costBase=100,costMult=1.0, perLevel=1,  desc="Revive once per run at 50% HP"},
    }
    
    -- ════════════════════════════════════════════════════════════════
    -- 5. SAVE / LOAD (META)
    -- ════════════════════════════════════════════════════════════════
    
    local SAVE_FILE = "roguelike_meta_v1.json"
    local hasFileAPI = (writefile and readfile and isfile)
    
    local function newMeta()
        return {
            soulShards = 0,
            totalShards = 0,
            bestFloor = 0,
            runsCompleted = 0,
            lastClass = "warrior",
            upgrades = {},
        }
    end
    
    local meta = newMeta()
    
    local function saveMeta()
        if not hasFileAPI then return end
        pcall(function()
            writefile(SAVE_FILE, HS:JSONEncode(meta))
        end)
    end
    
    local function loadMeta()
        if not hasFileAPI or not isfile(SAVE_FILE) then return end
        pcall(function()
            local d = HS:JSONDecode(readfile(SAVE_FILE))
            if type(d) == "table" then
                for k, v in pairs(d) do meta[k] = v end
                meta.upgrades = meta.upgrades or {}
            end
        end)
    end
    
    loadMeta()
    
    -- ════════════════════════════════════════════════════════════════
    -- 6. META HELPERS
    -- ════════════════════════════════════════════════════════════════
    
    local function upgLevel(id) return meta.upgrades[id] or 0 end
    
    local function upgCost(upg)
        return math.floor(upg.costBase * (upg.costMult ^ upgLevel(upg.id)))
    end
    
    local function buyUpgrade(upg)
        local lvl = upgLevel(upg.id)
        if lvl >= upg.maxLevel then return false end
        local cost = upgCost(upg)
        if meta.soulShards < cost then return false end
        meta.soulShards = meta.soulShards - cost
        meta.upgrades[upg.id] = lvl + 1
        saveMeta()
        return true
    end
    
    local function metaBonus(id)
        local upg
        for _, u in ipairs(META_UPGRADES) do
            if u.id == id then upg = u; break end
        end
        if not upg then return 0 end
        return upgLevel(id) * upg.perLevel
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 7. RUN STATE
    -- ════════════════════════════════════════════════════════════════
    
    local run = nil
    
    local function xpToNext(level)
        return math.floor(30 * (1.35 ^ (level - 1)))
    end
    
    local function newRun(classId)
        local cls = CLASSES[classId]
        local r = {
            class = classId,
            floor = 1,
            player = {
                hp = 0, maxHp = 0,
                atk = 0, def = 0, lck = 0,
                level = 1, xp = 0, xpNext = xpToNext(1),
                gold = 0,
                potions = 0,
                equipment = {weapon=nil, armor=nil, accessory=nil},
            },
            enemiesKilled = 0,
            floorsCleared = 0,
            skillCd = 0,
            stunned = {},
            hasRevived = false,
            log = {},
            dungeon = nil,
            playerPos = {x=5, y=5},
            isDead = false,
        }
        r.player.maxHp = cls.baseHp + metaBonus("hp")
        r.player.hp    = r.player.maxHp
        r.player.atk   = cls.baseAtk + metaBonus("atk")
        r.player.def   = cls.baseDef + metaBonus("def")
        r.player.lck   = cls.baseLck + metaBonus("lck")
        r.player.gold  = metaBonus("gold")
        r.player.potions = 1 + metaBonus("potions")
        return r
    end
    
    local function logMsg(msg, color)
        if not run then return end
        table.insert(run.log, {text=msg, color=color or Color3.fromRGB(200,200,210), time=tick()})
        if #run.log > 10 then table.remove(run.log, 1) end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 8. STATS
    -- ════════════════════════════════════════════════════════════════
    
    local function recomputeStats()
        if not run then return end
        local p = run.player
        local cls = CLASSES[run.class]
        local eqAtk, eqDef, eqHp, eqLck = 0, 0, 0, 0
        for _, item in pairs(p.equipment) do
            if item then
                eqAtk = eqAtk + (item.atk or 0)
                eqDef = eqDef + (item.def or 0)
                eqHp  = eqHp  + (item.hp  or 0)
                eqLck = eqLck + (item.lck or 0)
            end
        end
        local lvl = p.level - 1
        p.maxHp = cls.baseHp + metaBonus("hp") + math.floor(lvl * cls.hpPerLevel) + eqHp
        p.atk   = cls.baseAtk + metaBonus("atk") + math.floor(lvl * cls.atkPerLevel) + eqAtk
        p.def   = cls.baseDef + metaBonus("def") + math.floor(lvl * cls.defPerLevel) + eqDef
        p.lck   = cls.baseLck + metaBonus("lck") + eqLck
        if p.hp > p.maxHp then p.hp = p.maxHp end
    end
    
    local function gainXp(amt)
        local p = run.player
        p.xp = p.xp + amt
        while p.xp >= p.xpNext do
            p.xp = p.xp - p.xpNext
            p.level = p.level + 1
            p.xpNext = xpToNext(p.level)
            recomputeStats()
            p.hp = p.maxHp
            logMsg(string.format("⬆ Level up! → Lv %d", p.level), Color3.fromRGB(180,255,180))
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 9. LOOT
    -- ════════════════════════════════════════════════════════════════
    
    local function rollRarity(floorNum)
        local weights, total = {}, 0
        for _, r in ipairs(RARITIES) do
            local w = r.weight * (1 + floorNum * 0.06)
            if r.id ~= "common" then w = w * (1 + floorNum * 0.04) end
            weights[r.id] = w
            total = total + w
        end
        local roll = math.random() * total
        local cum = 0
        for _, r in ipairs(RARITIES) do
            cum = cum + weights[r.id]
            if roll <= cum then return r end
        end
        return RARITIES[1]
    end
    
    local function generateItem(floorNum)
        local rarity = rollRarity(floorNum)
        local slot = ({"weapon","armor","accessory"})[math.random(1,3)]
        local item = {slot=slot, rarity=rarity}
        local mult = rarity.mult * (0.9 + math.random() * 0.2)
        if slot == "weapon" then
            local base = WEAPONS[math.random(1, #WEAPONS)]
            item.name = rarity.name .. " " .. base.name
            item.atk = math.max(1, math.floor(base.atk * mult))
        elseif slot == "armor" then
            local base = ARMORS[math.random(1, #ARMORS)]
            item.name = rarity.name .. " " .. base.name
            item.def = math.max(1, math.floor(base.def * mult))
        else
            local base = ACCESSORIES[math.random(1, #ACCESSORIES)]
            item.name = rarity.name .. " " .. base.name
            if base.hp  then item.hp  = math.floor(base.hp * mult)  end
            if base.def then item.def = math.floor(base.def * mult) end
            if base.lck then item.lck = math.floor(base.lck * mult) end
        end
        return item
    end
    
    local function itemScore(it)
        return (it.atk or 0)*3 + (it.def or 0)*2 + (it.hp or 0)*0.3 + (it.lck or 0)*2
    end
    
    local function dropLoot(count)
        for _ = 1, count do
            local item = generateItem(run.floor)
            local cur = run.player.equipment[item.slot]
            if not cur or itemScore(item) > itemScore(cur) then
                if cur then
                    local sell = math.floor(itemScore(cur) * 2 + run.floor * 3)
                    run.player.gold = run.player.gold + sell
                    logMsg(string.format("Sold %s for %dg", cur.name, sell), Color3.fromRGB(170,170,180))
                end
                run.player.equipment[item.slot] = item
                recomputeStats()
                logMsg(string.format("Equipped: %s", item.name), item.rarity.color)
            else
                local sell = math.floor(itemScore(item) * 2 + run.floor * 5)
                run.player.gold = run.player.gold + sell
                logMsg(string.format("Sold %s for %dg", item.name, sell), Color3.fromRGB(170,170,180))
            end
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 10. DUNGEON GENERATION
    -- ════════════════════════════════════════════════════════════════
    
    local function generateFloor(floorNum)
        local grid = {}
        for y = 1, GRID_SIZE do
            grid[y] = {}
            for x = 1, GRID_SIZE do
                grid[y][x] = {type="floor"}
            end
        end
        
        -- Random walls
        local wallCount = 5 + math.min(floorNum, 15)
        local placed = 0
        local tries = 0
        while placed < wallCount and tries < 200 do
            tries = tries + 1
            local x = math.random(2, GRID_SIZE-1)
            local y = math.random(2, GRID_SIZE-1)
            if grid[y][x].type == "floor" and not (x==5 and y==5) then
                grid[y][x].type = "wall"
                placed = placed + 1
            end
        end
        grid[5][5] = {type="floor"}
        local ppos = {x=5, y=5}
        
        -- Stairs
        local stairsX, stairsY
        local stry = 0
        repeat
            stry = stry + 1
            stairsX, stairsY = math.random(1, GRID_SIZE), math.random(1, GRID_SIZE)
        until (grid[stairsY][stairsX].type == "floor" and not (stairsX==5 and stairsY==5)) or stry > 50
        grid[stairsY][stairsX] = {type="stairs"}
        
        local isBoss = (floorNum % 5 == 0)
        local enemyList = {}
        local scale = 1 + floorNum * 0.15
        
        if isBoss then
            local bx, by = 1, 1
            local tries2 = 0
            repeat
                tries2 = tries2 + 1
                bx, by = math.random(1, GRID_SIZE), math.random(1, GRID_SIZE)
            until (grid[by][bx].type == "floor" and math.abs(bx-5) + math.abs(by-5) > 3) or tries2 > 50
            local bdef = BOSSES[math.min(math.floor(floorNum / 5), #BOSSES)]
            local boss = {
                name = bdef.name, icon = bdef.icon,
                hp = math.floor(bdef.hp * scale),
                maxHp = math.floor(bdef.hp * scale),
                atk = math.floor(bdef.atk * scale),
                def = math.floor(bdef.def * scale),
                xp = math.floor(bdef.xp * scale),
                gold = math.floor(bdef.gold * scale),
                x = bx, y = by, isBoss = true,
            }
            grid[by][bx] = {type="enemy", enemy=boss}
            table.insert(enemyList, boss)
            
            for _ = 1, 2 do
                local ex, ey = 1, 1
                local tries3 = 0
                repeat
                    tries3 = tries3 + 1
                    ex, ey = math.random(1, GRID_SIZE), math.random(1, GRID_SIZE)
                until (grid[ey][ex].type == "floor" and not (ex==5 and ey==5)) or tries3 > 30
                if grid[ey][ex].type == "floor" and not (ex==5 and ey==5) then
                    local def = ENEMIES[math.random(1, #ENEMIES)]
                    local e = {
                        name=def.name, icon=def.icon,
                        hp=math.floor(def.hp*scale), maxHp=math.floor(def.hp*scale),
                        atk=math.floor(def.atk*scale), def=math.floor(def.def*scale),
                        xp=math.floor(def.xp*scale), gold=math.floor(def.gold*scale),
                        x=ex, y=ey, isBoss=false,
                    }
                    grid[ey][ex] = {type="enemy", enemy=e}
                    table.insert(enemyList, e)
                end
            end
            grid[stairsY][stairsX] = {type="stairs", locked=true}
        else
            local count = math.min(3 + math.floor(floorNum / 3), 6)
            for _ = 1, count do
                local ex, ey = 1, 1
                local tries4 = 0
                repeat
                    tries4 = tries4 + 1
                    ex, ey = math.random(1, GRID_SIZE), math.random(1, GRID_SIZE)
                until (grid[ey][ex].type == "floor" and not (ex==5 and ey==5) 
                        and (math.abs(ex-5) + math.abs(ey-5) > 1)) or tries4 > 40
                if grid[ey][ex].type == "floor" then
                    local def = ENEMIES[math.random(1, #ENEMIES)]
                    local e = {
                        name=def.name, icon=def.icon,
                        hp=math.floor(def.hp*scale), maxHp=math.floor(def.hp*scale),
                        atk=math.floor(def.atk*scale), def=math.floor(def.def*scale),
                        xp=math.floor(def.xp*scale), gold=math.floor(def.gold*scale),
                        x=ex, y=ey, isBoss=false,
                    }
                    grid[ey][ex] = {type="enemy", enemy=e}
                    table.insert(enemyList, e)
                end
            end
            for _ = 1, 1 + math.floor(math.random() * 2) do
                local cx, cy = 1, 1
                local tries5 = 0
                repeat
                    tries5 = tries5 + 1
                    cx, cy = math.random(1, GRID_SIZE), math.random(1, GRID_SIZE)
                until (grid[cy][cx].type == "floor" and not (cx==5 and cy==5) 
                        and not (cx==stairsX and cy==stairsY)) or tries5 > 30
                if grid[cy][cx].type == "floor" then
                    grid[cy][cx] = {type="chest"}
                end
            end
        end
        
        return {
            grid = grid, playerPos = ppos,
            stairs = {x=stairsX, y=stairsY},
            enemies = enemyList, isBoss = isBoss,
        }
    end
    
    local function startFloor(floorNum)
        run.floor = floorNum
        run.dungeon = generateFloor(floorNum)
        run.stunned = {}
        if floorNum > meta.bestFloor then
            meta.bestFloor = floorNum
            saveMeta()
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 11. COMBAT
    -- ════════════════════════════════════════════════════════════════
    
    local function rollCrit(lck)
        return math.random() < (0.05 + lck * 0.008)
    end
    
    local handleDeath -- forward
    
    local function playerAttack(enemy, isSkill, skillMult, ignoreDef)
        local p = run.player
        local base = p.atk * (isSkill and skillMult or 1)
        local variance = 0.85 + math.random() * 0.3
        local defMod = ignoreDef and 0 or enemy.def * 0.7
        local dmg = math.max(1, math.floor(base * variance - defMod))
        local crit = rollCrit(p.lck)
        if crit then dmg = math.floor(dmg * 2.5) end
        enemy.hp = enemy.hp - dmg
        logMsg(string.format("%s%s → %d dmg", crit and "💥CRIT " or "", enemy.name, dmg),
            crit and Color3.fromRGB(255,220,100) or Color3.fromRGB(255,200,200))
        
        if enemy.hp <= 0 then
            local idx
            for i, e in ipairs(run.dungeon.enemies) do
                if e == enemy then idx = i; break end
            end
            if idx then table.remove(run.dungeon.enemies, idx) end
            run.dungeon.grid[enemy.y][enemy.x] = {type="floor"}
            run.enemiesKilled = run.enemiesKilled + 1
            p.gold = p.gold + enemy.gold
            gainXp(enemy.xp)
            logMsg(string.format("⚔ %s slain! +%d XP +%dg", enemy.name, enemy.xp, enemy.gold),
                Color3.fromRGB(180,240,180))
            if math.random() < 0.35 or enemy.isBoss then
                dropLoot(enemy.isBoss and 2 or 1)
            end
            if enemy.isBoss then
                local st = run.dungeon.stairs
                run.dungeon.grid[st.y][st.x].locked = false
                logMsg("👑 Boss defeated! Stairs unlocked.", Color3.fromRGB(255,220,100))
            end
        end
    end
    
    local function enemiesTakeTurn()
        local targets = {}
        for _, e in ipairs(run.dungeon.enemies) do table.insert(targets, e) end
        local ppos = run.dungeon.playerPos
        
        for _, e in ipairs(targets) do
            if e.hp <= 0 then continue end
            if run.stunned[e] and run.stunned[e] > 0 then
                run.stunned[e] = run.stunned[e] - 1
                if run.stunned[e] <= 0 then run.stunned[e] = nil end
                continue
            end
            local dx = ppos.x - e.x
            local dy = ppos.y - e.y
            local dist = math.abs(dx) + math.abs(dy)
            
            if dist == 1 then
                local dmg = math.max(1, math.floor(e.atk * (0.85 + math.random() * 0.3) - run.player.def * 0.7))
                run.player.hp = run.player.hp - dmg
                logMsg(string.format("%s hits you for %d", e.name, dmg), Color3.fromRGB(255,150,150))
                if run.player.hp <= 0 then
                    handleDeath()
                    return
                end
            elseif dist <= 10 then
                local moves = {}
                if dx ~= 0 then table.insert(moves, {x=e.x + (dx>0 and 1 or -1), y=e.y}) end
                if dy ~= 0 then table.insert(moves, {x=e.x, y=e.y + (dy>0 and 1 or -1)}) end
                -- Shuffle
                for i = #moves, 2, -1 do
                    local j = math.random(1, i)
                    moves[i], moves[j] = moves[j], moves[i]
                end
                for _, mv in ipairs(moves) do
                    if mv.x >= 1 and mv.x <= GRID_SIZE and mv.y >= 1 and mv.y <= GRID_SIZE then
                        local t = run.dungeon.grid[mv.y][mv.x]
                        if t.type == "floor" then
                            local blocked = false
                            for _, e2 in ipairs(run.dungeon.enemies) do
                                if e2 ~= e and e2.hp > 0 and e2.x == mv.x and e2.y == mv.y then
                                    blocked = true; break
                                end
                            end
                            if not blocked then
                                run.dungeon.grid[e.y][e.x] = {type="floor"}
                                e.x, e.y = mv.x, mv.y
                                run.dungeon.grid[mv.y][mv.x] = {type="enemy", enemy=e}
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 12. PLAYER ACTIONS
    -- ════════════════════════════════════════════════════════════════
    
    local tryMove -- forward
    
    local function descend()
        local heal = math.floor(run.player.maxHp * 0.15)
        run.player.hp = math.min(run.player.maxHp, run.player.hp + heal)
        run.floorsCleared = run.floorsCleared + 1
        startFloor(run.floor + 1)
        logMsg(string.format("↓ Floor %d — healed %d HP", run.floor, heal), Color3.fromRGB(150,220,255))
        refreshUI()
    end
    
    tryMove = function(dx, dy)
        if not run or run.isDead then return end
        local ppos = run.dungeon.playerPos
        local nx, ny = ppos.x + dx, ppos.y + dy
        if nx < 1 or nx > GRID_SIZE or ny < 1 or ny > GRID_SIZE then return end
        local tile = run.dungeon.grid[ny][nx]
        local spentTurn = false
        
        if tile.type == "wall" then
            return
        elseif tile.type == "enemy" then
            playerAttack(tile.enemy)
            spentTurn = true
        elseif tile.type == "chest" then
            run.dungeon.playerPos = {x=nx, y=ny}
            run.dungeon.grid[ny][nx] = {type="floor"}
            dropLoot(1)
            logMsg("📦 Chest opened!", Color3.fromRGB(255,220,100))
            spentTurn = true
        elseif tile.type == "stairs" then
            if tile.locked then
                logMsg("🔒 Defeat the boss first!", Color3.fromRGB(255,150,150))
                return
            end
            descend()
            return
        elseif tile.type == "floor" then
            run.dungeon.playerPos = {x=nx, y=ny}
            spentTurn = true
        end
        
        if spentTurn then
            if #run.dungeon.enemies > 0 then
                enemiesTakeTurn()
            end
            if not run or run.isDead then return end
            if run.skillCd > 0 then run.skillCd = run.skillCd - 1 end
            refreshUI()
        end
    end
    
    local function useSkill()
        if not run or run.isDead then return end
        if run.skillCd > 0 then
            logMsg(string.format("Skill on cooldown (%d)", run.skillCd), Color3.fromRGB(255,180,180))
            return
        end
        local cls = CLASSES[run.class]
        local ppos = run.dungeon.playerPos
        
        if cls.skill.id == "bash" or cls.skill.id == "backstab" then
            local adj
            for _, e in ipairs(run.dungeon.enemies) do
                if math.abs(e.x - ppos.x) + math.abs(e.y - ppos.y) == 1 then
                    adj = e; break
                end
            end
            if not adj then
                logMsg("⚠ No adjacent enemy", Color3.fromRGB(255,180,180))
                return
            end
            if cls.skill.id == "bash" then
                run.stunned[adj] = 1
                playerAttack(adj, true, 2.5, false)
                logMsg("🛡 Shield Bash!", Color3.fromRGB(180,180,255))
            else
                playerAttack(adj, true, 3.5, true)
                logMsg("🗡 Backstab!", Color3.fromRGB(180,255,180))
            end
        elseif cls.skill.id == "fireball" then
            if #run.dungeon.enemies == 0 then
                logMsg("⚠ No enemies", Color3.fromRGB(255,180,180))
                return
            end
            local targets = {}
            for _, e in ipairs(run.dungeon.enemies) do table.insert(targets, e) end
            for _, e in ipairs(targets) do
                if e.hp > 0 then playerAttack(e, true, 1.5, false) end
            end
            logMsg("🔥 Fireball!", Color3.fromRGB(255,180,100))
        end
        
        run.skillCd = cls.skill.cd
        if #run.dungeon.enemies > 0 and run and not run.isDead then enemiesTakeTurn() end
        if run and not run.isDead then refreshUI() end
    end
    
    local function usePotion()
        if not run or run.isDead then return end
        if run.player.potions <= 0 then
            logMsg("⚠ No potions", Color3.fromRGB(255,180,180))
            return
        end
        if run.player.hp >= run.player.maxHp then
            logMsg("Already full HP", Color3.fromRGB(200,200,200))
            return
        end
        run.player.potions = run.player.potions - 1
        local heal = math.floor(run.player.maxHp * 0.5)
        run.player.hp = math.min(run.player.maxHp, run.player.hp + heal)
        logMsg(string.format("🧪 +%d HP", heal), Color3.fromRGB(180,255,180))
        if #run.dungeon.enemies > 0 then enemiesTakeTurn() end
        if run and not run.isDead then refreshUI() end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 13. DEATH / RETIRE
    -- ════════════════════════════════════════════════════════════════
    
    local lastDeath = nil
    
    handleDeath = function()
        if metaBonus("revive") > 0 and not run.hasRevived then
            run.hasRevived = true
            run.player.hp = math.floor(run.player.maxHp * 0.5)
            logMsg("⚱ Second Chance! Revived at 50% HP", Color3.fromRGB(255,220,100))
            return
        end
        local shards = run.floor * 3 + math.floor(run.player.level * 2) + run.enemiesKilled
        meta.soulShards = meta.soulShards + shards
        meta.totalShards = meta.totalShards + shards
        meta.runsCompleted = meta.runsCompleted + 1
        saveMeta()
        lastDeath = {
            shards = shards,
            floor = run.floor,
            kills = run.enemiesKilled,
            retired = false,
        }
        run = nil
        currentTab = "play"
        refreshUI()
    end
    
    local function retireRun()
        if not run then return end
        local shards = math.floor(run.floor * 1.5 + run.player.level + run.enemiesKilled * 0.5)
        meta.soulShards = meta.soulShards + shards
        meta.totalShards = meta.totalShards + shards
        meta.runsCompleted = meta.runsCompleted + 1
        saveMeta()
        lastDeath = {
            shards = shards,
            floor = run.floor,
            kills = run.enemiesKilled,
            retired = true,
        }
        run = nil
        currentTab = "play"
        refreshUI()
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 14. UI HELPERS
    -- ════════════════════════════════════════════════════════════════
    
    local function mkLabel(parent, size, pos, text, color, font, textSize)
        local l = Instance.new("TextLabel", parent)
        l.Size = size
        l.Position = pos
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextColor3 = color or Color3.fromRGB(220,220,230)
        l.Font = font or Enum.Font.Gotham
        l.TextSize = textSize or 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        return l
    end
    
    local function mkButton(parent, size, pos, text, bg, txtColor, cb)
        local b = Instance.new("TextButton", parent)
        b.Size = size
        b.Position = pos
        b.BackgroundColor3 = bg or Color3.fromRGB(45,45,60)
        b.Text = text
        b.TextColor3 = txtColor or Color3.fromRGB(240,240,250)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 12
        b.BorderSizePixel = 0
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        if cb then b.MouseButton1Click:Connect(cb) end
        return b
    end
    
    local function mkPanel(parent, size, pos, bg)
        local p = Instance.new("Frame", parent)
        p.Size = size
        p.Position = pos
        p.BackgroundColor3 = bg or Color3.fromRGB(22,22,30)
        p.BorderSizePixel = 0
        Instance.new("UICorner", p).CornerRadius = UDim.new(0, 6)
        return p
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 15. UI STRUCTURE
    -- ════════════════════════════════════════════════════════════════
    
    local parentGui = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "RoguelikeDungeon"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Enabled = false
    gui.Parent = parentGui
    
    local main = Instance.new("Frame", gui)
    main.Size = UDim2.new(0, 980, 0, 700)
    main.Position = UDim2.new(0.5, -490, 0.5, -350)
    main.BackgroundColor3 = Color3.fromRGB(15, 14, 20)
    main.BorderSizePixel = 0
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
    local mainStroke = Instance.new("UIStroke", main)
    mainStroke.Color = Color3.fromRGB(90, 70, 130)
    mainStroke.Thickness = 1
    
    -- Title bar
    local titleBar = Instance.new("Frame", main)
    titleBar.Size = UDim2.new(1, 0, 0, 36)
    titleBar.BackgroundColor3 = Color3.fromRGB(24, 20, 32)
    titleBar.BorderSizePixel = 0
    Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)
    local titleFill = Instance.new("Frame", titleBar)
    titleFill.Size = UDim2.new(1, 0, 0, 14)
    titleFill.Position = UDim2.new(0, 0, 1, -14)
    titleFill.BackgroundColor3 = titleBar.BackgroundColor3
    titleFill.BorderSizePixel = 0
    
    local titleLbl = Instance.new("TextLabel", titleBar)
    titleLbl.Size = UDim2.new(1, -90, 1, 0)
    titleLbl.Position = UDim2.new(0, 14, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "🏰 Roguelike Dungeon"
    titleLbl.TextColor3 = Color3.fromRGB(230, 220, 250)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local shardLbl = Instance.new("TextLabel", titleBar)
    shardLbl.Size = UDim2.new(0, 160, 1, 0)
    shardLbl.Position = UDim2.new(1, -240, 0, 0)
    shardLbl.BackgroundTransparency = 1
    shardLbl.Text = ""
    shardLbl.TextColor3 = Color3.fromRGB(200, 160, 255)
    shardLbl.Font = Enum.Font.GothamBold
    shardLbl.TextSize = 12
    shardLbl.TextXAlignment = Enum.TextXAlignment.Right
    
    local closeBtn = mkButton(titleBar, UDim2.new(0, 28, 0, 28), UDim2.new(1, -32, 0.5, -14), "✕",
        Color3.fromRGB(60, 30, 40), Color3.fromRGB(255, 200, 200),
        function() gui.Enabled = false end)
    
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
    
    -- Tab bar
    local tabBar = Instance.new("Frame", main)
    tabBar.Size = UDim2.new(1, -16, 0, 34)
    tabBar.Position = UDim2.new(0, 8, 0, 44)
    tabBar.BackgroundColor3 = Color3.fromRGB(22, 20, 30)
    tabBar.BorderSizePixel = 0
    Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 6)
    local tabLayout = Instance.new("UIListLayout", tabBar)
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    Instance.new("UIPadding", tabBar).PaddingLeft = UDim.new(0, 6)
    
    local TABS = {
        {id="play",    name="🎮 Play"},
        {id="rebirth", name="✨ Rebirth"},
        {id="help",    name="❓ Help"},
    }
    local tabButtons = {}
    local currentTab = "play"
    
    -- Content
    local content = Instance.new("Frame", main)
    content.Size = UDim2.new(1, -16, 1, -100)
    content.Position = UDim2.new(0, 8, 0, 84)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    
    -- ════════════════════════════════════════════════════════════════
    -- 16. CONTENT RENDERERS
    -- ════════════════════════════════════════════════════════════════
    
    local refreshUI -- forward
    
    local function clearContent()
        for _, c in ipairs(content:GetChildren()) do c:Destroy() end
    end
    
    local function setTab(tabId)
        currentTab = tabId
        for id, btn in pairs(tabButtons) do
            if id == tabId then
                btn.BackgroundColor3 = Color3.fromRGB(70, 50, 100)
                btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                btn.BackgroundColor3 = Color3.fromRGB(22, 20, 30)
                btn.TextColor3 = Color3.fromRGB(150, 140, 160)
            end
        end
        refreshUI()
    end
    
    for _, tdef in ipairs(TABS) do
        local btn = Instance.new("TextButton", tabBar)
        btn.Size = UDim2.new(0, 120, 0, 24)
        btn.BackgroundColor3 = Color3.fromRGB(22, 20, 30)
        btn.Text = tdef.name
        btn.TextColor3 = Color3.fromRGB(150, 140, 160)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.BorderSizePixel = 0
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        btn.MouseButton1Click:Connect(function() setTab(tdef.id) end)
        tabButtons[tdef.id] = btn
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 17. RENDER: MENU (CLASS SELECT)
    -- ════════════════════════════════════════════════════════════════
    
    local function startRun(classId)
        run = newRun(classId)
        meta.lastClass = classId
        saveMeta()
        startFloor(1 + metaBonus("start"))
        logMsg(string.format("Run started — %s (Floor %d)", CLASSES[classId].name, run.floor),
            CLASSES[classId].color)
        refreshUI()
    end
    
    local function renderMenu()
        local wrap = mkPanel(content, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0))
        
        local titleLbl = mkLabel(wrap, UDim2.new(1, -40, 0, 40), UDim2.new(0, 20, 0, 20),
            "Choose Your Class", Color3.fromRGB(220, 210, 240), Enum.Font.GothamBold, 22)
        titleLbl.TextXAlignment = Enum.TextXAlignment.Center
        
        -- Last death info
        if lastDeath then
            local sub = mkLabel(wrap, UDim2.new(1, -40, 0, 30), UDim2.new(0, 20, 0, 64),
                string.format("%s — Floor %d, %d kills → +%d 💎",
                    lastDeath.retired and "Retired" or "You died",
                    lastDeath.floor, lastDeath.kills, lastDeath.shards),
                Color3.fromRGB(200, 160, 255), Enum.Font.Gotham, 14)
            sub.TextXAlignment = Enum.TextXAlignment.Center
        else
            local sub = mkLabel(wrap, UDim2.new(1, -40, 0, 30), UDim2.new(0, 20, 0, 64),
                meta.runsCompleted > 0 
                    and string.format("Best floor: %d | Runs: %d", meta.bestFloor, meta.runsCompleted)
                    or "A dark dungeon awaits...",
                Color3.fromRGB(150, 140, 170), Enum.Font.Gotham, 13)
            sub.TextXAlignment = Enum.TextXAlignment.Center
        end
        
        -- 3 class cards
        local cardW = 280
        local gap = 20
        local totalW = cardW * 3 + gap * 2
        local startX = (content.AbsoluteSize.X - totalW) / 2
        if startX < 20 then startX = 20 end
        -- fallback: use fixed math based on 980-16 = 964
        startX = (964 - totalW) / 2
        
        for i, clsId in ipairs(CLASS_ORDER) do
            local cls = CLASSES[clsId]
            local card = mkPanel(wrap, UDim2.new(0, cardW, 0, 400),
                UDim2.new(0, startX + (i-1)*(cardW+gap), 0, 120), Color3.fromRGB(28, 26, 38))
            local cardStroke = Instance.new("UIStroke", card)
            cardStroke.Color = cls.color
            cardStroke.Thickness = 2
            
            mkLabel(card, UDim2.new(1, -20, 0, 60), UDim2.new(0, 10, 0, 10),
                cls.icon, cls.color, Enum.Font.GothamBold, 48).TextXAlignment = Enum.TextXAlignment.Center
            
            mkLabel(card, UDim2.new(1, -20, 0, 30), UDim2.new(0, 10, 0, 80),
                cls.name, cls.color, Enum.Font.GothamBold, 20).TextXAlignment = Enum.TextXAlignment.Center
            
            mkLabel(card, UDim2.new(1, -20, 0, 40), UDim2.new(0, 10, 0, 115),
                cls.desc, Color3.fromRGB(190, 185, 205), Enum.Font.Gotham, 11).TextXAlignment = Enum.TextXAlignment.Center
            
            local statsY = 165
            local stats = {
                {"❤ HP",  cls.baseHp + metaBonus("hp")},
                {"💪 ATK", cls.baseAtk + metaBonus("atk")},
                {"🛡 DEF", cls.baseDef + metaBonus("def")},
                {"🍀 LCK", cls.baseLck + metaBonus("lck")},
            }
            for si, s in ipairs(stats) do
                mkLabel(card, UDim2.new(1, -20, 0, 18), UDim2.new(0, 16, 0, statsY + (si-1)*18),
                    s[1], Color3.fromRGB(200, 195, 220), Enum.Font.Gotham, 12)
                mkLabel(card, UDim2.new(0, 100, 0, 18), UDim2.new(1, -116, 0, statsY + (si-1)*18),
                    tostring(s[2]), Color3.fromRGB(230, 225, 250), Enum.Font.GothamBold, 12)
                    .TextXAlignment = Enum.TextXAlignment.Right
            end
            
            -- Skill box
            local skillBox = mkPanel(card, UDim2.new(1, -32, 0, 70), UDim2.new(0, 16, 0, 250),
                Color3.fromRGB(38, 34, 50))
            mkLabel(skillBox, UDim2.new(1, -16, 0, 16), UDim2.new(0, 8, 0, 6),
                cls.skill.name .. " (CD:" .. cls.skill.cd .. ")",
                Color3.fromRGB(255, 220, 150), Enum.Font.GothamBold, 12)
            local desc = mkLabel(skillBox, UDim2.new(1, -16, 0, 40), UDim2.new(0, 8, 0, 24),
                cls.skill.desc, Color3.fromRGB(200, 195, 220), Enum.Font.Gotham, 11)
            desc.TextWrapped = true
            desc.TextYAlignment = Enum.TextYAlignment.Top
            
            -- Start button
            local startBtn = mkButton(card, UDim2.new(1, -32, 0, 44), UDim2.new(0, 16, 1, -60),
                "▶ START RUN", cls.color, Color3.fromRGB(255, 255, 255),
                function() startRun(clsId) end)
            startBtn.TextSize = 14
            
            -- Highlight last used
            if clsId == meta.lastClass then
                cardStroke.Thickness = 3
                mkLabel(card, UDim2.new(0, 100, 0, 18), UDim2.new(1, -116, 0, 6),
                    "★ Last", Color3.fromRGB(255, 220, 100), Enum.Font.GothamBold, 11)
                    .TextXAlignment = Enum.TextXAlignment.Right
            end
        end
        
        -- Footer
        mkLabel(wrap, UDim2.new(1, -40, 0, 24), UDim2.new(0, 20, 1, -50),
            "Tip: spend 💎 Soul Shards in the Rebirth tab for permanent upgrades",
            Color3.fromRGB(130, 120, 150), Enum.Font.Gotham, 11)
            .TextXAlignment = Enum.TextXAlignment.Center
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 18. RENDER: GAME
    -- ════════════════════════════════════════════════════════════════
    
    local function renderDungeon(parent)
        local dungeonWrap = mkPanel(parent, UDim2.new(0, 400, 0, 400), UDim2.new(0, 140, 0, 40),
            Color3.fromRGB(10, 9, 15))
        
        local dungeon = run.dungeon
        for y = 1, GRID_SIZE do
            for x = 1, GRID_SIZE do
                local t = dungeon.grid[y][x]
                local isPlayer = (x == dungeon.playerPos.x and y == dungeon.playerPos.y)
                
                local btn = Instance.new("TextButton", dungeonWrap)
                btn.Size = UDim2.new(0, TILE_SIZE - 2, 0, TILE_SIZE - 2)
                btn.Position = UDim2.new(0, (x-1) * TILE_SIZE + 1, 0, (y-1) * TILE_SIZE + 1)
                btn.BackgroundColor3 = Color3.fromRGB(45, 42, 55)
                btn.Text = ""
                btn.BorderSizePixel = 0
                btn.TextSize = 22
                btn.Font = Enum.Font.GothamBold
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 3)
                
                if isPlayer then
                    btn.BackgroundColor3 = CLASSES[run.class].color
                    btn.Text = "@"
                    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    btn.TextSize = 24
                elseif t.type == "wall" then
                    btn.BackgroundColor3 = Color3.fromRGB(28, 24, 38)
                elseif t.type == "floor" then
                    btn.BackgroundColor3 = Color3.fromRGB(45, 42, 55)
                elseif t.type == "enemy" then
                    btn.BackgroundColor3 = t.enemy.isBoss 
                        and Color3.fromRGB(180, 60, 90) 
                        or Color3.fromRGB(110, 50, 65)
                    btn.Text = t.enemy.icon
                    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    if t.enemy.hp < t.enemy.maxHp * 0.5 then
                        btn.BackgroundColor3 = t.enemy.isBoss 
                            and Color3.fromRGB(140, 40, 60) 
                            or Color3.fromRGB(90, 35, 50)
                    end
                elseif t.type == "chest" then
                    btn.BackgroundColor3 = Color3.fromRGB(150, 110, 40)
                    btn.Text = "📦"
                    btn.TextColor3 = Color3.fromRGB(255, 240, 200)
                elseif t.type == "stairs" then
                    btn.BackgroundColor3 = t.locked 
                        and Color3.fromRGB(70, 70, 100) 
                        or Color3.fromRGB(80, 130, 200)
                    btn.Text = t.locked and "🔒" or "⬇"
                    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
                
                -- Hover info
                if t.type == "enemy" then
                    btn.MouseEnter:Connect(function()
                        logMsg(string.format("👁 %s: %d/%d HP · ATK %d · DEF %d",
                            t.enemy.name, t.enemy.hp, t.enemy.maxHp, t.enemy.atk, t.enemy.def),
                            Color3.fromRGB(220, 220, 230))
                    end)
                end
            end
        end
    end
    
    local function renderArrows(parent)
        local pad = Instance.new("Frame", parent)
        pad.Size = UDim2.new(0, 180, 0, 180)
        pad.Position = UDim2.new(0, 250, 0, 470)
        pad.BackgroundTransparency = 1
        
        local up    = mkButton(pad, UDim2.new(0,54,0,54), UDim2.new(0,63,0,0),   "↑", Color3.fromRGB(45,45,65), Color3.fromRGB(220,220,240), function() tryMove(0,-1) end)
        local left  = mkButton(pad, UDim2.new(0,54,0,54), UDim2.new(0,3,0,63),   "←", Color3.fromRGB(45,45,65), Color3.fromRGB(220,220,240), function() tryMove(-1,0) end)
        local down  = mkButton(pad, UDim2.new(0,54,0,54), UDim2.new(0,63,0,63),  "↓", Color3.fromRGB(45,45,65), Color3.fromRGB(220,220,240), function() tryMove(0,1) end)
        local right = mkButton(pad, UDim2.new(0,54,0,54), UDim2.new(0,123,0,63), "→", Color3.fromRGB(45,45,65), Color3.fromRGB(220,220,240), function() tryMove(1,0) end)
    end
    
    local function renderStatsPanel(parent)
        local p = run.player
        local cls = CLASSES[run.class]
        local panel = mkPanel(parent, UDim2.new(0, 300, 1, 0), UDim2.new(0, 0, 0, 0))
        
        -- Header
        mkLabel(panel, UDim2.new(1, -20, 0, 24), UDim2.new(0, 12, 0, 8),
            string.format("%s %s — Lv %d", cls.icon, cls.name, p.level),
            cls.color, Enum.Font.GothamBold, 15)
        
        mkLabel(panel, UDim2.new(1, -20, 0, 16), UDim2.new(0, 12, 0, 34),
            string.format("Floor %d%s", run.floor, run.dungeon.isBoss and " ☠ BOSS" or ""),
            run.dungeon.isBoss and Color3.fromRGB(255, 150, 180) or Color3.fromRGB(180, 175, 200),
            Enum.Font.GothamBold, 12)
        
        -- HP bar
        local hpBarBg = Instance.new("Frame", panel)
        hpBarBg.Size = UDim2.new(1, -24, 0, 20)
        hpBarBg.Position = UDim2.new(0, 12, 0, 58)
        hpBarBg.BackgroundColor3 = Color3.fromRGB(40, 25, 30)
        hpBarBg.BorderSizePixel = 0
        Instance.new("UICorner", hpBarBg).CornerRadius = UDim.new(0, 3)
        
        local hpFill = Instance.new("Frame", hpBarBg)
        hpFill.Size = UDim2.new(math.clamp(p.hp / p.maxHp, 0, 1), 0, 1, 0)
        hpFill.BackgroundColor3 = Color3.fromRGB(200, 60, 70)
        hpFill.BorderSizePixel = 0
        Instance.new("UICorner", hpFill).CornerRadius = UDim.new(0, 3)
        
        mkLabel(hpBarBg, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0),
            string.format("%d / %d", p.hp, p.maxHp), Color3.fromRGB(255, 255, 255),
            Enum.Font.GothamBold, 12).TextXAlignment = Enum.TextXAlignment.Center
        
        -- XP bar
        local xpBarBg = Instance.new("Frame", panel)
        xpBarBg.Size = UDim2.new(1, -24, 0, 14)
        xpBarBg.Position = UDim2.new(0, 12, 0, 82)
        xpBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
        xpBarBg.BorderSizePixel = 0
        Instance.new("UICorner", xpBarBg).CornerRadius = UDim.new(0, 3)
        
        local xpFill = Instance.new("Frame", xpBarBg)
        xpFill.Size = UDim2.new(math.clamp(p.xp / p.xpNext, 0, 1), 0, 1, 0)
        xpFill.BackgroundColor3 = Color3.fromRGB(110, 160, 240)
        xpFill.BorderSizePixel = 0
        Instance.new("UICorner", xpFill).CornerRadius = UDim.new(0, 3)
        
        mkLabel(xpBarBg, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0),
            string.format("XP %d/%d", p.xp, p.xpNext), Color3.fromRGB(255, 255, 255),
            Enum.Font.Gotham, 10).TextXAlignment = Enum.TextXAlignment.Center
        
        -- Combat stats
        local stats = {
            {"💪 ATK",  p.atk},
            {"🛡 DEF",  p.def},
            {"🍀 LCK",  p.lck},
            {"💰 Gold", p.gold},
        }
        for i, s in ipairs(stats) do
            mkLabel(panel, UDim2.new(0, 130, 0, 18), UDim2.new(0, 12, 0, 106 + (i-1)*18),
                s[1], Color3.fromRGB(200, 195, 220), Enum.Font.Gotham, 12)
            mkLabel(panel, UDim2.new(0, 130, 0, 18), UDim2.new(0, 154, 0, 106 + (i-1)*18),
                tostring(s[2]), Color3.fromRGB(230, 225, 250), Enum.Font.GothamBold, 12)
                .TextXAlignment = Enum.TextXAlignment.Right
        end
        
        -- Equipment
        mkLabel(panel, UDim2.new(1, -20, 0, 18), UDim2.new(0, 12, 0, 188),
            "─ Equipment ─", Color3.fromRGB(150, 145, 170), Enum.Font.GothamBold, 11)
            .TextXAlignment = Enum.TextXAlignment.Center
        
        local slotLabels = {weapon="⚔ Weapon", armor="🛡 Armor", accessory="💍 Accessory"}
        local slotY = 208
        local slotOrder = {"weapon", "armor", "accessory"}
        for i, slot in ipairs(slotOrder) do
            local item = p.equipment[slot]
            mkLabel(panel, UDim2.new(0, 80, 0, 16), UDim2.new(0, 12, 0, slotY + (i-1)*32),
                slotLabels[slot], Color3.fromRGB(160, 155, 180), Enum.Font.Gotham, 11)
            local itmLbl = mkLabel(panel, UDim2.new(1, -100, 0, 16), UDim2.new(0, 92, 0, slotY + (i-1)*32),
                item and item.name or "— empty —",
                item and item.rarity.color or Color3.fromRGB(100, 95, 115),
                Enum.Font.GothamBold, 11)
            itmLbl.TextTruncate = Enum.TextTruncate.AtEnd
            if item then
                local bonuses = {}
                if item.atk then table.insert(bonuses, "ATK+"..item.atk) end
                if item.def then table.insert(bonuses, "DEF+"..item.def) end
                if item.hp  then table.insert(bonuses, "HP+"..item.hp)   end
                if item.lck then table.insert(bonuses, "LCK+"..item.lck) end
                mkLabel(panel, UDim2.new(1, -100, 0, 14), UDim2.new(0, 92, 0, slotY + (i-1)*32 + 16),
                    table.concat(bonuses, " "), Color3.fromRGB(150, 145, 170), Enum.Font.Gotham, 10)
            end
        end
        
        -- Skill & Potion buttons
        local skillY = 320
        local skillBtn = mkButton(panel, UDim2.new(0.5, -18, 0, 40), UDim2.new(0, 12, 0, skillY),
            string.format("[1] %s", cls.skill.name),
            run.skillCd > 0 and Color3.fromRGB(60, 40, 50) or Color3.fromRGB(90, 60, 140),
            run.skillCd > 0 and Color3.fromRGB(140, 130, 150) or Color3.fromRGB(255, 240, 255),
            useSkill)
        if run.skillCd > 0 then
            skillBtn.Text = string.format("[1] %s (CD %d)", cls.skill.name, run.skillCd)
        end
        
        mkButton(panel, UDim2.new(0.5, -18, 0, 40), UDim2.new(0.5, 6, 0, skillY),
            string.format("[Q] Potion ×%d", p.potions),
            p.potions > 0 and Color3.fromRGB(60, 120, 80) or Color3.fromRGB(50, 50, 60),
            Color3.fromRGB(240, 255, 240),
            usePotion)
        
        -- Retire
        mkButton(panel, UDim2.new(1, -24, 0, 26), UDim2.new(0, 12, 0, skillY + 48),
            "🏳 Retire (collect shards)", Color3.fromRGB(50, 40, 60), Color3.fromRGB(200, 180, 220),
            function()
                local confirmBtn
                confirmBtn = mkButton(panel, UDim2.new(1, -24, 0, 26), UDim2.new(0, 12, 0, skillY + 78),
                    "⚠ CONFIRM RETIRE", Color3.fromRGB(100, 40, 50), Color3.fromRGB(255, 220, 220),
                    function()
                        retireRun()
                    end)
            end)
        
        -- Log
        mkLabel(panel, UDim2.new(1, -20, 0, 18), UDim2.new(0, 12, 1, -240),
            "─ Log ─", Color3.fromRGB(150, 145, 170), Enum.Font.GothamBold, 11)
            .TextXAlignment = Enum.TextXAlignment.Center
        
        local logFrame = Instance.new("ScrollingFrame", panel)
        logFrame.Size = UDim2.new(1, -24, 0, 210)
        logFrame.Position = UDim2.new(0, 12, 1, -215)
        logFrame.BackgroundColor3 = Color3.fromRGB(12, 11, 18)
        logFrame.BorderSizePixel = 0
        logFrame.ScrollBarThickness = 4
        logFrame.ScrollBarImageColor3 = Color3.fromRGB(90, 70, 130)
        logFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
        logFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        Instance.new("UICorner", logFrame).CornerRadius = UDim.new(0, 4)
        local logLayout = Instance.new("UIListLayout", logFrame)
        logLayout.Padding = UDim.new(0, 2)
        Instance.new("UIPadding", logFrame).PaddingTop = UDim.new(0, 4)
        Instance.new("UIPadding", logFrame).PaddingLeft = UDim.new(0, 4)
        Instance.new("UIPadding", logFrame).PaddingRight = UDim.new(0, 4)
        
        -- Show last 10 in reverse (newest at bottom is fine too)
        for _, entry in ipairs(run.log) do
            local l = Instance.new("TextLabel", logFrame)
            l.Size = UDim2.new(1, -8, 0, 18)
            l.BackgroundTransparency = 1
            l.Text = entry.text
            l.TextColor3 = entry.color
            l.Font = Enum.Font.Gotham
            l.TextSize = 11
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.TextTruncate = Enum.TextTruncate.AtEnd
        end
        -- Scroll to bottom
        task.defer(function()
            if logFrame then logFrame.CanvasPosition = Vector2.new(0, logLayout.AbsoluteContentSize.Y) end
        end)
    end
    
    local function renderGame()
        renderStatsPanel(content)
        
        local right = Instance.new("Frame", content)
        right.Size = UDim2.new(0, 660, 1, 0)
        right.Position = UDim2.new(0, 304, 0, 0)
        right.BackgroundTransparency = 1
        right.BorderSizePixel = 0
        
        -- Floor banner
        mkLabel(right, UDim2.new(1, -20, 0, 32), UDim2.new(0, 10, 0, 4),
            string.format("%s  ·  Floor %d  ·  Enemies: %d", 
                run.dungeon.isBoss and "☠ BOSS FLOOR ☠" or "Dungeon",
                run.floor, #run.dungeon.enemies),
            run.dungeon.isBoss and Color3.fromRGB(255, 150, 180) or Color3.fromRGB(200, 195, 220),
            Enum.Font.GothamBold, 14)
            .TextXAlignment = Enum.TextXAlignment.Center
        
        renderDungeon(right)
        renderArrows(right)
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 19. RENDER: REBIRTH
    -- ════════════════════════════════════════════════════════════════
    
    local function renderRebirth()
        local wrap = mkPanel(content, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0))
        
        -- Header
        mkLabel(wrap, UDim2.new(1, -40, 0, 40), UDim2.new(0, 20, 0, 14),
            "✨ Rebirth Altar", Color3.fromRGB(220, 180, 255), Enum.Font.GothamBold, 22)
            .TextXAlignment = Enum.TextXAlignment.Center
        
        mkLabel(wrap, UDim2.new(1, -40, 0, 24), UDim2.new(0, 20, 0, 60),
            string.format("💎 %d Soul Shards available  ·  %d total earned  ·  Best floor: %d  ·  Runs: %d",
                meta.soulShards, meta.totalShards, meta.bestFloor, meta.runsCompleted),
            Color3.fromRGB(200, 160, 255), Enum.Font.Gotham, 13)
            .TextXAlignment = Enum.TextXAlignment.Center
        
        mkLabel(wrap, UDim2.new(1, -40, 0, 20), UDim2.new(0, 20, 0, 88),
            "Permanent upgrades. Spend Soul Shards earned from each run.",
            Color3.fromRGB(150, 140, 170), Enum.Font.Gotham, 11)
            .TextXAlignment = Enum.TextXAlignment.Center
        
        -- Upgrade grid (2 columns, 4 rows)
        local startY = 120
        local colW = (964 - 60) / 2
        local rowH = 120
        local gap = 12
        
        for i, upg in ipairs(META_UPGRADES) do
            local col = (i - 1) % 2
            local row = math.floor((i - 1) / 2)
            local x = 20 + col * (colW + gap)
            local y = startY + row * (rowH + gap)
            
            local card = mkPanel(wrap, UDim2.new(0, colW, 0, rowH), UDim2.new(0, x, 0, y),
                Color3.fromRGB(28, 25, 38))
            local lvl = upgLevel(upg.id)
            local maxed = lvl >= upg.maxLevel
            local cost = upgCost(upg)
            local canBuy = not maxed and meta.soulShards >= cost
            
            local stroke = Instance.new("UIStroke", card)
            stroke.Color = maxed and Color3.fromRGB(120, 200, 120) or Color3.fromRGB(70, 55, 100)
            stroke.Thickness = 1
            
            -- Icon + name
            mkLabel(card, UDim2.new(0, 36, 0, 36), UDim2.new(0, 12, 0, 10),
                upg.icon, Color3.fromRGB(255, 255, 255), Enum.Font.GothamBold, 26)
            
            mkLabel(card, UDim2.new(1, -60, 0, 22), UDim2.new(0, 54, 0, 8),
                upg.name, Color3.fromRGB(230, 220, 250), Enum.Font.GothamBold, 14)
            
            mkLabel(card, UDim2.new(1, -60, 0, 16), UDim2.new(0, 54, 0, 30),
                string.format("Level %d / %d", lvl, upg.maxLevel),
                Color3.fromRGB(180, 175, 200), Enum.Font.Gotham, 11)
            
            -- Progress bar
            local pb = Instance.new("Frame", card)
            pb.Size = UDim2.new(1, -28, 0, 6)
            pb.Position = UDim2.new(0, 14, 0, 54)
            pb.BackgroundColor3 = Color3.fromRGB(40, 35, 55)
            pb.BorderSizePixel = 0
            Instance.new("UICorner", pb).CornerRadius = UDim.new(0, 3)
            local pbFill = Instance.new("Frame", pb)
            pbFill.Size = UDim2.new(lvl / upg.maxLevel, 0, 1, 0)
            pbFill.BackgroundColor3 = maxed and Color3.fromRGB(120, 220, 130) or Color3.fromRGB(140, 100, 220)
            pbFill.BorderSizePixel = 0
            Instance.new("UICorner", pbFill).CornerRadius = UDim.new(0, 3)
            
            -- Description
            mkLabel(card, UDim2.new(1, -28, 0, 20), UDim2.new(0, 14, 0, 66),
                upg.desc, Color3.fromRGB(190, 185, 210), Enum.Font.Gotham, 11)
            
            -- Buy button
            local btnText, btnBg, btnTxt
            if maxed then
                btnText = "✓ MAXED"
                btnBg = Color3.fromRGB(35, 70, 45)
                btnTxt = Color3.fromRGB(180, 240, 190)
            elseif canBuy then
                btnText = string.format("UPGRADE  💎 %d", cost)
                btnBg = Color3.fromRGB(90, 60, 140)
                btnTxt = Color3.fromRGB(255, 240, 255)
            else
                btnText = string.format("💎 %d (need more)", cost)
                btnBg = Color3.fromRGB(45, 40, 55)
                btnTxt = Color3.fromRGB(140, 130, 150)
            end
            
            local buyBtn = mkButton(card, UDim2.new(1, -28, 0, 32), UDim2.new(0, 14, 1, -42),
                btnText, btnBg, btnTxt,
                function()
                    if buyUpgrade(upg) then
                        refreshUI()
                    end
                end)
            buyBtn.TextSize = 12
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 20. RENDER: HELP
    -- ════════════════════════════════════════════════════════════════
    
    local function renderHelp()
        local wrap = mkPanel(content, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0))
        
        local scroll = Instance.new("ScrollingFrame", wrap)
        scroll.Size = UDim2.new(1, -40, 1, -40)
        scroll.Position = UDim2.new(0, 20, 0, 20)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 6
        scroll.ScrollBarImageColor3 = Color3.fromRGB(120, 90, 170)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        
        local lines = {
            {"🏰 ROGUELIKE DUNGEON — How to Play", Color3.fromRGB(220, 180, 255), 22, true},
            {"", Color3.new(1,1,1), 8, false},
            {"🎮 CONTROLS", Color3.fromRGB(255, 220, 150), 16, true},
            {"• W / A / S / D  or  Arrow Keys — move", Color3.fromRGB(200, 200, 220), 13, false},
            {"• [1] — use class skill  (or click the skill button)", Color3.fromRGB(200, 200, 220), 13, false},
            {"• [Q] — drink potion  (or click the potion button)", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Walk into an enemy to attack it", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Walk into a chest 📦 to open it (auto-equips if better)", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Walk into stairs ⬇ to descend to the next floor", Color3.fromRGB(200, 200, 220), 13, false},
            {"", Color3.new(1,1,1), 8, false},
            {"⚔ COMBAT", Color3.fromRGB(255, 220, 150), 16, true},
            {"• Damage = ATK × variance − DEF×0.7 (min 1)", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Crit chance scales with LCK stat", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Enemies move AFTER your turn (turn-based)", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Every 5th floor has a BOSS — stairs locked until killed", Color3.fromRGB(200, 200, 220), 13, false},
            {"", Color3.new(1,1,1), 8, false},
            {"💎 LOOT & EQUIPMENT", Color3.fromRGB(255, 220, 150), 16, true},
            {"• 3 slots: Weapon, Armor, Accessory", Color3.fromRGB(200, 200, 220), 13, false},
            {"• 6 rarities: Common → Uncommon → Rare → Epic → Legendary → Mythic", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Auto-equips if score is higher; otherwise sold for gold", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Higher floors = better loot rarity", Color3.fromRGB(200, 200, 220), 13, false},
            {"", Color3.new(1,1,1), 8, false},
            {"✨ REBIRTH / META", Color3.fromRGB(255, 220, 150), 16, true},
            {"• On death OR voluntary retire, you earn 💎 Soul Shards", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Shards = floor × 3 + level × 2 + kills  (retire = less)", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Spend shards in the Rebirth tab on PERMANENT upgrades", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Upgrades apply to ALL future runs", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Each run starts fresh (permadeath)", Color3.fromRGB(200, 200, 220), 13, false},
            {"", Color3.new(1,1,1), 8, false},
            {"🏆 TIPS", Color3.fromRGB(255, 220, 150), 16, true},
            {"• Warrior = safe, Mage = risky AoE, Rogue = high crit", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Heal 15% of max HP automatically between floors", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Full heal on every level up", Color3.fromRGB(200, 200, 220), 13, false},
            {"• Rebirth upgrades compound — the more you die, the stronger you get", Color3.fromRGB(200, 200, 220), 13, false},
        }
        
        local y = 0
        for _, line in ipairs(lines) do
            local lbl = Instance.new("TextLabel", scroll)
            lbl.Size = UDim2.new(1, -20, 0, line[3])
            lbl.Position = UDim2.new(0, 10, 0, y)
            lbl.BackgroundTransparency = 1
            lbl.Text = line[1]
            lbl.TextColor3 = line[2]
            lbl.Font = line[4] and Enum.Font.GothamBold or Enum.Font.Gotham
            lbl.TextSize = line[3] + (line[4] and 2 or 0)
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextYAlignment = Enum.TextYAlignment.Top
            y = y + line[3] + 2
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 21. REFRESH UI
    -- ════════════════════════════════════════════════════════════════
    
    refreshUI = function()
        clearContent()
        -- Always update shard label
        shardLbl.Text = string.format("💎 %d", meta.soulShards)
        
        if currentTab == "play" then
            if run and not run.isDead then
                renderGame()
            else
                renderMenu()
            end
        elseif currentTab == "rebirth" then
            renderRebirth()
        elseif currentTab == "help" then
            renderHelp()
        end
    end
    
    -- ════════════════════════════════════════════════════════════════
    -- 22. INPUT
    -- ════════════════════════════════════════════════════════════════
    
    local inputConn = UIS.InputBegan:Connect(function(input, gp)
        if gp or not gui.Enabled then return end
        if not run or run.isDead then return end
        if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.Up then
            tryMove(0, -1)
        elseif input.KeyCode == Enum.KeyCode.S or input.KeyCode == Enum.KeyCode.Down then
            tryMove(0, 1)
        elseif input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
            tryMove(-1, 0)
        elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
            tryMove(1, 0)
        elseif input.KeyCode == Enum.KeyCode.One then
            useSkill()
        elseif input.KeyCode == Enum.KeyCode.Q then
            usePotion()
        end
    end)
    
    -- ════════════════════════════════════════════════════════════════
    -- 23. API PANEL (plugin menu)
    -- ════════════════════════════════════════════════════════════════
    
    local tab = api.CreateTab("Roguelike")
    local panel = api.CreatePanel(tab, "ROGUELIKE DUNGEON", 250, 240)
    
    api.CreateButton(panel, "Open Game", function()
        gui.Enabled = not gui.Enabled
        if gui.Enabled then
            refreshUI()
        end
    end)
    
    api.CreateButton(panel, "Save Meta", function()
        saveMeta()
        api.Log("Roguelike: Meta saved")
    end)
    
    api.CreateButton(panel, "Reset Save (HARD)", function()
        if hasFileAPI and isfile and isfile(SAVE_FILE) then
            pcall(function() delfile(SAVE_FILE) end)
        end
        meta = newMeta()
        run = nil
        lastDeath = nil
        refreshUI()
        api.Log("Roguelike: Save reset")
    end)
    
    -- ════════════════════════════════════════════════════════════════
    -- 24. CLEANUP
    -- ════════════════════════════════════════════════════════════════
    
    api.RegisterCleanup(function()
        pcall(function() inputConn:Disconnect() end)
        saveMeta()
        pcall(function() gui:Destroy() end)
    end)
end