
--[[
    HARV HUB V6
    MM2 | Mobile Edition
    Ambiente próprio / Roblox Studio
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HARVHUB_V6"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(330, 390)
Main.Position = UDim2.new(0.5, -165, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 48)
Title.BackgroundColor3 = Color3.fromRGB(150, 20, 35)
Title.Text = "HARV HUB V6"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextSize = 22
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

local Tabs = Instance.new("Frame")
Tabs.Position = UDim2.fromOffset(8, 58)
Tabs.Size = UDim2.new(1, -16, 0, 42)
Tabs.BackgroundTransparency = 1
Tabs.Parent = Main

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(8, 108)
Content.Size = UDim2.new(1, -16, 1, -116)
Content.BackgroundTransparency = 1
Content.Parent = Main

local pages = {}
local names = {"HOME", "ESP", "TRACKER", "COINS", "SETTINGS"}

for i, name in ipairs(names) do
    local page = Instance.new("Frame")
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = i == 1
    page.Parent = Content
    pages[name] = page

    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0.2, -3, 1, 0)
    tab.Position = UDim2.new((i-1)*0.2, 0, 0, 0)
    tab.BackgroundColor3 = Color3.fromRGB(45, 25, 30)
    tab.Text = name
    tab.TextColor3 = Color3.new(1,1,1)
    tab.TextSize = 10
    tab.Font = Enum.Font.GothamBold
    tab.Parent = Tabs

    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 6)

    tab.MouseButton1Click:Connect(function()
        for _, p in pairs(pages) do
            p.Visible = false
        end
        page.Visible = true
    end)
end

local function label(parent, text, y)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 35)
    l.Position = UDim2.fromOffset(0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.new(1,1,1)
    l.TextSize = 14
    l.Font = Enum.Font.GothamBold
    l.Parent = parent
    return l
end

local function button(parent, text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 38)
    b.Position = UDim2.fromOffset(0, y)
    b.BackgroundColor3 = Color3.fromRGB(120, 25, 40)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = parent

    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(callback)
    return b
end

label(pages.HOME, "Bem-vindo ao HARV HUB!", 10)
label(pages.HOME, "Versão: V6 Mobile", 48)
label(pages.HOME, "Status: Interface carregada", 86)

local espEnabled = false
local highlights = {}

button(pages.ESP, "ESP: OFF", 10, function()
    espEnabled = not espEnabled

    for _, highlight in pairs(highlights) do
        highlight:Destroy()
    end
    table.clear(highlights)

    if espEnabled then
        for _, target in ipairs(Players:GetPlayers()) do
            if target ~= Player and target.Character then
                local h = Instance.new("Highlight")
                h.FillColor = Color3.fromRGB(220, 35, 55)
                h.OutlineColor = Color3.new(1,1,1)
                h.Adornee = target.Character
                h.Parent = ScreenGui
                highlights[target] = h
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(target)
    if highlights[target] then
        highlights[target]:Destroy()
        highlights[target] = nil
    end
end)

Players.PlayerAdded:Connect(function(target)
    target.CharacterAdded:Connect(function(character)
        if espEnabled then
            local h = Instance.new("Highlight")
            h.FillColor = Color3.fromRGB(220, 35, 55)
            h.Adornee = character
            h.Parent = ScreenGui
            highlights[target] = h
        end
    end)
end)

label(pages.TRACKER, "Rastreamento de teste", 10)
label(pages.TRACKER, "Jogadores no servidor:", 48)

local count = label(pages.TRACKER, "0", 85)

RunService.Heartbeat:Connect(function()
    if ScreenGui.Parent then
        count.Text = tostring(#Players:GetPlayers())
    end
end)

label(pages.COINS, "Localizador de moedas", 10)
label(pages.COINS, "Área reservada para testes próprios.", 48)

label(pages.SETTINGS, "Configurações", 10)

button(pages.SETTINGS, "Fechar HARV HUB", 55, function()
    ScreenGui:Destroy()
end)

-- Arrastar painel no celular
local dragging = false
local dragStart
local startPos

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

print("HARV HUB V6 carregado!")
