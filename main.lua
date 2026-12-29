-- HARV HUB V5 | MM2
-- Painel mobile para Arceus X
-- Base funcional: interface, jogadores, FOV visual e configurações
-- Não inclui ESP de funções ocultas nem aimbot.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- CONFIGURAÇÕES
local HUB_NAME = "HARV HUB"
local VERSION = "V5"
local FOV_ENABLED = false
local FOV_SIZE = 150
local NOTIFICATIONS = true
local DARK_THEME = true

-- INTERFACE
local GUI = Instance.new("ScreenGui")
GUI.Name = "HarvHubV5"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parent
pcall(function()
    parent = gethui()
end)

if not parent then
    parent = Player:WaitForChild("PlayerGui")
end

GUI.Parent = parent

local COLORS = {
    Background = Color3.fromRGB(13, 13, 19),
    Panel = Color3.fromRGB(23, 23, 33),
    Button = Color3.fromRGB(35, 35, 49),
    Accent = Color3.fromRGB(145, 85, 255),
    Text = Color3.fromRGB(245, 245, 255),
    Muted = Color3.fromRGB(155, 155, 175)
}

local function notify(message)
    if not NOTIFICATIONS then return end

    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = HUB_NAME,
            Text = message,
            Duration = 3
        })
    end)
end

local function create(class, props, parentObject)
    local obj = Instance.new(class)

    for property, value in pairs(props or {}) do
        obj[property] = value
    end

    obj.Parent = parentObject
    return obj
end

local function corner(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, object)
end

local function stroke(object, color, thickness)
    create("UIStroke", {
        Color = color or COLORS.Accent,
        Thickness = thickness or 1
    }, object)
end

-- BOTÃO FLUTUANTE
local floating = create("TextButton", {
    Name = "HarvFloatingButton",
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 18, 0.45, 0),
    BackgroundColor3 = COLORS.Accent,
    Text = "H",
    TextColor3 = COLORS.Text,
    TextSize = 25,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    ZIndex = 20
}, GUI)

corner(floating, 16)
stroke(floating, Color3.fromRGB(205, 175, 255), 2)

-- PAINEL PRINCIPAL
local main = create("Frame", {
    Name = "MainPanel",
    Size = UDim2.fromOffset(340, 390),
    Position = UDim2.new(0.5, -170, 0.5, -195),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    Visible = true
}, GUI)

corner(main, 12)
stroke(main, COLORS.Accent, 1.5)

-- CABEÇALHO
local header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, main)

corner(header, 12)

create("TextLabel", {
    Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(1, -65, 1, 0),
    BackgroundTransparency = 1,
    Text = HUB_NAME .. "  " .. VERSION,
    TextColor3 = COLORS.Text,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local close = create("TextButton", {
    Size = UDim2.fromOffset(36, 36),
    Position = UDim2.new(1, -43, 0, 8),
    BackgroundColor3 = Color3.fromRGB(160, 55, 65),
    Text = "×",
    TextColor3 = COLORS.Text,
    TextSize = 24,
    Font = Enum.Font.GothamBold
}, header)

corner(close, 9)

-- NAVEGAÇÃO
local nav = create("Frame", {
    Position = UDim2.fromOffset(8, 60),
    Size = UDim2.new(1, -16, 0, 38),
    BackgroundTransparency = 1
}, main)

local navLayout = create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 4)
}, nav)

local content = create("Frame", {
    Position = UDim2.fromOffset(10, 105),
    Size = UDim2.new(1, -20, 1, -115),
    BackgroundTransparency = 1,
    ClipsDescendants = true
}, main)

local pages = {}
local tabButtons = {}

local function newPage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, content)

    create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 3),
        PaddingRight = UDim.new(0, 3)
    }, page)

    pages[name] = page
    return page
end

local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end

    for tabName, button in pairs(tabButtons) do
        button.BackgroundColor3 =
            tabName == name and COLORS.Accent or COLORS.Button
    end
end

local function addTab(name, label)
    local button = create("TextButton", {
        Name = name .. "Tab",
        Size = UDim2.new(0, 61, 0, 32),
        BackgroundColor3 = COLORS.Button,
        Text = label,
        TextColor3 = COLORS.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold
    }, nav)

    corner(button, 7)
    tabButtons[name] = button

    button.MouseButton1Click:Connect(function()
        showPage(name)
    end)
end

local home = newPage("Início")
local playersPage = newPage("Jogadores")
local visual = newPage("Visual")
local settings = newPage("Configurações")
local about = newPage("Sobre")

addTab("Início", "INÍCIO")
addTab("Jogadores", "PLAYERS")
addTab("Visual", "VISUAL")
addTab("Configurações", "AJUSTES")
addTab("Sobre", "SOBRE")

-- COMPONENTES DAS ABAS
local function label(parentObject, text, height)
    return create("TextLabel", {
        Size = UDim2.new(1, 0, 0, height or 34),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = COLORS.Text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parentObject)
end

local function button(parentObject, text, callback)
    local b = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = COLORS.Button,
        Text = text,
        TextColor3 = COLORS.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true
    }, parentObject)

    corner(b, 8)
    b.MouseButton1Click:Connect(callback)

    return b
