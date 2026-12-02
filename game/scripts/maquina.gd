extends Chefe
## Máquina de IA (o Núcleo) — chefe final. Pendurada no trilho do teto por um braço; a origem
## do node é o ponto do trilho. Ataques, fases e combos no maquina.tres.
## Não concede ataque. Sem dificuldade e com duas vidas: ver "Duas vidas" abaixo.
##
## Cada ataque, na ordem em que acontece:
##   laser      — a lente abre e uma linha fina segue o Curupira; trava e dispara;
##   bombas     — recolhe para o alto, os alçapões do teto abrem e caem N bombas
##                (uma no Curupira, as outras ao lado). Depois fica parada (janela);
##   pistoes    — a lente olha o chão (aviso) e as placas do piso saltam em ondas de uma parede
##                até a outra, sempre a arena inteira (pedido do Arthur: antes a onda saía de baixo
##                dela para o lado do Curupira e ficava curta com ele à direita). Cada onda sai de
##                uma parede sorteada, uma onda por vez (pedido do Eduardo);
##                cada placa pisca antes de saltar;
##   varredura  — desce até a altura do Curupira: laser reto na altura da cabeça (abaixar),
##                depois mira o chão e o ponto de impacto corre até a parede (pular). A linha fina
##                mostra cada passada antes;
##   drones     — (só na segunda vida) recolhe para o alto e solta N drones-míssil, um de cada
##                alçapão entre ela e o meio da arena; cada um pisca, sai na direção do Curupira e
##                segue ele de leve; explode no chão, na parede ou no Curupira (DroneMaquina).
## Na segunda vida ela também anda no trilho (entre um ataque e outro, às vezes atravessa para o
## outro lado e para no espelho de onde estava) e o piso salta em mais ondas.
## Encadeado (primeiro de um combo): bombas, pistões e drones não esperam as bombas/placas terminarem
## nem a parada do fim.
## A hurtbox e o contato ficam no "Nucleo", que acompanha a lente do desenho (ponto "lente")
## a cada frame, porque o corpo desce e sobe dentro das próprias animações.
##
## Dois visuais: na fase 1 ela está inteira, sem fio para fora. Na primeira troca de fase um
## painel de baixo estoura e cai, um fio fica pendurado dando choque e o olho fica mais vermelho.
## Daí em diante ("estragada") toca a versão "_2" de cada animação (ver animacao()), o olho
## ganha um brilho vermelho pulsando por cima e a sala fica com o alarme (AlarmeMaquina).
##
## Animações usadas (maquina_frames.tres):
##   idle, aviso_laser, mirando, laser, fim_laser, aviso_bombas, bombas, fim_bombas,
##   aviso_pistoes, pistoes, descer, varredura, varredura_chao, subir, derrota,
##   dano e transicao (usadas pela base Chefe);
##   as mesmas com "_2" (estragada), menos a derrota, que já é estragada; transicao_2 é a
##   segunda troca de fase, se um dia houver três (ela já começa estragada).

## Brilho de aviso da Máquina: vermelho. Só visual.
const COR_AVISO_MAQUINA: Color = Color(1.8, 0.6, 0.6)
## Distância do centro do corpo até a lente, no desenho olhando para a esquerda (px).
const LENTE_AO_CENTRO: Vector2 = Vector2(62.0, 0.0)
## Brilho do olho na segunda vida: tamanho (pixels da arte) e ritmo do pulso (voltas/s). Só visual.
const BRILHO_OLHO_LADO: int = 28
const RITMO_BRILHO_OLHO: float = 1.6
## Desligada: cor e quanto o desenho cai no braço (px). Só visual.
const COR_DESLIGADA: Color = Color(0.32, 0.32, 0.38)
const QUEDA_DESLIGADA: float = 8.0
## O balão de fala fica ao lado da lente, para o meio da arena (px).
const FALA_AO_LADO: Vector2 = Vector2(420.0, -150.0)
## Alçapão que abre no teto em cima de cada bomba. Só visual.
const CENA_ALCAPAO: PackedScene = preload("res://scenes/alcapao_maquina.tscn")
## O chão da arena, medido do trilho (px): a arte põe o teto em 14 e o chão em 220 (× 4).
const ALTURA_DO_CHAO: float = 824.0

