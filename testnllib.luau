local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Theme = {
    bg        = Color3.fromRGB(14, 15, 19),
    bg2       = Color3.fromRGB(20, 21, 27),
    bg3       = Color3.fromRGB(26, 28, 35),
    border    = Color3.fromRGB(38, 40, 50),
    accent    = Color3.fromRGB(92, 112, 255),
    accent2   = Color3.fromRGB(116, 136, 255),
    text      = Color3.fromRGB(235, 238, 248),
    muted     = Color3.fromRGB(120, 126, 145),
    good      = Color3.fromRGB(78, 196, 126),
    bad       = Color3.fromRGB(214, 74, 74),
    font      = Enum.Font.Gotham,
    fontBold  = Enum.Font.GothamBold,
    radius    = 10,
}

local UI = {}

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function corner(obj, radius)
    new("UICorner", { CornerRadius = UDim.new(0, radius or Theme.radius) }, obj)
end

local function stroke(obj, color, thickness, transparency)
    return new("UIStroke", {
        Color = color or Theme.border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, obj)
end

local function padding(obj, all)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, all),
        PaddingBottom = UDim.new(0, all),
        PaddingLeft = UDim.new(0, all),
        PaddingRight = UDim.new(0, all),
    }, obj)
end

local function textLabel(props, parent)
    local p = {
        BackgroundTransparency = 1,
        TextColor3 = Theme.text,
        Font = Theme.font,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }
    for k, v in pairs(props) do p[k] = v end
    return new("TextLabel", p, parent)
end

local function makeToggle(parent, default, callback)
    local state = default or false
    local btn = new("TextButton", {
        Size = UDim2.new(0, 40, 0, 20),
        BackgroundColor3 = state and Theme.accent or Theme.bg3,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    corner(btn, 10)

    local knob = new("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, state and 22 or 2, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(245, 247, 255),
        BorderSizePixel = 0,
    }, btn)
    corner(knob, 8)

    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Theme.accent or Theme.bg3
        knob.Position = UDim2.new(0, state and 22 or 2, 0.5, -8)
        if callback then callback(state) end
    end)
    return { set = function(v) state = v; btn.BackgroundColor3 = state and Theme.accent or Theme.bg3; knob.Position = UDim2.new(0, state and 22 or 2, 0.5, -8) end }
end

local function makeSlider(parent, min, max, default, callback)
    local value = default or min
    local track = new("Frame", {
        Size = UDim2.new(0, 160, 0, 6),
        BackgroundColor3 = Theme.bg3,
        BorderSizePixel = 0,
    }, parent)
    corner(track, 3)

    local fill = new("Frame", {
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Theme.accent,
        BorderSizePixel = 0,
    }, track)
    corner(fill, 3)

    local knob = new("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new((value - min) / (max - min), -7, 0.5, -7),
        BackgroundColor3 = Color3.fromRGB(245, 247, 255),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, track)
    corner(knob, 7)

    local dragging = false
    local function update(x)
        local abs = track.AbsolutePosition.X
        local size = track.AbsoluteSize.X
        local t = math.clamp((x - abs) / size, 0, 1)
        value = min + (max - min) * t
        fill.Size = UDim2.new(t, 0, 1, 0)
        knob.Position = UDim2.new(t, -7, 0.5, -7)
        if callback then callback(value) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    return { get = function() return value end }
end

local function makeDropdown(parent, items, default, callback)
    local current = default or items[1]
    local frame = new("Frame", {
        Size = UDim2.new(0, 180, 0, 30),
        BackgroundColor3 = Theme.bg3,
        BorderSizePixel = 0,
    }, parent)
    corner(frame)
    stroke(frame)

    local label = textLabel({
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        Text = current,
    }, frame)

    local list = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 1, 4),
        BackgroundColor3 = Theme.bg2,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 10,
    }, frame)
    corner(list)
    stroke(list)

    for i, item in ipairs(items) do
        local btn = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            Position = UDim2.new(0, 0, 0, (i - 1) * 26),
            BackgroundTransparency = 1,
            Text = "  " .. item,
            TextColor3 = Theme.text,
            Font = Theme.font,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 11,
        }, list)
        btn.MouseButton1Click:Connect(function()
            current = item
            label.Text = item
            list.Visible = false
            list.Size = UDim2.new(1, 0, 0, 0)
            if callback then callback(item) end
        end)
    end

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local vis = not list.Visible
            list.Visible = vis
            list.Size = UDim2.new(1, 0, 0, vis and #items * 26 or 0)
        end
    end)

    return { get = function() return current end }
