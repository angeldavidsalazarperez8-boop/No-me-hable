--===========================================================
--  SPEED SIN LAGBACK | GUI tactil Android | by Venice
--  Arrastra desde la barra superior para mover el panel
--  Minimizar: doble toque en el circulo para restaurar
--===========================================================
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")

local LP = Players.LocalPlayer

local CFG = {
    base = 16, target = 200, min = 20, max = 600,
    ramp = 4, mode = "Push", stepMax = 2.5,
    cap = 35, maxStep = 14,
}

local enabled, mini, lastTap = false, false, 0
local cur = CFG.target
local hum, root
local vel, att
local prev = nil

local parentGui = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

local function new(class, props, par)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = par
    return o
end

local gui = new("ScreenGui", {
    Name = "VeniceSpeedGUI", ResetOnSpawn = false,
    IgnoreGuiInset = true, DisplayOrder = 9999,
}, parentGui)

local panel = new("Frame", {
    Size = UDim2.fromOffset(196, 176),
    Position = UDim2.new(0, 16, 0.4, -88),
    BackgroundColor3 = Color3.fromRGB(18, 18, 22),
    BackgroundTransparency = 0.05, BorderSizePixel = 0,
    ClipsDescendants = true, Active = true,
}, gui)
local corner = new("UICorner", { CornerRadius = UDim.new(0, 12) }, panel)
new("UIStroke", { Color = Color3.fromRGB(95, 95, 120), Thickness = 1, Transparency = 0.35 }, panel)

local bar = new("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Color3.fromRGB(30, 30, 36), BorderSizePixel = 0,
}, panel)
new("TextLabel", {
    Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(10, 0),
    BackgroundTransparency = 1, Text = "SPEED  -  Venice",
    TextColor3 = Color3.fromRGB(200, 200, 215), Font = Enum.Font.GothamBold,
    TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
}, bar)

local minBtn = new("TextButton", {
    Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -30, 0, 4),
    BackgroundColor3 = Color3.fromRGB(55, 55, 65), BorderSizePixel = 0,
    Text = "-", TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = false,
}, bar)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, minBtn)

local toggleBtn = new("TextButton", {
    Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 40),
    BackgroundColor3 = Color3.fromRGB(60, 60, 70), BorderSizePixel = 0,
    Text = "OFF", TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false,
}, panel)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, toggleBtn)

local row = new("Frame", {
    Size = UDim2.new(1, -20, 0, 36), Position = UDim2.fromOffset(10, 86),
    BackgroundTransparency = 1,
}, panel)

local minusBtn = new("TextButton", {
    Size = UDim2.new(0, 44, 1, 0), BackgroundColor3 = Color3.fromRGB(50, 50, 60),
    BorderSizePixel = 0, Text = "-", TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 22, AutoButtonColor = false,
}, row)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, minusBtn)

local valLbl = new("TextLabel", {
    Size = UDim2.new(1, -96, 1, 0), Position = UDim2.fromOffset(48, 0),
    BackgroundTransparency = 1, Text = "200",
    TextColor3 = Color3.fromRGB(240, 240, 250), Font = Enum.Font.GothamBold, TextSize = 20,
}, row)

local plusBtn = new("TextButton", {
    Size = UDim2.new(0, 44, 1, 0), Position = UDim2.new(1, -44, 0, 0),
    BackgroundColor3 = Color3.fromRGB(50, 50, 60), BorderSizePixel = 0,
    Text = "+", TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold, TextSize = 22, AutoButtonColor = false,
}, row)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, plusBtn)

local modeRow = new("Frame", {
    Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 128),
    BackgroundTransparency = 1,
}, panel)

local modeBtns = {}
for i, name in ipairs({ "Push", "Walk", "Vel", "Step" }) do
    local b = new("TextButton", {
        Size = UDim2.new(0.25, -3, 1, 0),
        Position = UDim2.fromOffset((i - 1) * 44, 0),
        BackgroundColor3 = Color3.fromRGB(45, 45, 54), BorderSizePixel = 0,
        Text = name, TextColor3 = Color3.fromRGB(190, 190, 205),
        Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
    }, modeRow)
    new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
    modeBtns[name] = b
end

local foot = new("TextLabel", {
    Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 162),
    BackgroundTransparency = 1, Text = "Push mantiene el check en 35",
    TextColor3 = Color3.fromRGB(120, 120, 135), Font = Enum.Font.Gotham, TextSize = 10,
}, panel)

local body = { toggleBtn, row, modeRow, foot }

local function refresh()
    toggleBtn.Text = enabled and ("ON   " .. math.floor(CFG.target)) or "OFF"
    toggleBtn.BackgroundColor3 = enabled and Color3.fromRGB(40, 165, 90) or Color3.fromRGB(60, 60, 70)
    valLbl.Text = tostring(math.floor(CFG.target))
    for name, b in pairs(modeBtns) do
        b.BackgroundColor3 = (CFG.mode == name) and Color3.fromRGB(70, 90, 190) or Color3.fromRGB(45, 45, 54)
        b.TextColor3 = (CFG.mode == name) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 205)
    end
    panel.BackgroundColor3 = enabled and Color3.fromRGB(24, 34, 28) or Color3.fromRGB(18, 18, 22)
