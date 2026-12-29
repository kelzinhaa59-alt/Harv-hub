
-- HARV HUB V4 | MM2
-- Interface mobile | Arceus Neo
-- Login Supabase | Painel com abas

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

local SUPABASE_URL = "https://ulgwrvydgjrctwrqqdkn.supabase.co"
local SUPABASE_KEY = "sb_publishable_m_JfUxksdvDARaed6fSlwA_pAWLD8kB"

local httpRequest = request or http_request or (syn and syn.request)

local DEVICE_ID = "unknown"
pcall(function()
    DEVICE_ID = RbxAnalyticsService:GetClientId()
end)

local Parent
pcall(function() Parent = gethui() end)
if not Parent then
    Parent = Player:WaitForChild("PlayerGui")
end

pcall(function()
    local old = Parent:FindFirstChild("HARV_HUB")
    if old then old:Destroy() end
end)

local RED = Color3.fromRGB(220, 35, 55)
local DARK = Color3.fromRGB(12, 12, 16)
local PANEL = Color3.fromRGB(22, 22, 28)
local ITEM = Color3.fromRGB(31, 31, 39)
local WHITE = Color3.fromRGB(245, 245, 245)
local GRAY = Color3.fromRGB(155, 155, 165)
local GREEN = Color3.fromRGB(80, 220, 130)

local GUI = Instance.new("ScreenGui")
GUI.Name = "HARV_HUB"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = Parent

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
        Color = color or RED,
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
        TextSize = fontSize or 13,
        TextColor3 = color or WHITE,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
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
    local startPos
    local startInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = obj.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - startInput
            obj.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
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
    local frame = create("Frame", {
        Size = UDim2.new(0, 245, 0, 68),
        Position = UDim2.new(1, 260, 0, 25),
        BackgroundColor3 = PANEL
    }, GUI)
    round(frame, 9)
    outline(frame, RED, 1)

    label(frame, title, UDim2.new(1, -20, 0, 25),
        UDim2.new(0, 12, 0, 5), 13, RED)

    label(frame, message, UDim2.new(1, -20, 0, 25),
        UDim2.new(0, 12, 0, 32), 11, WHITE)

    TweenService:Create(frame, TweenInfo.new(0.3), {
        Position = UDim2.new(1, -260, 0, 25)
    }):Play()

    task.delay(3, function()
        if frame.Parent then
            TweenService:Create(frame, TweenInfo.new(0.3), {
                Position = UDim2.new(1, 260, 0, 25)
            }):Play()
            task.wait(0.35)
            frame:Destroy()
        end
    end)
end

-- LOGIN

local Login = create("Frame", {
    Name = "Login",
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

label(Login, "Insira sua key para acessar o hub",
    UDim2.new(1, -30, 0, 25), UDim2.new(0, 15, 0, 55), 12, GRAY)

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
    UDim2.new(1, -30, 0, 35), UDim2.new(0, 15, 0, 133), RED)

local LoginStatus = label(Login, "HARV HUB V4",
    UDim2.new(1, -30, 0, 20), UDim2.new(0, 15, 0, 174), 10, GRAY)

draggable(Login, LoginTop)

-- BOTÃO FLUTUANTE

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

-- PAINEL PRINCIPAL

local Main = create("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 360, 0, 310),
    Position = UDim2.new(0.5, -180, 0.5, -155),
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

label(Top, "HARV HUB", UDim2.new(1, -65, 1, 0),
    UDim2.new(0, 14, 0, 0), 17, RED).Font = Enum.Font.GothamBlack

local Close = makeButton(Top, "X",
    UDim2.new(0, 30, 0, 28), UDim2.new(1, -38, 0, 7),
    Color3.fromRGB(75, 30, 38))

draggable(Main, Top)

-- MENU LATERAL

local Sidebar = create("Frame", {
    Size = UDim2.new(0, 105, 1, -53),
    Position = UDim2.new(0, 8, 0, 49),
    BackgroundColor3 = PANEL
}, Main)
round(Sidebar, 8)

local Content = create("Frame", {
    Size = UDim2.new(1, -129, 1, -57),
    Position = UDim2.new(0, 119, 0, 49),
    BackgroundColor3 = PANEL
}, Main)
round(Content, 8)

local Pages = {}

local function newPage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, -12, 1, -12),
        Position = UDim2.new(0, 6, 0, 6),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = RED,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    }, Content)

    create("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    Pages[name] = page
    return page
end

local HomePage = newPage("Início")
local PlayerPage = newPage("Jogadores")
local SettingsPage = newPage("Configurações")

local function updateCanvas(page)
    local layout = page:FindFirstChildOfClass("UIListLayout")
    if layout then
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end
end

local function showPage(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end
end

local function tabButton(text, y, pageName)
    local b = makeButton(Sidebar, text,
        UDim2.new(1, -12, 0, 36),
        UDim2.new(0, 6, 0, y), ITEM)

    b.MouseButton1Click:Connect(function()
        showPage(pageName)
        notify("HARV HUB", "Aba " .. pageName .. " aberta")
    end)

    return b
end

tabButton("⌂  Início", 9, "Início")
tabButton("♙  Jogadores", 52, "Jogadores")
tabButton("⚙  Ajustes", 95, "Configurações")

-- PÁGINA INICIAL

label(HomePage, "Bem-vindo!", UDim2.new(1, -8, 0, 28),
    UDim2.new(0, 4, 0, 3), 17, WHITE).Font = Enum.Font.GothamBold

label(HomePage, "HARV HUB V4", UDim2.new(1, -8, 0, 22),
    UDim2.new(0, 4, 0, 30), 12, RED)

local homeCard = create("Frame", {
    Size = UDim2.new(1, -8, 0, 65),
    BackgroundColor3 = ITEM
}, HomePage)
round(homeCard, 8)

label(homeCard, "STATUS", UDim2.new(1, -15, 0, 22),
    UDim2.new(0, 10, 0, 5), 10, GRAY)

label(homeCard, "●  HUB CONECTADO", UDim2.new(1, -15, 0, 25),
    UDim2.new(0, 10, 0, 28), 12, GREEN)

local refreshHome = makeButton(HomePage, "ATUALIZAR STATUS",
    UDim2.new(1, -8, 0, 35), UDim2.new(), RED)

refreshHome.MouseButton1Click:Connect(function()
    notify("HARV HUB", "Interface funcionando!")
end)

label(HomePage, "Compatível com interface mobile",
    UDim2.new(1, -8, 0, 25), UDim2.new(), 10, GRAY)

-- PÁGINA DE JOGADORES

label(PlayerPage, "JOGADORES NA PARTIDA",
    UDim2.new(1, -8, 0, 28), UDim2.new(), 13, WHITE).Font = Enum.Font.GothamBold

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
            Size = UDim2.new(1, 0, 0, 35),
            BackgroundColor3 = ITEM
        }, PlayerList)
        round(row, 6)

        label(row, plr.DisplayName,
            UDim2.new(1, -12, 1, 0),
            UDim2.new(0, 8, 0, 0), 11, WHITE)
    end

    updateCanvas(PlayerPage)
