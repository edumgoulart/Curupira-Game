extends Chefe
## Cuca — segundo chefe. Ataques, fases e combos por dificuldade no cuca.tres.
## Leva dano o tempo todo. Vida, fases, sorteio, combos e derrota vêm da classe base Chefe.
##
## Cada ataque, na ordem em que acontece (o aviso é a animação aviso_*):
##   ceu    — ergue a garra verde para o céu com a bola crescendo (aviso) e aponta para o Curupira:
##            saem bolas verdes do alto, na diagonal dele, uma de cada vez, e vêm na direção
##            dele (bola_ceu_cuca.gd). De lado são mais lentas que ele: andando dá para fugir, e
##            três tiros estouram. Pedido do Eduardo, no lugar do leque de três feitiços;
##   pocao  — tira a poção do cinto e chacoalha (aviso) e joga em arco até onde o Curupira está;
##            vira poça de veneno ou de lentidão. Depois fica parada;
##   bote   — agacha com a boca aberta (aviso), mergulha e desliza de barriga abocanhando até a parede do lado
##            do Curupira e levanta. Fica lá: não volta de costas para o lugar (isso prendia o
##            Curupira). Os ataques seguintes saem de onde ela está, espelhados. Quebra os troncos
##            por onde passa (pedido do Eduardo), para ela não ficar dentro de um;
##   ninar  — canta "Nana neném, que a Cuca vem pegar": uma nota por sílaba, uma de cada vez,
##            e cada uma toca a nota dela. As mais altas vêm agudas (na altura do peito;
##            abaixa-se) e as mais baixas graves (rente ao chão; pula-se), cada tipo de uma cor.
##            Antes eram duas fileiras com uma brecha menor que o Curupira: não dava para passar;
##   troncos — agacha e enfia as garras na terra (aviso); a terra racha brilhando verde dos dois
##            lados do Curupira e, quando ela arranca as garras para cima, sobem dois troncos com
##            espinhos, mais altos que o pulo, prendendo ele no meio (só o dash atravessa).
##            Encostar machuca e o tiro não passa: saem a tiro, com o bote dela ou afundam no
##            próximo ataque de troncos (tronco_cuca.gd). No Expert cresce um espinheiro de cada
##            tronco até o meio. Depois fica parada (janela). Pedido do Arthur; prender e o
##            espinheiro, do Eduardo.
## Os tiros saem dos pontos "garra" e "boca" do desenho, quadro a quadro.
## Encadeado (primeiro de um combo): a poção e os troncos pulam a parada do fim e o bote pula o
## "levantar".
##
## Animações usadas (cuca_frames.tres):
##   idle, aviso_ceu, ceu, fim_ceu, aviso_pocao, pocao, fim_pocao, aviso_bote,
##   mergulho, bote, levantar, aviso_ninar, ninar, fim_ninar, aviso_troncos, troncos, fim_troncos, derrota,
##   dano e transicao (usadas pela base Chefe)

## Brilho de aviso da Cuca: verde de magia (o da Mula é laranja). Só visual.
const COR_AVISO_CUCA: Color = Color(0.85, 1.6, 0.85)
## No bote, ela quebra o tronco que estiver a menos disto do meio dela (px): metade do corpo
## deitado mais metade do tronco.
const ALCANCE_BOTE: float = 110.0
## A bola do céu não nasce mais perto da parede que isto (px): metade dela e um pouco de folga.
const MARGEM_BOLA_CEU: float = 60.0
## Cor das notas: grave (pula-se) quente, aguda (abaixa-se) fria. Só visual.
const COR_NOTA_GRAVE: Color = Color(1.0, 0.75, 0.35)
const COR_NOTA_AGUDA: Color = Color(0.55, 0.9, 1.0)

@onready var _d: CucaData = dados as CucaData


func _executar(nome: StringName, encadeado: bool = false) -> void:
	# Todo ataque começa de frente para o Curupira (ela pode estar em qualquer lado).
	_virar_para_alvo()
	match nome:
		&"ceu":
			await _ceu()
		&"pocao":
			await _pocao(encadeado)
		&"bote":
			await _bote(encadeado)
		&"ninar":
			await _ninar()
		&"troncos":
			await _troncos(encadeado)


func _ceu() -> void:
	avisar(true, COR_AVISO_CUCA)
	Audio.tocar_som(&"cuca_aviso_feitico")
	reiniciar(&"aviso_ceu")
	if not await esperar(_d.aviso_feitico):
		return
	avisar(false)
	# Aponta para o Curupira e segura apontando enquanto as bolas aparecem.
	reiniciar(&"ceu")
	Audio.tocar_som(&"cuca_feitico")
	for i in _d.quantidade_bolas_ceu:
		_soltar_bola_ceu(i)
		if i < _d.quantidade_bolas_ceu - 1 and not await esperar(_d.intervalo_bolas_ceu):
			return
	await tocar_e_esperar(&"fim_ceu")


