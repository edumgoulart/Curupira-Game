extends Control
## Créditos: aparecem depois que o chefe final é derrotado (GDD). Voltam ao menu principal.
## O texto vem do CreditosData (dados/creditos.tres) e é montado aqui, uma Label por linha, dentro
## de uma área que sobe sozinha. ↑/↓ (direcional, analógico, setas ou W/S) rolam na mão e param a
## subida automática. A licença do Godot é lida do próprio motor, então sai sempre a certa.

const COR_TITULO := Color(1, 0.8, 0.34, 1)
const COR_APAGADA := Color(0.8, 0.77, 0.66, 1)
## Tamanhos múltiplos de 12, a altura da fonte em pixel (TDD 11.3).
const FONTE_NORMAL: int = 36
const FONTE_PEQUENA: int = 24
## Velocidade da rolagem na mão (px/s).
const VELOCIDADE_MAO: float = 900.0

@export var dados: CreditosData

var _posicao: float = 0.0
var _espera: float = 0.0
var _na_mao: bool = false


func _ready() -> void:
	Audio.tocar_trilha(&"tema")
	_montar()
	_espera = dados.espera if dados else 0.0
	%Voltar.grab_focus()


func _process(delta: float) -> void:
	var rolagem: ScrollContainer = %Rolagem
	var barra: VScrollBar = rolagem.get_v_scroll_bar()
	var fim: float = maxf(0.0, barra.max_value - barra.page)
	var eixo: float = Input.get_axis("ui_up", "ui_down")
	if not is_zero_approx(eixo):
		_na_mao = true
		_posicao += eixo * VELOCIDADE_MAO * delta
	elif not _na_mao and dados:
		if _espera > 0.0:
			_espera -= delta
		else:
			_posicao += dados.velocidade * delta
	_posicao = clampf(_posicao, 0.0, fim)
	rolagem.scroll_vertical = roundi(_posicao)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_voltar_pressed()


func _montar() -> void:
	if dados == null:
		return
	for linha: String in dados.texto.split("\n"):
		linha = linha.strip_edges()
		if linha.is_empty():
			_espaco(FONTE_PEQUENA)
		elif linha.begins_with("# "):
			_espaco(FONTE_NORMAL)
			_linha(linha.substr(2), FONTE_NORMAL, COR_TITULO)
		elif linha.begins_with("> "):
			_linha(linha.substr(2), FONTE_PEQUENA, COR_APAGADA)
		elif linha == "@licenca_godot":
			_licenca_godot()
		else:
			_linha(linha, FONTE_NORMAL, Color.WHITE)
	# espaço no fim para a última linha não parar colada no botão
	_espaco(FONTE_NORMAL * 2)


## O texto do motor vem quebrado em linhas de ~78 letras: junta cada parágrafo numa linha só (a
## Label quebra na largura do painel). As linhas de copyright, no primeiro parágrafo, ficam
## separadas.
func _licenca_godot() -> void:
	var paragrafos: PackedStringArray = Engine.get_license_text().strip_edges().split("\n\n")
	for i: int in paragrafos.size():
		if i == 0:
			for copyright: String in paragrafos[i].split("\n"):
				_linha(copyright, FONTE_PEQUENA, COR_APAGADA)
		else:
			_espaco(FONTE_PEQUENA / 2)
			_linha(paragrafos[i].replace("\n", " "), FONTE_PEQUENA, COR_APAGADA)


func _linha(texto: String, tamanho: int, cor: Color) -> void:
	var label := Label.new()
	label.text = texto
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", tamanho)
	label.add_theme_color_override("font_color", cor)
	%Linhas.add_child(label)


func _espaco(altura: int) -> void:
	var espaco := Control.new()
	espaco.custom_minimum_size = Vector2(0, altura)
	espaco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	%Linhas.add_child(espaco)


func _on_voltar_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