@onready var _d: MaquinaData = dados as MaquinaData
## Hurtbox e contato do corpo (seguem a lente).
@onready var nucleo: Node2D = $Nucleo
## true depois da primeira troca de fase: usa o visual estragado (animações "_2").
var estragada: bool = false
## true depois da falsa derrota: está na segunda barra de vida (fase 2).
var segunda_vida: bool = false
# Da falsa derrota até a fala acabar: os tiros batem, mas não tiram vida.
var _desligando: bool = false
# Distância do meio da arena onde ela para no trilho (a posição dela na cena, dos dois lados).
var _x_lado: float = 0.0
var _alarme: AlarmeMaquina
var _brilho_olho: Sprite2D


func _ready() -> void:
	super._ready()
	_x_lado = absf(global_position.x)
	_brilho_olho = AlarmeMaquina.novo_brilho(Color(1.0, 0.2, 0.12), BRILHO_OLHO_LADO)
	_brilho_olho.z_index = 1
	_brilho_olho.visible = false
	add_child(_brilho_olho)
	if _d.fala_inicio != "":
		_falar.call_deferred(_d.fala_inicio)


func _process(delta: float) -> void:
	super._process(delta)
	nucleo.global_position = ponto("lente") + LENTE_AO_CENTRO * Vector2(signf(sprite.scale.x), 1.0)
	if _brilho_olho.visible:
		_brilho_olho.global_position = ponto("lente")
		var pulso: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * TAU * RITMO_BRILHO_OLHO)
		_brilho_olho.self_modulate.a = 0.55 + 0.35 * pulso


func _executar(nome: StringName, encadeado: bool = false) -> void:
	match nome:
		&"laser":
			await _laser()
		&"bombas":
			await _bombas(encadeado)
		&"pistoes":
			await _pistoes(encadeado)
		&"varredura":
			await _varredura()
		&"drones":
			await _drones(encadeado)


## Estragada, troca cada animação pela versão "_2", se a folha tiver.
func animacao(nome: StringName) -> StringName:
	if estragada and sprite.sprite_frames:
		var nome_2 := StringName(String(nome) + "_2")
		if sprite.sprite_frames.has_animation(nome_2):
			return nome_2
	return nome


## A base já começou a animação da transição (a "transicao" que quebra, ou a "transicao_2" se
## já estava estragada); daqui em diante tudo usa o visual estragado.
func _efeitos_da_transicao() -> void:
	estragada = true


# --- Duas vidas --------------------------------------------------------------
# Pedido do Eduardo: a barra do HUD mostra só a primeira vida, sem entalhe, como se a luta
# acabasse ali. Quando ela zera, a Máquina "morre": o ataque para no meio, a tela limpa, ela
# quebra (animação "transicao") e volta com a barra cheia de novo ("vida_segunda_fase").
# Nesse tempo ela não leva dano. Só a segunda vida zerada é a derrota de verdade.
# Fase 1 = primeira vida, fase 2 = segunda (fases_normal no maquina.tres).

## A barra do HUD não mostra entalhe: a segunda vida é surpresa.
func limiares_fase() -> PackedFloat32Array:
	return PackedFloat32Array()


## A fase vem da barra em que ela está, e não da fração da vida.
func _fase_pela_vida() -> int:
	return 1 if segunda_vida else 0


## Primeira vida zerada: falsa derrota. Segunda: a derrota de verdade (base).
func _ao_zerar_vida() -> void:
	if segunda_vida:
		super._ao_zerar_vida()
		return
	segunda_vida = true
	_falsa_derrota()


