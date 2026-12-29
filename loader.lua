local CONFIG = {
    WorkerUrl = "",   -- unset until deployed, e.g. https://driveemp-ks.<subdomain>.workers.dev
    KeyLink   = "https://work.ink/3gDJ/driving-empire-tenacity-hub-ks",   -- unset until you create the Work.ink link
    KeyFile   = "DriveEMPTHkey.txt",
}

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local httpRequest = (syn and syn.request) or http_request or request

local PURPLE = Color3.fromRGB(138, 92, 246)
local TEAL = Color3.fromRGB(45, 212, 191)
local BG = Color3.fromRGB(17, 17, 24)
local FIELD = Color3.fromRGB(28, 28, 38)
local TEXT = Color3.fromRGB(236, 236, 245)
local MUTED = Color3.fromRGB(150, 150, 170)

local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do inst[k] = v end
    inst.Parent = parent
    return inst
end

local function corner(parent, radius)
    make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local root = (gethui and gethui()) or game:GetService("CoreGui")
local old = root:FindFirstChild("TenacityDriveEMPKS")
if old then old:Destroy() end

local gui = make("ScreenGui", {
    Name = "TenacityDriveEMPKS",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, root)

local card = make("Frame", {
    Size = UDim2.fromOffset(360, 224),
    Position = UDim2.new(0.5, -180, 0.5, -112),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    Active = true,
}, gui)
corner(card, 12)

local stroke = make("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1) }, card)
local gradient = make("UIGradient", { Color = ColorSequence.new(PURPLE, TEAL) }, stroke)
TweenService:Create(gradient, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
    { Rotation = 360 }):Play()

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundTransparency = 1,
    Active = true,
}, card)

local title = make("TextLabel", {
    Size = UDim2.new(1, -60, 0, 22),
    Position = UDim2.fromOffset(18, 10),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = Color3.new(1, 1, 1),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Tenacity Keysystem",
}, header)
make("UIGradient", { Color = ColorSequence.new(PURPLE, TEAL) }, title)

make("TextLabel", {
    Size = UDim2.new(1, -60, 0, 14),
    Position = UDim2.fromOffset(18, 32),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = MUTED,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Drive EMP",
}, header)

local close = make("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -38, 0, 12),
    BackgroundColor3 = FIELD,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = MUTED,
    Text = "X",
}, header)
corner(close, 8)

local box = make("TextBox", {
    Size = UDim2.new(1, -36, 0, 40),
    Position = UDim2.fromOffset(18, 66),
    BackgroundColor3 = FIELD,
    BorderSizePixel = 0,
    ClearTextOnFocus = false,
    Font = Enum.Font.Code,
    TextSize = 13,
    TextColor3 = TEXT,
    PlaceholderColor3 = MUTED,
    PlaceholderText = "Paste your key here",
    Text = "",
    ClipsDescendants = true,
}, card)
corner(box, 8)

local function button(text, x, accent)
    local b = make("TextButton", {
        Size = UDim2.fromOffset(156, 38),
        Position = UDim2.fromOffset(x, 120),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Color3.new(1, 1, 1),
        Text = text,
    }, card)
    corner(b, 8)
    return b
end

local getKey = button("Get Key", 18, PURPLE)
local submit = button("Unlock", 186, Color3.fromRGB(20, 160, 145))

local status = make("TextLabel", {
    Size = UDim2.new(1, -36, 0, 44),
    Position = UDim2.fromOffset(18, 168),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextWrapped = true,
    TextColor3 = MUTED,
    Text = "",
}, card)

local connections = {}
local dragInput, dragStart, startPos

table.insert(connections, header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput, dragStart, startPos = input, input.Position, card.Position
    end
end))

table.insert(connections, UserInputService.InputChanged:Connect(function(input)
    if not dragInput then return end
    local mouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement
    if mouse or input == dragInput then
        local d = input.Position - dragStart
        card.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end))

table.insert(connections, UserInputService.InputEnded:Connect(function(input)
    if dragInput and (input == dragInput or input.UserInputType == dragInput.UserInputType) then
        dragInput = nil
    end
end))

gui.Destroying:Connect(function()
    for _, c in ipairs(connections) do c:Disconnect() end
end)

local function setStatus(text, color)
    status.Text = text
    status.TextColor3 = color or MUTED
end

local RED = Color3.fromRGB(248, 113, 113)

local function readSavedKey()
    if not (isfile and readfile) then return nil end
    local ok, data = pcall(function()
        return isfile(CONFIG.KeyFile) and readfile(CONFIG.KeyFile) or nil
    end)
    return ok and data or nil
end

local busy = false

local function tryKey(raw)
    if busy then return end
    local key = (raw or ""):gsub("%s+", "")
    if key == "" then return setStatus("Enter a key first.", RED) end
    if CONFIG.WorkerUrl == "" then return setStatus("WorkerUrl is not set in loader.lua.", RED) end
    if not httpRequest then return setStatus("Your executor has no request function.", RED) end

    busy = true
    setStatus("Checking key...")
    local ok, res = pcall(httpRequest, {
        Url = CONFIG.WorkerUrl .. "/?key=" .. HttpService:UrlEncode(key),
        Method = "GET",
    })
    busy = false
    if not gui.Parent then return end

    if not ok or type(res) ~= "table" then
        return setStatus("Request failed. Try again.", RED)
    end
    if res.StatusCode == 403 then
        if delfile and isfile and isfile(CONFIG.KeyFile) and readSavedKey() == key then
            pcall(delfile, CONFIG.KeyFile)
        end
        return setStatus("Key is invalid or expired. Get a new one.", RED)
    end
    if res.StatusCode ~= 200 or type(res.Body) ~= "string" or res.Body == "" then
        return setStatus("Server error " .. tostring(res.StatusCode) .. ": "
            .. tostring(res.Body):sub(1, 80), RED)
    end

    local chunk, err = loadstring(res.Body)
    if not chunk then
        warn("[Tenacity] compile error: " .. tostring(err))
        return setStatus("Script failed to compile, see console (F9).", RED)
    end

    if writefile then pcall(writefile, CONFIG.KeyFile, key) end
    gui:Destroy()
    chunk()
end

submit.Activated:Connect(function() tryKey(box.Text) end)
close.Activated:Connect(function() gui:Destroy() end)
getKey.Activated:Connect(function()
    if CONFIG.KeyLink == "" then return setStatus("KeyLink is not set in loader.lua.", RED) end
    if setclipboard then
        setclipboard(CONFIG.KeyLink)
        setStatus("Link copied. Open it in your browser.", TEAL)
    else
        box.Text = CONFIG.KeyLink
        setStatus("Copy the link from the box.", TEAL)
    end
end)

local saved = readSavedKey()
if saved then
    box.Text = saved
    task.spawn(tryKey, saved)
end
