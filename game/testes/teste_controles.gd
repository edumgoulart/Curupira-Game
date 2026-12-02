extends SceneTree
## Teste da troca de controles (headless): o padrão (dash no Shift, trava da mira no L), o desenho
## de cada tecla e botão, a troca com outra ação que usava a tecla, o que fica salvo, o "Restaurar
## padrão" e a tela (Opções > Controles) recebendo uma tecla de verdade. Tira um print se FOTOS
## estiver ligado. Os autoloads só existem depois de compilar: tudo por root.get_node().

var falhas := 0
var frame := 0
var opcoes: Node
var tela: Node
var fotos := OS.get_environment("FOTOS") != ""
var pasta := OS.get_environment("PASTA_FOTOS")


func _ok(cond: bool, txt: String) -> void:
	print(("OK   " if cond else "FALHA ") + txt)
	if not cond:
		falhas += 1


func _tecla(acao: StringName) -> int:
	var e: InputEvent = TrocaControles.principal(acao, false)
	return e.physical_keycode if e is InputEventKey else -1


func _botao(acao: StringName) -> String:
	var e: InputEvent = TrocaControles.principal(acao, true)
	if e is InputEventJoypadButton:
		return "b%d" % e.button_index
	if e is InputEventJoypadMotion:
		return "e%d" % e.axis
	return "-"


func _key(codigo: Key, apertada: bool = true) -> InputEventKey:
	var k := InputEventKey.new()
	k.physical_keycode = codigo
	k.keycode = codigo
	k.pressed = apertada
	return k


