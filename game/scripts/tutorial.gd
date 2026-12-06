extends Node2D
## Treino do Saci (tutorial), no estilo do tutorial do Cuphead: uma fase de mata que rola para a
## direita, com uma lição atrás da outra e uma luta curta com o Saci no fim. O Saci aparece num
## redemoinho em cada lição, fala o que fazer (balão curto) e a dica dos botões fica no alto da
## tela. Espinho e barranco só mandam o Curupira de volta para o começo da lição, com a vida cheia.
## Depois de vencer o Saci, passando da placa, volta para o mapa, na frente do Saci.
##
## Quem faz o quê:
##   - o gerador desenha o fundo e diz onde fica cada coisa (assets/pixel/tutorial/dados.json):
##     chão, obstáculos, perigos, garrafas, as lições e a clareira da luta. Este script monta as
##     colisões a partir dele, como o mapa faz com a máscara de onde dá para andar;
##   - os textos ficam em dados/tutorial.tres (TutorialData), para trocar pelo inspetor;
##   - o Curupira, o HUD e o menu de pausa são os mesmos das lutas;
##   - a luta é um chefe de verdade (SaciChefe, dados/chefes/saci.tres), posto na clareira só
##     quando ela começa.
##
## Regras (pedidos do Eduardo):
##   - a dica do alto é a da lição onde o Curupira está: voltando para uma lição já feita, a dica
##     dela aparece de novo;
##   - garrafa inteira não fica para trás: passar da barreira da lição com a garrafa inteira faz
##     um redemoinho levar o Curupira de volta, e o Saci fala bravo;
##   - na luta, perder não leva à carta de derrota: o Saci debocha e a luta recomeça. Quando um
##     ataque pega, ele ensina o desvio com a tecla, e avisa quando o especial enche.
##
## Câmera: segue o Curupira na horizontal (as arenas têm câmera fixa; o treino é a única fase que
## rola). Na luta ela desliza até o meio da clareira e trava, como numa arena.

const PASTA: String = "res://assets/pixel/tutorial"
const CENA_MAPA: String = "res://scenes/mapa.tscn"
const CENA_SACI_CHEFE: PackedScene = preload("res://scenes/saci_chefe.tscn")
## Distância da origem do Curupira até os pés (pixels da tela), como nas arenas (chão 340, ele 244).
const ALTURA_ORIGEM_CURUPIRA: float = 96.0
## Espera entre o golpe do espinho e a volta para o começo da lição (s), para ver o tranco.
const ESPERA_VOLTA: float = 0.35
## Tempo da câmera deslizando até o meio da clareira quando a luta começa (s).
const TEMPO_CAMERA_LUTA: float = 0.6
## Quanto o redemoinho ergue o Curupira ao levar ele de volta para a garrafa (px da tela).
const ALTURA_PUXAR: float = 60.0

@export var dados_tutorial: TutorialData

## Conteúdo de dados.json (em pixels da arte; o jogo mostra cada um com 4×4).
var dados: Dictionary = {}
var _estacao: int = -1
var _feitas: Dictionary = {}
var _textos: Dictionary = {}
var _voltando: bool = false
var _saindo: bool = false
var _tempo_recarga: float = 0.0
var _dica_atual: String = "-"
## A luta com o Saci: está acontecendo, já foi vencida, e o chefe da vez.
var _lutando: bool = false
var _venceu_luta: bool = false
var _chefe: SaciChefe
var _parede_luta: StaticBody2D
var _camera_travada: bool = false
var _avisou_especial: bool = false

@onready var curupira: CharacterBody2D = $Curupira
@onready var saci: SaciTutorial = $Saci
@onready var camera: Camera2D = $Camera2D
@onready var fundo: Sprite2D = $Fundo
@onready var mundo: Node2D = $Mundo
@onready var alvos: Node2D = $Alvos
@onready var hud: CanvasLayer = $HUD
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

	curupira.position = Vector2(_tela(dados.inicio), _chao_curupira())
	curupira.vida.vida_mudou.connect(_ao_mudar_vida)
	curupira.derrotado.connect(_ao_perder_luta)
	curupira.carga.carga_mudou.connect(_ao_mudar_carga)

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
	if not _camera_travada:
		camera.position.x = curupira.position.x
	if _voltando:
		return
	var x: float = curupira.position.x / FolhaSprites.ESCALA
	var estacoes: Array = dados.estacoes
	# primeiro confere o objetivo de passar (ele costuma ser o gatilho da lição seguinte)...
	if _estacao >= 0:
		var e: Dictionary = estacoes[_estacao]
		if e.has("passar") and x >= float(e.passar):
			_cumprir(e.id)
	# ...a garrafa da lição: passou da barreira com ela inteira, o redemoinho traz de volta...
	if _estacao >= 0 and _garrafa_inteira(estacoes[_estacao]) and x >= float(estacoes[_estacao].barreira):
		_puxar_de_volta(estacoes[_estacao])
		return
	# ...depois começa a próxima lição quando o Curupira passa do gatilho dela
	while _pode_avancar() and x >= float(estacoes[_estacao + 1].gatilho):
		_comecar(_estacao + 1)
		if _garrafa_inteira(estacoes[_estacao]) and x >= float(estacoes[_estacao].barreira):
			break
	_atualizar_dica(x)
	if _estacao >= 0 and estacoes[_estacao].id == "especial":
		_recarregar_especial(delta)
	if curupira.position.y > _tela(dados.queda_y):
		_voltar(dados_tutorial.fala_queda, false)
	if _venceu_luta and not _saindo and x >= float(dados.saida):
		_sair()


