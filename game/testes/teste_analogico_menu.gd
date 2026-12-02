extends SceneTree
## Teste do analógico nos menus do mapa (headless), pedido do Eduardo: "quando eu uso o joystick
## para selecionar o ataque, ele fica bugadaço". Empurra o analógico como um de verdade (o valor
## sobe aos poucos, treme no fim e volta ao meio, um evento por quadro) e conta quantas vezes a
## opção troca e o foco anda. Cada empurrão tem que trocar uma vez só (antes: umas 13).
##   Painel do chefe: Básico, Especial e Dificuldade; segurar o analógico e mudar de linha; empurrão
##   na diagonal para baixo (muda de linha, não troca); o foco entre "Lutar!" e "Voltar ao mapa"; e
##   o direcional e o teclado, que continuam um por toque.
##   Conversa do mapa: a escolha da pergunta (ex.: "Treinar com o Saci?").
## Os eventos saem como um controle de número APARELHO: se houver um controle de verdade ligado (o 0),
## a tremedeira dele não se mistura com a do teste (o AnalogicoMenu guarda uma posição por controle).
## Só não mexer nele enquanto o teste roda: o foco entre "Lutar!" e "Voltar" é a navegação do próprio
## Godot, que junta todos os controles.
## Não cobre o analógico já empurrado quando o painel abre (AnalogicoMenu.reiniciar): headless não
## tem controle ligado.
## Trocar o ataque e a dificuldade salva o jogo: o save.cfg do começo volta no fim (como no
## teste_painel.gd).
## Imprime "FALHA" em cada conferência que não bate e "FIM" no final.
##   godot --headless --path game --fixed-fps 60 --disable-vsync --script res://testes/teste_analogico_menu.gd

const SAVE: String = "user://save.cfg"
## Número do controle simulado: longe do 0, que é o de verdade, se tiver um ligado.
const APARELHO: int = 5
## Um empurrão de verdade: sobe aos poucos, treme no fim e volta ao meio.
const EMPURRAO: Array[float] = [0.15, 0.35, 0.55, 0.75, 0.9, 1.0, 0.99, 1.0, 0.98, 1.0, 0.99, 1.0, 0.97, 1.0, 0.7, 0.4, 0.1, 0.0]

var painel: Node
var dialogo: Node
var gs: Node
var falhas: int = 0
## Um item por quadro: InputEvent (é mandado), Callable (roda) ou null (espera).
var _fila: Array = []
var _quadro: int = 0
var _trocas: int = 0
var _focos: int = 0
var _estado: String = ""
var _foco: Control = null
## Onde o Básico estava antes dos empurrões (começa no ataque equipado no save).
var _basico_antes: int = 0
var _tinha_save: bool = false
var _save_antes := PackedByteArray()


func _initialize() -> void:
	gs = root.get_node("GameState")
	_tinha_save = FileAccess.file_exists(SAVE)
	if _tinha_save:
		_save_antes = FileAccess.get_file_as_bytes(SAVE)
	painel = load("res://scenes/painel_fase.tscn").instantiate()
	root.add_child(painel)


func _process(_delta: float) -> bool:
	_quadro += 1
	if _quadro == 1:
		# No primeiro quadro: o GameState já leu o save (no _initialize ainda não).
		_montar_fila()
		return false
	if not _fila.is_empty():
		var item: Variant = _fila.pop_front()
		if item is InputEvent:
			Input.parse_input_event(item)
		elif item is Callable:
			(item as Callable).call()
	_acompanhar()
	if _fila.is_empty():
		if dialogo != null:
			dialogo.free()
		_restaurar_save()
		print("FIM  (", falhas, " falhas)")
		quit(1 if falhas > 0 else 0)
	return false


