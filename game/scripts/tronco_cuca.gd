class_name TroncoCuca
extends Node2D
## Tronco com espinhos (ataque "troncos" da Cuca, pedido do Arthur). A origem fica no chão.
##   1. aviso: a terra racha onde ele vai sair (Racha) e sobe do chão uma coluna de luz verde,
##      cada vez maior e piscando mais rápido (Brilho, montado por código, mistura aditiva);
##   2. sobe: rasga a terra (Terra) e vai aparecendo de baixo para cima. Machuca desde aí;
##   3. de pé: mais alto que o pulo do Curupira. Os espinhos machucam (Area) e o tiro não passa
##      (Hurtbox): cada tiro tira vida e o desenho vai trincando (3 quadros de dano);
##   4. sem vida, quebra em lascas. Se a Cuca fizer o ataque de novo, os antigos afundam; o bote
##      dela também quebra os que estiverem no caminho (quebrar()).
## Expert: de pé, cresce dele um espinheiro (três cipós com espinhos) em direção ao Curupira, até
## o x combinado (configurar_espinheiro). Encostar tira um golpe; quem fica dentro volta a perder
## a cada fim da invencibilidade (a Hitbox conta como entrar de novo). Montado por código, atrás
## do tronco: um trecho que se repete (espinheiro_1) e a ponta (espinheiro_ponta_1).
## Some também na troca de fase e na derrota da Cuca (grupo "ataques_chefe").
## Acertar o tronco não carrega o especial (só acerto no chefe carrega, como o coração do Boto).
##
## Desenhos (gerador, troncoCucaPx em chefes_px.js): tronco_1..3 (estados de dano),
## tronco_racha_*, tronco_brilho_*, tronco_terra_* e tronco_quebra_* em assets/pixel/cuca/efeitos/.
## As caixas de dano (Area e Hurtbox) são retângulos na cena: o Arthur ajusta no editor.

## Afundar é o subir ao contrário, um pouco mais devagar (s).
const AFUNDAR: float = 0.3
## Clarão branco a cada tiro (s).
const PISCADA: float = 0.06
const QUADROS_QUEBRA: Array[Texture2D] = [
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_1.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_2.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_3.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_4.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_5.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_6.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_7.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_8.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_9.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_quebra_10.png"),
]
## Centro do desenho da quebra (efeitos.json): a base fica na linha do chão.
const CENTRO_QUEBRA: Vector2 = Vector2(25, 74)
## Centro do desenho do tronco (efeitos.json): a última linha é a do chão.
const CENTRO_TRONCO: Vector2 = Vector2(13, 80)
## Coluna de luz do aviso: toca uma vez ao longo do aviso (brilhoTroncoPx no gerador).
const QUADROS_BRILHO: Array[Texture2D] = [
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_1.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_2.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_3.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_4.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_5.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_6.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_7.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_8.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_9.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_10.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_11.png"),
	preload("res://assets/pixel/cuca/efeitos/tronco_brilho_12.png"),
]
## Centro do desenho do brilho (efeitos.json): a linha 52 é a do chão.
const CENTRO_BRILHO: Vector2 = Vector2(14, 52)
## A coluna de luz some em tanto tempo quando o tronco começa a subir (s). Só visual.
const SUMIR_BRILHO: float = 0.15
const TEXTURA_ESPINHEIRO: Texture2D = preload("res://assets/pixel/cuca/efeitos/espinheiro_1.png")
const TEXTURA_PONTA_ESPINHEIRO: Texture2D = preload("res://assets/pixel/cuca/efeitos/espinheiro_ponta_1.png")
## O espinheiro sai de dentro do tronco, a esta distância do meio dele (px).
const INICIO_ESPINHEIRO: float = 32.0
## Caixa de dano do espinheiro: do chão até um pouco acima do cipó de cima (px). Placeholder:
## o Arthur ajusta (é montada por código, então muda aqui).
const ALTURA_CAIXA_ESPINHEIRO: float = 204.0
const BASE_CAIXA_ESPINHEIRO: float = 8.0