## Dá para começar a lição seguinte? A luta segura o Curupira até ele vencer o Saci.
func _pode_avancar() -> bool:
	if _estacao + 1 >= dados.estacoes.size():
		return false
	return _estacao < 0 or not dados.estacoes[_estacao].get("luta", false) or _venceu_luta


func _comecar(i: int) -> void:
	_estacao = i
	var e: Dictionary = dados.estacoes[i]
	var t: EstacaoTutorial = _textos.get(e.id)
	var falas: Array[String] = t.falas.duplicate() if t else ([] as Array[String])
	if e.id == "fim":
		# depois da luta: o Saci continua tonto no lugar onde caiu
		saci.falar(falas, "tonto")
	else:
		saci.ir_para(_tela(e.saci), falas)
	if e.get("luta", false):
		_preparar_luta(falas.size())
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


func _ao_quebrar(alvo: AlvoTutorial) -> void:
	for e: Dictionary in dados.estacoes:
		if e.get("quebrar", "") == alvo.id:
			_cumprir(e.id)


## A lição tem garrafa e ela ainda não quebrou.
func _garrafa_inteira(e: Dictionary) -> bool:
	return e.has("quebrar") and not _feitas.has(e.id)


# --- Dica do alto ------------------------------------------------------------

## A dica é a da lição onde o Curupira está (a última cujo gatilho ele passou). Na lição atual
## ela some quando ele cumpre; voltando para uma lição anterior, a dica dela aparece de novo.
func _atualizar_dica(x: float) -> void:
	if _estacao < 0:
		return
	var zona: int = _estacao
	# na clareira (parede fechada) não tem volta: fica na lição da luta ou na do fim
	while _parede_luta == null and zona > 0 and x < float(dados.estacoes[zona].gatilho):
		zona -= 1
	var e: Dictionary = dados.estacoes[zona]
	var t: EstacaoTutorial = _textos.get(e.id)
	var texto: String = ""
	if t and not _lutando and (zona < _estacao or not _feitas.has(e.id)):
		texto = t.dica
	_mostrar_dica(texto)


## Dica dos botões no alto da tela (com o ícone do botão do teclado ou do controle em uso);
## some quando não há dica.
func _mostrar_dica(texto: String) -> void:
	if texto == _dica_atual:
		return
	_dica_atual = texto
	dica.modelo = texto
	caixa_dica.visible = texto != ""


# --- Voltas --------------------------------------------------------------------

## Encostou num espinho: depois do tranco, volta para o começo da lição com a vida cheia.
## Na luta não: lá os golpes contam de verdade.
func _ao_mudar_vida(atual: int, maximo: int) -> void:
	if atual < maximo and not _voltando and not _lutando:
		_voltar(dados_tutorial.fala_espinho, true)


func _voltar(fala: String, esperar: bool) -> void:
	_voltando = true
	if esperar:
		await get_tree().create_timer(ESPERA_VOLTA).timeout
	var e: Dictionary = dados.estacoes[maxi(_estacao, 0)]
	curupira.position = Vector2(_tela(e.volta), _chao_curupira())
	curupira.recomecar()
	saci.dizer(fala)
	_voltando = false


## Tentou passar com a garrafa inteira: um redemoinho pega o Curupira, leva ele de volta para o
## começo da lição e o Saci fala bravo. O Curupira fica parado (sem física) durante a volta.
func _puxar_de_volta(e: Dictionary) -> void:
	_voltando = true
	curupira.set_physics_process(false)
	curupira.velocity = Vector2.ZERO
	curupira.hurtbox.ligada = false
	var giro := AnimacaoQuadros.new()
	giro.quadros = AlvoTutorial.quadros_efeito("redemoinho_puxa")
	giro.fps = AlvoTutorial.fps_efeito("redemoinho_puxa")
	giro.centered = false
	giro.offset = -AlvoTutorial.centro_efeito("redemoinho_puxa")
	giro.scale = Vector2.ONE * FolhaSprites.ESCALA
	giro.position = Vector2(0.0, ALTURA_ORIGEM_CURUPIRA)
	giro.z_index = 1
	giro.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	curupira.add_child(giro)
	saci.dizer(dados_tutorial.fala_garrafa, "bravo")
	Audio.tocar_som(&"dash")
	var chao: float = _chao_curupira()
	var tempo: float = dados_tutorial.tempo_puxar
	var volta := create_tween()
	volta.tween_property(curupira, "position:x", _tela(e.volta), tempo) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	volta.parallel().tween_property(curupira, "position:y", chao - ALTURA_PUXAR, tempo / 2.0) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	volta.parallel().tween_property(curupira, "position:y", chao, tempo / 2.0) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN).set_delay(tempo / 2.0)
	await volta.finished
	giro.queue_free()
	curupira.set_physics_process(true)
	curupira.recomecar()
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


