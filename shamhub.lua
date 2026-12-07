--========================================
-- SHAM-HUB V.1.0.0 (BETA)
-- 1. TELEPORT HUB (110PX + RENAME SLOT)
-- 2. MOVEMENT WINDOW (SLIDER + LARI KANAN + INF JUMP)
-- AUTOSAVE SETTINGS
--========================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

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
-- AUTOSAVE SETTINGS (TANPA TOMBOL)
--========================================

local MIN_SPEED = 16
local MAX_SPEED = 130
local DEFAULT_SPEED = 16
local NORMAL_WALK = 16
local CONFIG_FILE = "shamhub_v1_settings.json"

local SlotNames = {}
for i = 1, 10 do
    SlotNames[i] = string.format("Position %02d", i)
end

local SpeedEnabled = false
local InfJumpEnabled = false
local CurrentSpeed = DEFAULT_SPEED
local Saved = {}
local Selected = 1
local Open = false
local Minimized = false
local MoveMinimized = false

local canFileIO = (typeof(writefile) == "function" and typeof(readfile) == "function")
local memoryConfig = nil

local function SaveSettings()
    local payload = {
        speedEnabled = SpeedEnabled,
        currentSpeed = CurrentSpeed,
        infJumpEnabled = InfJumpEnabled,
        slotNames = SlotNames
    }
    local encoded = HttpService:JSONEncode(payload)

    if canFileIO then
        pcall(writefile, CONFIG_FILE, encoded)
    else
        memoryConfig = encoded
    end
end

local function LoadSettings()
    local raw = nil
    if canFileIO then
        local ok, content = pcall(readfile, CONFIG_FILE)
        if ok and type(content) == "string" and #content > 0 then
            raw = content
        end
    elseif memoryConfig then
        raw = memoryConfig
    end

    if not raw then return end

    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not ok or type(decoded) ~= "table" then return end

    if type(decoded.speedEnabled) == "boolean" then
        SpeedEnabled = decoded.speedEnabled
    end
    if type(decoded.infJumpEnabled) == "boolean" then
        InfJumpEnabled = decoded.infJumpEnabled
    end
    if type(decoded.currentSpeed) == "number" then
        CurrentSpeed = math.clamp(math.floor(decoded.currentSpeed + 0.5), MIN_SPEED, MAX_SPEED)
    end
    if type(decoded.slotNames) == "table" then
        for i = 1, 10 do
            local nameVal = decoded.slotNames[tostring(i)] or decoded.slotNames[i]
            if type(nameVal) == "string" and #nameVal > 0 then
                SlotNames[i] = nameVal
            end
        end
    end
end

LoadSettings()

--========================================
-- GUI ROOT
--========================================

