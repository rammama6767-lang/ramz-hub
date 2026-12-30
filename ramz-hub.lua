-- RamzHub v8
-- Client-side only. Delta/Fluxus HP.
-- Hitbox fixed: part terpisah, gak melayang. ESP lengkap.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local CONFIG = {
    GUI_SIZE = UDim2.new(0, 640, 0, 460),
    GUI_POS = UDim2.new(0.5, -320, 0.5, -230),
    MAX_SIZE = UDim2.new(0, 900, 0, 620),
    MAX_POS = UDim2.new(0.5, -450, 0.5, -310),
    BG_COLOR = Color3.fromRGB(18, 18, 22),
    SIDEBAR_COLOR = Color3.fromRGB(24, 24, 30),
    ACCENT_COLOR = Color3.fromRGB(0, 150, 255),
    TEXT_COLOR = Color3.fromRGB(230, 230, 235),
    MUTED_COLOR = Color3.fromRGB(140, 140, 150),
    GREEN = Color3.fromRGB(40, 200, 100),
    RED = Color3.fromRGB(220, 50, 50),
    ICON_COLOR = Color3.fromRGB(30, 30, 42),
}

local logs = {}
local function addLog(text)
    table.insert(logs, os.date("%H:%M:%S") .. " — " .. text)
    if #logs > 50 then table.remove(logs, 1) end
    print("[RamzHub] " .. text)
end

-- ============================================
-- GUI ROOT
-- ============================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RamzHub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = CONFIG.GUI_SIZE
mainFrame.Position = CONFIG.GUI_POS
mainFrame.BackgroundColor3 = CONFIG.BG_COLOR
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(60, 60, 80)
mainStroke.Thickness = 1
mainStroke.Transparency = 0.5
mainStroke.Parent = mainFrame

local isMaximized = false

-- ============================================
-- TOP BAR
-- ============================================

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 32)
topBar.BackgroundTransparency = 1
topBar.Parent = mainFrame

local function makeWindowBtn(text, posX, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 28, 0, 28)
    btn.Position = UDim2.new(1, posX, 0, 2)
    btn.BackgroundColor3 = color
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = topBar

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ============================================
-- ICON MINIMIZE
-- ============================================

local iconFrame = Instance.new("Frame")
iconFrame.Size = UDim2.new(0, 48, 0, 48)
iconFrame.Position = UDim2.new(0, 20, 0.5, -24)
iconFrame.BackgroundColor3 = CONFIG.ICON_COLOR
iconFrame.BorderSizePixel = 0
iconFrame.Visible = false
iconFrame.Active = true
iconFrame.Parent = screenGui

local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(0, 10)
iconCorner.Parent = iconFrame

local iconStroke = Instance.new("UIStroke")
iconStroke.Color = CONFIG.ACCENT_COLOR
iconStroke.Thickness = 2
iconStroke.Transparency = 0.3
iconStroke.Parent = iconFrame

local iconButton = Instance.new("TextButton")
iconButton.Size = UDim2.new(1, 0, 1, 0)
iconButton.BackgroundTransparency = 1
iconButton.Text = ""
iconButton.AutoButtonColor = false
iconButton.Parent = iconFrame

local iconItem = Instance.new("Frame")
iconItem.Size = UDim2.new(0, 24, 0, 24)
iconItem.Position = UDim2.new(0.5, -12, 0.5, -12)
iconItem.BackgroundColor3 = CONFIG.ACCENT_COLOR
iconItem.BorderSizePixel = 0
iconItem.Parent = iconFrame

local iconItemCorner = Instance.new("UICorner")
iconItemCorner.CornerRadius = UDim.new(0, 5)
iconItemCorner.Parent = iconItem

local iconDragging = false
local iconMoved = false
local iconDragStart, iconStartPos

iconButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        iconDragging = true
        iconMoved = false
        iconDragStart = input.Position
        iconStartPos = iconFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not iconDragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - iconDragStart
        if delta.Magnitude > 10 then
            iconMoved = true
            iconFrame.Position = UDim2.new(
                iconStartPos.X.Scale, iconStartPos.X.Offset + delta.X,
                iconStartPos.Y.Scale, iconStartPos.Y.Offset + delta.Y
            )
        end
    end
end)

iconButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        iconDragging = false
    end
end)

iconButton.Activated:Connect(function()
    if not iconMoved then
        iconFrame.Visible = false
        mainFrame.Visible = true
    end
end)

-- ============================================
-- CLOSE (X)
-- ============================================

makeWindowBtn("×", -34, CONFIG.RED, function()
    local confirm = Instance.new("Frame")
    confirm.Size = UDim2.new(0, 300, 0, 140)
    confirm.Position = UDim2.new(0.5, -150, 0.5, -70)
    confirm.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    confirm.BorderSizePixel = 0
    confirm.ZIndex = 50
    confirm.Parent = screenGui

    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 10)
    cc.Parent = confirm

    local cs = Instance.new("UIStroke")
    cs.Color = Color3.fromRGB(80, 80, 100)
    cs.Thickness = 1
    cs.Parent = confirm

    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -20, 0, 60)
    msg.Position = UDim2.new(0, 10, 0, 14)
    msg.BackgroundTransparency = 1
    msg.Text = "Are you sure you want to close?"
    msg.TextColor3 = CONFIG.TEXT_COLOR
    msg.TextScaled = true
    msg.Font = Enum.Font.Gotham
    msg.TextWrapped = true
    msg.ZIndex = 51
    msg.Parent = confirm

    local yesBtn = Instance.new("TextButton")
    yesBtn.Size = UDim2.new(0, 120, 0, 36)
    yesBtn.Position = UDim2.new(0, 20, 0, 90)
    yesBtn.BackgroundColor3 = CONFIG.RED
    yesBtn.BorderSizePixel = 0
    yesBtn.Text = "Yes"
    yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    yesBtn.TextScaled = true
    yesBtn.Font = Enum.Font.GothamBold
    yesBtn.ZIndex = 51
    yesBtn.Parent = confirm

    local yc = Instance.new("UICorner")
    yc.CornerRadius = UDim.new(0, 8)
    yc.Parent = yesBtn

    local noBtn = Instance.new("TextButton")
    noBtn.Size = UDim2.new(0, 120, 0, 36)
    noBtn.Position = UDim2.new(0, 160, 0, 90)
    noBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
    noBtn.BorderSizePixel = 0
    noBtn.Text = "No"
    noBtn.TextColor3 = CONFIG.TEXT_COLOR
    noBtn.TextScaled = true
    noBtn.Font = Enum.Font.GothamBold
    noBtn.ZIndex = 51
    noBtn.Parent = confirm

    local nc = Instance.new("UICorner")
    nc.CornerRadius = UDim.new(0, 8)
    nc.Parent = noBtn

    yesBtn.MouseButton1Click:Connect(function()
        confirm:Destroy()
        screenGui:Destroy()
    end)

    noBtn.MouseButton1Click:Connect(function()
        confirm:Destroy()
    end)
end)

makeWindowBtn("_", -68, Color3.fromRGB(80, 80, 95), function()
    mainFrame.Visible = false
    iconFrame.Visible = true
end)

makeWindowBtn("[]", -102, CONFIG.ACCENT_COLOR, function()
    isMaximized = not isMaximized
    mainFrame.Size = isMaximized and CONFIG.MAX_SIZE or CONFIG.GUI_SIZE
    mainFrame.Position = isMaximized and CONFIG.MAX_POS or CONFIG.GUI_POS
end)

-- ============================================
-- SIDEBAR
-- ============================================

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 160, 1, -32)
sidebar.Position = UDim2.new(0, 0, 0, 32)
sidebar.BackgroundColor3 = CONFIG.SIDEBAR_COLOR
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame

