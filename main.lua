
-- HARV HUB | Interface v1.0
-- Interface visual para Arceus X Neo

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- Evitar interfaces duplicadas
local guiParent

pcall(function()
    guiParent = gethui()
end)

if not guiParent then
    guiParent = player:WaitForChild("PlayerGui")
end

local old = guiParent:FindFirstChild("HARV_HUB")
if old then
    old:Destroy()
end

-- ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HARV_HUB"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

-- Função de arrastar
local function makeDraggable(object, handle)
    local dragging = false
    local dragStart
    local startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = object.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart

            object.Position = UDim2.new(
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

-- Botão flutuante
local Float = Instance.new("TextButton")
Float.Name = "HARV_Button"
Float.Size = UDim2.new(0, 55, 0, 55)
Float.Position = UDim2.new(0, 20, 0.45, 0)
Float.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
Float.Text = "H"
Float.TextColor3 = Color3.fromRGB(255, 40, 40)
Float.TextSize = 28
Float.Font = Enum.Font.GothamBold
Float.Parent = ScreenGui

Instance.new("UICorner", Float).CornerRadius = UDim.new(1, 0)

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(220, 25, 25)
floatStroke.Thickness = 2
floatStroke.Parent = Float

makeDraggable(Float, Float)

-- Painel principal
local Main = Instance.new("Frame")
Main.Name = "MainPanel"
Main.Size = UDim2.new(0, 300, 0, 230)
Main.Position = UDim2.new(0.5, -150, 0.5, -115)
Main.BackgroundColor3 = Color3.fromRGB(13, 13, 13)
Main.Visible = false
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(190, 20, 20)
stroke.Thickness = 2
stroke.Parent = Main

-- Cabeçalho
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Color3.fromRGB(35, 8, 8)
Header.Parent = Main

Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

makeDraggable(Main, Header)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -55, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "HARV HUB"
Title.TextColor3 = Color3.fromRGB(255, 40, 40)
Title.TextSize = 21
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Botão fechar
local Close = Instance.new("TextButton")
Close.Size = UDim2.new(0, 38, 0, 38)
Close.Position = UDim2.new(1, -43, 0, 5)
Close.BackgroundColor3 = Color3.fromRGB(100, 15, 15)
Close.Text = "X"
Close.TextColor3 = Color3.new(1, 1, 1)
Close.TextSize = 18
Close.Font = Enum.Font.GothamBold
Close.Parent = Header

Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 8)

-- Texto central
local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(1, -20, 0, 65)
Info.Position = UDim2.new(0, 10, 0, 75)
Info.BackgroundTransparency = 1
Info.Text = "Bem-vindo ao HARV HUB!\nInterface carregada com sucesso."
Info.TextColor3 = Color3.fromRGB(230, 230, 230)
Info.TextSize = 15
Info.Font = Enum.Font.Gotham
Info.TextWrapped = true
Info.Parent = Main

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, 0, 0, 25)
Status.Position = UDim2.new(0, 0, 1, -35)
Status.BackgroundTransparency = 1
Status.Text = "HARV HUB | V1.0"
Status.TextColor3 = Color3.fromRGB(220, 35, 35)
Status.TextSize = 12
Status.Font = Enum.Font.GothamBold
Status.Parent = Main

-- Abrir e fechar
Float.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

print("HARV HUB carregado!")
