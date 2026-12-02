extends Node2D
## Mapa do mundo, no estilo do tabuleiro do Cuphead: depois do menu principal, o Curupira anda
## pelo mapa (visto de cima, em diagonal) e escolhe o chefe indo até a área dele:
##   - Mula sem Cabeça: entra entre as árvores pegando fogo (embaixo, à esquerda);
##   - Cuca: entra na mata fechada, com névoa e a luz verde das poções (em cima, à esquerda);
##   - Boto: o encontro das águas (embaixo, à direita); vai pela praia até a ponta de areia;
##   - Máquina de IA: o prédio da empresa (em cima, à direita), atrás de um portão que só
##     abre depois que os três foram libertados (GDD: chefe final liberado após os três). No
##     caminho, a ponte alagada (Boto), o fogo (Mula) e a magia verde (Cuca) mostram quem falta.
## Na entrada aparece o nome da área; A / Espaço abre o painel com ataques e dificuldade, e de
## lá se vai para a luta. Depois da luta, o Curupira volta para a frente da área de onde saiu.
## Depois de libertada, cada criatura fica na sua área, e perto dela A / Espaço abre a conversa
## (falas em dados/mapa/conversa_<id>.tres).
## No pé da samaúma fica o Saci: a conversa termina chamando para o treino (o tutorial, uma fase
## que rola para o lado). Perdido na mata há o gorro dele (segredo do mapa); pegando e devolvendo,
## ele aparece com o gorro e, para agradecer, manda um redemoinho levar o tronco caído na trilha da
## fábrica (_saci_tira_o_tronco).
##
## Quem faz o quê: o cenário (Mundo) monta o desenho e diz onde dá para pisar; o Curupira só
## anda; este script liga os dois à câmera, ao aviso e ao painel.

const CENAS: Dictionary = {
	"mula": "res://scenes/level1.tscn",
	"cuca": "res://scenes/level2.tscn",
	"boto": "res://scenes/level3.tscn",
	"maquina": "res://scenes/level4.tscn",
}
const CHEFES: Dictionary = {
	"mula": preload("res://dados/chefes/mula.tres"),
	"cuca": preload("res://dados/chefes/cuca.tres"),
	"boto": preload("res://dados/chefes/boto.tres"),
	"maquina": preload("res://dados/chefes/maquina.tres"),
}
const CONVERSAS: Dictionary = {
	"mula": preload("res://dados/mapa/conversa_mula.tres"),
	"cuca": preload("res://dados/mapa/conversa_cuca.tres"),
	"boto": preload("res://dados/mapa/conversa_boto.tres"),
}
const CENA_TUTORIAL: String = "res://scenes/tutorial.tscn"
## O Saci antes de achar o gorro, quando o Curupira chega com ele e depois de devolver.
const CONVERSA_SACI: ConversaData = preload("res://dados/mapa/conversa_saci.tres")
const CONVERSA_SACI_ENTREGA: ConversaData = preload("res://dados/mapa/conversa_saci_entrega.tres")
const CONVERSA_SACI_GORRO: ConversaData = preload("res://dados/mapa/conversa_saci_gorro.tres")
## O Curupira achando o gorro no chão.
const CONVERSA_GORRO: ConversaData = preload("res://dados/mapa/conversa_gorro.tres")

## Aviso perto de cada barreira fora do portão (a do Boto alaga a ponte).
const AVISOS_BARREIRA: Dictionary = {
	"fase3": "A ponte está alagada\nLiberte o Boto para o rio baixar",
}
## Como cada ser aparece no aviso do portão.
const NOMES_NO_AVISO: Dictionary = {"fase1": "a Mula", "fase2": "a Cuca", "fase3": "o Boto"}