local sidebarCorner = Instance.new("UICorner")
sidebarCorner.CornerRadius = UDim.new(0, 12)
sidebarCorner.Parent = sidebar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -16, 0, 40)
titleLabel.Position = UDim2.new(0, 8, 0, 4)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Ramz Hub"
titleLabel.TextColor3 = CONFIG.TEXT_COLOR
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = sidebar

local sidebarItems = {"Home", "Main", "ESP", "Players", "Logs", "Settings"}
local sidebarButtons = {}
local pages = {}

for i, name in ipairs(sidebarItems) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 34)
    btn.Position = UDim2.new(0, 8, 0, 50 + (i - 1) * 38)
    btn.BackgroundColor3 = (name == "Home") and CONFIG.ACCENT_COLOR or Color3.fromRGB(0, 0, 0)
    btn.BackgroundTransparency = (name == "Home") and 0 or 1
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = CONFIG.TEXT_COLOR
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = sidebar

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.Parent = btn

    sidebarButtons[name] = btn
end

-- ============================================
-- CONTENT
-- ============================================

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -176, 1, -44)
content.Position = UDim2.new(0, 168, 0, 38)
content.BackgroundTransparency = 1
content.Parent = mainFrame

-- ============================================
-- HOME PAGE
-- ============================================

local homePage = Instance.new("Frame")
homePage.Size = UDim2.new(1, 0, 1, 0)
homePage.BackgroundTransparency = 1
homePage.Parent = content
pages["Home"] = homePage

local avatarFrame = Instance.new("Frame")
avatarFrame.Size = UDim2.new(0, 140, 0, 140)
avatarFrame.Position = UDim2.new(0, 10, 0, 10)
avatarFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
avatarFrame.BorderSizePixel = 0
avatarFrame.Parent = homePage

local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(0, 10)
avatarCorner.Parent = avatarFrame

local avatarImage = Instance.new("ImageLabel")
avatarImage.Size = UDim2.new(1, -8, 1, -8)
avatarImage.Position = UDim2.new(0, 4, 0, 4)
avatarImage.BackgroundTransparency = 1
avatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
avatarImage.ScaleType = Enum.ScaleType.Fit
avatarImage.Parent = avatarFrame

local avCorner = Instance.new("UICorner")
avCorner.CornerRadius = UDim.new(0, 8)
avCorner.Parent = avatarImage

local function makeInfoField(parent, posY, labelText, valueText)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 120, 0, 24)
    label.Position = UDim2.new(0, 170, 0, posY)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = CONFIG.MUTED_COLOR
    label.TextScaled = true
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent

    local value = Instance.new("TextLabel")
    value.Size = UDim2.new(1, -310, 0, 24)
    value.Position = UDim2.new(0, 295, 0, posY)
    value.BackgroundTransparency = 1
    value.Text = valueText
    value.TextColor3 = CONFIG.TEXT_COLOR
    value.TextScaled = true
    value.Font = Enum.Font.GothamBold
    value.TextXAlignment = Enum.TextXAlignment.Left
    value.Parent = parent

    return value
end

makeInfoField(homePage, 14,  "Username", player.Name)
makeInfoField(homePage, 44,  "Display Name", player.DisplayName)
makeInfoField(homePage, 74,  "User ID", tostring(player.UserId))
makeInfoField(homePage, 104, "Account Age", tostring(player.AccountAge) .. " days")

local joinDate = "Unknown"
local joinYear = "Unknown"
pcall(function()
    local ok, date = pcall(function()
        return DateTime.fromUnixTimestamp(os.time() - player.AccountAge * 86400):FormatLocalTime("DD MMMM YYYY", "en-us")
    end)
    if ok and date then
        joinDate = date
        joinYear = tostring(tonumber(joinDate:match("%d%d%d%d")) or "Unknown")
    end
end)

