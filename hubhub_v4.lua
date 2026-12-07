--// Hub Hub v4 | ESP + Aimbot + Mira + Anti Lag + Roblox + Skins + Hack
--// Tema preto e roxo, sem emojis, aimbot que gruda mais, anti lag para celular fraco

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local env = (getgenv and getgenv()) or _G
if env.HubHubCleanup then pcall(env.HubHubCleanup) end

local parentGui = (gethui and gethui()) or CoreGui
local connections = {}
local running = true

local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

--// ================= CONFIGURAÇÕES =================
local RED = Color3.fromRGB(255, 60, 60)
local WHITE = Color3.fromRGB(255, 255, 255)

local S = {
    -- ESP
    ESP = false, Linha = false, Esqueleto = false, Caixa = false, Vida = false,
    EspCor = WHITE, AjusteY = 0,
    -- Aimbot
    Aimbot = false, MostrarFov = true, FovTam = 150, FovCor = WHITE,
    Forca = 75, Parte = "Cabeça", Time = true, Parede = true,
    Grudar = true, Previsao = 6,
    -- Desempenho
    AntiLag = false, Liso = false,
    -- Mira
    MiraOn = false, MiraEstilo = "Cruz", MiraTam = 14, MiraEsp = 2, MiraGap = 4, MiraCor = WHITE,
    -- Hack
    Invisivel = false,
    -- Roblox UI
    JoyOn = false, JoyCor = RED,
    PuloOn = false, PuloCor = RED,
    ChatOn = false, ChatCor = RED,
    LogoOn = false, LogoCor = RED,
}

local SWATCHES = {
    Color3.fromRGB(255, 60, 60),   -- vermelho
    Color3.fromRGB(255, 150, 50),  -- laranja
    Color3.fromRGB(255, 230, 60),  -- amarelo
    Color3.fromRGB(70, 220, 100),  -- verde
    Color3.fromRGB(60, 220, 230),  -- ciano
    Color3.fromRGB(70, 130, 255),  -- azul
    Color3.fromRGB(160, 90, 255),  -- roxo
    Color3.fromRGB(255, 100, 200), -- rosa
    Color3.fromRGB(255, 255, 255), -- branco
}

local COLOR_KEYS = {"EspCor", "FovCor", "MiraCor", "JoyCor", "PuloCor", "ChatCor", "LogoCor"}

--// ================= HELPERS =================
local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r)}, o) end

local function stroke(o, color, thick, transp)
    return new("UIStroke", {Color = color, Thickness = thick or 1, Transparency = transp or 0.5}, o)
end

-- Tema roxo e preto
local ACCENT = Color3.fromRGB(150, 70, 255)
local ACCENT2 = Color3.fromRGB(95, 35, 190)
local LILAC = Color3.fromRGB(190, 145, 255)
local TAB_OFF = Color3.fromRGB(38, 28, 58)
local OFF_COLOR = Color3.fromRGB(45, 38, 62)
local MUTED = Color3.fromRGB(165, 155, 190)

local gui = new("ScreenGui", {
    Name = "HubHub", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999,
}, parentGui)

local function makeDraggable(handle, target, onTap)
    local dragging, moved, startPos, basePos = false, false, nil, nil
    connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            startPos, basePos = input.Position, target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startPos
            if d.Magnitude > 6 then moved = true end
            if moved then
                target.Position = UDim2.new(basePos.X.Scale, basePos.X.Offset + d.X,
                    basePos.Y.Scale, basePos.Y.Offset + d.Y)
            end
        end
    end)
end

--// ================= CAMADAS (ficam atrás do painel) =================
local espLayer = new("Frame", {
    Name = "ESPLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = false,
}, gui)

local fovCircle = new("Frame", {
    Name = "FOV", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    BackgroundTransparency = 1, Visible = false, Active = false,
}, gui)
corner(fovCircle, 9999)
local fovStroke = stroke(fovCircle, WHITE, 2, 0.15)

local cross = new("Frame", {
    Name = "Mira", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Visible = false, Active = false,
}, gui)

--// ================= JANELA =================
local vs = Camera.ViewportSize
local W = math.min(540, vs.X - 30)
local H = math.min(310, vs.Y - 30)

local panel = new("Frame", {
    Name = "Painel", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H),
    BackgroundColor3 = Color3.fromRGB(8, 6, 14), BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
}, gui)
corner(panel, 16)
local panelStroke = stroke(panel, WHITE, 1.5, 0.2)
new("UIGradient", {Color = ColorSequence.new(ACCENT, ACCENT2), Rotation = 45}, panelStroke)
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(26, 10, 46), Color3.fromRGB(3, 3, 7)),
    Rotation = 90,
}, panel)

local SIDE = 140
local sidebar = new("Frame", {
    Size = UDim2.new(0, SIDE, 1, 0), BackgroundColor3 = Color3.fromRGB(2, 2, 5),
    BackgroundTransparency = 0.35, BorderSizePixel = 0,
}, panel)
corner(sidebar, 16)

local logo = new("TextLabel", {
    Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(12, 12),
    BackgroundColor3 = ACCENT, Text = "H", TextColor3 = WHITE,
    Font = Enum.Font.GothamBlack, TextSize = 20,
}, sidebar)
corner(logo, 10)
new("UIGradient", {Color = ColorSequence.new(ACCENT, ACCENT2), Rotation = 45}, logo)