end

-- ABA INÍCIO
label(home, "Bem-vindo ao HARV HUB!", 35)
label(home, "Painel mobile para Murder Mystery 2.", 28)
label(home, "Status: interface carregada.", 28)

button(home, "ATUALIZAR LISTA DE JOGADORES", function()
    notify("Lista de jogadores atualizada.")
end)

label(home, "Use as abas acima para acessar as funções.", 48)

-- ABA JOGADORES
label(playersPage, "JOGADORES NO SERVIDOR", 30)

local playerList = create("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1
}, playersPage)

create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, playerList)

local function refreshPlayers()
    for _, child in ipairs(playerList:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    for _, target in ipairs(Players:GetPlayers()) do
        local item = create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = COLORS.Panel,
            Text = "  " .. target.DisplayName .. "  (@" .. target.Name .. ")",
            TextColor3 = COLORS.Text,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left
        }, playerList)

        corner(item, 6)
    end
end

button(playersPage, "ATUALIZAR JOGADORES", refreshPlayers)
refreshPlayers()

Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(refreshPlayers)

-- ABA VISUAL
label(visual, "FOV VISUAL", 30)
label(visual, "Exibe um círculo na tela. Não mira nem altera o jogo.", 42)

local fovButton
local sizeLabel

-- CÍRCULO VISUAL
local fovCircle = create("Frame", {
    Name = "HarvFOVCircle",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(FOV_SIZE, FOV_SIZE),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 10
}, GUI)

corner(fovCircle, 500)

local fovStroke = create("UIStroke", {
    Color = COLORS.Accent,
    Thickness = 2,
    Transparency = 0.1
}, fovCircle)

fovButton = button(visual, "FOV: DESATIVADO", function()
    FOV_ENABLED = not FOV_ENABLED
    fovCircle.Visible = FOV_ENABLED
    fovButton.Text = FOV_ENABLED and "FOV: ATIVADO" or "FOV: DESATIVADO"
    notify(FOV_ENABLED and "FOV visual ativado." or "FOV visual desativado.")
end)

sizeLabel = label(visual, "Tamanho do círculo: " .. FOV_SIZE, 28)

button(visual, "AUMENTAR FOV", function()
    FOV_SIZE = math.min(FOV_SIZE + 10, 400)
    fovCircle.Size = UDim2.fromOffset(FOV_SIZE, FOV_SIZE)
    sizeLabel.Text = "Tamanho do círculo: " .. FOV_SIZE
end)

button(visual, "DIMINUIR FOV", function()
    FOV_SIZE = math.max(FOV_SIZE - 10, 40)
    fovCircle.Size = UDim2.fromOffset(FOV_SIZE, FOV_SIZE)
    sizeLabel.Text = "Tamanho do círculo: " .. FOV_SIZE
end)

-- ABA CONFIGURAÇÕES
label(settings, "CONFIGURAÇÕES", 30)

button(settings, "ALTERAR TEMA", function()
    DARK_THEME = not DARK_THEME

    if DARK_THEME then
        COLORS.Background = Color3.fromRGB(13, 13, 19)
        COLORS.Panel = Color3.fromRGB(23, 23, 33)
    else
        COLORS.Background = Color3.fromRGB(225, 225, 235)
        COLORS.Panel = Color3.fromRGB(195, 195, 210)
    end

    main.BackgroundColor3 = COLORS.Background
    header.BackgroundColor3 = COLORS.Panel
    notify("Tema alterado.")
end)

button(settings, "NOTIFICAÇÕES: LIGAR/DESLIGAR", function()
    NOTIFICATIONS = not NOTIFICATIONS
    if NOTIFICATIONS then
        notify("Notificações ativadas.")
    end
end)

button(settings, "ESCONDER PAINEL", function()
    main.Visible = false
end)

button(settings, "REABRIR PAINEL", function()
    main.Visible = true
end)

-- ABA SOBRE
label(about, "HARV HUB V5", 35)
label(about, "Edição MM2 | Interface mobile", 28)
label(about, "Desenvolvido para uso em ambientes permitidos.", 42)
label(about, "Recursos disponíveis nesta versão:", 28)
label(about, "• Painel com cinco abas", 25)
label(about, "• Lista pública de jogadores", 25)
label(about, "• Círculo de FOV visual", 25)
label(about, "• Configurações e notificações", 25)

-- ARRASTAR PAINEL
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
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

-- BOTÕES PRINCIPAIS
floating.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

close.MouseButton1Click:Connect(function()
    main.Visible = false
end)

-- ATUALIZAÇÃO DO CÍRCULO
RunService.RenderStepped:Connect(function()
    if FOV_ENABLED and Camera then
        local viewport = Camera.ViewportSize
        fovCircle.Position = UDim2.fromOffset(
            viewport.X / 2,
            viewport.Y / 2
        )
    end
end)

-- INICIALIZAÇÃO
showPage("Início")
notify("HARV HUB V5 carregado!")
