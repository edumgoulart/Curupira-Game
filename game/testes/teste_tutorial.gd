extends SceneTree
## Teste do treino do Saci (headless): monta a fase, anda até cumprir a primeira lição, quebra
## garrafas, confere que o garrafão só quebra com o especial, que o espinho e o barranco mandam o
## Curupira de volta para o começo da lição com a vida cheia, e que passar da placa volta para o
## mapa, na frente do Saci. Tira prints se FOTOS estiver ligado.

var tut: Node
var cur: CharacterBody2D
var gs: Node
# Sem citar as classes pelo nome: no --script elas compilam antes do autoload GameState existir.
var PROJETIL: Script
var frame := 0
var etapa := 0
var marca := 0
var falhas := 0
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


func _process(_d: float) -> bool:
	frame += 1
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
			etapa = 11
			marca = frame
	elif etapa == 11 and frame - marca == 110:
		# depois do redemoinho, o Saci aparece na lição seguinte e fala primeiro o "cumpriu"
		_ok(tut.saci.balao.visible and tut.saci.texto.text == tut._textos["andar"].fala_feito, "Saci fala o cumpriu no lugar novo: %s" % tut.saci.texto.text)
		_foto("tut_andou")
		etapa = 2
		marca = frame
	elif etapa == 2 and frame - marca == 10:
		# garrafa do toco: 3 tiros
		_por_em(760)
		var g := _alvo("garrafa_toco")
		var hb: Node = g.get_node("Hurtbox")
		for i in 2:
			hb.take_damage(1, cur)
		_ok(not g.quebrada, "garrafa aguenta 2 tiros")
		hb.take_damage(1, cur)
		_ok(g.quebrada, "garrafa quebra no 3º tiro")
		_ok(tut._feitas.has("atirar"), "lição atirar cumprida")
		etapa = 3
		marca = frame
	elif etapa == 3 and frame - marca == 10:
		_foto("tut_garrafa")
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
		# espinhos (lição diagonal): volta para o começo da lição
		_por_em(1400)
		etapa = 4
		marca = frame
	elif etapa == 4 and frame - marca == 60:
		_ok(tut.dados.estacoes[tut._estacao].id == "diagonal", "na lição diagonal (%s)" % tut.dados.estacoes[tut._estacao].id)
		_ok(absf(_x() - 1300) < 20, "espinho mandou de volta para x = 1300 (x = %.0f)" % _x())
		_ok(cur.vida.atual == cur.vida.maximo, "vida cheia de novo (%d)" % cur.vida.atual)
		# barranco (lição pulo com dash): cai e volta
		_por_em(2130)
		etapa = 5
		marca = frame
	elif etapa == 5 and frame - marca == 90:
		_ok(tut.dados.estacoes[tut._estacao].id == "pulo_dash", "na lição pulo_dash")
		_ok(absf(_x() - 2016) < 20 and cur.position.y < tut.dados.chao_y * 4.0, "caiu no barranco e voltou para x = 2016 (x = %.0f)" % _x())
		_por_em(2480)
		etapa = 6
		marca = frame
	elif etapa == 6 and frame - marca == 30:
		_ok(tut.dados.estacoes[tut._estacao].id == "especial", "na lição do garrafão")
		_ok(cur.carga.esta_cheia(), "o Saci encheu o especial")
		_foto("tut_garrafao")
		_por_em(2710)
		etapa = 7
		marca = frame
	elif etapa == 7 and frame - marca == 30:
		_ok(gs.entrada_mapa == "saci", "volta para o mapa na frente do Saci")
		_ok(current_scene != null and current_scene.scene_file_path == "res://scenes/mapa.tscn", "trocou para o mapa (%s)" % (current_scene.scene_file_path if current_scene else "nada"))
		print("FALHAS: %d" % falhas)
		return true
	if frame > 2000:
		print("FALHA tempo esgotado na etapa %d" % etapa)
		return true
	return false
