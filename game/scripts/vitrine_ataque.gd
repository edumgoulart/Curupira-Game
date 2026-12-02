class_name VitrineAtaque
extends Control
## A "foto" do ataque na ficha do painel do mapa: o Curupira atirando na garrafa do toco do
## treino do Saci, com o ataque de verdade. O desenho do projétil (e da explosão ou respingo)
## vem da própria cena dele; a cadência, a velocidade, a curva do perseguidor, o feixe, o veneno
## e a lentidão vêm do .tres. Assim a foto mostra o que os números da ficha dizem.
##
## Só visual: não há caixa de dano nem som. O tiro "acerta" quando entra na caixa da garrafa.
## A poção (arremesso) sai em arco: o Curupira fica na distância em que o arco cai na garrafa.
## Tudo em pixels da tela com a arte a 4×, como na luta: a velocidade dos tiros é a do jogo.
## O fundo é um recorte do fundo do treino em volta da garrafa "garrafa_toco" do dados.json do
## gerador, então acompanha se o gerador mudar o toco de lugar.
##
## Animações do Curupira usadas (curupira_frames.tres, todas já existem): idle, atirar,
## atirar_cima, especial_<animacao>_frente_inicio / _loop (só o canhão) / _fim e, no arremesso,
## especial_<animacao>_diag_cima_inicio / _fim.

const FRAMES_CURUPIRA: SpriteFrames = preload("res://assets/pixel/curupira/curupira_frames.tres")
const CENA_ACERTO: PackedScene = preload("res://scenes/efeito_acerto.tscn")
const PASTA_TREINO: String = "res://assets/pixel/tutorial/"
const ID_GARRAFA: String = "garrafa_toco"
const ESCALA: float = FolhaSprites.ESCALA

## Tamanho do recorte do fundo, em pixels da arte (a 4× dá 720×256 na tela).
const TAMANHO_ARTE := Vector2i(180, 64)
## Onde ficam as coisas no recorte (pixels da arte): os pés na linha 62 (o chão do treino), a
## garrafa a 40 da borda direita e o Curupira 100 antes dela, na frente do tronco grande do
## fundo (assim os tiros só cruzam a mata, não a árvore).
const LINHA_DOS_PES: int = 62
const GARRAFA_DA_BORDA: int = 40
const CURUPIRA_ANTES_DA_GARRAFA: int = 100
## No arremesso o Curupira fica mais longe (onde o arco cai): o recorte anda para a direita até
## a garrafa ficar a GARRAFA_DA_BORDA_MIN da borda, com o Curupira a MARGEM_CURUPIRA da esquerda
## (o braço do preparo passa 18 px para trás da âncora).
const GARRAFA_DA_BORDA_MIN: int = 12
const MARGEM_CURUPIRA: int = 20
## Tremidinha da garrafa a cada acerto (px da tela), como no treino.
const TREMOR_PX: float = 6.0
## Básico: atira um tempo e para um pouco, para dar para ver o primeiro tiro saindo.
const TEMPO_ATIRANDO: float = 3.0
const PAUSA_BASICO: float = 0.7
## Especial: parado entre um disparo e outro (s), contado depois que o efeito na garrafa acaba.
const PAUSA_ESPECIAL: float = 0.9
## O perseguidor sai para cima e faz a curva até a garrafa: é o que mostra que ele persegue.
const ANGULO_PERSEGUIDOR: float = -90.0
## Veneno: a cada pulso a garrafa pisca fraco.
const PISCA_VENENO: float = 0.35
const COR_MOLDURA: Color = Color(0.09, 0.06, 0.04)

enum Etapa { PARADO, PREPARO, DISPARANDO, VOLTA }


## Um tiro voando na foto (só o desenho, tirado da cena do projétil).
class Tiro:
	var no: Node2D
	var velocidade: Vector2
	## Graus por segundo que vira atrás da garrafa (Feitiço Perseguidor). 0 = reto.
	var curva: float = 0.0
	## Tempo máximo no ar (s). 0 = até acertar.
	var vida: float = 0.0
	var tempo: float = 0.0
	## Raio da forma de colisão da cena: o tamanho com que ele acerta.
	var raio: float = 12.0
	var impacto: PackedScene
	## O especial que saiu (veneno ou lentidão na garrafa); null = tiro do básico.
	var especial: EspecialData
	## Puxa para baixo (px/s²): o arremesso da poção. 0 = reto.
	var gravidade: float = 0.0