new("TextLabel", {
    Size = UDim2.new(1, -56, 0, 18), Position = UDim2.fromOffset(52, 12),
    BackgroundTransparency = 1, Text = "Hub Hub", TextColor3 = WHITE,
    Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)
new("TextLabel", {
    Size = UDim2.new(1, -56, 0, 14), Position = UDim2.fromOffset(52, 30),
    BackgroundTransparency = 1, Text = "v4.0 | " .. LP.DisplayName,
    TextColor3 = MUTED, Font = Enum.Font.Gotham, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, sidebar)

local tabList = new("ScrollingFrame", {
    Size = UDim2.new(1, -16, 1, -70), Position = UDim2.fromOffset(8, 62),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
    ScrollBarImageColor3 = ACCENT, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, sidebar)
new("UIListLayout", {Padding = UDim.new(0, 3)}, tabList)

local content = new("Frame", {
    Size = UDim2.new(1, -SIDE, 1, 0), Position = UDim2.fromOffset(SIDE, 0),
    BackgroundTransparency = 1,
}, panel)

local header = new("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1}, content)

local pageTitle = new("TextLabel", {
    Size = UDim2.new(1, -100, 1, 0), Position = UDim2.fromOffset(16, 0),
    BackgroundTransparency = 1, Text = "ESP", TextColor3 = WHITE,
    Font = Enum.Font.GothamBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local function headerBtn(text, xOff)
    local b = new("TextButton", {
        Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, xOff, 0.5, -14),
        BackgroundColor3 = TAB_OFF, BackgroundTransparency = 0.3,
        Text = text, TextColor3 = WHITE, Font = Enum.Font.GothamBold,
        TextSize = 15, AutoButtonColor = false,
    }, header)
    corner(b, 8)
    return b
end
local minBtn = headerBtn("-", -72)
local closeBtn = headerBtn("x", -38)

makeDraggable(header, panel)
makeDraggable(sidebar, panel)

--// Páginas e abas
local pages, tabBtns = {}, {}

local function newPage(name)
    local p = new("ScrollingFrame", {
        Size = UDim2.new(1, -20, 1, -52), Position = UDim2.fromOffset(10, 44),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = ACCENT, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
    }, content)
    new("UIListLayout", {Padding = UDim.new(0, 6)}, p)
    new("UIPadding", {PaddingBottom = UDim.new(0, 6)}, p)
    pages[name] = p
    return p
end

local function selectTab(name)
    for n, p in pairs(pages) do
        local on = (n == name)
        p.Visible = on
        TweenService:Create(tabBtns[n], TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0.1 or 0.5,
            BackgroundColor3 = on and ACCENT or TAB_OFF,
        }):Play()
    end
    pageTitle.Text = name
end

local function newTab(name)
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = TAB_OFF,
        BackgroundTransparency = 0.5, Text = "", AutoButtonColor = false,
    }, tabList)
    corner(b, 10)
    new("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1, Text = name, TextSize = 13, Font = Enum.Font.GothamMedium,
        TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left,
    }, b)
    tabBtns[name] = b
    connect(b.MouseButton1Click, function() selectTab(name) end)
end

--// ================= COMPONENTES =================
local function card(page, title, desc)
    local f = new("Frame", {
        Size = UDim2.new(1, -6, 0, 54), BackgroundColor3 = Color3.fromRGB(20, 14, 32),
        BackgroundTransparency = 0.2, BorderSizePixel = 0,
    }, page)
    corner(f, 10)
    stroke(f, ACCENT, 1, 0.75)
    new("TextLabel", {
        Size = UDim2.new(0.5, -12, 0, 18), Position = UDim2.fromOffset(12, 9),
        BackgroundTransparency = 1, Text = title, TextColor3 = WHITE,
        Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    new("TextLabel", {
        Size = UDim2.new(0.5, -12, 0, 16), Position = UDim2.fromOffset(12, 28),
        BackgroundTransparency = 1, Text = desc or "", TextColor3 = MUTED,
        Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, f)
    return f
end

local function addSection(page, text)
    return new("TextLabel", {
        Size = UDim2.new(1, -6, 0, 20), BackgroundTransparency = 1, Text = text,
        TextColor3 = LILAC, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, page)
end

local function addToggle(page, title, desc, key)
    local f = card(page, title, desc)
    local sw = new("TextButton", {
        Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -54, 0.5, -11),
        Text = "", AutoButtonColor = false, BackgroundColor3 = OFF_COLOR,
    }, f)
    corner(sw, 11)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = WHITE,
    }, sw)
    corner(knob, 9)
    local function refresh()
        local on = S[key]
        TweenService:Create(sw, TweenInfo.new(0.15), {
            BackgroundColor3 = on and ACCENT or OFF_COLOR}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)}):Play()
    end
    refresh()
    connect(sw.MouseButton1Click, function()
        S[key] = not S[key]
        refresh()
    end)
end

