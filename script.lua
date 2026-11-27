--[[
    REALISTIC SCRIPTS
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local SCREEN_NAME = "RealisticScripts"

local Previous = PlayerGui:FindFirstChild(SCREEN_NAME)
if Previous then
    Previous:Destroy()
end

-- THEME
local Theme = {
    Background = Color3.fromRGB(13, 16, 32),
    Panel = Color3.fromRGB(24, 29, 55),
    Element = Color3.fromRGB(34, 41, 76),
    Blue = Color3.fromRGB(75, 140, 255),
    Purple = Color3.fromRGB(153, 95, 255),
    White = Color3.fromRGB(240, 242, 255),
    Muted = Color3.fromRGB(155, 165, 195),
    Console = Color3.fromRGB(8, 10, 20),
    ConsoleText = Color3.fromRGB(160, 220, 190),
}

-- CONNECTION MANAGEMENT (prevents leaks when the UI is closed)
local Connections = {}

local function Bind(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(Connections, connection)
    return connection
end

local function AddCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    return corner
end

local function IsPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMovement(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

-- ROOT
local Screen = Instance.new("ScreenGui")
Screen.Name = SCREEN_NAME
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.Parent = PlayerGui

-- MAIN WINDOW
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(430, 340)
Main.Position = UDim2.new(0.5, -215, 0.5, -170)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = Screen

AddCorner(Main, 12)

local MainScale = Instance.new("UIScale")
MainScale.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Purple
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Theme.Panel
Header.BorderSizePixel = 0
Header.Parent = Main

AddCorner(Header, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.fromOffset(14, 0)
Title.BackgroundTransparency = 1
Title.Text = "REALISTIC SCRIPTS"
Title.TextColor3 = Theme.White
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.fromOffset(35, 30)
CloseButton.Position = UDim2.new(1, -43, 0, 9)
CloseButton.BackgroundColor3 = Theme.Element
CloseButton.Text = "×"
CloseButton.TextColor3 = Theme.White
CloseButton.TextSize = 22
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = Header

AddCorner(CloseButton, 7)

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.fromOffset(30, 30)
MinimizeButton.Position = UDim2.new(1, -80, 0, 9)
MinimizeButton.BackgroundColor3 = Theme.Element
MinimizeButton.Text = "−"
MinimizeButton.TextColor3 = Theme.White
MinimizeButton.TextSize = 20
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.Parent = Header

AddCorner(MinimizeButton, 7)

-- DRAGGING (mouse + touch, handled through the header only)
do
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    Bind(Header.InputBegan, function(input)
        if IsPointer(input) then
            dragging = true
            dragStart = input.Position
            startPosition = Main.Position

            Bind(input.Changed, function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    Bind(Header.InputChanged, function(input)
        if IsMovement(input) then
            dragInput = input
        end
    end)

    Bind(UserInputService.InputChanged, function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

-- TAB NAVIGATION
local TabBar = Instance.new("Frame")
TabBar.Position = UDim2.fromOffset(10, 57)
TabBar.Size = UDim2.new(1, -20, 0, 36)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Padding = UDim.new(0, 5)
TabLayout.Parent = TabBar

-- CONTENT
local Content = Instance.new("ScrollingFrame")
Content.Position = UDim2.fromOffset(10, 102)
Content.Size = UDim2.new(1, -20, 1, -112)
Content.BackgroundColor3 = Theme.Panel
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = Theme.Purple
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = Main

AddCorner(Content, 9)

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 7)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = Content

local ContentPadding = Instance.new("UIPadding")
ContentPadding.PaddingTop = UDim.new(0, 10)
ContentPadding.PaddingLeft = UDim.new(0, 10)
ContentPadding.PaddingRight = UDim.new(0, 10)
ContentPadding.PaddingBottom = UDim.new(0, 10)
ContentPadding.Parent = Content

-- COMPONENT BUILDERS
local function ClearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
end

local function NewButton(text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 38)
    button.BackgroundColor3 = Theme.Element
    button.Text = text
    button.TextColor3 = Theme.White
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.AutoButtonColor = true
    button.Parent = Content

    AddCorner(button, 7)

    if callback then
        button.MouseButton1Click:Connect(function()
            callback(button)
        end)
    end

    return button
end

local function NewLabel(text, height)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, height or 38)
    label.BackgroundColor3 = Theme.Element
    label.Text = "  " .. text
    label.TextColor3 = Theme.Muted
    label.TextSize = 12
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Parent = Content

    AddCorner(label, 7)

    return label
end

local function NewToggle(name, default, callback)
    local state = default or false

    local function refresh(button)
        button.Text = name .. (state and " : ON" or " : OFF")
        button.BackgroundColor3 = state and Theme.Purple or Theme.Element
    end

    local button = NewButton(name, function(b)
        state = not state
        refresh(b)
        if callback then callback(state) end
    end)

    refresh(button)

    return function()
        return state
    end
end

-- Only one slider can be dragged at a time, so we share a single input listener.
local activeSliderUpdate = nil

Bind(UserInputService.InputChanged, function(input)
    if activeSliderUpdate and IsMovement(input) then
        activeSliderUpdate(input.Position.X)
    end
end)

Bind(UserInputService.InputEnded, function(input)
    if IsPointer(input) then
        activeSliderUpdate = nil
    end
end)

local function NewSlider(name, minimum, maximum, default, callback)
    local value = default or minimum

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 62)
    container.BackgroundColor3 = Theme.Element
    container.Parent = Content

    AddCorner(container, 7)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 25)
    label.Position = UDim2.fromOffset(10, 2)
    label.BackgroundTransparency = 1
    label.TextColor3 = Theme.White
    label.TextSize = 13
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local bar = Instance.new("Frame")
    bar.Position = UDim2.fromOffset(10, 37)
    bar.Size = UDim2.new(1, -20, 0, 8)
    bar.BackgroundColor3 = Theme.Background
    bar.BorderSizePixel = 0
    bar.Parent = container

    AddCorner(bar, 4)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Purple
    fill.BorderSizePixel = 0
    fill.Parent = bar

    AddCorner(fill, 4)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Theme.White
    knob.BorderSizePixel = 0
    knob.Parent = bar

    AddCorner(knob, 9)

    -- Invisible hitbox covering the whole slider row for easy touch targeting
    local hitbox = Instance.new("TextButton")
    hitbox.Size = UDim2.fromScale(1, 1)
    hitbox.BackgroundTransparency = 1
    hitbox.Text = ""
    hitbox.ZIndex = container.ZIndex + 1
    hitbox.Parent = container

    local function render(percent)
        label.Text = string.format("%s: %d", name, value)
        fill.Size = UDim2.new(percent, 0, 1, 0)
        knob.Position = UDim2.new(percent, 0, 0.5, 0)
    end

    local function setValue(newValue, silent)
        value = math.clamp(math.round(newValue), minimum, maximum)
        local percent = (value - minimum) / math.max(maximum - minimum, 1)
        render(percent)
        if not silent and callback then callback(value) end
    end

    local function updateFromX(x)
        local percent = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        setValue(minimum + (maximum - minimum) * percent)
    end

    hitbox.InputBegan:Connect(function(input)
        if IsPointer(input) then
            activeSliderUpdate = updateFromX
            updateFromX(input.Position.X)
        end
    end)

    setValue(value, true)

    return function()
        return value
    end, setValue
end

-- CONSOLE STATE
local LogLines = {}
local MAX_LOG_LINES = 40
local ConsoleOutput = nil

local function Log(message)
    table.insert(LogLines, string.format("[%.1f] %s", os.clock(), message))
    while #LogLines > MAX_LOG_LINES do
        table.remove(LogLines, 1)
    end

    if ConsoleOutput and ConsoleOutput.Parent then
        ConsoleOutput.Text = table.concat(LogLines, "\n")
    end
end

-- PERFORMANCE STATE
local PerfLabels = nil
local frameCount = 0
local perfElapsed = 0

Bind(RunService.Heartbeat, function(dt)
    frameCount += 1
    perfElapsed += dt

    if perfElapsed < 0.5 then return end

    local fps = math.floor(frameCount / perfElapsed + 0.5)
    frameCount = 0
    perfElapsed = 0

    if not (PerfLabels and PerfLabels.fps and PerfLabels.fps.Parent) then return end

    PerfLabels.fps.Text = "  FPS: " .. fps

    local pingText = "  PING: N/A"
    local ok, ping = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and ping then
        pingText = string.format("  PING: %d ms", math.floor(ping))
    end
    PerfLabels.ping.Text = pingText

    local memOk, mem = pcall(function()
        return Stats:GetTotalMemoryUsageMb()
    end)
    if memOk and mem then
        PerfLabels.memory.Text = string.format("  MEMORY: %.1f MB", mem)
    end
end)

-- TABS
local TabDefinitions = {
    {Name = "HOME"},
    {Name = "PERFORMANCE"},
    {Name = "CONSOLE"},
    {Name = "SETTINGS"},
}

local TabButtons = {}
local CurrentTab = nil

local SelectTab

local function BuildHome()
    NewLabel("Mobile UI Framework v1.1\nDrag the header to move this window.", 52)
    NewButton("SHOW LOG MESSAGE", function()
        Log("Button pressed on HOME tab.")
    end)
    NewButton("OPEN CONSOLE", function()
        SelectTab("CONSOLE")
    end)
end

local function BuildPerformance()
    PerfLabels = {
        fps = NewLabel("  FPS: Calculating..."),
        ping = NewLabel("  PING: Calculating..."),
        memory = NewLabel("  MEMORY: Calculating..."),
    }
end

local function BuildConsole()
    ConsoleOutput = Instance.new("TextLabel")
    ConsoleOutput.Size = UDim2.new(1, 0, 0, 190)
    ConsoleOutput.BackgroundColor3 = Theme.Console
    ConsoleOutput.TextColor3 = Theme.ConsoleText
    ConsoleOutput.TextSize = 12
    ConsoleOutput.Font = Enum.Font.Code
    ConsoleOutput.TextXAlignment = Enum.TextXAlignment.Left
    ConsoleOutput.TextYAlignment = Enum.TextYAlignment.Top
    ConsoleOutput.TextWrapped = true
    ConsoleOutput.Parent = Content

    AddCorner(ConsoleOutput, 7)

    ConsoleOutput.Text = table.concat(LogLines, "\n")

    NewButton("CLEAR CONSOLE", function()
        table.clear(LogLines)
        Log("Console cleared.")
    end)
end

local function BuildSettings()
    NewSlider("UI Scale", 60, 120, 100, function(v)
        MainScale.Scale = v / 100
    end)

    NewToggle("SHOW CONSOLE TAB HINT", true, function(state)
        Log("Console hint " .. (state and "enabled" or "disabled") .. ".")
    end)

    NewButton("RESET WINDOW POSITION", function()
        Main.Position = UDim2.new(0.5, -215, 0.5, -170)
        Log("Window position reset.")
    end)

    NewLabel("Theme: Blue / Purple\nTarget: Mobile and Desktop", 52)
end

local TabBuilders = {
    HOME = BuildHome,
    PERFORMANCE = BuildPerformance,
    CONSOLE = BuildConsole,
    SETTINGS = BuildSettings,
}

local function SetTabHighlight(activeName)
    for name, button in pairs(TabButtons) do
        button.BackgroundColor3 = (name == activeName) and Theme.Purple or Theme.Element
    end
end

SelectTab = function(name)
    CurrentTab = name
    PerfLabels = nil
    ConsoleOutput = nil

    ClearContent()
    SetTabHighlight(name)

    local builder = TabBuilders[name]
    if builder then
        builder()
    end
end

for index, tab in ipairs(TabDefinitions) do
    local button = Instance.new("TextButton")
    button.LayoutOrder = index
    button.Size = UDim2.new(1 / #TabDefinitions, -4, 1, 0)
    button.BackgroundColor3 = Theme.Element
    button.Text = tab.Name
    button.TextColor3 = Theme.White
    button.TextSize = 10
    button.Font = Enum.Font.GothamBold
    button.Parent = TabBar

    AddCorner(button, 7)

    TabButtons[tab.Name] = button

    button.MouseButton1Click:Connect(function()
        SelectTab(tab.Name)
    end)
end

-- MINIMIZE / REOPEN
local FloatingButton = Instance.new("TextButton")
FloatingButton.Size = UDim2.fromOffset(125, 42)
FloatingButton.Position = UDim2.new(0, 15, 0.5, 0)
FloatingButton.BackgroundColor3 = Theme.Panel
FloatingButton.Text = "REALISTIC SCRIPTS"
FloatingButton.TextColor3 = Theme.White
FloatingButton.TextSize = 11
FloatingButton.Font = Enum.Font.GothamBold
FloatingButton.Visible = false
FloatingButton.Parent = Screen

AddCorner(FloatingButton, 9)

MinimizeButton.MouseButton1Click:Connect(function()
    Main.Visible = false
    FloatingButton.Visible = true
end)

FloatingButton.MouseButton1Click:Connect(function()
    Main.Visible = true
    FloatingButton.Visible = false
end)

CloseButton.MouseButton1Click:Connect(function()
    for _, connection in ipairs(Connections) do
        connection:Disconnect()
    end
    table.clear(Connections)
    Screen:Destroy()
end)

-- INITIALIZE
SelectTab("HOME")
Log("Ready.")

print("[REALISTIC SCRIPTS] Loaded successfully.")
