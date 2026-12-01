extends Control
## Trilha do progresso na carta de derrota: uma linha de tinta até o chip do chefe, na ponta
## direita, com um entalhe onde a luta muda de fase (só quando muda: Chefe.limiares_fase()).
## O Curupira (filho "Corredor") corre do começo até onde o jogador chegou (fração da vida que o chefe perdeu).
## Só desenha; quem chama mostrar() é a tela de derrota.

const PIXEL: float = 4.0

@export var cor_tinta: Color = Color("4a3628")
@export var cor_caminho: Color = Color("c81e14")
## Tempo do Curupira correndo até o ponto onde parou (s).
@export var duracao_corrida: float = 1.2

## Fração da vida do chefe já tirada (0 = nem encostou, 1 = venceu).
var progresso: float = 0.0
## Onde cada fase começa, em fração da vida que sobra (Chefe.limiares_fase()).
var limiares: PackedFloat32Array = PackedFloat32Array()
var _andou: float = 0.0

@onready var corredor: AnimatedSprite2D = $Corredor
@onready var chip: TextureRect = $Chip


func mostrar(novo_progresso: float, novos_limiares: PackedFloat32Array) -> void:
	progresso = clampf(novo_progresso, 0.0, 1.0)
	limiares = novos_limiares
	_andou = 0.0
	corredor.play(&"andar_lado")
	var tween: Tween = create_tween()
	tween.tween_property(self, "_andou", progresso, duracao_corrida * maxf(progresso, 0.15)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void: corredor.play(&"parado_lado"))


func _fim_x() -> float:
	return chip.position.x - PIXEL * 2.0


## Altura da linha: 8 pixels da arte acima do fundo (o Curupira fica em cima dela).
func _linha_y() -> float:
	return size.y - PIXEL * 8.0


func _process(_delta: float) -> void:
	# os pés pisam 2 pixels abaixo do topo da linha, como no desenho
	corredor.position = Vector2(snappedf(_fim_x() * _andou, PIXEL), _linha_y() + PIXEL * 2.0)
	queue_redraw()


func _draw() -> void:
	var y: float = _linha_y()
	var fim: float = _fim_x()
	var feito: float = snappedf(fim * _andou, PIXEL)
	# trilha de 2 pixels: tinta no que falta, vermelho no caminho feito
	draw_rect(Rect2(0, y, fim, PIXEL * 2.0), cor_tinta)
	draw_rect(Rect2(0, y, feito, PIXEL * 2.0), cor_caminho)
	# risco do começo e um entalhe só onde a luta troca de fase (a Mula não tem nenhum)
	draw_rect(Rect2(0, y - PIXEL * 3.0, PIXEL, PIXEL * 8.0), cor_tinta)
	for limiar in limiares:
		var lx: float = snappedf(fim * (1.0 - limiar), PIXEL)
		draw_rect(Rect2(lx, y - PIXEL * 3.0, PIXEL, PIXEL * 8.0), cor_tinta)
