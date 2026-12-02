extends SceneTree
## Teste da Máquina sem dificuldade e com duas vidas (headless). Confere:
##   - o painel do mapa mostra a dificuldade fixa e não deixa trocar;
##   - vida e fases iguais no Normal e no Expert;
##   - a barra sem entalhe; ao zerar a primeira vida, a falsa derrota (para o ataque, limpa a
##     tela, os tiros batem sem tirar vida, toca a "transicao", fica estragada, o alarme entra,
##     ela desliga, o olho acende, a barra nova enche e ela fala) e a segunda barra cheia;
##   - na segunda vida: anda no trilho, o piso salta em 3 ondas (uma parede por vez) e os drones
##     saem e explodem;
##   - a carta de derrota conta só a primeira vida antes e as duas depois, com o retrato e as
##     frases da Máquina quebrada na segunda;
##   - só a segunda vida zerada derrota de verdade.
## Rodar com o editor fechado (ou numa cópia de game/):
##   godot --headless --path game --fixed-fps 60 --disable-vsync --script res://testes/teste_maquina.gd

var _falhas: int = 0
var _quadro: int = 0
var _etapa: int = 0
var _nivel: Node
var _cur: Node
var _chefe: Node
var _barra: Node
var _derrotas: int = 0
var _marca: int = 0
var _ataques_na_transicao: int = 0
var _desligou: bool = false
var _falou: bool = false
var _vistos: Dictionary = {}
var _lado_inicial: float = 0.0
var _trocas_de_lado: int = 0
var _placas_vistas: Dictionary = {}
var _placas_fechadas: bool = false  # o primeiro ataque de pistões já acabou
var _max_drones: int = 0
var _drones_explodiram: bool = false