## A falsa derrota (pedido do Eduardo): a placa estoura e as luzes piscam, com ela ainda
## levando golpe; ela desliga; o olho volta mais forte, a barra nova enche, ela fala e ataca.
func _falsa_derrota() -> void:
	_desligando = true
	# derrotado = true por dois passos: todo ataque em andamento (esperar(), passo()) vê e para,
	# e o laço da luta (_lutar) também. Depois a luta recomeça do zero, na fase 2.
	derrotado = true
	estado_luta = EstadoLuta.TRANSICAO
	ataque_atual = &""
	avisar(false)
	_ritmo_animacao = 1.0
	# Veneno e lentidão não passam para a segunda barra.
	_pulsos_veneno = 0
	_timer_veneno.stop()
	_timer_lentidao.stop()
	_lentidao = 0.0
	_atualizar_cor()
	get_tree().call_group("ataques_chefe", "queue_free")
	await _passo
	await _passo
	derrotado = false
	# 1. A placa estoura e cai; as luzes da sala piscam e entra o alarme vermelho.
	EfeitosTela.tremer(self, TREMOR_TRANSICAO_PX, TREMOR_TRANSICAO_DURACAO)
	EfeitosTela.clarao(self, COR_CLARAO_TRANSICAO, DURACAO_CLARAO_TRANSICAO)
	Audio.tocar_som(&"chefe_transicao")
	_piscar(1.0, 0.4)
	var duracao: float = maxf(FolhaSprites.duracao(sprite, animacao(&"transicao")), dados.duracao_transicao)
	_alarme = AlarmeMaquina.new()
	lancar_na_cena(_alarme)
	_alarme.piscar_forte(duracao + _d.tempo_desligada)
	reiniciar(&"transicao")
	estragada = true
	await esperar(duracao)
	# 2. Desliga: escurece, para e cai um pouco no braço.
	sprite.pause()
	_pos_sprite_base.y += QUEDA_DESLIGADA
	var desliga := create_tween().set_parallel()
	desliga.tween_property(sprite, "modulate", COR_DESLIGADA, 0.35)
	desliga.tween_property(sprite, "position", _pos_sprite_base, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await esperar(_d.tempo_desligada)
	# 3. Liga de novo, com o olho mais forte, e a barra nova enche no HUD (ele anima a subida).
	_pos_sprite_base.y -= QUEDA_DESLIGADA
	var liga := create_tween().set_parallel()
	liga.tween_property(sprite, "modulate", Color.WHITE, 0.1)
	liga.tween_property(sprite, "position", _pos_sprite_base, 0.1)
	tocar(&"idle")
	_acender_olho()
	EfeitosTela.tremer(self, TREMOR_TRANSICAO_PX * 0.5, 0.3)
	Audio.tocar_som(&"maq_aviso_laser")
	vida.configurar(_d.vida_segunda_fase)
	await esperar(_d.espera_segunda_barra)
	# 4. Fala ("Boa sorte, Curupira.") e começa a fase 2.
	if _d.fala_segunda_vida != "":
		await _falar(_d.fala_segunda_vida)
	_desligando = false
	_atualizar_fase()  # fase 2: o primeiro ataque é um combo com novidade
	fase_mudou.emit(fase)
	estado_luta = EstadoLuta.ESPERANDO
	_lutar()


## O olho volta mais forte: o brilho vermelho acende grande e encolhe até o tamanho de pulsar.
func _acender_olho() -> void:
	_brilho_olho.visible = true
	_brilho_olho.global_position = ponto("lente")
	var normal: Vector2 = Vector2.ONE * FolhaSprites.ESCALA
	_brilho_olho.scale = normal * 2.2
	create_tween().tween_property(_brilho_olho, "scale", normal, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Balão de fala ao lado da lente, para o meio da arena. Dá para esperar (await) ele sumir.
func _falar(texto: String) -> void:
	# Sem cena atual (no verificar_desvio, que roda a Máquina solta) não há onde pôr o balão.
	if texto.is_empty() or not is_inside_tree() or get_tree().current_scene == null:
		return
	var fala := FalaMaquina.new()
	var lado: float = -signf(global_position.x) if global_position.x != 0.0 else -1.0
	var pos: Vector2 = ponto("lente") + FALA_AO_LADO * Vector2(lado, 1.0)
	pos.x = clampf(pos.x, -ARENA_MEIA_LARGURA + 300.0, ARENA_MEIA_LARGURA - 300.0)
	fala.global_position = pos
	lancar_na_cena(fala)
	fala.falar(texto, _d.duracao_fala)
	await fala.terminou


## Na falsa derrota os tiros batem (pisca, faísca e enchem o especial), mas não tiram vida.
func take_damage(amount: int, from: Node) -> void:
	if _desligando:
		_soltar_faisca(from)
		_piscar()
		return
	super.take_damage(amount, from)


## Na segunda vida, entre um ataque e outro ela às vezes atravessa a arena pelo trilho.
func _pausa(segundos: float) -> bool:
	if segunda_vida and _sorteio.randf() < _d.chance_trocar_lado:
		if not await _trocar_de_lado():
			return false
	return await super._pausa(segundos)


## Anda até o outro lado do trilho e para no espelho de onde estava, olhando para o meio.
func _trocar_de_lado() -> bool:
	var destino: float = -signf(global_position.x) * _x_lado
	virar(destino > global_position.x)
	tocar(&"idle")
	if not await andar_ate(destino, _d.velocidade_trilho):
		return false
	virar(destino < 0.0)
	return true


## Derrota de verdade: o alarme apaga e a sala volta ao normal.
func _ao_ser_derrotado() -> void:
	if is_instance_valid(_alarme):
		_alarme.apagar()
	_brilho_olho.visible = false


## Retrato e frases da carta de derrota: na segunda vida, a Máquina quebrada e as frases pesadas.
func retrato_derrota_atual() -> Texture2D:
	if segunda_vida and _d.retrato_derrota_segunda_vida:
		return _d.retrato_derrota_segunda_vida
	return dados.retrato_derrota


func frases_derrota_atuais() -> Array[String]:
	if segunda_vida and not _d.frases_derrota_segunda_vida.is_empty():
		return _d.frases_derrota_segunda_vida
	return dados.frases_derrota


## Fração da luta inteira que o jogador já tirou, para a trilha da carta de derrota.
## Na primeira vida a trilha mostra só ela (a segunda ainda é surpresa); na segunda, as duas.
func progresso_derrota() -> float:
	var restante: float = float(vida.atual) / float(maxi(vida.maximo, 1))
	if not segunda_vida:
		return 1.0 - restante
	var total: float = float(dados.vida + _d.vida_segunda_fase)
	return (dados.vida + _d.vida_segunda_fase * (1.0 - restante)) / total


## Entalhe da carta de derrota: só depois de ver a segunda vida, onde ela começa.
func limiares_derrota() -> PackedFloat32Array:
	if not segunda_vida:
		return PackedFloat32Array()
	return PackedFloat32Array([float(_d.vida_segunda_fase) / float(dados.vida + _d.vida_segunda_fase)])


## Pendurada no trilho, ela não se vira na transição (o laser é que mira o Curupira).
func _virar_para_alvo() -> void:
	pass


## Onde a Máquina está pendurada fica fora da arena: o chão é medido a partir do trilho.
func _chao() -> float:
	return global_position.y + ALTURA_DO_CHAO


func _novo_laser(golpes: int) -> LaserMaquina:
	var laser: LaserMaquina = _d.cena_laser.instantiate()
	laser.dano = golpes
	laser.global_position = ponto("lente")
	lancar_na_cena(laser)
	return laser


func _laser() -> void:
	avisar(true, COR_AVISO_MAQUINA)
	reiniciar(&"aviso_laser")
	Audio.tocar_som(&"maq_aviso_laser")
	var laser := _novo_laser(_d.golpes_laser)
	var tempo: float = 0.0
	while tempo < _d.aviso_laser:
		if sprite.animation == animacao(&"aviso_laser") and not sprite.is_playing():
			tocar(&"mirando")
		laser.global_position = ponto("lente")
		# A linha acompanha o Curupira e trava no fim do aviso.
		if tempo < _d.aviso_laser - _d.travamento_laser:
			laser.mirar(pos_do_alvo())
		else:
			laser.travar()
		tempo += await passo()
		if derrotado:
			return
	avisar(false)
	tocar(&"laser")
	laser.disparar()
	Audio.tocar_som(&"maq_laser")
	if not await esperar(_d.duracao_laser):
		return
	laser.apagar()
	await tocar_e_esperar(&"fim_laser")


func _bombas(encadeado: bool) -> void:
	avisar(true, COR_AVISO_MAQUINA)
	Audio.tocar_som(&"maq_aviso_bombas")
	if not await tocar_e_esperar(&"aviso_bombas"):
		return
	avisar(false)
	tocar(&"bombas")
	# Uma bomba onde o Curupira está e as outras ao lado, alternando (para 3: 0, -d, +d).
	var centro: float = x_do_alvo()
	var pendentes: Array[int] = [_d.quantidade_bombas]
	for i in _d.quantidade_bombas:
		var passo_lado: int = (i + 1) / 2
		var lado: float = -1.0 if i % 2 == 1 else 1.0
		var x: float = clampf(centro + lado * passo_lado * _d.distancia_bombas, -ARENA_MEIA_LARGURA + 60.0, ARENA_MEIA_LARGURA - 60.0)
		var alcapao: Node2D = CENA_ALCAPAO.instantiate()
		alcapao.global_position = Vector2(x, global_position.y)
		lancar_na_cena(alcapao)
		get_tree().create_timer(2.0, false).timeout.connect(alcapao.queue_free)
		var bomba: BombaMaquina = _d.cena_bomba.instantiate()
		bomba.configurar(_d)
		bomba.global_position = Vector2(x, _chao())
		bomba.get_node("Corpo").position.y = global_position.y - _chao()
		bomba.explodiu.connect(func() -> void: pendentes[0] -= 1)
		lancar_na_cena(bomba)
	Audio.tocar_som(&"maq_bomba_cai")  # uma vez: as bombas caem juntas
	if encadeado:
		return  # as bombas caem sozinhas; o próximo ataque do combo já começa
	while pendentes[0] > 0:
		await passo()
		if derrotado:
			return
	if not await tocar_e_esperar(&"fim_bombas"):
		return
	# Parada depois das bombas: é a janela para atacar.
	tocar(&"idle")
	await esperar(maxf(_d.parada_apos_bombas - FolhaSprites.duracao(sprite, animacao(&"fim_bombas")), 0.0))


func _pistoes(encadeado: bool) -> void:
	avisar(true, COR_AVISO_MAQUINA)
	reiniciar(&"aviso_pistoes")
	Audio.tocar_som(&"maq_aviso_pistoes")
	if not await esperar(_d.aviso_pistoes):
		return
	avisar(false)
	tocar(&"pistoes")
	# Sempre de uma parede até a outra, cobrindo o chão todo, esteja o Curupira onde estiver: não
	# há canto seguro, só pular cada placa quando ela passa. Cada onda sai de uma parede sorteada
	# (uma onda por vez, nunca as duas paredes juntas; pedido do Eduardo). Na segunda vida, mais
	# ondas.
	var ondas: int = _d.ondas_pistoes_segunda_vida if segunda_vida else _d.ondas_pistoes
	var velocidade: float = _d.velocidade_onda_pistoes
	var duracao_total: float = 0.0
	for onda in ondas:
		# lado: para onde a onda corre (-1 = sai da parede da direita e vai para a esquerda).
		var lado: float = -1.0 if _sorteio.randf() < 0.5 else 1.0
		# Placas lado a lado, da parede de onde a onda sai até a do outro lado.
		var inicio: float = -lado * (ARENA_MEIA_LARGURA - _d.largura_placa / 2.0)
		var fim: float = lado * ARENA_MEIA_LARGURA
		var x: float = inicio
		while (fim - x) * lado > 0.0:
			var placa: PlacaMaquina = _d.cena_placa.instantiate()
			var atraso: float = absf(x - inicio) / velocidade
			placa.configurar(atraso, _d.aviso_placa, _d.golpes_placa)
			placa.global_position = Vector2(x, _chao())
			lancar_na_cena(placa)
			duracao_total = maxf(duracao_total, atraso)
			x += lado * _d.largura_placa
		if not await esperar(_d.intervalo_ondas_pistoes):
			return
		velocidade *= _d.aceleracao_onda_pistoes
	if encadeado:
		return  # as placas saltam sozinhas
	await esperar(maxf(duracao_total - _d.intervalo_ondas_pistoes, 0.0) + _d.aviso_placa)


func _drones(encadeado: bool) -> void:
	avisar(true, COR_AVISO_MAQUINA)
	Audio.tocar_som(&"maq_aviso_bombas")
	if not await tocar_e_esperar(&"aviso_bombas"):
		return
	avisar(false)
	tocar(&"bombas")
	# Cada drone sai de um alçapão entre ela e o meio da arena, um pouco mais longe dela a cada
	# um, para vir em diagonal até o Curupira.
	var para_o_meio: float = -signf(global_position.x) if global_position.x != 0.0 else -1.0
	var pendentes: Array[int] = [_d.quantidade_drones]
	for i in _d.quantidade_drones:
		var x: float = clampf(global_position.x + para_o_meio * (140.0 + 180.0 * i), -ARENA_MEIA_LARGURA + 80.0, ARENA_MEIA_LARGURA - 80.0)
		var alcapao: Node2D = CENA_ALCAPAO.instantiate()
		alcapao.global_position = Vector2(x, global_position.y)
		lancar_na_cena(alcapao)
		get_tree().create_timer(2.0, false).timeout.connect(alcapao.queue_free)
		var drone: DroneMaquina = _d.cena_drone.instantiate()
		drone.configurar(_d, alvo, _chao())
		drone.global_position = Vector2(x, global_position.y + 48.0)
		drone.explodiu.connect(func() -> void: pendentes[0] -= 1)
		lancar_na_cena(drone)
		if i < _d.quantidade_drones - 1 and not await esperar(_d.intervalo_drones):
			return
	if encadeado:
		return  # os drones voam sozinhos; o próximo ataque do combo já começa
	while pendentes[0] > 0:
		await passo()
		if derrotado:
			return
	await tocar_e_esperar(&"fim_bombas")


func _varredura() -> void:
	avisar(true, COR_AVISO_MAQUINA)
	if not await tocar_e_esperar(&"descer"):
		return
	tocar(&"varredura")
	var lado: float = lado_do_alvo()
	# 1ª passada: reta, na altura da lente (a cabeça do Curupira em pé).
	var laser := _novo_laser(_d.golpes_varredura)
	laser.rotation = 0.0 if lado > 0.0 else PI
	laser.travar()
	if not await esperar(_d.aviso_varredura):
		return
	avisar(false)
	laser.disparar()
	Audio.tocar_som(&"maq_varredura")
	if not await esperar(_d.duracao_varredura_alta):
		return
	laser.apagar()
	# 2ª passada: mira o chão perto dela e o ponto de impacto corre até a parede.
	avisar(true, COR_AVISO_MAQUINA)
	tocar(&"varredura_chao")
	laser = _novo_laser(_d.golpes_varredura)
	var x0: float = global_position.x + lado * _d.inicio_varredura_chao
	var x1: float = lado * ARENA_MEIA_LARGURA
	_apontar_no_chao(laser, x0)
	laser.travar()
	if not await esperar(_d.aviso_varredura):
		return
	avisar(false)
	laser.disparar()
	Audio.tocar_som(&"maq_varredura")
	var tempo: float = 0.0
	while tempo < _d.duracao_varredura_chao:
		_apontar_no_chao(laser, lerpf(x0, x1, tempo / _d.duracao_varredura_chao))
		tempo += await passo()
		if derrotado:
			return
	laser.apagar()
	await tocar_e_esperar(&"subir")


## Laser da lente até o ponto (x, chão), cortado no chão.
func _apontar_no_chao(laser: LaserMaquina, x: float) -> void:
	laser.global_position = ponto("lente")
	var alvo_chao := Vector2(x, _chao())
	laser.apontar(alvo_chao)
	laser.definir_comprimento(laser.global_position.distance_to(alvo_chao))


## Sem arte nova não há mais desenho provisório: quem pisca é o sprite.
func _visual_colorido() -> CanvasItem:
	return sprite


func ponto_de_mira() -> Vector2:
	return nucleo.global_position
