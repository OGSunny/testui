local Library = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NexusUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999

if syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
    ScreenGui.Parent = game:GetService("CoreGui")
elseif gethui then
    ScreenGui.Parent = gethui()
else
    ScreenGui.Parent = game:GetService("CoreGui")
end

local Theme = {
    Background = Color3.fromRGB(10, 10, 15),
    TopBar = Color3.fromRGB(15, 15, 22),
    Accent = Color3.fromRGB(100, 60, 220),
    AccentDark = Color3.fromRGB(70, 35, 170),
    AccentGlow = Color3.fromRGB(130, 80, 255),
    TabBackground = Color3.fromRGB(13, 13, 20),
    TabSelected = Color3.fromRGB(100, 60, 220),
    TabUnselected = Color3.fromRGB(20, 20, 30),
    ElementBackground = Color3.fromRGB(18, 18, 28),
    ElementBackgroundHover = Color3.fromRGB(25, 25, 38),
    ElementStroke = Color3.fromRGB(35, 35, 55),
    Text = Color3.fromRGB(235, 235, 245),
    TextDim = Color3.fromRGB(140, 140, 165),
    TextDisabled = Color3.fromRGB(80, 80, 100),
    Toggle = Color3.fromRGB(35, 35, 55),
    ToggleEnabled = Color3.fromRGB(100, 60, 220),
    Slider = Color3.fromRGB(35, 35, 55),
    SliderFill = Color3.fromRGB(100, 60, 220),
    Dropdown = Color3.fromRGB(18, 18, 28),
    DropdownItem = Color3.fromRGB(22, 22, 35),
    Notification = Color3.fromRGB(15, 15, 22),
    Success = Color3.fromRGB(50, 200, 120),
    Warning = Color3.fromRGB(230, 170, 50),
    Error = Color3.fromRGB(220, 60, 80),
    Info = Color3.fromRGB(80, 150, 255),
    Separator = Color3.fromRGB(30, 30, 45),
}

local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then
            obj[k] = v
        end
    end
    if props.Parent then
        obj.Parent = props.Parent
    end
    return obj
end

local function Tween(obj, props, duration, style, direction)
    local info = TweenInfo.new(
        duration or 0.25,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(obj, info, props)
    tween:Play()
    return tween
end

local function MakeDraggable(frame, handle)
    local dragging = false
    local dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local function AddStroke(parent, color, thickness, transparency)
    local stroke = Create("UIStroke", {
        Color = color or Theme.ElementStroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        Parent = parent
    })
    return stroke
end

local function AddCorner(parent, radius)
    local corner = Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 6),
        Parent = parent
    })
    return corner
end

local function AddGradient(parent, color1, color2, rotation)
    local gradient = Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, color1),
            ColorSequenceKeypoint.new(1, color2)
        }),
        Rotation = rotation or 90,
        Parent = parent
    })
    return gradient
end

local NotificationHolder = Create("Frame", {
    Name = "NotificationHolder",
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -320, 0, 20),
    Size = UDim2.new(0, 300, 1, -40),
    Parent = ScreenGui
})

Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    Padding = UDim.new(0, 8),
    Parent = NotificationHolder
})

