class_name SaciTutorial
extends Node2D
## O Saci do treino: some num redemoinho e aparece na lição seguinte, e fala num balão em cima
## da cabeça (o texto aparece letra a letra; cada fala fica um tempo e passa sozinha, porque o
## A é o pulo e o jogador está jogando). Não tem colisão nenhuma: o Curupira passa por ele.
##
## Animações (folha saci, gerada): idle, falar, acenar, some, aparece; cada uma também com
## "_gorro" no fim, usadas depois que o Curupira devolve o gorro (GameState.devolveu_gorro).

## Quem o Saci olha (o Curupira). O desenho olha para a direita; vira quando o Curupira está à
## esquerda.
@export var alvo: Node2D
## Letras por segundo no balão. Só visual.
@export var letras_por_segundo: float = 40.0

var com_gorro: bool = false
## Tempo de cada fala (o tutorial copia do TutorialData).
var tempo_fala_min: float = 2.2
var tempo_por_letra: float = 0.055

var _fila: Array[String] = []
var _tempo_fala: float = 0.0
var _viajando: bool = false
var _geracao: int = 0
var _tween_texto: Tween

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var balao: Control = $Balao
@onready var texto: Label = %TextoSaci


func _ready() -> void:
	FolhaSprites.preparar(sprite)
	sprite.scale = Vector2.ONE * FolhaSprites.ESCALA
	balao.visible = false
	_tocar("idle")


func _process(delta: float) -> void:
	if alvo:
		sprite.scale.x = FolhaSprites.ESCALA * (-1.0 if alvo.global_position.x < global_position.x else 1.0)
	if not balao.visible:
		return
	_tempo_fala -= delta
	if _tempo_fala <= 0.0:
		_proxima_fala()


## Some (se já estava em outro lugar), aparece em x (coordenada da cena) e fala as falas.
func ir_para(x: float, falas: Array[String]) -> void:
	_geracao += 1
	var minha: int = _geracao
	_calar()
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
	falar(falas)


## Troca o que estiver falando por estas falas.
func falar(falas: Array[String]) -> void:
	_fila = falas.duplicate()
	if not _viajando:
		_proxima_fala()


## Uma fala solta (acertou, se espetou...), por cima do que estiver falando.
func dizer(fala: String) -> void:
	if fala == "":
		return
	falar([fala] as Array[String])


func _proxima_fala() -> void:
	if _fila.is_empty():
		_calar()
		return
	var fala: String = _fila.pop_front()
	texto.text = fala
	texto.visible_ratio = 0.0
	balao.visible = true
	_tempo_fala = maxf(tempo_fala_min, fala.length() * tempo_por_letra)
	if _tween_texto:
		_tween_texto.kill()
	_tween_texto = create_tween()
	_tween_texto.tween_property(texto, "visible_ratio", 1.0, fala.length() / letras_por_segundo)
	_tocar("falar")


func _calar() -> void:
	balao.visible = false
	if not _viajando:
		_tocar("idle")


## Toca a animação na versão com ou sem o gorro.
func _tocar(nome: String) -> void:
	var anim: StringName = StringName(nome + ("_gorro" if com_gorro else ""))
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)
	elif sprite.sprite_frames and sprite.animation == anim and not sprite.is_playing():
		sprite.play(anim)
