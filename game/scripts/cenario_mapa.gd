class_name CenarioMapa
extends Node2D
## Monta o mapa do mundo a partir do que o gerador de pixel art exporta em assets/pixel/mapa/:
##   fundo_1..16.png  chão, rios, mata fechada e o prédio (atrás de tudo), em laço de 2 s;
##   objetos.png      atlas com árvores, palmeiras, samaúma, cerca, portão, bandeiras, as criaturas
##                    libertadas e as camadas de efeito (fogo, névoa, fumaça, luz do caldeirão);
##   andavel.png      máscara do chão: pixel branco = dá para andar;
##   dados.json       onde fica cada objeto, as entradas das áreas, as conversas, o portão e o
##                    ponto de partida.
##
## O que muda com o progresso vem no campo "mostrar" de cada objeto (ver _deve_aparecer): o fogo
## da Mula e a névoa da Cuca só aparecem antes de cada uma ser libertada, e as criaturas, as
## árvores rebrotando e as bandeiras só depois.
##
## Barreiras do caminho da Máquina: cada ser preso fecha o caminho de um jeito. O rio alagou a
## ponte (Boto: bloqueia o meio da ponte, "barreiras" no dados.json), o fogo da Mula queima na
## frente do portão e a fumaça verde da Cuca tapa o portão (os dois ficam no portão, que já
## bloqueia até os três serem libertados). Uma placa em cima do portão mostra o símbolo de cada
## um, aceso enquanto falta libertar. Com o portão aberto (os três libertados, ou o modo de
## teste), nenhuma barreira aparece nem bloqueia.
##
## O tronco caído na trilha da fábrica ("tronco_trilha" no dados.json) fecha o caminho até o
## Curupira devolver o gorro ao Saci; aí o redemoinho do Saci leva ele embora (tirar_tronco). Dá
## para contornar pelas pontas, então o gorro (que é segredo) não é obrigatório.
##
## Por que assim:
##   - Profundidade: este node tem y-sort, e cada objeto tem a origem na base do tronco. O
##     Curupira (filho deste node, origem nos pés) passa atrás da árvore quando está acima da
##     base dela e na frente quando está abaixo, sem nenhum código de profundidade.
##   - Paredes: em vez de CollisionShape2D (que são do Arthur e teriam de seguir o desenho à mão),
##     o limite é a máscara andavel.png, que sai do mesmo gerador que o desenho. Mudou o mapa,
##     mudou o limite junto. Dá também para pintar a máscara num editor de imagem.
##   - Tudo anima pelo mesmo relógio (fundo e objetos), para o fogo e a fumaça baterem. Objetos
##     grandes e lentos (névoa, brasas) têm menos quadros, espalhados pelo mesmo laço de 2 s.
##   - Camadas de efeito têm "z": -9 fica logo acima do chão (fogo da mata, luz no chão) e 9 por
##     cima de tudo (névoa, fumaça). Sem "z", o objeto entra no y-sort com o Curupira.
##   - Copas grandes ("transparente"): quando o Curupira passa atrás delas, abre um furo na copa em
##     volta dele (_atualizar_copas), senão ele some embaixo das castanheiras.

const PASTA: String = "res://assets/pixel/mapa"
## A arte é desenhada em pixels e o jogo mostra cada pixel com 4×4.
const ESCALA: float = 4.0
## O furo na copa em volta do Curupira (pixels da arte; 1 px da arte = 4 na tela). Só visual.
## Até FURO_RAIO do meio do corpo, a copa fica mais transparente; daí até FURO_RAIO + FURO_BORDA ela
## volta aos poucos a ficar inteira. FURO_ACHATAR < 1 deixa o furo mais alto que largo.
const FURO_RAIO: float = 14.0
const FURO_BORDA: float = 16.0
## Quanto do que está atrás (o Curupira, os troncos) aparece no meio do furo, somando todas as copas
## por cima dele (1 = tudo, 0 = nada). O resto são as folhas. Cada copa fica com a transparência que
## dá esse total: sozinha, mais folha; com várias por cima, cada uma menos (_alfa_do_furo).
const FURO_VISIVEL: float = 0.55
const FURO_ACHATAR: float = 0.7
## Altura do meio do corpo do Curupira acima dos pés (pixels da arte): o centro do furo.
const FURO_ALTURA: float = 19.0
## Velocidade com que o furo abre e fecha numa árvore (por segundo). Só visual.
const FURO_VELOCIDADE: float = 4.0
const SHADER_COPA: Shader = preload("res://scripts/copa_mapa.gdshader")