static var _textura_fundo: Texture2D

var _basico: AtaqueData
var _especial: EspecialData
var _etapa: Etapa = Etapa.PARADO
## Básico: tempo até o próximo tiro. Especial: tempo da etapa.
var _tempo: float = 0.0
var _tempo_atirando: float = 0.0
var _tiros: Array[Tiro] = []
var _feixe: Node2D
var _fogo_feixe: Sprite2D
var _pulsos_dados: int = 0
## Veneno ou lentidão na garrafa: quanto falta, a cor e se pisca a cada pulso.
var _tempo_efeito: float = 0.0
var _cor_efeito: Color = Color.WHITE
var _veneno: bool = false
var _tempo_pulso: float = 0.0

var _curupira: AnimatedSprite2D
var _fundo: Sprite2D
var _garrafa: Sprite2D
var _pisca: ShaderMaterial
var _camada: Node2D
var _pos_garrafa: Vector2
var _caixa_garrafa: Rect2
## Do dados.json do treino (pixels da arte): onde está a garrafa, a altura do chão, o ponto do
## desenho da garrafa que fica na posição e a parte do desenho que tem pixel.
var _garrafa_arte := Vector2(900, 207)
var _chao: float = 220.0
var _centro_garrafa := Vector2(9, 17)
var _usado_garrafa: Rect2
var _tween_pisca: Tween
var _tween_tremor: Tween


func _ready() -> void:
	custom_minimum_size = Vector2(TAMANHO_ARTE) * ESCALA
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_montar()


## Mostra um ataque básico. Se já está nele, não recomeça a animação.
func mostrar_basico(ataque: AtaqueData) -> void:
	if ataque == _basico:
		return
	_basico = ataque
	_especial = null
	reiniciar()


## Mostra um especial. Se já está nele, não recomeça a animação.
func mostrar_especial(especial: EspecialData) -> void:
	if especial == _especial:
		return
	_especial = especial
	_basico = null
	reiniciar()


## Começa a foto do zero: sem tiros no ar, garrafa limpa e o Curupira parado.
func reiniciar() -> void:
	# Tiros, feixe e efeitos soltos ficam todos na camada.
	_tiros.clear()
	for no in _camada.get_children():
		no.queue_free()
	_feixe = null
	_fogo_feixe = null
	_tempo_efeito = 0.0
	# A tremidinha do último acerto levaria a garrafa de volta para o lugar do enquadramento antigo.
	if _tween_tremor:
		_tween_tremor.kill()
	_garrafa.modulate = Color.WHITE
	_garrafa.position = _pos_garrafa
	_pisca.set_shader_parameter("forca", 0.0)
	_etapa = Etapa.PARADO
	_tempo = 0.4
	_tocar(&"idle")
	_enquadrar(_distancia_do_curupira())


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _basico:
		_processar_basico(delta)
	elif _especial:
		_processar_especial(delta)
	_mover_tiros(delta)
	_processar_efeito(delta)


# --- montagem ---------------------------------------------------------------------------------

