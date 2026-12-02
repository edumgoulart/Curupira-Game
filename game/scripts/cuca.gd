extends Chefe
## Cuca — segundo chefe. Ataques, fases e combos por dificuldade no cuca.tres.
## Leva dano o tempo todo. Vida, fases, sorteio, combos e derrota vêm da classe base Chefe.
##
## Cada ataque, na ordem em que acontece (o aviso é a animação aviso_*):
##   leque  — ergue as garras com bolas verdes (aviso) e empurra: N feitiços em leque, o do meio
##            mirado no Curupira;
##   pocao  — tira a poção do cinto e chacoalha (aviso) e joga em arco até onde o Curupira está;
##            vira poça de veneno ou de lentidão. Depois fica parada;
##   bote   — agacha com a boca aberta (aviso), desliza de barriga abocanhando até a parede do lado
##            do Curupira e levanta. Fica lá: não volta de costas para o lugar (isso prendia o
##            Curupira). Os ataques seguintes saem de onde ela está, espelhados;
##   ninar  — canta uma melodia: as notas vêm uma de cada vez, graves (rente ao chão; pula-se) ou
##            agudas (na altura do peito; abaixa-se), cada tipo de uma cor.
##            Antes eram duas fileiras com uma brecha menor que o Curupira: não dava para passar;
##   troncos — agacha e enfia as garras na terra (aviso); a terra racha brilhando verde entre ela e
##            o Curupira e, quando ela arranca as garras para cima, sobem dois troncos com
##            espinhos, mais altos que o pulo. Encostar machuca e o tiro não passa: só saem a tiro
##            (tronco_cuca.gd). Os de um ataque anterior afundam. Depois fica parada (janela).
##            Pedido do Arthur.
## Os tiros saem dos pontos "garra" e "boca" do desenho, quadro a quadro.
## Encadeado (primeiro de um combo): a poção e os troncos pulam a parada do fim e o bote pula o
## "levantar".
##
## Animações usadas (cuca_frames.tres):
##   idle, aviso_feitico, feitico, fim_feitico, aviso_pocao, pocao, fim_pocao, aviso_bote,
##   bote, levantar, aviso_ninar, ninar, fim_ninar, aviso_troncos, troncos, fim_troncos, derrota,
##   dano e transicao (usadas pela base Chefe)

## Brilho de aviso da Cuca: verde de magia (o da Mula é laranja). Só visual.
const COR_AVISO_CUCA: Color = Color(0.85, 1.6, 0.85)
## Cor das notas: grave (pula-se) quente, aguda (abaixa-se) fria. Só visual.
const COR_NOTA_GRAVE: Color = Color(1.0, 0.75, 0.35)
const COR_NOTA_AGUDA: Color = Color(0.55, 0.9, 1.0)

@onready var _d: CucaData = dados as CucaData


func _executar(nome: StringName, encadeado: bool = false) -> void:
	# Todo ataque começa de frente para o Curupira (ela pode estar em qualquer lado).
	_virar_para_alvo()
	match nome:
		&"leque":
			await _leque()
		&"pocao":
			await _pocao(encadeado)
		&"bote":
			await _bote(encadeado)
		&"ninar":
			await _ninar()
		&"troncos":
			await _troncos(encadeado)


func _leque() -> void:
	avisar(true, COR_AVISO_CUCA)
	Audio.tocar_som(&"cuca_aviso_feitico")
	reiniciar(&"aviso_feitico")
	if not await esperar(_d.aviso_feitico):
		return
	avisar(false)
	reiniciar(&"feitico")
	_lancar_feiticos()
	Audio.tocar_som(&"cuca_feitico")
	if not await esperar(FolhaSprites.duracao(sprite, &"feitico")):
		return
	await tocar_e_esperar(&"fim_feitico")


