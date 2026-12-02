extends SceneTree
## Teste das opções (headless): os volumes mudam os barramentos de áudio e ficam salvos, o modo de
## teste (só rodando pelo Godot) libera a Máquina e os ataques, e desligado o jogo volta ao normal.
## Depois abre as Opções por cima das duas pausas (luta e mapa) e fecha com B.
## Os autoloads só existem depois de compilar este script: tudo por root.get_node().

var falhas := 0
var frame := 0
var tela: Node
var pausa: Node


func _ok(cond: bool, txt: String) -> void:
	print(("OK   " if cond else "FALHA ") + txt)
	if not cond:
		falhas += 1


func _process(_d: float) -> bool:
	frame += 1
	var cfg: Node = root.get_node("Configuracoes")
	var gs: Node = root.get_node("GameState")
	if frame == 2:
		gs.concluidas.assign([])
		_ok(AudioServer.get_bus_index(&"Musica") >= 0 and AudioServer.get_bus_index(&"Efeitos") >= 0, "barramentos Musica e Efeitos existem")
		tela = load("res://scenes/options_menu.tscn").instantiate()
		root.add_child(tela)
	if frame == 4:
		var musica: HSlider = tela.get_node("%VolumeMusica")
		musica.value = 30
		var i: int = AudioServer.get_bus_index(&"Musica")
		_ok(cfg.volume("musica") == 30 and absf(AudioServer.get_bus_volume_db(i) - linear_to_db(0.3 * 0.3)) < 0.01, "slider da música muda o barramento (%.1f dB)" % AudioServer.get_bus_volume_db(i))
		_ok(tela.get_node("%ValorMusica").text == "30%", "valor da música na tela: %s" % tela.get_node("%ValorMusica").text)
		var efeitos: HSlider = tela.get_node("%VolumeEfeitos")
		efeitos.value = 0
		_ok(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Efeitos")), "efeitos em 0 ficam mudos")
		var lido := ConfigFile.new()
		_ok(lido.load("user://configuracoes.cfg") == OK and int(lido.get_value("volume", "musica", -1)) == 30, "volume salvo no arquivo")
		_ok(cfg.modo_teste_disponivel() and tela.get_node("%Teste").visible, "modo de teste aparece rodando pelo Godot")
		var botao: CheckButton = tela.get_node("%ModoTeste")
		botao.button_pressed = false
		_ok(not gs.boss_liberado() and not gs.liberado("fase1"), "desligado: Máquina e ataques ganhos trancados")
		botao.button_pressed = true
		_ok(cfg.modo_teste() and gs.boss_liberado() and gs.liberado("fase1"), "ligado: Máquina e ataques liberados")
		botao.button_pressed = false
		_ok(not gs.boss_liberado(), "desligado de novo: volta ao normal")
		var tela_cheia: CheckButton = tela.get_node("%TelaCheia")
		_ok(tela_cheia.visible and tela_cheia.button_pressed, "tela cheia aparece e começa ligada")
		tela_cheia.button_pressed = false
		var lido2 := ConfigFile.new()
		_ok(not cfg.tela_cheia() and lido2.load("user://configuracoes.cfg") == OK and lido2.get_value("tela", "tela_cheia", true) == false, "desligar a tela cheia fica salvo")
		tela_cheia.button_pressed = true
		cfg.mudar_volume("efeitos", 80)
		cfg.mudar_volume("musica", 80)
		tela.queue_free()
	# as Opções também abrem por cima da pausa da luta e da do mapa
	for k in 2:
		var cena: String = ["res://scenes/menu_pausa.tscn", "res://scenes/pausa_mapa.tscn"][k]
		var f0: int = 6 + k * 10
		if frame == f0:
			pausa = load(cena).instantiate()
			root.add_child(pausa)
		if frame == f0 + 1:
			pausa.abrir()
			pausa.get_node("%Opcoes").pressed.emit()
		if frame == f0 + 3:
			var op: Node = pausa.get_node_or_null("Options")
			_ok(op != null and op.visible and not pausa.get_node("%Painel").visible and paused, "%s: Opções abre por cima, com o jogo pausado" % cena.get_file())
			_ok(op != null and not op.get_node("Fundo").visible, "%s: sem o fundo animado do menu" % cena.get_file())
			if op:
				op.get_node("%VolumeGeral").value = 60
			_ok(cfg.volume("geral") == 60, "%s: o volume muda por ali" % cena.get_file())
			for apertado in [true, false]:
				var ev := InputEventAction.new()
				ev.action = "ui_cancel"
				ev.pressed = apertado
				Input.parse_input_event(ev)
		if frame == f0 + 6:
			_ok(pausa.get_node_or_null("Options") == null and pausa.get_node("%Painel").visible and pausa.visible and paused, "%s: B fecha as Opções e volta para a pausa" % cena.get_file())
			cfg.mudar_volume("geral", 80)
			pausa.fechar()
			pausa.queue_free()
	if frame == 30:
		print("FALHAS: ", falhas)
		quit(1 if falhas else 0)
	return false