func _ok(cond: bool, texto: String) -> void:
	print(("  ok    " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas += 1


func _initialize() -> void:
	var dados: Resource = load("res://dados/chefes/maquina.tres")
	print("== dados")
	_ok(dados.vida_para(0) == dados.vida_para(1), "mesma vida no Normal e no Expert: %d" % dados.vida_para(1))
	_ok(dados.fases_para(0).size() == 2 and dados.fases_para(1).size() == 2, "duas fases nas duas escolhas")
	_ok(dados.vida_segunda_fase == 1200, "segunda barra: %d" % dados.vida_segunda_fase)


## No primeiro quadro: os autoloads já leram o save (o GameState do _initialize ainda não).
func _painel_e_luta() -> void:
	var gs: Node = root.get_node("GameState")
	var dados: Resource = load("res://dados/chefes/maquina.tres")
	print("== painel do mapa")
	var painel: Node = load("res://scenes/painel_fase.tscn").instantiate()
	root.add_child(painel)
	gs.dificuldade = 1
	painel.abrir("maquina", dados)
	var botao: Button = painel.get_node("%Dificuldade")
	print("  ", botao.text, " / ", painel.get_node("%DetalheDificuldade").text)
	_ok(botao.text.contains(dados.texto_dificuldade), "mostra a piada")
	painel._trocar_dificuldade(1)
	_ok(gs.dificuldade == 1, "não troca a dificuldade")
	painel.abrir("mula", load("res://dados/chefes/mula.tres"))
	_ok(botao.text.contains("Expert"), "na Mula continua Normal/Expert: " + botao.text)
	painel.fechar()
	painel.queue_free()
	paused = false

	print("== luta (Expert escolhido)")
	_nivel = load("res://scenes/level4.tscn").instantiate()
	root.add_child(_nivel)
	current_scene = _nivel
	_cur = _nivel.find_child("Curupira", true, false)
	for n in _nivel.get_children():
		if n.has_method("limiares_fase"):
			_chefe = n
	_barra = _nivel.find_child("Chefe", true, false)
	_chefe.chefe_derrotado.connect(func() -> void: _derrotas += 1)
	_chefe.fase_mudou.connect(func(f: int) -> void: print("  fase -> ", f, " (quadro ", _quadro, ")"))


func _physics_process(_delta: float) -> bool:
	_quadro += 1
	if _quadro == 1:
		_painel_e_luta()
		return false
	_cur._tempo_invencivel = 999.0
	match _etapa:
		0:
			if _quadro == 3:
				_ok(_chefe.vida.maximo == 800, "primeira barra: %d" % _chefe.vida.maximo)
				_ok(_chefe.limiares_fase().is_empty(), "barra sem entalhe")
			# Espera um ataque começar e zera a vida no meio dele.
			if _quadro > 3 and _chefe.ataque_atual != &"":
				print("  zerando no meio de ", _chefe.ataque_atual)
				_chefe.vida.perder(400)
				_ok(is_equal_approx(_chefe.progresso_derrota(), 0.5), "carta, 1ª vida: %.2f" % _chefe.progresso_derrota())
				_ok(_chefe.limiares_derrota().is_empty(), "carta, 1ª vida: sem entalhe")
				_chefe.take_damage(10000, null)
				_marca = _quadro
				_etapa = 1
		1:
			# Falsa derrota: nada de ataque nem de perda de vida até voltar.
			if _quadro == _marca + 5:
				_ok(_derrotas == 0, "não derrotou de verdade")
				_ok(not _chefe.derrotado, "derrotado voltou a false")
				_ok(_chefe.estado_luta == 2, "em transição")
				_ok(_chefe.estragada, "visual estragado")
				_ok(String(_chefe.sprite.animation) == "transicao", "animação: " + String(_chefe.sprite.animation))
				_ok(_contar("ataques_chefe", "") == 0, "tela limpa")
				_ok(is_instance_valid(_chefe._alarme), "alarme na sala")
				_ok(_chefe.hurtbox.ligada, "os tiros ainda batem")
				var antes: int = _chefe.vida.atual
				_chefe.take_damage(50, null)
				_ok(_chefe.vida.atual == antes, "não perde vida na transição")
			if _chefe.ataque_atual != &"" or _contar("ataques_chefe", "") > 0:
				_ataques_na_transicao += 1
			if _chefe.sprite.modulate.r < 0.5 and not _desligou:
				_desligou = true
				print("  desligou no quadro ", _quadro - _marca)
			if not _falou:
				for n in current_scene.get_children():
					if n.has_method("falar") and n.has_signal("terminou"):
						_falou = true
						print("  falou no quadro ", _quadro - _marca, ": ", n.get_child(0).get_child(0).get_child(0).text)
			if _chefe.vida.maximo == 1200 and _barra.fracao > 0.0 and _barra.fracao < 1.0 and _quadro % 10 == 0:
				print("  barra enchendo: %.2f" % _barra.fracao)
			if _chefe.estado_luta != 2 and _quadro > _marca + 5:
				print("  voltou no quadro ", _quadro, " (", (_quadro - _marca) / 60.0, " s)")
				_ok(_ataques_na_transicao == 0, "nenhum ataque na transição")
				_ok(_desligou, "desligou (escureceu)")
				_ok(_chefe._brilho_olho.visible, "olho aceso")
				_ok(_falou, "falou no balão")
				_ok(_chefe.vida.maximo == 1200 and _chefe.vida.atual == 1200, "segunda barra cheia: %d" % _chefe.vida.atual)
				_ok(is_equal_approx(_barra.fracao, 1.0), "HUD cheio: %.2f" % _barra.fracao)
				_ok(_chefe.fase == 1, "fase 2")
				_chefe._d.chance_trocar_lado = 1.0  # para ver ela andar já no primeiro intervalo
				_lado_inicial = signf(_chefe.global_position.x)
				_marca = _quadro
				_etapa = 2
		2:
			# Segunda vida: espera ver drones, as 3 ondas do piso e ela trocando de lado.
			if _chefe.ataque_atual != &"" and not _vistos.has(_chefe.ataque_atual):
				_vistos[_chefe.ataque_atual] = true
				print("  fase 2: ", _chefe.ataque_atual, " (x = ", _chefe.global_position.x, ")")
			if signf(_chefe.global_position.x) != _lado_inicial and absf(_chefe.global_position.x) > 600.0:
				_trocas_de_lado += 1
				_lado_inicial = signf(_chefe.global_position.x)
				print("  trocou de lado: x = ", _chefe.global_position.x, ", olhando para a direita: ", _chefe.olhando_para_direita())
			# Placas de um ataque de pistões só (para no fim do primeiro).
			if not _placas_vistas.is_empty() and _chefe.ataque_atual != &"pistoes":
				_placas_fechadas = true
			if _chefe.ataque_atual == &"pistoes" and not _placas_fechadas:
				for no in get_nodes_in_group("ataques_chefe"):
					if no.get_script() and no.get_script().resource_path.ends_with("placa_maquina.gd"):
						_placas_vistas[no.get_instance_id()] = true
			var drones: int = _contar("ataques_chefe", "drone_maquina.gd")
			_max_drones = maxi(_max_drones, drones)
			if _max_drones > 0 and drones == 0:
				_drones_explodiram = true
			if _vistos.has(&"drones") and _vistos.has(&"pistoes") and _drones_explodiram and _trocas_de_lado >= 2 and _chefe.ataque_atual == &"":
				_ok(_max_drones == 3, "três drones: %d" % _max_drones)
				_ok(_drones_explodiram, "os drones explodiram")
				# 30 placas de parede a parede, uma parede por onda, 3 ondas = 90 (na primeira vida, 60).
				_ok(_placas_vistas.size() >= 85 and _placas_vistas.size() <= 95, "placas em 3 ondas, uma parede por vez: %d" % _placas_vistas.size())
				_ok(_trocas_de_lado >= 2, "andou no trilho: %d vezes" % _trocas_de_lado)
				_chefe.vida.perder(600)
				_ok(is_equal_approx(_chefe.progresso_derrota(), 0.7), "carta, 2ª vida: %.2f" % _chefe.progresso_derrota())
				_ok(_chefe.limiares_derrota().size() == 1 and is_equal_approx(_chefe.limiares_derrota()[0], 0.6), "carta, 2ª vida: entalhe em 0,6")
				_ok(_chefe.retrato_derrota_atual().resource_path.ends_with("_maquina_2.png"), "carta, 2ª vida: retrato quebrado")
				_ok(_chefe.frases_derrota_atuais().size() == 5, "carta, 2ª vida: frases pesadas")
				_chefe.take_damage(10000, null)
				_marca = _quadro
				_etapa = 3
		3:
			if _quadro == _marca + 10:
				_ok(_derrotas == 1 and _chefe.derrotado, "segunda barra zerada: derrota de verdade")
				_ok(not is_instance_valid(_chefe._alarme) or _chefe._alarme._apagada, "alarme apagando")
				print("FIM, falhas: ", _falhas)
				quit(1 if _falhas > 0 else 0)
	if _quadro > 60 * 150:
		_ok(false, "passou do tempo na etapa %d (vistos %s, trocas %d, drones %d, placas %d)" % [_etapa, _vistos.keys(), _trocas_de_lado, _max_drones, _placas_vistas.size()])
		quit(1)
	return false


## Quantos nodes do grupo estão na cena (com o script terminado em "script", se dado).
func _contar(grupo: String, script: String) -> int:
	var n: int = 0
	for no in get_nodes_in_group(grupo):
		if no.is_queued_for_deletion():
			continue
		if script == "" or (no.get_script() and no.get_script().resource_path.ends_with(script)):
			n += 1
	return n
