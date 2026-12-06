class_name RedemoinhoSaci
extends Hitbox
## Redemoinho pequeno do Saci (luta no fim do treino): anda reto na horizontal e some ao sair da
## clareira. O baixo corre no chão (pular); o alto vem no ar (abaixar). Atravessa o Curupira em
## vez de sumir: depois do golpe ele fica piscando e o redemoinho passa por ele.
## A origem é a base do redemoinho (o centro de baixo do desenho).
##
## Desenho: assets/pixel/tutorial/efeitos/<quadros>_1..8.png (gerador, tutorial_px.js), montado
## por código. A caixa de dano (CollisionShape2D da cena) é provisória: ajustar no editor.

## Nome do efeito no efeitos.json do treino: redemoinho_baixo ou redemoinho_alto.
@export var quadros: String = "redemoinho_baixo"

## Velocidade na horizontal (px/s; negativa = para a esquerda). O Saci põe ao jogar.
var velocidade: float = 0.0
## Paredes da clareira (x na cena): passou delas, some.
var limite_esquerda: float = -INF
var limite_direita: float = INF


func _ready() -> void:
	super._ready()
	add_to_group("ataques_chefe")
	var desenho := AnimacaoQuadros.new()
	desenho.name = "Desenho"
	desenho.quadros = AlvoTutorial.quadros_efeito(quadros)
	desenho.fps = AlvoTutorial.fps_efeito(quadros)
	desenho.centered = false
	desenho.offset = -AlvoTutorial.centro_efeito(quadros)
	desenho.scale = Vector2.ONE * FolhaSprites.ESCALA
	desenho.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(desenho)


func _physics_process(delta: float) -> void:
	position.x += velocidade * delta
	if position.x < limite_esquerda or position.x > limite_direita:
		queue_free()
