--[[
    DARKSALES ULTRA V5 – COMPACT EDITION
    Smaller UI, same features
]]

local DARKSALES = {
    Flags = {},
    ConfigPath = "DARKSALES_Config.json",
    Theme = {
        Accent = Color3.fromRGB(0, 180, 255),
        Glow = Color3.fromRGB(0, 100, 255),
        Background = Color3.fromRGB(8, 8, 12),
        Glass = 0.25,
        CornerRadius = 8,
        GlowIntensity = 0.5,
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
    Watermark = "DS",
    Owner = "DS",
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
    glow.BackgroundTransparency = transparency or 0.8
    glow.BorderSizePixel = 0
    glow.Parent = parent
    Instance.new("UICorner", glow).CornerRadius = UDim.new(1, 0)
    return glow
end

function DARKSALES:Notify(text, duration, color)
    duration = duration or 2
    color = color or self.Theme.Accent
    table.insert(self.Notifications, {text = text, duration = duration, color = color})
    if #self.Notifications > 5 then table.remove(self.Notifications, 1) end
end

function DARKSALES:DrawNotifications(screenGui)
    local y = 10
    for i, notif in ipairs(self.Notifications) do
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 200, 0, 28)
        frame.Position = UDim2.new(0.5, -100, 0, y)
        frame.BackgroundColor3 = self.Theme.Background
        frame.BackgroundTransparency = 0.2
        frame.Parent = screenGui
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
        local stroke = Instance.new("UIStroke", frame)
        stroke.Color = notif.color or self.Theme.Accent
        stroke.Thickness = 1
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -10, 1, 0)
        label.Position = UDim2.new(0, 5, 0, 0)
        label.Text = notif.text
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextSize = 11
        label.Font = Enum.Font.Gotham
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.BackgroundTransparency = 1
        label.Parent = frame
        Tween(frame, 0.2, {Position = UDim2.new(0.5, -100, 0, y + 5)})
        task.wait(0.05)
        y = y + 36
        task.spawn(function()
            task.wait(notif.duration)
            Tween(frame, 0.2, {Position = UDim2.new(0.5, -100, 0, y + 10), BackgroundTransparency = 1})
            task.wait(0.2)
            frame:Destroy()
        end)
    end
end