func _montar() -> void:
	var dados: Dictionary = _ler_json(PASTA_TREINO + "dados.json")
	for alvo: Dictionary in dados.get("alvos", []):
		if alvo.get("id", "") == ID_GARRAFA:
			_garrafa_arte = Vector2(alvo.pos[0], alvo.pos[1])
	_chao = float(dados.get("chao_y", 220))

	_fundo = Sprite2D.new()
	_fundo.name = "Fundo"
	_fundo.texture = _textura_do_fundo()
	_fundo.centered = false
	_fundo.region_enabled = true
	_fundo.scale = Vector2.ONE * ESCALA
	add_child(_fundo)

	# A garrafa inteira do treino, em cima do toco que já está pintado no fundo.
	var info: Dictionary = _ler_json(PASTA_TREINO + "efeitos/efeitos.json").get("garrafa", {})
	var c: Array = info.get("centro", [9, 17])
	_centro_garrafa = Vector2(c[0], c[1])
	_garrafa = Sprite2D.new()
	_garrafa.name = "Garrafa"
	_garrafa.texture = ArteFresca.textura(PASTA_TREINO + "efeitos/garrafa_1.png")
	_garrafa.centered = false
	_garrafa.offset = -_centro_garrafa
	_garrafa.scale = Vector2.ONE * ESCALA
	_pisca = EfeitosTela.preparar_pisca(_garrafa)
	add_child(_garrafa)
	var imagem: Image = _garrafa.texture.get_image()
	_usado_garrafa = Rect2(imagem.get_used_rect()) if imagem else Rect2(Vector2.ZERO, _garrafa.texture.get_size())

	_curupira = AnimatedSprite2D.new()
	_curupira.name = "Curupira"
	_curupira.sprite_frames = FRAMES_CURUPIRA
	FolhaSprites.preparar(_curupira)
	_curupira.scale = Vector2.ONE * ESCALA
	add_child(_curupira)
	_curupira.play(&"idle")
	_enquadrar(CURUPIRA_ANTES_DA_GARRAFA)

	# Tiros, feixe, explosões e faíscas: por cima de tudo, menos da moldura.
	_camada = Node2D.new()
	_camada.name = "Tiros"
	add_child(_camada)

	var moldura := Panel.new()
	moldura.name = "Moldura"
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moldura.set_anchors_preset(Control.PRESET_FULL_RECT)
	var estilo := StyleBoxFlat.new()
	estilo.draw_center = false
	estilo.set_border_width_all(int(ESCALA))
	estilo.border_color = COR_MOLDURA
	moldura.add_theme_stylebox_override("panel", estilo)
	add_child(moldura)


static func _textura_do_fundo() -> Texture2D:
	if _textura_fundo == null:
		_textura_fundo = ArteFresca.textura(PASTA_TREINO + "fundo.png")
	return _textura_fundo


static func _ler_json(caminho: String) -> Dictionary:
	var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not lido is Dictionary:
		push_error("VitrineAtaque: não consegui ler %s" % caminho)
		return {}
	return lido


## Põe o Curupira "distancia" pixels da arte antes da garrafa e escolhe o recorte do fundo: a
## garrafa a GARRAFA_DA_BORDA da borda direita; se o Curupira não couber, o recorte anda para a
## direita (até GARRAFA_DA_BORDA_MIN).
func _enquadrar(distancia: int) -> void:
	var largura: int = TAMANHO_ARTE.x
	var garrafa_no_recorte: int = clampi(MARGEM_CURUPIRA + distancia, largura - GARRAFA_DA_BORDA, largura - GARRAFA_DA_BORDA_MIN)
	var origem := Vector2(_garrafa_arte.x - garrafa_no_recorte, _chao - LINHA_DOS_PES)
	_fundo.region_rect = Rect2(origem, Vector2(TAMANHO_ARTE))
	_pos_garrafa = (_garrafa_arte - origem) * ESCALA
	_garrafa.position = _pos_garrafa
	_caixa_garrafa = Rect2(_pos_garrafa + (_usado_garrafa.position - _centro_garrafa) * ESCALA, _usado_garrafa.size * ESCALA)
	_curupira.position = Vector2(_garrafa_arte.x - distancia - origem.x, LINHA_DOS_PES) * ESCALA


## Quantos pixels da arte o Curupira fica antes da garrafa. No arremesso, a distância em que o
## arco (velocidade, ângulo e gravidade do .tres, saindo da mão do golpe) desce até a garrafa.
func _distancia_do_curupira() -> int:
	if _especial == null or not _especial.e_arremesso():
		return CURUPIRA_ANTES_DA_GARRAFA
	var mao: Variant = FolhaSprites.ponto_na_pose(_curupira, _pose_especial("fim"), "mao")
	var mao_arte: Vector2 = mao if mao != null else Vector2(12, -19)
	# Em pixels da tela, a partir da mão: o arco desce até a beira de cima da caixa da garrafa
	# (a caixa cresce o raio do frasco, como no acerto).
	var topo: float = _garrafa_arte.y + _usado_garrafa.position.y - _centro_garrafa.y
	var alvo_y: float = ((topo - _chao) - mao_arte.y) * ESCALA - _raio_da_cena(_especial.cena_projetil)
	var a: float = deg_to_rad(_especial.angulo_arremesso)
	var vx: float = cos(a) * _especial.velocidade_projetil
	var vy: float = sin(a) * _especial.velocidade_projetil
	var g: float = _especial.gravidade_arremesso()
	# Descendo: g·t²/2 - vy·t = alvo_y (y para baixo). Sem solução (alvo alto demais), o topo do arco.
	var delta: float = vy * vy + 2.0 * g * alvo_y
	var t: float = (vy + sqrt(delta)) / g if delta >= 0.0 else vy / g
	var meio_garrafa: float = _usado_garrafa.get_center().x - _centro_garrafa.x
	return roundi(vx * t / ESCALA + mao_arte.x - meio_garrafa)