var _area_perto: String = ""
var _conversa_perto: String = ""
## "saci", "gorro" ou "": o que o A / Espaço faz aqui além das áreas e das criaturas.
var _extra_perto: String = ""
## true enquanto a conversa aberta é a do Saci (a resposta da pergunta leva ao treino).
var _falando_com_saci: bool = false
## A conversa aberta é a da entrega do gorro: no fim, o Saci tira o tronco da trilha.
var _tirar_tronco_no_fim: bool = false
## true enquanto o redemoinho leva o tronco: o Curupira fica parado e a câmera mostra o tronco.
var _tirando_tronco: bool = false

@onready var cenario: CenarioMapa = $Mundo
@onready var curupira: CurupiraMapa = $Mundo/Curupira
@onready var camera: Camera2D = $Camera
@onready var caixa_aviso: Control = %CaixaAviso
## O texto do aviso tem o ícone do botão (DicaBotoes, posto no lugar do Label da cena).
var aviso: DicaBotoes
## O aviso "Portão selado" já estava na tela no frame anterior (o som toca só quando ele aparece).
var _avisou_portao: bool = false
@onready var painel: PainelFase = $PainelFase
@onready var pausa: PausaMapa = $PausaMapa
@onready var dialogo: DialogoMapa = $DialogoMapa


func _ready() -> void:
	Audio.tocar_trilha(&"mapa")
	aviso = DicaBotoes.substituir(%Aviso)
	curupira.cenario = cenario
	curupira.position = cenario.ponto_de_partida(GameState.entrada_mapa)
	# A câmera segue o Curupira sem mostrar nada fora do mapa.
	var t: Vector2 = cenario.tamanho()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(t.x)
	camera.limit_bottom = int(t.y)
	camera.position_smoothing_enabled = curupira.ajustes.suavidade_camera > 0.0
	camera.position_smoothing_speed = curupira.ajustes.suavidade_camera
	camera.position = curupira.position + cenario.desvio_camera(curupira.position)
	camera.reset_smoothing.call_deferred()
	painel.lutar.connect(_lutar)
	dialogo.terminou.connect(_ao_terminar_conversa)
	dialogo.escolheu.connect(_ao_escolher)
	_atualizar_aviso()


func _process(_delta: float) -> void:
	# perto da OGIREP a câmera sobe um pouco, para a sede caber na tela
	camera.position = curupira.position + cenario.desvio_camera(curupira.position)
	if _tirando_tronco:
		# no meio do caminho entre o Curupira e o tronco (um pouco acima, onde ele sobe girando),
		# para mostrar os dois; com a suavização da câmera, ela vai e volta deslizando
		camera.position = (curupira.position + cenario.centro_tronco() + Vector2(0.0, -30.0 * CenarioMapa.ESCALA)) / 2.0
	cenario.ponto_curupira = curupira.position
	_atualizar_aviso()


func _unhandled_input(event: InputEvent) -> void:
	if dialogo.aberto or _tirando_tronco:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		caixa_aviso.visible = false
		pausa.abrir()
	elif _area_perto != "" and (event.is_action_pressed("ui_accept") or event.is_action_pressed("jump")):
		get_viewport().set_input_as_handled()
		caixa_aviso.visible = false
		painel.abrir(_area_perto, CHEFES[_area_perto])
	elif _conversa_perto != "" and (event.is_action_pressed("ui_accept") or event.is_action_pressed("jump")):
		get_viewport().set_input_as_handled()
		caixa_aviso.visible = false
		curupira.travar(true)
		dialogo.abrir(CONVERSAS[_conversa_perto])
	elif _extra_perto != "" and (event.is_action_pressed("ui_accept") or event.is_action_pressed("jump")):
		get_viewport().set_input_as_handled()
		caixa_aviso.visible = false
		curupira.travar(true)
		if _extra_perto == "saci":
			_falar_com_saci()
		else:
			_pegar_gorro()


func _ao_terminar_conversa() -> void:
	_falando_com_saci = false
	if _tirar_tronco_no_fim:
		_tirar_tronco_no_fim = false
		await _saci_tira_o_tronco()
	curupira.travar(false)