makeInfoField(homePage, 134, "Join Date", joinDate)
makeInfoField(homePage, 164, "Join Year", joinYear)
makeInfoField(homePage, 194, "Place Joined", tostring(game.PlaceId))
makeInfoField(homePage, 224, "Server Players", tostring(#Players:GetPlayers()))

local statusBadge = Instance.new("TextLabel")
statusBadge.Size = UDim2.new(0, 140, 0, 28)
statusBadge.Position = UDim2.new(0, 10, 0, 162)
statusBadge.BackgroundColor3 = CONFIG.ACCENT_COLOR
statusBadge.BorderSizePixel = 0
statusBadge.Text = "Verified Player"
statusBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
statusBadge.TextScaled = true
statusBadge.Font = Enum.Font.GothamBold
statusBadge.Parent = homePage

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 8)
statusCorner.Parent = statusBadge

-- ============================================
-- MAIN PAGE — HITBOX + SPEED + JUMP + INFJUMP + NOCLIP + AUTO DODGE
-- ============================================

local mainPage = Instance.new("Frame")
mainPage.Size = UDim2.new(1, 0, 1, 0)
mainPage.BackgroundTransparency = 1
mainPage.Visible = false
mainPage.Parent = content
pages["Main"] = mainPage

-- Hitbox (FIXED: part terpisah, gak melayang)
local hitboxActive = false
local hitboxSize = 20
local hitboxPart = nil

local function removeHitbox()
    if hitboxPart and hitboxPart.Parent then hitboxPart:Destroy() end
    hitboxPart = nil
end

local function applyHitbox()
    removeHitbox()
    if not hitboxActive then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local part = Instance.new("Part")
    part.Name = "RamzHitbox"
    part.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
    part.Transparency = 0.6
    part.Color = CONFIG.ACCENT_COLOR
    part.CanCollide = false
    part.Massless = true
    part.Anchored = false
    part.Parent = char
    part.CFrame = hrp.CFrame

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = hrp
    weld.Part1 = part
    weld.Parent = part

    hitboxPart = part
end

local hitboxBtn = Instance.new("TextButton")
hitboxBtn.Size = UDim2.new(1, -20, 0, 40)
hitboxBtn.Position = UDim2.new(0, 10, 0, 10)
hitboxBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
hitboxBtn.BorderSizePixel = 0
hitboxBtn.Text = "Hitbox — OFF"
hitboxBtn.TextColor3 = CONFIG.TEXT_COLOR
hitboxBtn.TextScaled = true
hitboxBtn.Font = Enum.Font.GothamBold
hitboxBtn.Parent = mainPage

local hitboxCorner = Instance.new("UICorner")
hitboxCorner.CornerRadius = UDim.new(0, 10)
hitboxCorner.Parent = hitboxBtn

hitboxBtn.MouseButton1Click:Connect(function()
    hitboxActive = not hitboxActive
    hitboxBtn.BackgroundColor3 = hitboxActive and CONFIG.GREEN or Color3.fromRGB(50, 50, 65)
    hitboxBtn.Text = hitboxActive and ("Hitbox — ON (" .. hitboxSize .. ")") or "Hitbox — OFF"
    applyHitbox()
    addLog("Hitbox: " .. (hitboxActive and "ON" or "OFF"))
end)

-- Speed
local speedVal = 16
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 120, 0, 24)
speedLabel.Position = UDim2.new(0, 10, 0, 60)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed: 16"
speedLabel.TextColor3 = CONFIG.MUTED_COLOR
speedLabel.TextScaled = true
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = mainPage

local speedMinus = Instance.new("TextButton")
speedMinus.Size = UDim2.new(0, 36, 0, 36)
speedMinus.Position = UDim2.new(0, 140, 0, 54)
speedMinus.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
speedMinus.BorderSizePixel = 0
speedMinus.Text = "-"
speedMinus.TextColor3 = CONFIG.TEXT_COLOR
speedMinus.TextScaled = true
speedMinus.Font = Enum.Font.GothamBold
speedMinus.Parent = mainPage

local speedPlus = Instance.new("TextButton")
speedPlus.Size = UDim2.new(0, 36, 0, 36)
speedPlus.Position = UDim2.new(0, 180, 0, 54)
speedPlus.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
speedPlus.BorderSizePixel = 0
speedPlus.Text = "+"
speedPlus.TextColor3 = CONFIG.TEXT_COLOR
speedPlus.TextScaled = true
speedPlus.Font = Enum.Font.GothamBold
speedPlus.Parent = mainPage

