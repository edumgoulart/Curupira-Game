extends SceneTree
## Teste do treino do Saci (headless): monta a fase, anda até cumprir a primeira lição, confere
## o redemoinho que traz o Curupira de volta para a garrafa inteira, a dica que volta com a lição,
## quebra garrafas, o garrafão só com o especial, espinho, espinheiro e barranco mandando de volta
## com a vida cheia, e a luta com o Saci: começa, ensina com a tecla, avisa o especial, perder
## recomeça a luta, a placa só libera depois de vencer, e passar dela volta para o mapa, na frente
## do Saci. Tira prints se FOTOS estiver ligado.

var tut: Node
var cur: CharacterBody2D
var gs: Node
# Sem citar as classes pelo nome: no --script elas compilam antes do autoload GameState existir.
var PROJETIL: Script
var frame := 0
var etapa := 0
var marca := 0
var falhas := 0
var viu_ataque := false
var viu_travessia := false
var fotos := OS.get_environment("FOTOS") != ""
var pasta := OS.get_environment("PASTA_FOTOS")


func _initialize() -> void:
	gs = root.get_node("GameState")
	tut = load("res://scenes/tutorial.tscn").instantiate()
	root.add_child(tut)
	current_scene = tut


func _ok(cond: bool, txt: String) -> void:
	print(("OK   " if cond else "FALHA ") + txt)
	if not cond:
		falhas += 1


func _foto(nome: String) -> void:
	if fotos:
		root.get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])


func _x() -> float:
	return cur.position.x / 4.0


func _por_em(x_arte: float) -> void:
	cur.position = Vector2(x_arte * 4.0, tut.dados.chao_y * 4.0 - 96.0)
	cur.velocity = Vector2.ZERO


func _alvo(id: String) -> Node:
	for a in tut.get_node("Alvos").get_children():
		if a.id == id:
			return a
	return null


func _quebrar(id: String) -> void:
	var hb: Node = _alvo(id).get_node("Hurtbox")
	for i in tut.dados_tutorial.golpes_garrafa:
		hb.take_damage(1, cur)


func _licao() -> String:
	return tut.dados.estacoes[tut._estacao].id if tut._estacao >= 0 else ""


func _fala() -> String:
	return tut.saci.texto.modelo if tut.saci.balao.visible else ""


