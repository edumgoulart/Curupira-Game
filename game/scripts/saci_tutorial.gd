class_name SaciTutorial
extends Node2D
## O Saci do treino: some num redemoinho e aparece na lição seguinte, e fala num balão em cima
## da cabeça (o texto aparece letra a letra; cada fala fica um tempo e passa sozinha, porque o
## A é o pulo e o jogador está jogando). Não tem colisão nenhuma: o Curupira passa por ele.
##
## Animações (folha saci, gerada): idle, falar, acenar, some, aparece, bravo (quem deixou garrafa
## inteira) e tonto (perdeu a luta); cada uma também com "_gorro" no fim, usadas depois que o
## Curupira devolve o gorro (GameState.devolveu_gorro). A luta usa a mesma folha (saci_chefe.gd).
##
## As falas aceitam as chaves dos botões ("Pula! {jump}"): o texto do balão é um DicaBotoes.
## Na luta este Saci fica escondido e só o balão aparece, em cima do Saci da luta (seguir).
##
## O balão nunca sai da tela (pedido do Eduardo: "se tu se afasta dele essas falas somem"): com o
## Saci fora da câmera, ele fica preso na borda do lado dele. E a fala que está no balão termina
## mesmo se o Curupira chegar na lição seguinte: o Saci viaja falando e só depois fala a nova.

## Distância mínima do balão até a borda da tela (px).
const MARGEM_TELA: float = 24.0

## Acabou a última fala da fila (o balão fechou).
signal calou

## Quem o Saci olha (o Curupira). O desenho olha para a direita; vira quando o Curupira está à
## esquerda.
@export var alvo: Node2D
## Letras por segundo no balão. Só visual.
@export var letras_por_segundo: float = 30.0

var com_gorro: bool = false
## Na luta: o balão anda em cima deste nó (o Saci da luta) e o desenho deste Saci fica escondido.
var seguir: Node2D
## Tempo de cada fala (o tutorial copia do TutorialData).
var tempo_fala_min: float = 3.5
var tempo_por_letra: float = 0.085

## Falas esperando a vez, cada uma com a animação dela: [texto, animação].
var _fila: Array[Array] = []
var _tempo_fala: float = 0.0
var _viajando: bool = false
var _geracao: int = 0
var _tween_texto: Tween
## Animação enquanto fala e parado (o tutorial troca para "bravo" e "tonto").
var _anim_fala: String = "falar"
## Largura do balão na cena (offset_right - offset_left).
var _largura_balao: float = 600.0
var anim_parado: String = "idle"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var balao: Control = $Balao
@onready var texto: DicaBotoes = DicaBotoes.substituir(%TextoSaci as Label)


func _ready() -> void:
	FolhaSprites.preparar(sprite)
	sprite.scale = Vector2.ONE * FolhaSprites.ESCALA
	balao.visible = false
	_largura_balao = balao.offset_right - balao.offset_left
	_tocar("idle")


func _process(delta: float) -> void:
	if is_instance_valid(seguir):
		position = seguir.position
	if alvo:
		sprite.scale.x = FolhaSprites.ESCALA * (-1.0 if alvo.global_position.x < global_position.x else 1.0)
	if not balao.visible:
		return
	_prender_balao_na_tela()
	_tempo_fala -= delta
	if _tempo_fala <= 0.0:
		_proxima_fala()


## Some (se já estava em outro lugar), aparece em x (coordenada da cena) e fala as falas.
## A fala que está no balão termina antes (o resto da fila da lição anterior fica para trás).
func ir_para(x: float, falas: Array[String]) -> void:
	_geracao += 1
	anim_parado = "idle"
	var minha: int = _geracao
	seguir = null
	sprite.visible = true
	_fila.clear()
	if visible and absf(x - position.x) > 1.0:
		_viajando = true
		_tocar("some")
		await sprite.animation_finished
		if minha != _geracao:
			return
	var veio_de_longe: bool = not visible or absf(x - position.x) > 1.0
	position.x = x
	visible = true
	if veio_de_longe:
		_viajando = true
		_tocar("aparece")
		await sprite.animation_finished
		if minha != _geracao:
			return
	_viajando = false
	# o que pediram para ele dizer durante a viagem (ex.: bravo com a garrafa) vem primeiro
	_fila.append_array(_pares(falas, "falar"))
	if balao.visible:
		_tocar(_anim_fala)  # ainda falando a anterior: as novas vêm quando ela acabar
	else:
		_proxima_fala()


