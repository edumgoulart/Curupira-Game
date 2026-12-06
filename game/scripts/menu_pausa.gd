extends CanvasLayer
## Menu de pausa da luta. Esc / Start abre e fecha.
## Pausar = get_tree().paused: tudo com process_mode "herdar" para (Curupira, chefe,
## projéteis, timers). Este nó usa process_mode "sempre" para continuar ouvindo o
## controle e os botões enquanto o resto está parado.
## Embaixo, a faixa com o botão de cada ação (faixa_controles.tscn), que antes ficava no menu inicial.

## Fora da luta, o jogo volta para o mapa do mundo (antes era a tela de seleção de fase).
const CENA_SELECAO: String = "res://scenes/mapa.tscn"

@onready var continuar: Button = %Continuar


func _ready() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if _opcoes:
		return   # as Opções abertas cuidam do Esc / Start
	if visible:
		fechar()
	elif not get_tree().paused:
		# Se o jogo já está pausado por outra tela (ex.: derrota), não abre por cima.
		abrir()
	get_viewport().set_input_as_handled()


func abrir() -> void:
	get_tree().paused = true
	visible = true
	continuar.grab_focus()


func fechar() -> void:
	visible = false
	get_tree().paused = false


func _on_continuar_pressed() -> void:
	fechar()


func _on_tentar_de_novo_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_selecao_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(CENA_SELECAO)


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
