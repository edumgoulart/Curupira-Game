extends SceneTree
## Teste dos ataques "troncos" e "ceu" da Cuca (headless) e da poção:
##   - troncos: um de cada lado do Curupira, sem machucar no aviso (1,4 s, com a coluna de luz no
##     chão); sobem com os espinhos ligados;
##   - atirando reto de pé, os tiros param no tronco (a Cuca não leva dano), ele quebra com
##     36 de vida (9 Folhas) e não carrega o especial;
##   - encostar no outro tronco tira um golpe; o ataque de novo afunda o que sobrou;
##   - o bote da Cuca quebra os troncos do caminho;
##   - Expert: o espinheiro cresce de cada tronco até o meio e machuca quem está ali;
##   - o bote começa com o mergulho;
##   - bolas do céu: aparecem no alto, na diagonal do Curupira, e vêm na direção dele;
##     parado acerta, andando para longe escapa; mais lentas no Normal; três tiros estouram
##     (sem carregar o especial);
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


## Robô do 10b: decide para onde andar a cada quadro, olhando a bola mais perto que já caiu.
## Escolhe uma direção por bola e só troca na parede (senão, com a bola bem em cima, ele
## trocava de lado a cada quadro e ficava parado embaixo dela).
var _dir_robo: float = 0.0
var _bola_robo: Node2D
var _dash_robo: bool = false


