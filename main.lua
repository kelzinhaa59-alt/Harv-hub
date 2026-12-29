
-- HARV HUB V4.1 | MM2
-- Base estável + interface premium

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Analytics = game:GetService("RbxAnalyticsService")

local Player = Players.LocalPlayer

if not Player then return end

if game.PlaceId ~= 142823291 then
    warn("HARV HUB: Entre no Murder Mystery 2!")
    return
end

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
    Red = Color3.fromRGB(245, 35, 60),
    Blue = Color3.fromRGB(45, 125, 255),
    Purple = Color3.fromRGB(155, 65, 255)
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

-- INTERFACE
local old
pcall(function()
    old = game:GetService("CoreGui"):FindFirstChild("HARV_HUB")
    if old then old:Destroy() end
end)

local GUI = Instance.new("ScreenGui")
GUI.Name = "HARV_HUB"
GUI.ResetOnSpawn = false

local parent
pcall(function()
    parent = gethui()
end)

GUI.Parent = parent or Player:WaitForChild("PlayerGui")

local function create(class, properties, parentObject)
    local obj = Instance.new(class)
    for k, v in pairs(properties) do
        obj[k] = v
    end
    obj.Parent = parentObject
    return obj
end

local function round(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, obj)
end

local function stroke(obj)
    create("UIStroke", {
        Color = accent(),
        Thickness = 1,
        Transparency = 0.35
    }, obj)
end

local function drag(obj)
    local dragging = false
    local startPos
    local startInput
    local dragInput

    obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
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
            local delta = input.Position - startInput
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
local Login = create("Frame", {
    Size = UDim2.fromOffset(290, 190),
    Position = UDim2.new(0.5, -145, 0.5, -95),
    BackgroundColor3 = Color3.fromRGB(15, 15, 21),
    BorderSizePixel = 0
}, GUI)

round(Login)
stroke(Login)
drag(Login)

create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 45),
    BackgroundTransparency = 1,
    Text = "HARV HUB",
    TextColor3 = accent(),
    TextSize = 25,
    Font = Enum.Font.GothamBold
}, Login)

create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    Position = UDim2.fromOffset(0, 38),
    BackgroundTransparency = 1,
    Text = "PREMIUM ACCESS • MM2",
    TextColor3 = Color3.fromRGB(145, 145, 155),
    TextSize = 10,
    Font = Enum.Font.GothamBold
}, Login)

local KeyBox = create("TextBox", {
    Size = UDim2.new(1, -30, 0, 38),
    Position = UDim2.fromOffset(15, 65),
    BackgroundColor3 = Color3.fromRGB(30, 30, 39),
    TextColor3 = Color3.new(1, 1, 1),
    PlaceholderText = "Digite sua key...",
    Text = "",
    TextSize = 13,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, Login)

round(KeyBox)

local Verify = create("TextButton", {
    Size = UDim2.new(1, -30, 0, 35),
    Position = UDim2.fromOffset(15, 112),
    BackgroundColor3 = accent(),
    Text = "VERIFICAR KEY",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, Login)

round(Verify)

local Status = create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 25),
    Position = UDim2.fromOffset(10, 155),
    BackgroundTransparency = 1,
    Text = "Aguardando key...",
    TextColor3 = Color3.fromRGB(170, 170, 180),
    TextSize = 11,
    Font = Enum.Font.Gotham
}, Login)

-- PAINEL PRINCIPAL
local Main = create("Frame", {
    Size = UDim2.fromOffset(420, 300),
    Position = UDim2.new(0.5, -210, 0.5, -150),
    BackgroundColor3 = Color3.fromRGB(13, 13, 19),
    BorderSizePixel = 0,
    Visible = false
}, GUI)

round(Main)
stroke(Main)
drag(Main)

local Top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 55),
    BackgroundColor3 = Color3.fromRGB(22, 22, 29),
    BorderSizePixel = 0
}, Main)

round(Top)

