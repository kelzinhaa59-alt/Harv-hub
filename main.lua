
-- HARV HUB V3 REBUILT
-- Base simples para Arceus Neo
-- MM2 | Login Supabase | Interface mobile

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local Player = Players.LocalPlayer

-- CONFIGURAÇÃO SUPABASE
local SUPABASE_URL = "https://ulgwrvydgjrctwrqqdkn.supabase.co"
local SUPABASE_KEY = "sb_publishable_m_JfUxksdvDARaed6fSlwA_pAWLD8kB"

-- SERVIÇOS HTTP DO EXECUTOR
local httpRequest =
    request or
    http_request or
    (syn and syn.request)

-- IDENTIFICADOR DO DISPOSITIVO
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
    if old then
        old:Destroy()
    end
end)

local GUI = Instance.new("ScreenGui")
GUI.Name = "HARV_HUB"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = Parent

-- CORES
local RED = Color3.fromRGB(220, 35, 55)
local DARK = Color3.fromRGB(13, 13, 17)
local PANEL = Color3.fromRGB(23, 23, 29)
local WHITE = Color3.fromRGB(245, 245, 245)
local GRAY = Color3.fromRGB(155, 155, 165)

-- FUNÇÕES VISUAIS
local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = object
    return c
end

local function stroke(object, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or RED
    s.Thickness = thickness or 1
    s.Parent = object
    return s
end

local function label(parent, text, size, position, fontSize, color)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.Size = size
    l.Position = position
    l.Font = Enum.Font.Gotham
    l.TextSize = fontSize or 13
    l.TextColor3 = color or WHITE
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function button(parent, text, size, position)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = RED
    b.Text = text
    b.TextColor3 = WHITE
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 7)
    return b
end

local function makeDraggable(object, handle)
    local dragging = false
    local dragStart
    local startPosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = object.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart

            object.Position = UDim2.new(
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

-- JANELA DE LOGIN
local Login = Instance.new("Frame")
Login.Name = "Login"
Login.Size = UDim2.new(0, 290, 0, 190)
Login.Position = UDim2.new(0.5, -145, 0.5, -95)
Login.BackgroundColor3 = DARK
Login.Parent = GUI
corner(Login, 12)
stroke(Login, RED, 1.5)

local LoginTop = Instance.new("Frame")
LoginTop.Size = UDim2.new(1, 0, 0, 42)
LoginTop.BackgroundColor3 = PANEL
LoginTop.Parent = Login
corner(LoginTop, 10)

label(
    LoginTop,
    "HARV HUB",
    UDim2.new(1, -20, 1, 0),
    UDim2.new(0, 14, 0, 0),
    17,
    RED
).Font = Enum.Font.GothamBlack

label(
    Login,
    "Insira sua key para continuar",
    UDim2.new(1, -30, 0, 25),
    UDim2.new(0, 15, 0, 53),
    12,
    GRAY
)

local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -30, 0, 38)
KeyBox.Position = UDim2.new(0, 15, 0, 83)
KeyBox.BackgroundColor3 = PANEL
KeyBox.PlaceholderText = "Digite sua key..."
KeyBox.PlaceholderColor3 = GRAY
KeyBox.Text = ""
KeyBox.TextColor3 = WHITE
KeyBox.TextSize = 13
KeyBox.Font = Enum.Font.Gotham
KeyBox.ClearTextOnFocus = false
KeyBox.Parent = Login
corner(KeyBox, 7)
stroke(KeyBox, Color3.fromRGB(55, 55, 65), 1)

local Verify = button(
    Login,
    "VERIFICAR KEY",
    UDim2.new(1, -30, 0, 36),
    UDim2.new(0, 15, 0, 132)
)

local LoginStatus = label(
    Login,
    "HARV HUB V3",
    UDim2.new(1, -30, 0, 18),
    UDim2.new(0, 15, 0, 170),
    10,
    GRAY
)

makeDraggable(Login, LoginTop)

