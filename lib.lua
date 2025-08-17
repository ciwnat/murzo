-- Roblox HUD/GUI Library
-- Usage: loadstring(game:HttpGet("your_library_url"))()

local Library = {}

-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Create ScreenGui
local function createScreenGui(name)
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = name
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    
    -- Try to parent to CoreGui, fallback to PlayerGui
    local success = pcall(function()
        screenGui.Parent = CoreGui
    end)
    
    if not success then
        screenGui.Parent = PlayerGui
    end
    
    return screenGui
end

-- Watermark functionality
function Library:CreateWatermark(config)
    config = config or {}
    local text = config.text or "discord.gg/Nurzo"
    local fps = config.showFPS or true
    local position = config.position or UDim2.new(0, 10, 0, 10)
    
    local screenGui = createScreenGui("WatermarkGui")
    
    -- Main watermark frame
    local watermarkFrame = Instance.new("Frame")
    watermarkFrame.Name = "WatermarkFrame"
    watermarkFrame.Size = UDim2.new(0, 200, 0, 25)
    watermarkFrame.Position = position
    watermarkFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    watermarkFrame.BorderSizePixel = 0
    watermarkFrame.Parent = screenGui
    
    -- Text label
    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "WatermarkText"
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.Position = UDim2.new(0, 0, 0, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = text .. " | FPS: 0"
    textLabel.TextColor3 = Color3.fromRGB(139, 69, 255) -- Purple color like in image
    textLabel.TextScaled = false
    textLabel.TextSize = 14
    textLabel.Font = Enum.Font.Code
    textLabel.TextXAlignment = Enum.TextXAlignment.Center
    textLabel.Parent = watermarkFrame
    
    -- FPS Counter
    if fps then
        local frameCount = 0
        local lastTime = tick()
        
        RunService.Heartbeat:Connect(function()
            frameCount = frameCount + 1
            local currentTime = tick()
            
            if currentTime - lastTime >= 1 then
                local fpsValue = math.floor(frameCount / (currentTime - lastTime))
                textLabel.Text = text .. " | FPS: " .. fpsValue
                
                -- Auto-resize frame based on text
                local textSize = textLabel.TextBounds
                watermarkFrame.Size = UDim2.new(0, textSize.X + 20, 0, 25)
                
                frameCount = 0
                lastTime = currentTime
            end
        end)
    end
    
    -- Make draggable
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    watermarkFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = watermarkFrame.Position
        end
    end)
    
    watermarkFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
            local delta = input.Position - dragStart
            watermarkFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    watermarkFrame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    return {
        Frame = watermarkFrame,
        UpdateText = function(newText)
            text = newText
        end,
        SetPosition = function(newPos)
            watermarkFrame.Position = newPos
        end,
        Destroy = function()
            screenGui:Destroy()
        end
    }
end