local function applySpeed()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = speedVal end
    speedLabel.Text = "Speed: " .. speedVal
end

speedMinus.MouseButton1Click:Connect(function()
    speedVal = math.max(8, speedVal - 4)
    applySpeed()
end)
speedPlus.MouseButton1Click:Connect(function()
    speedVal = math.min(200, speedVal + 4)
    applySpeed()
end)

-- Jump
local jumpVal = 50
local jumpLabel = Instance.new("TextLabel")
jumpLabel.Size = UDim2.new(0, 120, 0, 24)
jumpLabel.Position = UDim2.new(0, 10, 0, 100)
jumpLabel.BackgroundTransparency = 1
jumpLabel.Text = "Jump: 50"
jumpLabel.TextColor3 = CONFIG.MUTED_COLOR
jumpLabel.TextScaled = true
jumpLabel.Font = Enum.Font.Gotham
jumpLabel.TextXAlignment = Enum.TextXAlignment.Left
jumpLabel.Parent = mainPage

local jumpMinus = Instance.new("TextButton")
jumpMinus.Size = UDim2.new(0, 36, 0, 36)
jumpMinus.Position = UDim2.new(0, 140, 0, 94)
jumpMinus.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
jumpMinus.BorderSizePixel = 0
jumpMinus.Text = "-"
jumpMinus.TextColor3 = CONFIG.TEXT_COLOR
jumpMinus.TextScaled = true
jumpMinus.Font = Enum.Font.GothamBold
jumpMinus.Parent = mainPage

local jumpPlus = Instance.new("TextButton")
jumpPlus.Size = UDim2.new(0, 36, 0, 36)
jumpPlus.Position = UDim2.new(0, 180, 0, 94)
jumpPlus.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
jumpPlus.BorderSizePixel = 0
jumpPlus.Text = "+"
jumpPlus.TextColor3 = CONFIG.TEXT_COLOR
jumpPlus.TextScaled = true
jumpPlus.Font = Enum.Font.GothamBold
jumpPlus.Parent = mainPage

local function applyJump()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = jumpVal end
    jumpLabel.Text = "Jump: " .. jumpVal
end

jumpMinus.MouseButton1Click:Connect(function()
    jumpVal = math.max(50, jumpVal - 10)
    applyJump()
end)
jumpPlus.MouseButton1Click:Connect(function()
    jumpVal = math.min(300, jumpVal + 10)
    applyJump()
end)

-- Infinite Jump
local infJumpActive = false
local infJumpBtn = Instance.new("TextButton")
infJumpBtn.Size = UDim2.new(1, -20, 0, 36)
infJumpBtn.Position = UDim2.new(0, 10, 0, 140)
infJumpBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
infJumpBtn.BorderSizePixel = 0
infJumpBtn.Text = "Infinite Jump — OFF"
infJumpBtn.TextColor3 = CONFIG.TEXT_COLOR
infJumpBtn.TextScaled = true
infJumpBtn.Font = Enum.Font.GothamBold
infJumpBtn.Parent = mainPage

local infJumpCorner = Instance.new("UICorner")
infJumpCorner.CornerRadius = UDim.new(0, 10)
infJumpCorner.Parent = infJumpBtn

infJumpBtn.MouseButton1Click:Connect(function()
    infJumpActive = not infJumpActive
    infJumpBtn.BackgroundColor3 = infJumpActive and CONFIG.GREEN or Color3.fromRGB(50, 50, 65)
    infJumpBtn.Text = infJumpActive and "Infinite Jump — ON" or "Infinite Jump — OFF"
    addLog("Infinite Jump: " .. (infJumpActive and "ON" or "OFF"))
end)

UserInputService.JumpRequest:Connect(function()
    if infJumpActive then
        local char = player.Character
        if char then
            local 