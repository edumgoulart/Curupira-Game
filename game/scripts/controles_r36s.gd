extends Node

## Ajustes de controle que só valem no R36S (feature tag "r36s", do preset de export R36S).
##
## No console, o gptokeyb transforma cada botão numa tecla do teclado do jogo
## (portmaster/curupira/curupira.gptk). O Godot também enxerga o controle cru do aparelho,
## mas não reconhece esse modelo e lê os botões embaralhados. Por isso, aqui:
## - os eventos de controle saem do Input Map: o jogo só ouve as teclas do gptokeyb,
##   uma fonte só, sem comando dobrado;
## - o direcional e o analógico viram setas, e as setas também andam (no PC só A/D andam);
## - o B vira a tecla do dash (Shift), que também volta nos menus, como o B do controle no PC.
## Cada tecla e botão recebido vai para o log (ports/curupira/log.txt), para conferir
## no aparelho o que chega de cada botão.
##
## No PC (sem a tag "r36s") este script não faz nada.

## Eixos do controle cru já anotados no log como "apertados" (para não lotar o log).
var _eixos_no_log: Dictionary = {}


func _ready() -> void:
	if not OS.has_feature("r36s"):
		set_process_input(false)
		return
	_tirar_eventos_de_controle()
	_adicionar_tecla("move_left", KEY_LEFT)
	_adicionar_tecla("move_right", KEY_RIGHT)
	_adicionar_tecla("ui_cancel", KEY_SHIFT)
	print("[controles_r36s] Input Map ajustado; só teclas do gptokeyb.")


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var tecla: Key = event.physical_keycode if event.physical_keycode else event.keycode
		print("[controles_r36s] tecla ", OS.get_keycode_string(tecla))
	elif event is InputEventJoypadButton and event.pressed:
		print("[controles_r36s] controle cru (ignorado): botão ", event.button_index)
	elif event is InputEventJoypadMotion:
		var apertado: bool = absf(event.axis_value) > 0.5
		if apertado != _eixos_no_log.get(event.axis, false):
			_eixos_no_log[event.axis] = apertado
			if apertado:
				print("[controles_r36s] controle cru (ignorado): eixo ", event.axis, " ", signf(event.axis_value))


func _tirar_eventos_de_controle() -> void:
	for acao: StringName in InputMap.get_actions():
		for evento: InputEvent in InputMap.action_get_events(acao):
			if evento is InputEventJoypadButton or evento is InputEventJoypadMotion:
				InputMap.action_erase_event(acao, evento)


func _adicionar_tecla(acao: String, tecla: Key) -> void:
	var evento := InputEventKey.new()
	evento.physical_keycode = tecla
	InputMap.action_add_event(acao, evento)
