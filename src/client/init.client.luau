-- Configuração 2D
local VELOCIDADE_JOGADOR = 260
local VIDA_MAXIMA = 100
local VELOCIDADE_INIMIGO = 78
local INTERVALO_SPAWN_INIMIGO = 0.9
local LIMITE_INIMIGOS = 45
local RAIO_SPAWN_INIMIGO = 760
local DANO_CONTATO = 12
local COOLDOWN_DANO_CONTATO = 0.8
local RAIO_JOGADOR = 18
local RAIO_INIMIGO = 16
local VIDA_INIMIGO = 60

-- Tamanhos exibidos por tipo; não dependem do frame individual.
local TAMANHO_JOGADOR = Vector2.new(58, 105)
local TAMANHO_INIMIGO = Vector2.new(58, 92)
local TAMANHO_CHEFE = Vector2.new(120, 170)
local TAMANHO_PROJETIL = Vector2.new(70, 38)
local TAMANHO_PARTICULAS = Vector2.new(86, 54)
local ANIMACAO_RENEGADO_INTERVALO = 0.12

-- Balanceamento da arma automática
local DANO_PROJETIL = 25
local COOLDOWN_ARMA = 0.8
local ALCANCE_ARMA = 700
local VELOCIDADE_PROJETIL = 520
local TEMPO_VIDA_PROJETIL = 2.5
local LIMITE_PROJETIL = 30
local RAIO_PROJETIL = 7

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sprites = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Sprites"))
local jogadorLocal = Players.LocalPlayer

local function esconderInterfacePadrao()
	for _, tipo in {
		Enum.CoreGuiType.PlayerList,
		Enum.CoreGuiType.Backpack,
		Enum.CoreGuiType.Chat,
		Enum.CoreGuiType.Health,
		Enum.CoreGuiType.EmotesMenu,
	} do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(tipo, false)
		end)
	end
	pcall(function()
		StarterGui:SetCore("TopbarEnabled", false)
	end)
end

esconderInterfacePadrao()

local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable
camera.CFrame = CFrame.lookAt(Vector3.new(0, 100, 0), Vector3.zero)

local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate and baseplate:IsA("BasePart") then
	baseplate.Transparency = 1
	baseplate.CanCollide = false
	baseplate.CanQuery = false
	baseplate.CanTouch = false
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Jogo2D"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = jogadorLocal:WaitForChild("PlayerGui")

local fundo = Instance.new("Frame")
fundo.Name = "FundoSolido"
fundo.BackgroundColor3 = Color3.new(0, 0, 0)
fundo.BorderSizePixel = 0
fundo.Position = UDim2.fromScale(0, 0)
fundo.Size = UDim2.fromScale(1, 1)
fundo.ZIndex = 0
fundo.Parent = screenGui

local function configurarImageLabel(imagem: ImageLabel, tamanho: Vector2)
	imagem.BackgroundTransparency = 1
	imagem.AnchorPoint = Vector2.new(0.5, 1)
	imagem.ResampleMode = Enum.ResamplerMode.Pixelated
	imagem.Size = UDim2.fromOffset(tamanho.X, tamanho.Y)
end

local function criarImageLabel(pai: Instance, nome: string, sprite, tamanho: Vector2): ImageLabel
	local imagem = Instance.new("ImageLabel")
	imagem.Name = nome
	imagem.Image = sprite.id
	configurarImageLabel(imagem, tamanho)
	imagem.Parent = pai
	return imagem
end

local mapa = criarImageLabel(screenGui, "MapaArena", Sprites.cenario.mapa_arena, Vector2.zero)
mapa.AnchorPoint = Vector2.zero
mapa.ZIndex = 1

local proporcaoMapa = Instance.new("UIAspectRatioConstraint")
proporcaoMapa.AspectRatio = 1024 / 576
proporcaoMapa.Parent = mapa

local viewport = camera.ViewportSize
local posicaoJogador = Vector2.new(viewport.X / 2, viewport.Y / 2)
local mundoJogador = Vector2.zero
local vida = VIDA_MAXIMA
local teclas = {}

