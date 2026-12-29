--[[
    SOUSA MODS — CHRISTMAS LOADER
    Loader visual para executor Roblox com suporte a telas touch.
    O código principal é buscado no GitHub somente ao tocar em INICIAR.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local URL = "https://raw.githubusercontent.com/souzavz460-cmyk/sousa/refs/heads/main/sousa.lua"
local GUI_NAME = "SousaChristmasLoader"

-- Evita duplicar a interface ao executar o loader novamente.
pcall(function()
    local parent = (gethui and gethui()) or CoreGui
    local old = parent:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end
end)

local function make(className, props, parent)
    local object = Instance.new(className)
    for property, value in pairs(props or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function tween(object, duration, properties, style, direction)
    local info = TweenInfo.new(duration, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out)
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local COLORS = {
    red = Color3.fromRGB(112, 8, 25),
    redLight = Color3.fromRGB(181, 19, 43),
    redBright = Color3.fromRGB(235, 48, 65),
    wine = Color3.fromRGB(48, 5, 17),
    gold = Color3.fromRGB(255, 205, 112),
    cream = Color3.fromRGB(255, 244, 225),
    muted = Color3.fromRGB(218, 174, 166),
    green = Color3.fromRGB(49, 126, 77),
}

local parent
local parentOk = pcall(function()
    parent = (gethui and gethui()) or CoreGui
end)
if not parentOk or not parent then
    parent = player:WaitForChild("PlayerGui")
end

local screen = make("ScreenGui", {
    Name = GUI_NAME,
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent)

local scale = make("UIScale", {Scale = 1}, screen)
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    scale.Scale = math.clamp(math.min(viewport.X / 440, viewport.Y / 560), 0.72, 1)
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Fundo escurecido
local backdrop = make("Frame", {
    Name = "Backdrop",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(12, 2, 7),
    BackgroundTransparency = 0.28,
    BorderSizePixel = 0,
}, screen)

-- Painel principal
local panel = make("Frame", {
    Name = "MainPanel",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(380, 492),
    BackgroundColor3 = COLORS.wine,
    BorderSizePixel = 0,
}, backdrop)
make("UICorner", {CornerRadius = UDim.new(0, 22)}, panel)
make("UIStroke", {Color = COLORS.gold, Thickness = 1.35, Transparency = 0.22}, panel)
make("UIGradient", {
    Rotation = 135,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(91, 7, 24)),
        ColorSequenceKeypoint.new(0.52, Color3.fromRGB(49, 4, 18)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 3, 12)),
    }),
}, panel)

-- Luz suave no topo
local topGlow = make("Frame", {
    Name = "TopGlow",
    Size = UDim2.new(1, -4, 0, 145),
    Position = UDim2.fromOffset(2, 2),
    BackgroundColor3 = COLORS.redBright,
    BackgroundTransparency = 0.82,
    BorderSizePixel = 0,
    ZIndex = 1,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 20)}, topGlow)
make("UIGradient", {
    Rotation = 90,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.12),
        NumberSequenceKeypoint.new(1, 1),
    }),
}, topGlow)

-- Flocos de neve em movimento
math.randomseed(os.clock() * 100000)
for index = 1, 24 do
    local diameter = math.random(3, 7)
    local flake = make("Frame", {
        Name = "Snowflake" .. index,
        Size = UDim2.fromOffset(diameter, diameter),
        Position = UDim2.new(math.random(), 0, math.random(), 0),
        BackgroundColor3 = COLORS.cream,
        BackgroundTransparency = math.random(25, 60) / 100,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, flake)

    task.spawn(function()
        while flake.Parent do
            local duration = math.random(45, 85) / 10
            local destination = UDim2.new(math.random(), 0, 1.12, 0)
            local fall = tween(flake, duration, {
                Position = destination,
                BackgroundTransparency = math.random(25, 65) / 100,
            }, Enum.EasingStyle.Linear)
            fall.Completed:Wait()
            if not flake.Parent then break end
            flake.Position = UDim2.new(math.random(), 0, -0.08, 0)
        end
    end)
end

-- Cabeçalho
local header = make("Frame", {
    Name = "Header",
    Position = UDim2.fromOffset(22, 18),
    Size = UDim2.new(1, -44, 0, 38),
    BackgroundTransparency = 1,
    ZIndex = 5,
}, panel)

local brand = make("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -76, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = "SOUSA  /  SEASON EDITION",
    TextColor3 = COLORS.cream,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 6,
}, header)

