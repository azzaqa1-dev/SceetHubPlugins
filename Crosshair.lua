return function(api)
    local pluginName = "Crosshair"
    local saved = api.LoadData(pluginName) or {}
    
    local tab = api.CreateTab("Crosshair")
    local panel = api.CreatePanel(tab, "CUSTOM CROSSHAIR", 250, 280)

    local config = {
        enabled = saved.enabled or false,
        followMouse = saved.followMouse or false,
        dot = saved.dot ~= false,
        outline = saved.outline ~= false,
        size = saved.size or 10,
        gap = saved.gap or 4,
        thickness = saved.thickness or 1,
        color = saved.color or api.Theme.Accent
    }

    api.CreateCheckbox(panel, "Enable Crosshair", config.enabled, function(v) config.enabled = v; api.SaveData(pluginName, config) end)
    api.CreateCheckbox(panel, "Follow Mouse", config.followMouse, function(v) config.followMouse = v; api.SaveData(pluginName, config) end)
    api.CreateCheckbox(panel, "Center Dot", config.dot, function(v) config.dot = v; api.SaveData(pluginName, config) end)
    api.CreateCheckbox(panel, "Outline", config.outline, function(v) config.outline = v; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Size", 2, 50, config.size, function(v) config.size = v; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Gap", 0, 30, config.gap, function(v) config.gap = v; api.SaveData(pluginName, config) end)
    api.CreateSlider(panel, "Thickness", 1, 5, config.thickness, function(v) config.thickness = v; api.SaveData(pluginName, config) end)
    api.CreateColorPreset(panel, "Color", {api.Theme.Accent, Color3.fromRGB(0, 255, 0), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 50, 50), Color3.fromRGB(0, 255, 255)}, function(c) config.color = c; api.SaveData(pluginName, config) end)

    local UserInputService = game:GetService("UserInputService")
    local cam = api.Workspace.CurrentCamera
    local lines, outlines = {}, {}
    for i = 1, 4 do
        local out = api.Drawing.new("Line"); out.Color = Color3.new(0,0,0); out.Visible = false; outlines[i] = out
        local line = api.Drawing.new("Line"); line.Visible = false; lines[i] = line
    end
    local dotOutline = api.Drawing.new("Circle"); dotOutline.Color = Color3.new(0,0,0); dotOutline.Filled = true; dotOutline.Visible = false
    local dot = api.Drawing.new("Circle"); dot.Filled = true; dot.Visible = false

    local function hideAll()
        for i = 1, 4 do lines[i].Visible = false; outlines[i].Visible = false end
        dot.Visible = false; dotOutline.Visible = false
    end

    local conn = api.RunService.RenderStepped:Connect(function()
        if not config.enabled then if lines[1].Visible then hideAll() end return end
        local center
        if config.followMouse then center = UserInputService:GetMouseLocation()
        else
            cam = cam or api.Workspace.CurrentCamera
            if not cam then return end
            local vs = cam.ViewportSize; center = Vector2.new(vs.X / 2, vs.Y / 2)
        end
        local cx, cy = center.X, center.Y
        local gap, size, thick = config.gap, config.size, config.thickness
        local coords = {
            { Vector2.new(cx - gap - size, cy), Vector2.new(cx - gap, cy) },
            { Vector2.new(cx + gap, cy), Vector2.new(cx + gap + size, cy) },
            { Vector2.new(cx, cy - gap - size), Vector2.new(cx, cy - gap) },
            { Vector2.new(cx, cy + gap), Vector2.new(cx, cy + gap + size) },
        }
        for i = 1, 4 do
            local fromPos, toPos = coords[i][1], coords[i][2]
            local dir = toPos - fromPos; local len = dir.Magnitude; local unitDir = len > 0.001 and dir.Unit or Vector2.zero
            lines[i].Visible = true; lines[i].Color = config.color; lines[i].Thickness = thick; lines[i].From = fromPos; lines[i].To = toPos
            if config.outline then outlines[i].Visible = true; outlines[i].Thickness = thick + 2; outlines[i].From = fromPos - unitDir; outlines[i].To = toPos + unitDir
            else outlines[i].Visible = false end
        end
        if config.dot then
            dot.Visible = true; dot.Color = config.color; dot.Position = center; dot.Radius = math.max(1, thick)
            if config.outline then dotOutline.Visible = true; dotOutline.Position = center; dotOutline.Radius = dot.Radius + 1
            else dotOutline.Visible = false end
        else dot.Visible = false; dotOutline.Visible = false end
    end)

    api.onLoad = function(data) config = data end
    api.RegisterCleanup(function()
        conn:Disconnect()
        for i = 1, 4 do lines[i]:Remove(); outlines[i]:Remove() end
        dot:Remove(); dotOutline:Remove()
    end)
end