-- JANELA PRINCIPAL
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 300, 0, 230)
Main.Position = UDim2.new(0.5, -150, 0.5, -115)
Main.BackgroundColor3 = DARK
Main.Visible = false
Main.Parent = GUI
corner(Main, 12)
stroke(Main, RED, 1.5)

local MainTop = Instance.new("Frame")
MainTop.Size = UDim2.new(1, 0, 0, 43)
MainTop.BackgroundColor3 = PANEL
MainTop.Parent = Main
corner(MainTop, 10)

label(
    MainTop,
    "HARV HUB",
    UDim2.new(1, -65, 1, 0),
    UDim2.new(0, 14, 0, 0),
    17,
    RED
).Font = Enum.Font.GothamBlack

local Close = button(
    MainTop,
    "X",
    UDim2.new(0, 30, 0, 28),
    UDim2.new(1, -38, 0, 7)
)

Close.BackgroundColor3 = Color3.fromRGB(55, 30, 35)

label(
    Main,
    "Bem-vindo ao HARV HUB!",
    UDim2.new(1, -30, 0, 28),
    UDim2.new(0, 15, 0, 58),
    15,
    WHITE
).Font = Enum.Font.GothamBold

label(
    Main,
    "Versão 3.0 • Murder Mystery 2",
    UDim2.new(1, -30, 0, 22),
    UDim2.new(0, 15, 0, 87),
    11,
    GRAY
)

local StatusBox = Instance.new("Frame")
StatusBox.Size = UDim2.new(1, -30, 0, 45)
StatusBox.Position = UDim2.new(0, 15, 0, 120)
StatusBox.BackgroundColor3 = PANEL
StatusBox.Parent = Main
corner(StatusBox, 7)

label(
    StatusBox,
    "●  HARV HUB ATIVO",
    UDim2.new(1, -15, 1, 0),
    UDim2.new(0, 12, 0, 0),
    12,
    Color3.fromRGB(90, 220, 130)
)

local Info = label(
    Main,
    "Interface carregada com sucesso.",
    UDim2.new(1, -30, 0, 20),
    UDim2.new(0, 15, 0, 181),
    10,
    GRAY
)

makeDraggable(Main, MainTop)

-- BOTÃO FLUTUANTE H
local Float = Instance.new("TextButton")
Float.Name = "HARV_H"
Float.Size = UDim2.new(0, 48, 0, 48)
Float.Position = UDim2.new(0, 18, 0.5, -24)
Float.BackgroundColor3 = RED
Float.Text = "H"
Float.TextColor3 = WHITE
Float.TextSize = 23
Float.Font = Enum.Font.GothamBlack
Float.Visible = false
Float.Parent = GUI
corner(Float, 50)
stroke(Float, WHITE, 1)

-- ARRASTAR O BOTÃO H
makeDraggable(Float, Float)

-- ABRIR / FECHAR
Float.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- VALIDAÇÃO DA KEY
local checking = false

local function validateKey()
    if checking then
        return
    end

    local key = KeyBox.Text:gsub("%s+", "")

    if key == "" then
        LoginStatus.Text = "Digite sua key primeiro."
        LoginStatus.TextColor3 = RED
        return
    end

    if not httpRequest then
        LoginStatus.Text = "HTTP não disponível no executor."
        LoginStatus.TextColor3 = RED
        return
    end

    checking = true
    Verify.Text = "VERIFICANDO..."
    LoginStatus.Text = "Conectando ao servidor..."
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

        local body = response.Body or ""
        local result = body

        pcall(function()
            result = HttpService:JSONDecode(body)
        end)

        if result == "OK" then
            LoginStatus.Text = "KEY ACEITA!"
            LoginStatus.TextColor3 = Color3.fromRGB(90, 220, 130)

            task.wait(0.5)

            Login.Visible = false
            Main.Visible = true
            Float.Visible = true

            print("HARV HUB carregado!")
        elseif result == "DEVICE_USED" then
            LoginStatus.Text = "Key já utilizada em outro dispositivo."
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

print("HARV HUB V3 iniciado!")
