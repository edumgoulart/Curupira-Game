extends Node2D
## Treino do Saci (tutorial), no estilo do tutorial do Cuphead: uma fase de mata que rola para a
## direita, sem chefe, com uma lição atrás da outra. O Saci aparece num redemoinho em cada lição,
## fala o que fazer (balão) e a dica dos botões fica no alto da tela. Não dá para perder: espinho
## e barranco só mandam o Curupira de volta para o começo da lição, com a vida cheia.
## No fim, passando da placa, volta para o mapa, na frente do Saci.
##
## Quem faz o quê:
##   - o gerador desenha o fundo e diz onde fica cada coisa (assets/pixel/tutorial/dados.json):
##     chão, obstáculos, perigos, garrafas e as lições. Este script monta as colisões a partir
##     dele, como o mapa faz com a máscara de onde dá para andar. Mudou o desenho, mudou junto;
##   - os textos ficam em dados/tutorial.tres (TutorialData), para trocar pelo inspetor;
##   - o Curupira, o HUD e o menu de pausa são os mesmos das lutas.
##
## Câmera: aqui ela segue o Curupira na horizontal (as arenas têm câmera fixa; o treino é a
## única fase que rola). A altura fica parada.

const PASTA: String = "res://assets/pixel/tutorial"
const CENA_MAPA: String = "res://scenes/mapa.tscn"
## Distância da origem do Curupira até os pés (pixels da tela), como nas arenas (chão 340, ele 244).
const ALTURA_ORIGEM_CURUPIRA: float = 96.0
## Espera entre o golpe do espinho e a volta para o começo da lição (s), para ver o tranco.
const ESPERA_VOLTA: float = 0.35

@export var dados_tutorial: TutorialData

## Conteúdo de dados.json (em pixels da arte; o jogo mostra cada um com 4×4).
var dados: Dictionary = {}
var _estacao: int = -1
var _feitas: Dictionary = {}
var _textos: Dictionary = {}
var _voltando: bool = false
var _saindo: bool = false
var _tempo_recarga: float = 0.0
## Fala de "cumpriu" deste quadro: se a lição seguinte começa junto, o Saci fala ela primeiro,
## já no lugar novo (senão o redemoinho cortaria a fala).
var _fala_feito_agora: String = ""

@onready var curupira: CharacterBody2D = $Curupira
@onready var saci: SaciTutorial = $Saci
@onready var camera: Camera2D = $Camera2D
@onready var fundo: Sprite2D = $Fundo
@onready var mundo: Node2D = $Mundo
@onready var alvos: Node2D = $Alvos
@onready var dica: DicaBotoes = %Dica
@onready var caixa_dica: Control = %CaixaDica


func _ready() -> void:
	Audio.tocar_trilha(&"mapa")
	var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA + "/dados.json"))
	if not lido is Dictionary:
		push_error("Tutorial: não consegui ler %s/dados.json" % PASTA)
		return
	dados = lido
	if dados_tutorial == null:
		dados_tutorial = TutorialData.new()
	for e: EstacaoTutorial in dados_tutorial.estacoes:
		_textos[e.id] = e

	fundo.texture = ArteFresca.textura(PASTA + "/fundo.png")
	fundo.centered = false
	fundo.scale = Vector2.ONE * FolhaSprites.ESCALA
	fundo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_montar_mundo()
	_montar_alvos()

	curupira.position = Vector2(_tela(dados.inicio), _tela(dados.chao_y) - ALTURA_ORIGEM_CURUPIRA)
	curupira.vida.vida_mudou.connect(_ao_mudar_vida)

	var tamanho: Vector2 = Vector2(dados.tamanho[0], dados.tamanho[1]) * FolhaSprites.ESCALA
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(tamanho.x)
	camera.limit_bottom = int(tamanho.y)
	camera.position = Vector2(curupira.position.x, tamanho.y / 2.0)
	camera.reset_smoothing.call_deferred()

	saci.alvo = curupira
	saci.com_gorro = GameState.devolveu_gorro
	saci.tempo_fala_min = dados_tutorial.tempo_fala_min
	saci.tempo_por_letra = dados_tutorial.tempo_por_letra
	saci.visible = false
	_mostrar_dica("")


func _process(delta: float) -> void:
	if dados.is_empty():
		return
	camera.position.x = curupira.position.x
	var x: float = curupira.position.x / FolhaSprites.ESCALA
	var estacoes: Array = dados.estacoes
	# primeiro confere o objetivo de passar (ele costuma ser o gatilho da lição seguinte)...
	if _estacao >= 0:
		var e: Dictionary = estacoes[_estacao]
		if e.has("passar") and x >= float(e.passar):
			_cumprir(e.id)
	# ...depois começa a próxima lição quando o Curupira passa do gatilho dela (dá para pular uma)
	while _estacao + 1 < estacoes.size() and x >= float(estacoes[_estacao + 1].gatilho):
		_comecar(_estacao + 1)
	_fala_feito_agora = ""
	if _estacao >= 0 and estacoes[_estacao].id == "especial":
		_recarregar_especial(delta)
	if not _voltando and curupira.position.y > _tela(dados.queda_y):
		_voltar(dados_tutorial.fala_queda, false)
	if not _saindo and x >= float(dados.saida):
		_sair()


