
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local SUPABASE_URL = "https://ulgwrvydgjrctwrqqdkn.supabase.co"
local SUPABASE_KEY = "sb_publishable_m_JfUxksdvDARaed6fSlwA_pAWLD8kB"

local player = Players.LocalPlayer

local function getDeviceId()
    return game:GetService("RbxAnalyticsService"):GetClientId()
end

local parent
pcall(function()
    parent = gethui()
end)

if not parent then
    parent = player:WaitForChild("PlayerGui")
end

local old = parent:FindFirstChild("HARV_HUB")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "HARV_HUB"
gui.ResetOnSpawn = false
gui.Parent = parent

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function label(parent, text, size, pos, color)
    local l = Instance.new("TextLabel")
    l.Size = size
    l.Position = pos
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color
    l.TextSize = 15
    l.Font = Enum.Font.GothamBold
    l.Parent = parent
    return l
end

-- LOGIN
local Login = Instance.new("Frame")
Login.Size = UDim2.fromOffset(290, 190)
Login.Position = UDim2.new(0.5, -145, 0.5, -95)
Login.BackgroundColor3 = Color3.fromRGB(15,15,15)
Login.Active = true
Login.Parent = gui
corner(Login, 12)

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(210,25,25)
border.Thickness = 2
border.Parent = Login

label(Login, "HARV HUB", UDim2.new(1,0,0,40),
    UDim2.new(0,0,0,8), Color3.fromRGB(255,35,35))

local Input = Instance.new("TextBox")
Input.Size = UDim2.new(1,-30,0,38)
Input.Position = UDim2.new(0,15,0,58)
Input.BackgroundColor3 = Color3.fromRGB(35,35,35)
Input.PlaceholderText = "Digite sua key..."
Input.Text = ""
Input.TextColor3 = Color3.new(1,1,1)
Input.PlaceholderColor3 = Color3.fromRGB(160,160,160)
Input.Font = Enum.Font.Gotham
Input.TextSize = 14
Input.Parent = Login
corner(Input, 7)

local Verify = Instance.new("TextButton")
Verify.Size = UDim2.new(1,-30,0,36)
Verify.Position = UDim2.new(0,15,0,108)
Verify.BackgroundColor3 = Color3.fromRGB(170,20,20)
Verify.Text = "VERIFICAR KEY"
Verify.TextColor3 = Color3.new(1,1,1)
Verify.Font = Enum.Font.GothamBold
Verify.TextSize = 14
Verify.Parent = Login
corner(Verify, 7)

local Status = label(Login, "Aguardando key...",
    UDim2.new(1,-20,0,22), UDim2.new(0,10,0,153),
    Color3.fromRGB(200,200,200))

-- PAINEL PRINCIPAL
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(300,230)
Main.Position = UDim2.new(0.5,-150,0.5,-115)
Main.BackgroundColor3 = Color3.fromRGB(13,13,13)
Main.Visible = false
Main.Active = true
Main.Parent = gui
corner(Main,12)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(190,20,20)
mainStroke.Thickness = 2
mainStroke.Parent = Main

label(Main,"HARV HUB",UDim2.new(1,0,0,50),
    UDim2.new(0,0,0,10),Color3.fromRGB(255,40,40))

label(Main,"Bem-vindo ao HARV HUB!",
    UDim2.new(1,0,0,50),UDim2.new(0,0,0,80),
    Color3.fromRGB(255,255,255))

label(Main,"KEY DEMO | V1.0",
    UDim2.new(1,0,0,25),UDim2.new(0,0,1,-35),
    Color3.fromRGB(220,35,35))

-- BOTÃO FLUTUANTE
local Float = Instance.new("TextButton")
Float.Size = UDim2.fromOffset(55,55)
Float.Position = UDim2.new(0,20,0.45,0)
Float.BackgroundColor3 = Color3.fromRGB(18,18,18)
Float.Text = "H"
Float.TextColor3 = Color3.fromRGB(255,40,40)
Float.TextSize = 28
Float.Font = Enum.Font.GothamBold
Float.Visible = false
Float.Active = true
Float.Parent = gui
corner(Float,100)

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(220,25,25)
floatStroke.Thickness = 2
floatStroke.Parent = Float

-- MOVIMENTAÇÃO
local function makeDraggable(obj, onTap)
    local dragInput
    local dragStart
    local startPos
    local moved = false

    UIS.InputBegan:Connect(function(input)
        if not obj.Visible then return end

        local isTouch = input.UserInputType == Enum.UserInputType.Touch
        local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1

        if not isTouch and not isMouse then return end

        local pos = input.Position
        local absolute = obj.AbsolutePosition
        local size = obj.AbsoluteSize

        if pos.X >= absolute.X and pos.X <= absolute.X + size.X
        and pos.Y >= absolute.Y and pos.Y <= absolute.Y + size.Y then
            dragInput = input
            dragStart = pos
            startPos = obj.Position
            moved = false
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if not dragInput then return end

        if input == dragInput
        or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart

            if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
                moved = true
            end

            obj.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if not dragInput then return end

        local isTouchEnd = input == dragInput
        local isMouseEnd =
            dragInput.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseButton1

        if isTouchEnd or isMouseEnd then
            if not moved and onTap then
                onTap()
            end

            dragInput = nil
            dragStart = nil
            startPos = nil
        end
    end)
end

makeDraggable(Login)
makeDraggable(Main)

makeDraggable(Float, function()
    Main.Visible = not Main.Visible
end)

-- VERIFICAR KEY
Verify.MouseButton1Click:Connect(function()
    local requestFunction =
        request or http_request or
        (syn and syn.request)

    if not requestFunction then
        Status.Text = "Executor sem suporte HTTP!"
        return
    end

    Status.Text = "Verificando key..."
    Verify.Active = false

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
                p_key_code = Input.Text,
                p_device_id = getDeviceId()
            })
        })
    end)

    Verify.Active = true

    if not success then
        Status.Text = "Erro de conexão!"
        warn(response)
        return
    end

    local result
    pcall(function()
        result = HttpService:JSONDecode(response.Body)
    end)

    if result == "OK" then
        Status.Text = "KEY ACEITA!"
        Status.TextColor3 = Color3.fromRGB(50,255,100)
        task.wait(0.5)
        Login.Visible = false
        Float.Visible = true

    elseif result == "DEVICE_USED" then
        Status.Text = "KEY JÁ UTILIZADA!"

    else
        Status.Text = "KEY INVÁLIDA!"
    end
end)

print("HARV HUB carregado!")
