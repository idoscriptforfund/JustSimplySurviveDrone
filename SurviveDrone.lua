local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if _G.SurviveDroneCleanup then
    pcall(_G.SurviveDroneCleanup)
end

local ORANGE = Color3.fromRGB(255, 125, 0)
local DARK = Color3.fromRGB(17, 12, 10)
local PANEL = Color3.fromRGB(35, 25, 21)
local WHITE = Color3.fromRGB(245, 245, 245)

local running = true
local spectating = false
local minimized = false
local connections = {}
local madeHighlights = {}

local function track(connection)
    table.insert(connections, connection)
    return connection
end

local function getCharacter()
    return LocalPlayer.Character
end

local function getHumanoid()
    local character = getCharacter()
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function playClick(sound)
    if not sound or not sound.Parent then return end
    sound:Stop()
    sound.TimePosition = 0
    sound:Play()
end

local gui = Instance.new("ScreenGui")
gui.Name = "SurviveDrone"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = PlayerGui

local function clearTextOutline(object)
    if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
        object.TextStrokeTransparency = 1
    end
end

gui.DescendantAdded:Connect(clearTextOutline)

for _, object in ipairs(gui:GetDescendants()) do
    clearTextOutline(object)
end

local clickSound = Instance.new("Sound")
clickSound.Name = "ClickSound"
clickSound.SoundId = "rbxassetid://552900451"
clickSound.Volume = 0.35
clickSound.Parent = gui

local function registerButton(button)
    track(button.Activated:Connect(function()
        playClick(clickSound)
    end))
    return button
end

local function makeHighlight(object, name, fill, outline, fillTransparency, outlineTransparency)
    if not object then return nil end

    local old = object:FindFirstChild(name)
    if old and old:IsA("Highlight") then
        old:Destroy()
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = name
    highlight.Adornee = object
    highlight.FillColor = fill
    highlight.OutlineColor = outline
    highlight.FillTransparency = fillTransparency
    highlight.OutlineTransparency = outlineTransparency
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = object
    table.insert(madeHighlights, highlight)
    return highlight
end

local function setupDroneWings(drone)
    for _, part in ipairs(drone:GetDescendants()) do
        if part:IsA("BasePart") and part.Name:lower():find("wing") then
            makeHighlight(
                part,
                "SurviveDroneWingESP",
                Color3.fromRGB(255, 15, 15),
                Color3.fromRGB(255, 255, 255),
                0.28,
                0.35
            )
        end
    end
end

local function setupDrone(drone)
    if not drone or not drone:IsA("Model") then return end

    makeHighlight(
        drone,
        "SurviveDroneESP",
        Color3.fromRGB(255, 35, 35),
        Color3.fromRGB(255, 255, 255),
        0.58,
        0.3
    )

    setupDroneWings(drone)
end

local function setupPlayer(player)
    if player == LocalPlayer then return end

    local function update(character)
        local old = character:FindFirstChild("SurviveDronePlayerESP")
        if old and old:IsA("Highlight") then old:Destroy() end

        local team = player.Team
        if team and team.Name:lower():find("drone") then
            return
        end

        makeHighlight(
            character,
            "SurviveDronePlayerESP",
            Color3.fromRGB(65, 200, 85),
            Color3.fromRGB(190, 255, 190),
            0.9,
            0.48
        )
    end

    if player.Character then update(player.Character) end
    track(player.CharacterAdded:Connect(update))
    track(player:GetPropertyChangedSignal("Team"):Connect(function()
        if player.Character then update(player.Character) end
    end))
end

local function setupCar(object)
    if not object:IsA("Model") or object.Name == "Drone" then return end

    local name = object.Name:lower()
    if name:find("car") or name:find("vehicle") or name:find("truck") then
        makeHighlight(
            object,
            "SurviveDroneCarESP",
            Color3.fromRGB(145, 145, 145),
            Color3.fromRGB(220, 220, 220),
            0.48,
            0.4
        )
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