-- Main GUI Window
function Library:CreateWindow(config)
    config = config or {}
    local title = config.title or "GUI Library"
    local size = config.size or UDim2.new(0, 400, 0, 300)
    local position = config.position or UDim2.new(0.5, -200, 0.5, -150)
    
    local screenGui = createScreenGui("MainGui")
    
    -- Main frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = size
    mainFrame.Position = position
    mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui
    
    -- Title bar
    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 30)
    titleBar.Position = UDim2.new(0, 0, 0, 0)
    titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainFrame
    
    -- Title text
    local titleText = Instance.new("TextLabel")
    titleText.Name = "TitleText"
    titleText.Size = UDim2.new(1, -30, 1, 0)
    titleText.Position = UDim2.new(0, 10, 0, 0)
    titleText.BackgroundTransparency = 1
    titleText.Text = title
    titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleText.TextSize = 14
    titleText.Font = Enum.Font.SourceSansBold
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.Parent = titleBar
    
    -- Close button
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 20, 0, 20)
    closeButton.Position = UDim2.new(1, -25, 0, 5)
    closeButton.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    closeButton.BorderSizePixel = 0
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.TextSize = 12
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.Parent = titleBar
    
    -- Content frame
    local contentFrame = Instance.new("ScrollingFrame")
    contentFrame.Name = "ContentFrame"
    contentFrame.Size = UDim2.new(1, -20, 1, -40)
    contentFrame.Position = UDim2.new(0, 10, 0, 35)
    contentFrame.BackgroundTransparency = 1
    contentFrame.BorderSizePixel = 0
    contentFrame.ScrollBarThickness = 6
    contentFrame.ScrollBarImageColor3 = Color3.fromRGB(139, 69, 255)
    contentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    contentFrame.Parent = mainFrame
    
    -- Auto-resize canvas
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 5)
    layout.Parent = contentFrame
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        contentFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)
    
    -- Make window draggable
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end)
    
    titleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    titleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    -- Close functionality
    closeButton.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)
    
    -- Toggle visibility
    local visible = true
    
    -- Alt key toggle functionality
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.LeftAlt or input.KeyCode == Enum.KeyCode.RightAlt then
            visible = not visible
            mainFrame.Visible = visible
        end
    end)
    
    local window = {
        Frame = mainFrame,
        ContentFrame = contentFrame,
        Toggle = function()
            visible = not visible
            mainFrame.Visible = visible
        end,
        Destroy = function()
            screenGui:Destroy()
        end
    }
    
    -- Add elements methods
    function window:AddLabel(text)
        local label = Instance.new("TextLabel")
        label.Name = "Label"
        label.Size = UDim2.new(1, 0, 0, 25)
        label.BackgroundTransparency = 1
        label.Text = text or "Label"
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextSize = 14
        label.Font = Enum.Font.SourceSans
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = contentFrame
        
        return label
    end
    
    function window:AddButton(text, callback)
        local button = Instance.new("TextButton")
        button.Name = "Button"
        button.Size = UDim2.new(1, 0, 0, 30)
        button.BackgroundColor3 = Color3.fromRGB(139, 69, 255)
        button.BorderSizePixel = 0
        button.Text = text or "Button"
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.TextSize = 14
        button.Font = Enum.Font.SourceSansBold
        button.Parent = contentFrame
        
        button.MouseButton1Click:Connect(function()
            if callback then
                callback()
            end
        end)
        
        -- Hover effect
        button.MouseEnter:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(159, 89, 255)}):Play()
        end)
        
        button.MouseLeave:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(139, 69, 255)}):Play()
        end)
        
        return button
    end
    
    function window:AddCheckbox(text, default, callback)
        local checkboxFrame = Instance.new("Frame")
        checkboxFrame.Name = "CheckboxFrame"
        checkboxFrame.Size = UDim2.new(1, 0, 0, 25)
        checkboxFrame.BackgroundTransparency = 1
        checkboxFrame.Parent = contentFrame
        
        local checkbox = Instance.new("TextButton")
        checkbox.Name = "Checkbox"
        checkbox.Size = UDim2.new(0, 20, 0, 20)
        checkbox.Position = UDim2.new(0, 0, 0, 2.5)
        checkbox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        checkbox.BorderSizePixel = 1
        checkbox.BorderColor3 = Color3.fromRGB(100, 100, 100)
        checkbox.Text = ""
        checkbox.Parent = checkboxFrame
        
        local checkLabel = Instance.new("TextLabel")
        checkLabel.Name = "CheckLabel"
        checkLabel.Size = UDim2.new(1, -30, 1, 0)
        checkLabel.Position = UDim2.new(0, 25, 0, 0)
        checkLabel.BackgroundTransparency = 1
        checkLabel.Text = text or "Checkbox"
        checkLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        checkLabel.TextSize = 14
        checkLabel.Font = Enum.Font.SourceSans
        checkLabel.TextXAlignment = Enum.TextXAlignment.Left
        checkLabel.Parent = checkboxFrame
        
        local checked = default or false
        
        local function updateCheckbox()
            if checked then
                checkbox.BackgroundColor3 = Color3.fromRGB(139, 69, 255)
                checkbox.Text = "✓"
                checkbox.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                checkbox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                checkbox.Text = ""
            end
        end
        
        updateCheckbox()
        
        checkbox.MouseButton1Click:Connect(function()
            checked = not checked
            updateCheckbox()
            if callback then
                callback(checked)
            end
        end)
        
        return {
            Frame = checkboxFrame,
            SetValue = function(value)
                checked = value
                updateCheckbox()
            end,
            GetValue = function()
                return checked
            end
        }
    end
    
    function window:AddSlider(text, min, max, default, callback)
        local sliderFrame = Instance.new("Frame")
        sliderFrame.Name = "SliderFrame"
        sliderFrame.Size = UDim2.new(1, 0, 0, 45)
        sliderFrame.BackgroundTransparency = 1
        sliderFrame.Parent = contentFrame
        
        local sliderLabel = Instance.new("TextLabel")
        sliderLabel.Name = "SliderLabel"
        sliderLabel.Size = UDim2.new(1, 0, 0, 20)
        sliderLabel.BackgroundTransparency = 1
        sliderLabel.Text = (text or "Slider") .. ": " .. (default or min)
        sliderLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        sliderLabel.TextSize = 14
        sliderLabel.Font = Enum.Font.SourceSans
        sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
        sliderLabel.Parent = sliderFrame
        
        local sliderBG = Instance.new("Frame")
        sliderBG.Name = "SliderBG"
        sliderBG.Size = UDim2.new(1, 0, 0, 20)
        sliderBG.Position = UDim2.new(0, 0, 0, 22)
        sliderBG.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        sliderBG.BorderSizePixel = 0
        sliderBG.Parent = sliderFrame
        
        local sliderFill = Instance.new("Frame")
        sliderFill.Name = "SliderFill"
        sliderFill.Size = UDim2.new(0, 0, 1, 0)
        sliderFill.BackgroundColor3 = Color3.fromRGB(139, 69, 255)
        sliderFill.BorderSizePixel = 0
        sliderFill.Parent = sliderBG
        
        local value = default or min
        local dragging = false
        
        local function updateSlider()
            local percentage = (value - min) / (max - min)
            sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
            sliderLabel.Text = (text or "Slider") .. ": " .. math.floor(value * 100) / 100
        end
        
        updateSlider()
        
        sliderBG.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
            end
        end)
        
        sliderBG.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
                local percentage = math.clamp((input.Position.X - sliderBG.AbsolutePosition.X) / sliderBG.AbsoluteSize.X, 0, 1)
                value = min + (max - min) * percentage
                updateSlider()
                if callback then
                    callback(value)
                end
            end
        end)
        
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
        
        return {
            Frame = sliderFrame,
            SetValue = function(newValue)
                value = math.clamp(newValue, min, max)
                updateSlider()
            end,
            GetValue = function()
                return value
            end
        }
    end
    
    function window:AddTextbox(text, placeholder, callback)
        local textboxFrame = Instance.new("Frame")
        textboxFrame.Name = "TextboxFrame"
        textboxFrame.Size = UDim2.new(1, 0, 0, 45)
        textboxFrame.BackgroundTransparency = 1
        textboxFrame.Parent = contentFrame
        
        local textboxLabel = Instance.new("TextLabel")
        textboxLabel.Name = "TextboxLabel"
        textboxLabel.Size = UDim2.new(1, 0, 0, 20)
        textboxLabel.BackgroundTransparency = 1
        textboxLabel.Text = text or "Textbox"
        textboxLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        textboxLabel.TextSize = 14
        textboxLabel.Font = Enum.Font.SourceSans
        textboxLabel.TextXAlignment = Enum.TextXAlignment.Left
        textboxLabel.Parent = textboxFrame
        
        local textbox = Instance.new("TextBox")
        textbox.Name = "Textbox"
        textbox.Size = UDim2.new(1, 0, 0, 20)
        textbox.Position = UDim2.new(0, 0, 0, 22)
        textbox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        textbox.BorderSizePixel = 1
        textbox.BorderColor3 = Color3.fromRGB(100, 100, 100)
        textbox.Text = ""
        textbox.PlaceholderText = placeholder or "Enter text..."
        textbox.TextColor3 = Color3.fromRGB(255, 255, 255)
        textbox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
        textbox.TextSize = 14
        textbox.Font = Enum.Font.SourceSans
        textbox.TextXAlignment = Enum.TextXAlignment.Left
        textbox.ClearTextOnFocus = false
        textbox.Parent = textboxFrame
        
        textbox.FocusLost:Connect(function()
            if callback then
                callback(textbox.Text)
            end
        end)
        
        return {
            Frame = textboxFrame,
            Textbox = textbox,
            SetText = function(newText)
                textbox.Text = newText
            end,
            GetText = function()
                return textbox.Text
            end
        }
    end
    
    return window