function Library:Notify(options)
    local title = options.Title or "Notification"
    local content = options.Content or ""
    local duration = options.Duration or 3
    local notifType = options.Type or "Info"
    
    local typeColor = Theme.Info
    local typeIcon = "ℹ"
    
    if notifType == "Success" then
        typeColor = Theme.Success
        typeIcon = "✓"
    elseif notifType == "Warning" then
        typeColor = Theme.Warning
        typeIcon = "⚠"
    elseif notifType == "Error" then
        typeColor = Theme.Error
        typeIcon = "✕"
    end

    local NotifFrame = Create("Frame", {
        Name = "Notification",
        BackgroundColor3 = Theme.Notification,
        Size = UDim2.new(1, 0, 0, 0),
        ClipsDescendants = true,
        Parent = NotificationHolder
    })
    AddCorner(NotifFrame, 8)
    AddStroke(NotifFrame, typeColor, 1, 0.5)

    local AccentBar = Create("Frame", {
        Name = "AccentBar",
        BackgroundColor3 = typeColor,
        Size = UDim2.new(0, 3, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        Parent = NotifFrame
    })
    AddCorner(AccentBar, 3)

    local IconLabel = Create("TextLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(0, 24, 0, 24),
        Text = typeIcon,
        TextColor3 = typeColor,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = NotifFrame
    })

    local TitleLabel = Create("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 44, 0, 10),
        Size = UDim2.new(1, -54, 0, 18),
        Text = title,
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = NotifFrame
    })

    local ContentLabel = Create("TextLabel", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 44, 0, 30),
        Size = UDim2.new(1, -54, 0, 30),
        Text = content,
        TextColor3 = Theme.TextDim,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Parent = NotifFrame
    })

    local ProgressBar = Create("Frame", {
        Name = "ProgressBar",
        BackgroundColor3 = typeColor,
        Position = UDim2.new(0, 0, 1, -2),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = NotifFrame
    })

    Tween(NotifFrame, {Size = UDim2.new(1, 0, 0, 72)}, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    
    task.wait(0.3)
    
    IconLabel.Position = UDim2.new(0, 14, 0, (72 - 24) / 2)
    
    Tween(ProgressBar, {Size = UDim2.new(0, 0, 0, 2)}, duration, Enum.EasingStyle.Linear)

    task.delay(duration, function()
        Tween(NotifFrame, {Size = UDim2.new(1, 0, 0, 0)}, 0.3)
        task.wait(0.3)
        NotifFrame:Destroy()
    end)
end

function Library:CreateWindow(options)
    local windowTitle = options.Title or "Nexus"
    local windowSize = options.Size or UDim2.new(0, 600, 0, 420)
    
    local Window = {}
    local Tabs = {}
    local SelectedTab = nil

    local MainFrame = Create("Frame", {
        Name = "MainFrame",
        BackgroundColor3 = Theme.Background,
        Position = UDim2.new(0.5, -300, 0.5, -210),
        Size = windowSize,
        ClipsDescendants = false,
        Parent = ScreenGui
    })
    AddCorner(MainFrame, 10)

    local Shadow = Create("ImageLabel", {
        Name = "Shadow",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, -25, 0, -25),
        Size = UDim2.new(1, 50, 1, 50),
        Image = "rbxassetid://6015897843",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.4,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        ZIndex = -1,
        Parent = MainFrame
    })

    local TopBar = Create("Frame", {
        Name = "TopBar",
        BackgroundColor3 = Theme.TopBar,
        Size = UDim2.new(1, 0, 0, 46),
        Parent = MainFrame
    })
    AddCorner(TopBar, 10)

    local TopBarFix = Create("Frame", {
        Name = "Fix",
        BackgroundColor3 = Theme.TopBar,
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0.5, 0),
        Parent = TopBar
    })

    local TopBarGradient = Create("Frame", {
        Name = "Gradient",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar
    })
    AddCorner(TopBarGradient, 10)
    AddGradient(TopBarGradient, Color3.fromRGB(120, 70, 255), Color3.fromRGB(60, 30, 160), 135)
    TopBarGradient.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TopBarGradient.BackgroundTransparency = 0.85

    local Logo = Create("TextLabel", {
        Name = "Logo",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(0, 24, 1, 0),
        Text = "◈",
        TextColor3 = Theme.AccentGlow,
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        Parent = TopBar
    })

    local TitleLabel = Create("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 40, 0, 0),
        Size = UDim2.new(0, 200, 1, 0),
        Text = windowTitle,
        TextColor3 = Theme.Text,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = TopBar
    })

    local TopBarRight = Create("Frame", {
        Name = "TopBarRight",
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -100, 0, 0),
        Size = UDim2.new(0, 100, 1, 0),
        Parent = TopBar
    })

    local CloseButton = Create("TextButton", {
        Name = "Close",
        BackgroundColor3 = Color3.fromRGB(220, 60, 80),
        BackgroundTransparency = 0.3,
        Position = UDim2.new(1, -38, 0.5, -10),
        Size = UDim2.new(0, 20, 0, 20),
        Text = "✕",
        TextColor3 = Theme.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        Parent = TopBar
    })
    AddCorner(CloseButton, 5)

    local MinimizeButton = Create("TextButton", {
        Name = "Minimize",
        BackgroundColor3 = Color3.fromRGB(230, 170, 50),
        BackgroundTransparency = 0.3,
        Position = UDim2.new(1, -64, 0.5, -10),
        Size = UDim2.new(0, 20, 0, 20),
        Text = "−",
        TextColor3 = Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        Parent = TopBar
    })
    AddCorner(MinimizeButton, 5)

    AddStroke(MainFrame, Theme.ElementStroke, 1)

    local ContentFrame = Create("Frame", {
        Name = "ContentFrame",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 46),
        Size = UDim2.new(1, 0, 1, -46),
        Parent = MainFrame
    })

    local TabContainer = Create("Frame", {
        Name = "TabContainer",
        BackgroundColor3 = Theme.TabBackground,
        Size = UDim2.new(0, 145, 1, 0),
        Parent = ContentFrame
    })

    local TabContainerStroke = Create("Frame", {
        Name = "Stroke",
        BackgroundColor3 = Theme.Separator,
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Parent = TabContainer
    })

    local TabScrollFrame = Create("ScrollingFrame", {
        Name = "TabScrollFrame",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 10),
        Size = UDim2.new(1, 0, 1, -10),
        ScrollBarThickness = 0,
        ScrollingEnabled = true,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = TabContainer
    })

    local TabListLayout = Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 4),
        Parent = TabScrollFrame
    })

    TabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        TabScrollFrame.CanvasSize = UDim2.new(0, 0, 0, TabListLayout.AbsoluteContentSize.Y + 10)
    end)

    local PageContainer = Create("Frame", {
        Name = "PageContainer",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 145, 0, 0),
        Size = UDim2.new(1, -145, 1, 0),
        ClipsDescendants = true,
        Parent = ContentFrame
    })

    MakeDraggable(MainFrame, TopBar)

    local minimized = false
    MinimizeButton.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            Tween(MainFrame, {Size = UDim2.new(0, windowSize.X.Offset, 0, 46)}, 0.3)
        else
            Tween(MainFrame, {Size = windowSize}, 0.3)
        end
    end)

    local uiVisible = true
    CloseButton.MouseButton1Click:Connect(function()
        uiVisible = not uiVisible
        Tween(MainFrame, {Size = UDim2.new(0, windowSize.X.Offset, 0, 0)}, 0.3)
        task.wait(0.3)
        MainFrame.Visible = false
    end)

    UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.RightShift then
            uiVisible = not uiVisible
            MainFrame.Visible = uiVisible
            if uiVisible then
                Tween(MainFrame, {Size = windowSize}, 0.3, Enum.EasingStyle.Back)
            end
        end
    end)

    function Window:CreateTab(tabOptions)
        local tabName = tabOptions.Name or "Tab"
        local tabIcon = tabOptions.Icon or "◉"
        
        local Tab = {}
        local Elements = {}
        local tabSelected = false

        local TabButton = Create("TextButton", {
            Name = tabName .. "Tab",
            BackgroundColor3 = Theme.TabUnselected,
            Size = UDim2.new(1, -16, 0, 36),
            Text = "",
            AutoButtonColor = false,
            Parent = TabScrollFrame
        })
        AddCorner(TabButton, 7)

        local TabButtonGlow = Create("Frame", {
            Name = "Glow",
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = TabButton
        })
        AddCorner(TabButtonGlow, 7)

        local TabIcon = Create("TextLabel", {
            Name = "Icon",
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 10, 0, 0),
            Size = UDim2.new(0, 20, 1, 0),
            Text = tabIcon,
            TextColor3 = Theme.TextDim,
            TextSize = 14,
            Font = Enum.Font.GothamBold,
            Parent = TabButton
        })

        local TabLabel = Create("TextLabel", {
            Name = "Label",
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 34, 0, 0),
            Size = UDim2.new(1, -44, 1, 0),
            Text = tabName,
            TextColor3 = Theme.TextDim,
            TextSize = 12,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TabButton
        })

        local ActiveBar = Create("Frame", {
            Name = "ActiveBar",
            BackgroundColor3 = Theme.Accent,
            Position = UDim2.new(0, 0, 0.15, 0),
            Size = UDim2.new(0, 3, 0.7, 0),
            BackgroundTransparency = 1,
            Parent = TabButton
        })
        AddCorner(ActiveBar, 3)

        local Page = Create("ScrollingFrame", {
            Name = tabName .. "Page",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.5,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Visible = false,
            Parent = PageContainer
        })

        local PagePadding = Create("UIPadding", {
            PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12),
            PaddingTop = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 10),
            Parent = Page
        })

        local PageListLayout = Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Page
        })

        PageListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Page.CanvasSize = UDim2.new(0, 0, 0, PageListLayout.AbsoluteContentSize.Y + 20)
        end)

        local function SelectTab()
            if SelectedTab and SelectedTab ~= Tab then
                local prevBtn = SelectedTab._Button
                local prevBar = SelectedTab._Bar
                local prevIcon = SelectedTab._Icon
                local prevLabel = SelectedTab._Label
                local prevGlow = SelectedTab._Glow
                local prevPage = SelectedTab._Page

                Tween(prevBtn, {BackgroundColor3 = Theme.TabUnselected}, 0.2)
                Tween(prevBar, {BackgroundTransparency = 1}, 0.2)
                Tween(prevIcon, {TextColor3 = Theme.TextDim}, 0.2)
                Tween(prevLabel, {TextColor3 = Theme.TextDim}, 0.2)
                Tween(prevGlow, {BackgroundTransparency = 1}, 0.2)
                prevPage.Visible = false
            end

            SelectedTab = Tab
            tabSelected = true

            Tween(TabButton, {BackgroundColor3 = Color3.fromRGB(25, 20, 45)}, 0.2)
            Tween(ActiveBar, {BackgroundTransparency = 0}, 0.2)
            Tween(TabIcon, {TextColor3 = Theme.AccentGlow}, 0.2)
            Tween(TabLabel, {TextColor3 = Theme.Text}, 0.2)
            Tween(TabButtonGlow, {BackgroundTransparency = 0.9}, 0.2)

            Page.Visible = true
        end

        Tab._Button = TabButton
        Tab._Bar = ActiveBar
        Tab._Icon = TabIcon
        Tab._Label = TabLabel
        Tab._Glow = TabButtonGlow
        Tab._Page = Page

        TabButton.MouseButton1Click:Connect(SelectTab)

        TabButton.MouseEnter:Connect(function()
            if not tabSelected or SelectedTab ~= Tab then
                Tween(TabButton, {BackgroundColor3 = Color3.fromRGB(22, 22, 35)}, 0.2)
                Tween(TabIcon, {TextColor3 = Theme.Text}, 0.2)
            end
        end)

        TabButton.MouseLeave:Connect(function()
            if SelectedTab ~= Tab then
                Tween(TabButton, {BackgroundColor3 = Theme.TabUnselected}, 0.2)
                Tween(TabIcon, {TextColor3 = Theme.TextDim}, 0.2)
            end
        end)

        if #Tabs == 0 then
            SelectTab()
        end

        table.insert(Tabs, Tab)

        local function CreateElement(parent)
            local elem = Create("Frame", {
                Name = "Element",
                BackgroundColor3 = Theme.ElementBackground,
                Size = UDim2.new(1, 0, 0, 38),
                Parent = parent
            })
            AddCorner(elem, 7)
            AddStroke(elem, Theme.ElementStroke, 1, 0.5)
            return elem
        end

        function Tab:CreateSection(sectionOptions)
            local sectionName = sectionOptions.Name or "Section"
            
            local SectionFrame = Create("Frame", {
                Name = "Section",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 22),
                Parent = Page
            })

            local SectionLine1 = Create("Frame", {
                BackgroundColor3 = Theme.Separator,
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(0.3, -6, 0, 1),
                Parent = SectionFrame
            })

            local SectionLabel = Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0.3, 0, 0, 0),
                Size = UDim2.new(0.4, 0, 1, 0),
                Text = sectionName,
                TextColor3 = Theme.TextDim,
                TextSize = 10,
                Font = Enum.Font.GothamSemibold,
                Parent = SectionFrame
            })

            local SectionLine2 = Create("Frame", {
                BackgroundColor3 = Theme.Separator,
                Position = UDim2.new(0.7, 6, 0.5, 0),
                Size = UDim2.new(0.3, -6, 0, 1),
                Parent = SectionFrame
            })

            return SectionFrame
        end

        function Tab:CreateToggle(toggleOptions)
            local name = toggleOptions.Name or "Toggle"
            local default = toggleOptions.Default or false
            local callback = toggleOptions.Callback or function() end
            local description = toggleOptions.Description

            local toggleValue = default

            local height = description and 52 or 38

            local ToggleFrame = Create("Frame", {
                Name = "Toggle",
                BackgroundColor3 = Theme.ElementBackground,
                Size = UDim2.new(1, 0, 0, height),
                Parent = Page
            })
            AddCorner(ToggleFrame, 7)
            AddStroke(ToggleFrame, Theme.ElementStroke, 1, 0.5)

            local ToggleLabel = Create("TextLabel", {
                Name = "Label",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, description and 8 or 0),
                Size = UDim2.new(1, -60, 0, description and 18 or height),
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ToggleFrame
            })

            if description then
                Create("TextLabel", {
                    Name = "Description",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 0, 28),
                    Size = UDim2.new(1, -60, 0, 16),
                    Text = description,
                    TextColor3 = Theme.TextDim,
                    TextSize = 10,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = ToggleFrame
                })
            end

            local ToggleBG = Create("Frame", {
                Name = "ToggleBG",
                BackgroundColor3 = toggleValue and Theme.ToggleEnabled or Theme.Toggle,
                Position = UDim2.new(1, -50, 0.5, -10),
                Size = UDim2.new(0, 38, 0, 20),
                Parent = ToggleFrame
            })
            AddCorner(ToggleBG, 10)
            AddStroke(ToggleBG, toggleValue and Theme.Accent or Theme.ElementStroke, 1, 0)

            local ToggleCircle = Create("Frame", {
                Name = "Circle",
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Position = toggleValue and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
                Size = UDim2.new(0, 16, 0, 16),
                Parent = ToggleBG
            })
            AddCorner(ToggleCircle, 10)

            local ToggleShadow = Create("ImageLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, -4, 0, -4),
                Size = UDim2.new(1, 8, 1, 8),
                Image = "rbxassetid://6015897843",
                ImageColor3 = Theme.Accent,
                ImageTransparency = toggleValue and 0.7 or 1,
                ScaleType = Enum.ScaleType.Slice,
                SliceCenter = Rect.new(49, 49, 450, 450),
                Parent = ToggleCircle
            })

            ToggleFrame.MouseEnter:Connect(function()
                Tween(ToggleFrame, {BackgroundColor3 = Theme.ElementBackgroundHover}, 0.2)
            end)
            ToggleFrame.MouseLeave:Connect(function()
                Tween(ToggleFrame, {BackgroundColor3 = Theme.ElementBackground}, 0.2)
            end)

            local ToggleButton = Create("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Text = "",
                Parent = ToggleFrame
            })

            local function UpdateToggle()
                if toggleValue then
                    Tween(ToggleBG, {BackgroundColor3 = Theme.ToggleEnabled}, 0.2)
                    Tween(ToggleCircle, {Position = UDim2.new(1, -18, 0.5, -8)}, 0.2, Enum.EasingStyle.Back)
                    Tween(ToggleShadow, {ImageTransparency = 0.7}, 0.2)
                    AddStroke(ToggleBG, Theme.Accent, 1, 0)
                else
                    Tween(ToggleBG, {BackgroundColor3 = Theme.Toggle}, 0.2)
                    Tween(ToggleCircle, {Position = UDim2.new(0, 2, 0.5, -8)}, 0.2, Enum.EasingStyle.Back)
                    Tween(ToggleShadow, {ImageTransparency = 1}, 0.2)
                    AddStroke(ToggleBG, Theme.ElementStroke, 1, 0)
                end
                callback(toggleValue)
            end

            ToggleButton.MouseButton1Click:Connect(function()
                toggleValue = not toggleValue
                UpdateToggle()
            end)

            local ToggleObj = {}
            function ToggleObj:Set(val)
                toggleValue = val
                UpdateToggle()
            end
            function ToggleObj:Get()
                return toggleValue
            end

            return ToggleObj
        end

        function Tab:CreateSlider(sliderOptions)
            local name = sliderOptions.Name or "Slider"
            local min = sliderOptions.Min or 0
            local max = sliderOptions.Max or 100
            local default = sliderOptions.Default or min
            local increment = sliderOptions.Increment or 1
            local suffix = sliderOptions.Suffix or ""
            local callback = sliderOptions.Callback or function() end

            local sliderValue = default

            local SliderFrame = Create("Frame", {
                Name = "Slider",
                BackgroundColor3 = Theme.ElementBackground,
                Size = UDim2.new(1, 0, 0, 52),
                Parent = Page
            })
            AddCorner(SliderFrame, 7)
            AddStroke(SliderFrame, Theme.ElementStroke, 1, 0.5)

            local SliderLabel = Create("TextLabel", {
                Name = "Label",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 8),
                Size = UDim2.new(1, -80, 0, 18),
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = SliderFrame
            })

            local SliderValue = Create("TextLabel", {
                Name = "Value",
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -75, 0, 8),
                Size = UDim2.new(0, 63, 0, 18),
                Text = tostring(default) .. suffix,
                TextColor3 = Theme.AccentGlow,
                TextSize = 12,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = SliderFrame
            })

            local SliderTrack = Create("Frame", {
                Name = "Track",
                BackgroundColor3 = Theme.Slider,
                Position = UDim2.new(0, 12, 1, -18),
                Size = UDim2.new(1, -24, 0, 6),
                Parent = SliderFrame
            })
            AddCorner(SliderTrack, 3)

            local SliderFill = Create("Frame", {
                Name = "Fill",
                BackgroundColor3 = Theme.SliderFill,
                Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
                Parent = SliderTrack
            })
            AddCorner(SliderFill, 3)
            AddGradient(SliderFill, Theme.AccentGlow, Theme.AccentDark, 90)

            local SliderKnob = Create("Frame", {
                Name = "Knob",
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Position = UDim2.new((default - min) / (max - min), -6, 0.5, -6),
                Size = UDim2.new(0, 12, 0, 12),
                Parent = SliderTrack
            })
            AddCorner(SliderKnob, 6)

            local KnobGlow = Create("ImageLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, -6, 0, -6),
                Size = UDim2.new(1, 12, 1, 12),
                Image = "rbxassetid://6015897843",
                ImageColor3 = Theme.AccentGlow,
                ImageTransparency = 0.6,
                ScaleType = Enum.ScaleType.Slice,
                SliceCenter = Rect.new(49, 49, 450, 450),
                Parent = SliderKnob
            })

            SliderFrame.MouseEnter:Connect(function()
                Tween(SliderFrame, {BackgroundColor3 = Theme.ElementBackgroundHover}, 0.2)
            end)
            SliderFrame.MouseLeave:Connect(function()
                Tween(SliderFrame, {BackgroundColor3 = Theme.ElementBackground}, 0.2)
            end)

            local draggingSlider = false

            local function UpdateSlider(input)
                local trackPos = SliderTrack.AbsolutePosition.X
                local trackSize = SliderTrack.AbsoluteSize.X
                local mousePos = input.Position.X
                local ratio = math.clamp((mousePos - trackPos) / trackSize, 0, 1)
                local rawValue = min + (max - min) * ratio
                local snapped = math.round(rawValue / increment) * increment
                sliderValue = math.clamp(snapped, min, max)
                
                local fillRatio = (sliderValue - min) / (max - min)
                SliderFill.Size = UDim2.new(fillRatio, 0, 1, 0)
                SliderKnob.Position = UDim2.new(fillRatio, -6, 0.5, -6)
                SliderValue.Text = tostring(sliderValue) .. suffix
                callback(sliderValue)
            end

            SliderTrack.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingSlider = true
                    UpdateSlider(input)
                    Tween(SliderKnob, {Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(SliderKnob.Position.X.Scale, -7, 0.5, -7)}, 0.1)
                end
            end)

            UserInputService.InputChanged:Connect(function(input)
                if draggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then
                    UpdateSlider(input)
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingSlider = false
                    Tween(SliderKnob, {Size = UDim2.new(0, 12, 0, 12)}, 0.1)
                end
            end)

            local SliderObj = {}
            function SliderObj:Set(val)
                sliderValue = math.clamp(val, min, max)
                local fillRatio = (sliderValue - min) / (max - min)
                SliderFill.Size = UDim2.new(fillRatio, 0, 1, 0)
                SliderKnob.Position = UDim2.new(fillRatio, -6, 0.5, -6)
                SliderValue.Text = tostring(sliderValue) .. suffix
                callback(sliderValue)
            end
            function SliderObj:Get()
                return sliderValue
            end

            return SliderObj
        end

        function Tab:CreateDropdown(dropdownOptions)
            local name = dropdownOptions.Name or "Dropdown"
            local items = dropdownOptions.Items or {}
            local default = dropdownOptions.Default or nil
            local callback = dropdownOptions.Callback or function() end
            local multi = dropdownOptions.Multi or false

            local selectedItems = {}
            local isOpen = false
            local dropdownValue = default

            if default then
                if multi then
                    if type(default) == "table" then
                        for _, v in pairs(default) do selectedItems[v] = true end
                    end
                else
                    selectedItems[default] = true
                end
            end

            local DropdownFrame = Create("Frame", {
                Name = "Dropdown",
                BackgroundColor3 = Theme.ElementBackground,
                Size = UDim2.new(1, 0, 0, 38),
                ClipsDescendants = false,
                Parent = Page
            })
            AddCorner(DropdownFrame, 7)
            AddStroke(DropdownFrame, Theme.ElementStroke, 1, 0.5)

            local DropdownButton = Create("TextButton", {
                Name = "Button",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 38),
                Text = "",
                ZIndex = 2,
                Parent = DropdownFrame
            })

            local DropdownLabel = Create("TextLabel", {
                Name = "Label",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -50, 0, 38),
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 2,
                Parent = DropdownFrame
            })

            local DropdownSelected = Create("TextLabel", {
                Name = "Selected",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 20),
                Size = UDim2.new(1, -50, 0, 14),
                Text = default and (multi and table.concat(default, ", ") or tostring(default)) or "None selected",
                TextColor3 = Theme.TextDim,
                TextSize = 10,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 2,
                Parent = DropdownFrame
            })

            DropdownLabel.Position = UDim2.new(0, 12, 0, 0)
            DropdownLabel.Size = UDim2.new(1, -50, 0, 20)
            DropdownFrame.Size = UDim2.new(1, 0, 0, 52)

            local ArrowLabel = Create("TextLabel", {
                Name = "Arrow",
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -36, 0, 0),
                Size = UDim2.new(0, 24, 0, 52),
                Text = "▾",
                TextColor3 = Theme.TextDim,
                TextSize = 14,
                Font = Enum.Font.GothamBold,
                ZIndex = 2,
                Parent = DropdownFrame
            })

            local DropdownList = Create("Frame", {
                Name = "List",
                BackgroundColor3 = Theme.Dropdown,
                Position = UDim2.new(0, 0, 1, 4),
                Size = UDim2.new(1, 0, 0, 0),
                ClipsDescendants = true,
                ZIndex = 10,
                Visible = false,
                Parent = DropdownFrame
            })
            AddCorner(DropdownList, 7)
            AddStroke(DropdownList, Theme.ElementStroke, 1, 0.3)

            local DropdownScroll = Create("ScrollingFrame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = Theme.Accent,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ZIndex = 11,
                Parent = DropdownList
            })

            local DropdownListLayout = Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 2),
                Parent = DropdownScroll
            })

            Create("UIPadding", {
                PaddingTop = UDim.new(0, 4),
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 4),
                PaddingRight = UDim.new(0, 4),
                Parent = DropdownScroll
            })

            local function UpdateSelected()
                if multi then
                    local sel = {}
                    for k, v in pairs(selectedItems) do
                        if v then table.insert(sel, k) end
                    end
                    DropdownSelected.Text = #sel > 0 and table.concat(sel, ", ") or "None selected"
                else
                    DropdownSelected.Text = dropdownValue and tostring(dropdownValue) or "None selected"
                end
            end

            local function CreateItem(itemText)
                local isSelected = selectedItems[itemText] or false

                local ItemBtn = Create("TextButton", {
                    Name = itemText,
                    BackgroundColor3 = isSelected and Color3.fromRGB(30, 25, 55) or Theme.DropdownItem,
                    Size = UDim2.new(1, 0, 0, 30),
                    Text = "",
                    ZIndex = 12,
                    Parent = DropdownScroll
                })
                AddCorner(ItemBtn, 5)

                local ItemCheckmark = Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0, 0),
                    Size = UDim2.new(0, 16, 1, 0),
                    Text = isSelected and "✓" or "",
                    TextColor3 = Theme.AccentGlow,
                    TextSize = 11,
                    Font = Enum.Font.GothamBold,
                    ZIndex = 13,
                    Parent = ItemBtn
                })

                Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 28, 0, 0),
                    Size = UDim2.new(1, -36, 1, 0),
                    Text = itemText,
                    TextColor3 = isSelected and Theme.Text or Theme.TextDim,
                    TextSize = 12,
                    Font = isSelected and Enum.Font.GothamSemibold or Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 13,
                    Parent = ItemBtn
                })

                ItemBtn.MouseEnter:Connect(function()
                    if not selectedItems[itemText] then
                        Tween(ItemBtn, {BackgroundColor3 = Color3.fromRGB(28, 28, 42)}, 0.15)
                    end
                end)
                ItemBtn.MouseLeave:Connect(function()
                    if not selectedItems[itemText] then
                        Tween(ItemBtn, {BackgroundColor3 = Theme.DropdownItem}, 0.15)
                    end
                end)

                ItemBtn.MouseButton1Click:Connect(function()
                    if multi then
                        selectedItems[itemText] = not selectedItems[itemText]
                        ItemCheckmark.Text = selectedItems[itemText] and "✓" or ""
                        Tween(ItemBtn, {BackgroundColor3 = selectedItems[itemText] and Color3.fromRGB(30, 25, 55) or Theme.DropdownItem}, 0.15)
                        UpdateSelected()
                        local sel = {}
                        for k, v in pairs(selectedItems) do
                            if v then table.insert(sel, k) end
                        end
                        callback(sel)
                    else
                        for _, child in pairs(DropdownScroll:GetChildren()) do
                            if child:IsA("TextButton") then
                                local check = child:FindFirstChild("TextLabel")
                                Tween(child, {BackgroundColor3 = Theme.DropdownItem}, 0.15)
                                if child:FindFirstChildWhichIsA("TextLabel") then
                                    for _, lbl in pairs(child:GetChildren()) do
                                        if lbl:IsA("TextLabel") then
                                            if lbl.Text == "✓" then lbl.Text = "" end
                                        end
                                    end
                                end
                            end
                        end
                        selectedItems = {}
                        selectedItems[itemText] = true
                        dropdownValue = itemText
                        ItemCheckmark.Text = "✓"
                        Tween(ItemBtn, {BackgroundColor3 = Color3.fromRGB(30, 25, 55)}, 0.15)
                        UpdateSelected()
                        callback(dropdownValue)
                    end
                end)

                return ItemBtn
            end

            for _, item in pairs(items) do
                CreateItem(item)
            end

            DropdownListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                DropdownScroll.CanvasSize = UDim2.new(0, 0, 0, DropdownListLayout.AbsoluteContentSize.Y + 8)
            end)

            DropdownButton.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                local itemCount = #items
                local listHeight = math.min(itemCount * 32 + 8, 180)

                if isOpen then
                    DropdownList.Visible = true
                    Tween(ArrowLabel, {TextColor3 = Theme.AccentGlow, Rotation = 180}, 0.2)
                    Tween(DropdownList, {Size = UDim2.new(1, 0, 0, listHeight)}, 0.25, Enum.EasingStyle.Back)
                    DropdownFrame.ZIndex = 5
                else
                    Tween(ArrowLabel, {TextColor3 = Theme.TextDim, Rotation = 0}, 0.2)
                    Tween(DropdownList, {Size = UDim2.new(1, 0, 0, 0)}, 0.2)
                    task.wait(0.2)
                    DropdownList.Visible = false
                    DropdownFrame.ZIndex = 1
                end
            end)

            DropdownFrame.MouseEnter:Connect(function()
                Tween(DropdownFrame, {BackgroundColor3 = Theme.ElementBackgroundHover}, 0.2)
            end)
            DropdownFrame.MouseLeave:Connect(function()
                Tween(DropdownFrame, {BackgroundColor3 = Theme.ElementBackground}, 0.2)
            end)

            local DropdownObj = {}
            function DropdownObj:Set(val)
                if multi then
                    selectedItems = {}
                    if type(val) == "table" then
                        for _, v in pairs(val) do selectedItems[v] = true end
                    end
                else
                    selectedItems = {}
                    selectedItems[val] = true
                    dropdownValue = val
                end
                UpdateSelected()
                callback(multi and selectedItems or dropdownValue)
            end
            function DropdownObj:Get()
                if multi then
                    local sel = {}
                    for k, v in pairs(selectedItems) do
                        if v then table.insert(sel, k) end
                    end
                    return sel
                end
                return dropdownValue
            end
            function DropdownObj:Refresh(newItems)
                for _, child in pairs(DropdownScroll:GetChildren()) do
                    if child:IsA("TextButton") then child:Destroy() end
                end
                items = newItems
                for _, item in pairs(items) do
                    CreateItem(item)
                end
            end

            return DropdownObj
        end

        function Tab:CreateButton(buttonOptions)
            local name = buttonOptions.Name or "Button"
            local description = buttonOptions.Description
            local callback = buttonOptions.Callback or function() end

            local height = description and 52 or 38

            local ButtonFrame = Create("Frame", {
                Name = "Button",
                BackgroundColor3 = Theme.ElementBackground,
                Size = UDim2.new(1, 0, 0, height),
                Parent = Page
            })
            AddCorner(ButtonFrame, 7)
            AddStroke(ButtonFrame, Theme.ElementStroke, 1, 0.5)

            local ButtonGlow = Create("Frame", {
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Parent = ButtonFrame
            })
            AddCorner(ButtonGlow, 7)

            local ButtonLabel = Create("TextLabel", {
                Name = "Label",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, description and 8 or 0),
                Size = UDim2.new(1, -50, 0, description and 18 or height),
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ButtonFrame
            })

            if description then
                Create("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 0, 28),
                    Size = UDim2.new(1, -50, 0, 16),
                    Text = description,
                    TextColor3 = Theme.TextDim,
                    TextSize = 10,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = ButtonFrame
                })
            end

            local ButtonArrow = Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -36, 0, 0),
                Size = UDim2.new(0, 24, 1, 0),
                Text = "›",
                TextColor3 = Theme.TextDim,
                TextSize = 18,
                Font = Enum.Font.GothamBold,
                Parent = ButtonFrame
            })

            local ClickBtn = Create("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Text = "",
                Parent = ButtonFrame
            })

            ClickBtn.MouseEnter:Connect(function()
                Tween(ButtonFrame, {BackgroundColor3 = Theme.ElementBackgroundHover}, 0.2)
                Tween(ButtonGlow, {BackgroundTransparency = 0.92}, 0.2)
                Tween(ButtonArrow, {TextColor3 = Theme.AccentGlow}, 0.2)
            end)

            ClickBtn.MouseLeave:Connect(function()
                Tween(ButtonFrame, {BackgroundColor3 = Theme.ElementBackground}, 0.2)
                Tween(ButtonGlow, {BackgroundTransparency = 1}, 0.2)
                Tween(ButtonArrow, {TextColor3 = Theme.TextDim}, 0.2)
            end)

            ClickBtn.MouseButton1Click:Connect(function()
                Tween(ButtonFrame, {BackgroundColor3 = Color3.fromRGB(30, 25, 55)}, 0.1)
                task.wait(0.1)
                Tween(ButtonFrame, {BackgroundColor3 = Theme.ElementBackgroundHover}, 0.1)
                callback()
            end)

            return ButtonFrame
        end

        function Tab:CreateTextbox(textboxOptions)
            local name = textboxOptions.Name or "Textbox"
            local placeholder = textboxOptions.Placeholder or "Enter text..."
            local default = textboxOptions.Default or ""
            local callback = textboxOptions.Callback or function() end
            local clearOnFocus = textboxOptions.ClearOnFocus ~= nil and textboxOptions.ClearOnFocus or false

            local TextboxFrame = Create("Frame", {
                Name = "Textbox",
                BackgroundColor3 = Theme.ElementBackground,
                Size = UDim2.new(1, 0, 0, 52),
                Parent = Page
            })
            AddCorner(TextboxFrame, 7)
            AddStroke(TextboxFrame, Theme.ElementStroke, 1, 0.5)

            local TextboxLabel = Create("TextLabel", {
                Name = "Label",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 7),
                Size = UDim2.new(1, -24, 0, 16),
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 12,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = TextboxFrame
            })

            local TextboxBG = Create("Frame", {
                Name = "InputBG",
                BackgroundColor3 = Color3.fromRGB(12, 12, 20),
                Position = UDim2.new(0, 8, 0, 26),
                Size = UDim2.new(1, -16, 0, 20),
                Parent = TextboxFrame
            })
            AddCorner(TextboxBG, 4)
            AddStroke(TextboxBG, Theme.ElementStroke, 1, 0)

            local TextboxInput = Create("TextBox", {
                Name = "Input",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 8, 0, 0),
                Size = UDim2.new(1, -16, 1, 0),
                Text = default,
                PlaceholderText = placeholder,
                TextColor3 = Theme.Text,
                PlaceholderColor3 = Theme.TextDisabled,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = clearOnFocus,
                Parent = TextboxBG
            })

            TextboxInput.Focused:Connect(function()
                Tween(TextboxBG, {BackgroundColor3 = Color3.fromRGB(18, 15, 35)}, 0.2)
                Tween(TextboxFrame, {BackgroundColor3 = Theme.ElementBackgroundHover}, 0.2)
            end)

            TextboxInput.FocusLost:Connect(function()
                Tween(TextboxBG, {BackgroundColor3 = Color3.fromRGB(12, 12, 20)}, 0.2)
                Tween(TextboxFrame, {BackgroundColor3 = Theme.ElementBackground}, 0.2)
                callback(TextboxInput.Text)
            end)

            local TextboxObj = {}
            function TextboxObj:Set(val)
                TextboxInput.Text = val
            end
            function TextboxObj:Get()
                return TextboxInput.Text
            end

            return TextboxObj
        end

        function Tab:CreateKeybind(keybindOptions)
            local name = keybindOptions.Name or "Keybind"
            local default = keybindOptions.Default or Enum.KeyCode.Unknown
            local callback = keybindOptions.Callback or function() end

            local currentKey = default
            local binding = false

            local KeybindFrame = Create("Frame", {
                Name = "Keybind",
                BackgroundColor3 = Theme.ElementBackground,
                Size = UDim2.new(1, 0, 0, 38),
                Parent = Page
            })
            AddCorner(KeybindFrame, 7)
            AddStroke(KeybindFrame, Theme.ElementStroke, 1, 0.5)

            local KeybindLabel = Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -100, 1, 0),
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = KeybindFrame
            })

            local KeybindButton = Create("TextButton", {
                Name = "KeyButton",
                BackgroundColor3 = Color3.fromRGB(15, 15, 25),
                Position = UDim2.new(1, -90, 0.5, -12),
                Size = UDim2.new(0, 78, 0, 24),
                Text = currentKey == Enum.KeyCode.Unknown and "None" or tostring(currentKey.Name),
                TextColor3 = Theme.AccentGlow,
                TextSize = 11,
                Font = Enum.Font.GothamBold,
                Parent = KeybindFrame
            })
            AddCorner(KeybindButton, 5)
            AddStroke(KeybindButton, Theme.Accent, 1, 0.5)

            KeybindFrame.MouseEnter:Connect(function()
                Tween(KeybindFrame, {BackgroundColor3 = Theme.ElementBackgroundHover}, 0.2)
            end)
            KeybindFrame.MouseLeave:Connect(function()
                Tween(KeybindFrame, {BackgroundColor3 = Theme.ElementBackground}, 0.2)
            end)

            KeybindButton.MouseButton1Click:Connect(function()
                binding = true
                KeybindButton.Text = "..."
                Tween(KeybindButton, {TextColor3 = Theme.Warning}, 0.2)
            end)

            UserInputService.InputBegan:Connect(function(input)
                if binding then
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        if input.KeyCode == Enum.KeyCode.Escape then
                            currentKey = Enum.KeyCode.Unknown
                            KeybindButton.Text = "None"
                        else
                            currentKey = input.KeyCode
                            KeybindButton.Text = input.KeyCode.Name
                        end
                        binding = false
                        Tween(KeybindButton, {TextColor3 = Theme.AccentGlow}, 0.2)
                    end
                elseif input.KeyCode == currentKey and currentKey ~= Enum.KeyCode.Unknown then
                    callback()
                end
            end)

            local KeybindObj = {}
            function KeybindObj:Set(key)
                currentKey = key
                KeybindButton.Text = key == Enum.KeyCode.Unknown and "None" or key.Name
            end
            function KeybindObj:Get()
                return currentKey
            end

            return KeybindObj
        end

        function Tab:CreateColorpicker(colorOptions)
            local name = colorOptions.Name or "Color"
            local default = colorOptions.Default or Color3.fromRGB(255, 255, 255)
            local callback = colorOptions.Callback or function() end

            local currentColor = default
            local isOpen = false
            local hue, sat, val = Color3.toHSV(default)

            local ColorFrame = Create("Frame", {
                Name = "Colorpicker",
                BackgroundColor3 = Theme.ElementBackground,
                Size = UDim2.new(1, 0, 0, 38),
                ClipsDescendants = false,
                Parent = Page
            })
            AddCorner(ColorFrame, 7)
            AddStroke(ColorFrame, Theme.ElementStroke, 1, 0.5)

            local ColorLabel = Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -60, 1, 0),
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamSemibold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ColorFrame
            })

            local ColorPreview = Create("TextButton", {
                Name = "Preview",
                BackgroundColor3 = currentColor,
                Position = UDim2.new(1, -48, 0.5, -10),
                Size = UDim2.new(0, 36, 0, 20),
                Text = "",
                Parent = ColorFrame
            })
            AddCorner(ColorPreview, 5)
            AddStroke(ColorPreview, Theme.ElementStroke, 1, 0)

            local ColorPicker = Create("Frame", {
                Name = "Picker",
                BackgroundColor3 = Theme.Dropdown,
                Position = UDim2.new(0, 0, 1, 6),
                Size = UDim2.new(1, 0, 0, 0),
                ClipsDescendants = true,
                ZIndex = 15,
                Visible = false,
                Parent = ColorFrame
            })
            AddCorner(ColorPicker, 7)
            AddStroke(ColorPicker, Theme.ElementStroke, 1, 0.3)

            local SatValPicker = Create("ImageLabel", {
                Name = "SatVal",
                BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
                Position = UDim2.new(0, 8, 0, 8),
                Size = UDim2.new(1, -16, 0, 120),
                Image = "rbxassetid://4155801252",
                ZIndex = 16,
                Parent = ColorPicker
            })
            AddCorner(SatValPicker, 5)

            local SatValKnob = Create("Frame", {
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Position = UDim2.new(sat, -5, 1 - val, -5),
                Size = UDim2.new(0, 10, 0, 10),
                ZIndex = 17,
                Parent = SatValPicker
            })
            AddCorner(SatValKnob, 10)
            AddStroke(SatValKnob, Color3.fromRGB(255, 255, 255), 2)

            local HueSliderTrack = Create("ImageLabel", {
                Name = "HueTrack",
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Position = UDim2.new(0, 8, 0, 136),
                Size = UDim2.new(1, -16, 0, 14),
                Image = "rbxassetid://3641079629",
                ZIndex = 16,
                Parent = ColorPicker
            })
            AddCorner(HueSliderTrack, 4)

            local HueKnob = Create("Frame", {
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Position = UDim2.new(hue, -6, 0.5, -8),
                Size = UDim2.new(0, 12, 0, 20),
                ZIndex = 17,
                Parent = HueSliderTrack
            })
            AddCorner(HueKnob, 4)
            AddStroke(HueKnob, Color3.fromRGB(200, 200, 200), 1)

            local ColorPickerHeight = 160

            ColorPicker.Size = UDim2.new(1, 0, 0, 0)

            local function UpdateColor()
                currentColor = Color3.fromHSV(hue, sat, val)
                ColorPreview.BackgroundColor3 = currentColor
                SatValPicker.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
                SatValKnob.Position = UDim2.new(sat, -5, 1 - val, -5)
                HueKnob.Position = UDim2.new(hue, -6, 0.5, -8)
                callback(currentColor)
            end

            local draggingSV = false
            local draggingHue = false

            SatValPicker.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingSV = true
                end
            end)

            HueSliderTrack.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingHue = true
                end
            end)

            UserInputService.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement then
                    if draggingSV then
                        local svPos = SatValPicker.AbsolutePosition
                        local svSize = SatValPicker.AbsoluteSize
                        sat = math.clamp((input.Position.X - svPos.X) / svSize.X, 0, 1)
                        val = 1 - math.clamp((input.Position.Y - svPos.Y) / svSize.Y, 0, 1)
                        UpdateColor()
                    elseif draggingHue then
                        local huePos = HueSliderTrack.AbsolutePosition
                        local hueSize = HueSliderTrack.AbsoluteSize
                        hue = math.clamp((input.Position.X - huePos.X) / hueSize.X, 0, 1)
                        UpdateColor()
                    end
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingSV = false
                    draggingHue = false
                end
            end)

            ColorPreview.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                if isOpen then
                    ColorPicker.Visible = true
                    Tween(ColorPicker, {Size = UDim2.new(1, 0, 0, ColorPickerHeight)}, 0.25, Enum.EasingStyle.Back)
                    ColorFrame.ZIndex = 5
                else
                    Tween(ColorPicker, {Size = UDim2.new(1, 0, 0, 0)}, 0.2)
                    task.wait(0.2)
                    ColorPicker.Visible = false
                    ColorFrame.ZIndex = 1
                end
            end)

            ColorFrame.MouseEnter:Connect(function()
                Tween(ColorFrame, {BackgroundColor3 = Theme.ElementBackgroundHover}, 0.2)
            end)
            ColorFrame.MouseLeave:Connect(function()
                Tween(ColorFrame, {BackgroundColor3 = Theme.ElementBackground}, 0.2)
            end)

            local ColorObj = {}
            function ColorObj:Set(color)
                currentColor = color
                hue, sat, val = Color3.toHSV(color)
                UpdateColor()
            end
            function ColorObj:Get()
                return currentColor
            end

            return ColorObj
        end

        function Tab:CreateLabel(labelOptions)
            local text = labelOptions.Text or "Label"

            local LabelFrame = Create("Frame", {
                Name = "Label",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 28),
                Parent = Page
            })

            Create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Text = text,
                TextColor3 = Theme.TextDim,
                TextSize = 12,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = LabelFrame
            })

            local LabelObj = {}
            function LabelObj:Set(newText)
                LabelFrame:FindFirstChildWhichIsA("TextLabel").Text = newText
            end

            return LabelObj
        end

        if #Tabs == 1 then
            SelectTab()
        end

        return Tab
    end

    return Window
end

local GlowFrame = Create("Frame", {
    Name = "GlowFrame",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 0,
    Parent = ScreenGui
})

local AccentGlowEffect = Create("ImageLabel", {
    Name = "Glow",
    BackgroundTransparency = 1,
    Position = UDim2.new(0.5, -200, 0, -100),
    Size = UDim2.new(0, 400, 0, 300),
    Image = "rbxassetid://6015897843",
    ImageColor3 = Theme.Accent,
    ImageTransparency = 0.92,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(49, 49, 450, 450),
    ZIndex = 0,
    Parent = GlowFrame
})

return Library