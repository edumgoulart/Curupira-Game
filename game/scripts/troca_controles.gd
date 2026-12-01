class_name TrocaControles
extends RefCounted
## Troca das teclas e dos botões de cada ação (tela de Controles, nas Opções). Só mexe no
## InputMap; quem guarda em disco é o autoload Configuracoes (seção "controles" do
## configuracoes.cfg) e quem desenha a tela é o tela_controles.gd.
##
## Cada ação tem uma tecla PRINCIPAL e um botão PRINCIPAL (o primeiro do tipo na lista de eventos
## da ação), que é o que a tela mostra e troca. Algumas ações têm extras que não aparecem: as setas
## em "mirar para cima" e "abaixar", e o analógico nas direções do controle.
##
## Conflito: se a tecla escolhida já é a principal de outra ação, as duas trocam (a outra fica com
## a tecla antiga desta). Se era só um extra da outra, ela só perde o extra. Assim nenhuma ação
## fica sem tecla e nenhuma tecla faz duas coisas.
##
## No controle, as direções não trocam (ficam no direcional e no analógico), e por isso o
## direcional também não pode ser escolhido para as outras ações. Os gatilhos (L2/R2) valem.

## Ações que a pessoa pode trocar, na ordem da tela.
const ACOES: Array[StringName] = [
	&"move_left", &"move_right", &"aim_up", &"crouch", &"jump",
	&"attack_basic", &"attack_special", &"dash", &"aim_lock", &"pause",
]
## Nome de cada ação na tela.
const NOMES: Dictionary = {
	&"move_left": "Andar para a esquerda", &"move_right": "Andar para a direita",
	&"aim_up": "Mirar para cima", &"crouch": "Abaixar", &"jump": "Pular",
	&"attack_basic": "Ataque básico", &"attack_special": "Especial", &"dash": "Dash",
	&"aim_lock": "Travar a mira", &"pause": "Pausa",
}
## Ações que no controle ficam fixas no direcional e no analógico.
const SO_TECLADO: Array[StringName] = [&"move_left", &"move_right", &"aim_up", &"crouch"]
## Botões do direcional (reservados para as direções).
const DIRECIONAL: Array[int] = [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
## Gatilhos, que chegam como eixo e não como botão.
const GATILHOS: Array[int] = [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]
## Quanto o gatilho precisa afundar para contar como escolhido.
const GATILHO_ESCOLHA: float = 0.6


## Tecla (controle = false) ou botão (controle = true) principal da ação. null se não tem.
static func principal(acao: StringName, controle: bool) -> InputEvent:
	for e in InputMap.action_get_events(acao):
		if _e_do_tipo(e, controle):
			return e
	# direções no controle: o direcional (para mostrar o ícone)
	if controle:
		for e in InputMap.action_get_events(acao):
			if e is InputEventJoypadButton:
				return e
	return null


## O evento serve para escolher na coluna do teclado / do controle?
static func evento_aceito(e: InputEvent, controle: bool) -> bool:
	if not e.is_pressed() or e.is_echo():
		return false
	if controle:
		if e is InputEventJoypadButton:
			return not e.button_index in DIRECIONAL
		if e is InputEventJoypadMotion:
			return e.axis in GATILHOS and e.axis_value > GATILHO_ESCOLHA
		return false
	return e is InputEventKey and _codigo(e) != KEY_NONE


## Troca a tecla / o botão principal da ação pelo evento. Devolve o que aconteceu com a outra ação,
## se tinha uma usando: {"outra": ação ou &"", "recebeu": evento antigo que ela ganhou ou null}.
static func trocar(acao: StringName, evento: InputEvent, controle: bool) -> Dictionary:
	var novo: InputEvent = limpo(evento)
	var antigo: InputEvent = principal(acao, controle)
	var resultado: Dictionary = {"outra": &"", "recebeu": null}
	if antigo != null and iguais(antigo, novo):
		return resultado
	for outra: StringName in ACOES:
		if outra == acao:
			continue
		var lista: Array[InputEvent] = InputMap.action_get_events(outra)
		var mudou: bool = false
		for i in range(lista.size() - 1, -1, -1):
			if not iguais(lista[i], novo):
				continue
			var era_principal: bool = iguais(principal(outra, controle), novo)
			if era_principal and antigo != null and not _tem(lista, antigo):
				lista[i] = antigo
				resultado = {"outra": outra, "recebeu": antigo}
			else:
				lista.remove_at(i)
				if resultado.outra == &"":
					resultado = {"outra": outra, "recebeu": null}
			mudou = true
		if mudou:
			_regravar(outra, lista)
	var minha: Array[InputEvent] = InputMap.action_get_events(acao)
	for i in range(minha.size() - 1, -1, -1):
		if iguais(minha[i], novo):
			minha.remove_at(i)
	var lugar: int = -1
	for i in minha.size():
		if lugar < 0 and iguais(minha[i], antigo):
			lugar = i
	if lugar >= 0:
		minha[lugar] = novo
	else:
		minha.insert(0, novo)
	_regravar(acao, minha)
	return resultado


## Volta todas as ações para o que está no project.godot.
static func restaurar() -> void:
	InputMap.load_from_project_settings()


## As ações que estão diferentes do project.godot, em texto ("k:76", "b:1", "e:4:1"), para salvar.
static func exportar() -> Dictionary:
	var saida: Dictionary = {}
	for acao: StringName in ACOES:
		var agora: PackedStringArray = _codificar_lista(InputMap.action_get_events(acao))
		if agora != _codificar_lista(_padrao(acao)):
			saida[String(acao)] = agora
	return saida


## Aplica o que foi salvo por exportar(). Ignora ação desconhecida ou lista que não dá para ler.
static func aplicar(dados: Dictionary) -> void:
	for nome: String in dados:
		var acao := StringName(nome)
		if not (acao in ACOES) or not (dados[nome] is PackedStringArray or dados[nome] is Array):
			continue
		var lista: Array[InputEvent] = []
		for codigo in dados[nome]:
			var e: InputEvent = _decodificar(str(codigo))
			if e != null:
				lista.append(e)
		if not lista.is_empty():
			_regravar(acao, lista)


## Cópia sem o aparelho nem o estado (vale para qualquer teclado / controle).
static func limpo(e: InputEvent) -> InputEvent:
	if e is InputEventKey:
		var k := InputEventKey.new()
		k.physical_keycode = _codigo(e)
		return k
	if e is InputEventJoypadButton:
		var b := InputEventJoypadButton.new()
		b.button_index = e.button_index
		b.pressed = true
		return b
	if e is InputEventJoypadMotion:
		var m := InputEventJoypadMotion.new()
		m.axis = e.axis
		m.axis_value = signf(e.axis_value) if e.axis_value != 0.0 else 1.0
		return m
	return e.duplicate()


static func iguais(a: InputEvent, b: InputEvent) -> bool:
	if a == null or b == null:
		return false
	return _codificar(a) != "" and _codificar(a) == _codificar(b)


# --- por dentro ---

static func _e_do_tipo(e: InputEvent, controle: bool) -> bool:
	if not controle:
		return e is InputEventKey
	if e is InputEventJoypadButton:
		return not e.button_index in DIRECIONAL
	return e is InputEventJoypadMotion and e.axis in GATILHOS


## Tecla pela posição no teclado (physical_keycode), como no project.godot.
static func _codigo(k: InputEventKey) -> Key:
	return k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode


static func _tem(lista: Array[InputEvent], e: InputEvent) -> bool:
	for x in lista:
		if iguais(x, e):
			return true
	return false


static func _regravar(acao: StringName, lista: Array[InputEvent]) -> void:
	InputMap.action_erase_events(acao)
	for e in lista:
		InputMap.action_add_event(acao, e)


static func _padrao(acao: StringName) -> Array:
	var d: Variant = ProjectSettings.get_setting("input/" + String(acao))
	return d.get("events", []) if d is Dictionary else []


static func _codificar(e: InputEvent) -> String:
	if e is InputEventKey:
		return "k:%d" % _codigo(e)
	if e is InputEventJoypadButton:
		return "b:%d" % e.button_index
	if e is InputEventJoypadMotion:
		return "e:%d:%d" % [e.axis, 1 if e.axis_value > 0.0 else -1]
	return ""


static func _codificar_lista(lista: Array) -> PackedStringArray:
	var saida: PackedStringArray = []
	for e in lista:
		var c: String = _codificar(e)
		if c != "":
			saida.append(c)
	return saida


static func _decodificar(codigo: String) -> InputEvent:
	var partes: PackedStringArray = codigo.split(":")
	if partes.size() < 2 or not partes[1].is_valid_int():
		return null
	match partes[0]:
		"k":
			var k := InputEventKey.new()
			k.physical_keycode = partes[1].to_int() as Key
			return k
		"b":
			var b := InputEventJoypadButton.new()
			b.button_index = partes[1].to_int() as JoyButton
			b.pressed = true
			return b
		"e":
			if partes.size() < 3 or not partes[2].is_valid_int():
				return null
			var m := InputEventJoypadMotion.new()
			m.axis = partes[1].to_int() as JoyAxis
			m.axis_value = 1.0 if partes[2].to_int() > 0 else -1.0
			return m
	return null