func _process(_d: float) -> bool:
	frame += 1
	if not get_nodes_in_group("ataques_chefe").is_empty():
		if not viu_ataque:
			_foto("tut_redemoinho")
		viu_ataque = true
	if is_instance_valid(tut) and tut._chefe != null and String(tut._chefe.sprite.animation).begins_with("travessia") and not viu_travessia:
		viu_travessia = true
		_foto("tut_travessia")
	if frame == 3:
		PROJETIL = load("res://scripts/projectile_base.gd")
		cur = tut.get_node("Curupira")
		var d: Dictionary = tut.dados
		_ok(not d.is_empty(), "leu o dados.json do treino")
		_ok(tut.get_node("Mundo").get_child_count() == d.solidos.size() + 2 + d.perigos.size(), "sólidos, paredes e perigos montados (%d)" % tut.get_node("Mundo").get_child_count())
		_ok(tut.get_node("Alvos").get_child_count() == d.alvos.size(), "garrafas montadas (%d)" % d.alvos.size())
		_ok(tut.dados_tutorial.estacoes.size() == d.estacoes.size(), "um texto para cada lição")
		for e in d.estacoes:
			_ok(tut._textos.has(e.id), "texto da lição %s" % e.id)
	if frame == 20:
		_ok(cur.is_on_floor(), "Curupira de pé no chão (%s)" % cur.position)
		_ok(tut._estacao == 0, "começou a lição andar")
		_ok(tut.saci.visible, "Saci apareceu")
		_ok(tut.caixa_dica.visible and tut.dica.text != "", "dica no alto: %s" % tut.dica.text)
		_foto("tut_inicio")
		etapa = 1
		marca = frame
		Input.action_press("move_right")
	if etapa == 1:
		if tut._feitas.has("andar") or frame - marca > 300:
			Input.action_release("move_right")
			_ok(tut._feitas.has("andar"), "andou e cumpriu a lição (x = %.0f)" % _x())
			etapa = 2
			marca = frame
	elif etapa == 2 and frame - marca == 10:
		_por_em(760)
		etapa = 3
		marca = frame
	elif etapa == 3 and frame - marca == 90:
		_ok(_licao() == "atirar", "na lição atirar (%s)" % _licao())
		# tenta passar com a garrafa do toco inteira (depois de o Saci chegar e falar)
		_por_em(970)
		etapa = 4
		marca = frame
	elif etapa == 4 and frame - marca == 10:
		_ok(tut._voltando, "o redemoinho pegou o Curupira")
		_ok(_fala() == tut.dados_tutorial.fala_garrafa, "Saci bravo: %s" % _fala())
		_ok(tut.saci.sprite.animation.begins_with("bravo"), "Saci com cara de brava (%s)" % tut.saci.sprite.animation)
		_foto("tut_puxa")
	elif etapa == 4 and frame - marca == 70:
		_ok(not tut._voltando and absf(_x() - 720) < 4, "voltou para a garrafa, x = 720 (x = %.0f)" % _x())
		_ok(_licao() == "atirar", "continua na lição atirar")
		# garrafa do toco: 3 tiros
		var g := _alvo("garrafa_toco")
		var hb: Node = g.get_node("Hurtbox")
		for i in 2:
			hb.take_damage(1, cur)
		_ok(not g.quebrada, "garrafa aguenta 2 tiros")
		hb.take_damage(1, cur)
		_ok(g.quebrada, "garrafa quebra no 3º tiro")
		_ok(tut._feitas.has("atirar"), "lição atirar cumprida")
		_por_em(970)
		etapa = 5
		marca = frame
	elif etapa == 5 and frame - marca == 5:
		_ok(_licao() == "mirar_cima", "passou para mirar_cima")
		_ok(tut.dica.modelo == tut._textos["mirar_cima"].dica, "dica de mirar para cima: %s" % tut.dica.modelo)
		_por_em(760)
		etapa = 6
		marca = frame
	elif etapa == 6 and frame - marca == 5:
		_ok(tut.caixa_dica.visible and tut.dica.modelo == tut._textos["atirar"].dica, "voltando, a dica de atirar aparece de novo: %s" % tut.dica.modelo)
	elif etapa == 6 and frame - marca == 120:
		# o Saci já chegou na lição mirar_cima, fora da câmera: o balão fica preso na borda da tela
		tut.saci.dizer("Fala de teste, longe da câmera.")
	elif etapa == 6 and frame - marca == 122:
		var tela: Rect2 = tut.get_viewport().get_canvas_transform().affine_inverse() * tut.get_viewport().get_visible_rect()
		var balao: Rect2 = tut.saci.balao.get_global_rect()
		# só na horizontal: no headless a altura da tela e do texto não batem com o jogo
		_ok(balao.position.x >= tela.position.x and balao.end.x <= tela.end.x and tut.saci.global_position.x > tela.end.x,
			"balão dentro da tela com o Saci longe (balão x %.0f..%.0f, tela x %.0f..%.0f, Saci x %.0f)" % [balao.position.x, balao.end.x, tela.position.x, tela.end.x, tut.saci.global_position.x])
	elif etapa == 6 and frame - marca == 150:
		_foto("tut_balao_borda")
		_foto("tut_garrafa")
		for id in ["garrafa_cipo", "garrafa_galho", "garrafa_chao", "garrafa_vala"]:
			_quebrar(id)
		# espinhos embaixo do galho (lição travar_mira): volta para o começo da lição
		_por_em(1400)
		etapa = 7
		marca = frame
	elif etapa == 7 and frame - marca == 60:
		_ok(_licao() == "travar_mira", "na lição travar_mira (%s)" % _licao())
		_ok(absf(_x() - 1300) < 20, "espinho mandou de volta para x = 1300 (x = %.0f)" % _x())
		_ok(cur.vida.atual == cur.vida.maximo, "vida cheia de novo (%d)" % cur.vida.atual)
		# espinheiro alto: encostar (sem dash) manda de volta, não deixa passar
		_por_em(1906)
		etapa = 8
		marca = frame
	elif etapa == 8 and frame - marca == 60:
		_ok(_licao() == "dash", "na lição dash (%s)" % _licao())
		_ok(absf(_x() - 1836) < 20, "espinheiro mandou de volta para x = 1836 (x = %.0f)" % _x())
		_ok(cur.vida.atual == cur.vida.maximo, "vida cheia de novo (%d)" % cur.vida.atual)
		# barranco (lição pulo com dash): cai e volta
		_por_em(2130)
		etapa = 9
		marca = frame
	elif etapa == 9 and frame - marca == 90:
		_ok(_licao() == "pulo_dash", "na lição pulo_dash (%s)" % _licao())
		_ok(absf(_x() - 2016) < 20 and cur.position.y < tut.dados.chao_y * 4.0, "caiu no barranco e voltou para x = 2016 (x = %.0f)" % _x())
		_por_em(2480)
		etapa = 10
		marca = frame
	elif etapa == 10 and frame - marca == 30:
		_ok(_licao() == "especial", "na lição do garrafão (%s)" % _licao())
		_ok(cur.carga.esta_cheia(), "o Saci encheu o especial")
		_foto("tut_garrafao")
		# garrafão: tiro comum não quebra, especial quebra
		var g := _alvo("garrafao")
		var hb: Node = g.get_node("Hurtbox")
		var comum: Node = PROJETIL.new()
		for i in 6:
			hb.take_damage(1, comum)
		_ok(not g.quebrada, "garrafão não quebra com tiro comum")
		var esp: Node = PROJETIL.new()
		esp.e_especial = true
		hb.take_damage(1, esp)
		_ok(g.quebrada, "garrafão quebra com o especial")
		comum.free()
		esp.free()
		cur.carga.gastar()
		_por_em(2740)
		etapa = 11
		marca = frame
	elif etapa == 11:
		if tut._lutando or frame - marca > 600:
			_ok(_licao() == "luta", "na lição da luta (%s)" % _licao())
			_ok(tut._lutando and tut._chefe != null, "a luta começou")
			_ok(tut._chefe != null and tut._chefe.vida.maximo == 600, "Saci com 600 de vida")
			_ok(tut._parede_luta != null, "parede fechou a clareira")
			_ok(tut.hud.barra_chefe.visible, "barra do Saci no alto")
			cur.hurtbox.ligada = false   # o teste não desvia: os golpes vêm só de propósito
			etapa = 12
			marca = frame
	elif etapa == 12 and frame - marca == 60:
		var meio: float = (tut.dados.luta.x0 + tut.dados.luta.x1) * 2.0
		_ok(absf(tut.camera.position.x - meio) < 2, "câmera travada no meio da clareira")
		_foto("tut_luta")
		# a placa não libera durante a luta
		_por_em(3160)
	elif etapa == 12 and frame - marca == 70:
		_ok(current_scene == tut, "durante a luta a placa não leva ao mapa")
		_por_em(2800)
		tut._chefe.curupira_apanhou.emit(&"travessia")
		_ok(_fala() == tut.dados_tutorial.fala_luta_dash, "travessia pegou: %s" % _fala())
		_ok(tut.saci.balao.visible and tut.saci.seguir == tut._chefe, "o balão anda em cima do Saci da luta")
		cur.carga.adicionar(cur.carga.maximo)
		_ok(_fala() == tut.dados_tutorial.fala_especial_cheio, "avisa o especial cheio: %s" % _fala())
		cur.carga.gastar()
	elif etapa == 12 and frame - marca == 100:
		tut._chefe.curupira_apanhou.emit(&"redemoinho_baixo")
		_foto("tut_dica_luta")
	elif etapa == 12 and frame - marca == 400:
		_ok(viu_ataque or viu_travessia, "o Saci atacou (redemoinho ou travessia)")
		# perde a luta
		cur.vida.perder(cur.vida.atual)
		etapa = 13
		marca = frame
	elif etapa == 13 and frame - marca == 85:
		_ok(not tut._lutando and tut._chefe == null, "perdeu: a luta parou")
		_ok(_fala() == tut.dados_tutorial.fala_derrota_luta, "Saci debocha: %s" % _fala())
		_ok(cur.vida.atual == cur.vida.maximo, "Curupira de pé de novo")
		_foto("tut_perdeu")
		etapa = 14
		marca = frame
	elif etapa == 14:
		if tut._lutando or frame - marca > 400:
			_ok(tut._lutando and tut._chefe != null and tut._chefe.vida.atual == tut._chefe.vida.maximo, "a luta recomeçou com o Saci cheio")
			cur.hurtbox.ligada = false
			tut._chefe.vida.perder(tut._chefe.vida.maximo)
			etapa = 15
			marca = frame
	elif etapa == 15 and frame - marca == 75:
		_ok(tut._venceu_luta, "venceu o Saci")
		_ok(_licao() == "fim", "lição do fim (%s)" % _licao())
		_ok(tut.saci.sprite.visible and tut.saci.sprite.animation.begins_with("tonto"), "Saci tonto (%s)" % tut.saci.sprite.animation)
		_ok(_fala() == tut._textos["fim"].falas[0], "fala da vitória: %s" % _fala())
		_foto("tut_venceu")
		_por_em(3160)
		etapa = 16
		marca = frame
	elif etapa == 16 and frame - marca == 30:
		_ok(gs.entrada_mapa == "saci", "volta para o mapa na frente do Saci")
		_ok(current_scene != null and current_scene.scene_file_path == "res://scenes/mapa.tscn", "trocou para o mapa (%s)" % (current_scene.scene_file_path if current_scene else "nada"))
		print("FALHAS: %d" % falhas)
		return true
	if frame > 4000:
		print("FALHA tempo esgotado na etapa %d" % etapa)
		return true
	return false