local function addSlider(page, title, desc, key, min, max, step)
    local f = card(page, title, desc)
    local holder = new("Frame", {
        Size = UDim2.fromOffset(190, 24), Position = UDim2.new(1, -202, 0.5, -12),
        BackgroundTransparency = 1,
    }, f)
    local val = new("TextLabel", {
        Size = UDim2.fromOffset(40, 24), BackgroundTransparency = 1,
        TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)
    local bar = new("Frame", {
        Size = UDim2.fromOffset(140, 5), Position = UDim2.fromOffset(46, 9),
        BackgroundColor3 = Color3.fromRGB(55, 45, 80), BorderSizePixel = 0,
    }, holder)
    corner(bar, 3)
    local fill = new("Frame", {BackgroundColor3 = ACCENT, BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1)}, bar)
    corner(fill, 3)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = WHITE,
    }, bar)
    corner(knob, 7)
    local hit = new("TextButton", {
        Size = UDim2.new(1, 16, 0, 24), Position = UDim2.fromOffset(-8, -9),
        BackgroundTransparency = 1, Text = "",
    }, bar)

    local function set(v)
        v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
        S[key] = v
        local a = (v - min) / (max - min)
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.fromScale(a, 0.5)
        val.Text = tostring(math.floor(v))
    end
    set(S[key])

    local sliding = false
    local function fromInput(input)
        local a = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        set(min + (max - min) * a)
    end
    connect(hit.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            page.ScrollingEnabled = false
            fromInput(input)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    sliding = false
                    page.ScrollingEnabled = true
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            fromInput(input)
        end
    end)
end

local function addAction(page, title, desc, label, fn)
    local f = card(page, title, desc)
    local b = new("TextButton", {
        Size = UDim2.fromOffset(110, 26), Position = UDim2.new(1, -122, 0.5, -13),
        BackgroundColor3 = ACCENT, BackgroundTransparency = 0.1,
        Text = label, TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false,
    }, f)
    corner(b, 8)
    connect(b.MouseButton1Click, fn)
    return b
end

local colorRefresh = {}

local function addColors(page, title, desc, key, onPick)
    local f = card(page, title, desc)
    local row = new("Frame", {
        Size = UDim2.fromOffset(9 * 20, 18), Position = UDim2.new(1, -9 * 20 - 10, 0.5, -9),
        BackgroundTransparency = 1,
    }, f)
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 2)}, row)
    local strokes = {}
    local function refresh()
        if not key then return end
        for j, s in ipairs(strokes) do
            s.Transparency = (S[key] == SWATCHES[j]) and 0 or 1
        end
    end
    for i, c in ipairs(SWATCHES) do
        local b = new("TextButton", {
            Size = UDim2.fromOffset(18, 18), BackgroundColor3 = c, Text = "",
            AutoButtonColor = false,
        }, row)
        corner(b, 9)
        strokes[i] = stroke(b, WHITE, 2, 1)
        connect(b.MouseButton1Click, function()
            if key then S[key] = c end
            if onPick then onPick(c) end
            refresh()
        end)
    end
    if key then colorRefresh[key] = refresh end
    refresh()
end

