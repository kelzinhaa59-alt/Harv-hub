
-- HARV HUB V6 | MM2
-- Login Supabase + 5 abas + ESP visual
-- Interface mobile | Arceus Neo

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

-- SUPABASE
local SUPABASE_URL = "https://ulgwrvydgjrctwrqqdkn.supabase.co"
local SUPABASE_KEY = "sb_publishable_m_JfUxksdvDARaed6fSlwA_pAWLD8kB"

local httpRequest = request or http_request or (syn and syn.request)

local DEVICE_ID = "unknown"
pcall(function()
    DEVICE_ID = RbxAnalyticsService:GetClientId()
end)

-- INTERFACE
local Parent
pcall(function()
    Parent = gethui()
end)

if not Parent then
    Parent = Player:WaitForChild("PlayerGui")
end

pcall(function()
    local old = Parent:FindFirstChild("HARV_HUB")
    if old then old:Destroy() end
end)

local GUI = Instance.new("ScreenGui")
GUI.Name = "HARV_HUB"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = Parent

-- CORES
local RED = Color3.fromRGB(220, 35, 55)
local PURPLE = Color3.fromRGB(125, 75, 220)
local GREEN = Color3.fromRGB(80, 220, 130)
local DARK = Color3.fromRGB(12, 12, 16)
local PANEL = Color3.fromRGB(22, 22, 28)
local ITEM = Color3.fromRGB(32, 32, 40)
local WHITE = Color3.fromRGB(245, 245, 245)
local GRAY = Color3.fromRGB(155, 155, 165)

local ACCENT = RED
local compact = false
local notificationsEnabled = true

-- ESP
local espEnabled = false
local namesEnabled = true
local distanceEnabled = true
local espObjects = {}

-- FUNÇÕES
local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, obj)
end

local function outline(obj, color, thickness)
    create("UIStroke", {
        Color = color or ACCENT,
        Thickness = thickness or 1
    }, obj)
end

local function label(parent, text, size, pos, fontSize, color)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        Size = size,
        Position = pos,
        Font = Enum.Font.Gotham,
        TextSize = fontSize or 12,
        TextColor3 = color or WHITE,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true
    }, parent)
end

local function makeButton(parent, text, size, pos, color)
    local b = create("TextButton", {
        Size = size,
        Position = pos,
        BackgroundColor3 = color or ITEM,
        Text = text,
        TextColor3 = WHITE,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true
    }, parent)
    round(b, 7)
    return b
end

local function draggable(obj, handle)
    local dragging = false
    local startInput
    local startPosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPosition = obj.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - startInput
            obj.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- NOTIFICAÇÕES
local function notify(title, message)
    if not notificationsEnabled then return end

    local frame = create("Frame", {
        Size = UDim2.new(0, 235, 0, 65),
        Position = UDim2.new(1, 250, 0, 20),
        BackgroundColor3 = PANEL
    }, GUI)

    round(frame, 9)
    outline(frame, ACCENT, 1)

    label(frame, title, UDim2.new(1, -16, 0, 24),
        UDim2.new(0, 9, 0, 4), 12, ACCENT)

    label(frame, message, UDim2.new(1, -16, 0, 27),
        UDim2.new(0, 9, 0, 30), 10, WHITE)

    frame:TweenPosition(
        UDim2.new(1, -245, 0, 20),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        0.25,
        true
    )

    task.delay(2.5, function()
        if frame.Parent then
            frame:TweenPosition(
                UDim2.new(1, 250, 0, 20),
                Enum.EasingDirection.In,
                Enum.EasingStyle.Quad,
                0.25,
                true
            )
            task.wait(0.3)
            frame:Destroy()
        end
    end)
end

-- LOGIN
local Login = create("Frame", {
    Size = UDim2.new(0, 290, 0, 205),
    Position = UDim2.new(0.5, -145, 0.5, -102),
    BackgroundColor3 = DARK
}, GUI)

round(Login, 12)
outline(Login, RED, 1.5)

local LoginTop = create("Frame", {
    Size = UDim2.new(1, 0, 0, 43),
    BackgroundColor3 = PANEL
}, Login)
round(LoginTop, 10)

label(LoginTop, "HARV HUB", UDim2.new(1, -20, 1, 0),
    UDim2.new(0, 14, 0, 0), 18, RED).Font = Enum.Font.GothamBlack

label(Login, "Insira sua key para continuar",
    UDim2.new(1, -30, 0, 25),
    UDim2.new(0, 15, 0, 55), 12, GRAY)

