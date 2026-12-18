--!strict
-- Gerado automaticamente. Depois de subir as imagens no Roblox, troque cada "rbxassetid://0"
-- pelo ID real (veja LEIA-ME.md). O comentario ao lado de cada linha e o nome do arquivo.
-- size = tamanho original do PNG em pixels (use para calcular o tamanho na tela).

export type Sprite = { id: string, size: Vector2 }

local function S(id: string, w: number, h: number): Sprite
	if string.match(id, "^%d+$") then
		id = "rbxassetid://" .. id
	end
	return { id = id, size = Vector2.new(w, h) }
end

local Sprites = {
	jogador_mago = {
		frente = S("rbxassetid://81313811329397", 146, 264), -- jogador_mago_frente.png
		esquerda = S("rbxassetid://87858071779281", 146, 264), -- jogador_mago_esquerda.png
		costas = S("rbxassetid://90084494115050", 146, 264), -- jogador_mago_costas.png
		direita = S("rbxassetid://79133763846548", 146, 264), -- jogador_mago_direita.png
	},
	chefe_dragao = {
		frente = S("rbxassetid://121435141055016", 323, 520), -- chefe_dragao_frente.png
		esquerda = S("rbxassetid://120907608362646", 323, 520), -- chefe_dragao_esquerda.png
		costas = S("rbxassetid://106066917829155", 323, 520), -- chefe_dragao_costas.png
		direita = S("rbxassetid://76632702109761", 323, 520), -- chefe_dragao_direita.png
	},
	chefe_renegado = {
		frente = S("rbxassetid://119878039609219", 335, 392), -- chefe_renegado_frente.png
		esquerda = S("rbxassetid://108755502812524", 335, 392), -- chefe_renegado_esquerda.png
		costas = S("rbxassetid://96701378509740", 335, 392), -- chefe_renegado_costas.png
		direita = S("rbxassetid://98571323386074", 335, 392), -- chefe_renegado_direita.png
	},
	inimigo_esqueleto = {
		frente = S("rbxassetid://106823893739083", 125, 205), -- inimigo_esqueleto_frente.png
		esquerda = S("rbxassetid://106928001448183", 125, 205), -- inimigo_esqueleto_esquerda.png
		costas = S("rbxassetid://107693721168926", 125, 205), -- inimigo_esqueleto_costas.png
		direita = S("rbxassetid://120245476710009", 125, 205), -- inimigo_esqueleto_direita.png
	},
	inimigo_soldado = {
		frente = S("rbxassetid://131183798684383", 125, 232), -- inimigo_soldado_frente.png
		esquerda = S("rbxassetid://83271785700907", 125, 232), -- inimigo_soldado_esquerda.png
		costas = S("rbxassetid://138589789908591", 125, 232), -- inimigo_soldado_costas.png
		direita = S("rbxassetid://80682554930452", 125, 232), -- inimigo_soldado_direita.png
	},
	inimigo_espectro = {
		frente = S("rbxassetid://90779585806411", 134, 136), -- inimigo_espectro_frente.png
		esquerda = S("rbxassetid://104034093708950", 134, 136), -- inimigo_espectro_esquerda.png
		costas = S("rbxassetid://100029817882259", 134, 136), -- inimigo_espectro_costas.png
		direita = S("rbxassetid://134907361635851", 134, 136), -- inimigo_espectro_direita.png
	},
	inimigo_cavaleiro = {
		frente = S("rbxassetid://99906457326801", 157, 221), -- inimigo_cavaleiro_frente.png
		esquerda = S("rbxassetid://88864858581275", 157, 221), -- inimigo_cavaleiro_esquerda.png
		costas = S("rbxassetid://86303122470198", 157, 221), -- inimigo_cavaleiro_costas.png
		direita = S("rbxassetid://132432380433903", 157, 221), -- inimigo_cavaleiro_direita.png
	},
	inimigo_cavaleiro_ataque = {
		preparacao = S("rbxassetid://133266984314058", 234, 215), -- inimigo_cavaleiro_ataque_preparacao.png
		carregando = S("rbxassetid://89989437929932", 234, 215), -- inimigo_cavaleiro_ataque_carregando.png
		disparo = S("rbxassetid://133784411720884", 234, 215), -- inimigo_cavaleiro_ataque_disparo.png
		impacto = S("rbxassetid://86208647429318", 234, 215), -- inimigo_cavaleiro_ataque_impacto.png
	},
	jogador_mago_ataque = {
		preparacao = S("rbxassetid://137570109511295", 218, 233), -- jogador_mago_ataque_preparacao.png
		carregando = S("rbxassetid://111606151841079", 218, 233), -- jogador_mago_ataque_carregando.png
	},
	fx_arcano = {
		grafismo = S("rbxassetid://125346485720611", 158, 135), -- fx_arcano_grafismo.png
		raio_curto = S("rbxassetid://120125879458991", 224, 92), -- fx_arcano_raio_curto.png
		raio_longo = S("rbxassetid://102886966344723", 363, 115), -- fx_arcano_raio_longo.png
		projetil = S("rbxassetid://122605206572091", 220, 119), -- fx_arcano_projetil.png
		particulas = S("rbxassetid://118276616013341", 215, 135), -- fx_arcano_particulas.png
	},
	anim_renegado_idle = {
		[1] = S("rbxassetid://77562237626692", 121, 189), -- anim_renegado_idle_1.png
		[2] = S("rbxassetid://88161297543850", 121, 189), -- anim_renegado_idle_2.png
		[3] = S("rbxassetid://80812301785600", 121, 189), -- anim_renegado_idle_3.png
	},
	anim_renegado_andar = {
		[1] = S("rbxassetid://87505753584567", 110, 185), -- anim_renegado_andar_1.png
		[2] = S("rbxassetid://124679172419782", 110, 185), -- anim_renegado_andar_2.png
		[3] = S("rbxassetid://81811259830814", 110, 185), -- anim_renegado_andar_3.png
		[4] = S("rbxassetid://73664197627353", 110, 185), -- anim_renegado_andar_4.png
	},
	anim_renegado_ataque = {
		[1] = S("rbxassetid://81089086895325", 132, 176), -- anim_renegado_ataque_1.png
		[2] = S("rbxassetid://112826684490925", 132, 176), -- anim_renegado_ataque_2.png
		[3] = S("rbxassetid://85672212652518", 132, 176), -- anim_renegado_ataque_3.png
	},
	anim_renegado_dano = {
		[1] = S("rbxassetid://127147816111152", 118, 173), -- anim_renegado_dano_1.png
		[2] = S("rbxassetid://106707894557577", 118, 173), -- anim_renegado_dano_2.png
	},
	anim_renegado_morte = {
		[1] = S("rbxassetid://93439056292104", 134, 158), -- anim_renegado_morte_1.png
		[2] = S("rbxassetid://114433402114274", 134, 158), -- anim_renegado_morte_2.png
	},
	fx_renegado = {
		preparacao = S("rbxassetid://105512667856316", 141, 244), -- fx_renegado_preparacao.png
		invocacao = S("rbxassetid://91442553521401", 256, 237), -- fx_renegado_invocacao.png
		corte = S("rbxassetid://89358247280599", 240, 173), -- fx_renegado_corte.png
		liberacao = S("rbxassetid://107507747053191", 216, 242), -- fx_renegado_liberacao.png
		espiritos_projetil = S("rbxassetid://116188430363143", 261, 220), -- fx_renegado_espiritos_projetil.png
		explosao_area = S("rbxassetid://101791602085218", 314, 245), -- fx_renegado_explosao_area.png
	},
	anim_horda_surgimento = {
		[1] = S("rbxassetid://118127562019556", 152, 133), -- anim_horda_surgimento_1.png
		[2] = S("rbxassetid://103481406020130", 152, 133), -- anim_horda_surgimento_2.png
		[3] = S("rbxassetid://94383672776176", 152, 133), -- anim_horda_surgimento_3.png
		[4] = S("rbxassetid://95018999593973", 152, 133), -- anim_horda_surgimento_4.png
	},
	fx_renegado2 = {
		espiritos_ambientais = S("rbxassetid://92908805599244", 435, 151), -- fx_renegado2_espiritos_ambientais.png
	},
	anim_renegado_desintegracao = {
		[1] = S("rbxassetid://125391597739807", 101, 158), -- anim_renegado_desintegracao_1.png
		[2] = S("rbxassetid://71634382472943", 101, 158), -- anim_renegado_desintegracao_2.png
		[3] = S("rbxassetid://126372546269519", 101, 158), -- anim_renegado_desintegracao_3.png
		[4] = S("rbxassetid://75317495197739", 101, 158), -- anim_renegado_desintegracao_4.png
	},
	cenario = {
		mapa_arena = S("rbxassetid://130337426811049", 1024, 576), -- cenario_mapa_arena.png
		chao_tile = S("rbxassetid://88827432126932", 256, 256), -- cenario_chao_tile.png
	},
}

return Sprites