func _montar_fila() -> void:
	# Sem citar as classes pelo nome: no modo --script este arquivo compila antes dos autoloads.
	var mula: Resource = load("res://dados/chefes/mula.tres")
	print("controles ligados de verdade: ", Input.get_connected_joypads())
	gs.concluidas.assign(["fase1", "fase2", "fase3"])
	_fila.append(func() -> void:
		painel.abrir("mula", mula)
		_ok(painel._basicos.size() == 4, "4 básicos liberados (para dar o que trocar)"))
	_focar(painel.basico)
	_fila.append(func() -> void: _basico_antes = painel._i_basico)
	_empurrar(JOY_AXIS_LEFT_X, 1.0)
	_empurrar(JOY_AXIS_LEFT_X, 1.0)
	_conferir(2, 0, "Básico: 2 empurrões para a direita trocam o ataque 2 vezes")
	_fila.append(func() -> void:
		var esperado: int = (_basico_antes + 2) % painel._basicos.size()
		_ok(painel._i_basico == esperado, "Básico: andou dois para a direita (de %d para %d)" % [_basico_antes, painel._i_basico]))
	_focar(painel.especial)
	_empurrar(JOY_AXIS_LEFT_X, -1.0)
	_conferir(1, 0, "Especial: 1 empurrão para a esquerda troca 1 vez")
	_focar(painel.dificuldade)
	_empurrar(JOY_AXIS_LEFT_X, 1.0)
	_empurrar(JOY_AXIS_LEFT_X, 1.0)
	_conferir(2, 0, "Dificuldade: 2 empurrões trocam 2 vezes")

	# Segurando para a direita no Básico e indo para o Especial: a tremedeira lá não troca.
	_focar(painel.basico)
	for v: float in EMPURRAO.slice(0, 7):
		_fila.append(_eixo(JOY_AXIS_LEFT_X, v))
	_fila.append(func() -> void: painel.especial.grab_focus())
	for v: float in [0.98, 1.0, 0.97, 1.0, 0.99]:
		_fila.append(_eixo(JOY_AXIS_LEFT_X, v))
	_conferir(1, 1, "segurando o analógico e mudando de linha: só o empurrão do Básico troca")
	for v: float in [0.7, 0.4, 0.1, 0.0]:
		_fila.append(_eixo(JOY_AXIS_LEFT_X, v))
	_conferir(0, 0, "soltando o analógico: não troca")

	# Diagonal para baixo, puxando um pouco para a direita: muda de linha e não troca o ataque.
	_focar(painel.basico)
	var diagonal: Array = [[0.1, 0.15], [0.3, 0.4], [0.45, 0.6], [0.55, 0.75], [0.6, 0.8], [0.62, 0.78], [0.6, 0.8], [0.3, 0.3], [0.0, 0.0]]
	for par: Array in diagonal:
		_fila.append(_eixo(JOY_AXIS_LEFT_Y, par[1]))
		_fila.append(_eixo(JOY_AXIS_LEFT_X, par[0]))
	_conferir(0, 1, "diagonal para baixo no Básico: vai para o Especial sem trocar o ataque")
	_fila.append(func() -> void: _ok(root.gui_get_focus_owner() == painel.especial, "diagonal para baixo: foco no Especial"))

	# "Lutar!" e "Voltar ao mapa": o analógico leva o foco de um para o outro, uma vez por empurrão.
	_focar(painel.botao_lutar)
	_empurrar(JOY_AXIS_LEFT_X, 1.0)
	_conferir(0, 1, "no Lutar!, empurrão para a direita vai para o Voltar")
	_empurrar(JOY_AXIS_LEFT_X, -1.0)
	_conferir(0, 1, "no Voltar, empurrão para a esquerda volta para o Lutar!")

	# O direcional e o teclado continuam um por toque.
	_focar(painel.basico)
	_botao(JOY_BUTTON_DPAD_RIGHT)
	_conferir(1, 0, "Básico: direcional para a direita troca 1 vez")
	_tecla(KEY_LEFT)
	_conferir(1, 0, "Básico: seta esquerda do teclado troca 1 vez")

	# A conversa do mapa, com pergunta.
	_fila.append(func() -> void:
		painel.fechar()
		painel.queue_free()
		painel = null
		dialogo = load("res://scenes/dialogo_mapa.tscn").instantiate()
		root.add_child(dialogo)
		var conversa: Resource = load("res://scripts/conversa_data.gd").new()
		conversa.falas.assign(["Saci: Bora treinar?"])
		conversa.pergunta = "Treinar com o Saci?"
		conversa.opcoes.assign(["Treinar", "Agora não"])
		dialogo.abrir(conversa)
		dialogo._perguntar()
		_zerar())
	_empurrar(JOY_AXIS_LEFT_X, 1.0)
	_empurrar(JOY_AXIS_LEFT_X, 1.0)
	_empurrar(JOY_AXIS_LEFT_X, 1.0)
	_conferir(3, 0, "conversa: 3 empurrões trocam a resposta 3 vezes")
	_fila.append(func() -> void: _ok(dialogo._opcao == 1, "conversa: parou na segunda resposta (%d)" % dialogo._opcao))
	_botao(JOY_BUTTON_DPAD_LEFT)
	_conferir(1, 0, "conversa: direcional para a esquerda troca 1 vez")


# --- passos da fila ---------------------------------------------------------------------------

func _eixo(eixo: JoyAxis, valor: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.device = APARELHO
	e.axis = eixo
	e.axis_value = valor
	return e


func _empurrar(eixo: JoyAxis, sinal: float) -> void:
	for v: float in EMPURRAO:
		_fila.append(_eixo(eixo, v * sinal))


func _botao(botao: JoyButton) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.device = APARELHO
		e.button_index = botao
		e.pressed = apertado
		_fila.append(e)


func _tecla(tecla: Key) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = tecla
		e.physical_keycode = tecla
		e.pressed = apertado
		_fila.append(e)


## Põe o foco num botão e começa a contar dali.
func _focar(botao: Control) -> void:
	_fila.append(func() -> void:
		botao.grab_focus()
		_zerar())


## Espera os eventos chegarem e confere quantas trocas e quantos passos do foco houve desde a
## última conferência.
func _conferir(trocas: int, focos: int, texto: String) -> void:
	_fila.append_array([null, null, null])
	_fila.append(func() -> void:
		var foco: Control = root.gui_get_focus_owner()
		_ok(_trocas == trocas and _focos == focos, "%s (trocou %d, o foco andou %d, está em %s)" % [texto, _trocas, _focos, foco.name if foco else "nada"])
		_zerar())


# --- contagem ---------------------------------------------------------------------------------

## O que o jogador vê escolhido: os três botões do painel ou a resposta da conversa.
func _estado_atual() -> String:
	if painel != null and is_instance_valid(painel):
		return "%s|%s|%s" % [painel.basico.text, painel.especial.text, painel.dificuldade.text]
	if dialogo != null:
		return str(dialogo._opcao)
	return ""


func _acompanhar() -> void:
	var estado: String = _estado_atual()
	if estado != _estado:
		_trocas += 1
		_estado = estado
	var foco: Control = root.gui_get_focus_owner()
	if foco != _foco:
		_focos += 1
		_foco = foco


func _zerar() -> void:
	_estado = _estado_atual()
	_foco = root.gui_get_focus_owner()
	_trocas = 0
	_focos = 0


func _ok(cond: bool, txt: String) -> void:
	print(("OK    " if cond else "FALHA ") + txt)
	if not cond:
		falhas += 1


func _restaurar_save() -> void:
	if _tinha_save:
		var arquivo := FileAccess.open(SAVE, FileAccess.WRITE)
		arquivo.store_buffer(_save_antes)
		arquivo.close()
	elif FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
