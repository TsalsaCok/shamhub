--========================================
-- SHAM-HUB V.1.0.0 (BETA)
-- 1. TELEPORT HUB (ORIGINAL)
-- 2. MOVEMENT WINDOW (SPEED SLIDER + INF JUMP)
--========================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Old = PlayerGui:FindFirstChild("ShamHub")
if Old then Old:Destroy() end

local C = {
    Dark = Color3.fromRGB(20, 35, 25),
    Mid = Color3.fromRGB(43, 69, 47),
    Light = Color3.fromRGB(91, 125, 79),
    Accent = Color3.fromRGB(139, 169, 119),
    White = Color3.fromRGB(235, 243, 231),
    Muted = Color3.fromRGB(169, 190, 161)
}

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Round(obj, radius)
    New("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function Stroke(obj, color, transparency)
    New("UIStroke", {
        Color = color,
        Transparency = transparency or 0.3,
        Thickness = 1
    }, obj)
end

local function Tween(obj, props)
    TweenService:Create(
        obj,
        TweenInfo.new(0.2, Enum.EasingStyle.Quart),
        props
    ):Play()
end

local function MakeDraggable(handle, target)
    local dragging = false
    local dragStart
    local startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

--========================================
-- GUI ROOT
--========================================

local GUI = New("ScreenGui", {
    Name = "ShamHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

--========================================
-- 1. TELEPORT HUB (AWAL - TETAP)
--========================================

local Saved = {}
local Selected = 1
local Open = false
local Minimized = false

local Main = New("Frame", {
    Size = UDim2.fromOffset(100, 116),
    Position = UDim2.new(0.5, -50, 0.22, 0),
    BackgroundColor3 = C.Dark,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    ClipsDescendants = false
}, GUI)

Round(Main, 12)
Stroke(Main, C.Accent, 0.3)

New("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.Mid),
        ColorSequenceKeypoint.new(1, C.Dark)
    }),
    Rotation = 35
}, Main)

local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 47),
    BackgroundTransparency = 1,
    Active = true
}, Main)

