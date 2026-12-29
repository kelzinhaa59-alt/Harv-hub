
--[[
    HARV HUB V4.0 | PREMIUM EDITION
    Murder Mystery 2
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Analytics = game:GetService("RbxAnalyticsService")

local Player = Players.LocalPlayer

if game.PlaceId ~= 142823291 then
    warn("HARV HUB: Entre no Murder Mystery 2.")
    return
end

-- SUPABASE
local SUPABASE_URL = "https://ulgwrvydgjrctwrqqdkn.supabase.co"
local SUPABASE_KEY = "sb_publishable_m_JfUxksdvDARaed6fSlwA_pAWLD8kB"

local function getDeviceId()
    local ok, result = pcall(function()
        return Analytics:GetClientId()
    end)
    return ok and result or "UNKNOWN"
end

-- CONFIGURAÇÕES
local Config = {
    Theme = "Red",
    Notifications = true,
    Transparency = 0
}

local CONFIG_FILE = "HarvHub_Config.json"

local function saveConfig()
    if writefile then
        pcall(function()
            writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
        end)
    end
end

local function loadConfig()
    if isfile and readfile then
        pcall(function()
            if isfile(CONFIG_FILE) then
                local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
                for k, v in pairs(data) do
                    if Config[k] ~= nil then
                        Config[k] = v
                    end
                end
            end
        end)
    end
end

loadConfig()

local Themes = {
    Red = Color3.fromRGB(255, 45, 65),
    Blue = Color3.fromRGB(55, 130, 255),
    Purple = Color3.fromRGB(165, 75, 255)
}

local function accent()
    return Themes[Config.Theme] or Themes.Red
end

local function notify(message)
    if not Config.Notifications then return end
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "HARV HUB",
            Text = message,
            Duration = 3
        })
    end)
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "HARV_HUB"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parent
pcall(function()
    parent = gethui()
end)

gui.Parent = parent or Player:WaitForChild("PlayerGui")

local function create(class, props, parentObject)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parentObject
    return obj
end

local function corner(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, obj)
end

local function stroke(obj, color, transparency)
    create("UIStroke", {
        Color = color or accent(),
        Thickness = 1,
        Transparency = transparency or 0.35
    }, obj)
end

local function tween(obj, properties, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart),
        properties
    ):Play()
end

local function draggable(obj)
    local dragging = false
    local dragStart
    local startPos
    local dragInput

    obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = obj.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    obj.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            obj.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- LOGIN
local login = create("Frame", {
    Size = UDim2.fromOffset(310, 225),
    Position = UDim2.new(0.5, -155, 0.5, -112),
    BackgroundColor3 = Color3.fromRGB(13, 13, 18),
    BorderSizePixel = 0
}, gui)

corner(login, 15)
stroke(login)
draggable(login)

create("Frame", {
    Size = UDim2.new(1, 0, 0, 4),
    BackgroundColor3 = accent(),
    BorderSizePixel = 0
}, login)

local loginTitle = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 55),
    Position = UDim2.fromOffset(0, 15),
    BackgroundTransparency = 1,
    Text = "HARV HUB",
    TextColor3 = accent(),
    TextSize = 27,
    Font = Enum.Font.GothamBlack
}, login)

create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    Position = UDim2.fromOffset(0, 65),
    BackgroundTransparency = 1,
    Text = "PREMIUM ACCESS  •  MM2",
    TextColor3 = Color3.fromRGB(145, 145, 155),
    TextSize = 10,
    Font = Enum.Font.GothamBold
}, login)