function DARKSALES:CreateWindow(config)
    local Name = config.Name or "DS"
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "DS_V5"
    ScreenGui.Parent = (RunService:IsStudio() and Players.LocalPlayer:WaitForChild("PlayerGui")) or CoreGui
    ScreenGui.ResetOnSpawn = false

    -- Floating Toggle (smaller)
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 40, 0, 40)
    ToggleBtn.Position = UDim2.new(0, 10, 0.5, -20)
    ToggleBtn.BackgroundColor3 = self.Theme.Background
    ToggleBtn.BackgroundTransparency = 0.15
    ToggleBtn.Text = "DS"
    ToggleBtn.TextColor3 = self.Theme.Accent
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.TextSize = 14
    ToggleBtn.Visible = false
    ToggleBtn.Parent = ScreenGui
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)
    local toggleStroke = Instance.new("UIStroke", ToggleBtn)
    toggleStroke.Color = self.Theme.Accent
    toggleStroke.Thickness = 1.5
    CreateGlow(ToggleBtn, UDim2.new(0, 55, 0, 55), self.Theme.Glow, 0.6)

    -- Main Window (much smaller)
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 380, 0, 320)
    Main.Position = UDim2.new(0.5, -190, 0.5, -160)
    Main.BackgroundColor3 = self.Theme.Background
    Main.BackgroundTransparency = self.Theme.Glass
    Main.ClipsDescendants = true
    Main.Parent = ScreenGui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, self.Theme.CornerRadius)
    local mainStroke = Instance.new("UIStroke", Main)
    mainStroke.Color = Color3.new(1, 1, 1)
    mainStroke.Transparency = 0.7
    mainStroke.Thickness = 1

    -- Watermark (top-right, smaller)
    local watermark = Instance.new("TextLabel")
    watermark.Size = UDim2.new(0, 140, 0, 16)
    watermark.Position = UDim2.new(1, -150, 0, 4)
    watermark.Text = self.Watermark .. " • " .. self.Owner
    watermark.TextColor3 = Color3.new(1, 1, 1)
    watermark.TextSize = 9
    watermark.Font = Enum.Font.Gotham
    watermark.TextXAlignment = Enum.TextXAlignment.Right
    watermark.BackgroundTransparency = 1
    watermark.Parent = Main

    -- FPS counter (top-left, smaller)
    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(0, 60, 0, 16)
    fpsLabel.Position = UDim2.new(0, 6, 0, 4)
    fpsLabel.Text = "FPS: 0"
    fpsLabel.TextColor3 = Color3.new(0.8, 1, 0.8)
    fpsLabel.TextSize = 9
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
                fpsLabel.Text = frames .. " FPS"
                frames = 0
                lastTime = tick()
            end
        end)
    end)

    -- Header (draggable, smaller)
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 28)
    Header.BackgroundTransparency = 1
    Header.Parent = Main
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -100, 1, 0)
    Title.Position = UDim2.new(0, 10, 0, 0)
    Title.Text = Name
    Title.TextColor3 = Color3.new(1, 1, 1)
    Title.TextSize = 13
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.BackgroundTransparency = 1
    Title.Parent = Header

    -- Close
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 24, 0, 24)
    CloseBtn.Position = UDim2.new(1, -30, 0.5, -12)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.new(1, 0.4, 0.4)
    CloseBtn.TextSize = 14
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Parent = Header
    CloseBtn.MouseButton1Click:Connect(function()
        Tween(Main, 0.3, {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1})
        task.wait(0.3)
        Main.Visible = false
        ToggleBtn.Visible = true
    end)

    ToggleBtn.MouseButton1Click:Connect(function()
        Main.Visible = true
        ToggleBtn.Visible = false
        Tween(Main, 0.3, {Size = UDim2.new(0, 380, 0, 320), BackgroundTransparency = self.Theme.Glass})
    end)

    -- Sidebar (narrower)
    local Sidebar = Instance.new("ScrollingFrame")
    Sidebar.Size = UDim2.new(0, 90, 1, -40)
    Sidebar.Position = UDim2.new(0, 6, 0, 32)
    Sidebar.BackgroundTransparency = 1
    Sidebar.ScrollBarThickness = 0
    Sidebar.Parent = Main
    local SidebarList = Instance.new("UIListLayout", Sidebar)
    SidebarList.Padding = UDim.new(0, 4)

    -- Content
    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, -110, 1, -45)
    Content.Position = UDim2.new(0, 100, 0, 32)
    Content.BackgroundTransparency = 1
    Content.Parent = Main

    -- Drag logic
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

    -- Notification loop
    task.spawn(function()
        while Main and Main.Parent do
            self:DrawNotifications(ScreenGui)
            task.wait(0.5)
        end
    end)

    local window = {}

    function window:CreateTab(name)
        local TabButton = Instance.new("TextButton")
        TabButton.Size = UDim2.new(1, 0, 0, 26)
        TabButton.Text = name
        TabButton.TextColor3 = Color3.new(0.6, 0.6, 0.6)
        TabButton.BackgroundColor3 = Color3.new(1, 1, 1)
        TabButton.BackgroundTransparency = 0.95
        TabButton.Font = Enum.Font.Gotham
        TabButton.TextSize = 11
        TabButton.Parent = Sidebar
        Instance.new("UICorner", TabButton).CornerRadius = UDim.new(0, 4)

        local Page = Instance.new("ScrollingFrame")
        Page.Size = UDim2.new(1, 0, 1, 0)
        Page.BackgroundTransparency = 1
        Page.Visible = false
        Page.ScrollBarThickness = 2
        Page.ScrollBarImageColor3 = self.Theme.Accent
        Page.Parent = Content
        local PageList = Instance.new("UIListLayout", Page)
        PageList.Padding = UDim.new(0, 4)

        TabButton.MouseButton1Click:Connect(function()
            for _, p in pairs(Content:GetChildren()) do
                if p:IsA("ScrollingFrame") then p.Visible = false end
            end
            for _, b in pairs(Sidebar:GetChildren()) do
                if b:IsA("TextButton") then
                    Tween(b, 0.15, {TextColor3 = Color3.new(0.6, 0.6, 0.6), BackgroundTransparency = 0.95})
                end
            end
            Page.Visible = true
            Tween(TabButton, 0.15, {TextColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9})
        end)

        local tab = {}

        function tab:CreateButton(config)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -6, 0, 26)
            btn.Text = config.Name
            btn.BackgroundColor3 = Color3.new(1, 1, 1)
            btn.BackgroundTransparency = 0.95
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 11
            btn.Parent = Page
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
            btn.MouseButton1Click:Connect(config.Callback)
            btn.MouseEnter:Connect(function()
                Tween(btn, 0.1, {BackgroundTransparency = 0.85})
            end)
            btn.MouseLeave:Connect(function()
                Tween(btn, 0.1, {BackgroundTransparency = 0.95})
            end)
            return btn
        end

        function tab:CreateToggle(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -6, 0, 28)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -50, 1, 0)
            label.Position = UDim2.new(0, 8, 0, 0)
            label.Text = config.Name
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 10
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local toggle = Instance.new("TextButton")
            toggle.Size = UDim2.new(0, 30, 0, 16)
            toggle.Position = UDim2.new(1, -36, 0.5, -8)
            toggle.Text = ""
            toggle.BackgroundColor3 = config.CurrentValue and self.Theme.Accent or Color3.fromRGB(50, 50, 50)
            toggle.Parent = frame
            Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

            local enabled = config.CurrentValue
            toggle.MouseButton1Click:Connect(function()
                enabled = not enabled
                Tween(toggle, 0.15, {BackgroundColor3 = enabled and self.Theme.Accent or Color3.fromRGB(50, 50, 50)})
                config.Callback(enabled)
                self.Flags[config.Name] = enabled
            end)
        end

        function tab:CreateSlider(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -6, 0, 44)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.7, -10, 0, 16)
            label.Position = UDim2.new(0, 8, 0, 1)
            label.Text = config.Name .. ": " .. config.CurrentValue
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 10
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local inputBox = Instance.new("TextBox")
            inputBox.Size = UDim2.new(0, 36, 0, 18)
            inputBox.Position = UDim2.new(0.75, -5, 0, 0)
            inputBox.Text = tostring(config.CurrentValue)
            inputBox.TextColor3 = Color3.new(1, 1, 1)
            inputBox.BackgroundColor3 = Color3.new(0.1, 0.1, 0.15)
            inputBox.BackgroundTransparency = 0.4
            inputBox.Font = Enum.Font.Gotham
            inputBox.TextSize = 10
            inputBox.Parent = frame
            Instance.new("UICorner", inputBox).CornerRadius = UDim.new(0, 4)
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
            sliderBg.Size = UDim2.new(0.75, -10, 0, 4)
            sliderBg.Position = UDim2.new(0, 8, 0, 26)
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

        function tab:CreateDropdown(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -6, 0, 28)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.7, -10, 1, 0)
            label.Position = UDim2.new(0, 8, 0, 0)
            label.Text = config.Name .. ": " .. (config.CurrentValue or config.Options[1])
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 10
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local dropBtn = Instance.new("TextButton")
            dropBtn.Size = UDim2.new(0, 22, 0, 22)
            dropBtn.Position = UDim2.new(1, -28, 0.5, -11)
            dropBtn.Text = "▼"
            dropBtn.TextColor3 = self.Theme.Accent
            dropBtn.BackgroundTransparency = 1
            dropBtn.Font = Enum.Font.Gotham
            dropBtn.TextSize = 12
            dropBtn.Parent = frame

            local expanded = false
            local optionFrame = Instance.new("Frame")
            optionFrame.Size = UDim2.new(1, -6, 0, 0)
            optionFrame.Position = UDim2.new(0, 0, 0, 30)
            optionFrame.BackgroundTransparency = 0.98
            optionFrame.BackgroundColor3 = Color3.new(0.08, 0.08, 0.12)
            optionFrame.ClipsDescendants = true
            optionFrame.Parent = Page
            Instance.new("UICorner", optionFrame).CornerRadius = UDim.new(0, 4)

            local optList = Instance.new("UIListLayout", optionFrame)
            optList.Padding = UDim.new(0, 2)

            local selected = config.CurrentValue or config.Options[1]
            for _, opt in pairs(config.Options) do
                local optBtn = Instance.new("TextButton")
                optBtn.Size = UDim2.new(1, 0, 0, 22)
                optBtn.Text = opt
                optBtn.TextColor3 = Color3.new(1, 1, 1)
                optBtn.BackgroundTransparency = 0.95
                optBtn.Font = Enum.Font.Gotham
                optBtn.TextSize = 10
                optBtn.Parent = optionFrame
                Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 3)
                optBtn.MouseButton1Click:Connect(function()
                    selected = opt
                    label.Text = config.Name .. ": " .. opt
                    config.Callback(opt)
                    Tween(optionFrame, 0.2, {Size = UDim2.new(1, -6, 0, 0)})
                    expanded = false
                    self.Flags[config.Name] = opt
                end)
            end

            dropBtn.MouseButton1Click:Connect(function()
                expanded = not expanded
                local height = #config.Options * 24 + 6
                Tween(optionFrame, 0.2, {Size = UDim2.new(1, -6, 0, expanded and height or 0)})
            end)
        end

        function tab:CreateKeybind(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -6, 0, 28)
            frame.BackgroundTransparency = 0.95
            frame.BackgroundColor3 = Color3.new(1, 1, 1)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(0.6, -10, 1, 0)
            label.Position = UDim2.new(0, 8, 0, 0)
            label.Text = config.Name .. ": [" .. (config.CurrentKey or "None") .. "]"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.Gotham
            label.TextSize = 10
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = frame

            local bindBtn = Instance.new("TextButton")
            bindBtn.Size = UDim2.new(0, 44, 0, 20)
            bindBtn.Position = UDim2.new(1, -50, 0.5, -10)
            bindBtn.Text = "Bind"
            bindBtn.TextColor3 = Color3.new(1, 1, 1)
            bindBtn.BackgroundColor3 = self.Theme.Accent
            bindBtn.BackgroundTransparency = 0.2
            bindBtn.Font = Enum.Font.Gotham
            bindBtn.TextSize = 10
            bindBtn.Parent = frame
            Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 4)

            local listening = false
            bindBtn.MouseButton1Click:Connect(function()
                listening = true
                bindBtn.Text = "Press..."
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

        function tab:CreateNote(config)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -6, 0, 34)
            frame.BackgroundTransparency = 0.9
            frame.BackgroundColor3 = Color3.new(0.15, 0.15, 0.25)
            frame.Parent = Page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)

            local note = Instance.new("TextLabel")
            note.Size = UDim2.new(1, -12, 1, -6)
            note.Position = UDim2.new(0, 6, 0, 3)
            note.Text = config.Name
            note.TextColor3 = Color3.new(0.8, 0.8, 1)
            note.BackgroundTransparency = 1
            note.Font = Enum.Font.Gotham
            note.TextSize = 10
            note.TextWrapped = true
            note.TextXAlignment = Enum.TextXAlignment.Left
            note.Parent = frame
        end

        return tab
    end

    -- Info tab
    function window:CreateInfoTab()
        local tab = self:CreateTab("ℹ")
        tab:CreateButton({Name = "Owner: " .. self.Owner, Callback = function() end})
        tab:CreateButton({Name = "Discord: " .. self.Discord, Callback = function()
            if setclipboard then setclipboard(self.Discord) end
            self:Notify("Copied!")
        end})
        tab:CreateButton({Name = "Version: 5.0", Callback = function() end})
        tab:CreateDropdown({
            Name = "Theme",
            Options = {"Dark", "Red", "Blue", "Green", "Purple"},
            CurrentValue = self.CurrentTheme,
            Callback = function(val)
                self:ApplyTheme(val)
                self:Notify("Theme: " .. val)
            end
        })
        tab:CreateButton({Name = "Save Config", Callback = function() self:SaveConfig() end})
        tab:CreateButton({Name = "Load Config", Callback = function() self:LoadConfig() end})
        tab:CreateNote({Name = "Join Discord for updates\n" .. self.Discord})
        return tab
    end

    window:CreateInfoTab()
    self:LoadConfig()

    return window
end

function DARKSALES:SaveConfig()
    local data = {Flags = self.Flags, Theme = self.CurrentTheme}
    local json = HttpService:JSONEncode(data)
    if writefile then
        writefile(self.ConfigPath, json)
        self:Notify("Saved!")
    else
        _G.DARKSALES_CONFIG = json
        self:Notify("Saved (memory)")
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
        for k, v in pairs(decoded.Flags or {}) do self.Flags[k] = v end
        if decoded.Theme then
            self.CurrentTheme = decoded.Theme
            self:ApplyTheme(decoded.Theme)
        end
        self:Notify("Loaded!")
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

return DARKSALESFully 