## Conteúdo de dados.json.
var dados: Dictionary = {}

var _andavel: Image
var _fundo: Sprite2D
var _quadros_fundo: Array[Texture2D] = []
## Objetos animados: cada item é [Sprite2D, Array[Texture2D]].
var _animados: Array = []
## Copas que abrem o furo: cada item é [Sprite2D, Rect2 na tela, linha do sprite onde começa o
## tronco, força atual do furo (0 = sem furo), recorte no atlas].
var _copas: Array = []
## A imagem do atlas, para contar quantas copas têm folha mesmo em cima do Curupira.
var _imagem_atlas: Image
## Transparência de cada copa no meio do furo agora (vai mudando aos poucos com o número de copas).
var _alfa_furo: float = 1.0 - FURO_VISIVEL
## Onde está o Curupira (pés), para as copas; mapa.gd atualiza a cada quadro.
var ponto_curupira: Vector2 = Vector2(-INF, -INF)
var _fps: float = 8.0
var _tempo: float = 0.0
var _quadro: int = -1
var _portao_trancado: bool = true
var _retangulo_portao: Rect2
## Barreiras além do portão: id da fase que libera -> Rect2 que bloqueia (pixels do mapa).
var _barreiras: Dictionary = {}
## Objetos que mudam no meio do mapa, sem sair dele (o gorro do Saci): [Sprite2D, regra].
## Os outros só mudam depois de uma luta, quando o mapa é montado de novo.
var _do_gorro: Array = []
## O tronco caído na trilha ainda está lá (bloqueia o polígono "tronco_trilha" do dados.json).
var tronco_na_trilha: bool = false
var _poligono_tronco: PackedVector2Array = PackedVector2Array()
var _tronco_parado: Sprite2D
## O redemoinho levando o tronco: toca uma vez, fora do relógio do mapa (não fica em _animados).
var _tronco_some: Sprite2D
var _quadros_tronco_some: Array[Texture2D] = []


func _ready() -> void:
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA + "/dados.json"))
	if not lido is Dictionary:
		push_error("Mapa: não consegui ler %s/dados.json" % PASTA)
		return
	dados = lido
	_fps = float(dados.get("fps", 8))
	_andavel = ArteFresca.imagem(PASTA + "/andavel.png")
	_portao_trancado = not GameState.boss_liberado()
	var r: Array = dados.portao.retangulo
	_retangulo_portao = Rect2(r[0], r[1], r[2] - r[0], r[3] - r[1])
	var barreiras: Dictionary = dados.get("barreiras", {})
	for fase: String in barreiras:
		var rb: Array = barreiras[fase].retangulo
		_barreiras[fase] = Rect2(rb[0], rb[1], rb[2] - rb[0], rb[3] - rb[1])
	if dados.has("tronco_trilha"):
		tronco_na_trilha = not GameState.devolveu_gorro
		for v: Array in dados.tronco_trilha.poligono:
			_poligono_tronco.append(Vector2(v[0], v[1]))

	for i in int(dados.get("quadros", 16)):
		_quadros_fundo.append(ArteFresca.textura("%s/fundo_%d.png" % [PASTA, i + 1]))
	_fundo = _camada("Fundo", -10)
	_criar_objetos()
	_trocar_quadro(0)


func _process(delta: float) -> void:
	_tempo += delta
	var q: int = int(_tempo * _fps) % _quadros_fundo.size()
	if q != _quadro:
		_trocar_quadro(q)
	_atualizar_copas(delta)


## Tamanho do mapa na tela (pixels do jogo).
func tamanho() -> Vector2:
	return Vector2(dados.tamanho[0], dados.tamanho[1]) * ESCALA


