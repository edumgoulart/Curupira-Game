class_name FalaMaquina
extends Node2D
## Balão de fala da Máquina (pedido do Eduardo: ela fala "Boa sorte" ao voltar na segunda vida).
## A Máquina põe na cena, ao lado dela, e chama falar(). O texto aparece letra a letra, fica
## "duracao" s depois da última letra e o balão some; aí sai o sinal "terminou".
## Montado por código com o tema dos menus (mesmo balão do Saci no treino), em letra vermelha.

signal terminou

const TEMA: Theme = preload("res://dados/tema_menus.tres")
## Letras por segundo. Só visual.
const LETRAS_POR_SEGUNDO: float = 40.0
const LARGURA: float = 560.0
const COR_TEXTO: Color = Color("ff6a5a")
## Por cima de tudo na arena (não do HUD).
const Z: int = 20

var _painel: PanelContainer
var _texto: Label


func _ready() -> void:
	z_index = Z
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_painel = PanelContainer.new()
	_painel.theme = TEMA
	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var margem := MarginContainer.new()
	for lado in ["left", "right"]:
		margem.add_theme_constant_override("margin_" + lado, 20)
	for lado in ["top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 10)
	_painel.add_child(margem)
	_texto = Label.new()
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size.x = LARGURA - 40.0
	_texto.add_theme_color_override("font_color", COR_TEXTO)
	margem.add_child(_texto)
	add_child(_painel)
	_painel.visible = false


## Mostra o texto (o balão fica centrado na posição deste node) e some sozinho.
func falar(texto: String, duracao: float) -> void:
	_texto.text = texto
	_texto.visible_ratio = 0.0
	_painel.visible = true
	_painel.reset_size()
	_painel.position = -_painel.size / 2.0
	var tempo_letras: float = texto.length() / LETRAS_POR_SEGUNDO
	var tween := create_tween()
	tween.tween_property(_texto, "visible_ratio", 1.0, tempo_letras)
	tween.tween_interval(duracao)
	tween.tween_property(_painel, "modulate:a", 0.0, 0.2)
	tween.tween_callback(func() -> void:
		terminou.emit()
		queue_free())
