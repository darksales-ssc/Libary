--[[
    DARKSALES ULTRA V5 – Glassmorphic Glow Edition
    Features: Tabs, Buttons, Toggles, Sliders (with input), Dropdowns (multi-select), Keybinds,
    Color Picker, Notes, Progress Bars, Notifications, Minimize, Config Save/Load, Theme Switcher,
    Search Bar, Tooltips, Live Preview, Watermark, FPS, Info Tab
    Fully mobile-compatible (touch drag + input)
]]

local DARKSALES = {
    Flags = {},
    ConfigPath = "DARKSALES_Config.json",
    Theme = {
        Accent = Color3.fromRGB(0, 180, 255),
        Glow = Color3.fromRGB(0, 100, 255),
        Background = Color3.fromRGB(8, 8, 12),
        Glass = 0.2,
        CornerRadius = 14,
        GlowIntensity = 0.7,
        TextColor = Color3.fromRGB(255, 255, 255),
        SubTextColor = Color3.fromRGB(180, 180, 200)
    },
    Themes = {
        Dark = { Accent = Color3.fromRGB(0, 180, 255), Glow = Color3.fromRGB(0, 100, 255), Background = Color3.fromRGB(8, 8, 12) },
        Red = { Accent = Color3.fromRGB(255, 50, 50), Glow = Color3.fromRGB(180, 0, 0), Background = Color3.fromRGB(18, 6, 6) },
        Blue = { Accent = Color3.fromRGB(50, 150, 255), Glow = Color3.fromRGB(0, 80, 200), Background = Color3.fromRGB(6, 10, 20) },
        Green = { Accent = Color3.fromRGB(50, 255, 100), Glow = Color3.fromRGB(0, 180, 50), Background = Color3.fromRGB(6, 18, 6) },
        Purple = { Accent = Color3.fromRGB(200, 80, 255), Glow = Color3.fromRGB(130, 0, 200), Background = Color3.fromRGB(14, 6, 20) }
    },
    Watermark = "DARKSALES ULTRA",
    Owner = "DARKSALES",
    Discord = "https://discord.gg/fS5Ecesksq",
    Notifications = {},
    CurrentTheme = "Dark"
}

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

-- ========== UTILITY ==========
local function Tween(obj, time, goal)
    local info = TweenInfo.new(time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local tween = TweenService:Create(obj, info, goal)
    tween:Play()
    return tween
end

local function CreateGlow(parent, size, color, transparency)
    local glow = Instance.new("Frame")
    glow.Size = size
    glow.Position = UDim2.new(0.5, -size.X.Offset/2, 0.5, -size.Y.Offset/2)
    glow.BackgroundColor3 = color
    glow.BackgroundTransparency = transparency or 0.7
    glow.BorderSizePixel = 0
    glow.Parent = parent
    Instance.new("UICorner", glow).CornerRadius = UDim.new(1, 0)
    return glow
end

local function createGalaxy(parent)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1
    container.ClipsDescendants = true
    container.ZIndex = 0
    container.Parent = parent
    for i = 1, 80 do
        local star = Instance.new("Frame")
        local s = math.random(1, 3)
        star.Size = UDim2.new(0, s, 0, s)
        star.Position = UDim2.new(math.random(), 0, math.random(), 0)
        star.BackgroundColor3 = Color3.new(1, 1, 1)
        star.BackgroundTransparency = math.random(0.3, 0.9)
        star.BorderSizePixel = 0
        star.Parent = container
        task.spawn(function()
            while true do
                task.wait(math.random(2, 7))
                Tween(star, 1.5, {BackgroundTransparency = 1})
                task.wait(1)
                Tween(star, 1.5, {BackgroundTransparency = math.random(0.3, 0.9)})
            end
        end)
    end
end

-- ========== NOTIFICATION SYSTEM ==========
function DARKSALES:Notify(text, duration, color)
    duration = duration or 2.5
    color = color or self.Theme.Accent
    table.insert(self.Notifications, {text = text, duration = duration, color = color})
    if #self.Notifications > 5 then table.remove(self.Notifications, 1) end
end

function DARKSALES:DrawNotifications(screenGui)
    local y = 20
    for i, notif in ipairs(self.Notifications) do
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 320, 0, 40)
        frame.Position = UDim2.new(0.5, -160, 0, y)
        frame.BackgroundColor3 = self.Theme.Background
        frame.BackgroundTransparency = 0.15
        frame.Parent = screenGui
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
        local stroke = Instance.new("UIStroke", frame)
        stroke.Color = notif.color or self.Theme.Accent
        stroke.Thickness = 1.5
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -20, 1, 0)
        label.Position = UDim2.new(0, 10, 0, 0)
        label.Text = notif.text
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextSize = 13
        label.Font = Enum.Font.Gotham
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.BackgroundTransparency = 1
        label.Parent = frame
        Tween(frame, 0.3, {Position = UDim2.new(0.5, -160, 0, y + 10)})
        task.wait(0.1)
        y = y + 50
        task.spawn(function()
            task.wait(notif.duration)
            Tween(frame, 0.3, {Position = UDim2.new(0.5, -160, 0, y + 20), BackgroundTransparency = 1})
            task.wait(0.3)
            frame:Destroy()
        end)
    end