local function addCycle(page, title, desc, key, options)
    local f = card(page, title, desc)
    local function label() return "< " .. S[key] .. " >" end
    local b = new("TextButton", {
        Size = UDim2.fromOffset(110, 26), Position = UDim2.new(1, -122, 0.5, -13),
        BackgroundColor3 = TAB_OFF, BackgroundTransparency = 0.1,
        Text = label(), TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false,
    }, f)
    corner(b, 8)
    stroke(b, ACCENT, 1, 0.6)
    connect(b.MouseButton1Click, function()
        local idx = table.find(options, S[key]) or 1
        S[key] = options[idx % #options + 1]
        b.Text = label()
    end)
end

--// ================= SKINS (só no seu cliente) =================
local skinSaved = nil
local skinAtual = nil

local function skinSet(inst, prop, val)
    local t = skinSaved.props[inst]
    if not t then
        t = {}
        skinSaved.props[inst] = t
    end
    if t[prop] == nil then t[prop] = inst[prop] end
    inst[prop] = val
end

local function skinRestore()
    if not skinSaved then return end
    for inst, props in pairs(skinSaved.props) do
        for k, v in pairs(props) do pcall(function() inst[k] = v end) end
    end
    for inst, parent in pairs(skinSaved.roupas) do pcall(function() inst.Parent = parent end) end
    skinSaved = nil
end

local HEAD_ATT = {HatAttachment = true, HairAttachment = true,
    FaceFrontAttachment = true, FaceCenterAttachment = true}
local PERNA_DIR = {RightUpperLeg = true, RightLowerLeg = true, RightFoot = true, ["Right Leg"] = true}
local BODY_KEYS = {"HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3",
    "LeftLegColor3", "RightLegColor3"}

local function skinApply(cfg)
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    skinRestore()
    skinSaved = {props = {}, roupas = {}}

    local bc = char:FindFirstChildOfClass("BodyColors")
    if bc then
        for _, k in ipairs(BODY_KEYS) do pcall(skinSet, bc, k, cfg.cor) end
    end

    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then
            skinSaved.roupas[d] = d.Parent
            d.Parent = nil
        elseif d:IsA("BasePart") then
            if d.Name ~= "HumanoidRootPart" then
                pcall(skinSet, d, "Color", cfg.cor)
                if d:IsA("MeshPart") then pcall(skinSet, d, "TextureID", "") end
            end
            if cfg.korblox and d.Parent == char and PERNA_DIR[d.Name] then
                pcall(skinSet, d, "Transparency", 1)
            end
            if cfg.semCabeca then
                if d.Name == "Head" and d.Parent == char then
                    pcall(skinSet, d, "Transparency", 1)
                elseif d.Name == "Handle" and d.Parent and d.Parent:IsA("Accessory") then
                    local at = d:FindFirstChildOfClass("Attachment")
                    if at and HEAD_ATT[at.Name] then pcall(skinSet, d, "Transparency", 1) end
                end
            end
        elseif d:IsA("SpecialMesh") then
            pcall(skinSet, d, "TextureId", "")
        elseif d:IsA("Decal") and cfg.semCabeca and d.Parent and d.Parent.Name == "Head" then
            pcall(skinSet, d, "Transparency", 1)
        end
    end
    return true
end

-- Ao renascer, a skin escolhida volta sozinha
connect(LP.CharacterAdded, function(char)
    if not skinAtual then return end
    task.wait(2)
    if running and skinAtual and LP.Character == char then pcall(skinApply, skinAtual) end
end)

--// ================= INVISÍVEL (só no seu cliente) =================
local invisDecals = {}
local function aplicarInvisivel(on)
    local char = LP.Character
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
            d.LocalTransparencyModifier = on and 1 or 0
        elseif d:IsA("Decal") then
            if on then
                if invisDecals[d] == nil then invisDecals[d] = d.Transparency end
                d.Transparency = 1
            elseif invisDecals[d] ~= nil then
                d.Transparency = invisDecals[d]
                invisDecals[d] = nil
            end
        end
    end
end

local invisOn = false
task.spawn(function()
    while running do
        if S.Invisivel then
            pcall(aplicarInvisivel, true)
            invisOn = true
        elseif invisOn then
            pcall(aplicarInvisivel, false)
            invisOn = false
        end
        task.wait(0.3)
    end
end)

--// ================= MONTA AS ABAS =================
newTab("ESP")
newTab("Aimbot")
newTab("Mira")
newTab("Desempenho")
newTab("Roblox")
newTab("Skins")
newTab("Hack")

-- ESP
local espPage = newPage("ESP")
addToggle(espPage, "ESP", "Liga ou desliga todo o ESP", "ESP")
addToggle(espPage, "ESP Linha", "Linha da tela até o jogador", "Linha")
addToggle(espPage, "ESP Esqueleto", "Mostra os ossos do jogador", "Esqueleto")
addToggle(espPage, "ESP Caixa", "Caixa cravada no jogador", "Caixa")
addToggle(espPage, "ESP Vida", "Barra e número de vida", "Vida")
addColors(espPage, "Cor do ESP", "Cor das linhas e caixas", "EspCor")
addSlider(espPage, "Calibrar altura", "Se o ESP ficar fora do lugar", "AjusteY", -80, 80, 1)

-- Aimbot
local aimPage = newPage("Aimbot")
addToggle(aimPage, "Aimbot", "Puxa a mira para o alvo no FOV", "Aimbot")
addSlider(aimPage, "Força da puxada", "Quanto a mira gruda (100 = trava)", "Forca", 1, 100, 1)
addToggle(aimPage, "Grudar no alvo", "Mantém o alvo até ele sair do FOV", "Grudar")
addSlider(aimPage, "Previsão", "Acompanha quem está correndo", "Previsao", 0, 20, 1)
addToggle(aimPage, "Mostrar FOV", "Desligue para deixar invisível", "MostrarFov")
addSlider(aimPage, "Tamanho do FOV", "Raio do círculo em pixels", "FovTam", 30, 450, 1)
addColors(aimPage, "Cor do FOV", "Cor do círculo", "FovCor")
addCycle(aimPage, "Parte do alvo", "Onde a mira vai puxar", "Parte", {"Cabeça", "Corpo"})
addToggle(aimPage, "Checar time", "Ignora jogadores do seu time", "Time")
addToggle(aimPage, "Checar parede", "Só mira em quem está visível", "Parede")

-- Desempenho
local perfPage = newPage("Desempenho")
addSection(perfPage, "MAIS FPS")
addToggle(perfPage, "Anti Lag", "Tira partículas, céu, nuvens e névoa", "AntiLag")
addToggle(perfPage, "Gráficos mínimos", "Materiais lisos e sem sombras", "Liso")

-- Mira
local miraPage = newPage("Mira")
addToggle(miraPage, "Mira", "Mostra uma mira no centro", "MiraOn")
addCycle(miraPage, "Estilo da mira", "Escolha o formato", "MiraEstilo",
    {"Cruz", "X", "Ponto", "Círculo", "Quadrado", "Cruz+Ponto"})
addSlider(miraPage, "Tamanho da mira", "Tamanho em pixels", "MiraTam", 4, 60, 1)
addSlider(miraPage, "Espessura", "Grossura das linhas", "MiraEsp", 1, 6, 1)
addSlider(miraPage, "Abertura", "Espaço no meio da mira", "MiraGap", 0, 20, 1)
addColors(miraPage, "Cor da mira", "Cor da mira", "MiraCor")

-- Roblox
local robPage = newPage("Roblox")
addSection(robPage, "TUDO DE UMA VEZ")
addColors(robPage, "Tudo na mesma cor", "ESP, FOV, mira e botões", nil, function(c)
    for _, k in ipairs(COLOR_KEYS) do
        S[k] = c
        if colorRefresh[k] then colorRefresh[k]() end
    end
end)
addSection(robPage, "BOTÕES DO ROBLOX")
addToggle(robPage, "Analógico (andar)", "Muda a cor do botão de andar", "JoyOn")
addColors(robPage, "Cor do analógico", "Cor do botão de andar", "JoyCor")
addToggle(robPage, "Botão de pular", "Muda a cor do botão de pular", "PuloOn")
addColors(robPage, "Cor do pular", "Cor do botão de pular", "PuloCor")
addToggle(robPage, "Ícone do chat", "Muda a cor do ícone do chat", "ChatOn")
addColors(robPage, "Cor do chat", "Cor do ícone do chat", "ChatCor")
addToggle(robPage, "Ícone do Roblox", "Muda a cor do logo/menu", "LogoOn")
addColors(robPage, "Cor do Roblox", "Cor do logo/menu", "LogoCor")

-- Skins
local skinPage = newPage("Skins")
local skinMsg = addSection(skinPage, "SKINS (só você vê no seu celular)")
local function usarSkin(nome, cfg)
    skinAtual = cfg
    skinMsg.Text = skinApply(cfg) and ("Skin ativa: " .. nome) or "Sem personagem agora"
end
addAction(skinPage, "Todo preto", "Corpo e acessórios pretos, sem roupa", "Usar", function()
    usarSkin("Todo preto", {cor = Color3.fromRGB(14, 14, 16)})
end)
addAction(skinPage, "Azul + Korblox", "Corpo azul e perna direita sumida", "Usar", function()
    usarSkin("Azul + Korblox", {cor = Color3.fromRGB(30, 90, 255), korblox = true})
end)
addAction(skinPage, "Verde sem cabeça", "Corpo verde, sem cabeça nem chapéu", "Usar", function()
    usarSkin("Verde sem cabeça", {cor = Color3.fromRGB(40, 200, 70), semCabeca = true})
end)
addAction(skinPage, "Visual normal", "Volta ao seu visual de antes", "Voltar", function()
    skinAtual = nil
    skinRestore()
    skinMsg.Text = "Visual normal"
end)

-- Hack
local hackPage = newPage("Hack")
addSection(hackPage, "HACK")
addToggle(hackPage, "Invisível", "Some no seu celular. Os outros ainda te veem", "Invisivel")

selectTab("ESP")

--// Bolinha arrastável
local ball = new("TextButton", {
    Name = "Bolinha", Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 18, 0.5, -24),
    BackgroundColor3 = ACCENT, BackgroundTransparency = 0.1, Text = "H",
    TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 22, AutoButtonColor = false,
}, gui)
corner(ball, 24)
stroke(ball, WHITE, 2, 0.3)
new("UIGradient", {Color = ColorSequence.new(ACCENT, ACCENT2), Rotation = 45}, ball)

