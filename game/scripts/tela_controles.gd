extends Control
## Tela de Controles (Opções > Controles): mostra a tecla e o botão de cada ação e deixa trocar.
## Escolhe-se a ação e a coluna (teclado ou controle), aperta A / Enter e depois a tecla ou o botão
## novo. Se ele já era de outra ação, as duas trocam (TrocaControles). Quem guarda é o
## Configuracoes, e as dicas do jogo mudam na hora.
##
## Montada por código (sem .tscn) e sempre aberta por cima das Opções, que somem enquanto ela está
## aberta. Fecha com Voltar, B, Esc ou Start, avisando pelo sinal "fechou".
##
## Escolhendo uma tecla: Esc cancela (menos na Pausa, que pode ser o Esc); sem apertar nada em
## ESPERA segundos, cancela sozinho (é o jeito de cancelar no controle, já que qualquer botão vale).
## No controle, as direções não trocam: ficam no direcional e no analógico.

signal fechou

## Segundos esperando a tecla nova antes de desistir.
const ESPERA: float = 5.0
## Segundos ignorando o que chega logo depois de apertar (o próprio A / Enter que abriu a escolha).
const GUARDA: float = 0.2
## Quantas vezes ampliar os ícones (a fonte das linhas tem 36 px = 3 × 12).
const ESCALA: int = 3
const COR_TITULO: Color = Color(0.96, 0.4, 0.16)
const COR_CABECALHO: Color = Color(0.96, 0.78, 0.3)
const COR_AVISO: Color = Color(0.75, 0.7, 0.62)
const TEMA: String = "res://dados/tema_menus.tres"

## Botões de cada ação: {acao: [botão do teclado, botão do controle]}.
var _botoes: Dictionary = {}
## Ação esperando a tecla nova (&"" = nenhuma) e em qual coluna.
var _ouvindo: StringName = &""
var _ouvindo_controle: bool = false
var _tempo: float = 0.0
var _guarda: float = 0.0
## Ícones ampliados, por nome.
var _cache: Dictionary = {}
var _aviso: RichTextLabel
var _restaurar: Button
var _voltar: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	theme = load(TEMA)
	_montar()
	Controles.mudou.connect(_atualizar)
	_atualizar()
	(_botoes[TrocaControles.ACOES[0]][0] as Button).grab_focus()


func _montar() -> void:
	var painel := PanelContainer.new()
	painel.name = "Painel"
	painel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	painel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	painel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(painel)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 12)
	painel.add_child(caixa)
	caixa.add_child(_rotulo("Controles", 60, COR_TITULO, HORIZONTAL_ALIGNMENT_CENTER))

	var grade := GridContainer.new()
	grade.name = "Grade"
	grade.columns = 3
	grade.add_theme_constant_override("h_separation", 28)
	grade.add_theme_constant_override("v_separation", 6)
	caixa.add_child(grade)
	grade.add_child(Control.new())
	grade.add_child(_rotulo("Teclado", 36, COR_CABECALHO, HORIZONTAL_ALIGNMENT_CENTER))
	grade.add_child(_rotulo("Controle", 36, COR_CABECALHO, HORIZONTAL_ALIGNMENT_CENTER))
	for acao: StringName in TrocaControles.ACOES:
		grade.add_child(_rotulo(TrocaControles.NOMES[acao], 32, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT))
		var par: Array[Button] = []
		for controle: bool in [false, true]:
			var b := _botao_de_tecla()
			b.name = "%s_%s" % [acao, "controle" if controle else "teclado"]
			b.pressed.connect(_escolher.bind(acao, controle))
			b.focus_entered.connect(_dica_do_foco.bind(acao, controle))
			grade.add_child(b)
			par.append(b)
		if acao in TrocaControles.SO_TECLADO:
			par[1].disabled = true
		_botoes[acao] = par

	_aviso = RichTextLabel.new()
	_aviso.name = "Aviso"
	_aviso.bbcode_enabled = true
	_aviso.fit_content = true
	_aviso.scroll_active = false
	_aviso.custom_minimum_size = Vector2(0, 48)
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso.add_theme_font_size_override("normal_font_size", 28)
	_aviso.add_theme_color_override("default_color", COR_AVISO)
	caixa.add_child(_aviso)

	var rodape := HBoxContainer.new()
	rodape.add_theme_constant_override("separation", 24)
	caixa.add_child(rodape)
	_restaurar = Button.new()
	_restaurar.name = "Restaurar"
	_restaurar.text = "Restaurar padrão"
	_restaurar.custom_minimum_size = Vector2(0, 72)
	_restaurar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_restaurar.pressed.connect(_on_restaurar)
	_restaurar.focus_entered.connect(_dica_padrao)
	rodape.add_child(_restaurar)
	_voltar = Button.new()
	_voltar.name = "Voltar"
	_voltar.text = "Voltar"
	_voltar.custom_minimum_size = Vector2(0, 72)
	_voltar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_voltar.pressed.connect(_fechar)
	_voltar.focus_entered.connect(_dica_padrao)
	rodape.add_child(_voltar)