local jogadorSprite = criarImageLabel(screenGui, "Jogador", Sprites.jogador_mago.frente, TAMANHO_JOGADOR)
jogadorSprite.ZIndex = 5

local barraFundo = Instance.new("Frame")
barraFundo.Name = "VidaFundo"
barraFundo.AnchorPoint = Vector2.new(0.5, 0)
barraFundo.Position = UDim2.new(0.5, 0, 0, 20)
barraFundo.Size = UDim2.fromOffset(220, 18)
barraFundo.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
barraFundo.BorderSizePixel = 0
barraFundo.ZIndex = 10
barraFundo.Parent = screenGui

local barraVida = Instance.new("Frame")
barraVida.Name = "Vida"
barraVida.Position = UDim2.fromScale(0, 0)
barraVida.Size = UDim2.fromScale(1, 1)
barraVida.BackgroundColor3 = Color3.fromRGB(70, 220, 90)
barraVida.BorderSizePixel = 0
barraVida.ZIndex = 11
barraVida.Parent = barraFundo

local tamanhoMapa = Vector2.zero
local cameraLogica = Vector2.zero

local function atualizarMapa()
	local view = camera.ViewportSize
	tamanhoMapa = Vector2.new(view.X * 3, view.X * 3 * 9 / 16)
	mapa.Size = UDim2.fromOffset(tamanhoMapa.X, tamanhoMapa.Y)
	mapa.Position = UDim2.fromOffset(-cameraLogica.X, -cameraLogica.Y)
	if mundoJogador == Vector2.zero then
		mundoJogador = tamanhoMapa / 2
	end
end

atualizarMapa()

local tiposInimigo = {
	Sprites.inimigo_esqueleto,
	Sprites.inimigo_soldado,
	Sprites.inimigo_espectro,
	Sprites.inimigo_cavaleiro,
}

type Inimigo = {
	ativo: boolean,
	mundo: Vector2,
	sprite: ImageLabel,
	tipo: any,
	vida: number,
}

local inimigos: { Inimigo } = {}

local function criarInimigoPool(): Inimigo
	local tipo = tiposInimigo[1]
	local sprite = criarImageLabel(screenGui, "Inimigo", tipo.frente, TAMANHO_INIMIGO)
	sprite.ZIndex = 4
	sprite.Visible = false
	return {
		ativo = false,
		mundo = Vector2.zero,
		sprite = sprite,
		tipo = tipo,
		vida = VIDA_INIMIGO,
	}
end

for _ = 1, LIMITE_INIMIGOS do
	table.insert(inimigos, criarInimigoPool())
end

local function obterInimigoLivre(): Inimigo?
	for _, inimigo in inimigos do
		if not inimigo.ativo then
			return inimigo
		end
	end
	return nil
end

local function devolverInimigo(inimigo: Inimigo)
	inimigo.ativo = false
	inimigo.sprite.Visible = false
end

local function direcaoDaMovimentacao(vetor: Vector2): string
	if vetor.Magnitude <= 0 then
		return "frente"
	end
	if math.abs(vetor.X) > math.abs(vetor.Y) then
		return if vetor.X < 0 then "esquerda" else "direita"
	end
	return if vetor.Y < 0 then "costas" else "frente"
end

local function aplicarDirecao(sprite: ImageLabel, grupo, direcao: string)
	sprite.Image = grupo[direcao].id
end

local function spriteChefeRenegado(direcao: string)
	return Sprites.chefe_renegado[direcao]
end

local function frameRenegado(animacao, tempo: number)
	local quantidade = #animacao
	local indice = math.floor(tempo / ANIMACAO_RENEGADO_INTERVALO) % quantidade + 1
	return animacao[indice]
end

local function spriteChefeDragao(direcao: string)
	return Sprites.chefe_dragao[direcao]
end