## Troca o que estiver falando por estas falas (anim_fala: "falar", "bravo", "tonto"...).
## No meio da viagem, as falas esperam ele aparecer.
func falar(falas: Array[String], anim_fala: String = "falar") -> void:
	_fila = _pares(falas, anim_fala)
	if _viajando:
		balao.visible = false  # corta a anterior: esta vem assim que ele aparecer
	else:
		_proxima_fala()


## Uma fala solta (acertou, se espetou...), por cima do que estiver falando.
func dizer(fala: String, anim_fala: String = "falar") -> void:
	if fala == "":
		return
	falar([fala] as Array[String], anim_fala)


## Na luta: este Saci some (sem redemoinho) e o balão passa a andar em cima do Saci da luta.
func acompanhar(no: Node2D) -> void:
	_geracao += 1
	_viajando = false
	seguir = no
	position = no.position
	visible = true
	sprite.visible = false
	_fila.clear()
	balao.visible = false


## Acabou a luta: o balão volta a ser deste Saci (aparecer_parado mostra o desenho de novo).
func parar_de_acompanhar() -> void:
	seguir = null
	sprite.visible = true


## Aparece direto em x, já parado numa animação (sem redemoinho): no lugar do Saci da luta.
func aparecer_parado(x: float, anim: String) -> void:
	_geracao += 1
	_viajando = false
	seguir = null
	sprite.visible = true
	position.x = x
	visible = true
	anim_parado = anim
	_tocar(anim)


func _proxima_fala() -> void:
	if _fila.is_empty():
		# acabou a fala da lição anterior no meio da viagem: só fecha o balão (calou é para
		# quando acabam as falas novas)
		if _viajando:
			balao.visible = false
			return
		_calar()
		calou.emit()
		return
	var par: Array = _fila.pop_front()
	var fala: String = par[0]
	_anim_fala = par[1]
	texto.modelo = fala
	texto.visible_ratio = 0.0
	balao.visible = true
	_tempo_fala = maxf(tempo_fala_min, fala.length() * tempo_por_letra)
	if _tween_texto:
		_tween_texto.kill()
	_tween_texto = create_tween()
	_tween_texto.tween_property(texto, "visible_ratio", 1.0, fala.length() / letras_por_segundo)
	_tocar(_anim_fala)
	_prender_balao_na_tela()


## Põe o balão em cima do Saci, mas dentro da tela: longe da câmera, ele para na borda.
## A borda vem da posição da câmera (com os limites dela), e não da transformação da tela: o
## tutorial move a câmera neste mesmo quadro, antes deste _process, mas a câmera só atualiza a
## tela depois. Lendo a tela, o balão ficava um quadro atrasado e tremia com o Curupira andando.
func _prender_balao_na_tela() -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam == null:
		return
	var meia: float = get_viewport().get_visible_rect().size.x / 2.0 / cam.zoom.x
	var centro: float = clampf(cam.global_position.x, cam.limit_left + meia, cam.limit_right - meia)
	var esquerda: float = clampf(global_position.x - _largura_balao / 2.0,
		centro - meia + MARGEM_TELA, centro + meia - MARGEM_TELA - _largura_balao)
	# só os lados: mexer em position fixaria a altura do quadro em que ela foi medida
	balao.offset_left = esquerda - global_position.x
	balao.offset_right = balao.offset_left + _largura_balao


func _pares(falas: Array[String], anim_fala: String) -> Array[Array]:
	var pares: Array[Array] = []
	for fala in falas:
		pares.append([fala, anim_fala])
	return pares


func _calar() -> void:
	balao.visible = false
	if not _viajando:
		_tocar(anim_parado)


## Toca a animação na versão com ou sem o gorro.
func _tocar(nome: String) -> void:
	var anim: StringName = StringName(nome + ("_gorro" if com_gorro else ""))
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)
	elif sprite.sprite_frames and sprite.animation == anim and not sprite.is_playing():
		sprite.play(anim)