create("TextLabel", {
    Size = UDim2.new(1, -60, 0, 30),
    Position = UDim2.fromOffset(15, 5),
    BackgroundTransparency = 1,
    Text = "HARV HUB",
    TextColor3 = accent(),
    TextSize = 21,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, Top)

create("TextLabel", {
    Size = UDim2.new(1, -60, 0, 15),
    Position = UDim2.fromOffset(16, 32),
    BackgroundTransparency = 1,
    Text = "MURDER MYSTERY 2 • V4.1",
    TextColor3 = Color3.fromRGB(140, 140, 150),
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Top)

local Close = create("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -40, 0, 12),
    BackgroundColor3 = Color3.fromRGB(55, 25, 32),
    Text = "X",
    TextColor3 = accent(),
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, Top)

round(Close)

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- MENU LATERAL
local Sidebar = create("Frame", {
    Size = UDim2.new(0, 125, 1, -70),
    Position = UDim2.fromOffset(10, 62),
    BackgroundColor3 = Color3.fromRGB(20, 20, 27),
    BorderSizePixel = 0
}, Main)

round(Sidebar)

local Content = create("Frame", {
    Size = UDim2.new(1, -150, 1, -70),
    Position = UDim2.fromOffset(140, 62),
    BackgroundTransparency = 1
}, Main)

local Pages = {}
local ActiveTab

local function page(name)
    local p = create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false
    }, Content)

    Pages[name] = p
    return p
end

local function tab(name, icon, order)
    local b = create("TextButton", {
        Size = UDim2.new(1, -12, 0, 38),
        Position = UDim2.fromOffset(6, 8 + (order - 1) * 44),
        BackgroundColor3 = Color3.fromRGB(31, 31, 40),
        Text = icon .. "  " .. name,
        TextColor3 = Color3.fromRGB(190, 190, 200),
        TextSize = 11,
        Font = Enum.Font.GothamBold
    }, Sidebar)

    round(b)

    b.MouseButton1Click:Connect(function()
        for n, p in pairs(Pages) do
            p.Visible = n == name
        end

        if ActiveTab then
            ActiveTab.BackgroundColor3 = Color3.fromRGB(31, 31, 40)
        end

        ActiveTab = b
        b.BackgroundColor3 = accent()
    end)
end

local Home = page("Principal")
local PlayerPage = page("Jogadores")
local Visual = page("Visual")
local Settings = page("Configurações")
local About = page("Sobre")

tab("Principal", "⌂", 1)
tab("Jogadores", "♙", 2)
tab("Visual", "◈", 3)
tab("Config", "⚙", 4)
tab("Sobre", "★", 5)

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
    local obj = create("TextLabel", {
        Size = UDim2.new(1, -10, 0, 55),
        Position = UDim2.fromOffset(5, y),
        BackgroundColor3 = Color3.fromRGB(25, 25, 33),
        Text = text,
        TextColor3 = Color3.fromRGB(185, 185, 195),
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextWrapped = true
    }, parentObject)

    round(obj)
    return obj
end

local function button(parentObject, text, y, callback)
    local b = create("TextButton", {
        Size = UDim2.new(1, -10, 0, 36),
        Position = UDim2.fromOffset(5, y),
        BackgroundColor3 = Color3.fromRGB(32, 32, 42),
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 11,
        Font = Enum.Font.GothamBold
    }, parentObject)

    round(b)
    b.MouseButton1Click:Connect(callback)
    return b
end

-- PRINCIPAL
heading(Home, "Bem-vindo!", 5)
info(Home, "HARV HUB V4.1 está ativo. Use as abas para acessar as opções do painel.", 40)

button(Home, "ATUALIZAR JOGADORES", 105, function()
    notify("Lista atualizada!")
end)

button(Home, "FECHAR PAINEL", 150, function()
    Main.Visible = false
end)

-- JOGADORES VISÍVEIS
heading(PlayerPage, "Jogadores na partida", 5)

local List = create("ScrollingFrame", {
    Size = UDim2.new(1, -10, 1, -45),
    Position = UDim2.fromOffset(5, 40),
    BackgroundColor3 = Color3.fromRGB(23, 23, 30),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new()
}, PlayerPage)

round(List)

local Layout = create("UIListLayout", {
    Padding = UDim.new(0, 5)
}, List)

