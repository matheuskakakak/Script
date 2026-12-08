-- 7VEN AIM | Aimbot + ESP para jogos de tiro PvP (preto e vermelho, leve, com senha)
-- Créditos: kikobots | Discord: https://discord.gg/hC9sUpvfB
-- Funciona como LocalScript ou via loadstring(game:HttpGet("LINK_RAW"))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

local meuJogador = Players.LocalPlayer
local playerGui = meuJogador:WaitForChild("PlayerGui")

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
local SENHA = "0102"
local NOME_HUB = "7VEN AIM"
local DEV = "kikobots"
local DISCORD = "https://discord.gg/hC9sUpvfB"
local LOGO_ARQUIVO = "7ven_logo.png"
local LOGO_URL = "https://raw.githubusercontent.com/matheuskakakak/Nova-script/main/7ven_logo.png"
local LARG, ALT = 480, 300

local ACENTO = Color3.fromRGB(230, 30, 40)
local ACENTO_ESC = Color3.fromRGB(105, 8, 14)
local FUNDO = Color3.fromRGB(10, 8, 10)
local LINHA_BG = Color3.fromRGB(24, 18, 21)
local BORDA = Color3.fromRGB(62, 34, 38)
local TRILHO_OFF = Color3.fromRGB(40, 32, 35)
local TEXTO = Color3.fromRGB(245, 240, 240)
local MUTE = Color3.fromRGB(165, 152, 155)
local VERDE = Color3.fromRGB(80, 225, 125)
local AMARELO = Color3.fromRGB(255, 215, 60)

-- fecha a versão anterior se rodar duas vezes
local ambiente = (getgenv and getgenv()) or _G
if ambiente.SEVEN_AIM_UNLOAD then pcall(ambiente.SEVEN_AIM_UNLOAD) end

------------------------------------------------------------
-- BASE
------------------------------------------------------------
local ativo = true
local ligacoes, aoDescarregar = {}, {}

local function conectar(sinal, fn)
	local c = sinal:Connect(fn)
	table.insert(ligacoes, c)
	return c
end

local function arredondar(obj, raio)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, raio)
	c.Parent = obj
end

local function borda(obj, cor, transp, esp)
	local s = Instance.new("UIStroke")
	s.Color = cor
	s.Thickness = esp or 1
	s.Transparency = transp or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function texto(pai, txt, tam, cor, bold, centro)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 1, 0)
	t.Text = txt
	t.TextSize = tam
	t.TextColor3 = cor
	t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	t.TextXAlignment = centro and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
	t.Parent = pai
	return t
end

local bloqueioArrasto = false
local function arrastar(alca, alvo, aoTocar)
	alca.Active = true
	local arrastando, inicio, posInicial, moveu = false, nil, nil, false
	alca.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			arrastando, moveu = true, false
			inicio = input.Position
			posInicial = alvo.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					arrastando = false
					if not moveu and aoTocar then aoTocar() end
				end
			end)
		end
	end)
	conectar(UserInputService.InputChanged, function(input)
		if arrastando and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - inicio
			if d.Magnitude > 6 then moveu = true end
			if moveu and not bloqueioArrasto then
				alvo.Position = UDim2.new(
					posInicial.X.Scale, posInicial.X.Offset + d.X,
					posInicial.Y.Scale, posInicial.Y.Offset + d.Y
				)
			end
		end
	end)
end

local function nomeAleatorio()
	return HttpService:GenerateGUID(false):gsub("-", ""):sub(1, 14)
end

local function paiGui()
	return (gethui and gethui()) or playerGui
end

local gui = Instance.new("ScreenGui")
gui.Name = nomeAleatorio()
gui.ResetOnSpawn = false
gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = paiGui()

-- camada do ESP / círculo do FOV (fica atrás do menu)
local overlay = Instance.new("ScreenGui")
overlay.Name = nomeAleatorio()
overlay.ResetOnSpawn = false
overlay.IgnoreGuiInset = true
overlay.DisplayOrder = 0
overlay.Parent = paiGui()

local function descarregar()
	ativo = false
	for _, c in ipairs(ligacoes) do pcall(function() c:Disconnect() end) end
	pcall(function() RunService:UnbindFromRenderStep("7VEN_AIM_LOOP") end)
	for _, f in ipairs(aoDescarregar) do pcall(f) end
	pcall(function() gui:Destroy() end)
	pcall(function() overlay:Destroy() end)
end
ambiente.SEVEN_AIM_UNLOAD = descarregar

-- logo: baixa do GitHub uma vez e guarda na pasta do executor
local function carregarLogo(aplicar)
	task.spawn(function()
		if not (getcustomasset and isfile and writefile) then return end
		local ok, id = pcall(function()
			if not isfile(LOGO_ARQUIVO) then
				local dados = game:HttpGet(LOGO_URL)
				if dados:sub(2, 4) ~= "PNG" then error("logo indisponível") end
				writefile(LOGO_ARQUIVO, dados)
			end
			return getcustomasset(LOGO_ARQUIVO)
		end)
		if ok and id then aplicar(id) end
	end)
end