## Raio da forma de colisão da cena do projétil (o tamanho com que ele acerta).
static func _raio_da_cena(cena: PackedScene) -> float:
	var original: Node = cena.instantiate()
	var forma := original.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var raio: float = (forma.shape as CircleShape2D).radius if forma and forma.shape is CircleShape2D else 12.0
	original.free()
	return raio


# --- básico -----------------------------------------------------------------------------------

## Atira na cadência do ataque por TEMPO_ATIRANDO, para um pouco e recomeça.
func _processar_basico(delta: float) -> void:
	_tempo -= delta
	match _etapa:
		Etapa.PARADO:
			# O último tiro termina o coice antes de voltar a ficar parado.
			if _curupira.animation != &"idle" and not _curupira.is_playing():
				_tocar(&"idle")
			if _tempo <= 0.0:
				_etapa = Etapa.DISPARANDO
				_tempo_atirando = TEMPO_ATIRANDO
				_tempo = 0.0
		Etapa.DISPARANDO:
			_tempo_atirando -= delta
			if _tempo_atirando <= 0.0:
				_etapa = Etapa.PARADO
				_tempo = PAUSA_BASICO
			elif _tempo <= 0.0:
				_atirar_basico()
				_tempo += 1.0 / maxf(_basico.tiros_por_segundo, 0.1)


func _atirar_basico() -> void:
	var persegue: bool = _basico.curva > 0.0
	# Como no jogo: o coice recomeça a cada tiro e fica firme no último quadro.
	_tocar(&"atirar_cima" if persegue else &"atirar")
	var tiro: Tiro = _criar_tiro(_basico.cena_projetil, _basico.velocidade_projetil, ANGULO_PERSEGUIDOR if persegue else 0.0)
	tiro.curva = _basico.curva
	tiro.vida = _basico.duracao_maxima
	if persegue:
		tiro.no.rotation = tiro.velocidade.angle()


# --- especial ---------------------------------------------------------------------------------

## Preparo (_inicio), golpe, volta (_fim) e uma pausa; o próximo só sai depois que o veneno ou
## a lentidão da garrafa acabam, para dar para ver quanto tempo o efeito dura.
func _processar_especial(delta: float) -> void:
	match _etapa:
		Etapa.PARADO:
			if _tempo_efeito > 0.0 or not _tiros.is_empty():
				return
			_tempo -= delta
			if _tempo <= 0.0:
				var preparo := _pose_especial("inicio")
				_tocar(preparo)
				_tempo = FolhaSprites.duracao(_curupira, preparo)
				_etapa = Etapa.PREPARO
		Etapa.PREPARO:
			_tempo -= delta
			if _tempo <= 0.0:
				_soltar_especial()
		Etapa.DISPARANDO:
			_tempo += delta
			_atualizar_feixe()
			if _tempo >= _especial.duracao_disparo:
				_feixe.queue_free()
				_feixe = null
				_fogo_feixe = null
				_voltar_do_especial()
		Etapa.VOLTA:
			if not _curupira.is_playing() or _curupira.animation == &"idle":
				_tocar(&"idle")
				_etapa = Etapa.PARADO
				_tempo = PAUSA_ESPECIAL


func _soltar_especial() -> void:
	var cena: Node = _especial.cena_projetil.instantiate()
	if cena is FeixeCanhao:
		_tocar(StringName("especial_%s_frente_loop" % _especial.animacao))
		_criar_feixe(cena)
		_tempo = 0.0
		_pulsos_dados = 0
		_etapa = Etapa.DISPARANDO
		return
	cena.free()
	_voltar_do_especial()  # o golpe sai no primeiro quadro do _fim, da mão desse quadro
	# Arremesso (poção): sobe a 45° e cai, como no Atirador.
	var angulo: float = -_especial.angulo_arremesso if _especial.e_arremesso() else 0.0
	var tiro: Tiro = _criar_tiro(_especial.cena_projetil, _especial.velocidade_projetil, angulo)
	tiro.gravidade = _especial.gravidade_arremesso()
	tiro.especial = _especial