end

local function makeButton(parent, text, callback)
    local btn = new("TextButton", {
        Size = UDim2.new(0, 120, 0, 30),
        BackgroundColor3 = Theme.bg3,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = Theme.text,
        Font = Theme.font,
        TextSize = 13,
        AutoButtonColor = false,
    }, parent)
    corner(btn)
    stroke(btn)
    btn.MouseButton1Click:Connect(function() if callback then callback() end end)
    return btn
end

function UI:CreateWindow(title)
    local gui = new("ScreenGui", {
        Name = "NL_UI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, LocalPlayer:WaitForChild("PlayerGui"))

    local root = new("Frame", {
        Size = UDim2.new(0, 640, 0, 460),
        Position = UDim2.new(0.5, -320, 0.5, -230),
        BackgroundColor3 = Theme.bg,
        BorderSizePixel = 0,
    }, gui)
    corner(root, 14)
    stroke(root, Theme.border)

    local top = new("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = Theme.bg2,
        BorderSizePixel = 0,
    }, root)
    corner(top, 14)

    local logo = textLabel({
        Size = UDim2.new(0, 90, 1, 0),
        Position = UDim2.new(0, 16, 0, 0),
        Text = "NL",
        Font = Theme.fontBold,
        TextSize = 16,
        TextColor3 = Theme.text,
    }, top)

    local config = new("TextButton", {
        Size = UDim2.new(0, 140, 0, 26),
        Position = UDim2.new(1, -170, 0.5, -13),
        BackgroundColor3 = Theme.bg3,
        BorderSizePixel = 0,
        Text = "  diruared.hvh  ▾",
        TextColor3 = Theme.text,
        Font = Theme.font,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
    }, top)
    corner(config, 8)
    stroke(config)

    local sidebar = new("Frame", {
        Size = UDim2.new(0, 140, 1, -46),
        Position = UDim2.new(0, 0, 0, 46),
        BackgroundColor3 = Theme.bg2,
        BorderSizePixel = 0,
    }, root)

    local navHolder = new("Frame", {
        Size = UDim2.new(1, 0, 1, -60),
        BackgroundTransparency = 1,
    }, sidebar)

    local navLayout = new("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, navHolder)

    local pages = {}
    local activeNav = nil

    local profileBtn = new("TextButton", {
        Size = UDim2.new(1, -16, 0, 40),
        Position = UDim2.new(0, 8, 1, -48),
        BackgroundColor3 = Theme.bg3,
        BorderSizePixel = 0,
        Text = "  vitma\n  Lifetime",
        TextColor3 = Theme.text,
        Font = Theme.font,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
    }, sidebar)
    corner(profileBtn, 8)
    stroke(profileBtn)

    local content = new("Frame", {
        Size = UDim2.new(1, -140, 1, -46),
        Position = UDim2.new(0, 140, 0, 46),
        BackgroundColor3 = Theme.bg,
        BorderSizePixel = 0,
    }, root)

    local self = {}
    self.Gui = gui
    self.Root = root

    function self:AddTab(name, icon)
        local btn = new("TextButton", {
            Size = UDim2.new(1, -16, 0, 34),
            BackgroundColor3 = Theme.bg2,
            BorderSizePixel = 0,
            Text = "  " .. name,
            TextColor3 = Theme.muted,
            Font = Theme.font,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
        }, navHolder)
        corner(btn, 8)

        local page = new("Frame", {
            Size = UDim2.new(1, -24, 1, -24),
            Position = UDim2.new(0, 12, 0, 12),
            BackgroundTransparency = 1,
            Visible = false,
        }, content)

        local pageLayout = new("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, page)

        btn.MouseButton1Click:Connect(function()
            for _, p in pairs(pages) do p.Visible = false end
            page.Visible = true
            for _, b in ipairs(navHolder:GetChildren()) do
                if b:IsA("TextButton") then b.TextColor3 = Theme.muted end
            end
            btn.TextColor3 = Theme.text
            activeNav = name
        end)

        pages[#pages + 1] = page
        if not activeNav then btn:TriggerEvent("MouseButton1Click") end

        local tab = {}
        tab.Page = page

        function tab:AddSection(title)
            local sec = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
            }, page)

            local secLabel = textLabel({
                Size = UDim2.new(1, 0, 0, 22),
                Text = title,
                TextColor3 = Theme.muted,
                TextSize = 12,
            }, sec)

            local secInner = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                Position = UDim2.new(0, 0, 0, 24),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.bg2,
                BorderSizePixel = 0,
            }, sec)
            corner(secInner, 10)
            stroke(secInner)

            local innerLayout = new("UIListLayout", {
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, secInner)
            local innerPad = padding(secInner, 10)

            local s = { Frame = sec, Inner = secInner }
            return s
        end

        function tab:AddToggle(label, default, callback, section)
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
            }, section and section.Inner or page)
            local lbl = textLabel({
                Size = UDim2.new(1, -50, 1, 0),
                Text = label,
            }, row)
            local tog = makeToggle(row, default, callback)
            tog.Position = UDim2.new(1, -40, 0.5, -10)
            return tog
        end

        function tab:AddSlider(label, min, max, default, callback, section)
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, 42),
                BackgroundTransparency = 1,
            }, section and section.Inner or page)
            local lbl = textLabel({
                Size = UDim2.new(1, 0, 0, 18),
                Text = label,
            }, row)
            local slider = makeSlider(row, min, max, default, callback)
            slider.track = row:FindFirstChildOfClass("Frame")
            slider.track.Position = UDim2.new(0, 0, 0, 24)
            return slider
        end

        function tab:AddDropdown(label, items, default, callback, section)
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundTransparency = 1,
            }, section and section.Inner or page)
            local lbl = textLabel({
                Size = UDim2.new(0, 100, 1, 0),
                Text = label,
            }, row)
            local dd = makeDropdown(row, items, default, callback)
            dd.frame = row:FindFirstChildOfClass("Frame")
            dd.frame.Position = UDim2.new(1, -180, 0.5, -15)
            return dd
        end

        function tab:AddButton(label, callback, section)
            local b = makeButton(section and section.Inner or page, label, callback)
            return b
        end

        return tab
    end

    function self:AddPresetList(items, callback)
        local presetsBtn = new("TextButton", {
            Size = UDim2.new(0, 110, 0, 26),
            Position = UDim2.new(1, -300, 0.5, -13),
            BackgroundColor3 = Theme.bg3,
            BorderSizePixel = 0,
            Text = "  Presets ▾",
            TextColor3 = Theme.text,
            Font = Theme.font,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
        }, top)
        corner(presetsBtn, 8)
        stroke(presetsBtn)

        local list = new("Frame", {
            Size = UDim2.new(0, 220, 0, 0),
            Position = UDim2.new(1, -300, 1, 4),
            BackgroundColor3 = Theme.bg2,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 20,
        }, top)
        corner(list, 10)
        stroke(list)

        for i, it in ipairs(items) do
            local b = new("TextButton", {
                Size = UDim2.new(1, -16, 0, 28),
                Position = UDim2.new(0, 8, 0, 8 + (i - 1) * 30),
                BackgroundTransparency = 1,
                Text = "  " .. it,
                TextColor3 = Theme.text,
                Font = Theme.font,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 21,
            }, list)
            b.MouseButton1Click:Connect(function()
                list.Visible = false
                list.Size = UDim2.new(0, 220, 0, 0)
                if callback then callback(it) end
            end)
        end

        presetsBtn.MouseButton1Click:Connect(function()
            local vis = not list.Visible
            list.Visible = vis
            list.Size = UDim2.new(0, 220, 0, vis and (16 + #items * 30) or 0)
        end)
    end

    return self
end

return UI

