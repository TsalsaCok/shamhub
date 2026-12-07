--========================================
-- SHAM-HUB
-- V.1.0.0 (Beta)
-- TELEPORT HUB
--========================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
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

local Saved = {}
local Selected = 1
local Open = false
local Minimized = false

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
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

-- GUI

local GUI = New("ScreenGui", {
    Name = "ShamHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

-- MAIN

local Main = New("Frame", {
    Size = UDim2.fromOffset(100, 116),
    Position = UDim2.new(0.5, -50, 0.3, 0),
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

-- HEADER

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

-- DROPDOWN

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

-- SAVE / TELEPORT SHORTCUTS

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

-- SLOT LIST (SEPARATE LAYER)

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

local Layout = New("UIListLayout", {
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

-- SAVE FUNCTION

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

-- TELEPORT FUNCTION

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

-- DROPDOWN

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

-- MINIMIZE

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

-- DRAG (MOUSE + TOUCH)

local Dragging = false
local DragStart
local StartPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        Dragging = true
        DragStart = input.Position
        StartPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if Dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local Delta = input.Position - DragStart

        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + Delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + Delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = false
    end
end)

print("Sham-hub V.1.0.0 (Beta) Loaded")