track(Players.PlayerAdded:Connect(setupPlayer))

for _, object in ipairs(Workspace:GetDescendants()) do
    if object:IsA("Model") then
        if object.Name == "Drone" then setupDrone(object) end
        setupCar(object)
    end
end

track(Workspace.DescendantAdded:Connect(function(object)
    task.delay(0.15, function()
        if not running or not object.Parent then return end

        if object:IsA("Model") then
            if object.Name == "Drone" then setupDrone(object) end
            setupCar(object)
        elseif object:IsA("BasePart") and object.Name:lower():find("wing") then
            local parent = object.Parent
            while parent and parent ~= Workspace do
                if parent:IsA("Model") and parent.Name == "Drone" then
                    setupDroneWings(parent)
                    break
                end
                parent = parent.Parent
            end
        end
    end)
end))

local frame = Instance.new("Frame")
frame.Name = "MainPanel"
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.Size = UDim2.fromOffset(300, 200)
frame.BackgroundColor3 = DARK
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local border = Instance.new("UIStroke")
border.Color = ORANGE
border.Thickness = 2
border.Parent = frame

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 23, 15)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 10, 9))
})
gradient.Rotation = 90
gradient.Parent = frame

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundColor3 = PANEL
header.BorderSizePixel = 0
header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 15)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -105, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "Larpor | Drone Spectate"
title.TextColor3 = WHITE
title.TextStrokeTransparency = 1
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local function addButton(parent, text, size, position, color)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = WHITE
    button.TextStrokeTransparency = 1
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.BorderSizePixel = 0
    button.AutoButtonColor = true
    button.Parent = parent
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = ORANGE
    stroke.Thickness = 1.2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = button

    registerButton(button)
    return button
end

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(28, 28)
minimize.Position = UDim2.new(1, -65, 0, 9)
minimize.BackgroundTransparency = 1
minimize.Text = "−"
minimize.TextColor3 = ORANGE
minimize.TextSize = 22
minimize.Font = Enum.Font.GothamBold
minimize.Parent = header
registerButton(minimize)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 28)
close.Position = UDim2.new(1, -34, 0, 9)
close.BackgroundTransparency = 1
close.Text = "×"
close.TextColor3 = ORANGE
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.Parent = header
registerButton(close)

local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -20, 1, -58)
content.Position = UDim2.fromOffset(10, 52)
content.BackgroundTransparency = 1
content.Parent = frame

local pageSpectate = Instance.new("Frame")
pageSpectate.Size = UDim2.new(1, 0, 1, 0)
pageSpectate.Position = UDim2.fromOffset(0, 0)
pageSpectate.BackgroundTransparency = 1
pageSpectate.Parent = content

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 20)
status.BackgroundTransparency = 1
status.Text = "ESP ACTIVE"
status.TextColor3 = ORANGE
status.TextStrokeTransparency = 1
status.TextSize = 10
status.Font = Enum.Font.GothamBold
status.Parent = pageSpectate

local spectateButton = addButton(pageSpectate, "SPECTATE DRONE", UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 25), Color3.fromRGB(180, 65, 0))
local stopButton = addButton(pageSpectate, "STOP SPECTATING", UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 73), PANEL)


local legend = Instance.new("TextLabel")
legend.Size = UDim2.new(1, -12, 0, 17)
legend.Position = UDim2.new(0, 6, 1, -18)
legend.BackgroundTransparency = 1
legend.Text = "● Drone ESP     ● Player ESP     ● Car ESP"
legend.TextColor3 = WHITE
legend.TextStrokeTransparency = 1
legend.TextSize = 9
legend.Font = Enum.Font.GothamMedium
legend.Parent = content

local reopen = addButton(gui, "SD  •  OPEN", UDim2.fromOffset(100, 34), UDim2.new(1, -112, 1, -50), PANEL)
reopen.Visible = false

