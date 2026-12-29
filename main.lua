
-- HARV HUB V3.0 | MURDER MYSTERY 2
-- Sistema de key + painel + configurações salvas

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Analytics = game:GetService("RbxAnalyticsService")
local StarterGui = game:GetService("StarterGui")

local Player = Players.LocalPlayer

-- MM2
if game.PlaceId ~= 142823291 then
    warn("HARV HUB: Entre no Murder Mystery 2!")
    return
end

-- SUPABASE
local SUPABASE_URL = "https://ulgwrvydgjrctwrqqdkn.supabase.co"
local SUPABASE_KEY = "sb_publishable_m_JfUxksdvDARaed6fSlwA_pAWLD8kB"

local function DeviceId()
    local success, result = pcall(function()
        return Analytics:GetClientId()
    end)
    return success and result or "UNKNOWN"
end

-- CONFIGURAÇÕES
local Config = {
    Theme = "Red",
    Transparency = 0,
    Notifications = true
}

local CONFIG_FILE = "HarvHub_Config.json"

local function SaveConfig()
    if writefile then
        pcall(function()
            writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
        end)
    end
end

local function LoadConfig()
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

LoadConfig()

local function Notify(message)
    if Config.Notifications then
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = "HARV HUB",
                Text = message,
                Duration = 3
            })
        end)
    end
end

-- INTERFACE
local GUI = Instance.new("ScreenGui")
GUI.Name = "HARV_HUB"
GUI.ResetOnSpawn = false

local parent
pcall(function()
    parent = gethui()
end)

GUI.Parent = parent or Player:WaitForChild("PlayerGui")

local function Create(class, properties, parentObject)
    local obj = Instance.new(class)
    for k, v in pairs(properties) do
        obj[k] = v
    end
    obj.Parent = parentObject
    return obj
end

local function ThemeColor()
    if Config.Theme == "Blue" then
        return Color3.fromRGB(35, 110, 255)
    elseif Config.Theme == "Purple" then
        return Color3.fromRGB(145, 65, 255)
    end
    return Color3.fromRGB(220, 35, 55)
end

local function Round(obj)
    Create("UICorner", {
        CornerRadius = UDim.new(0, 10)
    }, obj)
end

local function Draggable(obj)
    local dragging = false
    local dragStart, startPos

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

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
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

-- PAINEL DE LOGIN
local Login = Create("Frame", {
    Size = UDim2.fromOffset(290, 190),
    Position = UDim2.new(0.5, -145, 0.5, -95),
    BackgroundColor3 = Color3.fromRGB(15, 15, 20),
    BackgroundTransparency = Config.Transparency,
    BorderSizePixel = 0
}, GUI)

Round(Login)
Draggable(Login)

Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 45),
    BackgroundTransparency = 1,
    Text = "HARV HUB",
    TextColor3 = ThemeColor(),
    TextSize = 25,
    Font = Enum.Font.GothamBold
}, Login)

local KeyBox = Create("TextBox", {
    Size = UDim2.new(1, -30, 0, 38),
    Position = UDim2.fromOffset(15, 60),
    BackgroundColor3 = Color3.fromRGB(30, 30, 38),
    TextColor3 = Color3.new(1, 1, 1),
    PlaceholderText = "Digite sua key...",
    PlaceholderColor3 = Color3.fromRGB(150, 150, 150),
    Text = "",
    TextSize = 14,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, Login)

Round(KeyBox)

local Verify = Create("TextButton", {
    Size = UDim2.new(1, -30, 0, 38),
    Position = UDim2.fromOffset(15, 110),
    BackgroundColor3 = ThemeColor(),
    Text = "VERIFICAR KEY",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, Login)

Round(Verify)

local Status = Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 25),
    Position = UDim2.fromOffset(10, 155),
    BackgroundTransparency = 1,
    Text = "Aguardando key...",
    TextColor3 = Color3.fromRGB(180, 180, 180),
    TextSize = 12,
    Font = Enum.Font.Gotham
}, Login)

-- PAINEL PRINCIPAL
local Main = Create("Frame", {
    Size = UDim2.fromOffset(300, 260),
    Position = UDim2.new(0.5, -150, 0.5, -130),
    BackgroundColor3 = Color3.fromRGB(15, 15, 20),
    BackgroundTransparency = Config.Transparency,
    BorderSizePixel = 0,
    Visible = false
}, GUI)

