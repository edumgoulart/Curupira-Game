extends SceneTree
## Teste do Saci no mapa (headless): o Curupira volta do treino na frente do Saci, o gorro está no
## chão e o Saci sem ele; pegar o gorro esconde o gorro, devolver troca o Saci para a versão com
## gorro; a conversa termina na pergunta e "Bora treinar!" leva para o treino.

var mapa: Node
var cen: Node2D
var cur: Node2D
var gs: Node
var frame := 0
var falhas := 0


func _initialize() -> void:
	gs = root.get_node("GameState")
	gs.achou_gorro = false
	gs.devolveu_gorro = false
	gs.entrada_mapa = "saci"
	mapa = load("res://scenes/mapa.tscn").instantiate()
	root.add_child(mapa)
	current_scene = mapa


func _ok(cond: bool, txt: String) -> void:
	print(("OK   " if cond else "FALHA ") + txt)
	if not cond:
		falhas += 1


func _visivel(regra: String) -> bool:
	for item in cen._do_gorro:
		if item[1] == regra:
			return item[0].visible
	return false


func _process(_d: float) -> bool:
	frame += 1
	if frame == 3:
		cen = mapa.get_node("Mundo")
		cur = mapa.get_node("Mundo/Curupira")
		_ok(cen.pode_andar(cur.position), "volta do treino em chão (%s)" % cur.position)
		_ok(cen.perto_do_saci(cur.position), "volta do treino perto do Saci")
		_ok(cen._do_gorro.size() == 3, "gorro e as duas versões do Saci no mapa (%d)" % cen._do_gorro.size())
		_ok(_visivel("saci_sem_gorro") and not _visivel("saci_com_gorro"), "Saci sem gorro")
		_ok(_visivel("gorro_no_chao"), "gorro no chão")
		var g: Vector2 = Vector2(cen.dados.gorro.centro[0], cen.dados.gorro.centro[1]) * 4.0
		_ok(cen.pode_andar(g), "dá para pisar onde está o gorro")
		_ok(cen.perto_do_gorro(g), "perto do gorro avisa")
	if frame == 6:
		mapa._pegar_gorro()
		_ok(gs.achou_gorro and not _visivel("gorro_no_chao"), "pegou o gorro e ele sumiu do chão")
		_ok(mapa.dialogo.aberto, "Curupira comenta o gorro")
		mapa.dialogo.fechar()
	if frame == 9:
		mapa._falar_com_saci()
		_ok(gs.devolveu_gorro, "devolveu o gorro ao Saci")
		_ok(_visivel("saci_com_gorro") and not _visivel("saci_sem_gorro"), "Saci agora com gorro")
		# vai até o fim das falas e confere a pergunta
		var dlg: Node = mapa.dialogo
		dlg._indice = dlg._falas.size() - 1
		dlg._perguntar()
		_ok(dlg._linha_opcoes.get_child_count() == 2, "pergunta com duas respostas: %s" % dlg.texto.text)
	if frame == 12:
		mapa.dialogo.escolheu.emit(0)
		mapa.dialogo.fechar()
	if frame == 20:
		_ok(current_scene != null and current_scene.scene_file_path == "res://scenes/tutorial.tscn", "Bora treinar! leva para o treino (%s)" % (current_scene.scene_file_path if current_scene else "nada"))
		print("FALHAS: %d" % falhas)
		return true
	return false