end

local function clearVel()
    if vel then vel:Destroy() end
    if att then att:Destroy() end
    vel, att = nil, nil
end

local function setState(v)
    enabled = v
    prev = nil
    if not v then
        clearVel()
        if hum then hum.WalkSpeed = CFG.base end
        cur = CFG.target
    end
    refresh()
end

local function setMini(v)
    mini = v
    corner.CornerRadius = v and UDim.new(1, 0) or UDim.new(0, 12)
    for _, o in ipairs(body) do o.Visible = not v end
    bar.Size = v and UDim2.new(1, 0, 1, 0) or UDim2.new(1, 0, 0, 34)
    minBtn.Visible = not v
    panel.Size = v and UDim2.fromOffset(54, 54) or UDim2.fromOffset(196, 176)
end

local function bind(c)
    clearVel()
    prev = nil
    hum  = c:WaitForChild("Humanoid")
    root = c:WaitForChild("HumanoidRootPart")
end

LP.CharacterAdded:Connect(bind)
if LP.Character then task.spawn(bind, LP.Character) end

local function ensureVel()
    if vel and vel.Parent and att and att.Parent then return end
    clearVel()
    att = Instance.new("Attachment")
    att.Name = "VeniceAtt"
    att.Parent = root
    vel = Instance.new("LinearVelocity")
    vel.Attachment0 = att
    vel.RelativeTo  = Enum.ActuatorRelativeTo.World
    vel.MaxForce    = 1e6
    vel.VectorVelocity = Vector3.zero
    vel.Parent = root
end

RunService.RenderStepped:Connect(function(rawDt)
    if not enabled then return end
    if not hum or not root or not root.Parent or hum.Health <= 0 then return end

    local dt = math.min(rawDt, 0.1)
    local dir = hum.MoveDirection
    local flat = Vector3.new(dir.X, 0, dir.Z)
    local moving = flat.Magnitude > 0.05
    if moving then flat = flat.Unit end

    if cur < CFG.target then
        cur = math.min(CFG.target, cur + CFG.ramp)
    elseif cur > CFG.target then
        cur = math.max(CFG.target, cur - CFG.ramp * 3)
    end

    if CFG.mode == "Push" then
        local seen = math.min(CFG.cap, cur)
        if hum.WalkSpeed ~= seen then hum.WalkSpeed = seen end

        local actual = root.Position
        if not moving then
            prev = actual
            return
        end
        if not prev then prev = actual end

        local step = math.min(cur * dt, CFG.maxStep)
        local expected = prev + flat * step
        local adv = (actual - prev).Dot(flat)

        if adv < step * 0.5 then
            local goal = Vector3.new(expected.X, actual.Y, expected.Z)
            local look = root.CFrame.LookVector
            if look.Magnitude < 0.01 then look = flat end
            root.CFrame = CFrame.new(goal, goal + look)
            prev = goal
        else
            prev = actual
        end

    elseif CFG.mode == "Walk" then
        prev = nil
        if hum.WalkSpeed ~= cur then hum.WalkSpeed = cur end

    elseif CFG.mode == "Vel" then
        prev = nil
        hum.WalkSpeed = math.min(CFG.cap, cur)
        ensureVel()
        vel.VectorVelocity = moving and flat * cur or Vector3.zero

    elseif CFG.mode == "Step" then
        prev = nil
        hum.WalkSpeed = 6
        if moving and hum.FloorMaterial ~= Enum.Material.Air then
            root.CFrame = root.CFrame + flat * math.min(cur * dt, CFG.stepMax)
        end
    end
end)

toggleBtn.MouseButton1Click:Connect(function() setState(not enabled) end)
minBtn.MouseButton1Click:Connect(function() setMini(true) end)
plusBtn.MouseButton1Click:Connect(function()
    CFG.target = math.clamp(CFG.target + 25, CFG.min, CFG.max); refresh()
end)
minusBtn.MouseButton1Click:Connect(function()
    CFG.target = math.clamp(CFG.target - 25, CFG.min, CFG.max); refresh()
end)
for name, b in pairs(modeBtns) do
    b.MouseButton1Click:Connect(function() CFG.mode = name; prev = nil; refresh() end)
end

bar.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Touch
    and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not mini then return end
    local now = os.clock()
    if now - lastTap < 0.35 then setMini(false) else setState(not enabled) end
    lastTap = now
end)

local dragging, dragStart, startPos
bar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging  = true
        dragStart = input.Position
        startPos  = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement then
        local d = input.Position - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y
        )
    end
end)

refresh()