func _rotulo(texto: String, tamanho: int, cor: Color, alinhamento: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = alinhamento
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	return l


## Botão baixo (o ícone tem 39 px), com a mesma cara dos outros botões do tema.
func _botao_de_tecla() -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(280, 0)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_font_size_override("font_size", 28)
	var tema: Theme = load(TEMA)
	for estado: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		if not tema.has_stylebox(estado, "Button"):
			continue
		var estilo: StyleBox = tema.get_stylebox(estado, "Button").duplicate()
		estilo.content_margin_top = 6.0
		estilo.content_margin_bottom = 8.0
		b.add_theme_stylebox_override(estado, estilo)
	return b


## Redesenha os ícones de todas as ações (teclado e controle da família atual).
func _atualizar() -> void:
	var familia: String = Controles.familia_para_mostrar()
	for acao: StringName in TrocaControles.ACOES:
		for i in 2:
			var controle: bool = i == 1
			var b: Button = _botoes[acao][i]
			if acao == _ouvindo and controle == _ouvindo_controle:
				b.icon = null
				b.text = "aperte..."
				continue
			var e: InputEvent = TrocaControles.principal(acao, controle)
			var tex: Texture2D = null if e == null else _icone(Controles.icone_do_evento(e, familia))
			b.icon = tex
			b.text = "" if tex != null else ("—" if e == null else Controles.rotulo_do_evento(e))
			b.modulate = Color(1, 1, 1, 0.55) if b.disabled else Color.WHITE


func _icone(nome: String) -> Texture2D:
	if nome == "":
		return null
	if _cache.has(nome):
		return _cache[nome]
	var caminho: String = Controles.PASTA_ICONES + nome + ".png"
	if not ResourceLoader.exists(caminho):
		return null
	var img: Image = (load(caminho) as Texture2D).get_image()
	img.resize(img.get_width() * ESCALA, img.get_height() * ESCALA, Image.INTERPOLATE_NEAREST)
	var tex := ImageTexture.create_from_image(img)
	_cache[nome] = tex
	return tex


# --- escolhendo a tecla nova ---

func _escolher(acao: StringName, controle: bool) -> void:
	if _ouvindo != &"":
		return
	_ouvindo = acao
	_ouvindo_controle = controle
	_tempo = ESPERA
	_guarda = GUARDA
	_atualizar()
	_dica_ouvindo()


func _process(delta: float) -> void:
	if _ouvindo == &"":
		return
	_guarda -= delta
	var antes: int = ceili(_tempo)
	_tempo -= delta
	if _tempo <= 0.0:
		_parar()
		_dizer("Ficou como estava.")
	elif ceili(_tempo) != antes:
		_dica_ouvindo()


## Enquanto espera a tecla, tudo que chega é dela: nada navega no menu nem pausa o jogo.
func _input(event: InputEvent) -> void:
	if _ouvindo == &"":
		return
	if event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	if _guarda > 0.0 or not event.is_pressed() or event.is_echo():
		return
	var esc: bool = event is InputEventKey and (event.physical_keycode == KEY_ESCAPE or event.keycode == KEY_ESCAPE)
	var cancela: bool = esc and not (_ouvindo == &"pause" and not _ouvindo_controle)
	if cancela:
		_parar()
		_dizer("Ficou como estava.")
		return
	if not TrocaControles.evento_aceito(event, _ouvindo_controle):
		return
	var acao: StringName = _ouvindo
	var controle: bool = _ouvindo_controle
	var novo: InputEvent = TrocaControles.limpo(event)
	var resultado: Dictionary = Configuracoes.trocar_controle(acao, novo, controle)
	_parar()
	_contar_troca(acao, novo, controle, resultado)


func _parar() -> void:
	var acao: StringName = _ouvindo
	var controle: bool = _ouvindo_controle
	_ouvindo = &""
	_atualizar()
	if acao != &"":
		(_botoes[acao][1 if controle else 0] as Button).grab_focus()


# --- o texto embaixo ---

func _contar_troca(acao: StringName, novo: InputEvent, controle: bool, resultado: Dictionary) -> void:
	var familia: String = Controles.familia_para_mostrar()
	var icone_novo: String = Controles.bbcode_do_evento(novo, familia, ESCALA)
	var texto: String = "%s agora é %s." % [TrocaControles.NOMES[acao], icone_novo]
	var outra: StringName = resultado.outra
	if outra != &"":
		var recebeu: InputEvent = resultado.recebeu
		if recebeu != null:
			texto += " %s ficou com %s." % [TrocaControles.NOMES[outra], Controles.bbcode_do_evento(recebeu, familia, ESCALA)]
		else:
			texto += " Saiu de %s." % TrocaControles.NOMES[outra]
	_dizer(texto)


func _dica_ouvindo() -> void:
	var o_que: String = "o botão" if _ouvindo_controle else "a tecla"
	var texto: String = "Aperte %s para %s" % [o_que, TrocaControles.NOMES[_ouvindo]]
	if not _ouvindo_controle and _ouvindo != &"pause":
		texto += "  ·  %s cancela" % Controles.bbcode_do_icone("tecla_escape", ESCALA)
	texto += "  ·  %d" % ceili(_tempo)
	_dizer(texto)


func _dica_do_foco(acao: StringName, controle: bool) -> void:
	if _ouvindo != &"":
		return
	if controle and acao in TrocaControles.SO_TECLADO:
		_dizer("No controle, as direções ficam no direcional e no analógico.")
	else:
		_dica_padrao()


func _dica_padrao() -> void:
	if _ouvindo != &"":
		return
	var confirmar: String
	var voltar: String
	if Controles.usando_controle():
		confirmar = Controles.bbcode_do_icone(Controles.tipo + "_0", ESCALA)
		voltar = Controles.bbcode_do_icone(Controles.tipo + "_1", ESCALA)
	else:
		confirmar = Controles.bbcode_do_icone("tecla_enter", ESCALA)
		voltar = Controles.bbcode_do_icone("tecla_escape", ESCALA)
	_dizer("%s trocar  ·  %s voltar" % [confirmar, voltar])


func _dizer(texto: String) -> void:
	_aviso.text = "[center]%s[/center]" % texto


# --- botões de baixo ---

func _on_restaurar() -> void:
	Configuracoes.restaurar_controles()
	_dizer("Todas as teclas e botões voltaram ao padrão.")


func _unhandled_input(event: InputEvent) -> void:
	if _ouvindo != &"":
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_fechar()


func _fechar() -> void:
	fechou.emit()
	queue_free()