func _voltar_do_especial() -> void:
	_tocar(_pose_especial("fim"))
	_etapa = Etapa.VOLTA


## Animação do especial: de frente, ou na diagonal no arremesso (a poção sai sempre em arco e o
## gesto é o da diagonal, como no Curupira da luta).
func _pose_especial(parte: String) -> StringName:
	var mira: String = "diag_cima" if _especial.e_arremesso() else "frente"
	return StringName("especial_%s_%s_%s" % [_especial.animacao, mira, parte])


## O feixe do canhão: o pedaço do meio repetido até passar da borda e a boca na mão.
func _criar_feixe(cena: Node) -> void:
	_feixe = Node2D.new()
	_feixe.name = "Feixe"
	_tirar_desenhos(cena, _feixe)
	cena.free()
	_fogo_feixe = _feixe.get_node_or_null("Fogo") as Sprite2D
	if _fogo_feixe:
		_fogo_feixe.region_rect.size.x = size.x / _fogo_feixe.scale.y
	_feixe.position = _mao()
	_camada.add_child(_feixe)


## Acompanha a mão, troca o quadro do fogo e dá os pulsos de dano na garrafa (como no jogo, o
## primeiro espera um intervalo).
func _atualizar_feixe() -> void:
	_feixe.position = _mao()
	if _fogo_feixe:
		var quadros: Array[Texture2D] = FeixeCanhao.QUADROS_FOGO
		_fogo_feixe.texture = quadros[int(_tempo * FeixeCanhao.FPS_FOGO) % quadros.size()]
	var pulsos: int = maxi(_especial.pulsos, 1)
	var intervalo: float = _especial.duracao_disparo / pulsos
	while _pulsos_dados < pulsos and _tempo >= (_pulsos_dados + 1) * intervalo:
		_pulsos_dados += 1
		_acertar(_feixe.position, null)


# --- tiros e acertos --------------------------------------------------------------------------

## Cria o desenho de um projétil a partir da cena dele, saindo da mão do Curupira.
func _criar_tiro(cena: PackedScene, velocidade: float, angulo: float) -> Tiro:
	var tiro := Tiro.new()
	tiro.no = Node2D.new()
	var original: Node = cena.instantiate()
	tiro.impacto = original.get("cena_impacto") as PackedScene
	var forma := original.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if forma and forma.shape is CircleShape2D:
		tiro.raio = (forma.shape as CircleShape2D).radius
	_tirar_desenhos(original, tiro.no)
	original.free()
	var a: float = deg_to_rad(angulo)
	tiro.velocidade = Vector2(cos(a), sin(a)) * velocidade
	tiro.no.position = _mao()
	_camada.add_child(tiro.no)
	_tiros.append(tiro)
	return tiro


## Passa os desenhos (Sprite2D) da cena do projétil para "destino"; a área de dano não vem junto.
static func _tirar_desenhos(origem: Node, destino: Node2D) -> void:
	for filho in origem.get_children():
		if filho is Sprite2D or filho is Polygon2D:
			origem.remove_child(filho)
			filho.owner = null
			destino.add_child(filho)