enum Estado { AVISO, SUBINDO, DE_PE, AFUNDANDO }

## Estados de dano do desenho, do inteiro ao quase quebrando.
@export var quadros_dano: Array[Texture2D] = []

var estado: Estado = Estado.AVISO
var _aviso: float = 1.0
var _subida: float = 0.18
var _vida: int = 24
var _vida_max: int = 24
var _golpes: int = 1
var _tempo: float = 0.0
## Espinheiro (Expert): até onde vai (x no mundo) e em quanto tempo cresce. NAN = sem espinheiro.
var _espinheiro_ate: float = NAN
var _tempo_espinheiro: float = 1.5
var _espinheiro_tempo: float = 0.0
var _espinheiro: Node2D
var _trecho: Sprite2D
var _ponta: Sprite2D
var _caixa_espinheiro: RectangleShape2D
var _forma_espinheiro: CollisionShape2D
var _brilho: Sprite2D

@onready var racha: AnimacaoQuadros = $Racha
@onready var terra: AnimacaoQuadros = $Terra
@onready var visual: Sprite2D = $Visual
@onready var area: Hitbox = $Area
@onready var hurtbox: Hurtbox = $Hurtbox


## Quem cria chama antes de pôr na cena. aviso = tempo da racha até começar a subir.
func configurar(aviso: float, subida: float, vida: int, golpes: int) -> void:
	_aviso = aviso
	_subida = maxf(subida, 0.01)
	_vida = maxi(vida, 1)
	_vida_max = _vida
	_golpes = golpes


## Expert: liga o espinheiro, que cresce até o x "ate" (no mundo) em "tempo" s depois de subir.
## Quem cria chama antes de pôr na cena.
func configurar_espinheiro(ate: float, tempo: float) -> void:
	_espinheiro_ate = ate
	_tempo_espinheiro = maxf(tempo, 0.05)


func _ready() -> void:
	add_to_group("ataques_chefe")
	add_to_group("troncos_cuca")
	area.dano = _golpes
	hurtbox.carrega_especial = false
	hurtbox.golpe_recebido.connect(_levar_tiro)
	_ligar_caixas(false, false)
	# a racha cresce durante todo o aviso
	racha.fps = racha.quadros.size() / maxf(_aviso, 0.05)
	terra.visible = false
	terra.set_process(false)
	terra.terminou.connect(terra.hide)
	_montar_brilho()
	visual.texture = quadros_dano[0]
	visual.region_enabled = true
	_mostrar_altura(0.0)
	if not is_nan(_espinheiro_ate):
		_montar_espinheiro()


func _physics_process(delta: float) -> void:
	_tempo += delta
	match estado:
		Estado.AVISO:
			_mostrar_brilho()
			if _tempo >= _aviso:
				_comecar_subida()
		Estado.SUBINDO:
			_mostrar_altura(clampf(_tempo / _subida, 0.0, 1.0))
			if _tempo >= _subida:
				estado = Estado.DE_PE
				_ligar_caixas(true, true)
		Estado.DE_PE:
			if _espinheiro:
				_crescer_espinheiro(delta)
		Estado.AFUNDANDO:
			var u: float = clampf(_tempo / AFUNDAR, 0.0, 1.0)
			_mostrar_altura(1.0 - u)
			if u >= 1.0:
				queue_free()


## Os antigos afundam quando a Cuca faz o ataque de novo (no máximo 2 na arena).
func afundar() -> void:
	if estado == Estado.AFUNDANDO:
		return
	if estado == Estado.AVISO:
		queue_free()
		return
	estado = Estado.AFUNDANDO
	_tempo = 0.0
	_ligar_caixas(false, false)
	if _espinheiro:
		_espinheiro.queue_free()
		_espinheiro = null


func esta_de_pe() -> bool:
	return estado == Estado.SUBINDO or estado == Estado.DE_PE