end

local RefreshPlayers = makeButton(PlayerPage, "ATUALIZAR LISTA",
    UDim2.new(1, -8, 0, 35), UDim2.new(), RED)

RefreshPlayers.MouseButton1Click:Connect(function()
    refreshPlayers()
    notify("JOGADORES", "Lista atualizada!")
end)

Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(refreshPlayers)

-- PÁGINA DE CONFIGURAÇÕES

label(SettingsPage, "PERSONALIZAÇÃO",
    UDim2.new(1, -8, 0, 28), UDim2.new(), 13, WHITE).Font = Enum.Font.GothamBold

local function settingButton(text, callback)
    local b = makeButton(SettingsPage, text,
        UDim2.new(1, -8, 0, 38), UDim2.new(), ITEM)
    b.MouseButton1Click:Connect(callback)
    return b
end

local compact = false
settingButton("Tamanho: NORMAL", function()
    compact = not compact
    if compact then
        Main.Size = UDim2.new(0, 330, 0, 285)
    else
        Main.Size = UDim2.new(0, 360, 0, 310)
    end
    notify("CONFIGURAÇÕES", compact and "Tamanho compacto" or "Tamanho normal")
end)

local redTheme = true
settingButton("Tema: VERMELHO", function()
    redTheme = not redTheme
    local newColor = redTheme and RED or Color3.fromRGB(110, 80, 230)

    for _, obj in ipairs(GUI:GetDescendants()) do
        if obj:IsA("UIStroke") then
            obj.Color = newColor
        elseif obj:IsA("TextButton") and obj.BackgroundColor3 == RED then
            obj.BackgroundColor3 = newColor
        end
    end

    Float.BackgroundColor3 = newColor
    notify("TEMA", redTheme and "Tema vermelho" or "Tema roxo")
end)

settingButton("TESTAR NOTIFICAÇÃO", function()
    notify("HARV HUB", "Notificação funcionando!")
end)

settingButton("ATUALIZAR JOGADORES", function()
    refreshPlayers()
    notify("HARV HUB", "Lista atualizada!")
end)

-- ABRIR E FECHAR

Float.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

showPage("Início")
refreshPlayers()
updateCanvas(HomePage)
updateCanvas(SettingsPage)

-- VALIDAÇÃO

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
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["apikey"] = SUPABASE_KEY,
                    ["Authorization"] = "Bearer " .. SUPABASE_KEY
                },
                Body = HttpService:JSONEncode({
                    p_key_code = key,
                    p_device_id = DEVICE_ID
                })
            })
        end)

        checking = false
        Verify.Text = "VERIFICAR KEY"

        if not success or not response then
            LoginStatus.Text = "Falha na conexão."
            LoginStatus.TextColor3 = RED
            return
        end

        local result = response.Body or ""

        pcall(function()
            result = HttpService:JSONDecode(result)
        end)

        if result == "OK" then
            LoginStatus.Text = "KEY ACEITA!"
            LoginStatus.TextColor3 = GREEN

            task.wait(0.5)

            Login.Visible = false
            Main.Visible = true
            Float.Visible = true

            notify("HARV HUB", "Bem-vindo ao hub!")
            print("HARV HUB V4 iniciado!")
        elseif result == "DEVICE_USED" then
            LoginStatus.Text = "Key usada em outro dispositivo."
            LoginStatus.TextColor3 = RED
        else
            LoginStatus.Text = "Key inválida ou expirada."
            LoginStatus.TextColor3 = RED
        end
    end)
end

Verify.MouseButton1Click:Connect(validateKey)

KeyBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        validateKey()
    end
end)

print("HARV HUB V4 carregado!")