## Onde o Curupira começa: na volta da última área visitada (ou do treino do Saci), ou no pé da
## samaúma.
func ponto_de_partida(entrada: String) -> Vector2:
	if entrada == "saci" and dados.has("saci"):
		return _tela(dados.saci.volta)
	if dados.entradas.has(entrada):
		return _tela(dados.entradas[entrada].volta)
	return _tela(dados.inicio)


## Se dá para pisar nesse ponto (posição na tela). Fora do mapa, na água, na mata fechada e
## nos troncos, não. O portão trancado, as barreiras ainda de pé (a ponte alagada) e o tronco
## caído na trilha (até o gorro voltar para o Saci) também não.
func pode_andar(p: Vector2) -> bool:
	var a: Vector2 = p / ESCALA
	if _portao_trancado and _retangulo_portao.has_point(a):
		return false
	if tronco_na_trilha and Geometry2D.is_point_in_polygon(a, _poligono_tronco):
		return false
	for fase: String in _barreiras:
		if barreira_ativa(fase) and (_barreiras[fase] as Rect2).has_point(a):
			return false
	var x: int = floori(a.x)
	var y: int = floori(a.y)
	if x < 0 or y < 0 or x >= _andavel.get_width() or y >= _andavel.get_height():
		return false
	return _andavel.get_pixel(x, y).a > 0.5


## Id da área cuja entrada está nesse ponto ("mula", "cuca", "boto", "maquina"), ou "".
func entrada_em(p: Vector2) -> String:
	var a: Vector2 = p / ESCALA
	for id: String in dados.entradas:
		var e: Dictionary = dados.entradas[id]
		if a.distance_to(Vector2(e.centro[0], e.centro[1])) <= float(e.raio):
			return id
	return ""


## Id da criatura libertada com quem dá para conversar nesse ponto ("mula", "cuca", "boto"), ou "".
func conversa_em(p: Vector2) -> String:
	var a: Vector2 = p / ESCALA
	for id: String in dados.get("conversas", {}):
		var c: Dictionary = dados.conversas[id]
		if _deve_aparecer(c.get("mostrar", "")) and a.distance_to(Vector2(c.centro[0], c.centro[1])) <= float(c.raio):
			return id
	return ""


## Se dá para falar com o Saci desse ponto (ele fica sempre no pé da samaúma).
func perto_do_saci(p: Vector2) -> bool:
	return dados.has("saci") and _perto(p, dados.saci)


## Se o gorro do Saci ainda está no chão e dá para pegar desse ponto.
func perto_do_gorro(p: Vector2) -> bool:
	return dados.has("gorro") and not GameState.achou_gorro and _perto(p, dados.gorro)


## Mostra ou esconde de novo o que depende do gorro (o gorro no chão e o Saci com e sem ele).
func atualizar_gorro() -> void:
	for item: Array in _do_gorro:
		(item[0] as Sprite2D).visible = _deve_aparecer(item[1])


## Onde está o tronco caído na trilha (na tela), para a câmera mostrar o redemoinho.
func centro_tronco() -> Vector2:
	return _tela(dados.tronco_trilha.centro) if dados.has("tronco_trilha") else Vector2.ZERO


## O redemoinho do Saci leva embora o tronco caído na trilha da fábrica (depois que o gorro volta
## para ele). O tronco para de bloquear na hora; o redemoinho toca uma vez e some. Dá para esperar
## o fim com await.
func tirar_tronco() -> void:
	if not tronco_na_trilha:
		return
	tronco_na_trilha = false
	if _tronco_parado:
		_tronco_parado.visible = false
	if _tronco_some == null:
		return
	_tronco_some.visible = true
	Audio.tocar_som(&"dash")
	var espera: float = 1.0 / float(dados.tronco_trilha.get("fps", 12))
	for quadro: Texture2D in _quadros_tronco_some:
		_tronco_some.texture = quadro
		await get_tree().create_timer(espera).timeout
	_tronco_some.visible = false