func _comecar_subida() -> void:
	estado = Estado.SUBINDO
	_tempo = 0.0
	racha.visible = false
	if _brilho:
		var sumir: Tween = create_tween()
		sumir.tween_property(_brilho, "modulate:a", 0.0, SUMIR_BRILHO)
		sumir.tween_callback(_brilho.queue_free)
		_brilho = null
	terra.visible = true
	terra.set_process(true)
	# os espinhos machucam desde o começo da subida (a racha avisou onde)
	_ligar_caixas(true, false)


## A coluna de luz do aviso, atrás do tronco. Mistura aditiva: soma luz ao fundo, como brilho.
func _montar_brilho() -> void:
	_brilho = Sprite2D.new()
	_brilho.name = "Brilho"
	_brilho.texture = QUADROS_BRILHO[0]
	_brilho.centered = false
	_brilho.offset = -CENTRO_BRILHO
	_brilho.scale = Vector2(4, 4)
	_brilho.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mistura := CanvasItemMaterial.new()
	mistura.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_brilho.material = mistura
	add_child(_brilho)
	move_child(_brilho, 0)


## Cresce ao longo do aviso e pisca cada vez mais rápido perto de o tronco subir.
func _mostrar_brilho() -> void:
	if _brilho == null:
		return
	var u: float = clampf(_tempo / maxf(_aviso, 0.05), 0.0, 1.0)
	_brilho.texture = QUADROS_BRILHO[mini(int(u * QUADROS_BRILHO.size()), QUADROS_BRILHO.size() - 1)]
	var piscadas: float = lerpf(3.0, 12.0, u)
	_brilho.modulate.a = 0.7 + 0.3 * sin(_tempo * piscadas * TAU)


func _levar_tiro(quanto: int, _de: Node) -> void:
	if not esta_de_pe():
		return
	_vida -= quanto
	if _vida <= 0:
		quebrar()
		return
	Audio.tocar_som(&"tronco_acerto")
	var fracao: float = float(_vida) / _vida_max
	visual.texture = quadros_dano[0 if fracao > 2.0 / 3.0 else 1 if fracao > 1.0 / 3.0 else 2]
	visual.modulate = Color(2.2, 2.2, 2.2)
	create_tween().tween_property(visual, "modulate", Color.WHITE, PISCADA)


## Quebra em lascas (sem vida, ou no bote da Cuca). O espinheiro vai junto.
func quebrar() -> void:
	if is_queued_for_deletion():
		return
	Audio.tocar_som(&"tronco_quebra")
	var lascas := AnimacaoQuadros.new()
	lascas.quadros = QUADROS_QUEBRA
	lascas.fps = 20.0
	lascas.loop = false
	lascas.apagar_ao_terminar = true
	lascas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lascas.centered = false
	lascas.scale = Vector2(4, 4)
	lascas.offset = -CENTRO_QUEBRA
	lascas.global_position = global_position
	get_parent().add_child(lascas)
	queue_free()


## fracao 0..1 = quanto do tronco já saiu da terra. Mostra só as linhas de cima do desenho, com a
## de baixo na linha do chão (região do Sprite2D).
func _mostrar_altura(fracao: float) -> void:
	var altura_total: int = visual.texture.get_height()
	var linhas: int = roundi(altura_total * fracao)
	visual.visible = linhas > 0
	visual.region_rect = Rect2(0, 0, visual.texture.get_width(), maxi(linhas, 1))
	visual.offset = Vector2(-CENTRO_TRONCO.x, -(linhas - 1))


func _ligar_caixas(espinhos: bool, alvo: bool) -> void:
	for forma in [$Area/CollisionShape2D, $Hurtbox/CollisionShape2D]:
		(forma as CollisionShape2D).set_deferred("disabled", not (espinhos if forma.get_parent() == area else alvo))


# --- Espinheiro (Expert) -----------------------------------------------------

## Para que lado o espinheiro cresce (-1 = esquerda, 1 = direita).
func _lado_espinheiro() -> float:
	return 1.0 if _espinheiro_ate > global_position.x else -1.0


## Comprimento final do trecho (px do jogo), sem a ponta.
func _comprimento_espinheiro() -> float:
	var ponta: float = TEXTURA_PONTA_ESPINHEIRO.get_width() * 4.0
	return maxf(absf(_espinheiro_ate - global_position.x) - INICIO_ESPINHEIRO - ponta, 0.0)


