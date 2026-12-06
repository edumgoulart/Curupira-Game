class_name FundoMenu
extends Control
## Fundo dos menus (menu inicial, Opções, Créditos): a mata animada do gerador (FundoArena).
## O projeto usa stretch "expand": numa tela que não é 16:9 (janela, monitor 16:10, ultrawide) a
## área visível fica mais larga ou mais alta que 1920×1080. Por isso o desenho é ampliado até
## cobrir a tela toda (como "cover" em CSS), centrado, em vez de ficar parado e deixar uma faixa
## vazia num lado. Quem põe coisas em cima do desenho (o Curupira do menu) usa ponto_na_tela().

## Tamanho do desenho na tela sem ampliar (480×270 da arte × 4).
const TAMANHO_BASE := Vector2(1920.0, 1080.0)

## Avisa quando o desenho muda de tamanho ou de lugar.
signal ajustou

@onready var _floresta: Node2D = $Floresta
@onready var _vagalumes: CPUParticles2D = $Vagalumes

var escala: float = 1.0


func _ready() -> void:
	resized.connect(_ajustar)
	_ajustar()


## Onde fica na tela um ponto do desenho, em pixels da arte (0..480, 0..270).
func ponto_na_tela(arte: Vector2) -> Vector2:
	return position + size / 2.0 + (arte * 4.0 - TAMANHO_BASE / 2.0) * escala


func _ajustar() -> void:
	escala = maxf(size.x / TAMANHO_BASE.x, size.y / TAMANHO_BASE.y)
	_floresta.position = size / 2.0
	_floresta.scale = Vector2.ONE * escala
	_vagalumes.position = Vector2(size.x / 2.0, size.y * 0.6)
	_vagalumes.emission_rect_extents = Vector2(size.x * 0.47, size.y * 0.24)
	ajustou.emit()