local keyBox = create("TextBox", {
    Size = UDim2.new(1, -40, 0, 42),
    Position = UDim2.fromOffset(20, 105),
    BackgroundColor3 = Color3.fromRGB(25, 25, 33),
    TextColor3 = Color3.new(1, 1, 1),
    PlaceholderText = "Digite sua key...",
    PlaceholderColor3 = Color3.fromRGB(120, 120, 130),
    Text = "",
    TextSize = 13,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, login)

corner(keyBox, 9)
stroke(keyBox, Color3.fromRGB(55, 55, 65), 0.5)

local verify = create("TextButton", {
    Size = UDim2.new(1, -40, 0, 38),
    Position = UDim2.fromOffset(20, 158),
    BackgroundColor3 = accent(),
    Text = "VERIFICAR KEY",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, login)

corner(verify, 9)

local loginStatus = create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 20),
    Position = UDim2.fromOffset(10, 198),
    BackgroundTransparency = 1,
    Text = "Aguardando autenticação...",
    TextColor3 = Color3.fromRGB(140, 140, 150),
    TextSize = 10,
    Font = Enum.Font.Gotham
}, login)

-- BOTÃO FLUTUANTE
local float = create("TextButton", {
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 20, 0.5, -27),
    BackgroundColor3 = accent(),
    Text = "H",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 27,
    Font = Enum.Font.GothamBlack,
    BorderSizePixel = 0,
    Visible = false
}, gui)

corner(float, 18)
stroke(float, Color3.new(1, 1, 1), 0.7)

-- PAINEL PRINCIPAL
local main = create("Frame", {
    Size = UDim2.fromOffset(520, 340),
    Position = UDim2.new(0.5, -260, 0.5, -170),
    BackgroundColor3 = Color3.fromRGB(13, 13, 18),
    BorderSizePixel = 0,
    Visible = false
}, gui)

corner(main, 14)
stroke(main)
draggable(main)

-- BARRA SUPERIOR
local top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 55),
    BackgroundColor3 = Color3.fromRGB(19, 19, 26),
    BorderSizePixel = 0
}, main)

corner(top, 14)