local close = make("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = Color3.fromRGB(91, 13, 29),
    Text = "×",
    TextColor3 = COLORS.cream,
    TextSize = 24,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = true,
    ZIndex = 8,
}, header)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, close)
make("UIStroke", {Color = COLORS.gold, Transparency = 0.55, Thickness = 1}, close)

-- Emblema S
local emblem = make("Frame", {
    Name = "Emblem",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 66),
    Size = UDim2.fromOffset(116, 116),
    BackgroundColor3 = COLORS.red,
    BorderSizePixel = 0,
    ZIndex = 5,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 30)}, emblem)
make("UIStroke", {Color = COLORS.gold, Thickness = 2, Transparency = 0.08}, emblem)
make("UIGradient", {
    Rotation = 45,
    Color = ColorSequence.new(Color3.fromRGB(221, 42, 57), Color3.fromRGB(91, 5, 24)),
}, emblem)

local letter = make("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromOffset(0, 5),
    Font = Enum.Font.GothamBlack,
    Text = "S",
    TextColor3 = COLORS.cream,
    TextSize = 88,
    TextStrokeColor3 = Color3.fromRGB(91, 5, 20),
    TextStrokeTransparency = 0.12,
    ZIndex = 7,
}, emblem)

local santaHat = make("TextLabel", {
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.73, 0, 0.06, 0),
    Size = UDim2.fromOffset(54, 35),
    Font = Enum.Font.GothamBlack,
    Text = "🎅",
    TextSize = 29,
    Rotation = 24,
    ZIndex = 9,
}, emblem)

-- Título e subtítulo
local title = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(20, 193),
    Size = UDim2.new(1, -40, 0, 37),
    Font = Enum.Font.GothamBlack,
    Text = "SOUSA MODS",
    TextColor3 = COLORS.cream,
    TextSize = 25,
    ZIndex = 5,
}, panel)

local subtitle = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(20, 230),
    Size = UDim2.new(1, -40, 0, 23),
    Font = Enum.Font.Gotham,
    Text = "EDIÇÃO DE NATAL  •  LOADER OFICIAL",
    TextColor3 = COLORS.muted,
    TextSize = 10,
    ZIndex = 5,
}, panel)

local divider = make("Frame", {
    Position = UDim2.fromOffset(36, 266),
    Size = UDim2.new(1, -72, 0, 1),
    BackgroundColor3 = COLORS.gold,
    BackgroundTransparency = 0.62,
    BorderSizePixel = 0,
    ZIndex = 5,
}, panel)

-- Cartão de status
local statusCard = make("Frame", {
    Position = UDim2.fromOffset(28, 284),
    Size = UDim2.new(1, -56, 0, 66),
    BackgroundColor3 = Color3.fromRGB(69, 8, 24),
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    ZIndex = 5,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 13)}, statusCard)
make("UIStroke", {Color = COLORS.redLight, Thickness = 1, Transparency = 0.62}, statusCard)

local statusDot = make("Frame", {
    Position = UDim2.fromOffset(15, 25),
    Size = UDim2.fromOffset(9, 9),
    BackgroundColor3 = COLORS.gold,
    BorderSizePixel = 0,
    ZIndex = 7,
}, statusCard)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, statusDot)

local statusTitle = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(34, 11),
    Size = UDim2.new(1, -48, 0, 20),
    Font = Enum.Font.GothamBold,
    Text = "PRONTO PARA INICIAR",
    TextColor3 = COLORS.cream,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 7,
}, statusCard)

local statusDetail = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(34, 32),
    Size = UDim2.new(1, -48, 0, 18),
    Font = Enum.Font.Gotham,
    Text = "Conexão com o repositório sob demanda",
    TextColor3 = COLORS.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 7,
}, statusCard)

-- Barra de progresso
local progressBack = make("Frame", {
    Position = UDim2.fromOffset(29, 365),
    Size = UDim2.new(1, -58, 0, 5),
    BackgroundColor3 = Color3.fromRGB(77, 17, 31),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 5,
}, panel)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, progressBack)
local progress = make("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = COLORS.gold,
    BorderSizePixel = 0,
    ZIndex = 6,
}, progressBack)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, progress)
make("UIGradient", {
    Color = ColorSequence.new(COLORS.gold, Color3.fromRGB(255, 239, 190)),
}, progress)

