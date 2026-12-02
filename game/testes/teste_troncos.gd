extends SceneTree
## Teste do ataque "troncos" da Cuca (headless) e da poção nova:
##   - os dois troncos rachando a terra entre o Curupira e a Cuca, sem machucar no aviso;
##   - subindo no fim do aviso, com os espinhos ligados;
##   - o Curupira atirando reto de pé: os tiros param no primeiro tronco (a Cuca não leva dano),
##     o tronco quebra e não carrega o especial;
##   - encostar no outro tronco tira um golpe;
##   - fazer o ataque de novo afunda o tronco que sobrou;
##   - a poção: 75% veneno e o veneno do Expert pegando em 0,5 s.
## Rodar: godot --headless --fixed-fps 60 --disable-vsync --path game --script res://testes/teste_troncos.gd
## Os autoloads só existem depois de compilar este script: tudo por root.get_node().

var falhas := 0
var nivel: Node
var cuca: Node2D
var curupira: Node2D
var vida_cuca: int


func _ok(cond: bool, txt: String) -> void:
	print(("OK   " if cond else "FALHA ") + txt)
	if not cond:
		falhas += 1


func _initialize() -> void:
	_rodar.call_deferred()


func _troncos() -> Array:
	return root.get_tree().get_nodes_in_group("troncos_cuca").filter(func(t: Node) -> bool: return not t.is_queued_for_deletion())


func _esperar(segundos: float) -> void:
	for i in roundi(segundos * 60.0):
		await physics_frame


func _aperta(acao: StringName, apertado: bool) -> void:
	var e := InputEventAction.new()
	e.action = acao
	e.pressed = apertado
	Input.parse_input_event(e)


func _rodar() -> void:
	var gs: Node = root.get_node("GameState")
	gs.dificuldade = 0
	nivel = load("res://scenes/level2.tscn").instantiate()
	root.add_child(nivel)
	current_scene = nivel
	cuca = nivel.get_node("Cuca")
	curupira = nivel.get_node("Curupira")
	# Para o laço normal da Cuca e assume o controle (como o verificar_desvio).
	cuca.derrotado = true
	await physics_frame
	await physics_frame
	cuca.derrotado = false
	cuca.estado_luta = 1
	var d: Resource = cuca.dados
	vida_cuca = cuca.vida.atual

	# 1. aviso: a terra racha entre os dois e ainda não machuca
	cuca._executar(&"troncos", false)
	await _esperar(d.aviso_troncos * 0.5)
	var ts: Array = _troncos()
	_ok(ts.size() == 2, "dois troncos no aviso (%d)" % ts.size())
	var x_cur: float = curupira.global_position.x
	var entre: bool = ts.all(func(t: Node2D) -> bool: return t.global_position.x > x_cur + 100.0 and t.global_position.x < cuca.global_position.x - d.margem_cuca_troncos + 1.0)
	_ok(entre, "entre o Curupira e a Cuca: %s" % str(ts.map(func(t: Node2D) -> float: return t.global_position.x)))
	_ok(ts.all(func(t: Node) -> bool: return t.estado == 0 and t.get_node("Area/CollisionShape2D").disabled), "no aviso os espinhos estão desligados")

	# 2. sobem no fim do aviso
	await _esperar(d.aviso_troncos * 0.5 + d.atraso_entre_troncos + d.subida_tronco + 0.1)
	_ok(ts.all(func(t: Node) -> bool: return t.estado == 2 and not t.get_node("Area/CollisionShape2D").disabled), "subiram com os espinhos ligados")
	var hb: CollisionShape2D = ts[0].get_node("Hurtbox/CollisionShape2D")
	var topo: float = -(hb.position.y - (hb.shape as RectangleShape2D).size.y / 2.0)
	_ok(topo > 300.0, "o alvo do tronco vai a %.0f px do chão (o tiro no alto do pulo sai a ~296)" % topo)

	# 3. tiros reto de pé: param no primeiro tronco, que quebra; a Cuca não leva nada
	var carga_antes: int = curupira.carga.atual
	# 24 de vida = 6 Folhas a 5 por segundo: ~1,2 s; 1,6 s quebra o primeiro e não o segundo
	_aperta(&"attack_basic", true)
	await _esperar(1.6)
	_aperta(&"attack_basic", false)
	await _esperar(0.3)
	ts = _troncos()
	_ok(ts.size() == 1, "o primeiro tronco quebrou a tiro (sobrou %d)" % ts.size())
	_ok(cuca.vida.atual == vida_cuca, "os tiros não passaram do tronco (vida da Cuca %d → %d)" % [vida_cuca, cuca.vida.atual])
	_ok(curupira.carga.atual == carga_antes, "acertar o tronco não carrega o especial (%d → %d)" % [carga_antes, curupira.carga.atual])
	if ts.is_empty():
		print("FALHAS: ", falhas + 1)
		quit(1)
		return

	# 4. encostar no tronco que sobrou tira um golpe
	await _esperar(1.5)  # passa a invencibilidade de algum golpe anterior
	var golpes: int = curupira.vida.atual
	curupira.global_position.x = ts[0].global_position.x
	await _esperar(0.3)
	_ok(curupira.vida.atual == golpes - 1, "encostar nos espinhos tira um golpe (%d → %d)" % [golpes, curupira.vida.atual])
	curupira.global_position.x = -800.0
	await _esperar(2.0)

	# 5. o ataque de novo afunda o que sobrou e ergue outros dois
	var velho: Node = ts[0]
	cuca._executar(&"troncos", false)
	await _esperar(0.5)
	_ok(not is_instance_valid(velho) or velho.estado == 3, "o tronco antigo afunda quando ela faz o ataque de novo")
	await _esperar(d.aviso_troncos + 0.5)
	_ok(_troncos().size() == 2, "e sobem dois novos (%d)" % _troncos().size())

	# 6. poção
	_ok(is_equal_approx(d.chance_veneno, 0.75), "poção: 75% veneno")
	_ok(is_equal_approx(d.tempo_veneno_para(0), 1.0) and is_equal_approx(d.tempo_veneno_para(1), 0.5), "veneno: 1 s no Normal e 0,5 s no Expert")
	var veneno: int = 0
	cuca._sorteio.seed = 7
	for i in 1000:
		if cuca._sorteio.randf() < d.chance_veneno:
			veneno += 1
	_ok(veneno > 700 and veneno < 800, "sorteio da poção: %d de 1000 veneno" % veneno)

	print("FALHAS: ", falhas)
	quit(1 if falhas else 0)
