extends SceneTree
## Teste dos ataques "troncos" e "ceu" da Cuca (headless) e da poção:
##   - troncos: um de cada lado do Curupira, sem machucar no aviso; sobem com os espinhos ligados;
##   - atirando reto de pé, os tiros param no tronco (a Cuca não leva dano), ele quebra com
##     36 de vida (9 Folhas) e não carrega o especial;
##   - encostar no outro tronco tira um golpe; o ataque de novo afunda o que sobrou;
##   - o bote da Cuca quebra os troncos do caminho;
##   - Expert: o espinheiro cresce de cada tronco até o meio e machuca quem está ali;
##   - bolas do céu: aparecem no alto, perseguem o Curupira andando e acertam; o dash escapa e a
##     bola estoura no chão; um tiro estoura a bola (sem carregar o especial);
##   - a poção: 75% veneno e o veneno do Expert pegando em 0,5 s.
## Rodar: godot --headless --fixed-fps 60 --disable-vsync --path game --script res://testes/teste_troncos.gd
## Os autoloads só existem depois de compilar este script: tudo por root.get_node().

var falhas := 0
var nivel: Node
var cuca: Node2D
var curupira: Node2D
var d: Resource


func _ok(cond: bool, txt: String) -> void:
	print(("OK   " if cond else "FALHA ") + txt)
	if not cond:
		falhas += 1


func _initialize() -> void:
	_rodar.call_deferred()


func _troncos() -> Array:
	return root.get_tree().get_nodes_in_group("troncos_cuca").filter(func(t: Node) -> bool: return not t.is_queued_for_deletion())


func _bolas() -> Array:
	return root.get_tree().get_nodes_in_group("ataques_chefe").filter(func(n: Node) -> bool: return "velocidade_queda" in n and not n.is_queued_for_deletion())


func _esperar(segundos: float) -> void:
	for i in roundi(segundos * 60.0):
		await physics_frame


func _aperta(acao: StringName, apertado: bool) -> void:
	var e := InputEventAction.new()
	e.action = acao
	e.pressed = apertado
	Input.parse_input_event(e)


## Vida cheia e sem invencibilidade, para cada parte do teste começar igual.
func _curar() -> void:
	curupira.vida.atual = curupira.vida.maximo
	curupira._tempo_invencivel = 0.0