end

-- ========== CONFIG SYSTEM ==========
function DARKSALES:SaveConfig()
    local data = {
        Flags = self.Flags,
        Theme = self.CurrentTheme
    }
    local json = HttpService:JSONEncode(data)
    if writefile then
        writefile(self.ConfigPath, json)
        self:Notify("Config saved!")
    else
        -- Fallback: store in a Global variable
        _G.DARKSALES_CONFIG = json
        self:Notify("Config saved to memory (writefile not available)")
    end
end

function DARKSALES:LoadConfig()
    local success, data
    if readfile then
        success, data = pcall(readfile, self.ConfigPath)
    else
        data = _G.DARKSALES_CONFIG
        success = data ~= nil
    end
    if success and data then
        local decoded = HttpService:JSONDecode(data)
        for k, v in pairs(decoded.Flags or {}) do
            self.Flags[k] = v
        end
        if decoded.Theme then
            self.CurrentTheme = decoded.Theme
            self:ApplyTheme(decoded.Theme)
        end
        self:Notify("Config loaded!")
        return true
    end
    return false
end

function DARKSALES:ApplyTheme(name)
    local theme = self.Themes[name]
    if not theme then return end
    self.Theme.Accent = theme.Accent
    self.Theme.Glow = theme.Glow
    self.Theme.Background = theme.Background
    self.CurrentTheme = name
end