## Leque: o do meio vai na direção do Curupira; os outros abrem "abertura" graus para cada lado.
func _lancar_feiticos() -> void:
	var origem: Vector2 = ponto("garra")
	var direcao_meio: Vector2 = (pos_do_alvo() - origem).normalized()
	var n: int = _d.quantidade_feiticos
	for i in n:
		# i = 0..n-1  ->  deslocamento -1..+1 (para 3: -1, 0, +1)
		var deslocamento: float = 0.0 if n == 1 else (i - (n - 1) / 2.0)
		var direcao: Vector2 = direcao_meio.rotated(deg_to_rad(_d.abertura_feitico * deslocamento))
		var feitico: ProjetilChefe = _d.cena_feitico.instantiate()
		feitico.dano = _d.golpes_feitico
		feitico.global_position = origem
		feitico.lancar(direcao * _d.velocidade_feitico)
		lancar_na_cena(feitico)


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
	tocar(&"bote")
	Audio.tocar_som(&"cuca_bote")
	if not await andar_ate(destino, _d.velocidade_bote):
		return
	contato.dano = dados.golpes_contato
	if encadeado:
		# Levanta já virando para o próximo ataque do combo.
		_virar_para_alvo()
		return
	if not await tocar_e_esperar(&"levantar"):
		return
	# Fica nesta parede e só se vira para o Curupira.
	_virar_para_alvo()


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
	for i in _d.quantidade_notas:
		var aguda: bool = _sorteio.randf() < _d.chance_nota_aguda
		_soltar_nota(aguda, lado)
		if not await esperar(_d.intervalo_notas):
			return
	await tocar_e_esperar(&"fim_ninar")


## Grave: rente ao chão (pula-se). Aguda: na altura do peito (abaixa-se).
func _soltar_nota(aguda: bool, lado: float) -> void:
	var nota: ProjetilChefe = _d.cena_nota.instantiate()
	nota.dano = _d.golpes_nota
	nota.modulate = COR_NOTA_AGUDA if aguda else COR_NOTA_GRAVE
	var altura: float = _d.altura_nota_aguda if aguda else _d.altura_nota_grave
	nota.global_position = Vector2(ponto("boca").x, global_position.y - altura)
	nota.lancar(Vector2(lado * _d.velocidade_notas, 0.0))
	lancar_na_cena(nota)
	# O som também avisa: grave = pular, aguda = abaixar.
	Audio.tocar_som(&"cuca_nota_aguda" if aguda else &"cuca_nota_grave")


func _troncos(encadeado: bool) -> void:
	avisar(true, COR_AVISO_CUCA)
	reiniciar(&"aviso_troncos")
	Audio.tocar_som(&"cuca_aviso_troncos")
	# Os troncos do ataque anterior afundam: no máximo uma fileira na arena.
	for velho in get_tree().get_nodes_in_group("troncos_cuca"):
		(velho as TroncoCuca).afundar()
	var xs: Array[float] = _lugares_dos_troncos()
	for i in xs.size():
		var tronco: TroncoCuca = _d.cena_tronco.instantiate()
		tronco.configurar(_d.aviso_troncos + i * _d.atraso_entre_troncos, _d.subida_tronco, _d.vida_tronco, _d.golpes_tronco)
		tronco.global_position = Vector2(xs[i], global_position.y)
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


## Onde cada tronco sobe: a partir do Curupira, na direção da Cuca. Se a fileira passaria da
## margem em volta dela, recua inteira para o lado do Curupira (pode sair embaixo dele; a racha
## avisa). Nunca fora da arena.
func _lugares_dos_troncos() -> Array[float]:
	var x_alvo: float = x_do_alvo()
	var direcao: float = signf(global_position.x - x_alvo)
	if is_zero_approx(direcao):
		direcao = -lado_do_alvo()
	var xs: Array[float] = []
	for i in _d.quantidade_troncos:
		xs.append(x_alvo + direcao * (_d.distancia_primeiro_tronco + i * _d.distancia_entre_troncos))
	if xs.is_empty():
		return xs
	var limite: float = global_position.x - direcao * _d.margem_cuca_troncos
	var passou: float = (xs[-1] - limite) * direcao
	var borda: float = ARENA_MEIA_LARGURA - 40.0
	for i in xs.size():
		if passou > 0.0:
			xs[i] -= direcao * passou
		xs[i] = clampf(xs[i], -borda, borda)
	return xs


func _ao_ser_derrotado() -> void:
	contato.dano = dados.golpes_contato