local function spawnInimigo()
	local livre = obterInimigoLivre()
	if not livre then
		return
	end

	livre.tipo = tiposInimigo[math.random(1, #tiposInimigo)]
	local angulo = math.random() * math.pi * 2
	local distancia = RAIO_SPAWN_INIMIGO * (0.8 + math.random() * 0.2)
	local candidato = mundoJogador + Vector2.new(math.cos(angulo) * distancia, math.sin(angulo) * distancia)
	livre.mundo = Vector2.new(
		math.clamp(candidato.X, 0, tamanhoMapa.X),
		math.clamp(candidato.Y, 0, tamanhoMapa.Y)
	)
	livre.vida = VIDA_INIMIGO
	livre.ativo = true
	livre.sprite.Visible = true
	aplicarDirecao(livre.sprite, livre.tipo, "frente")
end

type Projetil = {
	ativo: boolean,
	mundo: Vector2,
	direcao: Vector2,
	tempoRestante: number,
	sprite: ImageLabel,
}

local projeteis: { Projetil } = {}
local projeteisImpacto: { Projetil } = {}

local function criarProjetilPool(pai: Instance, nome: string, sprite, tamanho: Vector2): Projetil
	local imagem = criarImageLabel(pai, nome, sprite, tamanho)
	imagem.ZIndex = 6
	imagem.Visible = false
	return {
		ativo = false,
		mundo = Vector2.zero,
		direcao = Vector2.zero,
		tempoRestante = 0,
		sprite = imagem,
	}
end

for _ = 1, LIMITE_PROJETIL do
	table.insert(projeteis, criarProjetilPool(screenGui, "Projetil", Sprites.fx_arcano.projetil, TAMANHO_PROJETIL))
	table.insert(projeteisImpacto, criarProjetilPool(screenGui, "ParticulasImpacto", Sprites.fx_arcano.particulas, TAMANHO_PARTICULAS))
end

local function obterLivre(lista: { Projetil }): Projetil?
	for _, item in lista do
		if not item.ativo then
			return item
		end
	end
	return nil
end

local function devolverProjetil(projetil: Projetil)
	projetil.ativo = false
	projetil.sprite.Visible = false
end

local ultimoDisparo = 0

local function disparar(agora: number)
	if agora - ultimoDisparo < COOLDOWN_ARMA then
		return
	end

	local alvo: Inimigo? = nil
	local distanciaMaisProxima = ALCANCE_ARMA
	for _, inimigo in inimigos do
		if inimigo.ativo then
			local distancia = (inimigo.mundo - mundoJogador).Magnitude
			if distancia <= distanciaMaisProxima then
				distanciaMaisProxima = distancia
				alvo = inimigo
			end
		end
	end

	local projetil = obterLivre(projeteis)
	if not alvo or not projetil then
		return
	end

	local direcao = alvo.mundo - mundoJogador
	if direcao.Magnitude <= 0 then
		return
	end

	ultimoDisparo = agora
	projetil.mundo = mundoJogador
	projetil.direcao = direcao.Unit
	projetil.tempoRestante = TEMPO_VIDA_PROJETIL
	projetil.ativo = true
	projetil.sprite.Visible = true
	projetil.sprite.Rotation = math.deg(math.atan2(projetil.direcao.Y, projetil.direcao.X))
end

local baseJoystick = Instance.new("Frame")
baseJoystick.Name = "Joystick"
baseJoystick.AnchorPoint = Vector2.new(0, 1)
baseJoystick.Position = UDim2.new(0, 35, 1, -35)
baseJoystick.Size = UDim2.fromOffset(130, 130)
baseJoystick.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
baseJoystick.BackgroundTransparency = 0.25
baseJoystick.Visible = UserInputService.TouchEnabled
baseJoystick.ZIndex = 20
baseJoystick.Parent = screenGui

local cantoJoystick = Instance.new("UICorner")
cantoJoystick.CornerRadius = UDim.new(1, 0)
cantoJoystick.Parent = baseJoystick

local knobJoystick = Instance.new("Frame")
knobJoystick.AnchorPoint = Vector2.new(0.5, 0.5)
knobJoystick.Position = UDim2.fromScale(0.5, 0.5)
knobJoystick.Size = UDim2.fromOffset(55, 55)
knobJoystick.BackgroundColor3 = Color3.fromRGB(180, 180, 190)
knobJoystick.ZIndex = 21
knobJoystick.Parent = baseJoystick

local cantoKnob = Instance.new("UICorner")
cantoKnob.CornerRadius = UDim.new(1, 0)
cantoKnob.Parent = knobJoystick

local joystickAtivo = false
local joystickVetorial = Vector2.zero
local toqueJoystick: InputObject? = nil

local function atualizarJoystick(posicao: Vector2)
	local centro = baseJoystick.AbsolutePosition + baseJoystick.AbsoluteSize / 2
	local vetor = posicao - centro
	local raio = baseJoystick.AbsoluteSize.X * 0.38
	if vetor.Magnitude > raio then
		vetor = vetor.Unit * raio
	end
	joystickVetorial = vetor.Magnitude > 8 and vetor / raio or Vector2.zero
	knobJoystick.Position = UDim2.fromOffset(baseJoystick.AbsoluteSize.X / 2 + vetor.X, baseJoystick.AbsoluteSize.Y / 2 + vetor.Y)
end

UserInputService.TouchStarted:Connect(function(toque)
	local posicao = toque.Position
	local cantoSuperior = baseJoystick.AbsolutePosition
	local cantoInferior = cantoSuperior + baseJoystick.AbsoluteSize
	if posicao.X >= cantoSuperior.X and posicao.X <= cantoInferior.X
		and posicao.Y >= cantoSuperior.Y and posicao.Y <= cantoInferior.Y then
		joystickAtivo = true
		toqueJoystick = toque
		atualizarJoystick(Vector2.new(posicao.X, posicao.Y))
	end
end)

UserInputService.TouchMoved:Connect(function(toque)
	if joystickAtivo and toque == toqueJoystick then
		atualizarJoystick(Vector2.new(toque.Position.X, toque.Position.Y))
	end
end)

UserInputService.TouchEnded:Connect(function(toque)
	if toque == toqueJoystick then
		joystickAtivo = false
		toqueJoystick = nil
		joystickVetorial = Vector2.zero
		knobJoystick.Position = UDim2.fromScale(0.5, 0.5)
	end
end)

UserInputService.InputBegan:Connect(function(entrada, processado)
	if processado then
		return
	end
	if entrada.KeyCode == Enum.KeyCode.W or entrada.KeyCode == Enum.KeyCode.Up then
		teclas["W"] = true
	elseif entrada.KeyCode == Enum.KeyCode.S or entrada.KeyCode == Enum.KeyCode.Down then
		teclas["S"] = true
	elseif entrada.KeyCode == Enum.KeyCode.A or entrada.KeyCode == Enum.KeyCode.Left then
		teclas["A"] = true
	elseif entrada.KeyCode == Enum.KeyCode.D or entrada.KeyCode == Enum.KeyCode.Right then
		teclas["D"] = true
	end
end)

UserInputService.InputEnded:Connect(function(entrada)
	if entrada.KeyCode == Enum.KeyCode.W or entrada.KeyCode == Enum.KeyCode.Up then
		teclas["W"] = nil
	elseif entrada.KeyCode == Enum.KeyCode.S or entrada.KeyCode == Enum.KeyCode.Down then
		teclas["S"] = nil
	elseif entrada.KeyCode == Enum.KeyCode.A or entrada.KeyCode == Enum.KeyCode.Left then
		teclas["A"] = nil
	elseif entrada.KeyCode == Enum.KeyCode.D or entrada.KeyCode == Enum.KeyCode.Right then
		teclas["D"] = nil
	end
end)

camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	atualizarMapa()
end)

local ultimoSpawn = 0
local ultimoDanoContato = 0

RunService.RenderStepped:Connect(function(deltaTime)
	viewport = camera.ViewportSize

	local direcao = Vector2.zero
	if teclas["W"] then
		direcao -= Vector2.yAxis
	end
	if teclas["S"] then
		direcao += Vector2.yAxis
	end
	if teclas["A"] then
		direcao -= Vector2.xAxis
	end
	if teclas["D"] then
		direcao += Vector2.xAxis
	end
	if joystickVetorial.Magnitude > 0 then
		direcao = joystickVetorial
	elseif direcao.Magnitude > 0 then
		direcao = direcao.Unit
	end

	mundoJogador += direcao * VELOCIDADE_JOGADOR * deltaTime
	mundoJogador = Vector2.new(
		math.clamp(mundoJogador.X, 0, tamanhoMapa.X),
		math.clamp(mundoJogador.Y, 0, tamanhoMapa.Y)
	)

	local cameraMaximaX = math.max(0, tamanhoMapa.X - viewport.X)
	local cameraMaximaY = math.max(0, tamanhoMapa.Y - viewport.Y)
	cameraLogica = Vector2.new(
		math.clamp(mundoJogador.X - viewport.X / 2, 0, cameraMaximaX),
		math.clamp(mundoJogador.Y - viewport.Y / 2, 0, cameraMaximaY)
	)
	mapa.Position = UDim2.fromOffset(-cameraLogica.X, -cameraLogica.Y)
	posicaoJogador = mundoJogador - cameraLogica
	jogadorSprite.Position = UDim2.fromOffset(posicaoJogador.X, posicaoJogador.Y)
	aplicarDirecao(jogadorSprite, Sprites.jogador_mago, direcaoDaMovimentacao(direcao))

	local agora = os.clock()
	if agora - ultimoSpawn >= INTERVALO_SPAWN_INIMIGO then
		ultimoSpawn = agora
		spawnInimigo()
	end
	disparar(agora)

	for _, inimigo in inimigos do
		if inimigo.ativo then
			local paraJogador = mundoJogador - inimigo.mundo
			if paraJogador.Magnitude > 0 then
				local movimento = paraJogador.Unit * VELOCIDADE_INIMIGO * deltaTime
				inimigo.mundo += movimento
				aplicarDirecao(inimigo.sprite, inimigo.tipo, direcaoDaMovimentacao(movimento))
			end

			local tela = inimigo.mundo - cameraLogica
			inimigo.sprite.Position = UDim2.fromOffset(tela.X, tela.Y)

			if paraJogador.Magnitude <= RAIO_JOGADOR + RAIO_INIMIGO and agora - ultimoDanoContato >= COOLDOWN_DANO_CONTATO then
				ultimoDanoContato = agora
				vida = math.max(0, vida - DANO_CONTATO)
				barraVida.Size = UDim2.fromScale(vida / VIDA_MAXIMA, 1)
			end
			if tela.Magnitude > 2200 then
				devolverInimigo(inimigo)
			end
		end
	end

	for _, projetil in projeteis do
		if projetil.ativo then
			projetil.tempoRestante -= deltaTime
			projetil.mundo += projetil.direcao * VELOCIDADE_PROJETIL * deltaTime

			local acertou = false
			for _, inimigo in inimigos do
				if inimigo.ativo and (projetil.mundo - inimigo.mundo).Magnitude <= RAIO_PROJETIL + RAIO_INIMIGO then
					inimigo.vida -= DANO_PROJETIL
					acertou = true
					if inimigo.vida <= 0 then
						devolverInimigo(inimigo)
					end

					local particulas = obterLivre(projeteisImpacto)
					if particulas then
						particulas.mundo = inimigo.mundo
						particulas.tempoRestante = 0.3
						particulas.ativo = true
						particulas.sprite.Visible = true
					end
					break
				end
			end

			if acertou or projetil.tempoRestante <= 0 then
				devolverProjetil(projetil)
			else
				local telaProjetil = projetil.mundo - cameraLogica
				projetil.sprite.Position = UDim2.fromOffset(telaProjetil.X, telaProjetil.Y)
			end
		end
	end

	for _, item in projeteisImpacto do
		if item.ativo then
			item.tempoRestante -= deltaTime
			local progresso = 1 - math.clamp(item.tempoRestante / 0.3, 0, 1)
			local escala = 1 + progresso * 0.35
			item.sprite.Size = UDim2.fromOffset(TAMANHO_PARTICULAS.X * escala, TAMANHO_PARTICULAS.Y * escala)
			local telaEfeito = item.mundo - cameraLogica
			item.sprite.Position = UDim2.fromOffset(telaEfeito.X, telaEfeito.Y)
			if item.tempoRestante <= 0 then
				item.sprite.Size = UDim2.fromOffset(TAMANHO_PARTICULAS.X, TAMANHO_PARTICULAS.Y)
				devolverProjetil(item)
			end
		end
	end
end)