## A bola aparece no alto, na diagonal do Curupira (distancia_lado_bola_ceu para o lado), e
## depois vai na direção dele. A primeira sai do lado da Cuca e a próxima do outro; se o lado
## cair fora da arena, sai do outro (nunca em cima da cabeça dele).
func _soltar_bola_ceu(indice: int) -> void:
	var x_alvo: float = x_do_alvo()
	var lado_cuca: float = 1.0 if global_position.x >= x_alvo else -1.0
	var lado: float = lado_cuca if indice % 2 == 0 else -lado_cuca
	if absf(x_alvo + lado * _d.distancia_lado_bola_ceu) > ARENA_MEIA_LARGURA - MARGEM_BOLA_CEU:
		lado = -lado
	var fator: float = _d.fator_ceu_para(GameState.dificuldade)
	var bola: BolaCeuCuca = _d.cena_bola_ceu.instantiate()
	bola.dano = _d.golpes_feitico
	bola.brilho = _d.brilho_bola_ceu
	bola.velocidade_queda = _d.velocidade_queda_ceu * fator
	bola.velocidade_lado = _d.velocidade_lado_ceu * fator
	bola.fracao_queda_minima = _d.fracao_queda_minima_ceu
	bola.vida = _d.vida_bola_ceu
	bola.alvo = alvo
	bola.global_position = Vector2(x_alvo + lado * _d.distancia_lado_bola_ceu, global_position.y - _d.altura_bola_ceu)
	lancar_na_cena(bola)


func _pocao(encadeado: bool) -> void:
	avisar(true, COR_AVISO_CUCA)
	Audio.tocar_som(&"cuca_aviso_pocao")
	reiniciar(&"aviso_pocao")
	if not await esperar(_d.aviso_pocao):
		return
	avisar(false)
	reiniciar(&"pocao")
	_jogar_pocao()
	Audio.tocar_som(&"cuca_pocao")
	if not await tocar_e_esperar(&"fim_pocao"):
		return
	if encadeado:
		return
	# Parada depois da poção: é a janela para atacar.
	tocar(&"idle")
	await esperar(maxf(_d.parada_apos_pocao - FolhaSprites.duracao(sprite, &"fim_pocao"), 0.0))


func _jogar_pocao() -> void:
	var tipo: PocaCuca.Tipo = PocaCuca.Tipo.VENENO if _sorteio.randf() < _d.chance_veneno else PocaCuca.Tipo.LENTIDAO
	var pocao: PocaoCuca = _d.cena_pocao.instantiate()
	pocao.global_position = ponto("garra")
	# Cai no chão embaixo do Curupira no momento do arremesso (a origem da Cuca fica nos pés).
	pocao.lancar(Vector2(x_do_alvo(), global_position.y), tipo, _d)
	lancar_na_cena(pocao)


func _bote(encadeado: bool) -> void:
	var lado: float = lado_do_alvo()
	# Vai até a parede do lado do Curupira: para passar, tem que pular por cima ou dar dash.
	var destino: float = lado * (ARENA_MEIA_LARGURA - _d.margem_parede_bote)
	avisar(true, COR_AVISO_CUCA)
	virar(lado > 0.0)
	reiniciar(&"aviso_bote")
	Audio.tocar_som(&"cuca_aviso_bote")
	if not await esperar(_d.aviso_bote):
		return
	avisar(false)
	contato.dano = _d.golpes_bote
	# O mergulho (sai do chão e cai de barriga) já vai andando; depois dele, desliza.
	tocar(&"mergulho")
	var mergulho: float = FolhaSprites.duracao(sprite, &"mergulho")
	var tempo: float = 0.0
	Audio.tocar_som(&"cuca_bote")
	# Desliza como o andar_ate, quebrando os troncos por onde passa.
	while not is_equal_approx(global_position.x, destino):
		var dt: float = await passo()
		if derrotado:
			return
		tempo += dt
		if tempo >= mergulho and sprite.animation != &"bote":
			tocar(&"bote")
		global_position.x = move_toward(global_position.x, destino, _d.velocidade_bote * dt)
		_quebrar_troncos_no_caminho()
	contato.dano = dados.golpes_contato
	if encadeado:
		# Levanta já virando para o próximo ataque do combo.
		_virar_para_alvo()
		return
	if not await tocar_e_esperar(&"levantar"):
		return
	# Fica nesta parede e só se vira para o Curupira.
	_virar_para_alvo()


## Os troncos (de pé ou ainda na racha) perto dela no bote quebram.
func _quebrar_troncos_no_caminho() -> void:
	for no in get_tree().get_nodes_in_group("troncos_cuca"):
		var tronco := no as TroncoCuca
		if absf(tronco.global_position.x - global_position.x) > ALCANCE_BOTE:
			continue
		if tronco.esta_de_pe():
			tronco.quebrar()
		else:
			tronco.afundar()


func _ninar() -> void:
	var lado: float = lado_do_alvo()
	avisar(true, COR_AVISO_CUCA)
	Audio.tocar_som(&"cuca_aviso_ninar")
	if not await tocar_e_esperar(&"aviso_ninar"):
		return
	if not await esperar(maxf(_d.aviso_ninar - FolhaSprites.duracao(sprite, &"aviso_ninar"), 0.0)):
		return
	avisar(false)
	tocar(&"ninar")
	var limite: int = _altura_nota(_d.nota_aguda_desde)
	for nota in _d.melodia_ninar:
		_soltar_nota(nota, _altura_nota(nota) >= limite, lado)
		if not await esperar(_d.intervalo_notas):
			return
	await tocar_e_esperar(&"fim_ninar")