local uiScale = Instance.new("UIScale")
uiScale.Parent = frame

local function resizeUI()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    uiScale.Scale = math.min(0.92, (viewport.X - 18) / 300, (viewport.Y - 18) / 200)
end

resizeUI()
if Workspace.CurrentCamera then
    track(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeUI))
end

local function findDronePart()
    local drone = Workspace:FindFirstChild("Drone")
    if not drone or not drone:IsA("Model") then return nil end
    return drone.PrimaryPart or drone:FindFirstChildWhichIsA("BasePart", true)
end

local function stopSpectating()
    spectating = false
    local camera = Workspace.CurrentCamera
    if camera then
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = getHumanoid()
    end
    status.Text = "ESP ACTIVE"
end

spectateButton.Activated:Connect(function()
    local part = findDronePart()
    if not part then
        status.Text = "WAITING FOR DRONE"
        return
    end

    spectating = true
    local camera = Workspace.CurrentCamera
    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = part
    status.Text = "SPECTATING DRONE"
end)

stopButton.Activated:Connect(stopSpectating)

track(RunService.Heartbeat:Connect(function()
    if not running then return end

    local camera = Workspace.CurrentCamera
    if spectating and camera then
        local dronePart = findDronePart()
        if dronePart then
            camera.CameraType = Enum.CameraType.Custom
            if camera.CameraSubject ~= dronePart then
                camera.CameraSubject = dronePart
            end
            status.Text = "SPECTATING DRONE"
        else
            local humanoid = getHumanoid()
            if humanoid and camera.CameraSubject ~= humanoid then
                camera.CameraSubject = humanoid
            end
            status.Text = "WAITING FOR DRONE"
        end
    end

    local drone = Workspace:FindFirstChild("Drone")
    local droneHighlight = drone and drone:FindFirstChild("SurviveDroneESP")
    if droneHighlight and camera and drone:IsA("Model") then
        local part = drone.PrimaryPart or drone:FindFirstChildWhichIsA("BasePart", true)
        if part then
            local distance = (camera.CFrame.Position - part.Position).Magnitude
            droneHighlight.OutlineTransparency = math.clamp(0.3 + distance / 200, 0.3, 1)
        end
    end

end))

track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.35)
    if spectating then
        local part = findDronePart()
        if part and Workspace.CurrentCamera then
            Workspace.CurrentCamera.CameraSubject = part
        end
    elseif Workspace.CurrentCamera then
        Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        Workspace.CurrentCamera.CameraSubject = getHumanoid()
    end
end))

minimize.Activated:Connect(function()
    minimized = not minimized

    if minimized then
        -- Leave only the draggable title/header strip visible.
        content.Visible = false
        frame.Size = UDim2.fromOffset(300, 46)
        minimize.Text = "+"
    else
        frame.Size = UDim2.fromOffset(300, 200)
        content.Visible = true
        minimize.Text = "−"
    end

    resizeUI()
end)

close.Activated:Connect(function()
    if _G.SurviveDroneCleanup then
        _G.SurviveDroneCleanup()
    else
        gui:Destroy()
    end
end)

reopen.Activated:Connect(function()
    frame.Visible = true
    reopen.Visible = false
end)

local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        local rightSide = header.AbsolutePosition.X + header.AbsoluteSize.X - 72
        if input.Position.X >= rightSide then return end
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
    end
end)

track(UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end))

track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end))

local function cleanup()
    if not running then return end
    running = false
    spectating = false

    local camera = Workspace.CurrentCamera
    if camera then
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = getHumanoid()
    end

    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end

    for _, highlight in ipairs(madeHighlights) do
        if highlight and highlight.Parent then
            highlight:Destroy()
        end
    end

    if gui then gui:Destroy() end
    _G.SurviveDroneCleanup = nil
end

_G.SurviveDroneCleanup = cleanup