func _process(_d: float) -> bool:
	frame += 1
	var cfg: Node = root.get_node("Configuracoes")
	var ctl: Node = root.get_node("Controles")
	if frame == 2:
		cfg.restaurar_controles()
		_ok(_tecla(&"dash") == KEY_SHIFT, "padrão: dash no Shift")
		_ok(_tecla(&"aim_lock") == KEY_L, "padrão: trava da mira no L")
		_ok(_botao(&"dash") == "b1" and _botao(&"aim_lock") == "e4", "padrão no controle: dash no B, trava no L2")
		# todo o teclado comum e todos os botões têm desenho
		var teclas: Array[int] = [KEY_SPACE, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_MENU, KEY_TAB,
			KEY_ESCAPE, KEY_ENTER, KEY_BACKSPACE, KEY_CAPSLOCK, KEY_INSERT, KEY_DELETE, KEY_HOME, KEY_END,
			KEY_PAGEUP, KEY_PAGEDOWN, KEY_NUMLOCK, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_APOSTROPHE,
			KEY_COMMA, KEY_PERIOD, KEY_SLASH, KEY_SEMICOLON, KEY_EQUAL, KEY_MINUS, KEY_BRACKETLEFT,
			KEY_BRACKETRIGHT, KEY_BACKSLASH, KEY_QUOTELEFT, KEY_ASCIITILDE, KEY_ASCIICIRCUM, KEY_LESS,
			199, 180, KEY_KP_ENTER, KEY_KP_ADD, KEY_KP_SUBTRACT, KEY_KP_MULTIPLY, KEY_KP_DIVIDE, KEY_KP_PERIOD]
		for c in range(KEY_A, KEY_Z + 1): teclas.append(c)
		for c in range(KEY_0, KEY_9 + 1): teclas.append(c)
		for c in range(KEY_KP_0, KEY_KP_9 + 1): teclas.append(c)
		for c in range(KEY_F1, KEY_F12 + 1): teclas.append(c)
		var faltam: PackedStringArray = []
		for c in teclas:
			var nome: String = ctl.icone_do_evento(_key(c), "xbox")
			if not ResourceLoader.exists(ctl.PASTA_ICONES + nome + ".png"):
				faltam.append(nome)
		for familia in ["xbox", "playstation", "nintendo", "generico"]:
			for b in range(0, 21):
				var e := InputEventJoypadButton.new()
				e.button_index = b
				var nome: String = ctl.icone_do_evento(e, familia)
				if nome == "" or not ResourceLoader.exists(ctl.PASTA_ICONES + nome + ".png"):
					faltam.append("%s botão %d (%s)" % [familia, b, nome])
			for eixo in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
				var m := InputEventJoypadMotion.new()
				m.axis = eixo
				m.axis_value = 1.0
				if not ResourceLoader.exists(ctl.PASTA_ICONES + ctl.icone_do_evento(m, familia) + ".png"):
					faltam.append("%s eixo %d" % [familia, eixo])
		_ok(faltam.is_empty(), "%d teclas e todos os botões têm desenho (faltam: %s)" % [teclas.size(), ", ".join(faltam)])

		# troca: o ataque básico no L, que era da trava -> a trava fica com o J
		var r: Dictionary = cfg.trocar_controle(&"attack_basic", _key(KEY_L), false)
		_ok(_tecla(&"attack_basic") == KEY_L and _tecla(&"aim_lock") == KEY_J and r.outra == &"aim_lock", "ataque no L: a trava passa para o J (%s)" % r)
		# com um controle ligado no PC as dicas começam no controle: força o teclado para conferir a tecla
		ctl.tipo = ctl.TECLADO
		_ok(ctl.bbcode("{attack_basic}").contains("tecla_l.png"), "a dica do ataque mostra o L")
		# tecla que era só extra: pular na seta ↑ tira a seta de mirar, que continua no W
		r = cfg.trocar_controle(&"jump", _key(KEY_UP), false)
		var mira_tem_seta: bool = false
		for e in InputMap.action_get_events(&"aim_up"):
			if e is InputEventKey and e.physical_keycode == KEY_UP:
				mira_tem_seta = true
		_ok(_tecla(&"jump") == KEY_UP and _tecla(&"aim_up") == KEY_W and not mira_tem_seta, "pular na ↑: mirar fica só no W")
		var pulo_espaco: bool = false
		for e in InputMap.action_get_events(&"jump"):
			if e is InputEventKey and e.physical_keycode == KEY_SPACE:
				pulo_espaco = true
		_ok(not pulo_espaco, "o Espaço saiu do pulo (uma tecla por ação)")
		# controle: dash no L2 -> a trava fica com o B
		var l2 := InputEventJoypadMotion.new()
		l2.axis = JOY_AXIS_TRIGGER_LEFT
		l2.axis_value = 0.9
		_ok(TrocaControles.evento_aceito(l2, true), "gatilho apertado vale como escolha")
		var cima := InputEventJoypadButton.new()
		cima.button_index = JOY_BUTTON_DPAD_UP
		cima.pressed = true
		_ok(not TrocaControles.evento_aceito(cima, true), "o direcional não vale (é das direções)")
		r = cfg.trocar_controle(&"dash", l2, true)
		_ok(_botao(&"dash") == "e4" and _botao(&"aim_lock") == "b1", "dash no L2: a trava passa para o B")
		# o que fica salvo volta depois de reabrir
		var lido := ConfigFile.new()
		_ok(lido.load("user://configuracoes.cfg") == OK and lido.has_section("controles"), "controles salvos no arquivo")
		InputMap.load_from_project_settings()
		cfg.carregar()
		_ok(_tecla(&"attack_basic") == KEY_L and _tecla(&"aim_lock") == KEY_J and _tecla(&"jump") == KEY_UP and _botao(&"dash") == "e4", "lendo de novo, as trocas voltam")
		cfg.restaurar_controles()
		lido = ConfigFile.new()
		lido.load("user://configuracoes.cfg")
		_ok(_tecla(&"dash") == KEY_SHIFT and _tecla(&"jump") == KEY_SPACE and not lido.has_section("controles"), "restaurar padrão volta tudo e limpa o arquivo")

		# a tela: Opções > Controles
		opcoes = load("res://scenes/options_menu.tscn").instantiate()
		root.add_child(opcoes)
	if frame == 4:
		var b: Button = opcoes.find_child("Controles", true, false)
		_ok(b != null, "botão Controles nas Opções")
		b.pressed.emit()
	if frame == 6:
		tela = opcoes.get_node_or_null("TelaControles")
		_ok(tela != null and not opcoes.get_node("Painel").visible, "a tela de controles abre por cima das Opções")
		var bt: Button = tela.find_child("dash_teclado", true, false)
		_ok(bt.icon != null, "o dash mostra o ícone da tecla")
		_ok(tela.find_child("move_left_controle", true, false).disabled, "direções do controle não trocam")
		bt.pressed.emit()
	if frame == 8:
		Input.parse_input_event(_key(KEY_K))   # cai na guarda: ignorado
	if frame == 30:
		Input.parse_input_event(_key(KEY_K))
		Input.parse_input_event(_key(KEY_K, false))
	if frame == 33:
		_ok(_tecla(&"dash") == KEY_K and _tecla(&"attack_special") == KEY_SHIFT, "na tela: dash no K, o especial fica com o Shift")
		var aviso: RichTextLabel = tela.find_child("Aviso", true, false)
		_ok(aviso.text.contains("Especial ficou com"), "a tela conta a troca: %s" % aviso.text)
		if fotos:
			root.get_texture().get_image().save_png("%s/controles.png" % pasta)
		# escolher e cancelar com Esc
		tela.find_child("jump_teclado", true, false).pressed.emit()
	if frame == 50:
		Input.parse_input_event(_key(KEY_ESCAPE))
	if frame == 53:
		_ok(_tecla(&"jump") == KEY_SPACE and tela.get("_ouvindo") == &"", "Esc cancela sem trocar")
		var ev := InputEventAction.new()
		ev.action = &"ui_cancel"
		ev.pressed = true
		Input.parse_input_event(ev)
	if frame == 56:
		_ok(not is_instance_valid(tela) and opcoes.get_node("Painel").visible, "B / Esc fecha e volta para as Opções")
		root.get_node("Configuracoes").restaurar_controles()
		print("FALHAS: ", falhas)
		quit(1 if falhas else 0)
	return false