create("TextLabel", {
    Size = UDim2.fromOffset(210, 30),
    Position = UDim2.fromOffset(17, 7),
    BackgroundTransparency = 1,
    Text = "HARV HUB",
    TextColor3 = accent(),
    TextSize = 21,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

create("TextLabel", {
    Size = UDim2.fromOffset(200, 15),
    Position = UDim2.fromOffset(18, 33),
    BackgroundTransparency = 1,
    Text = "MURDER MYSTERY 2  •  V4.0",
    TextColor3 = Color3.fromRGB(130, 130, 140),
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local close = create("TextButton", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -45, 0, 10),
    BackgroundColor3 = Color3.fromRGB(45, 25, 30),
    Text = "X",
    TextColor3 = accent(),
    TextSize = 15,
    Font = Enum.Font.GothamBold
}, top)

corner(close, 9)

close.MouseButton1Click:Connect(function()
    main.Visible = false
end)

-- MENU LATERAL
local sidebar = create("Frame", {
    Size = UDim2.new(0, 145, 1, -70),
    Position = UDim2.fromOffset(10, 62),
    BackgroundColor3 = Color3.fromRGB(18, 18, 24),
    BorderSizePixel = 0
}, main)

corner(sidebar, 10)

local content = create("Frame", {
    Size = UDim2.new(1, -170, 1, -75),
    Position = UDim2.fromOffset(160, 65),
    BackgroundTransparency = 1,
    BorderSizePixel = 0
}, main)

local pages = {}
local selectedTab = nil

local function makePage(name)
    local page = create("Frame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false
    }, content)

    pages[name] = page
    return page
end

local function makeTab(name, icon, order)
    local button = create("TextButton", {
        Size = UDim2.new(1, -14, 0, 39),
        Position = UDim2.fromOffset(7, 10 + (order - 1) * 46),
        BackgroundColor3 = Color3.fromRGB(27, 27, 35),
        Text = icon .. "  " .. name,
        TextColor3 = Color3.fromRGB(170, 170, 180),
        TextSize = 11,
        Font = Enum.Font.GothamBold
    }, sidebar)

    corner(button, 8)

    button.MouseButton1Click:Connect(function()
        for pageName, page in pairs(pages) do
            page.Visible = pageName == name
        end

        if selectedTab then
            tween(selectedTab, {
                BackgroundColor3 = Color3.fromRGB(27, 27, 35),
                TextColor3 = Color3.fromRGB(170, 170, 180)
            })
        end

        selectedTab = button
        tween(button, {
            BackgroundColor3 = accent(),
            TextColor3 = Color3.new(1, 1, 1)
        })

        create -- keep page switching independent of controls
    end)

    return button
end

local home = makePage("Principal")
local playerPage = makePage("Jogadores")
local visual = makePage("Visual")
local settings = makePage("Configurações")
local about = makePage("Sobre")

makeTab("Principal", "⌂", 1)
makeTab("Jogadores", "♙", 2)
makeTab("Visual", "◈", 3)
makeTab("Configurações", "⚙", 4)
makeTab("Sobre", "★", 5)

-- ELEMENTOS DE PÁGINA
local function heading(parentObject, text, y)
    return create("TextLabel", {
        Size = UDim2.new(1, -10, 0, 30),
        Position = UDim2.fromOffset(5, y),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parentObject)
end

local function info(parentObject, text, y)
    return create("TextLabel", {
        Size = UDim2.new(1, -10, 0, 42),
        Position = UDim2.fromOffset(5, y),
        BackgroundColor3 = Color3.fromRGB(23, 23, 31),
        Text = text,
        TextColor3 = Color3.fromRGB(185, 185, 195),
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextWrapped = true
    }, parentObject)
end

local function actionButton(parentObject, text, y, callback)
    local button = create("TextButton", {
        Size = UDim2.new(1, -10, 0, 38),
        Position = UDim2.fromOffset(5, y),
        BackgroundColor3 = Color3.fromRGB(28, 28, 37),
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 11,
        Font = Enum.Font.GothamBold
    }, parentObject)

    corner(button, 8)
    button.MouseButton1Click:Connect(callback)
    return button
end

-- PRINCIPAL
heading(home, "Bem-vindo ao HARV HUB!", 5)
info(home, "Sua central de interface para Murder Mystery 2. Personalize o painel e consulte informações disponíveis.", 42)

actionButton(home, "ATUALIZAR LISTA DE JOGADORES", 100, function()
    notify("Lista de jogadores atualizada!")
end)

actionButton(home, "OCULTAR PAINEL", 148, function()
    main.Visible = false
end)

-- JOGADORES
heading(playerPage, "Jogadores na partida", 5)

local playerList = create("ScrollingFrame", {
    Size = UDim2.new(1, -10, 1, -48),
    Position = UDim2.fromOffset(5, 42),
    BackgroundColor3 = Color3.fromRGB(20, 20, 27),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new()
}, playerPage)

corner(playerList, 8)

local playerLayout = create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, playerList)

local function refreshPlayers()
    for _, item in ipairs(playerList:GetChildren()) do
        if item:IsA("TextLabel") then
            item:Destroy()
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        local row = create("TextLabel", {
            Size = UDim2.new(1, -10, 0, 30),
            BackgroundColor3 = Color3.fromRGB(34, 34, 43),
            Text = "  " .. plr.DisplayName .. "  (@" .. plr.Name .. ")",
            TextColor3 = Color3.fromRGB(225, 225, 230),
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left
        }, playerList)

        corner(row, 6)
    end

    task.wait()
    playerList.CanvasSize = UDim2.fromOffset(0, playerLayout.AbsoluteContentSize.Y + 10)
end

refreshPlayers()

Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(refreshPlayers)

-- VISUAL
heading(visual, "Personalização visual", 5)

local themeButton = actionButton(visual, "Tema: " .. Config.Theme, 45, function()
    if Config.Theme == "Red" then
        Config.Theme = "Blue"
    elseif Config.Theme == "Blue" then
        Config.Theme = "Purple"
    else
        Config.Theme = "Red"
    end

    themeButton.Text = "Tema: " .. Config.Theme

    loginTitle.TextColor3 = accent()
    verify.BackgroundColor3 = accent()
    float.BackgroundColor3 = accent()

    saveConfig()
    notify("Tema alterado!")
end)

local transparencyButton = actionButton(
    visual,
    "Transparência: " .. Config.Transparency,
    92,
    function()
        if Config.Transparency == 0 then
            Config.Transparency = 0.2
        elseif Config.Transparency == 0.2 then
            Config.Transparency = 0.4
        else
            Config.Transparency = 0
        end

        main.BackgroundTransparency = Config.Transparency
        login.BackgroundTransparency = Config.Transparency

        transparencyButton.Text =
            "Transparência: " .. Config.Transparency

        saveConfig()
    end
)

-- CONFIGURAÇÕES
heading(settings, "Preferências", 5)

local notificationButton = actionButton(
    settings,
    "Notificações: " .. (Config.Notifications and "ON" or "OFF"),
    45,
    function()
        Config.Notifications = not Config.Notifications

        notificationButton.Text =
            "Notificações: " ..
            (Config.Notifications and "ON" or "OFF")

        saveConfig()
        notify("Preferências atualizadas!")
    end
)

actionButton(settings, "SALVAR CONFIGURAÇÕES", 92, function()
    saveConfig()
    notify("Configurações salvas!")
end)

actionButton(settings, "RECARREGAR LISTA DE JOGADORES", 139, function()
    refreshPlayers()
    notify("Lista atualizada!")
end)

-- SOBRE
heading(about, "HARV HUB", 5)
info(about, "Versão 4.0 Premium\nDesenvolvido para Murder Mystery 2.\nObrigado por usar o HARV HUB!", 45)

-- ABRIR ABA INICIAL
pages["Principal"].Visible = true

-- BOTÃO H
local dragging = false
local moved = false
local dragStart
local startPos
local dragInput

float.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        moved = false
        dragStart = input.Position
        startPos = float.Position
        dragInput = input

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                if not moved then
                    main.Visible = not main.Visible
                end
            end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        if delta.Magnitude > 5 then
            moved = true
            float.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end
end)