local GUI = New("ScreenGui", {
    Name = "ShamHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

--========================================
-- 1. TELEPORT HUB (LEBAR 110PX + RENAME)
--========================================

local Main = New("Frame", {
    Size = UDim2.fromOffset(110, 116),
    Position = UDim2.new(0.5, -55, 0.22, 0),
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
    Size = UDim2.fromOffset(72, 22),
    BackgroundTransparency = 1,
    Text = "Sham-hub",
    TextColor3 = C.White,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

New("TextLabel", {
    Position = UDim2.fromOffset(11, 23),
    Size = UDim2.fromOffset(72, 15),
    BackgroundTransparency = 1,
    Text = "V.1.0.0 (Beta)",
    TextColor3 = C.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Mini = New("TextButton", {
    Position = UDim2.new(1, -28, 0, 8),
    Size = UDim2.fromOffset(20, 28),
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
    Text = "▼   " .. SlotNames[Selected],
    TextColor3 = C.White,
    TextSize = 10,
    Font = Enum.Font.GothamMedium,
    TextTruncate = Enum.TextTruncate.AtEnd,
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

-- RENAME BOX (MUNCUL SAAT KLIK RENAME)
local RenameBox = New("TextBox", {
    Position = UDim2.fromOffset(0, 121),
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundColor3 = C.Mid,
    TextColor3 = C.White,
    PlaceholderText = "Nama baru...",
    Text = "",
    TextSize = 10,
    Font = Enum.Font.GothamMedium,
    ClearTextOnFocus = false,
    Visible = false,
    ZIndex = 12
}, Main)
Round(RenameBox, 7)
Stroke(RenameBox, C.Accent, 0.3)

local SlotButtons = {}

local function Refresh()
    for i, item in ipairs(SlotButtons) do
        local saved = Saved[i] ~= nil
        item.SelectBtn.Text = string.format(
            "%02d %s (%s)",
            i,
            SlotNames[i],
            saved and "SAVED" or "EMPTY"
        )
        item.Row.BackgroundColor3 = i == Selected and C.Light or C.Mid
    end

    Drop.Text = (Open and "▲" or "▼") .. "   " .. SlotNames[Selected]
end

local function StartRename(index)
    Selected = index
    Open = false
    List.Visible = false
    Refresh()

    RenameBox.Text = SlotNames[index]
    RenameBox.Visible = true
    RenameBox:CaptureFocus()
end

RenameBox.FocusLost:Connect(function(enterPressed)
    local cleaned = string.gsub(RenameBox.Text, "^%s*(.-)%s*$", "%1")
    if #cleaned > 0 then
        SlotNames[Selected] = cleaned
        SaveSettings()
    end
    RenameBox.Visible = false
    Refresh()
end)

for i = 1, 10 do
    local Row = New("Frame", {
        Size = UDim2.new(1, -2, 0, 28),
        BackgroundColor3 = C.Mid,
        BorderSizePixel = 0,
        LayoutOrder = i,
        ZIndex = 7
    }, Scroll)
    Round(Row, 6)

    local SelectBtn = New("TextButton", {
        Position = UDim2.fromOffset(4, 0),
        Size = UDim2.new(1, -26, 1, 0),
        BackgroundTransparency = 1,
        TextColor3 = C.White,
        Text = "",
        TextSize = 9,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 8
    }, Row)

    local RenameBtn = New("TextButton", {
        Position = UDim2.new(1, -20, 0.5, -9),
        Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = C.Dark,
        TextColor3 = C.Accent,
        Text = "✎",
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        ZIndex = 9
    }, Row)
    Round(RenameBtn, 5)

    SelectBtn.MouseButton1Click:Connect(function()
        Selected = i
        Open = false
        List.Visible = false
        Refresh()
    end)

    RenameBtn.MouseButton1Click:Connect(function()
        StartRename(i)
    end)

    SlotButtons[i] = {
        Row = Row,
        SelectBtn = SelectBtn
    }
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
    RenameBox.Visible = false
    Actions.Visible = not Minimized
    Drop.Visible = not Minimized

    if Minimized then
        Main.Size = UDim2.fromOffset(110, 43)
        Title.TextSize = 14
        Mini.Text = "+"
    else
        Main.Size = UDim2.fromOffset(110, 116)
        Title.TextSize = 16
        Mini.Text = "−"
    end
end)

MakeDraggable(Header, Main)

--========================================
-- 2. JENDELA LARI & INF JUMP (TERPISAH)
--========================================

local MoveWin = New("Frame", {
    Name = "ShamMovement",
    Size = UDim2.fromOffset(204, 122),
    Position = UDim2.new(0.5, -102, 0.22, 126),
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
    Size = UDim2.new(1, 0, 0, 30),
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

-- BARIS 1: VOLUME SLIDER (KIRI) + TOMBOL LARI ON/OFF (KANAN)

local SpeedValueLabel = New("TextLabel", {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, -58, 0, 12),
    BackgroundTransparency = 1,
    Text = "SPD: 16 / 130",
    TextColor3 = C.White,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, MoveBody)

local SliderTrack = New("Frame", {
    Position = UDim2.fromOffset(0, 15),
    Size = UDim2.new(1, -58, 0, 10),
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

local SpeedToggle = New("TextButton", {
    Position = UDim2.new(1, -52, 0, 2),
    Size = UDim2.fromOffset(52, 24),
    BackgroundColor3 = C.Mid,
    Text = "LARI: OFF",
    TextColor3 = C.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamBold
}, MoveBody)

Round(SpeedToggle, 6)
Stroke(SpeedToggle, C.Accent, 0.4)

-- BARIS 2: INFINITE JUMP (ON/OFF)

local JumpToggle = New("TextButton", {
    Position = UDim2.fromOffset(0, 38),
    Size = UDim2.new(1, 0, 0, 34),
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
    SaveSettings()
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
    SaveSettings()
end)

JumpToggle.MouseButton1Click:Connect(function()
    InfJumpEnabled = not InfJumpEnabled
    SyncJump()
    SaveSettings()
end)

MoveMini.MouseButton1Click:Connect(function()
    MoveMinimized = not MoveMinimized
    MoveBody.Visible = not MoveMinimized

    if MoveMinimized then
        MoveWin.Size = UDim2.fromOffset(204, 30)
        MoveMini.Text = "+"
    else
        MoveWin.Size = UDim2.fromOffset(204, 122)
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