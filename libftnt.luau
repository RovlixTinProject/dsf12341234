local NotifyFTGui = nil
local notifContainer = nil

local N_W = 280
local N_H = 64
local N_P = 10

local function NT_InitNotifyFT()
    if NotifyFTGui and NotifyFTGui.Parent then return end
    
    local parent = (gethui and gethui()) or CoreGui or LP:WaitForChild("PlayerGui")
    
    NotifyFTGui = Instance.new("ScreenGui")
    NotifyFTGui.Name = "NT_Notifications"
    NotifyFTGui.ResetOnSpawn = false
    NotifyFTGui.IgnoreGuiInset = true
    NotifyFTGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    NotifyFTGui.DisplayOrder = 2147483647
    NotifyFTGui.Parent = parent
    
    notifContainer = Instance.new("Frame")
    notifContainer.Name = "Container"
    notifContainer.Size = UDim2.new(0, N_W + 20, 1, -20)
    notifContainer.Position = UDim2.new(1, -(N_W + 30), 0, 10)
    notifContainer.BackgroundTransparency = 1
    notifContainer.Parent = NotifyFTGui
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.VerticalAlignment = Enum.VerticalAlignment.Top
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.Parent = notifContainer
end

local function NT_NotifyFT_Show(title, content, duration)
    NT_InitNotifyFT()
    duration = duration or 5
    
    local panel = Instance.new("Frame")
    panel.Name = "NotifPanel"
    panel.Size = UDim2.new(0, N_W, 0, N_H)
    panel.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    panel.BorderSizePixel = 0
    panel.BackgroundTransparency = 1
    panel.Position = UDim2.new(0, 40, 0, 0)
    panel.Parent = notifContainer
    
    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 2)
    panelCorner.Parent = panel
    
    local panelStroke = Instance.new("UIStroke")
    panelStroke.Color = Color3.fromRGB(35, 35, 35)
    panelStroke.Thickness = 1
    panelStroke.Transparency = 1
    panelStroke.Parent = panel
    
    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.new(0.6, -N_P, 0, 14)
    logo.Position = UDim2.new(0, N_P, 0, 8)
    logo.BackgroundTransparency = 1
    logo.Font = Enum.Font.GothamBold
    logo.TextSize = 11
    logo.TextColor3 = Color3.fromRGB(220, 220, 220)
    logo.Text = title or "NeverTive"
    logo.TextXAlignment = Enum.TextXAlignment.Left
    logo.TextTransparency = 1
    logo.Parent = panel
    
    local version = Instance.new("TextLabel")
    version.Size = UDim2.new(0.4, -N_P, 0, 14)
    version.Position = UDim2.new(0.6, 0, 0, 8)
    version.BackgroundTransparency = 1
    version.Font = Enum.Font.Gotham
    version.TextSize = 9
    version.TextColor3 = Color3.fromRGB(70, 70, 70)
    version.Text = duration .. "s"
    version.TextXAlignment = Enum.TextXAlignment.Right
    version.TextTransparency = 1
    version.Parent = panel
    
    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, -N_P * 2, 0, 1)
    divider.Position = UDim2.new(0, N_P, 0, 28)
    divider.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    divider.BorderSizePixel = 0
    divider.BackgroundTransparency = 1
    divider.Parent = panel
    
    local contentLbl = Instance.new("TextLabel")
    contentLbl.Size = UDim2.new(1, -N_P * 2, 0, 16)
    contentLbl.Position = UDim2.new(0, N_P, 0, 34)
    contentLbl.BackgroundTransparency = 1
    contentLbl.Font = Enum.Font.Gotham
    contentLbl.TextSize = 10
    contentLbl.TextColor3 = Color3.fromRGB(140, 140, 140)
    contentLbl.Text = content or ""
    contentLbl.TextXAlignment = Enum.TextXAlignment.Left
    contentLbl.TextWrapped = true
    contentLbl.TextTransparency = 1
    contentLbl.Parent = panel
    
    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -N_P * 2, 0, 2)
    barBg.Position = UDim2.new(0, N_P, 1, -6)
    barBg.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    barBg.BorderSizePixel = 0
    barBg.BackgroundTransparency = 1
    barBg.Parent = panel
    
    local barBgCorner = Instance.new("UICorner")
    barBgCorner.CornerRadius = UDim.new(1, 0)
    barBgCorner.Parent = barBg
    
    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    barFill.BorderSizePixel = 0
    barFill.BackgroundTransparency = 1
    barFill.Parent = barBg
    
    local barFillCorner = Instance.new("UICorner")
    barFillCorner.CornerRadius = UDim.new(1, 0)
    barFillCorner.Parent = barFill
    
    task.spawn(function()
        for i = 1, 15 do
            local a = i / 15
            panel.BackgroundTransparency = 1 - a
            panelStroke.Transparency = 1 - a
            logo.TextTransparency = 1 - a
            version.TextTransparency = 1 - a
            divider.BackgroundTransparency = 1 - a
            contentLbl.TextTransparency = 1 - a
            barBg.BackgroundTransparency = 1 - a
            barFill.BackgroundTransparency = 1 - a
            panel.Position = UDim2.new(0, 40 - (40 * a), 0, 0)
            task.wait(0.015)
        end
    end)
    
    task.spawn(function()
        local startT = tick()
        while tick() - startT < duration do
            if not panel.Parent then return end
            local elapsed = tick() - startT
            local pct = math.clamp(elapsed / duration, 0, 1)
            barFill.Size = UDim2.new(pct, 0, 1, 0)
            local remain = math.max(duration - elapsed, 0)
            version.Text = string.format("%.1fs", remain)
            task.wait()
        end
    end)
    
    task.spawn(function()
        task.wait(duration)
        for i = 1, 15 do
            local a = i / 15
            panel.BackgroundTransparency = a
            panelStroke.Transparency = a
            logo.TextTransparency = a
            version.TextTransparency = a
            divider.BackgroundTransparency = a
            contentLbl.TextTransparency = a
            barBg.BackgroundTransparency = a
            barFill.BackgroundTransparency = a
            panel.Position = UDim2.new(0, 40 * a, 0, 0)
            task.wait(0.015)
        end
        panel:Destroy()
    end)
end

_G.NT_NotifyFT = NT_NotifyFT_Show

function NotifyFT(title, content, dur)
    NT_NotifyFT_Show(title, content, dur)
end

pcall(function()
    if Notification and Notification.new then
        local origNew = Notification.new
        Notification.new = function(self, data)
            if data and data.Title then
                NT_NotifyFT_Show(data.Title, data.Content or "", data.Duration or 5)
            end
            return origNew(self, data)
        end
    end
end)