func _robo() -> void:
	var cx: float = curupira.global_position.x
	var alvo_bola: Node2D = null
	for b in _bolas():
		if b.estado == 1 and (alvo_bola == null or b.global_position.distance_to(curupira.global_position) < alvo_bola.global_position.distance_to(curupira.global_position)):
			alvo_bola = b
	var dash: bool = false
	var dc: float = cuca.global_position.x - cx
	# No meio do dash não muda nada; quando ele acaba, decide de novo (passar por baixo ou fugir).
	var em_dash: bool = curupira.estado == 5
	if em_dash:
		_dash_robo = true
		return
	if _dash_robo:
		_dash_robo = false
		_bola_robo = null
	if alvo_bola == null:
		_dir_robo = 0.0
	else:
		var dx: float = alvo_bola.global_position.x - cx
		var dy: float = curupira.global_position.y - alvo_bola.global_position.y
		var lado: float = signf(dx) if dx != 0.0 else 1.0
		if alvo_bola != _bola_robo:
			_bola_robo = alvo_bola
			# Dá tempo de cruzar por baixo antes de ela descer até ele? Então passa por baixo;
			# se não, foge. 130 = raio da bola + meio corpo + folga.
			var cruzar: float = absf(dx) / (600.0 + alvo_bola.velocidade_lado)
			_dir_robo = lado if alvo_bola.velocidade_queda * cruzar < dy - 130.0 else -lado
		# Na parede ou perto da Cuca (encostar nela tira golpe), para e espera; o dash resolve
		# se a bola chegar perto.
		var parado: bool = absf(cx + _dir_robo * 60.0) > 900.0 or (signf(dc) == _dir_robo and absf(dc) < 200.0)
		dash = alvo_bola.global_position.distance_to(curupira.global_position) < 170.0 and curupira._tempo_recarga_dash <= 0.0
		if dash:
			# O dash é invencível (300 px): vai para o lado onde para mais longe das bolas, nem
			# que passe por uma, sem sair da arena nem parar na Cuca.
			var melhor: float = -INF
			for lado_dash in [-1.0, 1.0]:
				var chega: float = cx + lado_dash * 300.0
				var nota: float = INF
				for b in _bolas():
					nota = minf(nota, absf(b.global_position.x - chega))
				if absf(chega) > 900.0 or absf(cuca.global_position.x - chega) < 200.0:
					nota -= 10000.0
				if nota > melhor:
					melhor = nota
					_dir_robo = lado_dash
		if parado and not dash:
			_aperta(&"move_left", false)
			_aperta(&"move_right", false)
			_aperta(&"dash", false)
			return
	_aperta(&"move_left", _dir_robo < 0.0)
	_aperta(&"move_right", _dir_robo > 0.0)
	_aperta(&"dash", dash)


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
	_ok(is_equal_approx(d.aviso_troncos, 1.4), "o aviso dura %.1f s (era 1,0)" % d.aviso_troncos)
	_ok(ts.all(func(t: Node) -> bool: return t.get_node_or_null("Brilho") != null and t.get_node("Brilho").visible), "no aviso sobe a coluna de luz do chão onde cada tronco vai nascer")

	# 2. sobem no fim do aviso
	await _esperar(d.aviso_troncos * 0.5 + d.atraso_entre_troncos + d.subida_tronco + 0.1)
	_ok(ts.all(func(t: Node) -> bool: return t.estado == 2 and not t.get_node("Area/CollisionShape2D").disabled), "subiram com os espinhos ligados")
	_ok(ts.all(func(t: Node) -> bool: return t.get_node_or_null("Brilho") == null), "e a luz sumiu")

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
	await _esperar(d.aviso_bote + 0.05)
	_ok(cuca.sprite.animation == &"mergulho", "o bote começa com o mergulho (%s)" % cuca.sprite.animation)
	await _esperar(0.4)
	_ok(cuca.sprite.animation == &"bote", "e depois desliza de barriga (%s)" % cuca.sprite.animation)
	await _esperar(1.55)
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

	# 8. bolas do céu: duas, nas pontas do alto (a primeira do lado da Cuca), longe do Curupira
	await _limpar(0.0)
	cuca._executar(&"ceu", false)
	await _esperar(d.aviso_feitico + 0.1)
	var bolas: Array = _bolas()
	_ok(bolas.size() == 1 and bolas[0].global_position.y < cuca.global_position.y - d.altura_bola_ceu + 10.0, "a primeira bola aparece no alto (%d bola)" % bolas.size())
	_ok(bolas.size() == 1 and is_equal_approx(bolas[0].global_position.x, d.distancia_lado_bola_ceu), "na diagonal, do lado da Cuca (x = %.0f)" % (bolas[0].global_position.x if bolas.size() else 0.0))
	await _esperar(d.intervalo_bolas_ceu)
	bolas = _bolas()
	_ok(bolas.size() == 2, "a segunda aparece %.1f s depois (%d bolas)" % [d.intervalo_bolas_ceu, bolas.size()])
	_ok(bolas.size() == 2 and bolas.any(func(b: Node2D) -> bool: return is_equal_approx(b.global_position.x, -d.distancia_lado_bola_ceu)), "e a segunda do outro lado")
	_ok(is_equal_approx(bolas[0].velocidade_lado, d.velocidade_lado_ceu * d.fator_velocidade_ceu_normal), "no Normal ela é mais lenta (de lado %.0f)" % bolas[0].velocidade_lado)
	# encostado na parede, a bola que sairia fora da arena sai do outro lado
	await _limpar(-900.0)
	cuca._soltar_bola_ceu(1)
	await physics_frame
	_ok(is_equal_approx(_bolas()[0].global_position.x, -900.0 + d.distancia_lado_bola_ceu), "encostado na parede: a bola sai do lado de dentro (x = %.0f)" % _bolas()[0].global_position.x)

	# 9. parado, a bola vem na diagonal e acerta (também encostado na parede)
	gs.dificuldade = 1
	await _limpar(0.0)
	golpes = curupira.vida.atual
	cuca._soltar_bola_ceu(0)
	var bola: Node2D = _bolas()[0]
	_ok(is_equal_approx(bola.velocidade_lado, d.velocidade_lado_ceu) and is_equal_approx(bola.velocidade_queda, d.velocidade_queda_ceu), "no Expert: %.0f de lado e %.0f descendo" % [bola.velocidade_lado, bola.velocidade_queda])
	tempo = 0.0
	while is_instance_valid(bola) and not bola.is_queued_for_deletion() and tempo < 5.0:
		await physics_frame
		tempo += 1.0 / 60.0
	_ok(curupira.vida.atual == golpes - 1, "parado, a bola vem na diagonal e acerta em %.1f s (%d → %d)" % [tempo, golpes, curupira.vida.atual])
	await _limpar(-900.0)
	golpes = curupira.vida.atual
	cuca._soltar_bola_ceu(0)
	await _esperar(3.0)
	_ok(curupira.vida.atual == golpes - 1, "parado na parede também leva (%d → %d)" % [golpes, curupira.vida.atual])

	# 10. andando para longe dela dá para fugir (no Expert, o mais rápido), e ela estoura no chão
	await _limpar(0.0)
	golpes = curupira.vida.atual
	cuca._soltar_bola_ceu(0)
	bola = _bolas()[0]
	while is_instance_valid(bola) and bola.estado == 0:
		await physics_frame
	_aperta(&"move_left", true)
	tempo = 0.0
	while is_instance_valid(bola) and not bola.is_queued_for_deletion() and tempo < 6.0:
		await physics_frame
		tempo += 1.0 / 60.0
	_aperta(&"move_left", false)
	_ok(curupira.vida.atual == golpes, "andando para longe, a bola não alcança (%d → %d)" % [golpes, curupira.vida.atual])
	_ok(tempo < 6.0, "e estoura no chão em %.1f s" % tempo)
	gs.dificuldade = 0

	# 10b. o ataque inteiro (duas bolas) dá para passar sem atirar, nas posições do
	# verificar_desvio e nos dois níveis, com um robô simples: corre por baixo da bola enquanto
	# ela está alta (cruza antes de ela descer), depois foge dela e dá dash se ela chegar perto.
	for dif in [0, 1]:
		gs.dificuldade = dif
		for x0 in [-890.0, -341.0, 208.0]:
			await _limpar(x0)
			golpes = curupira.vida.atual
			var fim: Array = [false]
			(func() -> void:
				await cuca._executar(&"ceu", false)
				fim[0] = true).call()
			tempo = 0.0
			while (not fim[0] or not _bolas().is_empty()) and tempo < 8.0:
				_robo()
				await physics_frame
				tempo += 1.0 / 60.0
			_aperta(&"move_left", false)
			_aperta(&"move_right", false)
			_aperta(&"dash", false)
			_ok(curupira.vida.atual == golpes, "%s, x = %.0f: o robô passou pelas duas bolas sem atirar (%d → %d)" % [["Normal", "Expert"][dif], x0, golpes, curupira.vida.atual])
	gs.dificuldade = 0

	# 11. a bola aguenta dois tiros de Folha e estoura no terceiro, sem carregar o especial
	await _limpar(0.0)
	carga_antes = curupira.carga.atual
	cuca._soltar_bola_ceu(0)
	bola = _bolas()[0]
	bola.alvo = null
	bola.global_position.x = curupira.global_position.x
	var tiros: Array = [0]
	bola.hurtbox.golpe_recebido.connect(func(_q: int, _de: Node) -> void: tiros[0] += 1)
	_aperta(&"aim_up", true)
	_aperta(&"attack_basic", true)
	var vivo_com_dois: bool = false
	tempo = 0.0
	while is_instance_valid(bola) and tempo < 2.0:
		if tiros[0] == 2 and not bola.is_queued_for_deletion():
			vivo_com_dois = true
		await physics_frame
		tempo += 1.0 / 60.0
	_aperta(&"attack_basic", false)
	_aperta(&"aim_up", false)
	_ok(vivo_com_dois, "com dois tiros a bola continua")
	_ok(not is_instance_valid(bola) and tiros[0] == 3, "estoura no terceiro tiro (%d tiros)" % tiros[0])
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