end

-- Notification system
function Library:CreateNotification(config)
    config = config or {}
    local text = config.text or "Notification"
    local duration = config.duration or 3
    local type = config.type or "info" -- info, success, warning, error
    
    local colors = {
        info = Color3.fromRGB(70, 130, 180),
        success = Color3.fromRGB(50, 205, 50),
        warning = Color3.fromRGB(255, 165, 0),
        error = Color3.fromRGB(220, 20, 60)
    }
    
    local screenGui = createScreenGui("NotificationGui")
    
    local notification = Instance.new("Frame")
    notification.Name = "Notification"
    notification.Size = UDim2.new(0, 300, 0, 50)
    notification.Position = UDim2.new(1, -310, 0, 10)
    notification.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    notification.BorderSizePixel = 0
    notification.Parent = screenGui
    
    local colorBar = Instance.new("Frame")
    colorBar.Name = "ColorBar"
    colorBar.Size = UDim2.new(0, 4, 1, 0)
    colorBar.BackgroundColor3 = colors[type] or colors.info
    colorBar.BorderSizePixel = 0
    colorBar.Parent = notification
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "NotificationText"
    textLabel.Size = UDim2.new(1, -10, 1, 0)
    textLabel.Position = UDim2.new(0, 10, 0, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = text
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextSize = 14
    textLabel.Font = Enum.Font.SourceSans
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.TextWrapped = true
    textLabel.Parent = notification
    
    -- Slide in animation
    notification:TweenPosition(UDim2.new(1, -310, 0, 10), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3)
    
    -- Auto destroy
    task.wait(duration)
    notification:TweenPosition(UDim2.new(1, 10, 0, 10), Enum.EasingDirection.In, Enum.EasingStyle.Quad, 0.3)
    task.wait(0.3)
    screenGui:Destroy()
end

return Library