## Grave: rente ao chão (pula-se). Aguda: na altura do peito (abaixa-se).
func _soltar_nota(nota_musical: String, aguda: bool, lado: float) -> void:
	var nota: ProjetilChefe = _d.cena_nota.instantiate()
	nota.dano = _d.golpes_nota
	nota.modulate = COR_NOTA_AGUDA if aguda else COR_NOTA_GRAVE
	var altura: float = _d.altura_nota_aguda if aguda else _d.altura_nota_grave
	nota.global_position = Vector2(ponto("boca").x, global_position.y - altura)
	nota.lancar(Vector2(lado * _d.velocidade_notas, 0.0))
	lancar_na_cena(nota)
	# Cada nota toca a dela; quem avisa pular ou abaixar é a altura e a cor da nota.
	Audio.tocar_som(StringName("cuca_nota_" + nota_musical.strip_edges().to_lower()))


## Altura de uma nota escrita como "G5" ou "C#4", em semitons, para comparar qual é mais aguda.
static func _altura_nota(nota_musical: String) -> int:
	var semitons: Dictionary = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
	var texto: String = nota_musical.strip_edges().to_upper()
	var altura: int = semitons.get(texto.left(1), 0)
	var resto: String = texto.substr(1)
	if resto.begins_with("#"):
		altura += 1
		resto = resto.substr(1)
	return altura + 12 * resto.to_int()


func _troncos(encadeado: bool) -> void:
	avisar(true, COR_AVISO_CUCA)
	reiniciar(&"aviso_troncos")
	Audio.tocar_som(&"cuca_aviso_troncos")
	# Os troncos do ataque anterior afundam: no máximo uma fileira na arena.
	for velho in get_tree().get_nodes_in_group("troncos_cuca"):
		(velho as TroncoCuca).afundar()
	var lugares: Array[Vector2] = _lugares_dos_troncos()
	var espinheiro: bool = _d.espinheiro_para(GameState.dificuldade)
	for i in lugares.size():
		var tronco: TroncoCuca = _d.cena_tronco.instantiate()
		tronco.configurar(_d.aviso_troncos + i * _d.atraso_entre_troncos, _d.subida_tronco, _d.vida_tronco, _d.golpes_tronco)
		if espinheiro:
			tronco.configurar_espinheiro(lugares[i].y, _d.tempo_espinheiro)
		tronco.global_position = Vector2(lugares[i].x, global_position.y)
		lancar_na_cena(tronco)
	if not await esperar(_d.aviso_troncos):
		return
	avisar(false)
	reiniciar(&"troncos")
	Audio.tocar_som(&"cuca_troncos")
	if not await tocar_e_esperar(&"troncos"):
		return
	if encadeado:
		return
	if not await tocar_e_esperar(&"fim_troncos"):
		return
	# Parada depois dos troncos: é a janela para atacar (de preferência os troncos).
	tocar(&"idle")
	await esperar(maxf(_d.parada_apos_troncos - FolhaSprites.duracao(sprite, &"fim_troncos"), 0.0))


## Onde cada tronco sobe e até onde vai o espinheiro dele (Expert): x = lugar do tronco, y = x
## onde o espinheiro termina. Um tronco de cada lado do Curupira. Um lado que cairia fora da arena
## ou colado na Cuca fica sem tronco: a parede ou ela mesma fecham esse lado. Com os dois troncos,
## os espinheiros se encontram em cima do Curupira; com um só, o dele vai até o outro lado fechado.
func _lugares_dos_troncos() -> Array[Vector2]:
	var x_alvo: float = x_do_alvo()
	var borda: float = ARENA_MEIA_LARGURA - 40.0
	var tem: Array[bool] = []
	var fecha: Array[float] = []  # até onde cada lado está fechado: o tronco, a Cuca ou a parede
	for lado in [-1.0, 1.0]:
		var x: float = x_alvo + lado * _d.distancia_lado_troncos
		# A Cuca está deste lado e perto do tronco (ou antes dele)?
		var cuca_deste_lado: bool = signf(global_position.x - x_alvo) == lado
		var cuca_atrapalha: bool = cuca_deste_lado and (global_position.x - x) * lado < _d.margem_cuca_troncos
		var ok: bool = absf(x) <= borda and not cuca_atrapalha
		tem.append(ok)
		if ok:
			fecha.append(x)
		else:
			# o espinheiro para antes do corpo dela
			fecha.append(global_position.x - lado * 60.0 if cuca_deste_lado else lado * ARENA_MEIA_LARGURA)
	var lugares: Array[Vector2] = []
	for i in 2:
		if tem[i]:
			var ate: float = x_alvo if tem[1 - i] else fecha[1 - i]
			lugares.append(Vector2(fecha[i], ate))
	return lugares


func _ao_ser_derrotado() -> void:
	contato.dano = dados.golpes_contato