-- ========== WINDOW ==========
function DARKSALES:CreateWindow(config)
    local Name = config.Name or "DARKSALES ULTRA"
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "DARKSALES_V5"
    ScreenGui.Parent = (RunService:IsStudio() and Players.LocalPlayer:WaitForChild("PlayerGui")) or CoreGui
    ScreenGui.ResetOnSpawn = false

    -- Floating Toggle (bigger)
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 56, 0, 56)
    ToggleBtn.Position = UDim2.new(0, 20, 0.5, -28)
    ToggleBtn.BackgroundColor3 = self.Theme.Background
    ToggleBtn.BackgroundTransparency = 0.1
    ToggleBtn.Text = "DS"
    ToggleBtn.TextColor3 = self.Theme.Accent
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.TextSize = 18
    ToggleBtn.Visible = false
    ToggleBtn.Parent = ScreenGui
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)
    local toggleStroke = Instance.new("UIStroke", ToggleBtn)
    toggleStroke.Color = self.Theme.Accent
    toggleStroke.Thickness = 2
    CreateGlow(ToggleBtn, UDim2.new(0, 80, 0, 80), self.Theme.Glow, 0.5)

    -- Main Window – bigger & glassier
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 650, 0, 500)
    Main.Position = UDim2.new(0.5, -325, 0.5, -250)
    Main.BackgroundColor3 = self.Theme.Background
    Main.BackgroundTransparency = self.Theme.Glass
    Main.ClipsDescendants = true
    Main.Parent = ScreenGui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, self.Theme.CornerRadius)
    local mainStroke = Instance.new("UIStroke", Main)
    mainStroke.Color = Color3.new(1, 1, 1)
    mainStroke.Transparency = 0.6
    mainStroke.Thickness = 1.5
    -- Outer glow
    local outerGlow = Instance.new("Frame")
    outerGlow.Size = UDim2.new(1, 30, 1, 30)
    outerGlow.Position = UDim2.new(0.5, -15, 0.5, -15)
    outerGlow.BackgroundColor3 = self.Theme.Glow
    outerGlow.BackgroundTransparency = 0.85
    outerGlow.BorderSizePixel = 0
    outerGlow.ZIndex = -1
    outerGlow.Parent = Main
    Instance.new("UICorner", outerGlow).CornerRadius = UDim.new(0, self.Theme.CornerRadius + 5)

    createGalaxy(Main)

    -- Watermark (top-right)
    local watermark = Instance.new("TextLabel")
    watermark.Size = UDim2.new(0, 250, 0, 22)
    watermark.Position = UDim2.new(1, -260, 0, 8)
    watermark.Text = self.Watermark .. " • " .. self.Owner
    watermark.TextColor3 = Color3.new(1, 1, 1)
    watermark.TextSize = 12
    watermark.Font = Enum.Font.Gotham
    watermark.TextXAlignment = Enum.TextXAlignment.Right
    watermark.BackgroundTransparency = 1
    watermark.Parent = Main

    -- FPS counter (top-left)
    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(0, 80, 0, 22)
    fpsLabel.Position = UDim2.new(0, 10, 0, 8)
    fpsLabel.Text = "FPS: 0"
    fpsLabel.TextColor3 = Color3.new(0.8, 1, 0.8)
    fpsLabel.TextSize = 12
    fpsLabel.Font = Enum.Font.Gotham
    fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.Parent = Main
    task.spawn(function()
        local frames = 0
        local lastTime = tick()
        RunService.RenderStepped:Connect(function()
            frames = frames + 1
            if tick() - lastTime >= 1 then
                fpsLabel.Text = "⚡ " .. frames .. " FPS"
                frames = 0
                lastTime = tick()
            end
        end)
    end)

    -- Header (draggable)
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 44)
    Header.BackgroundTransparency = 1
    Header.Parent = Main
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -150, 1, 0)
    Title.Position = UDim2.new(0, 15, 0, 0)
    Title.Text = Name
    Title.TextColor3 = Color3.new(1, 1, 1)
    Title.TextSize = 18
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.BackgroundTransparency = 1
    Title.Parent = Header

    -- Minimize
    local MinimizeBtn = Instance.new("TextButton")
    MinimizeBtn.Size = UDim2.new(0, 32, 0, 32)
    MinimizeBtn.Position = UDim2.new(1, -85, 0.5, -16)
    MinimizeBtn.Text = "—"
    MinimizeBtn.TextColor3 = Color3.new(1, 1, 1)
    MinimizeBtn.TextSize = 20
    MinimizeBtn.BackgroundTransparency = 1
    MinimizeBtn.Parent = Header
    local minimized = false
    MinimizeBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            Tween(Main, 0.3, {Size = UDim2.new(0, 650, 0, 44)})
        else
            Tween(Main, 0.3, {Size = UDim2.new(0, 650, 0, 500)})
        end
    end)

    -- Close
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 35, 0, 35)
    CloseBtn.Position = UDim2.new(1, -45, 0.5, -17.5)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.new(1, 0.4, 0.4)
    CloseBtn.TextSize = 22
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Parent = Header
    CloseBtn.MouseButton1Click:Connect(function()
        Tween(Main, 0.4, {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1})
        task.wait(0.4)
        Main.Visible = false
        ToggleBtn.Visible = true
    end)

    ToggleBtn.MouseButton1Click:Connect(function()
        Main.Visible = true
        ToggleBtn.Visible = false
        Tween(Main, 0.4, {Size = UDim2.new(0, 650, 0, 500), BackgroundTransparency = self.Theme.Glass})
    end)

    -- Search Bar
    local SearchBar = Instance.new("TextBox")
    SearchBar.Size = UDim2.new(0, 200, 0, 30)
    SearchBar.Position = UDim2.new(0, 165, 0, 8)
    SearchBar.PlaceholderText = "🔍 Search features..."
    SearchBar.Text = ""
    SearchBar.TextColor3 = Color3.new(1, 1, 1)
    SearchBar.BackgroundColor3 = Color3.new(0.1, 0.1, 0.15)
    SearchBar.BackgroundTransparency = 0.3
    SearchBar.Font = Enum.Font.Gotham
    SearchBar.TextSize = 13
    SearchBar.Parent = Main
    Instance.new("UICorner", SearchBar).CornerRadius = UDim.new(0, 8)

    -- Sidebar (wider)
    local Sidebar = Instance.new("ScrollingFrame")
    Sidebar.Size = UDim2.new(0, 160, 1, -55)
    Sidebar.Position = UDim2.new(0, 10, 0, 48)
    Sidebar.BackgroundTransparency = 1
    Sidebar.ScrollBarThickness = 0
    Sidebar.Parent = Main
    local SidebarList = Instance.new("UIListLayout", Sidebar)
    SidebarList.Padding = UDim.new(0, 6)

    -- Content
    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, -190, 1, -65)
    Content.Position = UDim2.new(0, 175, 0, 48)
    Content.BackgroundTransparency = 1
    Content.Parent = Main

    -- ========== DRAG LOGIC ==========
    local dragging, dragStart, startPos, currentInput = false
    local function getPos(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            return input.Position
        elseif input.UserInputType == Enum.UserInputType.Touch then
            return input.Position
        end
        return nil
    end
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = getPos(input)
            startPos = Main.Position
        end
    end)
    Header.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            currentInput = input
        end
    end)
    RunService.RenderStepped:Connect(function()
        if dragging and currentInput and dragStart then
            local delta = getPos(currentInput) - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- ========== NOTIFICATION LOOP ==========
    task.spawn(function()
        while Main and Main.Parent do
            self:DrawNotifications(ScreenGui)
            task.wait(0.5)
        end
    end)

    local window = {}

    -- ========== INFO TAB ==========
    function window:CreateInfoTab()
        local tab = self:CreateTab("ℹ️ INFO")
        tab:CreateButton({Name = "👑 Owner: " .. self.Owner, Callback = function() end})
        tab:CreateButton({Name = "💬 Discord: " .. self.Discord, Callback = function()
            if setclipboard then setclipboard(self.Discord) end
            self:Notify("Discord copied!")
        end})
        tab:CreateButton({Name = "📦 Version: 5.0 ULTRA", Callback = function() end})
        tab:CreateButton({Name = "✨ Built by DARKSALES TEAM", Callback = function() end})
        -- Theme switcher
        tab:CreateDropdown({
            Name = "🎨 Theme",
            Options = {"Dark", "Red", "Blue", "Green", "Purple"},
            CurrentValue = self.CurrentTheme,
            Callback = function(val)
                self:ApplyTheme(val)
                self:Notify("Theme: " .. val)
            end
        })
        -- Config buttons
        tab:CreateButton({Name = "💾 Save Config", Callback = function() self:SaveConfig() end})
        tab:CreateButton({Name = "📂 Load Config", Callback = function() self:LoadConfig() end})
        tab:CreateNote({Name = "Join our Discord for updates & keys!\n" .. self.Discord})
        return tab
    end

    -- ========== CREATE TAB ==========
    function window:CreateTab(name)
        local TabButton = Instance.new("TextButton")
        TabButton.Size = UDim2.new(1, 0, 0, 36)
        TabButton.Text = name
        TabButton.TextColor3 = Color3.new(0.6, 0.6, 0.6)
        TabButton.BackgroundColor3 = Color3.new(1, 1, 1)
        TabButton.BackgroundTransparency = 0.97
        TabButton.Font = Enum.Font.Gotham
        TabButton.TextSize = 14
        TabButton.Parent = Sidebar
        Instance.new("UICorner", TabButton).CornerRadius = UDim.new(0, 8)

        local Page = Instance.new("ScrollingFrame")
        Page.Size = UDim2.new(1, 0, 1, 0)
        Page.BackgroundTransparency = 1
        Page.Visible = false
        Page.ScrollBarThickness = 4
        Page.ScrollBarImageColor3 = self.Theme.Accent
        Page.Parent = Content
        local PageList = Instance.new("UIListLayout", Page)
        PageList.Padding = UDim.new(0, 8)

        TabButton.MouseButton1Click:Connect(function()
            for _, p in pairs(Content:GetChildren()) do
                if p:IsA("ScrollingFrame") then p.Visible = false end
            end
            for _, b in pairs(Sidebar:GetChildren()) do
                if b:IsA("TextButton") then
                    Tween(b, 0.2, {TextColor3 = Color3.new(0.6, 0.6, 0.6), BackgroundTransparency = 0.97})
                end
            end
            Page.Visible = true
            Tween(TabButton, 0.2, {TextColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9})
        end)

        local tab = {}

        -- ===== BUTTON =====
        function tab:CreateButton(config)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 38)
            btn.Text = config.Name
            btn.BackgroundColor3 = Color3.new(1, 1, 1)
            btn.BackgroundTransparency = 0.95
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 13
            btn.Parent = Page
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
            btn.MouseButton1Click:Connect(config.Callback)
            btn.MouseEnter:Connect(function()
                Tween(btn, 0.15, {BackgroundTransparency = 0.8})
            end)
            btn.MouseLeave:Connect(function()
                Tween(btn, 0.15, {BackgroundTransparency = 0.95})
            end)
            return btn
        end

        -- ===== TOGGLE =====
        function tab:CreateToggle(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -10, 0, 40)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -70, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.Text = config.Name
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local toggle = Instance.new("TextButton")
            toggle.Size = UDim2.new(0, 44, 0, 24)
            toggle.Position = UDim2.new(1, -54, 0.5, -12)
            toggle.Text = ""
            toggle.BackgroundColor3 = config.CurrentValue and self.Theme.Accent or Color3.fromRGB(50, 50, 50)
            toggle.Parent = frame
            Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

            local enabled = config.CurrentValue
            toggle.MouseButton1Click:Connect(function()
                enabled = not enabled
                Tween(toggle, 0.2, {BackgroundColor3 = enabled and self.Theme.Accent or Color3.fromRGB(50, 50, 50)})
                config.Callback(enabled)
                self.Flags[config.Name] = enabled
            end)
        end

        -- ===== SLIDER WITH INPUT =====
        function tab:CreateSlider(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -10, 0, 65)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.7, -20, 0, 22)
            label.Position = UDim2.new(0, 12, 0, 2)
            label.Text = config.Name .. ": " .. config.CurrentValue
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 12
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            -- Input box for exact value
            local inputBox = Instance.new("TextBox")
            inputBox.Size = UDim2.new(0, 50, 0, 24)
            inputBox.Position = UDim2.new(0.75, -10, 0, 0)
            inputBox.Text = tostring(config.CurrentValue)
            inputBox.TextColor3 = Color3.new(1, 1, 1)
            inputBox.BackgroundColor3 = Color3.new(0.1, 0.1, 0.15)
            inputBox.BackgroundTransparency = 0.4
            inputBox.Font = Enum.Font.Gotham
            inputBox.TextSize = 13
            inputBox.Parent = frame
            Instance.new("UICorner", inputBox).CornerRadius = UDim.new(0, 6)
            inputBox.FocusLost:Connect(function()
                local val = tonumber(inputBox.Text)
                if val then
                    val = math.clamp(val, config.Range[1], config.Range[2])
                    config.Callback(val)
                    label.Text = config.Name .. ": " .. val
                    inputBox.Text = tostring(val)
                end
            end)

            local sliderBg = Instance.new("Frame")
            sliderBg.Size = UDim2.new(0.75, -20, 0, 6)
            sliderBg.Position = UDim2.new(0, 12, 0, 38)
            sliderBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            sliderBg.Parent = frame
            Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(1, 0)

            local sliderFill = Instance.new("Frame")
            sliderFill.Size = UDim2.new((config.CurrentValue - config.Range[1]) / (config.Range[2] - config.Range[1]), 0, 1, 0)
            sliderFill.BackgroundColor3 = self.Theme.Accent
            sliderFill.Parent = sliderBg
            Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

            local draggingSlider = false
            local function updateSlider(input)
                local pos = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
                local val = math.floor(config.Range[1] + (config.Range[2] - config.Range[1]) * pos)
                sliderFill.Size = UDim2.new(pos, 0, 1, 0)
                label.Text = config.Name .. ": " .. val
                inputBox.Text = tostring(val)
                config.Callback(val)
                self.Flags[config.Name] = val
            end
            sliderBg.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    draggingSlider = true
                    updateSlider(input)
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    updateSlider(input)
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    draggingSlider = false
                end
            end)
        end

        -- ===== DROPDOWN (Multi-Select) =====
        function tab:CreateDropdown(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -10, 0, 40)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.7, -20, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.Text = config.Name .. ": " .. (config.CurrentValue or config.Options[1])
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local dropBtn = Instance.new("TextButton")
            dropBtn.Size = UDim2.new(0, 30, 0, 30)
            dropBtn.Position = UDim2.new(1, -40, 0.5, -15)
            dropBtn.Text = "▼"
            dropBtn.TextColor3 = self.Theme.Accent
            dropBtn.BackgroundTransparency = 1
            dropBtn.Font = Enum.Font.Gotham
            dropBtn.TextSize = 18
            dropBtn.Parent = frame

            local expanded = false
            local optionFrame = Instance.new("Frame")
            optionFrame.Size = UDim2.new(1, -10, 0, 0)
            optionFrame.Position = UDim2.new(0, 0, 0, 42)
            optionFrame.BackgroundTransparency = 0.98
            optionFrame.BackgroundColor3 = Color3.new(0.08, 0.08, 0.12)
            optionFrame.ClipsDescendants = true
            optionFrame.Parent = Page
            Instance.new("UICorner", optionFrame).CornerRadius = UDim.new(0, 8)

            local optList = Instance.new("UIListLayout", optionFrame)
            optList.Padding = UDim.new(0, 4)

            local selected = config.CurrentValue or config.Options[1]
            local multiSelect = config.MultiSelect or false
            local selectedOptions = {}

            for _, opt in pairs(config.Options) do
                local optBtn = Instance.new("TextButton")
                optBtn.Size = UDim2.new(1, 0, 0, 30)
                optBtn.Text = opt
                optBtn.TextColor3 = Color3.new(1, 1, 1)
                optBtn.BackgroundTransparency = 0.95
                optBtn.Font = Enum.Font.Gotham
                optBtn.TextSize = 12
                optBtn.Parent = optionFrame
                Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 4)
                optBtn.MouseButton1Click:Connect(function()
                    if multiSelect then
                        local idx = table.find(selectedOptions, opt)
                        if idx then
                            table.remove(selectedOptions, idx)
                            optBtn.TextColor3 = Color3.new(1, 1, 1)
                        else
                            table.insert(selectedOptions, opt)
                            optBtn.TextColor3 = self.Theme.Accent
                        end
                        label.Text = config.Name .. ": " .. table.concat(selectedOptions, ", ")
                        config.Callback(selectedOptions)
                    else
                        selected = opt
                        label.Text = config.Name .. ": " .. opt
                        config.Callback(opt)
                        Tween(optionFrame, 0.3, {Size = UDim2.new(1, -10, 0, 0)})
                        expanded = false
                        self.Flags[config.Name] = opt
                    end
                end)
            end            dropBtn.MouseButton1Click:Connect(function()
                expanded = not expanded
                local height = #config.Options * 32 + 10
                Tween(optionFrame, 0.3, {Size = UDim2.new(1, -10, 0, expanded and height or 0)})
            end)
        end

        -- ===== KEYBIND =====
        function tab:CreateKeybind(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -10, 0, 40)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.6, -20, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.Text = config.Name .. ": [" .. (config.CurrentKey or "None") .. "]"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local bindBtn = Instance.new("TextButton")
            bindBtn.Size = UDim2.new(0, 70, 0, 30)
            bindBtn.Position = UDim2.new(1, -80, 0.5, -15)
            bindBtn.Text = "Bind"
            bindBtn.TextColor3 = Color3.new(1, 1, 1)
            bindBtn.BackgroundColor3 = self.Theme.Accent
            bindBtn.BackgroundTransparency = 0.2
            bindBtn.Font = Enum.Font.Gotham
            bindBtn.TextSize = 12
            bindBtn.Parent = frame
            Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 6)

            local listening = false
            bindBtn.MouseButton1Click:Connect(function()
                listening = true
                bindBtn.Text = "Press key..."
                bindBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
            end)

            UserInputService.InputBegan:Connect(function(input)
                if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                    local key = input.KeyCode.Name
                    label.Text = config.Name .. ": [" .. key .. "]"
                    config.Callback(key)
                    self.Flags[config.Name] = key
                    listening = false
                    bindBtn.Text = "Bind"
                    bindBtn.BackgroundColor3 = self.Theme.Accent
                end
            end)
        end

        -- ===== COLOR PICKER =====
        function tab:CreateColorPicker(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -10, 0, 50)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.5, -20, 1, 0)
            label.Position = UDim2.new(0, 12, 0, 0)
            label.Text = config.Name
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 13
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local colorBtn = Instance.new("TextButton")
            colorBtn.Size = UDim2.new(0, 60, 0, 34)
            colorBtn.Position = UDim2.new(1, -70, 0.5, -17)
            colorBtn.BackgroundColor3 = config.Default or Color3.new(1, 0, 0)
            colorBtn.Parent = frame
            Instance.new("UICorner", colorBtn).CornerRadius = UDim.new(0, 8)
            CreateGlow(colorBtn, UDim2.new(0, 80, 0, 80), self.Theme.Glow, 0.6)

            local expanded = false
            local pickerFrame = Instance.new("Frame")
            pickerFrame.Size = UDim2.new(1, -10, 0, 0)
            pickerFrame.Position = UDim2.new(0, 0, 0, 52)
            pickerFrame.BackgroundTransparency = 0.98
            pickerFrame.BackgroundColor3 = Color3.new(0.08, 0.08, 0.12)
            pickerFrame.ClipsDescendants = true
            pickerFrame.Parent = Page
            Instance.new("UICorner", pickerFrame).CornerRadius = UDim.new(0, 8)

            local function updateColor(r, g, b)
                colorBtn.BackgroundColor3 = Color3.new(r, g, b)
                config.Callback(Color3.new(r, g, b))
                self.Flags[config.Name] = {r, g, b}
            end

            local rVal, gVal, bVal = 1, 0, 0
            for i, val in ipairs({"R", "G", "B"}) do
                local sliderBg = Instance.new("Frame")
                sliderBg.Size = UDim2.new(1, -40, 0, 6)
                sliderBg.Position = UDim2.new(0, 20, 0, 10 + (i-1) * 28)
                sliderBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                sliderBg.Parent = pickerFrame
                Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(1, 0)

                local sliderFill = Instance.new("Frame")
                sliderFill.Size = UDim2.new(0.5, 0, 1, 0)
                sliderFill.BackgroundColor3 = Color3.new(val == "R" and 1 or 0, val == "G" and 1 or 0, val == "B" and 1 or 0)
                sliderFill.Parent = sliderBg
                Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

                local drag = false
                sliderBg.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        drag = true
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        local pos = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
                        sliderFill.Size = UDim2.new(pos, 0, 1, 0)
                        if val == "R" then rVal = pos
                        elseif val == "G" then gVal = pos
                        else bVal = pos end
                        updateColor(rVal, gVal, bVal)
                    end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        drag = false
                    end
                end)
            end

            colorBtn.MouseButton1Click:Connect(function()
                expanded = not expanded
                Tween(pickerFrame, 0.3, {Size = UDim2.new(1, -10, 0, expanded and 100 or 0)})
            end)
        end

        -- ===== PROGRESS BAR =====
        function tab:CreateProgress(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -10, 0, 40)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -20, 0, 20)
            label.Position = UDim2.new(0, 12, 0, 2)
            label.Text = config.Name .. ": " .. math.floor(config.CurrentValue * 100) .. "%"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 12
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local barBg = Instance.new("Frame")
            barBg.Size = UDim2.new(1, -24, 0, 10)
            barBg.Position = UDim2.new(0, 12, 0, 24)
            barBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            barBg.Parent = frame
            Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

            local barFill = Instance.new("Frame")
            barFill.Size = UDim2.new(config.CurrentValue, 0, 1, 0)
            barFill.BackgroundColor3 = self.Theme.Accent
            barFill.Parent = barBg
            Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)
        end

        -- ===== NOTE =====
        function tab:CreateNote(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -10, 0, 50)
            frame.BackgroundTransparency = 0.9
            frame.BackgroundColor3 = Color3.new(0.15, 0.15, 0.25)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

            local note = Instance.new("TextLabel")
            note.Size = UDim2.new(1, -20, 1, -10)
            note.Position = UDim2.new(0, 10, 0, 5)
            note.Text = config.Name
            note.TextColor3 = Color3.new(0.8, 0.8, 1)
            note.BackgroundTransparency = 1
            note.Font = Enum.Font.Gotham
            note.TextSize = 12
            note.TextWrapped = true
            note.TextXAlignment = Enum.TextXAlignment.Left
            note.Parent = frame
        end

        return tab
    end

    -- Auto-create INFO tab
    window:CreateInfoTab()

    -- Auto-load config
    self:LoadConfig()

    return window
end

return DARKSALES