func _mover_tiros(delta: float) -> void:
	var area_visivel := Rect2(Vector2.ZERO, size).grow(160.0)
	for tiro: Tiro in _tiros.duplicate():
		tiro.tempo += delta
		if tiro.vida > 0.0 and tiro.tempo >= tiro.vida:
			_tirar(tiro)
			continue
		if tiro.curva > 0.0:
			# Mesma conta do Projetil._perseguir, com a garrafa no lugar do chefe.
			var desejado: float = (_caixa_garrafa.get_center() - tiro.no.position).angle()
			var diferenca: float = wrapf(desejado - tiro.velocidade.angle(), -PI, PI)
			var maximo: float = deg_to_rad(tiro.curva) * delta
			tiro.velocidade = tiro.velocidade.rotated(clampf(diferenca, -maximo, maximo))
			tiro.no.rotation = tiro.velocidade.angle()
		if tiro.gravidade > 0.0:
			# Mesma conta do Projetil (movimento com aceleração).
			tiro.no.position += tiro.velocidade * delta + Vector2(0.0, 0.5 * tiro.gravidade * delta * delta)
			tiro.velocidade.y += tiro.gravidade * delta
		else:
			tiro.no.position += tiro.velocidade * delta
		if _caixa_garrafa.grow(tiro.raio).has_point(tiro.no.position):
			_acertar(tiro.no.position, tiro.impacto)
			if tiro.especial:
				_aplicar_efeito(tiro.especial)
			_tirar(tiro)
		elif not area_visivel.has_point(tiro.no.position):
			_tirar(tiro)


func _tirar(tiro: Tiro) -> void:
	_tiros.erase(tiro)
	tiro.no.queue_free()


## Explosão ou respingo do projétil, a faísca de acerto, o pisca branco e a tremidinha.
## O ponto vai para a beira da garrafa, na altura em que o tiro chegou.
func _acertar(ponto: Vector2, impacto: PackedScene, forca: float = Chefe.PISCA_FORCA) -> void:
	var beira := Vector2(_caixa_garrafa.position.x, clampf(ponto.y, _caixa_garrafa.position.y, _caixa_garrafa.end.y))
	for cena: PackedScene in [impacto, CENA_ACERTO]:
		if cena == null:
			continue
		var efeito: Node2D = cena.instantiate()
		efeito.position = beira
		_camada.add_child(efeito)
	_piscar(forca)
	_tremer()


func _aplicar_efeito(e: EspecialData) -> void:
	if e.veneno_por_segundo > 0:
		_veneno = true
		_cor_efeito = Chefe.COR_VENENO
		_tempo_efeito = e.duracao_veneno
		_tempo_pulso = Chefe.INTERVALO_VENENO
	elif e.lentidao > 0.0:
		_veneno = false
		_cor_efeito = Chefe.COR_LENTO
		_tempo_efeito = e.duracao_lentidao


## A garrafa fica verde (veneno, piscando a cada pulso) ou azul (lentidão) enquanto dura.
func _processar_efeito(delta: float) -> void:
	if _tempo_efeito <= 0.0:
		return
	_tempo_efeito -= delta
	_garrafa.modulate = _cor_efeito if _tempo_efeito > 0.0 else Color.WHITE
	if _veneno and _tempo_efeito > 0.0:
		_tempo_pulso -= delta
		if _tempo_pulso <= 0.0:
			_tempo_pulso += Chefe.INTERVALO_VENENO
			_piscar(PISCA_VENENO)


func _piscar(forca: float) -> void:
	if _tween_pisca:
		_tween_pisca.kill()
	_pisca.set_shader_parameter("forca", forca)
	_tween_pisca = create_tween()
	_tween_pisca.tween_property(_pisca, "shader_parameter/forca", 0.0, Chefe.PISCA_DURACAO)


func _tremer() -> void:
	if _tween_tremor:
		_tween_tremor.kill()
	_garrafa.position = _pos_garrafa
	_tween_tremor = create_tween()
	_tween_tremor.tween_property(_garrafa, "position:x", _pos_garrafa.x + TREMOR_PX, 0.03)
	_tween_tremor.tween_property(_garrafa, "position:x", _pos_garrafa.x - TREMOR_PX, 0.05)
	_tween_tremor.tween_property(_garrafa, "position:x", _pos_garrafa.x, 0.03)


# --- Curupira ---------------------------------------------------------------------------------

## Mão do Curupira no quadro que está na tela (ponto "mao" do .json da folha).
func _mao() -> Vector2:
	var p: Variant = FolhaSprites.ponto_arte(_curupira, "mao")
	if p == null:
		return _curupira.position + Vector2(12, -19) * ESCALA
	return _curupira.position + (p as Vector2) * ESCALA


## Toca a animação do começo; se a folha não tiver ela, fica no idle.
func _tocar(nome: StringName) -> void:
	_curupira.play(nome if FRAMES_CURUPIRA.has_animation(nome) else &"idle")
	_curupira.set_frame_and_progress(0, 0.0)
