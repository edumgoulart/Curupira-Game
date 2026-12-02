class_name PainelFase
extends CanvasLayer
## Painel que abre quando o Curupira entra na área de um chefe no mapa do mundo: mostra o chefe,
## e ali se escolhe o ataque básico, o especial e a dificuldade antes de lutar (GDD: os ataques só
## trocam antes da fase, nunca durante a luta). Substitui a antiga tela de seleção de fase; a lógica
## de escolha veio do antigo level_select (apagado).
## Só aparecem os ataques liberados: os iniciais + os dos chefes já derrotados
## (campo fase_que_libera de cada ataque no catálogo).
## Fica com process_mode "sempre" e pausa o mapa enquanto está aberto.
##
## Cada ataque tem uma ficha: a foto (VitrineAtaque: o Curupira usando o ataque na garrafa do
## treino), a descrição do .tres e os números calculados dos dados (TextoAtaque).

signal lutar(id_area: String)
signal fechou

const CATALOGO: CatalogoAtaques = preload("res://dados/ataques/catalogo.tres")
## Quantas fases a luta tem, mostrado embaixo do botão da dificuldade (contado das fases do
## chefe no .tres, porque muda de chefe para chefe: a Mula tem uma fase só no Expert).
const NOMES_FASES := ["Uma fase", "Duas fases", "Três fases", "Quatro fases"]
## Cores dos números da ficha: o rótulo em dourado, como os títulos, e o valor em creme.
const COR_ROTULO: Color = Color(1.0, 0.8, 0.34)
const COR_VALOR: Color = Color(0.96, 0.92, 0.8)
const TAMANHO_NUMEROS: int = 24

var _id_area: String = ""
var _chefe: ChefeData
var _basicos: Array[AtaqueData] = []
var _especiais: Array[EspecialData] = []
var _i_basico: int = 0
var _i_especial: int = 0
## O analógico troca um por empurrão (o direcional e o teclado vão por _setas).
var _analogico := AnalogicoMenu.new()

@onready var titulo: Label = %Titulo
@onready var situacao: Label = %Situacao
@onready var basico: Button = %Basico
@onready var especial: Button = %Especial
@onready var vitrine_basico: VitrineAtaque = %VitrineBasico
@onready var vitrine_especial: VitrineAtaque = %VitrineEspecial
@onready var descricao_basico: Label = %DescricaoBasico
@onready var descricao_especial: Label = %DescricaoEspecial
@onready var numeros_basico: GridContainer = %NumerosBasico
@onready var numeros_especial: GridContainer = %NumerosEspecial
@onready var aviso: Label = %AtaquesAviso
@onready var dificuldade: Button = %Dificuldade
@onready var detalhe_dificuldade: Label = %DetalheDificuldade
@onready var botao_lutar: Button = %Lutar


func _ready() -> void:
	visible = false
	# A (ou clique) troca para o próximo; ◀ / ▶ no direcional ou no teclado troca para os lados.
	# O analógico vai pelo _input.
	basico.pressed.connect(_trocar_basico.bind(1))
	especial.pressed.connect(_trocar_especial.bind(1))
	basico.gui_input.connect(_setas.bind(_trocar_basico))
	especial.gui_input.connect(_setas.bind(_trocar_especial))
	dificuldade.pressed.connect(_trocar_dificuldade.bind(1))
	dificuldade.gui_input.connect(_setas.bind(_trocar_dificuldade))


## Abre o painel do chefe da área.
func abrir(id_area: String, chefe: ChefeData) -> void:
	_id_area = id_area
	_chefe = chefe
	titulo.text = chefe.nome
	situacao.text = _situacao(chefe)
	_basicos.assign(CATALOGO.basicos.filter(func(a: AtaqueData) -> bool: return GameState.liberado(a.fase_que_libera)))
	_especiais.assign(CATALOGO.especiais.filter(func(e: EspecialData) -> bool: return GameState.liberado(e.fase_que_libera)))
	_i_basico = _indice_equipado(_basicos, GameState.basico_equipado)
	_i_especial = _indice_equipado(_especiais, GameState.especial_equipado)
	aviso.visible = _basicos.size() < CATALOGO.basicos.size() or _especiais.size() < CATALOGO.especiais.size()
	_atualizar_textos()
	# As fotos começam do zero a cada vez que o painel abre (sem tiro parado no ar da última vez).
	vitrine_basico.reiniciar()
	vitrine_especial.reiniciar()
	_analogico.reiniciar()
	get_tree().paused = true
	visible = true
	# Foco no "Lutar!": dá para entrar direto na luta apertando A de novo.
	botao_lutar.grab_focus()


func fechar() -> void:
	visible = false
	get_tree().paused = false
	fechou.emit()


## O analógico esquerdo, de lado, troca o ataque e a dificuldade um por empurrão (AnalogicoMenu).
## Fica no _input, antes dos botões, para acompanhar o analógico mesmo com o foco em outro botão.
func _input(event: InputEvent) -> void:
	if not visible or not AnalogicoMenu.e_horizontal(event):
		return
	var passo: int = _analogico.passo(event)
	var foco: Control = get_viewport().gui_get_focus_owner()
	var trocar: Callable
	if foco == basico:
		trocar = _trocar_basico
	elif foco == especial:
		trocar = _trocar_especial
	elif foco == dificuldade:
		trocar = _trocar_dificuldade
	else:
		return  # "Lutar!" e "Voltar ao mapa": o próprio Godot leva o foco de um para o outro
	if passo != 0:
		trocar.call(passo)
	get_viewport().set_input_as_handled()  # e o foco não pula para o lado


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# B no controle / Esc no teclado fecha e volta a andar no mapa.
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		fechar()


