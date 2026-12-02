class_name DroneMaquina
extends Node2D
## Drone-míssil da Máquina (segunda vida). Sai de um alçapão do teto:
##   1. aviso: fica parado logo abaixo do alçapão, com a lente piscando rápido;
##   2. sai na direção de onde o Curupira está e vai corrigindo a direção devagar (uma seguida
##      leve: dá para driblar com um passo ou um dash em cima da hora);
##   3. explode ao encostar no Curupira, no chão ou na parede (1 golpe) e some.
## O drone é só visual; quem machuca é a área "Explosao" (Hitbox, layer enemy_hitbox). O "Sensor"
## (mask player) só percebe que encostou na hurtbox do Curupira. Com o dash a hurtbox desliga e o
## drone passa direto. O tiro do Curupira não derruba o drone (combinado com o Eduardo).
## Números no maquina.tres (grupo "Drones").

signal explodiu

## Quanto tempo a área da explosão machuca (s). Só o instante da explosão (como a bomba).
const DURACAO_EXPLOSAO: float = 0.15
## Sem acertar nada, explode sozinho depois deste tempo voando (s). Só segurança.
const TEMPO_MAXIMO: float = 6.0
## Inclinação máxima do desenho pela velocidade de lado (rad). Só visual.
const INCLINACAO: float = 0.4
## Explode um pouco antes do chão, para a explosão não ficar enterrada (px).
const FOLGA_CHAO: float = 10.0

## Explosão em pixel art criada no lugar. Só visual.
@export var cena_explosao: PackedScene
## Desenho voando (hélice girando) e no aviso (lente piscando rápido).
@export var quadros_voando: Array[Texture2D] = []
@export var quadros_aviso: Array[Texture2D] = []

var _alvo: Node2D
var _chao_y: float = 340.0
var _aviso: float = 0.5
var _velocidade: float = 550.0
var _curva: float = 70.0
var _raio: float = 80.0
var _golpes: int = 1
var _direcao: Vector2 = Vector2.DOWN
var _tempo: float = 0.0
var _saiu: bool = false
var _explodiu: bool = false

@onready var visual: AnimacaoQuadros = $Visual
@onready var sensor: Area2D = $Sensor
@onready var explosao: Hitbox = $Explosao
@onready var forma: CollisionShape2D = $Explosao/CollisionShape2D


## Quem cria chama antes de pôr na cena. chao_y: altura do chão no mundo.
func configurar(dados: MaquinaData, alvo: Node2D, chao_y: float) -> void:
	_alvo = alvo
	_chao_y = chao_y
	_aviso = dados.aviso_drone
	_velocidade = dados.velocidade_drone
	_curva = dados.curva_drone
	_raio = dados.raio_explosao_drone
	_golpes = dados.golpes_drone


func _ready() -> void:
	add_to_group("ataques_chefe")
	explosao.dano = _golpes
	(forma.shape as CircleShape2D).radius = _raio
	forma.disabled = true
	sensor.monitoring = false  # só percebe o Curupira depois de sair
	sensor.area_entered.connect(_ao_encostar)
	visual.trocar_quadros(quadros_aviso)


func _physics_process(delta: float) -> void:
	_tempo += delta
	if _explodiu:
		if _tempo > DURACAO_EXPLOSAO:
			queue_free()
		return
	if not _saiu:
		if _tempo >= _aviso:
			_sair()
		return
	# Vira para o Curupira, no máximo "curva" graus por segundo.
	var desejado: float = (_pos_alvo() - global_position).angle()
	var diferenca: float = wrapf(desejado - _direcao.angle(), -PI, PI)
	var maximo: float = deg_to_rad(_curva) * delta
	_direcao = _direcao.rotated(clampf(diferenca, -maximo, maximo))
	global_position += _direcao * _velocidade * delta
	visual.rotation = clampf(_direcao.x, -1.0, 1.0) * INCLINACAO
	var na_parede: bool = absf(global_position.x) >= Chefe.ARENA_MEIA_LARGURA
	if global_position.y >= _chao_y - FOLGA_CHAO or na_parede or _tempo > TEMPO_MAXIMO:
		_explodir()


func _pos_alvo() -> Vector2:
	return _alvo.global_position if is_instance_valid(_alvo) else global_position + Vector2.DOWN * 100.0


func _sair() -> void:
	_saiu = true
	_tempo = 0.0
	_direcao = (_pos_alvo() - global_position).normalized()
	visual.trocar_quadros(quadros_voando)
	sensor.set_deferred("monitoring", true)
	Audio.tocar_som(&"maq_bomba_cai")


func _ao_encostar(area: Area2D) -> void:
	if area is Hurtbox:
		_explodir.call_deferred()


func _explodir() -> void:
	if _explodiu:
		return
	_explodiu = true
	_tempo = 0.0
	Audio.tocar_som(&"maq_explosao")
	visual.visible = false
	sensor.set_deferred("monitoring", false)
	if cena_explosao:
		var efeito: Node2D = cena_explosao.instantiate()
		efeito.global_position = global_position
		# A explosão da bomba tem raio 180; esta é menor.
		efeito.scale *= clampf(_raio / 180.0 * 1.6, 0.4, 1.0)
		get_parent().add_child.call_deferred(efeito)
	# Ligar a forma (e não monitorable) faz detectar quem já está na área.
	forma.set_deferred("disabled", false)
	explodiu.emit()