-- AUTENTICAÇÃO
local busy = false

verify.MouseButton1Click:Connect(function()
    if busy then return end

    if keyBox.Text == "" then
        loginStatus.Text = "Digite sua key!"
        return
    end

    local requestFunction =
        (syn and syn.request) or http_request or request

    if not requestFunction then
        loginStatus.Text = "HTTP indisponível neste executor."
        return
    end

    busy = true
    loginStatus.Text = "Verificando sua key..."

    local success, response = pcall(function()
        return requestFunction({
            Url = SUPABASE_URL .. "/rest/v1/rpc/activate_harv_key",
            Method = "POST",
            Headers = {
                ["apikey"] = SUPABASE_KEY,
                ["Authorization"] = "Bearer " .. SUPABASE_KEY,
                ["Content-Type"] = "application/json"
            },
            Body = HttpService:JSONEncode({
                p_key_code = keyBox.Text,
                p_device_id = getDeviceId()
            })
        })
    end)

    local result

    if success and response then
        pcall(function()
            result = HttpService:JSONDecode(response.Body)
        end)
    end

    if result == "OK" then
        loginStatus.Text = "Acesso autorizado!"
        tween(login, {BackgroundTransparency = 1}, 0.25)
        task.wait(0.25)

        login.Visible = false
        float.Visible = true
        main.Visible = true

        notify("Bem-vindo ao HARV HUB!")
    elseif result == "DEVICE_USED" then
        loginStatus.Text = "Key usada em outro dispositivo."
    else
        loginStatus.Text = "Key inválida ou erro de conexão."
    end

    busy = false
end)

print("HARV HUB V4.0 PREMIUM carregado!")