local KeyBox = create("TextBox", {
    Size = UDim2.new(1, -30, 0, 38),
    Position = UDim2.new(0, 15, 0, 86),
    BackgroundColor3 = ITEM,
    PlaceholderText = "Digite sua key...",
    PlaceholderColor3 = GRAY,
    Text = "",
    TextColor3 = WHITE,
    TextSize = 13,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, Login)
round(KeyBox, 7)

local Verify = makeButton(Login, "VERIFICAR KEY",
    UDim2.new(1, -30, 0, 35),
    UDim2.new(0, 15, 0, 133), RED)

local LoginStatus = label(Login, "HARV HUB V6",
    UDim2.new(1, -30, 0, 20),
    UDim2.new(0, 15, 0, 174), 10, GRAY)

draggable(Login, LoginTop)

-- BOTÃO H
local Float = create("TextButton", {
    Name = "HARV_H",
    Size = UDim2.new(0, 48, 0, 48),
    Position = UDim2.new(0, 18, 0.5, -24),
    BackgroundColor3 = RED,
    Text = "H",
    TextColor3 = WHITE,
    TextSize = 23,
    Font = Enum.Font.GothamBlack,
    Visible = false
}, GUI)

round(Float, 50)
outline(Float, WHITE, 1)

-- PAINEL
local Main = create("Frame", {
    Size = UDim2.new(0, 365, 0, 320),
    Position = UDim2.new(0.5, -182, 0.5, -160),
    BackgroundColor3 = DARK,
    Visible = false
}, GUI)

round(Main, 12)
outline(Main, RED, 1.5)

local Top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 43),
    BackgroundColor3 = PANEL
}, Main)
round(Top, 10)

label(Top, "HARV HUB", UDim2.new(1, -70, 1, 0),
    UDim2.new(0, 13, 0, 0), 17, ACCENT).Font = Enum.Font.GothamBlack

local Close = makeButton(Top, "X",
    UDim2.new(0, 30, 0, 28),
    UDim2.new(1, -38, 0, 7),
    Color3.fromRGB(75, 30, 38))

draggable(Main, Top)

-- MENU
local Sidebar = create("Frame", {
    Size = UDim2.new(0, 108, 1, -53),
    Position = UDim2.new(0, 7, 0, 49),
    BackgroundColor3 = PANEL
}, Main)
round(Sidebar, 8)

local Content = create("Frame", {
    Size = UDim2.new(1, -126, 1, -57),
    Position = UDim2.new(0, 119, 0, 49),
    BackgroundColor3 = PANEL
}, Main)
round(Content, 8)

-- PÁGINAS
local Pages = {}

local function newPage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, -12, 1, -12),
        Position = UDim2.new(0, 6, 0, 6),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = ACCENT,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    }, Content)

    local layout = create("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(
            0, 0, 0, layout.AbsoluteContentSize.Y + 12
        )
    end)

    Pages[name] = page
    return page
end

local HomePage = newPage("Início")
local PlayerPage = newPage("Jogadores")
local VisualPage = newPage("Visual")
local SettingsPage = newPage("Configurações")
local AboutPage = newPage("Sobre")

