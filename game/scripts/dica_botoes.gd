class_name DicaBotoes
extends RichTextLabel
## Texto de dica com o ícone do botão no lugar do nome: o modelo "{jump} pular" aparece como
## [ícone do A] pular no controle de Xbox, [✕] pular no de PlayStation e [ESPAÇO] pular no
## teclado. Troca sozinho quando a pessoa passa do teclado para o controle (autoload Controles).
##
## As chaves aceitas estão no controles.gd: as ações do Input Map (jump, attack_basic, dash...),
## "mover", "diagonal", "confirmar" e "voltar".
##
## Para as telas que já tinham um Label de dica, DicaBotoes.substituir(label) troca o Label por
## um DicaBotoes no mesmo lugar e com a mesma aparência, sem mexer na cena.

## Texto com as chaves dos botões.
@export_multiline var modelo: String = "":
	set(valor):
		modelo = valor
		if is_node_ready():
			_mostrar()
@export var alinhamento: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER


func _ready() -> void:
	bbcode_enabled = true
	fit_content = true
	scroll_active = false
	# os ícones são pixel art pequena ampliada: sem filtro, senão borram
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	Controles.mudou.connect(_mostrar)
	_mostrar()


func _mostrar() -> void:
	# a fonte de pixel tem 12 px de linha: o ícone amplia na mesma escala dela
	var escala: int = maxi(1, roundi(get_theme_font_size("normal_font_size") / 12.0))
	var corpo: String = Controles.bbcode(modelo, escala)
	match alinhamento:
		HORIZONTAL_ALIGNMENT_CENTER: text = "[center]%s[/center]" % corpo
		HORIZONTAL_ALIGNMENT_RIGHT: text = "[right]%s[/right]" % corpo
		_: text = corpo


## Põe um DicaBotoes no lugar do Label (mesmo pai, posição, tamanho, cor e fonte) e apaga o Label.
## O texto do Label vira o modelo.
static func substituir(label: Label) -> DicaBotoes:
	var dica := DicaBotoes.new()
	dica.name = label.name
	dica.modelo = label.text
	dica.alinhamento = label.horizontal_alignment
	dica.visible = label.visible
	dica.layout_mode = label.layout_mode
	dica.size_flags_horizontal = label.size_flags_horizontal
	dica.size_flags_vertical = label.size_flags_vertical
	dica.custom_minimum_size = label.custom_minimum_size
	for lado in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		dica.set_anchor(lado, label.get_anchor(lado))
		dica.set_offset(lado, label.get_offset(lado))
	dica.grow_horizontal = label.grow_horizontal
	dica.grow_vertical = label.grow_vertical
	dica.autowrap_mode = label.autowrap_mode
	dica.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if label.has_theme_color_override("font_color"):
		dica.add_theme_color_override("default_color", label.get_theme_color("font_color"))
	if label.has_theme_font_size_override("font_size"):
		dica.add_theme_font_size_override("normal_font_size", label.get_theme_font_size("font_size"))
	if label.has_theme_font_override("font"):
		dica.add_theme_font_override("normal_font", label.get_theme_font("font"))
	var pai: Node = label.get_parent()
	var indice: int = label.get_index()
	var dono: Node = label.owner
	var unico: bool = label.unique_name_in_owner
	pai.remove_child(label)
	label.queue_free()
	pai.add_child(dica)
	pai.move_child(dica, indice)
	dica.owner = dono
	dica.unique_name_in_owner = unico
	return dica
