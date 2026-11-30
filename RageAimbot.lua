return function(api)
	-- ============================================================
	-- SERVICES
	-- ============================================================
	local Workspace           = game:GetService("Workspace")
	local Players             = game:GetService("Players")
	local RunService          = game:GetService("RunService")
	local UserInputService    = game:GetService("UserInputService")
	local VirtualInputManager = game:GetService("VirtualInputManager")
	local LocalPlayer         = Players.LocalPlayer

	-- ============================================================
	-- CONFIG
	-- ============================================================
	local cfg = {
		Enabled        = false,
		HoldBind       = false,
		AutoFire       = false,          -- Перенесено в MAIN для видимости
		FireCooldown   = 0.05,
		Debug          = false,

		-- TARGET
		HitPart        = "Head",
		FOV_Range      = 180,
		FOV_Dynamic    = false,
		MaxDistance    = 5000,
		WallCheck      = false,
		TeamCheck      = true,
		AliveOnly      = true,

		-- AIM (только mousemoverel, без фиксации камеры)
		AimSensitivity = 1.0,
		Smoothness     = 0,
		SnapOnFire     = true,
		Prediction     = 0,

		-- ANTI-AIM
		AntiAim        = false,
		YawSpin        = true,
		YawSpeed       = 360,
		PitchJitter    = false,
		PitchRange     = 15,
		RollJitter     = false,
		RollRange      = 10,

		-- BHOP
		Bhop           = false,
		BhopAutoStrafe = true,
		BhopSpeed      = 1.0,
		BhopJumpPower  = 50,
		BhopAntiGuard  = true,
		BhopBind       = Enum.KeyCode.C,

		-- VISUALS
		ShowFOV        = true,
		FOV_Fill       = false,
		FOV_Thickness  = 2,
		FOV_Color      = Color3.fromRGB(255, 255, 255),
		DrawTargetLine = true,
		Line_Color     = Color3.fromRGB(255, 50, 50),
		DrawBox        = true,
		Box_Color      = Color3.fromRGB(255, 255, 255),
		DrawName       = true,
		Name_Color     = Color3.fromRGB(255, 255, 255),
		DrawHealthBar  = true,
		Health_Color   = Color3.fromRGB(0, 255, 100),
		DrawSkeleton   = true,
		Skeleton_Color = Color3.fromRGB(0, 255, 255),
		DrawHeadDot    = true,
		HeadDot_Color  = Color3.fromRGB(255, 0, 0),

		-- THIRD PERSON
		ThirdPerson    = false,
		TP_Distance    = 8,
	}

	-- ============================================================
	-- UI
	-- ============================================================
	local tab = api.CreateTab("RAGE")

	local pMain   = api.CreatePanel(tab, "MAIN", 250, 420)
	local pAim    = api.CreatePanel(tab, "AIM", 250, 200)
	local pFire   = api.CreatePanel(tab, "FIRE BUTTONS", 250, 280)
	local pAnti   = api.CreatePanel(tab, "ANTI-AIM", 250, 420)
	local pBhop   = api.CreatePanel(tab, "BUNNYHOP", 250, 320)
	local pTarget = api.CreatePanel(tab, "TARGET", 250, 400)
	local pVis    = api.CreatePanel(tab, "VISUALS", 250, 620)
	local pTP     = api.CreatePanel(tab, "THIRD PERSON", 250, 160)

	-- MAIN (всё главное здесь)
	api.CreateCheckbox(pMain, "Enable Rage Aimbot", cfg.Enabled, function(v) cfg.Enabled = v end)
	api.CreateCheckbox(pMain, "Auto Fire", cfg.AutoFire, function(v) cfg.AutoFire = v end)
	api.CreateCheckbox(pMain, "Hold (else toggle)", cfg.HoldBind, function(v) cfg.HoldBind = v end)
	api.CreateSlider(pMain, "Prediction", 0, 100, 0, function(v) cfg.Prediction = v / 100 end)

	-- AIM
	api.CreateSlider(pAim, "Aim Sensitivity %", 10, 300, 100, function(v) cfg.AimSensitivity = v / 100 end)
	api.CreateSlider(pAim, "Smoothness", 0, 100, 0, function(v) cfg.Smoothness = v / 100 end)
	api.CreateCheckbox(pAim, "Snap On Fire", cfg.SnapOnFire, function(v) cfg.SnapOnFire = v end)

	-- TARGET
	local hitParts = { "Head", "Torso", "Neck", "Nearest" }
	local hitIndex = 1
	cfg.HitPart = hitParts[hitIndex]
	local btnHit = api.CreateButton(pTarget, "Hit Part: " .. cfg.HitPart, function()
		hitIndex = hitIndex % #hitParts + 1
		cfg.HitPart = hitParts[hitIndex]
		btnHit.Text = "Hit Part: " .. cfg.HitPart
	end)
	api.CreateSlider(pTarget, "FOV Radius", 50, 800, 180, function(v) cfg.FOV_Range = v end)
	api.CreateCheckbox(pTarget, "Dynamic FOV", cfg.FOV_Dynamic, function(v) cfg.FOV_Dynamic = v end)
	api.CreateCheckbox(pTarget, "Wall Check", cfg.WallCheck, function(v) cfg.WallCheck = v end)
	api.CreateCheckbox(pTarget, "Team Check", cfg.TeamCheck, function(v) cfg.TeamCheck = v end)
	api.CreateCheckbox(pTarget, "Alive Only", cfg.AliveOnly, function(v) cfg.AliveOnly = v end)
	api.CreateSlider(pTarget, "Max Distance", 100, 10000, 5000, function(v) cfg.MaxDistance = v end)

	-- FIRE BUTTONS
	api.CreateCheckbox(pFire, "Debug", cfg.Debug, function(v) cfg.Debug = v end)

	-- ANTI-AIM
	api.CreateCheckbox(pAnti, "Enable Anti-Aim", cfg.AntiAim, function(v) cfg.AntiAim = v end)
	api.CreateCheckbox(pAnti, "Yaw Spin", cfg.YawSpin, function(v) cfg.YawSpin = v end)
	api.CreateSlider(pAnti, "Yaw Speed", 90, 1440, 360, function(v) cfg.YawSpeed = v end)
	api.CreateCheckbox(pAnti, "Pitch Jitter", cfg.PitchJitter, function(v) cfg.PitchJitter = v end)
	api.CreateSlider(pAnti, "Pitch Range", 0, 90, 15, function(v) cfg.PitchRange = v end)
	api.CreateCheckbox(pAnti, "Roll Jitter", cfg.RollJitter, function(v) cfg.RollJitter = v end)
	api.CreateSlider(pAnti, "Roll Range", 0, 90, 10, function(v) cfg.RollRange = v end)

	-- BHOP
	api.CreateCheckbox(pBhop, "Enable Bunnyhop", cfg.Bhop, function(v) cfg.Bhop = v end)
	api.CreateCheckbox(pBhop, "Auto Strafe", cfg.BhopAutoStrafe, function(v) cfg.BhopAutoStrafe = v end)
	api.CreateSlider(pBhop, "Bhop Speed Mult", 50, 200, 100, function(v) cfg.BhopSpeed = v / 100 end)
	api.CreateSlider(pBhop, "Jump Power", 30, 100, 50, function(v) cfg.BhopJumpPower = v end)
	api.CreateCheckbox(pBhop, "Anti-Guard (bypass flags)", cfg.BhopAntiGuard, function(v) cfg.BhopAntiGuard = v end)

	-- VISUALS
	api.CreateCheckbox(pVis, "Show FOV", cfg.ShowFOV, function(v) cfg.ShowFOV = v end)
	api.CreateCheckbox(pVis, "FOV Fill", cfg.FOV_Fill, function(v) cfg.FOV_Fill = v end)
	api.CreateSlider(pVis, "FOV Thickness", 1, 6, 2, function(v) cfg.FOV_Thickness = v end)
	api.CreateColorPreset(pVis, "FOV Color", { cfg.FOV_Color, Color3.fromRGB(255,0,0), Color3.fromRGB(0,255,0), api.Theme.Accent }, function(c) cfg.FOV_Color = c end)
	api.CreateCheckbox(pVis, "Target Line", cfg.DrawTargetLine, function(v) cfg.DrawTargetLine = v end)
	api.CreateColorPreset(pVis, "Line Color", { cfg.Line_Color, Color3.fromRGB(255,0,0), Color3.fromRGB(255,255,0) }, function(c) cfg.Line_Color = c end)
	api.CreateCheckbox(pVis, "Draw Box", cfg.DrawBox, function(v) cfg.DrawBox = v end)
	api.CreateColorPreset(pVis, "Box Color", { cfg.Box_Color, Color3.fromRGB(255,0,255), Color3.fromRGB(0,255,255) }, function(c) cfg.Box_Color = c end)
	api.CreateCheckbox(pVis, "Draw Name", cfg.DrawName, function(v) cfg.DrawName = v end)
	api.CreateColorPreset(pVis, "Name Color", { cfg.Name_Color, Color3.fromRGB(255,255,255), Color3.fromRGB(255,200,0) }, function(c) cfg.Name_Color = c end)
	api.CreateCheckbox(pVis, "Health Bar", cfg.DrawHealthBar, function(v) cfg.DrawHealthBar = v end)
	api.CreateColorPreset(pVis, "Health Color", { cfg.Health_Color, Color3.fromRGB(0,255,0), Color3.fromRGB(255,0,0) }, function(c) cfg.Health_Color = c end)
	api.CreateCheckbox(pVis, "Skeleton", cfg.DrawSkeleton, function(v) cfg.DrawSkeleton = v end)
	api.CreateColorPreset(pVis, "Skeleton Color", { cfg.Skeleton_Color, Color3.fromRGB(255,255,255) }, function(c) cfg.Skeleton_Color = c end)
	api.CreateCheckbox(pVis, "Head Dot", cfg.DrawHeadDot, function(v) cfg.DrawHeadDot = v end)
	api.CreateColorPreset(pVis, "Head Dot Color", { cfg.HeadDot_Color, Color3.fromRGB(255,0,0), Color3.fromRGB(0,255,0) }, function(c) cfg.HeadDot_Color = c end)

	-- THIRD PERSON
	api.CreateCheckbox(pTP, "Third Person", cfg.ThirdPerson, function(v) cfg.ThirdPerson = v end)
	api.CreateSlider(pTP, "Distance", 3, 25, 8, function(v) cfg.TP_Distance = v end)

	-- ============================================================
	-- CONNECTIONS
	-- ============================================================
	local connections = {}
	local function track(c) table.insert(connections, c); return c end

	-- ============================================================
	-- FIRE METHODS (5 штук)
	-- ============================================================
	local mouse = LocalPlayer:GetMouse()
	local lastFire = 0

	local function logFire(msg)
		if cfg.Debug then api.Log("[Fire] " .. msg) end
	end

	local function currentMouseXY()
		local mloc = UserInputService:GetMouseLocation()
		return math.floor(mloc.X), math.floor(mloc.Y)
	end

	local function fireOnce()
		local char = LocalPlayer.Character
		if not char then logFire("no character"); return end
		local tool = char:FindFirstChildOfClass("Tool")
		if not tool then logFire("no tool"); return end
		if tool.Parent ~= char then logFire("tool not equipped"); return end
		if tool.Enabled == false then logFire("tool disabled"); return end

		logFire("firing: " .. tool.Name)

		-- 1. VIM (самый надежный)
		pcall(function()
			local mx, my = currentMouseXY()
			VirtualInputManager:SendMouseButtonEvent(mx, my, 0, true, game, 0)
			VirtualInputManager:SendMouseButtonEvent(mx, my, 0, false, game, 0)
		end)

		-- 2. Executor API (mouse1click)
		if type(mouse1click) == "function" then pcall(mouse1click) end

		-- 3. Executor API (press/release)
		if type(mouse1press) == "function" and type(mouse1release) == "function" then
			pcall(function() mouse1press(); task.wait(0.01); mouse1release() end)
		end

		-- 4. Tool.Activated signal
		if type(firesignal) == "function" and tool.Activated then
			pcall(firesignal, tool.Activated)
		end

		-- 5. Прямой вызов RemoteEvent в оружии
		for _, v in ipairs(tool:GetDescendants()) do
			if v:IsA("RemoteEvent") then
				local n = v.Name:lower()
				if n:find("fire") or n:find("shoot") or n:find("attack") or n:find("click") then
					pcall(function() v:FireServer() end)
				end
			end
		end
	end

	local function tryAutoFire()
		if not cfg.AutoFire then return end
		local now = tick()
		if now - lastFire < cfg.FireCooldown then return end
		lastFire = now
		fireOnce()
	end

	-- Burst queue
	local burstQueue = 0
	local lastBurstFire = 0
	local BURST_DELAY = 0.1
	local function queueBurst(n) burstQueue = burstQueue + n end

	api.CreateButton(pFire, "Fire Single", function() queueBurst(1) end)
	api.CreateButton(pFire, "Fire Burst x3", function() queueBurst(3) end)
	api.CreateButton(pFire, "Fire Burst x10", function() queueBurst(10) end)
	api.CreateButton(pFire, "Cancel Burst", function() burstQueue = 0 end)

	-- ============================================================
	-- KEYBINDS
	-- ============================================================
	track(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		local k = input.KeyCode
		if k == Enum.KeyCode.X then
			if cfg.HoldBind then cfg.Enabled = true else cfg.Enabled = not cfg.Enabled end
		elseif k == Enum.KeyCode.Z then
			cfg.AntiAim = not cfg.AntiAim
		elseif k == Enum.KeyCode.V then
			cfg.ThirdPerson = not cfg.ThirdPerson
		elseif k == cfg.BhopBind then
			cfg.Bhop = not cfg.Bhop
		elseif k == Enum.KeyCode.F then
			queueBurst(1)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.X and cfg.HoldBind then cfg.Enabled = false end
	end))

	local mouseDown = false
	track(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then mouseDown = true end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then mouseDown = false end
	end))

	-- ============================================================
	-- DRAWING & ESP
	-- ============================================================
	local D = api.Drawing
	local fovCircle  = D.new("Circle")
	local fovFill    = D.new("Circle")
	local targetLine = D.new("Line")

	fovCircle.Filled     = false
	fovFill.Filled       = true
	fovFill.Transparency = 0.85
	targetLine.Thickness = 1
	for _, o in ipairs({ fovCircle, fovFill, targetLine }) do o.Visible = false end

	local SKEL_PAIRS = {
		{"Head","UpperTorso"}, {"UpperTorso","LowerTorso"},
		{"UpperTorso","LeftUpperArm"}, {"LeftUpperArm","LeftLowerArm"},
		{"UpperTorso","RightUpperArm"}, {"RightUpperArm","RightLowerArm"},
		{"LowerTorso","LeftUpperLeg"}, {"LeftUpperLeg","LeftLowerLeg"},
		{"LowerTorso","RightUpperLeg"}, {"RightUpperLeg","RightLowerLeg"},
		{"Head","Torso"}, {"Torso","Left Arm"}, {"Torso","Right Arm"},
		{"Torso","Left Leg"}, {"Torso","Right Leg"},
	}
	local espPool = {}

	local function ensureESP(player)
		if espPool[player] then return espPool[player] end
		local e = { lines = {}, skel = {} }
		for i = 1, 4 do e.lines[i] = D.new("Line"); e.lines[i].Thickness = 1; e.lines[i].Visible = false end
		for i = 1, #SKEL_PAIRS do e.skel[i] = D.new("Line"); e.skel[i].Thickness = 1; e.skel[i].Visible = false end
		e.name  = D.new("Text");   e.name.Visible = false; e.name.Size = 13; e.name.Center = true; e.name.Outline = true
		e.hpBar = D.new("Line");   e.hpBar.Thickness = 3;  e.hpBar.Visible = false
		e.head  = D.new("Circle"); e.head.Filled = true;   e.head.Visible = false; e.head.Radius = 4
		espPool[player] = e
		return e
	end

	local function hideESP(e)
		for i = 1, 4 do e.lines[i].Visible = false end
		for i = 1, #SKEL_PAIRS do e.skel[i].Visible = false end
		e.name.Visible, e.hpBar.Visible, e.head.Visible = false, false, false
	end

	local function destroyESP(e)
		for i = 1, 4 do e.lines[i]:Remove() end
		for i = 1, #SKEL_PAIRS do e.skel[i]:Remove() end
		e.name:Remove(); e.hpBar:Remove(); e.head:Remove()
	end

	for _, pl in ipairs(Players:GetPlayers()) do ensureESP(pl) end
	track(Players.PlayerAdded:Connect(ensureESP))
	track(Players.PlayerRemoving:Connect(function(pl)
		local e = espPool[pl]; if e then destroyESP(e); espPool[pl] = nil end
	end))

	local function drawESP()
		local cam = Workspace.CurrentCamera
		if not cam then return end
		for _, pl in ipairs(Players:GetPlayers()) do
			local e = espPool[pl]
			local char = pl.Character
			if not e or pl == LocalPlayer or not char then
				if e then hideESP(e) end
				continue
			end
			local hum  = char:FindFirstChildOfClass("Humanoid")
			local head = char:FindFirstChild("Head")
			local root = char:FindFirstChild("HumanoidRootPart")
			if not (hum and head and root and hum.Health > 0) then hideESP(e) continue end

			local headV = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
			local rootV = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2, 0))
			if headV.Z <= 0 or rootV.Z <= 0 then hideESP(e) continue end

			local top    = Vector2.new(headV.X, headV.Y)
			local bottom = Vector2.new(rootV.X, rootV.Y)
			local h      = (bottom - top).Magnitude
			local w      = h * 0.45

			if cfg.DrawBox then
				local tl = Vector2.new(top.X - w/2, top.Y)
				local tr = Vector2.new(top.X + w/2, top.Y)
				local bl = Vector2.new(top.X - w/2, bottom.Y)
				local br = Vector2.new(top.X + w/2, bottom.Y)
				local segs = { {tl,tr}, {tr,br}, {br,bl}, {bl,tl} }
				for i = 1, 4 do
					local L = e.lines[i]
					L.From, L.To = segs[i][1], segs[i][2]
					L.Color, L.Visible = cfg.Box_Color, true
				end
			else for i = 1, 4 do e.lines[i].Visible = false end end

			if cfg.DrawName then
				e.name.Text     = pl.Name
				e.name.Position = Vector2.new(top.X, top.Y - 18)
				e.name.Color    = cfg.Name_Color
				e.name.Visible  = true
			else e.name.Visible = false end

			if cfg.DrawHealthBar then
				local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				e.hpBar.From = Vector2.new(top.X - w/2 - 4, bottom.Y)
				e.hpBar.To   = Vector2.new(top.X - w/2 - 4, bottom.Y - h * frac)
				e.hpBar.Color, e.hpBar.Visible = cfg.Health_Color, true
			else e.hpBar.Visible = false end

			if cfg.DrawHeadDot then
				e.head.Position = Vector2.new(headV.X, headV.Y)
				e.head.Color, e.head.Visible = cfg.HeadDot_Color, true
			else e.head.Visible = false end

			if cfg.DrawSkeleton then
				for i, pair in ipairs(SKEL_PAIRS) do
					local a = char:FindFirstChild(pair[1])
					local b = char:FindFirstChild(pair[2])
					local L = e.skel[i]
					if a and b then
						local av = cam:WorldToViewportPoint(a.Position)
						local bv = cam:WorldToViewportPoint(b.Position)
						if av.Z > 0 and bv.Z > 0 then
							L.From = Vector2.new(av.X, av.Y)
							L.To   = Vector2.new(bv.X, bv.Y)
							L.Color, L.Visible = cfg.Skeleton_Color, true
						else L.Visible = false end
					else L.Visible = false end
				end
			else for i = 1, #SKEL_PAIRS do e.skel[i].Visible = false end end
		end
	end

	-- ============================================================
	-- TARGETING
	-- ============================================================
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local function isTeamMate(pl)
		if not cfg.TeamCheck then return false end
		if pl.Team == nil or LocalPlayer.Team == nil then return false end
		return pl.Team == LocalPlayer.Team
	end

	local function screenDistToCenter(worldPos)
		local cam = Workspace.CurrentCamera
		if not cam then return math.huge end
		local vp = cam:WorldToViewportPoint(worldPos)
		if vp.Z <= 0 then return math.huge end
		local vs = cam.ViewportSize
		return (Vector2.new(vp.X, vp.Y) - Vector2.new(vs.X/2, vs.Y/2)).Magnitude
	end

	local function resolveHitPart(char)
		if cfg.HitPart == "Nearest" then
			local parts = { "Head", "Torso", "UpperTorso", "HumanoidRootPart" }
			local best, bestD = nil, math.huge
			local cam = Workspace.CurrentCamera
			if not cam then return char:FindFirstChild("Head") end
			local vs = cam.ViewportSize
			local center = Vector2.new(vs.X/2, vs.Y/2)
			for _, n in ipairs(parts) do
				local p = char:FindFirstChild(n)
				if p then
					local vp = cam:WorldToViewportPoint(p.Position)
					if vp.Z > 0 then
						local d = (Vector2.new(vp.X, vp.Y) - center).Magnitude
						if d < bestD then bestD, best = d, p end
					end
				end
			end
			return best or char:FindFirstChild("Head")
		elseif cfg.HitPart == "Torso" then
			return char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
		elseif cfg.HitPart == "Neck" then
			return char:FindFirstChild("Neck") or char:FindFirstChild("Head")
		else
			return char:FindFirstChild("Head")
		end
	end

	local function isLineClear(fromPos, toPos, targetModel)
		if not cfg.WallCheck then return true end
		rayParams.FilterDescendantsInstances = { LocalPlayer.Character }
		local result = Workspace:Raycast(fromPos, toPos - fromPos, rayParams)
		if not result then return true end
		return targetModel and result.Instance:IsDescendantOf(targetModel) or false
	end

	local function predict(pos, part, dist)
		if cfg.Prediction <= 0 then return pos end
		local vel = part.AssemblyLinearVelocity or Vector3.zero
		local t = (dist / 800) * cfg.Prediction
		return pos + vel * t
	end

	local function getClosest()
		local cam = Workspace.CurrentCamera
		if not cam then return nil end
		local closest, minD = nil, math.huge
		local camPos = cam.CFrame.Position
		local fovEff = cfg.FOV_Range * (cfg.FOV_Dynamic and (mouseDown and 1.25 or 1.0) or 1.0)
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= LocalPlayer and not isTeamMate(pl) then
				local char = pl.Character
				if char then
					local hum  = char:FindFirstChildOfClass("Humanoid")
					local root = char:FindFirstChild("HumanoidRootPart")
					if hum and (not cfg.AliveOnly or hum.Health > 0) and root then
						local part = resolveHitPart(char)
						if part then
							local dist = (camPos - part.Position).Magnitude
							if dist <= cfg.MaxDistance then
								local sd = screenDistToCenter(part.Position)
								if sd <= fovEff and sd < minD then
									minD = sd
									closest = { Model = char, Part = part, Player = pl, Distance = dist }
								end
							end
						end
					end
				end
			end
		end
		return closest
	end

	-- ============================================================
	-- AIM (БЕЗ ФИКСАЦИИ КАМЕРЫ)
	-- ============================================================
	local function aimAt(targetPos, snap)
		if type(mousemoverel) ~= "function" then return end
		local cam = Workspace.CurrentCamera
		if not cam then return end

		local vp = cam:WorldToViewportPoint(targetPos)
		if vp.Z <= 0 then return end
		local vs = cam.ViewportSize

		local dx = vp.X - vs.X/2
		local dy = vp.Y - vs.Y/2

		if math.abs(dx) < 0.5 and math.abs(dy) < 0.5 then return end

		local factor = snap and 1.0 or (1 - cfg.Smoothness)
		pcall(function() mousemoverel(dx * factor * cfg.AimSensitivity, dy * factor * cfg.AimSensitivity) end)
	end

	-- ============================================================
	-- ANTI-AIM & BHOP
	-- ============================================================
	local yawAcc, pitchAcc, rollAcc = 0, 0, 0
	local function applyAntiAim(dt)
		if not cfg.AntiAim then return end
		local char = LocalPlayer.Character
		local hrp  = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local base = hrp.CFrame
		if cfg.YawSpin then
			yawAcc = yawAcc + math.rad(cfg.YawSpeed) * dt
			base = base * CFrame.Angles(0, yawAcc, 0)
		end
		if cfg.PitchJitter then
			pitchAcc = pitchAcc + dt * 12
			base = base * CFrame.Angles(math.sin(pitchAcc) * math.rad(cfg.PitchRange), 0, 0)
		end
		if cfg.RollJitter then
			rollAcc = rollAcc + dt * 9
			base = base * CFrame.Angles(0, 0, math.sin(rollAcc) * math.rad(cfg.RollRange))
		end
		hrp.CFrame = base
	end

	local function applyBhop()
		if not cfg.Bhop then return end
		local char = LocalPlayer.Character
		local hum  = char and char:FindFirstChildOfClass("Humanoid")
		local hrp  = char and char:FindFirstChild("HumanoidRootPart")
		if not (hum and hrp) then return end
		if cfg.BhopAntiGuard then
			pcall(function() hum.Jump = false end)
			if hum.WalkSpeed < 16 then hum.WalkSpeed = 16 end
		end
		if hum.FloorMaterial ~= Enum.Material.Air then
			hum.JumpPower = cfg.BhopJumpPower
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		elseif cfg.BhopAutoStrafe then
			local move = hum.MoveDirection
			if move.Magnitude > 0.05 then
				local v = hrp.AssemblyLinearVelocity
				local add = move * (cfg.BhopSpeed * 8)
				hrp.AssemblyLinearVelocity = Vector3.new(v.X + add.X, v.Y, v.Z + add.Z)
			end
		end
	end

	-- ============================================================
	-- THIRD PERSON (через Zoom)
	-- ============================================================
	local savedTP = nil
	local function applyThirdPerson()
		if cfg.ThirdPerson then
			if not savedTP then
				savedTP = {
					min = LocalPlayer.CameraMinZoomDistance,
					max = LocalPlayer.CameraMaxZoomDistance,
					mode = LocalPlayer.CameraMode,
				}
			end
			LocalPlayer.CameraMinZoomDistance = math.max(0.5, cfg.TP_Distance - 2)
			LocalPlayer.CameraMaxZoomDistance = cfg.TP_Distance + 20
			LocalPlayer.CameraMode = Enum.CameraMode.Classic
		elseif savedTP then
			LocalPlayer.CameraMinZoomDistance = savedTP.min
			LocalPlayer.CameraMaxZoomDistance = savedTP.max
			LocalPlayer.CameraMode = savedTP.mode
			savedTP = nil
		end
	end

	-- ============================================================
	-- MAIN LOOP
	-- ============================================================
	local BIND_NAME = "SWILL_RageAimbot"
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
		local cam = Workspace.CurrentCamera
		if not cam then return end

		local vs = cam.ViewportSize
		local center = Vector2.new(vs.X/2, vs.Y/2)
		local fovRadius = cfg.FOV_Range * (cfg.FOV_Dynamic and (mouseDown and 1.25 or 1.0) or 1.0)

		fovCircle.Position  = center
		fovCircle.Radius    = fovRadius
		fovCircle.Color     = cfg.FOV_Color
		fovCircle.Thickness = cfg.FOV_Thickness
		fovCircle.Visible   = cfg.ShowFOV
		fovFill.Position    = center
		fovFill.Radius      = fovRadius
		fovFill.Color       = cfg.FOV_Color
		fovFill.Visible     = cfg.ShowFOV and cfg.FOV_Fill

		applyAntiAim(dt)
		applyBhop()
		applyThirdPerson()
		drawESP()

		-- Burst очередь
		if burstQueue > 0 and tick() - lastBurstFire >= BURST_DELAY then
			lastBurstFire = tick()
			burstQueue = burstQueue - 1
			fireOnce()
		end

		-- AIM & FIRE
		local target = getClosest()
		if target then
			local targetPos = predict(target.Part.Position, target.Part, target.Distance)
			local camPos    = cam.CFrame.Position
			
			if isLineClear(camPos, targetPos, target.Model) then
				if cfg.Enabled then
					aimAt(targetPos, cfg.SnapOnFire and mouseDown)
				end

				if cfg.DrawTargetLine then
					local vp = cam:WorldToViewportPoint(targetPos)
					if vp.Z > 0 then
						targetLine.From  = center
						targetLine.To    = Vector2.new(vp.X, vp.Y)
						targetLine.Color = cfg.Line_Color
						targetLine.Visible = true
					else targetLine.Visible = false end
				else targetLine.Visible = false end
				
				-- АВТОШОТ (независимо от cfg.Enabled)
				if cfg.AutoFire then
					tryAutoFire()
				end
			else
				targetLine.Visible = false
			end
		else
			targetLine.Visible = false
		end
	end)

	-- ============================================================
	-- CLEANUP
	-- ============================================================
	api.RegisterCleanup(function()
		pcall(function() RunService:UnbindFromRenderStep(BIND_NAME) end)
		for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
		connections = {}

		if savedTP then
			LocalPlayer.CameraMinZoomDistance = savedTP.min
			LocalPlayer.CameraMaxZoomDistance = savedTP.max
			LocalPlayer.CameraMode = savedTP.mode
			savedTP = nil
		end

		fovCircle:Remove(); fovFill:Remove(); targetLine:Remove()
		for _, e in pairs(espPool) do destroyESP(e) end
		espPool = {}

		local char = LocalPlayer.Character
		local hrp  = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.CFrame = CFrame.new(hrp.Position) end
	end)

	api.Log("RageAimbot v6 loaded — pure mousemoverel, no camera lock, 5 fire methods")
end