Round(Main)
Draggable(Main)

Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 45),
    BackgroundTransparency = 1,
    Text = "HARV HUB | MM2",
    TextColor3 = ThemeColor(),
    TextSize = 19,
    Font = Enum.Font.GothamBold
}, Main)

local function MakeButton(text, y, callback)
    local button = Create("TextButton", {
        Size = UDim2.new(1, -30, 0, 35),
        Position = UDim2.fromOffset(15, y),
        BackgroundColor3 = Color3.fromRGB(35, 35, 45),
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 13,
        Font = Enum.Font.GothamBold
    }, Main)

    Round(button)
    button.MouseButton1Click:Connect(callback)
    return button
end

local themeButton
local transparencyButton
local notificationButton

themeButton = MakeButton("Tema: " .. Config.Theme, 55, function()
    if Config.Theme == "Red" then
        Config.Theme = "Blue"
    elseif Config.Theme == "Blue" then
        Config.Theme = "Purple"
    else
        Config.Theme = "Red"
    end

    themeButton.Text = "Tema: " .. Config.Theme
    themeButton.BackgroundColor3 = ThemeColor()
    SaveConfig()
    Notify("Tema atualizado!")
end)

transparencyButton = MakeButton(
    "Transparência: " .. Config.Transparency,
    100,
    function()
        if Config.Transparency == 0 then
            Config.Transparency = 0.25
        elseif Config.Transparency == 0.25 then
            Config.Transparency = 0.5
        else
            Config.Transparency = 0
        end

        Main.BackgroundTransparency = Config.Transparency
        Login.BackgroundTransparency = Config.Transparency

        transparencyButton.Text =
            "Transparência: " .. Config.Transparency

        SaveConfig()
    end
)

notificationButton = MakeButton(
    "Notificações: " .. (Config.Notifications and "ON" or "OFF"),
    145,
    function()
        Config.Notifications = not Config.Notifications

        notificationButton.Text =
            "Notificações: " ..
            (Config.Notifications and "ON" or "OFF")

        SaveConfig()
        Notify("Configuração atualizada!")
    end
)

MakeButton("Salvar configurações", 190, function()
    SaveConfig()
    Notify("Configurações salvas!")
end)

-- BOTÃO FLUTUANTE H
local Float = Create("TextButton", {
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 20, 0.5, -27),
    BackgroundColor3 = ThemeColor(),
    Text = "H",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 25,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, GUI)

Round(Float)

local moved = false
local startPosition

Float.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        moved = false
        startPosition = input.Position
    end
end)

Float.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        local connection
        connection = UIS.InputChanged:Connect(function(changed)
            if changed == input then
                local delta = changed.Position - startPosition
                if delta.Magnitude > 8 then
                    moved = true
                    Float.Position = UDim2.new(
                        Float.Position.X.Scale,
                        Float.Position.X.Offset + delta.X,
                        Float.Position.Y.Scale,
                        Float.Position.Y.Offset + delta.Y
                    )
                    startPosition = changed.Position
                end
            end
        end)

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                connection:Disconnect()
            end
        end)
    end
end)

Float.Activated:Connect(function()
    if not moved then
        Main.Visible = not Main.Visible
    end
end)

-- VALIDAÇÃO DA KEY
local busy = false

Verify.MouseButton1Click:Connect(function()
    if busy then return end

    local key = KeyBox.Text
    if key == "" then
        Status.Text = "Digite sua key!"
        return
    end

    busy = true
    Status.Text = "Verificando..."

    local requestFunction =
        (syn and syn.request) or
        http_request or
        request

    if not requestFunction then
        Status.Text = "Executor sem suporte HTTP."
        busy = false
        return
    end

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
                p_key_code = key,
                p_device_id = DeviceId()
            })
        })
    end)

    if not success or not response then
        Status.Text = "Erro de conexão."
        busy = false
        return
    end

    local decoded
    pcall(function()
        decoded = HttpService:JSONDecode(response.Body)
    end)

    if decoded == "OK" then
        Status.Text = "Key aprovada!"
        Login.Visible = false
        Main.Visible = true
        Notify("Bem-vindo ao HARV HUB!")
    elseif decoded == "DEVICE_USED" then
        Status.Text = "Key vinculada a outro dispositivo."
    else
        Status.Text = "Key inválida!"
    end

    busy = false
end)

print("HARV HUB V3.0 carregado!")