-- Botão iniciar
local startButton = make("TextButton", {
    Name = "StartButton",
    Position = UDim2.fromOffset(28, 389),
    Size = UDim2.new(1, -56, 0, 52),
    BackgroundColor3 = COLORS.redBright,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBlack,
    Text = "✦   INICIAR SOUSA MODS   ✦",
    TextColor3 = Color3.fromRGB(255, 250, 238),
    TextSize = 13,
    ZIndex = 6,
}, panel)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, startButton)
make("UIStroke", {Color = COLORS.gold, Thickness = 1.25, Transparency = 0.26}, startButton)
make("UIGradient", {
    Rotation = 0,
    Color = ColorSequence.new(Color3.fromRGB(221, 39, 57), Color3.fromRGB(139, 11, 34)),
}, startButton)

local footer = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(20, 451),
    Size = UDim2.new(1, -40, 0, 22),
    Font = Enum.Font.Gotham,
    Text = "FEITO COM ❄  •  SOUSA MODS",
    TextColor3 = Color3.fromRGB(190, 137, 133),
    TextSize = 9,
    ZIndex = 5,
}, panel)

local busy = false
local function setStatus(mainText, detailText, color, percent)
    statusTitle.Text = mainText
    statusDetail.Text = detailText
    statusDot.BackgroundColor3 = color or COLORS.gold
    if percent ~= nil then
        tween(progress, 0.35, {Size = UDim2.new(math.clamp(percent, 0, 100) / 100, 0, 1, 0)})
    end
end

local function setBusy(value)
    busy = value
    startButton.Active = not value
    startButton.Text = value and "CARREGANDO..." or "✦   INICIAR SOUSA MODS   ✦"
    startButton.TextTransparency = value and 0.12 or 0
end

local function startLoader()
    if busy then return end
    setBusy(true)
    setStatus("CONECTANDO AO GITHUB", "Solicitando a versão mais recente...", COLORS.gold, 18)

    task.spawn(function()
        local requestUrl = URL .. "?t=" .. tostring(os.time())
        local requestOk, source = pcall(function()
            return game:HttpGet(requestUrl)
        end)

        if not requestOk then
            setStatus("FALHA NA CONEXÃO", "Não foi possível baixar o script. Tente novamente.", COLORS.redBright, 0)
            setBusy(false)
            warn("[Sousa Mods Loader] Erro ao baixar: " .. tostring(source))
            return
        end

        if type(source) ~= "string" or source:gsub("%s", "") == "" then
            setStatus("ARQUIVO VAZIO", "O GitHub não retornou um código válido.", COLORS.redBright, 0)
            setBusy(false)
            return
        end

        setStatus("PREPARANDO O SCRIPT", "Código recebido. Verificando compilação...", COLORS.gold, 68)
        task.wait(0.25)

        if type(loadstring) ~= "function" then
            setStatus("EXECUTOR INCOMPATÍVEL", "Este ambiente não disponibiliza loadstring.", COLORS.redBright, 0)
            setBusy(false)
            return
        end

        local compileOk, compiled, compileError = pcall(function()
            local fn, err = loadstring(source)
            return fn, err
        end)

        if not compileOk or type(compiled) ~= "function" then
            local reason = compileOk and compileError or compiled
            setStatus("ERRO AO COMPILAR", "O código recebido apresentou um erro.", COLORS.redBright, 0)
            setBusy(false)
            warn("[Sousa Mods Loader] Erro de compilação: " .. tostring(reason))
            return
        end

        setStatus("INICIANDO SOUSA MODS", "Executando o script principal...", COLORS.gold, 88)
        task.wait(0.2)

        local runOk, runError = pcall(compiled)
        if not runOk then
            setStatus("ERRO NA EXECUÇÃO", "O script iniciou, mas encontrou um erro.", COLORS.redBright, 0)
            setBusy(false)
            warn("[Sousa Mods Loader] Erro na execução: " .. tostring(runError))
            return
        end

        setStatus("SOUSA MODS CARREGADO!", "Tudo certo. Boas festas!", COLORS.green, 100)
        startButton.Text = "CARREGADO COM SUCESSO"
        startButton.Active = false
        startButton.BackgroundColor3 = COLORS.green
    end)
end

startButton.Activated:Connect(startLoader)
close.Activated:Connect(function()
    tween(panel, 0.22, {Size = UDim2.fromOffset(340, 0), BackgroundTransparency = 1})
    tween(backdrop, 0.22, {BackgroundTransparency = 1})
    task.wait(0.24)
    if screen then screen:Destroy() end
end)

-- Pequena animação de entrada
panel.Size = UDim2.fromOffset(340, 0)
backdrop.BackgroundTransparency = 1
tween(backdrop, 0.3, {BackgroundTransparency = 0.28})
tween(panel, 0.42, {Size = UDim2.fromOffset(380, 492)}, Enum.EasingStyle.Back)

print("[Sousa Mods Loader] Interface natalina carregada.")
