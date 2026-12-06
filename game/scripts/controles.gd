extends Node
## Autoload "Controles": descobre se a pessoa está jogando no teclado ou no controle (e qual
## controle) e dá o ícone de cada botão para as dicas na tela. Muda durante o jogo: apertou uma
## tecla, as dicas mostram o teclado; mexeu no controle, mostram o controle. Quem mostra as dicas
## é o DicaBotoes, que escuta o sinal "mudou".
##
## Por que pela POSIÇÃO do botão: o Godot (com a base de controles do SDL) chama de botão 0 o de
## baixo em qualquer controle conhecido. Ele é o A no Xbox, o ✕ no PlayStation e o B no Nintendo.
## Então o Input Map não muda; só o desenho do ícone muda conforme a família do controle.
##
## Famílias: "xbox", "playstation", "nintendo" (Switch, 3DS...) e "generico" (qualquer outro: o
## ícone mostra os quatro botões em losango com o da posição certa aceso, o que serve para
## qualquer controle). A família vem do nome e do fabricante que o sistema informa.
##
## Ícones: assets/pixel/ui/botoes/ (gerador, botoes_px.js). Quando a pessoa troca uma tecla na tela
## de Controles (TrocaControles), o Configuracoes emite "mudou" e as dicas mostram a tecla nova.

## Avisa que a pessoa trocou de teclado para controle (ou de controle), para as dicas se refazerem.
signal mudou

const PASTA_ICONES: String = "res://assets/pixel/ui/botoes/"
const TECLADO: String = "teclado"
## Quanto o analógico precisa andar para contar como "está usando o controle" (evita o drift).
const ZONA_MORTA: float = 0.5
## Fabricantes (vendor id USB) de cada família, para quando o nome não diz.
const FABRICANTES: Dictionary = {1118: "xbox", 1356: "playstation", 1406: "nintendo"}
## Pedaços do nome do controle que dizem a família (o nome vem em minúsculas).
const NOMES_FAMILIA: Dictionary = {
	"playstation": ["playstation", "dualsense", "dualshock", "ps5", "ps4", "ps3", "sony"],
	"nintendo": ["nintendo", "switch", "joy-con", "joycon", "pro controller", "3ds", "wii"],
	"xbox": ["xbox", "xinput", "x-box", "microsoft", "steam deck", "steam controller"],
}
## Ícone de cada botão do controle (JoyButton) e de cada eixo (JoyAxis, com o sinal).
const ICONE_BOTAO: Dictionary = {
	JOY_BUTTON_A: "0", JOY_BUTTON_B: "1", JOY_BUTTON_X: "2", JOY_BUTTON_Y: "3",
	JOY_BUTTON_START: "start", JOY_BUTTON_LEFT_SHOULDER: "l1", JOY_BUTTON_RIGHT_SHOULDER: "r1",
	JOY_BUTTON_BACK: "back", JOY_BUTTON_GUIDE: "guide", JOY_BUTTON_LEFT_STICK: "l3",
	JOY_BUTTON_RIGHT_STICK: "r3", JOY_BUTTON_MISC1: "misc", JOY_BUTTON_TOUCHPAD: "touchpad",
	JOY_BUTTON_PADDLE1: "p1", JOY_BUTTON_PADDLE2: "p2", JOY_BUTTON_PADDLE3: "p3", JOY_BUTTON_PADDLE4: "p4",
}
## Família usada na tela de Controles quando a pessoa está no teclado e não há controle ligado.
const FAMILIA_PADRAO: String = "xbox"
const ICONE_DIRECIONAL: Dictionary = {
	JOY_BUTTON_DPAD_UP: "cima", JOY_BUTTON_DPAD_DOWN: "baixo",
	JOY_BUTTON_DPAD_LEFT: "esquerda", JOY_BUTTON_DPAD_RIGHT: "direita",
}
## Dicas que juntam duas ações: no teclado aparecem as duas teclas; no controle, um ícone só.
const COMBINADAS: Dictionary = {
	"mover": {"acoes": ["move_left", "move_right"], "controle": "dpad_lados", "junta": ""},
	"diagonal": {"acoes": ["aim_up", "move_right"], "controle": "dpad_cima_direita", "junta": "+"},
	"diagonal_baixo": {"acoes": ["crouch", "move_right"], "controle": "dpad_baixo_direita", "junta": "+"},
}
## Apelidos usados nos textos.
const APELIDOS: Dictionary = {"confirmar": "jump", "voltar": "ui_cancel"}