makeDraggable(ball, ball, function() panel.Visible = not panel.Visible end)
connect(minBtn.MouseButton1Click, function() panel.Visible = false end)

--// ================= MIRA (crosshair) =================
local lastSig = ""

local function rebuildCross()
    cross:ClearAllChildren()
    local col, t, L, gap, style = S.MiraCor, S.MiraEsp, S.MiraTam, S.MiraGap, S.MiraEstilo

    local function bar(angle)
        local r = math.rad(angle)
        local dist = gap + L / 2
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(math.cos(r) * dist, math.sin(r) * dist),
            Size = UDim2.fromOffset(L, t), Rotation = angle,
            BackgroundColor3 = col, BorderSizePixel = 0,
        }, cross)
        stroke(f, Color3.new(0, 0, 0), 1, 0.5)
    end

    local function dot()
        local d = math.max(t * 2, 4)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(d, d),
            BackgroundColor3 = col, BorderSizePixel = 0,
        }, cross)
        corner(f, 9999)
        stroke(f, Color3.new(0, 0, 0), 1, 0.5)
    end

    if style == "Cruz" or style == "Cruz+Ponto" then
        for _, a in ipairs({0, 90, 180, 270}) do bar(a) end
    end
    if style == "X" then
        for _, a in ipairs({45, 135, 225, 315}) do bar(a) end
    end
    if style == "Ponto" or style == "Cruz+Ponto" then dot() end
    if style == "Círculo" or style == "Quadrado" then
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(L * 2, L * 2),
            BackgroundTransparency = 1, BorderSizePixel = 0,
        }, cross)
        if style == "Círculo" then corner(f, 9999) end
        stroke(f, col, t, 0)
    end
end

--// ================= ESP (GUI cravado) =================
local R15 = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}
local R6 = {
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
    {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local Objects = {}

local function lineFrame()
    return new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false,
    }, espLayer)
end

local function setLine(f, a, b, thick, color)
    local d = b - a
    f.Size = UDim2.fromOffset(d.Magnitude, thick)
    f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
    f.Rotation = math.deg(math.atan2(d.Y, d.X))
    f.BackgroundColor3 = color
    f.Visible = true
end