func _situacao(chefe: ChefeData) -> String:
	var palavra: String = "derrotado" if chefe.artigo == "o" else "derrotada"
	if GameState.concluiu_expert(chefe.id_progresso):
		return "%s · Expert" % palavra.capitalize()
	if GameState.concluiu(chefe.id_progresso):
		return palavra.capitalize()
	if chefe.id_progresso == GameState.BOSS:
		return "Quem prendeu os seres da floresta nos chips"
	return "Ainda presa ao chip da máquina" if chefe.artigo == "a" else "Ainda preso ao chip da máquina"


## Posição do ataque equipado na lista de liberados; se não estiver (ou não houver escolha), o primeiro.
func _indice_equipado(lista: Array, caminho: String) -> int:
	for i in lista.size():
		if lista[i].resource_path == caminho:
			return i
	return 0


func _setas(event: InputEvent, trocar: Callable) -> void:
	if event.is_action_pressed("ui_left"):
		trocar.call(-1)
		get_viewport().set_input_as_handled()  # impede o foco de pular para outro botão
	elif event.is_action_pressed("ui_right"):
		trocar.call(1)
		get_viewport().set_input_as_handled()


func _trocar_basico(passo: int) -> void:
	if _basicos.size() < 2:
		return
	_i_basico = wrapi(_i_basico + passo, 0, _basicos.size())
	_salvar_escolha()


func _trocar_especial(passo: int) -> void:
	if _especiais.size() < 2:
		return
	_i_especial = wrapi(_i_especial + passo, 0, _especiais.size())
	_salvar_escolha()


func _trocar_dificuldade(passo: int) -> void:
	if _dificuldade_fixa():
		return  # a Máquina não tem dificuldade: "Calculada", não dá para mexer
	var nova: int = wrapi(GameState.dificuldade + passo, 0, GameState.NOMES_DIFICULDADE.size())
	GameState.escolher_dificuldade(nova as GameState.Dificuldade)
	_atualizar_textos()


func _salvar_escolha() -> void:
	GameState.equipar(_basicos[_i_basico].resource_path, _especiais[_i_especial].resource_path)
	_atualizar_textos()


func _atualizar_textos() -> void:
	var b: AtaqueData = _basicos[_i_basico]
	var e: EspecialData = _especiais[_i_especial]
	if _dificuldade_fixa():
		var maquina := _chefe as MaquinaData
		dificuldade.text = "Dificuldade: " + maquina.texto_dificuldade
		detalhe_dificuldade.text = maquina.detalhe_dificuldade
	else:
		dificuldade.text = "Dificuldade: " + _com_setas(GameState.nome_dificuldade(), GameState.NOMES_DIFICULDADE.size())
		detalhe_dificuldade.text = _detalhe_dificuldade()
	basico.text = "Básico: " + _com_setas(b.nome, _basicos.size())
	especial.text = "Especial: " + _com_setas(e.nome, _especiais.size())
	descricao_basico.text = b.descricao
	descricao_especial.text = e.descricao
	_preencher(numeros_basico, TextoAtaque.numeros_basico(b, e.carga_necessaria))
	_preencher(numeros_especial, TextoAtaque.numeros_especial(e))
	vitrine_basico.mostrar_basico(b)
	vitrine_especial.mostrar_especial(e)


## Uma linha por número: rótulo à esquerda e valor à direita (o valor quebra linha se precisar).
func _preencher(grade: GridContainer, linhas: Array[PackedStringArray]) -> void:
	for filho in grade.get_children():
		grade.remove_child(filho)
		filho.queue_free()
	for linha in linhas:
		grade.add_child(_texto_numero(linha[0], COR_ROTULO))
		var valor: Label = _texto_numero(linha[1], COR_VALOR)
		valor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		valor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		grade.add_child(valor)


func _texto_numero(texto: String, cor: Color) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_color_override("font_color", cor)
	rotulo.add_theme_font_size_override("font_size", TAMANHO_NUMEROS)
	return rotulo


## A Máquina não tem Normal/Expert (pedido do Eduardo): o botão mostra uma piada e não troca.
func _dificuldade_fixa() -> bool:
	return _chefe is MaquinaData


## O que a dificuldade escolhida muda nesta luta, lido das fases do chefe:
## "Duas fases · mais combos", "Uma fase · mais rápido · mais vida".
func _detalhe_dificuldade() -> String:
	var fases: Array[FaseChefe] = _chefe.fases_para(GameState.dificuldade)
	var n: int = clampi(fases.size(), 1, NOMES_FASES.size())
	var partes: Array[String] = [NOMES_FASES[n - 1]]
	if GameState.dificuldade == GameState.Dificuldade.EXPERT:
		if fases.any(func(f: FaseChefe) -> bool: return not f.combos.is_empty() and f.chance_combo > 0.0):
			partes.append("mais combos")
		if fases.any(func(f: FaseChefe) -> bool: return f.ritmo > 1.0):
			partes.append("mais rápido")
		if _chefe.vida_extra_expert > 0:
			partes.append("mais vida")
	return " · ".join(partes)


## Setas só quando há o que escolher.
func _com_setas(nome: String, opcoes: int) -> String:
	return "‹  %s  ›" % nome if opcoes > 1 else nome


func _on_lutar_pressed() -> void:
	get_tree().paused = false
	lutar.emit(_id_area)


func _on_voltar_pressed() -> void:
	fechar()