## Depois de receber o gorro, o Saci agradece tirando o tronco que fechava a trilha da fábrica: a
## câmera vai até o tronco, o redemoinho leva ele embora e a câmera volta para o Curupira.
func _saci_tira_o_tronco() -> void:
	_tirando_tronco = true
	curupira.travar(true)
	await get_tree().create_timer(0.4).timeout
	await cenario.tirar_tronco()
	await get_tree().create_timer(0.4).timeout
	_tirando_tronco = false


## Com o gorro na mão, a conversa é a da entrega, e o Saci já aparece com ele. No fim dela, ele tira
## o tronco da trilha (_ao_terminar_conversa).
func _falar_com_saci() -> void:
	_falando_com_saci = true
	var conversa: ConversaData = CONVERSA_SACI
	if GameState.devolveu_gorro:
		conversa = CONVERSA_SACI_GORRO
	elif GameState.achou_gorro:
		conversa = CONVERSA_SACI_ENTREGA
		_tirar_tronco_no_fim = true
		GameState.devolver_gorro()
		cenario.atualizar_gorro()
	dialogo.abrir(conversa)


func _pegar_gorro() -> void:
	GameState.pegar_gorro()
	cenario.atualizar_gorro()
	dialogo.abrir(CONVERSA_GORRO)


## Resposta da pergunta do Saci: a primeira ("Bora treinar!") leva ao treino.
func _ao_escolher(indice: int) -> void:
	if not _falando_com_saci or indice != 0:
		return
	# Lembra de onde saiu, para voltar para a frente do Saci depois do treino.
	GameState.entrada_mapa = "saci"
	get_tree().change_scene_to_file.call_deferred(CENA_TUTORIAL)


func _atualizar_aviso() -> void:
	_area_perto = cenario.entrada_em(curupira.position)
	_conversa_perto = cenario.conversa_em(curupira.position) if _area_perto == "" else ""
	_extra_perto = ""
	if _area_perto == "" and _conversa_perto == "":
		if cenario.perto_do_saci(curupira.position):
			_extra_perto = "saci"
		elif cenario.perto_do_gorro(curupira.position):
			_extra_perto = "gorro"
	if dialogo.aberto or _tirando_tronco:
		aviso.modelo = ""
	elif _area_perto != "":
		aviso.modelo = "%s\n{confirmar} entrar" % CHEFES[_area_perto].nome
	elif _conversa_perto != "":
		aviso.modelo = "%s\n{confirmar} conversar" % CONVERSAS[_conversa_perto].nome
	elif _extra_perto == "saci":
		aviso.modelo = "%s\n{confirmar} conversar" % CONVERSA_SACI.nome
	elif _extra_perto == "gorro":
		aviso.modelo = "Um gorro vermelho\n{confirmar} pegar"
	elif cenario.barreira_perto(curupira.position) != "":
		aviso.modelo = AVISOS_BARREIRA[cenario.barreira_perto(curupira.position)]
	elif cenario.perto_do_portao_trancado(curupira.position):
		aviso.modelo = "Portão selado\nFalta libertar %s" % _lista_de_nomes(cenario.faltam_para_o_portao())
		if not _avisou_portao:
			Audio.tocar_som(&"portao_trancado")
	else:
		aviso.modelo = ""
	_avisou_portao = cenario.perto_do_portao_trancado(curupira.position) and aviso.modelo.begins_with("Portão selado")
	caixa_aviso.visible = aviso.modelo != ""


## "a Mula, a Cuca e o Boto" (só os que faltam).
func _lista_de_nomes(fases: Array[String]) -> String:
	var nomes: Array[String] = []
	for f in fases:
		nomes.append(NOMES_NO_AVISO[f])
	if nomes.size() <= 1:
		return "".join(nomes)
	return ", ".join(nomes.slice(0, nomes.size() - 1)) + " e " + nomes[-1]


func _lutar(id_area: String) -> void:
	# Lembra de onde saiu, para voltar para a frente desta área depois da luta.
	GameState.entrada_mapa = id_area
	get_tree().change_scene_to_file(CENAS[id_area])
