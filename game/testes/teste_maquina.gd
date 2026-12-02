extends SceneTree
## Teste da Máquina sem dificuldade e com duas vidas (headless). Confere:
##   - o painel do mapa mostra a dificuldade fixa e não deixa trocar;
##   - vida e fases iguais no Normal e no Expert;
##   - a barra sem entalhe; ao zerar a primeira vida, a falsa derrota (para o ataque, limpa a
##     tela, não leva dano, toca a "transicao", fica estragada) e a segunda barra cheia;
##   - a carta de derrota conta só a primeira vida antes e as duas depois;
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


func _ok(cond: bool, texto: String) -> void:
	print(("  ok    " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas += 1


func _initialize() -> void:
	var dados: Resource = load("res://dados/chefes/maquina.tres")
	print("== dados")
	_ok(dados.vida_para(0) == dados.vida_para(1), "mesma vida no Normal e no Expert: %d" % dados.vida_para(1))
	_ok(dados.fases_para(0).size() == 2 and dados.fases_para(1).size() == 2, "duas fases nas duas escolhas")
	_ok(dados.vida_segunda_fase == 1500, "segunda barra: %d" % dados.vida_segunda_fase)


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
				_ok(_chefe.vida.maximo == 1000, "primeira barra: %d" % _chefe.vida.maximo)
				_ok(_chefe.limiares_fase().is_empty(), "barra sem entalhe")
			# Espera um ataque começar e zera a vida no meio dele.
			if _quadro > 3 and _chefe.ataque_atual != &"":
				print("  zerando no meio de ", _chefe.ataque_atual)
				_chefe.vida.perder(400)
				_ok(is_equal_approx(_chefe.progresso_derrota(), 0.4), "carta, 1ª vida: %.2f" % _chefe.progresso_derrota())
				_ok(_chefe.limiares_derrota().is_empty(), "carta, 1ª vida: sem entalhe")
				_chefe.take_damage(10000, null)
				_marca = _quadro
				_etapa = 1
		1:
			# Falsa derrota: nada de ataque nem de dano até voltar.
			if _quadro == _marca + 5:
				_ok(_derrotas == 0, "não derrotou de verdade")
				_ok(not _chefe.derrotado, "derrotado voltou a false")
				_ok(_chefe.estado_luta == 2, "em transição")
				_ok(_chefe.estragada, "visual estragado")
				_ok(String(_chefe.sprite.animation) == "transicao", "animação: " + String(_chefe.sprite.animation))
				_ok(root.get_tree().get_nodes_in_group("ataques_chefe").is_empty(), "tela limpa")
				var antes: int = _chefe.vida.atual
				_chefe.take_damage(50, null)
				_ok(_chefe.vida.atual == antes, "não leva dano na transição")
			if _chefe.ataque_atual != &"" or not root.get_tree().get_nodes_in_group("ataques_chefe").is_empty():
				_ataques_na_transicao += 1
			if _chefe.vida.maximo == 1500 and _barra.fracao > 0.0 and _barra.fracao < 1.0 and _etapa == 1 and _quadro % 10 == 0:
				print("  barra enchendo: %.2f" % _barra.fracao)
			if _chefe.estado_luta != 2 and _quadro > _marca + 5:
				print("  voltou no quadro ", _quadro, " (", (_quadro - _marca) / 60.0, " s)")
				_ok(_ataques_na_transicao == 0, "nenhum ataque na transição")
				_ok(_chefe.vida.maximo == 1500 and _chefe.vida.atual == 1500, "segunda barra cheia: %d" % _chefe.vida.atual)
				_ok(is_equal_approx(_barra.fracao, 1.0), "HUD cheio: %.2f" % _barra.fracao)
				_ok(_chefe.fase == 1, "fase 2")
				_ok(_chefe.hurtbox.ligada, "volta a levar dano")
				_marca = _quadro
				_etapa = 2
		2:
			if _chefe.ataque_atual != &"" and _quadro > _marca + 30:
				print("  fase 2 atacando: ", _chefe.ataque_atual)
				_chefe.vida.perder(750)
				_ok(is_equal_approx(_chefe.progresso_derrota(), 0.7), "carta, 2ª vida: %.2f" % _chefe.progresso_derrota())
				_ok(_chefe.limiares_derrota().size() == 1 and is_equal_approx(_chefe.limiares_derrota()[0], 0.6), "carta, 2ª vida: entalhe em 0,6")
				_chefe.take_damage(10000, null)
				_marca = _quadro
				_etapa = 3
		3:
			if _quadro == _marca + 10:
				_ok(_derrotas == 1 and _chefe.derrotado, "segunda barra zerada: derrota de verdade")
				print("FIM, falhas: ", _falhas)
				quit(1 if _falhas > 0 else 0)
	if _quadro > 60 * 60:
		_ok(false, "passou do tempo na etapa %d" % _etapa)
		quit(1)
	return false