func _montar_espinheiro() -> void:
	_espinheiro = Node2D.new()
	_espinheiro.name = "Espinheiro"
	add_child(_espinheiro)
	move_child(_espinheiro, 0)  # atrás do tronco
	_espinheiro.visible = false
	var lado: float = _lado_espinheiro()
	_trecho = Sprite2D.new()
	_trecho.name = "Trecho"
	_trecho.texture = TEXTURA_ESPINHEIRO
	_trecho.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_trecho.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_trecho.centered = false
	_trecho.region_enabled = true
	_trecho.scale = Vector2(4, 4)
	_trecho.offset = Vector2(0, -TEXTURA_ESPINHEIRO.get_height())
	_espinheiro.add_child(_trecho)
	_ponta = Sprite2D.new()
	_ponta.name = "Ponta"
	_ponta.texture = TEXTURA_PONTA_ESPINHEIRO
	_ponta.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ponta.centered = false
	_ponta.flip_h = lado < 0.0
	_ponta.scale = Vector2(4, 4)
	_ponta.offset = Vector2(0, -TEXTURA_PONTA_ESPINHEIRO.get_height())
	_espinheiro.add_child(_ponta)
	var caixa := Hitbox.new()
	caixa.name = "Area"
	caixa.dano = _golpes
	caixa.collision_layer = 16  # enemy_hitbox
	caixa.collision_mask = 2  # player
	caixa.monitorable = false
	_caixa_espinheiro = RectangleShape2D.new()
	_forma_espinheiro = CollisionShape2D.new()
	_forma_espinheiro.name = "CollisionShape2D"
	_forma_espinheiro.shape = _caixa_espinheiro
	_forma_espinheiro.disabled = true
	caixa.add_child(_forma_espinheiro)
	_espinheiro.add_child(caixa)
	_mostrar_espinheiro(0.0)


func _crescer_espinheiro(delta: float) -> void:
	if _espinheiro_tempo >= _tempo_espinheiro:
		return
	if _espinheiro_tempo == 0.0:
		_espinheiro.visible = true
		_forma_espinheiro.set_deferred("disabled", false)
	_espinheiro_tempo = minf(_espinheiro_tempo + delta, _tempo_espinheiro)
	_mostrar_espinheiro(_espinheiro_tempo / _tempo_espinheiro)


## fracao 0..1 do comprimento final. O trecho perto do tronco fica parado e a ponta vai na frente
## (a região começa no tronco: crescendo para a esquerda ela anda para trás na textura repetida).
func _mostrar_espinheiro(fracao: float) -> void:
	var lado: float = _lado_espinheiro()
	var largura_ponta: float = TEXTURA_PONTA_ESPINHEIRO.get_width() * 4.0
	var colunas: int = floori(_comprimento_espinheiro() * fracao / 4.0)
	var comprimento: float = colunas * 4.0
	var altura: int = TEXTURA_ESPINHEIRO.get_height()
	_trecho.visible = colunas > 0
	if lado > 0.0:
		_trecho.region_rect = Rect2(0, 0, maxi(colunas, 1), altura)
		_trecho.position = Vector2(INICIO_ESPINHEIRO, 0)
		_ponta.position = Vector2(INICIO_ESPINHEIRO + comprimento, 0)
	else:
		_trecho.region_rect = Rect2(-maxi(colunas, 1), 0, maxi(colunas, 1), altura)
		_trecho.position = Vector2(-INICIO_ESPINHEIRO - comprimento, 0)
		_ponta.position = Vector2(-INICIO_ESPINHEIRO - comprimento - largura_ponta, 0)
	var total: float = comprimento + largura_ponta
	_caixa_espinheiro.size = Vector2(total, ALTURA_CAIXA_ESPINHEIRO)
	_forma_espinheiro.position = Vector2(lado * (INICIO_ESPINHEIRO + total / 2.0), -BASE_CAIXA_ESPINHEIRO - ALTURA_CAIXA_ESPINHEIRO / 2.0)
