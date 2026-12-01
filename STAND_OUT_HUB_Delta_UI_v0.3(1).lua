-- STAND OUT HUB | Delta Android UI Starter
-- Yellow / black mobile-friendly interface.
-- UI starter only: feature switches are placeholders until game mechanics
-- are independently verified. This script does not automate gameplay.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local parentGui = CoreGui

pcall(function()
    if typeof(gethui) == "function" then
        parentGui = gethui()
    end
end)

local old = parentGui:FindFirstChild("StandOutHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "StandOutHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parentGui

local COLORS = {
    Background = Color3.fromRGB(17, 17, 19),
    Panel = Color3.fromRGB(27, 27, 30),
    Panel2 = Color3.fromRGB(36, 36, 39),
    Yellow = Color3.fromRGB(255, 205, 45),
    Text = Color3.fromRGB(245, 245, 245),
    Muted = Color3.fromRGB(160, 160, 165),
    Green = Color3.fromRGB(83, 205, 120)
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local main = make("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 570, 0, 370),
    Position = UDim2.new(0.5, -285, 0.5, -185),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, main)
make("UIStroke", {Color = COLORS.Yellow, Thickness = 1.5, Transparency = 0.15}, main)

local scale = make("UIScale", {Scale = 1}, main)
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    scale.Scale = math.clamp(math.min(viewport.X / 620, viewport.Y / 430), 0.62, 1)
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, top)
make("Frame", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.new(0, 0, 1, -12),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, top)

make("TextLabel", {
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.new(0, 16, 0, 0),
    BackgroundTransparency = 1,
    Text = "STAND OUT HUB",
    TextColor3 = COLORS.Yellow,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local status = make("TextLabel", {
    Size = UDim2.new(0, 100, 1, 0),
    Position = UDim2.new(1, -112, 0, 0),
    BackgroundTransparency = 1,
    Text = "UI STARTER",
    TextColor3 = COLORS.Muted,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Right
}, top)

-- Dragging: touch and mouse.
local dragging, dragStart, startPos = false, nil, nil
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                  startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local close = make("TextButton", {
    Size = UDim2.new(0, 34, 0, 30),
    Position = UDim2.new(1, -42, 0, 9),
    BackgroundColor3 = COLORS.Yellow,
    Text = "×",
    TextColor3 = COLORS.Background,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, top)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, close)
close.Activated:Connect(function() gui:Destroy() end)

local sidebar = make("Frame", {
    Size = UDim2.new(0, 145, 1, -62),
    Position = UDim2.new(0, 10, 0, 54),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, sidebar)

local tabList = make("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, sidebar)
make("UIPadding", {
    PaddingTop = UDim.new(0, 9),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, sidebar)

local content = make("Frame", {
    Size = UDim2.new(1, -175, 1, -62),
    Position = UDim2.new(0, 165, 0, 54),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, content)

local pageTitle = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 34),
    Position = UDim2.new(0, 12, 0, 7),
    BackgroundTransparency = 1,
    Text = "MAIN",
    TextColor3 = COLORS.Yellow,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

local scroll = make("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -52),
    Position = UDim2.new(0, 10, 0, 43),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COLORS.Yellow,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, content)
make("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, scroll)

local pages = {}
local currentTab = nil
local featureStates = {}

local function clearPage()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
end

local function addHeader(text)
    make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 25),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = COLORS.Yellow,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, scroll)
end

local function addToggle(label)
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 42),
        BackgroundColor3 = COLORS.Panel2,
        BorderSizePixel = 0
    }, scroll)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, row)
    make("TextLabel", {
        Size = UDim2.new(1, -75, 1, 0),
        Position = UDim2.new(0, 11, 0, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = COLORS.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local enabled = featureStates[label] == true
    local button = make("TextButton", {
        Size = UDim2.new(0, 48, 0, 25),
        Position = UDim2.new(1, -58, 0.5, -12),
        BackgroundColor3 = enabled and COLORS.Yellow or Color3.fromRGB(75, 75, 80),
        Text = enabled and "ON" or "OFF",
        TextColor3 = enabled and COLORS.Background or COLORS.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        AutoButtonColor = true
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, button)
    button.Activated:Connect(function()
        enabled = not enabled
        featureStates[label] = enabled
        button.Text = enabled and "ON" or "OFF"
        button.BackgroundColor3 = enabled and COLORS.Yellow or Color3.fromRGB(75, 75, 80)
        button.TextColor3 = enabled and COLORS.Background or COLORS.Text
        status.Text = "UI ONLY"
    end)
end

local function addNote(text)
    make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 48),
        BackgroundColor3 = COLORS.Panel2,
        Text = text,
        TextColor3 = COLORS.Muted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextWrapped = true
    }, scroll)
end

pages.Main = function()
    addHeader("PROGRESSION")
    for _, name in ipairs({
        "Auto Tutorial", "Auto Story", "Auto Side Quests",
        "Auto Daily Quests", "Auto Bounty Quests", "Auto Elimination"
    }) do addToggle(name) end
    addHeader("BOSSES & EVENTS")
    for _, name in ipairs({
        "Auto World Boss", "Boss Spawn Notifier", "Auto Collect Boss Drops"
    }) do addToggle(name) end
end

pages.Stand = function()
    addHeader("STAND MANAGEMENT")
    for _, name in ipairs({
        "Stand Inventory Helper", "Stand Rarity Notifier",
        "Desired Stand Reminder", "Stand Ability Reference"
    }) do addToggle(name) end
    addNote("Stand rerolling and automatic stand changes are not connected yet.")
end

pages.Farming = function()
    addHeader("FARMING HELPERS")
    for _, name in ipairs({
        "Item Drop Notifier", "Meteor Spawn Notifier",
        "Quest Reward Reminder", "Collectible Checklist"
    }) do addToggle(name) end
end

pages.Raid = function()
    addHeader("RAID HELPERS")
    for _, name in ipairs({
        "Raid Reminder", "Raid Reward Checklist", "Raid Status Display"
    }) do addToggle(name) end
end

pages.Teleport = function()
    addHeader("LOCATION SHORTCUTS")
    addNote("Teleport destinations will be added only after their in-game locations and supported mechanics are verified.")
end

pages.Settings = function()
    addHeader("INTERFACE")
    addToggle("Show UI Status")
    addNote("Drag the top bar to move the hub. Tap × to close it. Toggle states are visual placeholders and are not saved.")
end

local function openTab(name)
    currentTab = name
    pageTitle.Text = string.upper(name)
    clearPage()
    pages[name]()
    for tabName, button in pairs(tabButtons) do
        button.BackgroundColor3 = tabName == name and COLORS.Yellow or COLORS.Panel2
        button.TextColor3 = tabName == name and COLORS.Background or COLORS.Text
    end
end

tabButtons = {}
local tabNames = {"Main", "Stand", "Farming", "Raid", "Teleport", "Settings"}
for index, name in ipairs(tabNames) do
    local button = make("TextButton", {
        Name = name .. "Tab",
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundColor3 = COLORS.Panel2,
        Text = name,
        TextColor3 = COLORS.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        LayoutOrder = index
    }, sidebar)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)
    tabButtons[name] = button
    button.Activated:Connect(function() openTab(name) end)
end

local footer = make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 20),
    Position = UDim2.new(0, 10, 1, -25),
    BackgroundTransparency = 1,
    Text = "STAND OUT HUB  •  DELTA MOBILE",
    TextColor3 = COLORS.Muted,
    TextSize = 9,
    Font = Enum.Font.GothamBold
}, main)