## "teclado" ou a família do controle em uso.
var tipo: String = TECLADO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_ao_conectar)
	# Controle é o jeito principal de jogar: se já tem um ligado, as dicas começam nele.
	var ligados: Array[int] = Input.get_connected_joypads()
	if not ligados.is_empty():
		tipo = familia(ligados[0])


func _input(event: InputEvent) -> void:
	if (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		_trocar(TECLADO)
	elif event is InputEventJoypadButton and event.is_pressed():
		_trocar(familia(event.device))
	elif event is InputEventJoypadMotion and absf(event.axis_value) > ZONA_MORTA:
		_trocar(familia(event.device))


func usando_controle() -> bool:
	return tipo != TECLADO


## Família do controle pelo fabricante e, se não der, pelo nome.
func familia(dispositivo: int) -> String:
	var info: Dictionary = Input.get_joy_info(dispositivo)
	var fabricante: int = int(info.get("vendor_id", 0))
	if FABRICANTES.has(fabricante):
		return FABRICANTES[fabricante]
	return familia_pelo_nome(Input.get_joy_name(dispositivo))


static func familia_pelo_nome(nome: String) -> String:
	var n: String = nome.to_lower()
	for f: String in NOMES_FAMILIA:
		for pedaco: String in NOMES_FAMILIA[f]:
			if n.contains(pedaco):
				return f
	return "generico"


## Troca os {acao} do texto pelos ícones (BBCode para RichTextLabel). escala = quantas vezes
## ampliar o ícone; use a mesma da fonte (tamanho da fonte / 12) para os pixels baterem.
## Ex.: "{jump} pular" -> "[img=39x39]res://.../xbox_0.png[/img] pular".
## Aceita ações do Input Map, as combinadas (mover, diagonal, diagonal_baixo) e os apelidos (confirmar, voltar).
func bbcode(modelo: String, escala: int = 3) -> String:
	var saida: String = ""
	var i: int = 0
	while i < modelo.length():
		var abre: int = modelo.find("{", i)
		if abre < 0:
			saida += modelo.substr(i)
			break
		var fecha: int = modelo.find("}", abre)
		if fecha < 0:
			saida += modelo.substr(i)
			break
		saida += modelo.substr(i, abre - i)
		saida += _icones(modelo.substr(abre + 1, fecha - abre - 1), escala)
		i = fecha + 1
	return saida


## Nomes dos ícones (sem a pasta) de uma ação, para o tipo atual. Vazio se não achou.
func icones_da_acao(acao: String) -> Array[String]:
	acao = APELIDOS.get(acao, acao)
	if COMBINADAS.has(acao):
		var c: Dictionary = COMBINADAS[acao]
		if usando_controle():
			return [c.controle] as Array[String]
		var lista: Array[String] = []
		for a: String in c.acoes:
			lista.append_array(icones_da_acao(a))
		return lista
	if not InputMap.has_action(acao):
		return [] as Array[String]
	var eventos: Array[InputEvent] = InputMap.action_get_events(acao)
	# no controle, botão antes de eixo (as direções têm o direcional e o analógico)
	if usando_controle():
		for e in eventos:
			if e is InputEventJoypadButton and icone_do_evento(e, tipo) != "":
				return [icone_do_evento(e, tipo)] as Array[String]
		for e in eventos:
			if e is InputEventJoypadMotion and icone_do_evento(e, tipo) != "":
				return [icone_do_evento(e, tipo)] as Array[String]
		return [] as Array[String]
	for e in eventos:
		if e is InputEventKey and icone_do_evento(e, tipo) != "":
			return [icone_do_evento(e, tipo)] as Array[String]
	return [] as Array[String]


## Nome do ícone (sem a pasta) de uma tecla, botão ou eixo, para a família de controle dada.
## Vazio se o evento não tem ícone possível (o arquivo pode não existir: ver rotulo_do_evento).
func icone_do_evento(e: InputEvent, familia_controle: String) -> String:
	if e is InputEventKey:
		var codigo: Key = tecla_visivel(e)
		return "" if codigo == KEY_NONE else "tecla_" + nome_da_tecla(codigo)
	if e is InputEventJoypadButton:
		var b: int = e.button_index
		if ICONE_DIRECIONAL.has(b):
			return "dpad_" + ICONE_DIRECIONAL[b]
		if ICONE_BOTAO.has(b):
			return "%s_%s" % [familia_controle, ICONE_BOTAO[b]]
		return ""
	if e is InputEventJoypadMotion:
		match e.axis:
			JOY_AXIS_TRIGGER_LEFT: return "%s_l2" % familia_controle
			JOY_AXIS_TRIGGER_RIGHT: return "%s_r2" % familia_controle
			JOY_AXIS_LEFT_X: return "dpad_" + ("direita" if e.axis_value > 0 else "esquerda")
			JOY_AXIS_LEFT_Y: return "dpad_" + ("baixo" if e.axis_value > 0 else "cima")
	return ""


## Texto para quando falta o desenho (tecla rara): o nome que o Godot dá, em maiúsculas.
func rotulo_do_evento(e: InputEvent) -> String:
	if e is InputEventKey:
		return OS.get_keycode_string(tecla_visivel(e)).to_upper()
	if e is InputEventJoypadButton:
		return "BOTÃO %d" % e.button_index
	if e is InputEventJoypadMotion:
		return "EIXO %d" % e.axis
	return "?"


## A tecla como ela aparece no teclado da pessoa. O Input Map guarda a POSIÇÃO da tecla
## (physical_keycode); o sistema diz qual letra está naquele lugar (AZERTY, ABNT2...). Sem tela
## (testes headless) o sistema não sabe o layout e fica a posição mesmo.
func tecla_visivel(k: InputEventKey) -> Key:
	if k.physical_keycode == KEY_NONE:
		return k.keycode
	if DisplayServer.get_name() != "headless":
		var no_layout: Key = DisplayServer.keyboard_get_keycode_from_physical(k.physical_keycode)
		if no_layout != KEY_NONE:
			return no_layout
	return k.physical_keycode


## Nome do arquivo da tecla: o nome do Godot em minúsculas, com "_" no lugar do espaço ("kp_0");
## letra fora do ASCII vira "u" + o código ("u199" é o Ç). O gerador usa a mesma regra.
static func nome_da_tecla(codigo: Key) -> String:
	var nome: String = OS.get_keycode_string(codigo).to_lower().replace(" ", "_")
	for letra in nome:
		if not letra in "abcdefghijklmnopqrstuvwxyz0123456789_":
			return "u%d" % codigo
	return nome if nome != "" else "u%d" % codigo


## Família para desenhar os botões do controle mesmo com a pessoa no teclado (tela de Controles):
## a do controle em uso, a do primeiro ligado ou a do Xbox.
func familia_para_mostrar() -> String:
	if usando_controle():
		return tipo
	var ligados: Array[int] = Input.get_connected_joypads()
	return familia(ligados[0]) if not ligados.is_empty() else FAMILIA_PADRAO


## Imagem [img] (BBCode) de um ícone pelo nome, ou "[TEXTO]" se o arquivo não existe.
func bbcode_do_icone(nome: String, escala: int, texto_se_faltar: String = "") -> String:
	var caminho: String = PASTA_ICONES + nome + ".png"
	if nome == "" or not ResourceLoader.exists(caminho):
		return "[%s]" % (texto_se_faltar if texto_se_faltar != "" else nome.trim_prefix("tecla_").to_upper())
	var tex: Texture2D = load(caminho)
	return "[img=%dx%d]%s[/img]" % [tex.get_width() * escala, tex.get_height() * escala, caminho]


## BBCode de uma tecla ou botão específico (não de uma ação).
func bbcode_do_evento(e: InputEvent, familia_controle: String, escala: int) -> String:
	return bbcode_do_icone(icone_do_evento(e, familia_controle), escala, rotulo_do_evento(e))


func _icones(acao: String, escala: int) -> String:
	var nomes: Array[String] = icones_da_acao(acao)
	if nomes.is_empty():
		return "[%s]" % acao
	var junta: String = ""
	var nome_base: String = APELIDOS.get(acao, acao)
	if COMBINADAS.has(nome_base):
		junta = COMBINADAS[nome_base].junta
	var partes: PackedStringArray = []
	for nome in nomes:
		partes.append(bbcode_do_icone(nome, escala))
	return junta.join(partes)


func _trocar(novo: String) -> void:
	if novo != tipo:
		tipo = novo
		mudou.emit()


func _ao_conectar(dispositivo: int, conectado: bool) -> void:
	if conectado:
		_trocar(familia(dispositivo))
	elif Input.get_connected_joypads().is_empty():
		_trocar(TECLADO)