func _perto(p: Vector2, lugar: Dictionary) -> bool:
	return (p / ESCALA).distance_to(Vector2(lugar.centro[0], lugar.centro[1])) <= float(lugar.raio)


## Perto do portão trancado da empresa (para avisar por que não abre).
func perto_do_portao_trancado(p: Vector2) -> bool:
	if not _portao_trancado:
		return false
	var c: Array = dados.portao.aviso
	return (p / ESCALA).distance_to(Vector2(c[0], c[1])) <= float(dados.portao.raio)


## Se a barreira do ser dessa fase ainda fecha o caminho da Máquina (fase1 = fogo da Mula,
## fase2 = magia da Cuca, fase3 = ponte alagada do Boto).
func barreira_ativa(fase: String) -> bool:
	return _portao_trancado and not GameState.concluiu(fase)


## Fase da barreira (fora do portão) perto desse ponto, para o aviso; "" se não tem nenhuma.
func barreira_perto(p: Vector2) -> String:
	var barreiras: Dictionary = dados.get("barreiras", {})
	for fase: String in barreiras:
		var c: Array = barreiras[fase].aviso
		if barreira_ativa(fase) and (p / ESCALA).distance_to(Vector2(c[0], c[1])) <= float(barreiras[fase].raio):
			return fase
	return ""


## Fases cujo ser ainda falta libertar para abrir o portão (vazio com o portão aberto).
func faltam_para_o_portao() -> Array[String]:
	var faltam: Array[String] = []
	if _portao_trancado:
		for fase: String in GameState.FASES:
			if not GameState.concluiu(fase):
				faltam.append(fase)
	return faltam


## Quanto a câmera sobe perto da cerca da OGIREP. A sede é mais alta que meia tela: com a câmera
## no Curupira, o olho e o letreiro ficariam fora dela. O desvio vale inteiro dentro do retângulo
## e some aos poucos numa borda em volta dele, para a câmera não dar tranco ("camera" no
## dados.json, CAMERA_OGIREP no gerador). Longe dali, devolve zero.
func desvio_camera(p: Vector2) -> Vector2:
	var c: Dictionary = dados.get("camera", {})
	if c.is_empty():
		return Vector2.ZERO
	var r: Array = c.retangulo
	var a: Vector2 = p / ESCALA
	var borda: float = float(c.borda)
	var fora_x: float = maxf(maxf(float(r[0]) - a.x, a.x - float(r[2])), 0.0)
	var fora_y: float = maxf(maxf(float(r[1]) - a.y, a.y - float(r[3])), 0.0)
	var forca: float = clampf(1.0 - fora_x / borda, 0.0, 1.0) * clampf(1.0 - fora_y / borda, 0.0, 1.0)
	return Vector2(c.desvio[0], c.desvio[1]) * ESCALA * forca


func _tela(par: Array) -> Vector2:
	return Vector2(par[0], par[1]) * ESCALA


