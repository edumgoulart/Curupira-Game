class_name TroncoCuca
extends Node2D
## Tronco com espinhos (ataque "troncos" da Cuca, pedido do Arthur). A origem fica no chão.
##   1. aviso: a terra racha brilhando verde onde ele vai sair (Racha);
##   2. sobe: rasga a terra (Terra) e vai aparecendo de baixo para cima. Machuca desde aí;
##   3. de pé: mais alto que o pulo do Curupira. Os espinhos machucam (Area) e o tiro não passa
##      (Hurtbox): cada tiro tira vida e o desenho vai trincando (3 quadros de dano);
##   4. sem vida, quebra em lascas. Se a Cuca fizer o ataque de novo, os antigos afundam.
## Some também na troca de fase e na derrota da Cuca (grupo "ataques_chefe").
## Acertar o tronco não carrega o especial (só acerto no chefe carrega, como o coração do Boto).
##
## Desenhos (gerador, troncoCucaPx em chefes_px.js): tronco_1..3 (estados de dano),
## tronco_racha_*, tronco_terra_* e tronco_quebra_* em assets/pixel/cuca/efeitos/.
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
	visual.texture = quadros_dano[0]
	visual.region_enabled = true
	_mostrar_altura(0.0)


func _physics_process(delta: float) -> void:
	_tempo += delta
	match estado:
		Estado.AVISO:
			if _tempo >= _aviso:
				_comecar_subida()
		Estado.SUBINDO:
			_mostrar_altura(clampf(_tempo / _subida, 0.0, 1.0))
			if _tempo >= _subida:
				estado = Estado.DE_PE
				_ligar_caixas(true, true)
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


func esta_de_pe() -> bool:
	return estado == Estado.SUBINDO or estado == Estado.DE_PE


func _comecar_subida() -> void:
	estado = Estado.SUBINDO
	_tempo = 0.0
	racha.visible = false
	terra.visible = true
	terra.set_process(true)
	# os espinhos machucam desde o começo da subida (a racha avisou onde)
	_ligar_caixas(true, false)


func _levar_tiro(quanto: int, _de: Node) -> void:
	if not esta_de_pe():
		return
	_vida -= quanto
	if _vida <= 0:
		_quebrar()
		return
	Audio.tocar_som(&"tronco_acerto")
	var fracao: float = float(_vida) / _vida_max
	visual.texture = quadros_dano[0 if fracao > 2.0 / 3.0 else 1 if fracao > 1.0 / 3.0 else 2]
	visual.modulate = Color(2.2, 2.2, 2.2)
	create_tween().tween_property(visual, "modulate", Color.WHITE, PISCADA)


func _quebrar() -> void:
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