-- Floating hide/show button. It stays visible while the main hub is hidden.
local mini = make("TextButton", {
    Name = "ShowHubButton",
    Size = UDim2.new(0, 54, 0, 54),
    Position = UDim2.new(0, 18, 0.55, 0),
    BackgroundColor3 = COLORS.Yellow,
    Text = "SO",
    TextColor3 = COLORS.Background,
    TextSize = 17,
    Font = Enum.Font.GothamBlack,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 20,
    AutoButtonColor = true
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, mini)
make("UIStroke", {Color = COLORS.Text, Thickness = 1.5, Transparency = 0.2}, mini)

local function setHubVisible(visible)
    main.Visible = visible
    mini.Visible = not visible
end

-- Add a hide button beside the close button.
local hide = make("TextButton", {
    Name = "HideHubButton",
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -78, 0, 9),
    BackgroundColor3 = COLORS.Panel2,
    Text = "—",
    TextColor3 = COLORS.Yellow,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, top)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, hide)
hide.Activated:Connect(function()
    setHubVisible(false)
end)
mini.Activated:Connect(function()
    setHubVisible(true)
end)

-- Allow the floating button to be repositioned with touch or mouse.
local miniDragging, miniStart, miniPos = false, nil, nil
mini.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        miniDragging = true
        miniStart = input.Position
        miniPos = mini.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                miniDragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if miniDragging and (input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - miniStart
        mini.Position = UDim2.new(miniPos.X.Scale, miniPos.X.Offset + delta.X,
                                  miniPos.Y.Scale, miniPos.Y.Offset + delta.Y)
    end
end)

openTab("Main")