local Title = New("TextLabel", {
    Position = UDim2.fromOffset(10, 2),
    Size = UDim2.fromOffset(105, 22),
    BackgroundTransparency = 1,
    Text = "Sham-hub",
    TextColor3 = C.White,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

New("TextLabel", {
    Position = UDim2.fromOffset(11, 23),
    Size = UDim2.fromOffset(90, 15),
    BackgroundTransparency = 1,
    Text = "V.1.0.0 (Beta)",
    TextColor3 = C.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Status = New("TextLabel", {
    Position = UDim2.new(1, -77, 0, 9),
    Size = UDim2.fromOffset(47, 20),
    BackgroundColor3 = C.Mid,
    Text = "● AKTIF",
    TextColor3 = C.Accent,
    TextSize = 9,
    Font = Enum.Font.GothamBold
}, Header)

Round(Status, 10)

local Mini = New("TextButton", {
    Position = UDim2.new(1, -27, 0, 7),
    Size = UDim2.fromOffset(21, 30),
    BackgroundColor3 = C.Light,
    Text = "−",
    TextColor3 = C.White,
    TextSize = 17,
    Font = Enum.Font.GothamBold
}, Header)

Round(Mini, 6)

local Drop = New("TextButton", {
    Position = UDim2.fromOffset(9, 49),
    Size = UDim2.new(1, -18, 0, 26),
    BackgroundColor3 = C.Mid,
    Text = "▼   Position 01",
    TextColor3 = C.White,
    TextSize = 10,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = true
}, Main)

Round(Drop, 7)

local Actions = New("Frame", {
    Position = UDim2.fromOffset(9, 82),
    Size = UDim2.new(1, -18, 0, 27),
    BackgroundTransparency = 1
}, Main)

local Save = New("TextButton", {
    Size = UDim2.new(0.48, 0, 1, 0),
    BackgroundColor3 = C.Light,
    Text = "SAVE",
    TextColor3 = C.White,
    TextSize = 10,
    Font = Enum.Font.GothamBold
}, Actions)

Round(Save, 7)

local Teleport = New("TextButton", {
    Position = UDim2.new(0.52, 0, 0, 0),
    Size = UDim2.new(0.48, 0, 1, 0),
    BackgroundColor3 = C.Accent,
    Text = "TELEPORT",
    TextColor3 = C.Dark,
    TextSize = 10,
    Font = Enum.Font.GothamBold
}, Actions)

Round(Teleport, 7)

local List = New("Frame", {
    Position = UDim2.fromOffset(0, 121),
    Size = UDim2.new(1, 0, 0, 0),
    BackgroundColor3 = C.Dark,
    BackgroundTransparency = 0.04,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true,
    ZIndex = 5
}, Main)

Round(List, 10)
Stroke(List, C.Accent, 0.4)

local Scroll = New("ScrollingFrame", {
    Position = UDim2.fromOffset(5, 5),
    Size = UDim2.new(1, -10, 1, -10),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = C.Accent,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
    ZIndex = 6
}, List)

New("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Scroll)

local SlotButtons = {}

local function Refresh()
    for i, button in ipairs(SlotButtons) do
        local saved = Saved[i] ~= nil

        button.Text = string.format(
            "%02d    Position %02d      %s",
            i, i, saved and "SAVED" or "EMPTY"
        )

        button.BackgroundColor3 =
            i == Selected and C.Light or C.Mid
    end

    Drop.Text = (Open and "▲" or "▼") ..
        "   Position " .. string.format("%02d", Selected)
end

for i = 1, 10 do
    local Button = New("TextButton", {
        Size = UDim2.new(1, -3, 0, 30),
        BackgroundColor3 = C.Mid,
        TextColor3 = C.White,
        Text = "",
        TextSize = 10,
        Font = Enum.Font.GothamMedium,
        LayoutOrder = i,
        ZIndex = 7
    }, Scroll)

    Round(Button, 6)

    Button.MouseButton1Click:Connect(function()
        Selected = i
        Open = false

        List.Visible = false
        Refresh()
    end)

    SlotButtons[i] = Button
end

Refresh()

Save.MouseButton1Click:Connect(function()
    local Character = Player.Character
    local Root = Character and
        Character:FindFirstChild("HumanoidRootPart")

    if Root then
        Saved[Selected] = Root.CFrame
        Refresh()

        Save.Text = "SAVED!"
        task.delay(0.8, function()
            if Save.Parent then
                Save.Text = "SAVE"
            end
        end)
    end
end)

Teleport.MouseButton1Click:Connect(function()
    local Character = Player.Character
    local Root = Character and
        Character:FindFirstChild("HumanoidRootPart")

    if Root and Saved[Selected] then
        Root.CFrame = Saved[Selected]
    else
        Teleport.Text = "EMPTY!"
        task.delay(0.8, function()
            if Teleport.Parent then
                Teleport.Text = "TELEPORT"
            end
        end)
    end
end)

Drop.MouseButton1Click:Connect(function()
    if Minimized then return end

    Open = not Open
    List.Visible = Open

    if Open then
        Tween(List, {
            Size = UDim2.new(1, 0, 0, 190)
        })
    else
        Tween(List, {
            Size = UDim2.new(1, 0, 0, 0)
        })

        task.delay(0.22, function()
            if not Open then
                List.Visible = false
            end
        end)
    end

    Refresh()
end)

Mini.MouseButton1Click:Connect(function()
    Minimized = not Minimized

    Open = false
    List.Visible = false
    Actions.Visible = not Minimized
    Drop.Visible = not Minimized
    Status.Visible = not Minimized

    if Minimized then
        Main.Size = UDim2.fromOffset(100, 43)
        Title.TextSize = 15
        Mini.Text = "+"
    else
        Main.Size = UDim2.fromOffset(100, 116)
        Title.TextSize = 17
        Mini.Text = "−"
    end
end)

MakeDraggable(Header, Main)

--========================================
-- 2. JENDELA LARI & INF JUMP (TERPISAH)
--========================================

local MIN_SPEED = 16
local MAX_SPEED = 130
local DEFAULT_SPEED = 16
local NORMAL_WALK = 16

local SpeedEnabled = false
local InfJumpEnabled = false
local MoveMinimized = false
local CurrentSpeed = DEFAULT_SPEED

local MoveWin = New("Frame", {
    Name = "ShamMovement",
    Size = UDim2.fromOffset(186, 126),
    Position = UDim2.new(0.5, -93, 0.22, 126),
    BackgroundColor3 = C.Dark,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, GUI)

Round(MoveWin, 12)
Stroke(MoveWin, C.Accent, 0.3)

New("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.Mid),
        ColorSequenceKeypoint.new(1, C.Dark)
    }),
    Rotation = 35
}, MoveWin)

local MoveHeader = New("Frame", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
    Active = true
}, MoveWin)

New("TextLabel", {
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.new(1, -40, 1, 0),
    BackgroundTransparency = 1,
    Text = "LARI & JUMP",
    TextColor3 = C.White,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, MoveHeader)

local MoveMini = New("TextButton", {
    Position = UDim2.new(1, -28, 0.5, -10),
    Size = UDim2.fromOffset(20, 20),
    BackgroundColor3 = C.Light,
    Text = "−",
    TextColor3 = C.White,
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, MoveHeader)

Round(MoveMini, 6)

local MoveBody = New("Frame", {
    Position = UDim2.fromOffset(8, 34),
    Size = UDim2.new(1, -16, 1, -42),
    BackgroundTransparency = 1
}, MoveWin)

-- BARIS 1: LARI (ON/OFF + SLIDER VOLUME 16-130)

local SpeedToggle = New("TextButton", {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(52, 24),
    BackgroundColor3 = C.Mid,
    Text = "LARI: OFF",
    TextColor3 = C.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamBold
}, MoveBody)

Round(SpeedToggle, 6)
Stroke(SpeedToggle, C.Accent, 0.4)

local SpeedValueLabel = New("TextLabel", {
    Position = UDim2.fromOffset(56, 0),
    Size = UDim2.new(1, -56, 0, 11),
    BackgroundTransparency = 1,
    Text = "SPD: 16 / 130",
    TextColor3 = C.White,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Right
}, MoveBody)

local SliderTrack = New("Frame", {
    Position = UDim2.fromOffset(56, 14),
    Size = UDim2.new(1, -56, 0, 10),
    BackgroundColor3 = C.Dark,
    Active = true
}, MoveBody)

Round(SliderTrack, 5)
Stroke(SliderTrack, C.Accent, 0.4)

local SliderFill = New("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = C.Accent,
    BorderSizePixel = 0
}, SliderTrack)

Round(SliderFill, 5)

local SliderKnob = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0, 0, 0.5, 0),
    Size = UDim2.fromOffset(12, 12),
    BackgroundColor3 = C.White,
    BorderSizePixel = 0
}, SliderTrack)