local function createESP(plr)
    if plr == LP or Objects[plr] then return end
    local o = {}
    o.Box = new("Frame", {BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false}, espLayer)
    o.BoxStroke = stroke(o.Box, WHITE, 1.5, 0)
    o.Line = lineFrame()
    o.HBack = new("Frame", {BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4,
        BorderSizePixel = 0, Visible = false}, espLayer)
    o.HFill = new("Frame", {BorderSizePixel = 0, Visible = false}, espLayer)
    o.HText = new("TextLabel", {
        BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamBold,
        TextSize = 12, TextStrokeTransparency = 0.3, Size = UDim2.fromOffset(60, 14),
        AnchorPoint = Vector2.new(0.5, 0), Visible = false,
    }, espLayer)
    o.Bones = {}
    for i = 1, 14 do o.Bones[i] = lineFrame() end
    Objects[plr] = o
end

local function hideESP(o)
    o.Box.Visible = false
    o.Line.Visible = false
    o.HBack.Visible, o.HFill.Visible, o.HText.Visible = false, false, false
    for _, b in ipairs(o.Bones) do b.Visible = false end
end

local function removeESP(plr)
    local o = Objects[plr]
    if not o then return end
    pcall(function()
        o.Box:Destroy(); o.Line:Destroy()
        o.HBack:Destroy(); o.HFill:Destroy(); o.HText:Destroy()
        for _, b in ipairs(o.Bones) do b:Destroy() end
    end)
    Objects[plr] = nil
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
connect(Players.PlayerAdded, createESP)
connect(Players.PlayerRemoving, removeESP)

-- Limites verticais reais do personagem (cravado, independe da distância)
local function getYBounds(char)
    local minY, maxY = math.huge, -math.huge
    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") then
            local cf, sz = p.CFrame, p.Size
            local h = (math.abs(cf.UpVector.Y) * sz.Y + math.abs(cf.RightVector.Y) * sz.X
                + math.abs(cf.LookVector.Y) * sz.Z) / 2
            local y = cf.Position.Y
            if y - h < minY then minY = y - h end
            if y + h > maxY then maxY = y + h end
        end
    end
    return minY, maxY
end

local function project(pos)
    local v = Camera:WorldToViewportPoint(pos)
    return Vector2.new(v.X, v.Y + S.AjusteY), v.Z
end

local function updateESP()
    local size = Camera.ViewportSize
    for plr, o in pairs(Objects) do
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if not (S.ESP and hum and root and hum.Health > 0) then
            hideESP(o)
        else
            local rp = root.Position
            local minY, maxY = getYBounds(char)
            local topP, z1 = project(Vector3.new(rp.X, maxY + 0.2, rp.Z))
            local botP, z2 = project(Vector3.new(rp.X, minY - 0.1, rp.Z))

            if z1 <= 0 or z2 <= 0 or botP.X < -300 or botP.X > size.X + 300
                or botP.Y < -300 or topP.Y > size.Y + 300 then
                hideESP(o)
            else
                local col = S.EspCor
                local height = math.max(math.abs(botP.Y - topP.Y), 2)
                local width = height * 0.55
                local cx = (topP.X + botP.X) / 2
                local y = math.min(topP.Y, botP.Y)

                -- Caixa
                o.Box.Visible = S.Caixa
                if S.Caixa then
                    o.Box.Position = UDim2.fromOffset(cx - width / 2, y)
                    o.Box.Size = UDim2.fromOffset(width, height)
                    o.BoxStroke.Color = col
                end

                -- Linha
                if S.Linha then
                    setLine(o.Line, Vector2.new(size.X / 2, size.Y), Vector2.new(cx, y + height), 1.5, col)
                else
                    o.Line.Visible = false
                end

                -- Vida
                if S.Vida then
                    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    o.HBack.Visible, o.HFill.Visible, o.HText.Visible = true, true, true
                    o.HBack.Position = UDim2.fromOffset(cx - width / 2 - 7, y)
                    o.HBack.Size = UDim2.fromOffset(4, height)
                    o.HFill.Position = UDim2.fromOffset(cx - width / 2 - 6, y + height * (1 - pct))
                    o.HFill.Size = UDim2.fromOffset(2, math.max(height * pct, 0))
                    o.HFill.BackgroundColor3 = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), pct)
                    o.HText.Text = math.floor(hum.Health) .. " HP"
                    o.HText.Position = UDim2.fromOffset(cx, y + height + 2)
                else
                    o.HBack.Visible, o.HFill.Visible, o.HText.Visible = false, false, false
                end

                -- Esqueleto
                local map = (hum.RigType == Enum.HumanoidRigType.R15) and R15 or R6
                for i, bone in ipairs(o.Bones) do
                    local pair = map[i]
                    local shown = false
                    if S.Esqueleto and pair then
                        local a, b = char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2])
                        if a and b then
                            local pa, za = project(a.Position)
                            local pb, zb = project(b.Position)
                            if za > 0 and zb > 0 then
                                setLine(bone, pa, pb, 1.5, col)
                                shown = true
                            end
                        end
                    end
                    if not shown then bone.Visible = false end
                end
            end
        end
    end
end

--// ================= AIMBOT =================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function isVisible(part, char)
    rayParams.FilterDescendantsInstances = {LP.Character, char}
    local origin = Camera.CFrame.Position
    return workspace:Raycast(origin, part.Position - origin, rayParams) == nil
end

local lockedPlr = nil

