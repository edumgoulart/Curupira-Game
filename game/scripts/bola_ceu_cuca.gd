class_name BolaCeuCuca
extends Hitbox
## Bola do céu (ataque "ceu" da Cuca, pedido do Eduardo). Aparece numa ponta do alto da arena,
## pisca crescendo parada (aviso) e depois vem na direção do Curupira:
##   - de lado ela anda no máximo velocidade_lado, e descendo no máximo velocidade_queda;
##   - longe dele, desce mais devagar, para vir em linha reta até ele (sai da ponta e chega na
##     diagonal). Mas nunca menos que fracao_queda_minima da queda: se ele fugir, ela não fica
##     parada no ar e acaba caindo no chão;
##   - como de lado ela é mais lenta que a corrida do Curupira, andando dá para fugir;
##   - nunca sobe. Passou da altura dele, só cai;
##   - estoura no chão, no Curupira ou depois de levar `vida` de dano de tiro (a Hurtbox filha
##     fica no layer enemy, como o coração do Boto). Estourar a bola não carrega o especial (só
##     acerto no chefe carrega).
## Layer enemy_hitbox; mask player (hurtbox do Curupira) + world (chão).
## Desenho: feitico_1..4 (a mesma bola verde do feitiço) e feitico_estouro_1..6.

const CENA_ESTOURO: PackedScene = preload("res://scenes/feitico_estouro_cuca.tscn")
## Duração da piscada branca quando leva um tiro (s). Só visual.
const PISCADA: float = 0.08

enum Estado { BRILHO, CAINDO }

## Quem cria (a Cuca) preenche antes de pôr na cena.
var brilho: float = 0.6
var velocidade_queda: float = 525.0
var velocidade_lado: float = 375.0
var fracao_queda_minima: float = 0.5
var vida: int = 12
## Quem ela persegue. Sem alvo, cai reto.
var alvo: Node2D

var estado: Estado = Estado.BRILHO
var _tempo: float = 0.0

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var visual: Sprite2D = $Visual
@onready var forma: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	super._ready()
	add_to_group("ataques_chefe")
	hurtbox.carrega_especial = false
	hurtbox.golpe_recebido.connect(_levar_tiro)
	acertou.connect(func(_alvo: Area2D) -> void: estourar())
	body_entered.connect(func(corpo: Node2D) -> void:
		if estado == Estado.CAINDO and Hitbox.e_mundo(corpo):
			estourar())
	# Durante o brilho ela ainda não machuca (dá para atirar nela, mas não encostar).
	forma.set_deferred("disabled", true)
	visual.scale = Vector2.ZERO


func _physics_process(delta: float) -> void:
	_tempo += delta
	match estado:
		Estado.BRILHO:
			# cresce no começo e pisca cada vez mais rápido até sair
			var u: float = clampf(_tempo / maxf(brilho, 0.01), 0.0, 1.0)
			var tamanho: float = 4.0 * minf(u * 3.0, 1.0)
			visual.scale = Vector2(tamanho, tamanho)
			var piscadas: float = lerpf(4.0, 14.0, u)
			visual.modulate = Color(1.8, 1.8, 1.8) if fmod(_tempo * piscadas, 1.0) < 0.5 else Color.WHITE
			if _tempo >= brilho:
				estado = Estado.CAINDO
				visual.scale = Vector2(4, 4)
				visual.modulate = Color.WHITE
				forma.set_deferred("disabled", false)
		Estado.CAINDO:
			global_position += _velocidade() * delta


## Para onde ela vai agora: de lado atrás dele e descendo no ritmo de chegar junto.
func _velocidade() -> Vector2:
	if not is_instance_valid(alvo):
		return Vector2(0.0, velocidade_queda)
	# A origem do Curupira já fica no meio do corpo (96 px acima do chão): mira ali.
	var mira: Vector2 = alvo.global_position
	var dx: float = mira.x - global_position.x
	var dy: float = mira.y - global_position.y
	var vx: float = clampf(dx * 8.0, -velocidade_lado, velocidade_lado)
	var vy: float = velocidade_queda
	if dy > 0.0 and absf(dx) > 1.0:
		# o que falta descer, no tempo que ela leva para chegar de lado
		vy = clampf(velocidade_lado * dy / absf(dx), velocidade_queda * fracao_queda_minima, velocidade_queda)
	return Vector2(vx, vy)


func _levar_tiro(quanto: int, _de: Node) -> void:
	vida -= quanto
	if vida <= 0:
		estourar()
		return
	visual.modulate = Color(2.2, 2.2, 2.2)
	create_tween().tween_property(visual, "modulate", Color.WHITE, PISCADA)


func estourar() -> void:
	if is_queued_for_deletion():
		return
	Audio.tocar_som(&"cuca_bola_estoura")
	var efeito: Node2D = CENA_ESTOURO.instantiate()
	efeito.global_position = global_position
	get_parent().add_child.call_deferred(efeito)
	queue_free()