------------------------------------------------------------
-- HUB (só é montado depois da senha)
------------------------------------------------------------
local function iniciarHub()
	local S = {
		-- aimbot
		aim = false, modo = 1, botaoTela = true, metodo = 1, parte = 1, prioridade = 1,
		fov = 140, mostrarFov = true, forca = 35, dist = math.huge, predicao = 0,
		paredes = false, travar = false, ignorarTime = false, ignorarFF = true,
		trigger = false, triggerDelay = 60, soComArma = true,
		-- esp
		espCham = false, espCaixa = false, espVida = false, espNome = false, espLinha = false, espEsq = false,
		linhaOrigem = 1, espDist = math.huge, espIgnorarTime = false, corTime = false, destacarAlvo = true,
		-- bypass (discrição)
		humanizar = false, tremor = 3, atraso = 120, erro = 8, maxGiro = 6,
	}
	local M = { fps = 60, alvo = nil, hold = false }

	local function meuRoot()
		local c = meuJogador.Character
		return c and c:FindFirstChild("HumanoidRootPart")
	end
	local function mesmoTime(plr)
		local t = meuJogador.Team
		return t ~= nil and plr.Team == t
	end
	local function copiarTexto(t)
		local c = setclipboard or toclipboard
		if c then pcall(c, t) return true end
		return false
	end

	----------------------------------------------------------
	-- JANELA
	----------------------------------------------------------
	local janela = Instance.new("Frame")
	janela.AnchorPoint = Vector2.new(0.5, 0.5)
	janela.Position = UDim2.fromScale(0.5, 0.5)
	janela.Size = UDim2.fromOffset(LARG, ALT)
	janela.BackgroundColor3 = Color3.new(1, 1, 1)
	janela.BackgroundTransparency = 0.08
	janela.BorderSizePixel = 0
	janela.Parent = gui
	arredondar(janela, 12)
	borda(janela, ACENTO, 0.3, 1.5)
	arrastar(janela, janela)

	local escalaUI = Instance.new("UIScale")
	escalaUI.Parent = janela
	local function ajustarEscala()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
		escalaUI.Scale = math.clamp(math.min((vp.X - 20) / LARG, (vp.Y - 20) / ALT), 0.45, 1)
	end
	ajustarEscala()
	if workspace.CurrentCamera then
		conectar(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), ajustarEscala)
	end

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, FUNDO),
		ColorSequenceKeypoint.new(0.45, FUNDO),
		ColorSequenceKeypoint.new(1, ACENTO_ESC),
	})
	grad.Parent = janela

	local barra = Instance.new("Frame")
	barra.Size = UDim2.new(1, 0, 0, 40)
	barra.BackgroundTransparency = 1
	barra.Parent = janela
	arrastar(barra, janela)

	local logoMini = Instance.new("ImageLabel")
	logoMini.Size = UDim2.fromOffset(26, 26)
	logoMini.Position = UDim2.fromOffset(12, 7)
	logoMini.BackgroundTransparency = 1
	logoMini.Visible = false
	logoMini.Parent = barra

	local tituloTxt = texto(barra, "<b>" .. NOME_HUB .. "</b>  <font color=\"rgb(165,152,155)\">dev : " .. DEV .. "</font>", 15, TEXTO, false)
	tituloTxt.RichText = true
	tituloTxt.Position = UDim2.fromOffset(14, 0)
	tituloTxt.Size = UDim2.new(1, -110, 1, 0)

	local function botaoBarra(simbolo, desloc)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(30, 30)
		b.Position = UDim2.new(1, desloc, 0, 5)
		b.BackgroundTransparency = 1
		b.Text = simbolo
		b.TextColor3 = TEXTO
		b.TextSize = 16
		b.Font = Enum.Font.GothamBold
		b.Parent = barra
		return b
	end
	local btnMin = botaoBarra("—", -70)
	local btnFechar = botaoBarra("✕", -38)

	local linhaTitulo = Instance.new("Frame")
	linhaTitulo.Size = UDim2.new(1, 0, 0, 1)
	linhaTitulo.Position = UDim2.fromOffset(0, 40)
	linhaTitulo.BorderSizePixel = 0
	linhaTitulo.BackgroundColor3 = ACENTO
	linhaTitulo.BackgroundTransparency = 0.45
	linhaTitulo.Parent = janela

	local corpo = Instance.new("Frame")
	corpo.Size = UDim2.new(1, 0, 1, -41)
	corpo.Position = UDim2.fromOffset(0, 41)
	corpo.BackgroundTransparency = 1
	corpo.Parent = janela

	local minimizado = false
	btnMin.MouseButton1Click:Connect(function()
		minimizado = not minimizado
		corpo.Visible = not minimizado
		linhaTitulo.Visible = not minimizado
		janela.Size = minimizado and UDim2.fromOffset(LARG, 41) or UDim2.fromOffset(LARG, ALT)
	end)
	btnFechar.MouseButton1Click:Connect(function() janela.Visible = false end)

	conectar(UserInputService.InputBegan, function(input, processado)
		if processado then return end
		if input.KeyCode == Enum.KeyCode.RightShift then
			janela.Visible = not janela.Visible
		elseif input.KeyCode == Enum.KeyCode.End then
			descarregar() -- tecla de pânico
		end
	end)

	-- barra lateral
	local lateral = Instance.new("Frame")
	lateral.Size = UDim2.new(0, 112, 1, -8)
	lateral.Position = UDim2.fromOffset(8, 4)
	lateral.BackgroundTransparency = 1
	lateral.Parent = corpo
	do
		local l = Instance.new("UIListLayout")
		l.Padding = UDim.new(0, 4)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Parent = lateral
	end

	local conteudo = Instance.new("Frame")
	conteudo.Size = UDim2.new(1, -134, 1, -8)
	conteudo.Position = UDim2.fromOffset(126, 4)
	conteudo.BackgroundTransparency = 1
	conteudo.Parent = corpo

	----------------------------------------------------------
	-- COMPONENTES
	----------------------------------------------------------
	local ordens = {}
	local function proximo(pai)
		ordens[pai] = (ordens[pai] or 0) + 1
		return ordens[pai]
	end

	local function linha(pai, alt)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, -8, 0, alt or 36)
		f.BackgroundColor3 = LINHA_BG
		f.BackgroundTransparency = 0.2
		f.BorderSizePixel = 0
		f.LayoutOrder = proximo(pai)
		f.Parent = pai
		arredondar(f, 8)
		borda(f, ACENTO, 0.65)
		return f
	end

	local function rotulo(f, txt, reservado)
		local l = texto(f, txt, 12, TEXTO, false)
		l.Position = UDim2.fromOffset(12, 0)
		l.Size = UDim2.new(1, -(reservado or 66), 1, 0)
		l.TextTruncate = Enum.TextTruncate.AtEnd
		return l
	end

	local function criarCabecalho(pai, txt)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -8, 0, 18)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBold
		l.TextSize = 10
		l.TextColor3 = ACENTO
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Text = txt
		l.LayoutOrder = proximo(pai)
		l.Parent = pai
		return l
	end

	local function criarInfo(pai, txt, alt)
		local f = linha(pai, alt or 36)
		local l = texto(f, txt, 11, MUTE, false)
		l.Position = UDim2.fromOffset(12, 0)
		l.Size = UDim2.new(1, -24, 1, 0)
		l.TextWrapped = true
		return function(t) l.Text = t end
	end

	local function criarToggle(pai, nome, aoMudar, inicial)
		local f = linha(pai, 36)
		rotulo(f, nome, 66)
		local trilho = Instance.new("Frame")
		trilho.Size = UDim2.fromOffset(38, 19)
		trilho.Position = UDim2.new(1, -48, 0.5, -9)
		trilho.BackgroundColor3 = TRILHO_OFF
		trilho.BorderSizePixel = 0
		trilho.Parent = f
		arredondar(trilho, 10)
		borda(trilho, BORDA, 0)
		local bolinha = Instance.new("Frame")
		bolinha.Size = UDim2.fromOffset(13, 13)
		bolinha.Position = UDim2.new(0, 3, 0.5, -6)
		bolinha.BackgroundColor3 = MUTE
		bolinha.BorderSizePixel = 0
		bolinha.Parent = trilho
		arredondar(bolinha, 7)
		local clique = Instance.new("TextButton")
		clique.Size = UDim2.new(1, 0, 1, 0)
		clique.BackgroundTransparency = 1
		clique.Text = ""
		clique.Parent = f

		local ligado = inicial == true
		local function pintar(animar)
			local alvoT = { BackgroundColor3 = ligado and ACENTO or TRILHO_OFF }
			local alvoB = {
				Position = ligado and UDim2.new(0, 22, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
				BackgroundColor3 = ligado and Color3.new(1, 1, 1) or MUTE,
			}
			if animar then
				local info = TweenInfo.new(0.15)
				TweenService:Create(trilho, info, alvoT):Play()
				TweenService:Create(bolinha, info, alvoB):Play()
			else
				for k, v in pairs(alvoT) do trilho[k] = v end
				for k, v in pairs(alvoB) do bolinha[k] = v end
			end
		end
		pintar(false)
		clique.MouseButton1Click:Connect(function()
			ligado = not ligado
			pintar(true)
			if aoMudar then aoMudar(ligado) end
		end)
		return f
	end

	local function criarSlider(pai, nome, minimo, maximo, inicial, sufixo, aoMudar)
		local f = linha(pai, 36)
		rotulo(f, nome, 200).Size = UDim2.fromOffset(104, 36)
		local valor = texto(f, "", 11, MUTE, false)
		valor.Position = UDim2.new(1, -52, 0, 0)
		valor.Size = UDim2.fromOffset(42, 36)
		valor.TextXAlignment = Enum.TextXAlignment.Right

		local area = Instance.new("Frame")
		area.Position = UDim2.fromOffset(114, 0)
		area.Size = UDim2.new(1, -172, 1, 0)
		area.BackgroundTransparency = 1
		area.Active = true
		area.Parent = f

		local trilho = Instance.new("Frame")
		trilho.Size = UDim2.new(1, 0, 0, 6)
		trilho.Position = UDim2.new(0, 0, 0.5, -3)
		trilho.BackgroundColor3 = TRILHO_OFF
		trilho.BorderSizePixel = 0
		trilho.Parent = area
		arredondar(trilho, 3)
		local preench = Instance.new("Frame")
		preench.BackgroundColor3 = ACENTO
		preench.BorderSizePixel = 0
		preench.Parent = trilho
		arredondar(preench, 3)
		local bola = Instance.new("Frame")
		bola.Size = UDim2.fromOffset(12, 12)
		bola.AnchorPoint = Vector2.new(0.5, 0.5)
		bola.BackgroundColor3 = Color3.new(1, 1, 1)
		bola.BorderSizePixel = 0
		bola.Parent = trilho
		arredondar(bola, 6)

		local function definir(v)
			v = math.clamp(math.floor(v + 0.5), minimo, maximo)
			local rel = (v - minimo) / (maximo - minimo)
			preench.Size = UDim2.new(rel, 0, 1, 0)
			bola.Position = UDim2.new(rel, 0, 0.5, 0)
			valor.Text = v .. sufixo
			if aoMudar then aoMudar(v) end
		end
		definir(inicial)

		local usando = false
		local function pelaPosicao(x)
			local rel = math.clamp((x - trilho.AbsolutePosition.X) / math.max(trilho.AbsoluteSize.X, 1), 0, 1)
			definir(minimo + rel * (maximo - minimo))
		end
		area.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				usando = true
				bloqueioArrasto = true
				pai.ScrollingEnabled = false
				pelaPosicao(input.Position.X)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						usando = false
						bloqueioArrasto = false
						pai.ScrollingEnabled = true
					end
				end)
			end
		end)
		conectar(UserInputService.InputChanged, function(input)
			if usando and (input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch) then
				pelaPosicao(input.Position.X)
			end
		end)
		return f, definir
	end

	local function criarSeletor(pai, nome, opcoes, idx, aoMudar)
		local f = linha(pai, 36)
		rotulo(f, nome, 150)
		local caixa = Instance.new("TextButton")
		caixa.Size = UDim2.fromOffset(128, 24)
		caixa.Position = UDim2.new(1, -140, 0.5, -12)
		caixa.BackgroundColor3 = Color3.fromRGB(14, 10, 12)
		caixa.BackgroundTransparency = 0.2
		caixa.BorderSizePixel = 0
		caixa.AutoButtonColor = false
		caixa.Font = Enum.Font.Gotham
		caixa.TextSize = 11
		caixa.TextColor3 = TEXTO
		caixa.TextXAlignment = Enum.TextXAlignment.Left
		caixa.TextTruncate = Enum.TextTruncate.AtEnd
		caixa.Parent = f
		arredondar(caixa, 6)
		borda(caixa, ACENTO, 0.5)
		do
			local p = Instance.new("UIPadding")
			p.PaddingLeft = UDim.new(0, 8)
			p.PaddingRight = UDim.new(0, 18)
			p.Parent = caixa
		end
		local seta = texto(caixa, "▾", 12, MUTE, false)
		seta.Size = UDim2.new(1, 12, 1, 0)
		seta.Position = UDim2.fromOffset(-2, 0)
		seta.TextXAlignment = Enum.TextXAlignment.Right
		caixa.Text = opcoes[idx]
		caixa.MouseButton1Click:Connect(function()
			idx = idx % #opcoes + 1
			caixa.Text = opcoes[idx]
			if aoMudar then aoMudar(idx, opcoes[idx]) end
		end)
		return f
	end

	local function criarBotao(pai, nome, dica, aoClicar)
		local f = linha(pai, 36)
		rotulo(f, nome, 150)
		local d = texto(f, dica or "", 10, MUTE, false)
		d.Position = UDim2.new(1, -146, 0, 0)
		d.Size = UDim2.fromOffset(114, 36)
		d.TextXAlignment = Enum.TextXAlignment.Right
		d.TextTruncate = Enum.TextTruncate.AtEnd
		local seta = texto(f, "›", 20, MUTE, true, true)
		seta.Position = UDim2.new(1, -28, 0, -2)
		seta.Size = UDim2.fromOffset(20, 36)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 1, 0)
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Parent = f
		b.MouseButton1Click:Connect(function()
			if aoClicar then aoClicar() end
		end)
		return f, function(t) d.Text = t end
	end

	----------------------------------------------------------
	-- ABAS
	----------------------------------------------------------
	local paginas, subs, abasInfo = {}, {}, {}
	local function status(nome, msg)
		if subs[nome] then subs[nome].Text = msg end
	end

	local function mostrarAba(nome)
		for n, info in pairs(abasInfo) do
			local on = (n == nome)
			info.frame.BackgroundTransparency = on and 0.45 or 1
			info.barra.Visible = on
			info.label.TextColor3 = on and TEXTO or MUTE
			info.icone.TextColor3 = on and ACENTO or MUTE
			paginas[n].Visible = on
		end
	end

	local contaAbas = 0
	local function novaPagina(nome, icone, subTxt)
		contaAbas = contaAbas + 1
		local f = Instance.new("TextButton")
		f.Size = UDim2.new(1, 0, 0, 34)
		f.BackgroundColor3 = ACENTO_ESC
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.AutoButtonColor = false
		f.Text = ""
		f.LayoutOrder = contaAbas
		f.Parent = lateral
		arredondar(f, 8)
		local barraSel = Instance.new("Frame")
		barraSel.Size = UDim2.new(0, 3, 1, -14)
		barraSel.Position = UDim2.fromOffset(0, 7)
		barraSel.BorderSizePixel = 0
		barraSel.BackgroundColor3 = ACENTO
		barraSel.Visible = false
		barraSel.Parent = f
		arredondar(barraSel, 2)
		local ic = texto(f, icone, 14, MUTE, true, true)
		ic.Position = UDim2.fromOffset(6, 0)
		ic.Size = UDim2.fromOffset(24, 34)
		local lb = texto(f, nome, 13, MUTE, false)
		lb.Position = UDim2.fromOffset(34, 0)
		lb.Size = UDim2.new(1, -36, 1, 0)
		abasInfo[nome] = { frame = f, barra = barraSel, label = lb, icone = ic }
		f.MouseButton1Click:Connect(function() mostrarAba(nome) end)

		local raizPag = Instance.new("Frame")
		raizPag.Size = UDim2.new(1, 0, 1, 0)
		raizPag.BackgroundTransparency = 1
		raizPag.Visible = false
		raizPag.Parent = conteudo
		paginas[nome] = raizPag

		local t = texto(raizPag, nome, 24, TEXTO, false)
		t.Size = UDim2.new(1, 0, 0, 30)
		t.Position = UDim2.fromOffset(4, 0)
		local sub = texto(raizPag, subTxt or "", 11, MUTE, false)
		sub.Position = UDim2.fromOffset(6, 30)
		sub.Size = UDim2.new(1, -8, 0, 16)
		sub.TextTruncate = Enum.TextTruncate.AtEnd
		subs[nome] = sub

		local lista = Instance.new("ScrollingFrame")
		lista.Position = UDim2.fromOffset(0, 52)
		lista.Size = UDim2.new(1, 0, 1, -52)
		lista.BackgroundTransparency = 1
		lista.BorderSizePixel = 0
		lista.ScrollBarThickness = 3
		lista.ScrollBarImageColor3 = ACENTO
		lista.CanvasSize = UDim2.new(0, 0, 0, 0)
		lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
		lista.ScrollingDirection = Enum.ScrollingDirection.Y
		lista.Parent = raizPag
		local l = Instance.new("UIListLayout")
		l.Padding = UDim.new(0, 5)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Parent = lista
		return lista
	end

	local FOV_MIN, FOV_MAX = 30, 800

	----------------------------------------------------------
	-- AIMBOT
	----------------------------------------------------------
	local circulo = Instance.new("Frame")
	circulo.AnchorPoint = Vector2.new(0.5, 0.5)
	circulo.BackgroundTransparency = 1
	circulo.BorderSizePixel = 0
	circulo.Visible = false
	circulo.Parent = overlay
	arredondar(circulo, 9999)
	local circuloBorda = borda(circulo, ACENTO, 0, 2)

	local PARTES = {
		"Head", "UpperTorso", "Torso", "HumanoidRootPart", "LeftUpperArm", "RightUpperArm",
		"LeftUpperLeg", "RightUpperLeg", "Left Arm", "Right Arm", "Left Leg", "Right Leg",
	}
	local paramsVis = RaycastParams.new()
	paramsVis.FilterType = Enum.RaycastFilterType.Exclude
	local paramsTrig = RaycastParams.new()
	paramsTrig.FilterType = Enum.RaycastFilterType.Exclude

	local function visivel(cam, parte, char)
		local meu = meuJogador.Character
		paramsVis.FilterDescendantsInstances = meu and { meu } or {}
		local origem = cam.CFrame.Position
		local r = workspace:Raycast(origem, parte.Position - origem, paramsVis)
		if not r then return true end
		local i = r.Instance
		return i:IsDescendantOf(char) or not i.CanCollide or i.Transparency > 0.8
	end

	local function parteDe(char, cam, centro)
		if S.parte == 1 then
			return char:FindFirstChild("Head")
		elseif S.parte == 2 then
			return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
		end
		local melhor, md = nil, math.huge
		for _, n in ipairs(PARTES) do
			local p = char:FindFirstChild(n)
			if p then
				local v = cam:WorldToViewportPoint(p.Position)
				if v.Z > 0 then
					local d = (Vector2.new(v.X, v.Y) - centro).Magnitude
					if d < md then melhor, md = p, d end
				end
			end
		end
		return melhor
	end

	local function vivo(plr)
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return nil end
		if S.ignorarTime and mesmoTime(plr) then return nil end
		if S.ignorarFF and char:FindFirstChildOfClass("ForceField") then return nil end
		return char, hum
	end

	local function escolherAlvo(cam, centro)
		local meuR = meuRoot()
		local melhorPlr, melhorParte, melhorNota = nil, nil, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= meuJogador then
				local char, hum = vivo(plr)
				if char then
					local parte = parteDe(char, cam, centro)
					if parte then
						local v = cam:WorldToViewportPoint(parte.Position)
						if v.Z > 0 then
							local distPx = (Vector2.new(v.X, v.Y) - centro).Magnitude
							local distStuds = meuR and (parte.Position - meuR.Position).Magnitude or 0
							if distPx <= S.fov and distStuds <= S.dist and (not S.paredes or visivel(cam, parte, char)) then
								local nota = S.prioridade == 1 and distPx or (S.prioridade == 2 and distStuds or hum.Health)
								if nota < melhorNota then
									melhorPlr, melhorParte, melhorNota = plr, parte, nota
								end
							end
						end
					end
				end
			end
		end
		return melhorPlr, melhorParte
	end

	local PAL_TIRO = { "shoot", "fire", "atirar", "tiro", "disparar" }
	local botaoTiro, ultBuscaTiro = nil, 0
	-- botão de tiro na tela (celular), se o jogo tiver um
	local function acharBotaoTiro()
		if botaoTiro and botaoTiro:IsDescendantOf(playerGui) and botaoTiro.Visible then return botaoTiro end
		botaoTiro = nil
		if tick() - ultBuscaTiro < 3 then return nil end
		ultBuscaTiro = tick()
		for _, d in ipairs(playerGui:GetDescendants()) do
			if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible
				and not d:IsDescendantOf(gui) and not d:IsDescendantOf(overlay) then
				local n = string.lower(d.Name .. " " .. (d:IsA("TextButton") and d.Text or ""))
				for _, p in ipairs(PAL_TIRO) do
					if string.find(n, p, 1, true) then
						botaoTiro = d
						return d
					end
				end
			end
		end
		return nil
	end

	local function clicar()
		local meu = meuJogador.Character
		local tool = meu and meu:FindFirstChildOfClass("Tool")
		local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

		if celular then
			-- celular: ativa a arma direto e aperta o botão de tiro da tela, se achar
			if tool then pcall(function() tool:Activate() end) end
			local b = firesignal and acharBotaoTiro()
			if b then
				pcall(function() firesignal(b.MouseButton1Down) end)
				pcall(function() firesignal(b.Activated) end)
				pcall(function() firesignal(b.MouseButton1Click) end)
			elseif not tool and VirtualInputManager then
				pcall(function()
					local vp = workspace.CurrentCamera.ViewportSize
					VirtualInputManager:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 0)
					task.wait(0.03)
					VirtualInputManager:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 0)
				end)
			end
			if b then
				task.wait(0.04)
				pcall(function() firesignal(b.MouseButton1Up) end)
			end
			if tool then
				task.wait(0.04)
				pcall(function() tool:Deactivate() end)
			end
			return
		end

		-- PC
		if mouse1click then
			pcall(mouse1click)
		elseif tool then
			pcall(function() tool:Activate() end)
			task.wait(0.04)
			pcall(function() tool:Deactivate() end)
		elseif VirtualInputManager then
			pcall(function()
				local vp = workspace.CurrentCamera.ViewportSize
				VirtualInputManager:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 0)
				task.wait(0.03)
				VirtualInputManager:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 0)
			end)
		end
	end

	local alvoPlr, adquiridoEm, erroAte, erroOff, ultTiro = nil, 0, 0, Vector3.zero, 0

	local function aimbot(cam, vp)
		local centro = Vector2.new(vp.X / 2, vp.Y / 2)
		circulo.Visible = (S.aim or S.trigger) and S.mostrarFov
		circulo.Size = UDim2.fromOffset(S.fov * 2, S.fov * 2)
		circulo.Position = UDim2.fromScale(0.5, 0.5)
		if not S.aim then
			alvoPlr = nil
			M.alvo = nil
			return
		end

		local mirando = true
		local plr, parte = nil, nil

		-- travar no alvo: continua no mesmo jogador enquanto ele valer
		if S.travar and alvoPlr and alvoPlr.Parent then
			local char = vivo(alvoPlr)
			if char then
				local p = parteDe(char, cam, centro)
				if p then
					local v = cam:WorldToViewportPoint(p.Position)
					if v.Z > 0 and (Vector2.new(v.X, v.Y) - centro).Magnitude <= S.fov * 1.4
						and (not S.paredes or visivel(cam, p, char)) then
						plr, parte = alvoPlr, p
					end
				end
			end
		end
		if not plr then plr, parte = escolherAlvo(cam, centro) end

		if plr ~= alvoPlr then
			alvoPlr = plr
			adquiridoEm = tick()
			if plr and S.humanizar and math.random() * 100 < S.erro then
				erroAte = tick() + 0.6
				erroOff = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1) * 3
			end
		end
		M.alvo = plr

		if mirando and plr and parte then
			if S.humanizar and tick() - adquiridoEm < S.atraso / 1000 then return end
			local pos = parte.Position
			if S.predicao > 0 then
				pos = pos + parte.AssemblyLinearVelocity * (S.predicao / 1000)
			end
			if S.humanizar then
				pos = pos + Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1) * (S.tremor / 10)
				if tick() < erroAte then pos = pos + erroOff end
			end
			local alpha = math.clamp(S.forca / 100, 0.02, 1)
			if S.metodo == 2 and mousemoverel then
				local v = cam:WorldToViewportPoint(pos)
				mousemoverel((v.X - centro.X) * alpha, (v.Y - centro.Y) * alpha)
			else
				local atual = cam.CFrame
				local desejo = CFrame.lookAt(atual.Position, pos)
				if S.humanizar then
					local ang = math.deg(math.acos(math.clamp(atual.LookVector:Dot(desejo.LookVector), -1, 1)))
					if ang > 0.001 then alpha = math.min(alpha, S.maxGiro / ang) end
				end
				cam.CFrame = atual:Lerp(desejo, alpha)
			end
		end
	end

	local avisouSemArma = false
	local function triggerbot(cam, vp)
		if not S.trigger then return end
		if tick() - ultTiro < S.triggerDelay / 1000 then return end
		local meu = meuJogador.Character
		-- só atira se tiver uma arma (Tool) na mão
		local temArma = meu and meu:FindFirstChildOfClass("Tool")
		if S.soComArma and not temArma then
			if not avisouSemArma then
				avisouSemArma = true
				status("Auto atirar", "Sem arma na mão: equipe uma arma")
			end
			return
		end
		avisouSemArma = false
		-- atira quando alguém visível entra dentro do círculo do FOV
		local plr, parte = escolherAlvo(cam, Vector2.new(vp.X / 2, vp.Y / 2))
		if not (plr and parte) then return end
		local char = plr.Character
		if not char or not visivel(cam, parte, char) then return end
		ultTiro = tick()
		task.spawn(clicar)
	end

	----------------------------------------------------------
	-- ESP (leve: só desenha quem está no alcance)
	----------------------------------------------------------
	local OSSOS_R15 = {
		{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
		{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
		{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
		{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
	}
	local OSSOS_R6 = {
		{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
		{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
	}
	local objetos = {}

	local function novaLinha(pai)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.BorderSizePixel = 0
		f.Visible = false
		f.Parent = pai
		return f
	end
	local function ligar(f, a, b, espessura)
		local d = b - a
		f.Size = UDim2.fromOffset(d.Magnitude, espessura)
		f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
		f.Rotation = math.deg(math.atan2(d.Y, d.X))
		f.Visible = true
	end

	local function criarObj(plr)
		if plr == meuJogador or objetos[plr] then return end
		local pasta = Instance.new("Folder")
		pasta.Name = nomeAleatorio()
		pasta.Parent = overlay
		local o = { pasta = pasta, ossos = {} }
		o.tracer = novaLinha(pasta)

		local caixa = Instance.new("Frame")
		caixa.BackgroundTransparency = 1
		caixa.BorderSizePixel = 0
		caixa.Visible = false
		caixa.Parent = pasta
		o.caixaBorda = borda(caixa, ACENTO, 0, 1.5)
		o.caixa = caixa

		o.vidaBg = novaLinha(pasta)
		o.vidaBg.BackgroundColor3 = Color3.new(0, 0, 0)
		o.vidaBg.BackgroundTransparency = 0.4
		o.vidaBg.AnchorPoint = Vector2.new(0, 0)
		o.vidaFill = novaLinha(pasta)
		o.vidaFill.AnchorPoint = Vector2.new(0, 0)

		local function rot(w, h)
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Size = UDim2.fromOffset(w, h)
			t.TextSize = 11
			t.Font = Enum.Font.GothamBold
			t.TextStrokeTransparency = 0.3
			t.Visible = false
			t.Parent = pasta
			return t
		end
		o.vidaTxt = rot(26, 12)
		o.vidaTxt.TextXAlignment = Enum.TextXAlignment.Right
		o.nomeTxt = rot(150, 12)
		objetos[plr] = o
	end
	local function removerObj(plr)
		local o = objetos[plr]
		if o then
			o.pasta:Destroy()
			if o.cham then o.cham:Destroy() end
			objetos[plr] = nil
		end
	end
	local function ocultar(o)
		for _, f in ipairs(o.ossos) do f.Visible = false end
		o.tracer.Visible = false
		o.caixa.Visible = false
		o.vidaBg.Visible = false
		o.vidaFill.Visible = false
		o.vidaTxt.Visible = false
		o.nomeTxt.Visible = false
		if o.cham then o.cham.Enabled = false end
	end
	for _, plr in ipairs(Players:GetPlayers()) do criarObj(plr) end
	conectar(Players.PlayerAdded, criarObj)
	conectar(Players.PlayerRemoving, removerObj)

	local function corDe(plr)
		if S.destacarAlvo and M.alvo == plr then return AMARELO end
		if S.corTime and mesmoTime(plr) then return VERDE end
		return ACENTO
	end

	local function desenhar(cam, vp, plr, o, meuR)
		ocultar(o)
		if S.espIgnorarTime and mesmoTime(plr) then return end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local head = char and char:FindFirstChild("Head")
		if not (hum and root and head) or hum.Health <= 0 then return end
		local dist = meuR and (root.Position - meuR.Position).Magnitude or 0
		if dist > S.espDist then return end
		local cor = corDe(plr)

		if S.espCham then
			if not o.cham then
				local h = Instance.new("Highlight")
				h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				h.FillTransparency = 0.6
				h.OutlineColor = Color3.new(1, 1, 1)
				h.Parent = overlay
				o.cham = h
			end
			o.cham.Adornee = char
			o.cham.FillColor = cor
			o.cham.Enabled = true
		elseif o.cham then
			o.cham.Enabled = false
		end

		if S.espEsq and dist <= math.min(S.espDist, 800) then
			if #o.ossos == 0 then
				for i = 1, 14 do o.ossos[i] = novaLinha(o.pasta) end
			end
			local ossos = hum.RigType == Enum.HumanoidRigType.R15 and OSSOS_R15 or OSSOS_R6
			for i, par in ipairs(ossos) do
				local pa, pb = char:FindFirstChild(par[1]), char:FindFirstChild(par[2])
				if pa and pb then
					local va = cam:WorldToViewportPoint(pa.Position)
					local vb = cam:WorldToViewportPoint(pb.Position)
					if va.Z > 0 and vb.Z > 0 then
						o.ossos[i].BackgroundColor3 = cor
						ligar(o.ossos[i], Vector2.new(va.X, va.Y), Vector2.new(vb.X, vb.Y), 1.5)
					end
				end
			end
		end

		if S.espCaixa or S.espVida or S.espNome or S.espLinha then
			local topo = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.8, 0))
			local base = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
			if topo.Z > 0 and base.Z > 0 then
				local alt = base.Y - topo.Y
				local larg = alt * 0.55
				local cx = (topo.X + base.X) / 2
				if alt > 2 then
					if S.espCaixa then
						o.caixaBorda.Color = cor
						o.caixa.Position = UDim2.fromOffset(cx - larg / 2, topo.Y)
						o.caixa.Size = UDim2.fromOffset(larg, alt)
						o.caixa.Visible = true
					end
					if S.espVida then
						local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
						local bx = cx - larg / 2 - 6
						o.vidaBg.Position = UDim2.fromOffset(bx, topo.Y)
						o.vidaBg.Size = UDim2.fromOffset(3, alt)
						o.vidaBg.Visible = true
						o.vidaFill.BackgroundColor3 = cor
						o.vidaFill.Position = UDim2.fromOffset(bx, topo.Y + alt * (1 - pct))
						o.vidaFill.Size = UDim2.fromOffset(3, alt * pct)
						o.vidaFill.Visible = true
						o.vidaTxt.TextColor3 = cor
						o.vidaTxt.Text = tostring(math.floor(hum.Health))
						o.vidaTxt.Position = UDim2.fromOffset(bx - 28, topo.Y)
						o.vidaTxt.Visible = true
					end
					if S.espNome then
						o.nomeTxt.TextColor3 = Color3.new(1, 1, 1)
						o.nomeTxt.Text = plr.DisplayName .. " [" .. math.floor(dist) .. "m]"
						o.nomeTxt.Position = UDim2.fromOffset(cx - 75, topo.Y - 15)
						o.nomeTxt.Visible = true
					end
				end
				if S.espLinha then
					local ox = vp.X / 2
					local oy = S.linhaOrigem == 1 and vp.Y or (S.linhaOrigem == 2 and vp.Y / 2 or 0)
					o.tracer.BackgroundColor3 = cor
					ligar(o.tracer, Vector2.new(ox, oy), Vector2.new(cx, base.Y), 1)
				end
			end
		end
	end

	local contador, desenhando = 0, false
	local function esp(cam, vp)
		if S.espCham or S.espCaixa or S.espVida or S.espNome or S.espLinha or S.espEsq then
			contador = contador + 1
			if M.fps < 25 and contador % 2 == 0 then return end -- poupa quando o FPS cai
			desenhando = true
			local meuR = meuRoot()
			for plr, o in pairs(objetos) do desenhar(cam, vp, plr, o, meuR) end
		elseif desenhando then
			desenhando = false
			for _, o in pairs(objetos) do ocultar(o) end
		end
	end

	RunService:BindToRenderStep("7VEN_AIM_LOOP", Enum.RenderPriority.Camera.Value + 1, function(dt)
		M.fps = M.fps * 0.9 + (1 / math.max(dt, 1 / 240)) * 0.1
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		aimbot(cam, vp)
		triggerbot(cam, vp)
		esp(cam, vp)
	end)

	----------------------------------------------------------
	-- PÁGINAS
	----------------------------------------------------------
	local pAim = novaPagina("Aimbot", "✚", "Mira assistida para jogos de tiro")
	criarToggle(pAim, "Ativar Aimbot", function(v) S.aim = v end)
	criarSeletor(pAim, "Método", { "Câmera", "Mouse" }, 1, function(i)
		S.metodo = i
		if i == 2 and not mousemoverel then status("Aimbot", "Seu executor não tem mousemoverel: usando câmera") end
	end)
	criarSeletor(pAim, "Mirar em", { "Cabeça", "Tronco", "Mais perto da mira" }, 1, function(i) S.parte = i end)
	criarSeletor(pAim, "Prioridade", { "Mais perto da mira", "Mais perto de você", "Menos vida" }, 1, function(i) S.prioridade = i end)
	criarCabecalho(pAim, "AJUSTES")
	criarSlider(pAim, "Tamanho do FOV", FOV_MIN, FOV_MAX, S.fov, "", function(v) S.fov = v end)
	criarToggle(pAim, "Mostrar círculo do FOV", function(v) S.mostrarFov = v end, true)
	criarSlider(pAim, "Suavidade (força)", 1, 100, S.forca, "%", function(v) S.forca = v end)
	criarSlider(pAim, "Previsão de movimento", 0, 300, S.predicao, "ms", function(v) S.predicao = v end)
	criarCabecalho(pAim, "FILTROS")
	criarToggle(pAim, "Checar parede (só visível)", function(v) S.paredes = v end)
	criarToggle(pAim, "Travar no alvo", function(v) S.travar = v end)
	criarToggle(pAim, "Ignorar meu time", function(v) S.ignorarTime = v end)
	criarToggle(pAim, "Ignorar quem tem escudo", function(v) S.ignorarFF = v end, true)
	criarCabecalho(pAim, "AUTO ATIRAR")
	criarToggle(pAim, "Auto atirar quando alguém entra no FOV", function(v) S.trigger = v end)
	criarToggle(pAim, "Só atirar com arma na mão", function(v) S.soComArma = v end, true)
	criarSlider(pAim, "Atraso do tiro", 0, 300, S.triggerDelay, "ms", function(v) S.triggerDelay = v end)

	local pEsp = novaPagina("ESP", "◉", "Veja os jogadores pelas paredes")
	criarToggle(pEsp, "Chams (contorno)", function(v) S.espCham = v end)
	criarToggle(pEsp, "Caixa", function(v) S.espCaixa = v end)
	criarToggle(pEsp, "Barra de vida", function(v) S.espVida = v end)
	criarToggle(pEsp, "Nome + distância", function(v) S.espNome = v end)
	criarToggle(pEsp, "Linha (tracer)", function(v) S.espLinha = v end)
	criarSeletor(pEsp, "Linha sai de", { "Baixo", "Centro", "Topo" }, 1, function(i) S.linhaOrigem = i end)
	criarToggle(pEsp, "Esqueleto (até 800m)", function(v) S.espEsq = v end)
	criarToggle(pEsp, "Esconder meu time", function(v) S.espIgnorarTime = v end)
	criarToggle(pEsp, "Cor por time", function(v) S.corTime = v end)
	criarToggle(pEsp, "Destacar o alvo do aim", function(v) S.destacarAlvo = v end, true)

	local pByp = novaPagina("Bypass", "◆", "Discrição e mira mais natural")
	criarCabecalho(pByp, "HUMANIZAÇÃO DA MIRA")
	criarToggle(pByp, "Humanizar mira", function(v)
		S.humanizar = v
		status("Bypass", v and "Mira com tremor, atraso e giro limitado" or "Mira direta")
	end)
	criarSlider(pByp, "Tremor", 0, 10, S.tremor, "", function(v) S.tremor = v end)
	criarSlider(pByp, "Atraso de reação", 0, 400, S.atraso, "ms", function(v) S.atraso = v end)
	criarSlider(pByp, "Chance de errar", 0, 30, S.erro, "%", function(v) S.erro = v end)
	criarSlider(pByp, "Giro máximo por frame", 1, 30, S.maxGiro, "°", function(v) S.maxGiro = v end)
	criarCabecalho(pByp, "DISCRIÇÃO")
	criarBotao(pByp, "Esconder painel", "toque na logo p/ voltar", function() janela.Visible = false end)
	criarBotao(pByp, "Botão de pânico", "apaga tudo", function() descarregar() end)
	criarInfo(pByp, "Toque na logo pra esconder ou mostrar o painel. No PC: End apaga tudo e RightShift esconde. Cada jogo tem seu anti-cheat e nada aqui garante que você não seja banido.", 64)

	local pCred = novaPagina("Créditos", "★", "Quem fez o " .. NOME_HUB)
	criarInfo(pCred, "Criado por " .. DEV, 34)
	criarBotao(pCred, "Discord", "copiar link", function()
		status("Créditos", copiarTexto(DISCORD) and "Link do Discord copiado!" or "discord.gg/hC9sUpvfB")
	end)
	criarInfo(pCred, "Versão 1.0 · foco em jogos de tiro PvP", 34)

	mostrarAba("Aimbot")

	----------------------------------------------------------
	-- BOTÃO FLUTUANTE COM A LOGO (abre/fecha, arrasta)
	----------------------------------------------------------
	local botao = Instance.new("Frame")
	botao.Size = UDim2.fromOffset(56, 56)
	botao.Position = UDim2.new(0, 40, 0.5, -28)
	botao.BackgroundColor3 = Color3.new(0, 0, 0)
	botao.BorderSizePixel = 0
	botao.Parent = gui
	arredondar(botao, 28)
	borda(botao, ACENTO, 0.1, 2)
	local desenho = texto(botao, "✺", 34, ACENTO, true, true)
	local imagem = Instance.new("ImageLabel")
	imagem.Size = UDim2.new(1, 0, 1, 0)
	imagem.BackgroundTransparency = 1
	imagem.ScaleType = Enum.ScaleType.Crop
	imagem.Visible = false
	imagem.Parent = botao
	arredondar(imagem, 28)
	arrastar(botao, botao, function() janela.Visible = not janela.Visible end)

	carregarLogo(function(id)
		if not botao.Parent then return end
		imagem.Image = id
		imagem.Visible = true
		desenho.Visible = false
		logoMini.Image = id
		logoMini.Visible = true
		tituloTxt.Position = UDim2.fromOffset(44, 0)
		tituloTxt.Size = UDim2.new(1, -140, 1, 0)
	end)

	table.insert(aoDescarregar, function()
		S.aim, S.trigger = false, false
	end)
end

------------------------------------------------------------
-- TELA DE SENHA
------------------------------------------------------------
local function telaSenha(aoOk)
	local fundo = Instance.new("Frame")
	fundo.Size = UDim2.fromScale(1, 1)
	fundo.BackgroundColor3 = Color3.new(0, 0, 0)
	fundo.BackgroundTransparency = 0.35
	fundo.BorderSizePixel = 0
	fundo.Active = true
	fundo.Parent = gui

	local caixa = Instance.new("Frame")
	caixa.AnchorPoint = Vector2.new(0.5, 0.5)
	caixa.Position = UDim2.fromScale(0.5, 0.5)
	caixa.Size = UDim2.fromOffset(300, 230)
	caixa.BackgroundColor3 = Color3.new(1, 1, 1)
	caixa.BackgroundTransparency = 0.05
	caixa.BorderSizePixel = 0
	caixa.Parent = fundo
	arredondar(caixa, 14)
	borda(caixa, ACENTO, 0.25, 1.5)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, FUNDO),
		ColorSequenceKeypoint.new(0.5, FUNDO),
		ColorSequenceKeypoint.new(1, ACENTO_ESC),
	})
	g.Parent = caixa
	local escala = Instance.new("UIScale")
	escala.Parent = caixa
	local function ajustar()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
		escala.Scale = math.clamp((vp.Y - 20) / 230, 0.5, 1)
	end
	ajustar()

	local logo = Instance.new("Frame")
	logo.AnchorPoint = Vector2.new(0.5, 0)
	logo.Position = UDim2.new(0.5, 0, 0, 14)
	logo.Size = UDim2.fromOffset(64, 64)
	logo.BackgroundColor3 = Color3.new(0, 0, 0)
	logo.BorderSizePixel = 0
	logo.Parent = caixa
	arredondar(logo, 32)
	borda(logo, ACENTO, 0.1, 2)
	local simbolo = texto(logo, "✺", 38, ACENTO, true, true)
	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(1, 0, 1, 0)
	img.BackgroundTransparency = 1
	img.ScaleType = Enum.ScaleType.Crop
	img.Visible = false
	img.Parent = logo
	arredondar(img, 32)
	carregarLogo(function(id)
		if img.Parent then
			img.Image = id
			img.Visible = true
			simbolo.Visible = false
		end
	end)

	local titulo = texto(caixa, NOME_HUB, 18, TEXTO, true, true)
	titulo.Position = UDim2.fromOffset(0, 84)
	titulo.Size = UDim2.new(1, 0, 0, 24)
	local sub = texto(caixa, "Digite a senha para entrar", 12, MUTE, false, true)
	sub.Position = UDim2.fromOffset(0, 108)
	sub.Size = UDim2.new(1, 0, 0, 18)

	local campo = Instance.new("Frame")
	campo.AnchorPoint = Vector2.new(0.5, 0)
	campo.Position = UDim2.new(0.5, 0, 0, 134)
	campo.Size = UDim2.fromOffset(220, 34)
	campo.BackgroundColor3 = Color3.fromRGB(14, 10, 12)
	campo.BackgroundTransparency = 0.15
	campo.BorderSizePixel = 0
	campo.Parent = caixa
	arredondar(campo, 8)
	borda(campo, ACENTO, 0.4)

	local tb = Instance.new("TextBox")
	tb.Size = UDim2.new(1, 0, 1, 0)
	tb.BackgroundTransparency = 1
	tb.Text = ""
	tb.TextTransparency = 1 -- o texto fica invisível; os pontinhos aparecem no lugar
	tb.PlaceholderText = "senha"
	tb.PlaceholderColor3 = MUTE
	tb.TextSize = 16
	tb.Font = Enum.Font.GothamBold
	tb.ClearTextOnFocus = false
	tb.Parent = campo
	local pontos = texto(campo, "", 20, TEXTO, true, true)
	pontos.Active = false
	tb:GetPropertyChangedSignal("Text"):Connect(function()
		pontos.Text = string.rep("•", #tb.Text)
	end)

	local botaoEntrar = Instance.new("TextButton")
	botaoEntrar.AnchorPoint = Vector2.new(0.5, 0)
	botaoEntrar.Position = UDim2.new(0.5, 0, 0, 178)
	botaoEntrar.Size = UDim2.fromOffset(220, 36)
	botaoEntrar.BackgroundColor3 = ACENTO
	botaoEntrar.BorderSizePixel = 0
	botaoEntrar.Text = "Entrar"
	botaoEntrar.TextColor3 = Color3.new(1, 1, 1)
	botaoEntrar.Font = Enum.Font.GothamBold
	botaoEntrar.TextSize = 15
	botaoEntrar.Parent = caixa
	arredondar(botaoEntrar, 8)

	local tentativas, bloqueadoAte = 0, 0
	local function entrar()
		if tick() < bloqueadoAte then
			sub.Text = "Aguarde " .. math.ceil(bloqueadoAte - tick()) .. "s para tentar de novo"
			return
		end
		if tb.Text == SENHA then
			fundo:Destroy()
			aoOk()
			return
		end
		tentativas = tentativas + 1
		tb.Text = ""
		sub.TextColor3 = ACENTO
		if tentativas >= 5 then
			bloqueadoAte = tick() + 30
			tentativas = 0
			sub.Text = "Muitas tentativas. Aguarde 30s"
		else
			sub.Text = "Senha incorreta"
		end
		-- tremidinha na caixa
		local pos = caixa.Position
		task.spawn(function()
			for i = 1, 6 do
				caixa.Position = pos + UDim2.fromOffset(i % 2 == 0 and 8 or -8, 0)
				task.wait(0.04)
			end
			caixa.Position = pos
		end)
	end
	botaoEntrar.MouseButton1Click:Connect(entrar)
	tb.FocusLost:Connect(function(enter)
		if enter then entrar() end
	end)
end

telaSenha(iniciarHub)