func _camada(nome: String, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = nome
	s.centered = false
	s.scale = Vector2(ESCALA, ESCALA)
	s.z_index = z
	add_child(s)
	return s


func _criar_objetos() -> void:
	# ArteFresca: no editor, a imagem crua, sempre igual ao dados.json (ver arte_fresca.gd)
	var atlas: Texture2D = ArteFresca.textura(PASTA + "/objetos.png")
	_imagem_atlas = atlas.get_image()
	for o: Dictionary in dados.objetos:
		var regra: String = o.get("mostrar", "")
		# os do gorro nascem sempre (escondidos se for o caso): mudam sem sair do mapa
		var do_gorro: bool = regra.contains("gorro")
		# o tronco da trilha e o redemoinho que leva ele também (some quando o gorro volta)
		var do_tronco: bool = regra == "tronco_na_trilha" or regra == "redemoinho_tronco"
		if not do_gorro and not do_tronco and not _deve_aparecer(regra):
			continue
		var quadros: Array[Texture2D] = []
		for q: Array in o.quadros:
			var recorte := AtlasTexture.new()
			recorte.atlas = atlas
			recorte.region = Rect2(q[0], q[1], o.tamanho[0], o.tamanho[1])
			quadros.append(recorte)
		var s := Sprite2D.new()
		s.name = String(o.nome).to_pascal_case()
		s.centered = false
		# A origem fica na base (o pé da árvore): é ela que o y-sort compara com os pés do Curupira.
		s.offset = Vector2(o.deslocamento[0], o.deslocamento[1])
		s.position = _tela(o.pos)
		s.scale = Vector2(ESCALA, ESCALA)
		s.texture = quadros[0]
		if o.has("z"):
			s.z_index = int(o.z)
		add_child(s)
		if do_gorro:
			s.visible = _deve_aparecer(regra)
			_do_gorro.append([s, regra])
		if regra == "tronco_na_trilha":
			s.visible = tronco_na_trilha
			_tronco_parado = s
		elif regra == "redemoinho_tronco":
			s.visible = false
			_tronco_some = s
			_quadros_tronco_some = quadros
		elif quadros.size() > 1:
			_animados.append([s, quadros])
		if o.get("transparente", false):
			var canto: Vector2 = s.position + s.offset * ESCALA
			# dados.tronco: onde começa o tronco, na conta do offset (sem ele, a árvore toda é copa)
			var linha_tronco: float = float(o.get("tronco", o.deslocamento[1] + o.tamanho[1])) - s.offset.y
			_copas.append([s, Rect2(canto, Vector2(o.tamanho[0], o.tamanho[1]) * ESCALA), linha_tronco, 0.0, quadros[0].region])


## "trancado"/"aberto": portão da empresa; "concluiu:fase1": só depois de libertar a Mula
## (bandeira, criatura, árvores rebrotando); "nao_concluiu:fase1": só antes (fogo, névoa);
## "barreira:fase1": a barreira da Mula no caminho da Máquina (e o símbolo aceso na placa);
## "livre:fase1": o símbolo apagado, com o portão ainda trancado pelos outros;
## "gorro_no_chao": o gorro do Saci, até o Curupira pegar; "saci_sem_gorro" / "saci_com_gorro":
## o Saci antes e depois de receber o gorro de volta; "tronco_na_trilha": o tronco caído na trilha
## da fábrica, até o gorro voltar; "redemoinho_tronco": o redemoinho que leva o tronco (só aparece
## pelo tirar_tronco).
func _deve_aparecer(regra: String) -> bool:
	if regra == "":
		return true
	if regra == "trancado":
		return _portao_trancado
	if regra == "aberto":
		return not _portao_trancado
	if regra == "gorro_no_chao":
		return not GameState.achou_gorro
	if regra == "saci_sem_gorro":
		return not GameState.devolveu_gorro
	if regra == "saci_com_gorro":
		return GameState.devolveu_gorro
	if regra == "tronco_na_trilha":
		return tronco_na_trilha
	if regra == "redemoinho_tronco":
		return false
	if regra.begins_with("barreira:"):
		return barreira_ativa(regra.trim_prefix("barreira:"))
	if regra.begins_with("livre:"):
		return _portao_trancado and GameState.concluiu(regra.trim_prefix("livre:"))
	if regra.begins_with("concluiu:"):
		return GameState.concluiu(regra.trim_prefix("concluiu:"))
	if regra.begins_with("nao_concluiu:"):
		return not GameState.concluiu(regra.trim_prefix("nao_concluiu:"))
	return true


## Furo na copa em volta do Curupira, como em muitos jogos vistos de cima: só a parte da copa perto
## dele fica transparente, e cada vez menos conforme se afasta dele; o resto da árvore e o tronco
## continuam inteiros. Assim a árvore não some, os troncos ficam onde estão (dá para ver em que
## tronco se vai bater) e, atrás de várias copas, todas abrem o furo no mesmo lugar e ele continua
## aparecendo.
##
## Antes a copa inteira ficava translúcida e uma cópia do Curupira ia por cima de tudo; a cópia
## aparecia por cima dos troncos e os troncos redesenhados por cima dela flutuavam sobre as copas
## das árvores da frente.
##
## Só as árvores da frente (base abaixo dos pés dele) abrem o furo; atrás delas o y-sort já desenha
## o Curupira por cima.
func _atualizar_copas(delta: float) -> void:
	var centro: Vector2 = ponto_curupira + Vector2(0.0, -FURO_ALTURA * ESCALA)
	var alcance := Vector2(FURO_RAIO + FURO_BORDA, (FURO_RAIO + FURO_BORDA) / FURO_ACHATAR) * ESCALA
	var perto := Rect2(centro - alcance, alcance * 2.0)
	var mudar: Array = []   # [item, força nova]
	# quantas copas têm folha em cima do corpo, em três pontos (cabeça, meio, pernas), somadas
	var pontos: Array[Vector2] = [centro + Vector2(0, -10) * ESCALA, centro, centro + Vector2(0, 10) * ESCALA]
	var folhas: int = 0
	for item: Array in _copas:
		var s: Sprite2D = item[0]
		var antes: float = item[3]
		var quer: float = 0.0
		if s.visible and ponto_curupira.y < s.position.y:
			var area: Rect2 = item[1]
			var copa := Rect2(area.position, Vector2(area.size.x, float(item[2]) * ESCALA))
			if copa.intersects(perto):
				quer = 1.0
				for ponto: Vector2 in pontos:
					if _tem_folha(item, ponto):
						folhas += 1
		if quer == 0.0 and antes == 0.0:
			continue
		mudar.append([item, move_toward(antes, quer, FURO_VELOCIDADE * delta)])
	_alfa_furo = move_toward(_alfa_furo, _alfa_do_furo(roundi(folhas / float(pontos.size()))), delta)
	for par: Array in mudar:
		_furo_na_copa(par[0], par[1], centro)


## Se o pixel da copa nesse ponto da tela é folha (não vazio nem tronco).
func _tem_folha(item: Array, ponto: Vector2) -> bool:
	var area: Rect2 = item[1]
	var recorte: Rect2 = item[4]
	var p: Vector2 = ((ponto - area.position) / ESCALA).floor()
	if p.x < 0 or p.y < 0 or p.x >= recorte.size.x or p.y >= minf(recorte.size.y, float(item[2])):
		return false
	return _imagem_atlas.get_pixel(int(recorte.position.x + p.x), int(recorte.position.y + p.y)).a > 0.5


## Com n copas por cima, cada uma deixando passar (1 - alfa), passa (1 - alfa)^n do que está atrás.
## Para passar FURO_VISIVEL com qualquer n: alfa = 1 - FURO_VISIVEL^(1/n).
func _alfa_do_furo(n: int) -> float:
	return 1.0 - pow(FURO_VISIVEL, 1.0 / float(maxi(n, 1)))


## O material só existe enquanto a árvore tem furo: são mais de mil árvores, quase todas sem nada
## para mudar (e sem material elas se desenham todas juntas, mais rápido).
func _furo_na_copa(item: Array, forca: float, centro: Vector2) -> void:
	var s: Sprite2D = item[0]
	item[3] = forca
	if forca <= 0.0:
		s.material = null
		return
	var m: ShaderMaterial = s.material as ShaderMaterial
	if m == null:
		m = ShaderMaterial.new()
		m.shader = SHADER_COPA
		m.set_shader_parameter("tronco", s.offset.y + float(item[2]))
		m.set_shader_parameter("raio", FURO_RAIO * ESCALA)
		m.set_shader_parameter("borda", FURO_BORDA * ESCALA)
		m.set_shader_parameter("achatar", FURO_ACHATAR)
		s.material = m
	m.set_shader_parameter("forca", forca)
	m.set_shader_parameter("alfa_centro", _alfa_furo)
	m.set_shader_parameter("centro", to_global(centro))


func _trocar_quadro(q: int) -> void:
	_quadro = q
	_fundo.texture = _quadros_fundo[q]
	# um objeto com n quadros espalhados pelo laço mostra o quadro q·n/16
	for item: Array in _animados:
		var lista: Array = item[1]
		(item[0] as Sprite2D).texture = lista[q * lista.size() / _quadros_fundo.size()]
