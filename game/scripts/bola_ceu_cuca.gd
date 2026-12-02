class_name BolaCeuCuca
extends Hitbox
## Bola do céu (ataque "ceu" da Cuca, pedido do Eduardo). Aparece no alto da tela em cima do
## Curupira, pisca crescendo (aviso) e cai atrás dele:
##   - já no brilho ela vai atrás dele pelo alto; depois desce sempre na mesma velocidade e nunca
##     sobe;
##   - corre de lado atrás do Curupira, mas com um limite (velocidade_lado). Como o limite é
##     maior que a corrida do Curupira, andando ela alcança;
##   - se, com ela já perto (menos de distancia_perder acima dele), ele dispara mais rápido do
##     que ela acompanha (o dash), ela perde o Curupira e cai reto até o chão. Dash cedo demais,
##     com ela ainda lá no alto, não adianta: ela continua atrás dele;
##   - estoura no chão, no Curupira ou com um tiro (a Hurtbox filha fica no layer enemy, como o
##     coração do Boto). Estourar a bola não carrega o especial (só acerto no chefe carrega).
## Layer enemy_hitbox; mask player (hurtbox do Curupira) + world (chão).
## Desenho: feitico_1..4 (a mesma bola verde do feitiço) e feitico_estouro_1..6.

const CENA_ESTOURO: PackedScene = preload("res://scenes/feitico_estouro_cuca.tscn")

enum Estado { BRILHO, CAINDO }

## Quem cria (a Cuca) preenche antes de pôr na cena.
var brilho: float = 0.6
var velocidade_queda: float = 700.0
var velocidade_lado: float = 750.0
var distancia_perder: float = 350.0
## Quem ela persegue. Sem alvo, cai reto.
var alvo: Node2D
## true depois que perdeu o Curupira (ele deu dash com ela perto): cai reto.
var perdeu: bool = false

var estado: Estado = Estado.BRILHO
var _tempo: float = 0.0

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var visual: Sprite2D = $Visual
@onready var forma: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	super._ready()
	add_to_group("ataques_chefe")
	hurtbox.carrega_especial = false
	hurtbox.golpe_recebido.connect(func(_quanto: int, _de: Node) -> void: estourar())
	acertou.connect(func(_alvo: Area2D) -> void: estourar())
	body_entered.connect(func(corpo: Node2D) -> void:
		if estado == Estado.CAINDO and Hitbox.e_mundo(corpo):
			estourar())
	# Durante o brilho ela ainda não machuca (dá para atirar nela, mas não encostar).
	forma.set_deferred("disabled", true)
	visual.scale = Vector2.ZERO


func _physics_process(delta: float) -> void:
	_tempo += delta
	_seguir(delta)
	match estado:
		Estado.BRILHO:
			# cresce no começo e pisca cada vez mais rápido até cair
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
			global_position.y += velocidade_queda * delta


## Corre de lado atrás do alvo, no máximo velocidade_lado. Perde ele se, com ela perto, ele
## andar de lado mais rápido do que ela consegue acompanhar (o dash).
func _seguir(delta: float) -> void:
	if perdeu or not is_instance_valid(alvo):
		return
	var rapido: bool = "velocity" in alvo and absf(alvo.velocity.x) > velocidade_lado
	if estado == Estado.CAINDO and rapido and alvo.global_position.y - global_position.y < distancia_perder:
		perdeu = true
		return
	global_position.x = move_toward(global_position.x, alvo.global_position.x, velocidade_lado * delta)


func estourar() -> void:
	if is_queued_for_deletion():
		return
	Audio.tocar_som(&"cuca_bola_estoura")
	var efeito: Node2D = CENA_ESTOURO.instantiate()
	efeito.global_position = global_position
	get_parent().add_child.call_deferred(efeito)
	queue_free()