-- Retorna a parte do jogador se ele for um alvo válido dentro de maxDist pixels do centro
local function checkTarget(plr, maxDist)
    if plr == LP then return nil end
    local char = plr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (hum and hum.Health > 0) then return nil end
    local part = (S.Parte == "Cabeça") and char:FindFirstChild("Head")
        or char:FindFirstChild("HumanoidRootPart")
    if not part then return nil end
    if S.Time and plr.Team ~= nil and plr.Team == LP.Team then return nil end
    local sp, on = Camera:WorldToViewportPoint(part.Position)
    if not on then return nil end
    local d = (Vector2.new(sp.X, sp.Y) - Camera.ViewportSize / 2).Magnitude
    if d > maxDist then return nil end
    if S.Parede and not isVisible(part, char) then return nil end
    return part, d
end

local function getTarget()
    -- Alvo grudado: continua nele até morrer, sumir ou sair do FOV (com folga)
    if S.Grudar and lockedPlr then
        local part = checkTarget(lockedPlr, S.FovTam * 1.5)
        if part then return part end
        lockedPlr = nil
    end

    local best, bestPlr, bestDist = nil, nil, S.FovTam
    for _, plr in ipairs(Players:GetPlayers()) do
        local part, d = checkTarget(plr, bestDist)
        if part and d < bestDist then
            best, bestPlr, bestDist = part, plr, d
        end
    end
    lockedPlr = bestPlr
    return best
end

local BIND_AIM, BIND_ESP = "HubHubAimbot", "HubHubESP"

RunService:BindToRenderStep(BIND_AIM, Enum.RenderPriority.Camera.Value + 1, function(dt)
    if not running then return end
    Camera = workspace.CurrentCamera

    -- FOV (invisível quando MostrarFov desligado, mas continua valendo)
    fovCircle.Visible = S.Aimbot and S.MostrarFov
    fovCircle.Size = UDim2.fromOffset(S.FovTam * 2, S.FovTam * 2)
    fovStroke.Color = S.FovCor

    -- Mira
    cross.Visible = S.MiraOn
    if S.MiraOn then
        local sig = table.concat({S.MiraEstilo, S.MiraTam, S.MiraEsp, S.MiraGap, S.MiraCor:ToHex()}, "|")
        if sig ~= lastSig then
            lastSig = sig
            rebuildCross()
        end
    end

    if not S.Aimbot then
        lockedPlr = nil
        return
    end

    local target = getTarget()
    if target then
        local cf = Camera.CFrame
        local aimPos = target.Position

        -- Previsão: acompanha o movimento do alvo
        if S.Previsao > 0 then
            local root = target.Parent and target.Parent:FindFirstChild("HumanoidRootPart")
            if root then
                aimPos = aimPos + root.AssemblyLinearVelocity * (S.Previsao / 100)
            end
        end

        local goal = CFrame.new(cf.Position, aimPos)

        -- Curva de força mais agressiva (70 já gruda forte, 100 trava total)
        -- e independente do FPS, para não ficar fraca em celular fraco
        local f = math.clamp(S.Forca / 100, 0.01, 1)
        local a = 1
        if f < 1 then
            a = 1 - (1 - f) ^ 2.5
            a = 1 - (1 - a) ^ math.clamp(dt * 60, 0.5, 3)
        end
        Camera.CFrame = cf:Lerp(goal, a)
    end
end)

-- ESP roda depois da câmera, para ficar cravado no jogador
RunService:BindToRenderStep(BIND_ESP, Enum.RenderPriority.Camera.Value + 2, function()
    if not running then return end
    Camera = workspace.CurrentCamera
    updateESP()
end)

--// ================= ANTI LAG =================
-- Tudo que é alterado é guardado e volta ao normal quando o botão é desligado
local saved = {base = {}, liso = {}}
local gen = {base = 0, liso = 0}

local function save(cat, inst, prop, val)
    local t = saved[cat][inst]
    if not t then
        t = {}
        saved[cat][inst] = t
    end
    if t[prop] == nil then t[prop] = inst[prop] end
    inst[prop] = val
end

local function restore(cat)
    gen[cat] = gen[cat] + 1
    for inst, props in pairs(saved[cat]) do
        for prop, v in pairs(props) do
            pcall(function() inst[prop] = v end)
        end
    end
    saved[cat] = {}
end

local EFFECTS = {
    ParticleEmitter = true, Trail = true, Beam = true,
    Smoke = true, Fire = true, Sparkles = true,
}

-- Anti Lag: partículas, pós-efeitos, céu, nuvens, atmosfera
local function applyBase(inst)
    if EFFECTS[inst.ClassName] or inst:IsA("PostEffect") or inst:IsA("Clouds") then
        save("base", inst, "Enabled", false)
    elseif inst:IsA("Sky") or inst:IsA("Atmosphere") then
        local t = saved.base[inst]
        if not t then
            t = {}
            saved.base[inst] = t
        end
        if t.Parent == nil then t.Parent = inst.Parent end
        inst.Parent = nil
    end
end

-- Gráficos mínimos: materiais lisos e sem sombra
local function applyLiso(inst)
    if inst:IsA("BasePart") and not inst:IsA("Terrain") then
        save("liso", inst, "Material", Enum.Material.SmoothPlastic)
        save("liso", inst, "Reflectance", 0)
        save("liso", inst, "CastShadow", false)
        if inst:IsA("MeshPart") then
            pcall(save, "liso", inst, "RenderFidelity", Enum.RenderFidelity.Performance)
        end
    end
end