Round(SliderKnob, 6)

-- BARIS 2: INFINITE JUMP (ON/OFF)

local JumpToggle = New("TextButton", {
    Position = UDim2.fromOffset(0, 42),
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = C.Mid,
    Text = "INF JUMP: OFF",
    TextColor3 = C.Muted,
    TextSize = 10,
    Font = Enum.Font.GothamBold
}, MoveBody)

Round(JumpToggle, 7)
Stroke(JumpToggle, C.Accent, 0.4)

local function GetHumanoid()
    local char = Player.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function SyncSpeed()
    local ratio = math.clamp((CurrentSpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED), 0, 1)
    SliderFill.Size = UDim2.new(ratio, 0, 1, 0)
    SliderKnob.Position = UDim2.new(ratio, 0, 0.5, 0)
    SpeedValueLabel.Text = string.format("SPD: %d / %d", CurrentSpeed, MAX_SPEED)

    if SpeedEnabled then
        SpeedToggle.Text = "LARI: ON"
        SpeedToggle.BackgroundColor3 = C.Accent
        SpeedToggle.TextColor3 = C.Dark
    else
        SpeedToggle.Text = "LARI: OFF"
        SpeedToggle.BackgroundColor3 = C.Mid
        SpeedToggle.TextColor3 = C.Muted
    end

    local hum = GetHumanoid()
    if hum then
        hum.WalkSpeed = SpeedEnabled and CurrentSpeed or NORMAL_WALK
    end
end

local function SyncJump()
    if InfJumpEnabled then
        JumpToggle.Text = "INF JUMP: ON"
        JumpToggle.BackgroundColor3 = C.Light
        JumpToggle.TextColor3 = C.White
    else
        JumpToggle.Text = "INF JUMP: OFF"
        JumpToggle.BackgroundColor3 = C.Mid
        JumpToggle.TextColor3 = C.Muted
    end
end

local sliding = false

local function UpdateSliderFromX(xPos)
    local absPos = SliderTrack.AbsolutePosition.X
    local absSize = SliderTrack.AbsoluteSize.X
    if absSize <= 0 then return end

    local alpha = math.clamp((xPos - absPos) / absSize, 0, 1)
    CurrentSpeed = math.floor(MIN_SPEED + alpha * (MAX_SPEED - MIN_SPEED) + 0.5)
    SyncSpeed()
end

SliderTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        sliding = true
        UpdateSliderFromX(input.Position.X)
    end
end)

UIS.InputChanged:Connect(function(input)
    if sliding and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        UpdateSliderFromX(input.Position.X)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        sliding = false
    end
end)

SpeedToggle.MouseButton1Click:Connect(function()
    SpeedEnabled = not SpeedEnabled
    SyncSpeed()
end)

JumpToggle.MouseButton1Click:Connect(function()
    InfJumpEnabled = not InfJumpEnabled
    SyncJump()
end)

MoveMini.MouseButton1Click:Connect(function()
    MoveMinimized = not MoveMinimized
    MoveBody.Visible = not MoveMinimized

    if MoveMinimized then
        MoveWin.Size = UDim2.fromOffset(186, 32)
        MoveMini.Text = "+"
    else
        MoveWin.Size = UDim2.fromOffset(186, 126)
        MoveMini.Text = "−"
    end
end)

UIS.JumpRequest:Connect(function()
    if not InfJumpEnabled then return end
    local hum = GetHumanoid()
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

RunService.Heartbeat:Connect(function()
    local hum = GetHumanoid()
    if hum and SpeedEnabled and hum.WalkSpeed ~= CurrentSpeed then
        hum.WalkSpeed = CurrentSpeed
    end
end)

Player.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid")
    task.wait(0.1)
    SyncSpeed()
end)

SyncSpeed()
SyncJump()
MakeDraggable(MoveHeader, MoveWin)

print("Sham-hub V.1.0.0 (Beta) Loaded")