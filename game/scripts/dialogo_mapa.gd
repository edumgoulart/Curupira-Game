class_name DialogoMapa
extends CanvasLayer
## Caixa de conversa do mapa do mundo, embaixo da tela. Mostra uma fala por vez, com o texto
## aparecendo letra a letra. A / Espaço: se o texto ainda está aparecendo, mostra inteiro; senão,
## passa para a próxima fala. B / Esc fecha. No fim, avisa com o sinal "terminou".
## Não pausa o jogo (a criatura continua mexendo); o mapa trava o Curupira enquanto ela está aberta.
##
## Pergunta (ConversaData.pergunta e opcoes, ex.: o Saci chamando para treinar): depois da última
## fala aparecem as respostas lado a lado. O direcional (ou A/D) escolhe, A confirma e B / Esc responde a última
## (a do "não"). A escolha sai no sinal "escolheu", logo antes de "terminou".

signal terminou
## Índice da resposta escolhida na pergunta do fim da conversa (só quando ela tem pergunta).
signal escolheu(indice: int)

## Letras por segundo. Só visual.
const LETRAS_POR_SEGUNDO: float = 45.0
const COR_CURUPIRA: Color = Color(0.55, 0.85, 0.42)
const COR_CRIATURA: Color = Color(1.0, 0.7, 0.32)
const COR_OPCAO: Color = Color(0.96, 0.92, 0.8, 0.55)
const COR_OPCAO_ESCOLHIDA: Color = Color(1.0, 0.85, 0.35)
const DICA_CONTINUAR: String = "{confirmar} continuar"
const DICA_ESCOLHER: String = "{mover} escolher  ·  {confirmar} confirmar"

var aberto: bool = false
var _falas: Array[String] = []
var _indice: int = 0
var _tween: Tween
var _conversa: ConversaData
## true enquanto as respostas da pergunta estão na tela.
var _perguntando: bool = false
var _opcao: int = 0
## O analógico escolhe a resposta um por empurrão (o direcional e as teclas, um por toque).
var _analogico := AnalogicoMenu.new()
var _linha_opcoes: HBoxContainer

@onready var quem: Label = %Quem
@onready var texto: Label = %Texto
## Dica do botão (DicaBotoes, posto no lugar do Label da cena).
var dica: DicaBotoes


func _ready() -> void:
	visible = false
	dica = DicaBotoes.substituir($Caixa/Margem/Linhas/Dica)
	# Linha das respostas: montada aqui, entre o texto e a dica, para não mexer na cena.
	_linha_opcoes = HBoxContainer.new()
	_linha_opcoes.name = "Opcoes"
	_linha_opcoes.alignment = BoxContainer.ALIGNMENT_CENTER
	_linha_opcoes.add_theme_constant_override("separation", 64)
	_linha_opcoes.visible = false
	dica.add_sibling(_linha_opcoes)
	dica.get_parent().move_child(_linha_opcoes, dica.get_index())


func abrir(conversa: ConversaData) -> void:
	if conversa == null or conversa.falas.is_empty():
		return
	_conversa = conversa
	_falas = conversa.falas
	_indice = 0
	_perguntando = false
	_linha_opcoes.visible = false
	dica.modelo = DICA_CONTINUAR
	aberto = true
	visible = true
	_mostrar()


func _unhandled_input(event: InputEvent) -> void:
	if not aberto:
		return
	if _perguntando:
		_escolher(event)
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
		get_viewport().set_input_as_handled()
		if texto.visible_ratio < 1.0:
			_tween.kill()
			texto.visible_ratio = 1.0
		else:
			_indice += 1
			if _indice < _falas.size():
				_mostrar()
			elif _tem_pergunta():
				_perguntar()
			else:
				fechar()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _tem_pergunta():
			escolheu.emit(_conversa.opcoes.size() - 1)
		fechar()


func fechar() -> void:
	aberto = false
	visible = false
	_perguntando = false
	terminou.emit()


func _tem_pergunta() -> bool:
	return _conversa != null and not _conversa.opcoes.is_empty()


## A pergunta toma o lugar da fala e as respostas aparecem embaixo; começa na primeira.
func _perguntar() -> void:
	_perguntando = true
	_opcao = 0
	_analogico.reiniciar()
	quem.text = ""
	texto.text = _conversa.pergunta
	texto.visible_ratio = 1.0
	# tira da linha na hora: o queue_free só apaga no fim do quadro, e as respostas da pergunta
	# anterior ainda contariam como filhas em _pintar_opcoes (4 rótulos para 2 respostas)
	for filho in _linha_opcoes.get_children():
		_linha_opcoes.remove_child(filho)
		filho.queue_free()
	for resposta in _conversa.opcoes:
		var rotulo := Label.new()
		rotulo.text = resposta
		_linha_opcoes.add_child(rotulo)
	_linha_opcoes.visible = true
	dica.modelo = DICA_ESCOLHER
	_pintar_opcoes()


func _escolher(event: InputEvent) -> void:
	var n: int = _conversa.opcoes.size()
	if AnalogicoMenu.e_horizontal(event):
		var lado: int = _analogico.passo(event)
		if lado != 0:
			_opcao = (_opcao + lado + n) % n
			_pintar_opcoes()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_opcao = (_opcao - 1 + n) % n
		_pintar_opcoes()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_opcao = (_opcao + 1) % n
		_pintar_opcoes()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
		escolheu.emit(_opcao)
		fechar()
	elif event.is_action_pressed("ui_cancel"):
		escolheu.emit(n - 1)
		fechar()
	else:
		return
	get_viewport().set_input_as_handled()


## A resposta escolhida fica amarela, com setinhas dos lados; as outras, apagadas.
func _pintar_opcoes() -> void:
	for i in _linha_opcoes.get_child_count():
		var rotulo: Label = _linha_opcoes.get_child(i)
		var resposta: String = _conversa.opcoes[i]
		rotulo.text = "› %s ‹" % resposta if i == _opcao else resposta
		rotulo.add_theme_color_override("font_color", COR_OPCAO_ESCOLHIDA if i == _opcao else COR_OPCAO)


## "Quem: texto" -> nome em cima, colorido (Curupira verde, criatura laranja), e o texto embaixo.
func _mostrar() -> void:
	var fala: String = _falas[_indice]
	var dois_pontos: int = fala.find(":")
	var nome: String = fala.substr(0, dois_pontos).strip_edges() if dois_pontos > 0 else ""
	quem.text = nome
	quem.add_theme_color_override("font_color", COR_CURUPIRA if nome == "Curupira" else COR_CRIATURA)
	texto.text = fala.substr(dois_pontos + 1).strip_edges() if dois_pontos > 0 else fala
	texto.visible_ratio = 0.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(texto, "visible_ratio", 1.0, texto.text.length() / LETRAS_POR_SEGUNDO)