# --- Luta com o Saci -----------------------------------------------------------

## Entrou na clareira: fecha a parede atrás do Curupira, trava a câmera no meio dela e, quando
## o Saci acabar de falar, começa a luta.
func _preparar_luta(quantas_falas: int) -> void:
	var luta: Dictionary = dados.luta
	if _parede_luta == null:
		_parede_luta = StaticBody2D.new()
		_parede_luta.name = "ParedeLuta"
		_parede_luta.collision_layer = 1   # world
		_parede_luta.collision_mask = 0
		_parede_luta.add_child(_forma([float(luta.x0) - 20.0, -200, float(luta.x0), 300]))
		mundo.add_child(_parede_luta)
	_camera_travada = true
	var meio: float = _tela((float(luta.x0) + float(luta.x1)) / 2.0)
	create_tween().tween_property(camera, "position:x", meio, TEMPO_CAMERA_LUTA) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if quantas_falas > 0:
		await saci.calou
	_comecar_luta()


## Põe o Saci da luta no lugar do Saci do treino e liga a barra dele no HUD.
func _comecar_luta() -> void:
	if _lutando or _venceu_luta:
		return
	var luta: Dictionary = dados.luta
	_chefe = CENA_SACI_CHEFE.instantiate()
	_chefe.alvo = curupira
	_chefe.com_gorro = GameState.devolveu_gorro
	_chefe.x_esquerda = _tela(luta.x0)
	_chefe.x_direita = _tela(luta.x1)
	_chefe.position = Vector2(saci.position.x, _tela(dados.chao_y))
	add_child(_chefe)
	_chefe.virar(curupira.position.x > _chefe.position.x)
	_chefe.chefe_derrotado.connect(_ao_vencer_luta)
	_chefe.curupira_apanhou.connect(_ao_apanhar_na_luta)
	saci.acompanhar(_chefe)
	hud.ligar_chefe(_chefe)
	_lutando = true
	_avisou_especial = curupira.carga.esta_cheia()


## Um ataque do Saci pegou: ele ensina o desvio (com a tecla) no balão.
func _ao_apanhar_na_luta(ataque: StringName) -> void:
	if not _lutando or curupira.vida.atual <= 0:
		return
	match ataque:
		&"redemoinho_baixo": saci.dizer(dados_tutorial.fala_luta_pular)
		&"redemoinho_alto": saci.dizer(dados_tutorial.fala_luta_abaixar)
		&"travessia": saci.dizer(dados_tutorial.fala_luta_dash)


## Na luta, o Saci avisa quando a barra do especial enche (uma vez por carga).
func _ao_mudar_carga(atual: int, maximo: int) -> void:
	var cheia: bool = atual >= maximo and maximo > 0
	if not cheia:
		_avisou_especial = false
	elif _lutando and not _avisou_especial:
		_avisou_especial = true
		saci.dizer(dados_tutorial.fala_especial_cheio)


## Perdeu para o Saci: sem carta de derrota. Ele debocha e a luta recomeça.
func _ao_perder_luta() -> void:
	if not _lutando:
		return
	_lutando = false
	var x_saci: float = _chefe.position.x
	_chefe.derrotado = true   # para o laço de ataques
	_chefe.tocar(&"idle")
	await get_tree().create_timer(dados_tutorial.espera_derrota_luta).timeout
	get_tree().call_group("ataques_chefe", "queue_free")
	if is_instance_valid(_chefe):
		_chefe.queue_free()
	_chefe = null
	saci.aparecer_parado(x_saci, "idle")
	saci.dizer(dados_tutorial.fala_derrota_luta)
	curupira.position = Vector2(_tela(dados.estacoes[_estacao].volta), _chao_curupira())
	curupira.recomecar()
	await saci.calou
	_comecar_luta()


## Venceu o Saci: ele fica tonto, fala e a placa da saída libera.
func _ao_vencer_luta() -> void:
	_lutando = false
	_venceu_luta = true
	await get_tree().create_timer(dados_tutorial.espera_vitoria_luta).timeout
	var x_saci: float = _chefe.position.x
	_chefe.queue_free()
	_chefe = null
	saci.aparecer_parado(x_saci, "tonto")
	if _pode_avancar():
		_comecar(_estacao + 1)


func _sair() -> void:
	_saindo = true
	GameState.entrada_mapa = "saci"
	get_tree().change_scene_to_file.call_deferred(CENA_MAPA)


# --- Montagem ------------------------------------------------------------------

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


## Altura da origem do Curupira de pé no chão da fase (px da tela).
func _chao_curupira() -> float:
	return _tela(dados.chao_y) - ALTURA_ORIGEM_CURUPIRA


func _tela(v: Variant) -> float:
	return float(v) * FolhaSprites.ESCALA