## Tira os ataques que sobraram (troncos, bolas) e põe o Curupira em x, parado no chão.
func _limpar(x: float) -> void:
	for n in root.get_tree().get_nodes_in_group("ataques_chefe"):
		n.queue_free()
	curupira.global_position = Vector2(x, 300.0)
	curupira.velocity = Vector2.ZERO
	await _esperar(0.5)
	_curar()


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
	d = cuca.dados
	await _esperar(0.5)
	var vida_cuca: int = cuca.vida.atual

	# 1. aviso: um tronco de cada lado do Curupira, sem machucar
	var x_cur: float = curupira.global_position.x
	cuca._executar(&"troncos", false)
	await _esperar(d.aviso_troncos * 0.5)
	var ts: Array = _troncos()
	_ok(ts.size() == 2, "dois troncos no aviso (%d)" % ts.size())
	var xs: Array = ts.map(func(t: Node2D) -> float: return t.global_position.x - x_cur)
	xs.sort()
	_ok(xs.size() == 2 and is_equal_approx(xs[0], -d.distancia_lado_troncos) and is_equal_approx(xs[1], d.distancia_lado_troncos), "um de cada lado, a %.0f px: %s" % [d.distancia_lado_troncos, str(xs)])
	_ok(ts.all(func(t: Node) -> bool: return t.estado == 0 and t.get_node("Area/CollisionShape2D").disabled), "no aviso os espinhos estão desligados")
	_ok(ts.all(func(t: Node) -> bool: return t.get_node_or_null("Espinheiro") == null), "no Normal não tem espinheiro")

	# 2. sobem no fim do aviso
	await _esperar(d.aviso_troncos * 0.5 + d.atraso_entre_troncos + d.subida_tronco + 0.1)
	_ok(ts.all(func(t: Node) -> bool: return t.estado == 2 and not t.get_node("Area/CollisionShape2D").disabled), "subiram com os espinhos ligados")

	# 3. atirando reto (para a Cuca): os tiros param no tronco da direita, que quebra com 36
	var carga_antes: int = curupira.carga.atual
	var direita: Node = ts[0] if ts[0].global_position.x > ts[1].global_position.x else ts[1]
	_aperta(&"attack_basic", true)
	var tempo: float = 0.0
	while is_instance_valid(direita) and not direita.is_queued_for_deletion() and tempo < 4.0:
		await physics_frame
		tempo += 1.0 / 60.0
	_aperta(&"attack_basic", false)
	_ok(tempo > 1.5 and tempo < 2.4, "o tronco quebrou a tiro em %.2f s (36 de vida = 9 Folhas a 5/s: ~1,8 s)" % tempo)
	_ok(cuca.vida.atual == vida_cuca, "os tiros não passaram do tronco (vida da Cuca %d → %d)" % [vida_cuca, cuca.vida.atual])
	_ok(curupira.carga.atual == carga_antes, "acertar o tronco não carrega o especial (%d → %d)" % [carga_antes, curupira.carga.atual])
	await _esperar(0.6)
	ts = _troncos()
	_ok(ts.size() == 1, "sobrou um tronco (%d)" % ts.size())
	if ts.is_empty():
		print("FALHAS: ", falhas + 1)
		quit(1)
		return

	# 4. encostar no tronco que sobrou tira um golpe
	_curar()
	var golpes: int = curupira.vida.atual
	curupira.global_position.x = ts[0].global_position.x
	await _esperar(0.3)
	_ok(curupira.vida.atual == golpes - 1, "encostar nos espinhos tira um golpe (%d → %d)" % [golpes, curupira.vida.atual])

	# 5. o ataque de novo afunda o que sobrou e ergue outros dois
	await _limpar(-500.0)
	cuca._executar(&"troncos", false)
	await _esperar(d.aviso_troncos + 0.5)
	var velho: Node = _troncos()[0]
	cuca._executar(&"troncos", false)
	await _esperar(0.3)
	_ok(not is_instance_valid(velho) or velho.estado == 3, "o tronco antigo afunda quando ela faz o ataque de novo")
	await _esperar(d.aviso_troncos + 0.5)
	_ok(_troncos().size() == 2, "e sobem dois novos (%d)" % _troncos().size())

	# 6. o bote (para o lado do Curupira) quebra os troncos do caminho
	cuca._executar(&"bote", false)
	await _esperar(d.aviso_bote + 2.0)
	_ok(_troncos().is_empty(), "o bote quebrou os troncos do caminho (sobraram %d)" % _troncos().size())
	cuca.global_position.x = 528.0

	# 7. Expert: o espinheiro cresce de cada tronco até o Curupira e machuca
	gs.dificuldade = 1
	await _limpar(-300.0)
	x_cur = curupira.global_position.x
	golpes = curupira.vida.atual
	cuca._executar(&"troncos", false)
	await _esperar(d.aviso_troncos + d.atraso_entre_troncos + d.subida_tronco + d.tempo_espinheiro + 0.2)
	ts = _troncos()
	var pontas: Array = []
	for t in ts:
		var forma: CollisionShape2D = t.get_node("Espinheiro/Area/CollisionShape2D")
		var meia: float = (forma.shape as RectangleShape2D).size.x / 2.0
		var centro: float = forma.global_position.x
		pontas.append(centro + meia if t.global_position.x < x_cur else centro - meia)
	_ok(ts.size() == 2 and pontas.all(func(p: float) -> bool: return absf(p - x_cur) <= 8.0), "os espinheiros se encontram em cima do Curupira (pontas %s, Curupira %.0f)" % [str(pontas), x_cur])
	_ok(curupira.vida.atual < golpes, "o espinheiro machuca quem ficou no meio (%d → %d)" % [golpes, curupira.vida.atual])
	var antes: int = curupira.vida.atual
	await _esperar(curupira.dados_vida.invencibilidade_apos_golpe + 0.2)
	_ok(curupira.vida.atual < antes, "e continua machucando depois da invencibilidade (%d → %d)" % [antes, curupira.vida.atual])
	# quebrar um tronco leva o espinheiro dele junto
	ts[0].quebrar()
	await _esperar(0.1)
	_ok(_troncos().size() == 1, "quebrar um tronco leva o espinheiro junto")
	gs.dificuldade = 0

	# 8. bolas do céu: duas, aparecem no alto, uma de cada vez
	await _limpar(300.0)
	cuca._executar(&"ceu", false)
	await _esperar(d.aviso_feitico + 0.1)
	var bolas: Array = _bolas()
	_ok(bolas.size() == 1 and bolas[0].global_position.y < cuca.global_position.y - d.altura_bola_ceu + 10.0, "a primeira bola aparece no alto (%d bola)" % bolas.size())
	await _esperar(d.intervalo_bolas_ceu)
	_ok(_bolas().size() == 2, "a segunda aparece %.1f s depois (%d bolas)" % [d.intervalo_bolas_ceu, _bolas().size()])

	# 9. andando, a bola alcança
	await _limpar(300.0)
	golpes = curupira.vida.atual
	cuca._soltar_bola_ceu()
	var bola: Node2D = _bolas()[0]
	var x_inicio: float = bola.global_position.x
	var x_fim: float = x_inicio
	_aperta(&"move_left", true)
	tempo = 0.0
	while is_instance_valid(bola) and not bola.is_queued_for_deletion() and tempo < 4.0:
		x_fim = bola.global_position.x
		await physics_frame
		tempo += 1.0 / 60.0
	_aperta(&"move_left", false)
	_ok(curupira.vida.atual == golpes - 1, "andando, a bola alcança e acerta (%d → %d)" % [golpes, curupira.vida.atual])
	_ok(absf(x_fim - x_inicio) > 500.0, "ela correu de lado atrás dele (%.0f px)" % absf(x_fim - x_inicio))

	# 10. o dash na hora escapa, e ela estoura no chão
	await _limpar(300.0)
	golpes = curupira.vida.atual
	cuca._soltar_bola_ceu()
	bola = _bolas()[0]
	while is_instance_valid(bola) and bola.global_position.y < 0.0:
		await physics_frame
	_aperta(&"move_left", true)
	_aperta(&"dash", true)
	await _esperar(0.1)
	_aperta(&"dash", false)
	_aperta(&"move_left", false)
	await _esperar(1.0)
	_ok(curupira.vida.atual == golpes, "com dash na hora a bola erra (%d → %d)" % [golpes, curupira.vida.atual])
	_ok(not is_instance_valid(bola), "e estoura no chão")

	# 10b. dash cedo demais (ela ainda lá no alto) não adianta: ela continua atrás e acerta
	await _limpar(300.0)
	golpes = curupira.vida.atual
	cuca._soltar_bola_ceu()
	bola = _bolas()[0]
	while is_instance_valid(bola) and bola.estado == 0:
		await physics_frame
	_aperta(&"move_left", true)
	_aperta(&"dash", true)
	await _esperar(0.1)
	_aperta(&"dash", false)
	_aperta(&"move_left", false)
	await _esperar(2.0)
	_ok(curupira.vida.atual == golpes - 1, "dash cedo demais: ela continua atrás e acerta (%d → %d)" % [golpes, curupira.vida.atual])

	# 11. um tiro para cima estoura a bola, sem carregar o especial
	await _limpar(300.0)
	golpes = curupira.vida.atual
	carga_antes = curupira.carga.atual
	cuca._soltar_bola_ceu()
	bola = _bolas()[0]
	_aperta(&"aim_up", true)
	_aperta(&"attack_basic", true)
	await _esperar(1.5)
	_aperta(&"attack_basic", false)
	_aperta(&"aim_up", false)
	_ok(not is_instance_valid(bola), "um tiro estoura a bola")
	_ok(curupira.vida.atual == golpes, "e ela não chegou a acertar (%d → %d)" % [golpes, curupira.vida.atual])
	_ok(curupira.carga.atual == carga_antes, "estourar a bola não carrega o especial (%d → %d)" % [carga_antes, curupira.carga.atual])

	# 12. poção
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
