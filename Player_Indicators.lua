return function(api)
    local RunService = api.RunService or game:GetService("RunService")

    local tab = api.CreateTab("SysInfo")
    local panel = api.CreatePanel(tab, "CENTER INDICATORS", 260, 420)

    local indGui = Instance.new("ScreenGui")
    indGui.Name = "SCEEThub_Plugin_Indicators"
    indGui.ResetOnSpawn = false
    indGui.Parent = (gethui and gethui()) or api.Player:WaitForChild("PlayerGui")

    local container = Instance.new("TextLabel")
    container.Size = UDim2.new(0, 220, 0, 100)
    container.Position = UDim2.new(0.5, -110, 0.5, 28)
    container.BackgroundTransparency = 1
    container.RichText = true
    container.Font = Enum.Font.Code
    container.TextSize = 12
    container.TextStrokeTransparency = 0.4
    container.TextColor3 = Color3.fromRGB(240, 245, 250)
    container.TextYAlignment = Enum.TextYAlignment.Top
    container.Visible = false
    container.Parent = indGui

    local cfg = {
        Enabled = false,
        ShowBrand = true,
        ShowVelocity = true,
        ShowAirState = true,
        ShowHealth = true,
        ShowForceField = true,
    }

    api.CreateCheckbox(panel, "Enable Crosshair Indicators", false, function(v)
        cfg.Enabled = v
        container.Visible = v
    end)
    api.CreateCheckbox(panel, "Show Brand Tag", true, function(v) cfg.ShowBrand = v end)
    api.CreateCheckbox(panel, "Show Velocity (stud/s)", true, function(v) cfg.ShowVelocity = v end)
    api.CreateCheckbox(panel, "Show Air / Ground State", true, function(v) cfg.ShowAirState = v end)
    api.CreateCheckbox(panel, "Show HP Status", true, function(v) cfg.ShowHealth = v end)
    api.CreateCheckbox(panel, "Show Spawn Shield", true, function(v) cfg.ShowForceField = v end)

    local renderConn = RunService.RenderStepped:Connect(function()
        if not cfg.Enabled then return end

        local char = api.Player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")

        local lines = {}

        if cfg.ShowBrand then
            table.insert(lines, "<b><font color='#00D2FF'>SCEET</font><font color='#AA00FF'>HUB</font></b>")
        end

        if cfg.ShowVelocity and hrp then
            local vel = math.floor(Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude)
            local col = vel > 20 and "#55FF7F" or "#EBF0F5"
            table.insert(lines, string.format("VEL: <font color='%s'>%d</font>", col, vel))
        end

        if cfg.ShowAirState and hum then
            local inAir = hum.FloorMaterial == Enum.Material.Air
            if inAir then
                table.insert(lines, "<font color='#FFD700'>IN AIR</font>")
            else
                table.insert(lines, "<font color='#7A8299'>ON GROUND</font>")
            end
        end

        if cfg.ShowHealth and hum then
            local hp = math.floor(hum.Health)
            local col = hp > 60 and "#55FF7F" or (hp > 25 and "#FFD700" or "#FF5555")
            table.insert(lines, string.format("HP: <font color='%s'>%d</font>", col, hp))
        end

        if cfg.ShowForceField and char and char:FindFirstChildOfClass("ForceField") then
            table.insert(lines, "<font color='#00FFAA'>SHIELD ACTIVE</font>")
        end

        container.Text = table.concat(lines, "\n")
    end)

    if api.RegisterCleanup then
        api.RegisterCleanup(function()
            renderConn:Disconnect()
            indGui:Destroy()
        end)
    end
end
