class_name PausaMapa
extends CanvasLayer
## Pausa do mapa do mundo. Esc / Start (ou B) abre e fecha. Mesmo esquema da pausa da luta:
## get_tree().paused para o mapa, e este nó fica com process_mode "sempre".
## Embaixo, a faixa com o botão de cada ação (faixa_controles.tscn), que antes ficava no menu inicial.

const CENA_MENU: String = "res://scenes/main_menu.tscn"

@onready var continuar: Button = %Continuar


func _ready() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _opcoes:
		return   # as Opções abertas cuidam do B / Esc / Start
	if visible and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		fechar()


func abrir() -> void:
	get_tree().paused = true
	visible = true
	continuar.grab_focus()


func fechar() -> void:
	visible = false
	get_tree().paused = false


func _on_continuar_pressed() -> void:
	fechar()


func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(CENA_MENU)


## Opções (som e modo de teste) por cima da pausa: o painel some enquanto ela está aberta.
const CENA_OPCOES: PackedScene = preload("res://scenes/options_menu.tscn")
var _opcoes: Control = null


func _on_opcoes_pressed() -> void:
	%Painel.visible = false
	%FaixaControles.visible = false
	_opcoes = CENA_OPCOES.instantiate()
	_opcoes.sobreposta = true
	_opcoes.fechou.connect(_opcoes_fechou)
	add_child(_opcoes)


func opcoes_abertas() -> bool:
	return _opcoes != null


func _opcoes_fechou() -> void:
	_opcoes = null
	%Painel.visible = true
	%FaixaControles.visible = true
	%Opcoes.grab_focus()