local function showPage(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end
end

local function tabButton(text, y, pageName)
    local b = makeButton(
        Sidebar,
        text,
        UDim2.new(1, -10, 0, 37),
        UDim2.new(0, 5, 0, y),
        ITEM
    )

    b.TextSize = 10
    b.Activated:Connect(function()
        showPage(pageName)
    end)

    return b
end

tabButton("⌂  INÍCIO", 8, "Início")
tabButton("♙  JOGADORES", 51, "Jogadores")
tabButton("◈  VISUAL", 94, "Visual")
tabButton("⚙  AJUSTES", 137, "Configurações")
tabButton("ⓘ  SOBRE", 180, "Sobre")

-- COMPONENTES DE PÁGINA
local function pageTitle(page, text)
    label(page, text, UDim2.new(1, -8, 0, 29),
        UDim2.new(), 14, WHITE).Font = Enum.Font.GothamBold
end

local function pageText(page, text, height, color)
    return label(page, text,
        UDim2.new(1, -8, 0, height or 32),
        UDim2.new(), 11, color or GRAY)
end

local function pageButton(page, text, callback)
    local b = makeButton(page, text,
        UDim2.new(1, -8, 0, 36), UDim2.new(), ITEM)
    b.Activated:Connect(callback)
    return b
end

-- TEMAS
local function setAccent(color)
    ACCENT = color

    for _, obj in ipairs(GUI:GetDescendants()) do
        if obj:IsA("UIStroke") then
            obj.Color = color
        elseif obj:IsA("TextLabel") and (
            obj.TextColor3 == RED or obj.TextColor3 == PURPLE
            or obj.TextColor3 == GREEN
        ) then
            obj.TextColor3 = color
        elseif obj:IsA("TextButton") and (
            obj.BackgroundColor3 == RED or obj.BackgroundColor3 == PURPLE
            or obj.BackgroundColor3 == GREEN
        ) then
            obj.BackgroundColor3 = color
        end
    end

    Float.BackgroundColor3 = color
    notify("CONFIGURAÇÕES", "Tema atualizado!")
end

-- ABA INÍCIO
pageTitle(HomePage, "BEM-VINDO AO HARV HUB")

local homeCard = create("Frame", {
    Size = UDim2.new(1, -8, 0, 67),
    BackgroundColor3 = ITEM
}, HomePage)
round(homeCard, 8)

label(homeCard, "STATUS DO SISTEMA",
    UDim2.new(1, -16, 0, 22),
    UDim2.new(0, 10, 0, 5), 10, GRAY)

label(homeCard, "●  HARV HUB ATIVO",
    UDim2.new(1, -16, 0, 25),
    UDim2.new(0, 10, 0, 30), 12, GREEN)

pageText(HomePage, "Versão 6.0 • Murder Mystery 2", 25, ACCENT)
pageText(HomePage, "Escolha uma aba no menu lateral.", 30)

pageButton(HomePage, "TESTAR NOTIFICAÇÃO", function()
    notify("HARV HUB", "Tudo funcionando!")
end)

-- ABA JOGADORES
pageTitle(PlayerPage, "JOGADORES NA PARTIDA")

local PlayerList = create("Frame", {
    Size = UDim2.new(1, -8, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1
}, PlayerPage)

create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, PlayerList)

local function refreshPlayers()
    for _, child in ipairs(PlayerList:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        local row = create("Frame", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = ITEM
        }, PlayerList)

        round(row, 6)

        label(row, plr.DisplayName,
            UDim2.new(1, -12, 1, 0),
            UDim2.new(0, 8, 0, 0), 11, WHITE)
    end
end

pageButton(PlayerPage, "ATUALIZAR LISTA", function()
    refreshPlayers()
    notify("JOGADORES", "Lista atualizada!")
end)

Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(refreshPlayers)

-- ABA VISUAL
pageTitle(VisualPage, "ESP VISUAL")
pageText(VisualPage, "Destaques de jogadores com linha de visão.", 34)

local espButton = pageButton(VisualPage, "ESP: OFF", function()
    espEnabled = not espEnabled
    espButton.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    notify("ESP", espEnabled and "ESP ativado!" or "ESP desativado!")
end)

local namesButton = pageButton(VisualPage, "NOMES: ON", function()
    namesEnabled = not namesEnabled
    namesButton.Text = namesEnabled and "NOMES: ON" or "NOMES: OFF"
end)

local distanceButton = pageButton(VisualPage, "DISTÂNCIA: ON", function()
    distanceEnabled = not distanceEnabled
    distanceButton.Text = distanceEnabled and "DISTÂNCIA: ON" or "DISTÂNCIA: OFF"
end)

pageText(VisualPage,
    "Os papéis só podem ser identificados quando revelados pelo próprio jogo.",
    48, GRAY)

-- SISTEMA ESP
local function clearESP(plr)
    local data = espObjects[plr]
    if data then
        pcall(function()
            data.highlight:Destroy()
            data.billboard:Destroy()
        end)
        espObjects[plr] = nil
    end
end

local function createESP(plr, character)
    if plr == Player or not character then return end

    clearESP(plr)

    local highlight = create("Highlight", {
        Name = "HARV_VisibleHighlight",
        FillColor = ACCENT,
        OutlineColor = WHITE,
        FillTransparency = 0.65,
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.Occluded,
        Enabled = false
    }, character)

    local head = character:FindFirstChild("Head")
    if not head then
        highlight:Destroy()
        return
    end

    local billboard = create("BillboardGui", {
        Name = "HARV_PlayerInfo",
        Adornee = head,
        Size = UDim2.new(0, 150, 0, 35),
        StudsOffset = Vector3.new(0, 2.5, 0),
        AlwaysOnTop = false,
        Enabled = false
    }, character)

    local info = create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = WHITE,
        TextStrokeTransparency = 0.25,
        TextSize = 12,
        Font = Enum.Font.GothamBold
    }, billboard)

    espObjects[plr] = {
        highlight = highlight,
        billboard = billboard,
        info = info,
        character = character
    }
end

local function hasLineOfSight(character, targetPart)
    local camera = workspace.CurrentCamera
    local localCharacter = Player.Character

    if not camera or not localCharacter or not targetPart then
        return false
    end

    local originPart = localCharacter:FindFirstChild("Head")
    if not originPart then return false end

    local direction = targetPart.Position - originPart.Position

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {localCharacter}

    local result = workspace:Raycast(
        originPart.Position,
        direction,
        params
    )

    return result ~= nil and result.Instance:IsDescendantOf(character)