local function refresh()
    for _, v in ipairs(List:GetChildren()) do
        if v:IsA("TextLabel") then
            v:Destroy()
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        local row = create("TextLabel", {
            Size = UDim2.new(1, -10, 0, 30),
            BackgroundColor3 = Color3.fromRGB(38, 38, 47),
            Text = "  " .. plr.DisplayName .. "  (@" .. plr.Name .. ")",
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left
        }, List)

        round(row)
    end

    task.wait()
    List.CanvasSize = UDim2.fromOffset(0, Layout.AbsoluteContentSize.Y + 10)
end

refresh()

Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(refresh)

-- VISUAL
heading(Visual, "Personalização", 5)

local ThemeButton
ThemeButton = button(Visual, "Tema: " .. Config.Theme, 45, function()
    if Config.Theme == "Red" then
        Config.Theme = "Blue"
    elseif Config.Theme == "Blue" then
        Config.Theme = "Purple"
    else
        Config.Theme = "Red"
    end

    ThemeButton.Text = "Tema: " .. Config.Theme
    saveConfig()
    notify("Tema alterado!")
end)

-- CONFIGURAÇÕES
heading(Settings, "Preferências", 5)

local NotifyButton
NotifyButton = button(
    Settings,
    "Notificações: " .. (Config.Notifications and "ON" or "OFF"),
    45,
    function()
        Config.Notifications = not Config.Notifications

        NotifyButton.Text =
            "Notificações: " ..
            (Config.Notifications and "ON" or "OFF")

        saveConfig()
        notify("Preferência atualizada!")
    end
)

button(Settings, "SALVAR CONFIGURAÇÕES", 90, function()
    saveConfig()
    notify("Configurações salvas!")
end)

-- SOBRE
heading(About, "HARV HUB", 5)
info(About, "Versão 4.1 Premium\nCriado para Murder Mystery 2.\nObrigado por usar o HARV HUB!", 45)

Pages["Principal"].Visible = true

-- BOTÃO FLUTUANTE H
local Float = create("TextButton", {
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 20, 0.5, -27),
    BackgroundColor3 = accent(),
    Text = "H",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 26,
    Font = Enum.Font.GothamBlack,
    BorderSizePixel = 0,
    Visible = false
}, GUI)

round(Float)
stroke(Float)

local moving = false
local moved = false
local startInput
local startPos

Float.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        moving = true
        moved = false
        startInput = input.Position
        startPos = Float.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                moving = false
                if not moved then
                    Main.Visible = not Main.Visible
                end
            end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if moving and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - startInput

        if delta.Magnitude > 5 then
            moved = true
            Float.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end
end)

-- LOGIN
local busy = false

Verify.MouseButton1Click:Connect(function()
    if busy then return end

    if KeyBox.Text == "" then
        Status.Text = "Digite sua key!"
        return
    end

    local requestFunction =
        (syn and syn.request) or
        http_request or
        request

    if not requestFunction then
        Status.Text = "HTTP não disponível!"
        return
    end

    busy = true
    Status.Text = "Verificando..."

    local ok, response = pcall(function()
        return requestFunction({
            Url = SUPABASE_URL .. "/rest/v1/rpc/activate_harv_key",
            Method = "POST",
            Headers = {
                ["apikey"] = SUPABASE_KEY,
                ["Authorization"] = "Bearer " .. SUPABASE_KEY,
                ["Content-Type"] = "application/json"
            },
            Body = HttpService:JSONEncode({
                p_key_code = KeyBox.Text,
                p_device_id = getDeviceId()
            })
        })
    end)

    local result

    if ok and response then
        pcall(function()
            result = HttpService:JSONDecode(response.Body)
        end)
    end

    if result == "OK" then
        Status.Text = "Acesso autorizado!"
        Login.Visible = false
        Float.Visible = true
        Main.Visible = true
        notify("Bem-vindo ao HARV HUB!")
    elseif result == "DEVICE_USED" then
        Status.Text = "Key vinculada a outro dispositivo."
    else
        Status.Text = "Key inválida ou erro de conexão."
    end

    busy = false
end)

print("HARV HUB V4.1 carregado!")