func _comecar(i: int) -> void:
	_estacao = i
	var e: Dictionary = dados.estacoes[i]
	var t: EstacaoTutorial = _textos.get(e.id)
	var falas: Array[String] = t.falas.duplicate() if t else ([] as Array[String])
	if _fala_feito_agora != "":
		falas.push_front(_fala_feito_agora)
		_fala_feito_agora = ""
	saci.ir_para(_tela(e.saci), falas)
	_mostrar_dica(t.dica if t and not _feitas.has(e.id) else "")
	# no garrafão o Saci dá a carga do especial (as garrafas podem não ter enchido a barra)
	if e.id == "especial":
		curupira.carga.adicionar(curupira.carga.maximo)


func _cumprir(id: String) -> void:
	if _feitas.has(id):
		return
	_feitas[id] = true
	var t: EstacaoTutorial = _textos.get(id)
	if t:
		saci.dizer(t.fala_feito)
		_fala_feito_agora = t.fala_feito
	if _estacao >= 0 and dados.estacoes[_estacao].id == id:
		_mostrar_dica("")


func _ao_quebrar(alvo: AlvoTutorial) -> void:
	for e: Dictionary in dados.estacoes:
		if e.get("quebrar", "") == alvo.id:
			_cumprir(e.id)


## Encostou num espinho: depois do tranco, volta para o começo da lição com a vida cheia.
func _ao_mudar_vida(atual: int, maximo: int) -> void:
	if atual < maximo and not _voltando:
		_voltar(dados_tutorial.fala_espinho, true)


func _voltar(fala: String, esperar: bool) -> void:
	_voltando = true
	if esperar:
		await get_tree().create_timer(ESPERA_VOLTA).timeout
	var e: Dictionary = dados.estacoes[maxi(_estacao, 0)]
	curupira.position = Vector2(_tela(e.volta), _tela(dados.chao_y) - ALTURA_ORIGEM_CURUPIRA)
	curupira.velocity = Vector2.ZERO
	curupira.vida.configurar(curupira.vida.maximo)
	saci.dizer(fala)
	_voltando = false


## Na lição do garrafão: se o especial foi gasto e o garrafão continua inteiro, enche de novo.
func _recarregar_especial(delta: float) -> void:
	if _feitas.has("especial") or curupira.carga.esta_cheia():
		_tempo_recarga = 0.0
		return
	_tempo_recarga += delta
	if _tempo_recarga >= dados_tutorial.recarga_especial:
		_tempo_recarga = 0.0
		curupira.carga.adicionar(curupira.carga.maximo)
		saci.dizer(dados_tutorial.fala_recarga)


## Dica dos botões no alto da tela (com o ícone do botão do teclado ou do controle em uso);
## some quando não há dica.
func _mostrar_dica(texto: String) -> void:
	dica.modelo = texto
	caixa_dica.visible = texto != ""


func _sair() -> void:
	_saindo = true
	GameState.entrada_mapa = "saci"
	get_tree().change_scene_to_file.call_deferred(CENA_MAPA)


## Chão, paredes e obstáculos (layer world) e os perigos (hitbox de inimigo), dos retângulos do
## dados.json. As bordas da fase ganham uma parede de cada lado.
func _montar_mundo() -> void:
	var largura: float = float(dados.tamanho[0])
	var solidos: Array = dados.solidos.duplicate()
	solidos.append([-20, -200, 0, 300])
	solidos.append([largura, -200, largura + 20, 300])
	for i in solidos.size():
		var r: Array = solidos[i]
		var corpo := StaticBody2D.new()
		corpo.name = "Solido%d" % i
		corpo.collision_layer = 1   # world
		corpo.collision_mask = 0
		corpo.add_child(_forma(r))
		mundo.add_child(corpo)
	for p: Dictionary in dados.perigos:
		var perigo := Hitbox.new()
		perigo.name = String(p.id).to_pascal_case()
		perigo.collision_layer = 1 << 4   # layer 5, enemy_hitbox
		perigo.collision_mask = 1 << 1    # layer 2, player
		perigo.monitorable = false
		perigo.add_child(_forma(p.ret))
		mundo.add_child(perigo)


func _montar_alvos() -> void:
	for a: Dictionary in dados.alvos:
		var alvo := AlvoTutorial.new()
		alvo.name = String(a.id).to_pascal_case()
		alvo.configurar(a.id, a.tipo, a.get("especial", false), dados_tutorial.golpes_garrafa)
		alvo.position = Vector2(_tela(a.pos[0]), _tela(a.pos[1]))
		alvo.quebrou.connect(_ao_quebrar)
		alvos.add_child(alvo)


## Forma retangular de [x0, y0, x1, y1] (pixels da arte), já na posição.
func _forma(r: Array) -> CollisionShape2D:
	var forma := CollisionShape2D.new()
	var retangulo := RectangleShape2D.new()
	retangulo.size = Vector2(float(r[2]) - float(r[0]), float(r[3]) - float(r[1])) * FolhaSprites.ESCALA
	forma.shape = retangulo
	forma.position = Vector2((float(r[0]) + float(r[2])) / 2.0, (float(r[1]) + float(r[3])) / 2.0) * FolhaSprites.ESCALA
	return forma


func _tela(v: Variant) -> float:
	return float(v) * FolhaSprites.ESCALA