-- Varre o mapa aos poucos para não travar o celular
local function scan(cat, fn)
    gen[cat] = gen[cat] + 1
    local my = gen[cat]
    task.spawn(function()
        local n = 0
        for _, root in ipairs({workspace, Lighting}) do
            for _, d in ipairs(root:GetDescendants()) do
                if not running or gen[cat] ~= my then return end
                pcall(fn, d)
                n = n + 1
                if n % 300 == 0 then task.wait() end
            end
        end
    end)
end

local function setBase(on)
    if not on then
        restore("base")
        return
    end
    -- Névoa e sombras globais
    pcall(save, "base", Lighting, "GlobalShadows", false)
    pcall(save, "base", Lighting, "FogStart", 0)
    pcall(save, "base", Lighting, "FogEnd", 9e9)
    -- Água e grama do terreno
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        pcall(save, "base", terrain, "WaterWaveSize", 0)
        pcall(save, "base", terrain, "WaterWaveSpeed", 0)
        pcall(save, "base", terrain, "WaterReflectance", 0)
        pcall(save, "base", terrain, "Decoration", false)
    end
    -- Qualidade gráfica mínima
    pcall(function()
        save("base", settings().Rendering, "QualityLevel", Enum.QualityLevel.Level01)
    end)
    scan("base", applyBase)
end

local function setLiso(on)
    if on then scan("liso", applyLiso) else restore("liso") end
end

local alOn, lisoOn = false, false

task.spawn(function()
    while running do
        if S.AntiLag ~= alOn then
            alOn = S.AntiLag
            pcall(setBase, alOn)
        end
        if S.Liso ~= lisoOn then
            lisoOn = S.Liso
            pcall(setLiso, lisoOn)
        end
        task.wait(0.3)
    end
end)

-- Coisas novas que aparecem no jogo também entram no anti lag
connect(workspace.DescendantAdded, function(d)
    if alOn then pcall(applyBase, d) end
    if lisoOn then pcall(applyLiso, d) end
end)
connect(Lighting.DescendantAdded, function(d)
    if alOn then pcall(applyBase, d) end
end)

--// ================= CORES DOS BOTÕES DO ROBLOX =================
local originals = setmetatable({}, {__mode = "k"})
local touched = {Joy = {}, Pulo = {}, Chat = {}, Logo = {}}

local function isImage(i) return i:IsA("ImageLabel") or i:IsA("ImageButton") end

local function collectImages(root, list)
    if isImage(root) then table.insert(list, root) end
    for _, d in ipairs(root:GetDescendants()) do
        if isImage(d) then table.insert(list, d) end
    end
end

local function syncGroup(name, list, on, color)
    local t = touched[name]
    if on then
        for _, inst in ipairs(list) do
            if originals[inst] == nil then originals[inst] = inst.ImageColor3 end
            inst.ImageColor3 = color
            t[inst] = true
        end
    else
        for inst in pairs(t) do
            if originals[inst] ~= nil then
                pcall(function() inst.ImageColor3 = originals[inst] end)
                originals[inst] = nil
            end
            t[inst] = nil
        end
    end
end

local function applyRoblox(forceOff)
    local joy, pulo, chat, logoList = {}, {}, {}, {}

    local pg = LP:FindFirstChildOfClass("PlayerGui")
    local touch = pg and pg:FindFirstChild("TouchGui")
    local tcf = touch and touch:FindFirstChild("TouchControlFrame")
    if tcf then
        for _, ch in ipairs(tcf:GetChildren()) do
            local n = ch.Name:lower()
            if n:find("thumbstick") then collectImages(ch, joy)
            elseif n:find("jump") then collectImages(ch, pulo) end
        end
    end

    local top = CoreGui:FindFirstChild("TopBarApp")
    if top then
        for _, d in ipairs(top:GetDescendants()) do
            if isImage(d) and d.Image ~= "" then
                local path, p = "", d
                while p and p ~= top do
                    path = path .. p.Name:lower() .. "/"
                    p = p.Parent
                end
                if not (path:find("background") or path:find("stroke") or path:find("border")) then
                    if path:find("chat") then
                        table.insert(chat, d)
                    elseif path:find("menu") or path:find("roblox") or path:find("logo") then
                        table.insert(logoList, d)
                    end
                end
            end
        end
    end

    syncGroup("Joy", joy, S.JoyOn and not forceOff, S.JoyCor)
    syncGroup("Pulo", pulo, S.PuloOn and not forceOff, S.PuloCor)
    syncGroup("Chat", chat, S.ChatOn and not forceOff, S.ChatCor)
    syncGroup("Logo", logoList, S.LogoOn and not forceOff, S.LogoCor)
end

task.spawn(function()
    while running do
        pcall(applyRoblox, false)
        task.wait(0.4)
    end
end)

--// ================= FECHAR / LIMPAR =================
local function cleanup()
    running = false
    pcall(function() RunService:UnbindFromRenderStep(BIND_AIM) end)
    pcall(function() RunService:UnbindFromRenderStep(BIND_ESP) end)
    pcall(applyRoblox, true)
    pcall(restore, "base")
    pcall(restore, "liso")
    S.Invisivel = false
    pcall(aplicarInvisivel, false)
    pcall(skinRestore)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    for plr in pairs(Objects) do removeESP(plr) end
    pcall(function() gui:Destroy() end)
end
env.HubHubCleanup = cleanup
connect(closeBtn.MouseButton1Click, cleanup)