end

local function setupPlayer(plr)
    if plr == Player then return end

    if plr.Character then
        createESP(plr, plr.Character)
    end

    plr.CharacterAdded:Connect(function(character)
        task.wait(0.5)
        if GUI.Parent then
            createESP(plr, character)
        end
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do
    setupPlayer(plr)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(clearESP)

task.spawn(function()
    while GUI.Parent do
        task.wait(0.25)

        for plr, data in pairs(espObjects) do
            local character = data.character
            local head = character and character:FindFirstChild("Head")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")

            local visible = false

            if espEnabled and head and humanoid and humanoid.Health > 0 then
                visible = hasLineOfSight(character, head)
            end

            data.highlight.Enabled = visible
            data.highlight.FillColor = ACCENT
            data.billboard.Enabled = visible

            if visible then
                local distance = 0
                local myCharacter = Player.Character
                local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
                local targetRoot = character:FindFirstChild("HumanoidRootPart")

                if myRoot and targetRoot then
                    distance = math.floor((myRoot.Position - targetRoot.Position).Magnitude)
                end

                local text = ""

                if namesEnabled then
                    text = plr.DisplayName
                end

                if distanceEnabled then
                    if text ~= "" then
                        text = text .. " | "
                    end
                    text = text .. tostring(distance) .. "m"
                end

                data.info.Text = text
                data.info.Visible = text ~= ""
                data.info.TextColor3 = ACCENT
            end
        end
    end
end)

-- ABA CONFIGURAÇÕES
pageTitle(SettingsPage, "CONFIGURAÇÕES")

pageText(SettingsPage, "COR DO PAINEL", 23, ACCENT)

pageButton(SettingsPage, "TEMA VERMELHO", function()
    setAccent(RED)
end)

pageButton(SettingsPage, "TEMA ROXO", function()
    setAccent(PURPLE)
end)

pageButton(SettingsPage, "TEMA VERDE", function()
    setAccent(GREEN)
end)

local compactButton
compactButton = pageButton(SettingsPage, "TAMANHO: NORMAL", function()
    compact = not compact

    if compact then
        Main.Size = UDim2.new(0, 340, 0, 300)
        Main.Position = UDim2.new(0.5, -170, 0.5, -150)
        compactButton.Text = "TAMANHO: COMPACTO"
    else
        Main.Size = UDim2.new(0, 365, 0, 320)
        Main.Position = UDim2.new(0.5, -182, 0.5, -160)
        compactButton.Text = "TAMANHO: NORMAL"
    end
end)

local notificationButton
notificationButton = pageButton(SettingsPage, "NOTIFICAÇÕES: ON", function()
    notificationsEnabled = not notificationsEnabled

    notificationButton.Text = notificationsEnabled
        and "NOTIFICAÇÕES: ON"
        or "NOTIFICAÇÕES: OFF"

    if notificationsEnabled then
        notify("CONFIGURAÇÕES", "Notificações ativadas!")
    end
end)

pageButton(SettingsPage, "ATUALIZAR JOGADORES", function()
    refreshPlayers()
    notify("HARV HUB", "Lista atualizada!")
end)

-- ABA SOBRE
pageTitle(AboutPage, "SOBRE O HARV HUB")

pageText(AboutPage, "Nome: HARV HUB", 25, WHITE)
pageText(AboutPage, "Versão: 6.0", 25, WHITE)
pageText(AboutPage, "Jogo: Murder Mystery 2", 25, WHITE)
pageText(AboutPage, "Interface feita para dispositivos móveis.", 45)
pageText(AboutPage, "Obrigado por usar o HARV HUB!", 35, ACCENT)

-- ABRIR / FECHAR
Float.Activated:Connect(function()
    Main.Visible = not Main.Visible
end)

Close.Activated:Connect(function()
    Main.Visible = false
end)

draggable(Float, Float)

showPage("Início")
refreshPlayers()

-- LOGIN SUPABASE
local checking = false

local function validateKey()
    if checking then return end

    local key = KeyBox.Text:gsub("%s+", "")

    if key == "" then
        LoginStatus.Text = "Digite sua key."
        LoginStatus.TextColor3 = RED
        return
    end

    if not httpRequest then
        LoginStatus.Text = "HTTP indisponível."
        LoginStatus.TextColor3 = RED
        return
    end

    checking = true
    Verify.Text = "VERIFICANDO..."
    LoginStatus.Text = "Conectando..."
    LoginStatus.TextColor3 = GRAY

    task.spawn(function()
        local success, response = pcall(function()
            return httpRequest({
                Url = SUPABASE_URL .. "/rest/v1/rpc/activate_harv_key",
                Method = "POST",
                
