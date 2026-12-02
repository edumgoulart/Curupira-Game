extends SceneTree
## Teste do Saci no mapa (headless): o Curupira volta do treino na frente do Saci, o gorro está no
## chão e o Saci sem ele; pegar o gorro esconde o gorro, devolver troca o Saci para a versão com
## gorro. O tronco caído na trilha da fábrica bloqueia (mas dá para contornar) até o fim da conversa
## da entrega; aí o redemoinho leva ele e o caminho fica livre. Falando de novo com o Saci, a
## conversa termina na pergunta e "Bora treinar!" leva para o treino. Antes de achar o gorro, o
## Curupira já fala com o Saci e responde "Agora não": a segunda pergunta no mesmo mapa travava o
## jogo (as respostas da primeira ainda contavam como filhas da linha).

var mapa: Node
var cen: Node2D
var cur: Node2D
var gs: Node
var frame := 0
var falhas := 0
## O gorro como estava no save antes do teste (o teste devolve o gorro, e isso grava no save).
var _gorro_antes: Array = []


func _initialize() -> void:
	gs = root.get_node("GameState")


## Abre o mapa só no primeiro quadro, depois que o GameState já carregou o save (senão o save
## de um teste anterior, com o gorro devolvido, passava por cima).
func _abrir_mapa() -> void:
	_gorro_antes = [gs.achou_gorro, gs.devolveu_gorro]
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
	if frame == 1:
		_abrir_mapa()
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
		# o tronco na trilha: aparece, bloqueia o meio, e dá para dar a volta pelas pontas
		var t: Vector2 = cen.centro_tronco()
		_ok(cen.tronco_na_trilha and cen._tronco_parado != null and cen._tronco_parado.visible, "tronco caído na trilha")
		_ok(cen._tronco_some != null and not cen._tronco_some.visible and cen._quadros_tronco_some.size() > 1, "redemoinho escondido (%d quadros)" % cen._quadros_tronco_some.size())
		_ok(not cen.pode_andar(t), "o tronco bloqueia")
		_ok(_da_para_ir(Vector2(853, 492), Vector2(872, 400)), "dá para contornar o tronco pela trilha")
	if frame == 4:
		# primeira conversa, sem o gorro: chega na pergunta e responde "Agora não"
		mapa._falar_com_saci()
		var d1: Node = mapa.dialogo
		d1._indice = d1._falas.size() - 1
		d1._perguntar()
		_ok(d1._linha_opcoes.get_child_count() == 2, "primeira pergunta com duas respostas")
		d1._opcao = 1
		d1._pintar_opcoes()
		d1.escolheu.emit(1)
		d1.fechar()
	if frame == 5:
		_ok(current_scene == mapa and not mapa.dialogo.aberto, "Agora não fica no mapa")
	if frame == 6:
		mapa._pegar_gorro()
		_ok(gs.achou_gorro and not _visivel("gorro_no_chao"), "pegou o gorro e ele sumiu do chão")
		_ok(mapa.dialogo.aberto, "Curupira comenta o gorro")
		mapa.dialogo.fechar()
	if frame == 9:
		mapa._falar_com_saci()
		_ok(gs.devolveu_gorro, "devolveu o gorro ao Saci")
		_ok(_visivel("saci_com_gorro") and not _visivel("saci_sem_gorro"), "Saci agora com gorro")
		_ok(not mapa.dialogo._tem_pergunta(), "a entrega não chama para treinar")
		_ok(cen.tronco_na_trilha and not cen.pode_andar(cen.centro_tronco()), "o tronco continua lá durante a conversa")
		mapa.dialogo.fechar()
	if frame == 12:
		_ok(mapa._tirando_tronco and cur.estado == cur.get_script().Estado.TRAVADO, "no fim da conversa o Saci tira o tronco, com o Curupira parado")
		var c: Camera2D = mapa.get_node("Camera")
		_ok(c.position.distance_to(cur.position) > 40.0, "a câmera vai mostrar o tronco (%s, Curupira em %s)" % [c.position, cur.position])
	if frame == 50:
		_ok(not cen.tronco_na_trilha and not cen._tronco_parado.visible and cen._tronco_some.visible, "o redemoinho levando o tronco")
		_ok(cen.pode_andar(cen.centro_tronco()), "o caminho ficou livre")
	if frame == 200:
		_ok(not mapa._tirando_tronco and not cen._tronco_some.visible, "o redemoinho foi embora")
		_ok(cur.estado != cur.get_script().Estado.TRAVADO, "o Curupira volta a andar")
		# falando de novo, ele chama para o treino
		mapa._falar_com_saci()
		var dlg: Node = mapa.dialogo
		dlg._indice = dlg._falas.size() - 1
		dlg._perguntar()
		_ok(dlg._linha_opcoes.get_child_count() == 2, "segunda pergunta no mesmo mapa com duas respostas (%d): %s" % [dlg._linha_opcoes.get_child_count(), dlg.texto.text])
		# escolher "Agora não" pinta as respostas de novo (era aqui que travava)
		dlg._opcao = 1
		dlg._pintar_opcoes()
		dlg._opcao = 0
		dlg._pintar_opcoes()
	if frame == 203:
		mapa.dialogo.escolheu.emit(0)
		mapa.dialogo.fechar()
	if frame == 211:
		_ok(current_scene != null and current_scene.scene_file_path == "res://scenes/tutorial.tscn", "Bora treinar! leva para o treino (%s)" % (current_scene.scene_file_path if current_scene else "nada"))
		gs.achou_gorro = _gorro_antes[0]
		gs.devolveu_gorro = _gorro_antes[1]
		gs.salvar()
		print("FALHAS: %d" % falhas)
		return true
	return false


## Se dá para ir de a até b (pixels do mapa) andando, numa caixa em volta dos dois (busca em largura
## no pode_andar, de 1 em 1 pixel).
func _da_para_ir(a: Vector2, b: Vector2) -> bool:
	var caixa := Rect2(a, Vector2.ZERO).expand(b).grow(70.0)
	var vistos := {a: true}
	var fila: Array[Vector2] = [a]
	while not fila.is_empty():
		var p: Vector2 = fila.pop_front()
		if p.distance_to(b) < 2.0:
			return true
		for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var q: Vector2 = p + d
			if not vistos.has(q) and caixa.has_point(q) and cen.pode_andar(q * 4.0 + Vector2(2, 2)):
				vistos[q] = true
				fila.append(q)
	return false
