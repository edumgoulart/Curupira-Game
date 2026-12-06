class_name AlvoTutorial
extends Node2D
## Garrafa do treino do Saci: leva tiro, racha e quebra. O tutorial cria uma por alvo do
## dados.json (tipo garrafa, garrafa_deitada ou garrafao) e escuta o sinal quebrou.
##
## Os desenhos vêm de assets/pixel/tutorial/efeitos/<tipo>_1..3.png (inteira, rachada, bem
## rachada) e <tipo>_quebra_*.png (a quebra). A Hurtbox (layer enemy) é montada aqui, do tamanho
## do desenho: os tiros do Curupira já acertam o layer enemy, e acertar a garrafa carrega o
## especial como acertar um chefe.
## O garrafão (so_especial) não racha com tiro comum: só o especial quebra ele.
## Até levar o primeiro tiro a garrafa brilha devagar, para chamar o olho no meio da mata.

signal quebrou(alvo: AlvoTutorial)

const PASTA: String = "res://assets/pixel/tutorial/efeitos/"
## Tremidinha quando leva um tiro (pixels da tela). Só visual.
const TREMOR_PX: float = 6.0
## Brilho de chamar atenção, até o primeiro tiro: cor mais clara e o tempo de uma ida (s). Só visual.
const COR_BRILHO: Color = Color(1.45, 1.35, 1.15)
const TEMPO_BRILHO: float = 0.6

var id: String = ""
var tipo: String = "garrafa"
var so_especial: bool = false
var golpes_para_quebrar: int = 3
var quebrada: bool = false

var _golpes: int = 0
var _estados: Array[Texture2D] = []
var _desenho: Sprite2D
var _hurtbox: Hurtbox
var _tween_brilho: Tween

static var _info: Dictionary = {}


func configurar(novo_id: String, novo_tipo: String, especial: bool, golpes: int) -> void:
	id = novo_id
	tipo = novo_tipo
	so_especial = especial
	golpes_para_quebrar = maxi(golpes, 1)


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_estados = _quadros(tipo)
	_desenho = Sprite2D.new()
	_desenho.name = "Desenho"
	_desenho.centered = false
	_desenho.offset = -_centro(tipo)
	_desenho.scale = Vector2.ONE * FolhaSprites.ESCALA
	_desenho.texture = _estados[0]
	add_child(_desenho)
	_montar_hurtbox()
	_tween_brilho = create_tween().set_loops()
	_tween_brilho.tween_property(_desenho, "modulate", COR_BRILHO, TEMPO_BRILHO).set_trans(Tween.TRANS_SINE)
	_tween_brilho.tween_property(_desenho, "modulate", Color.WHITE, TEMPO_BRILHO).set_trans(Tween.TRANS_SINE)


## Hurtbox do tamanho do que está pintado no desenho inteiro (forma provisória: o Arthur pode
## ajustar, mas como sai do desenho já acompanha a arte).
func _montar_hurtbox() -> void:
	_hurtbox = Hurtbox.new()
	_hurtbox.name = "Hurtbox"
	_hurtbox.collision_layer = 1 << 3   # layer 4, enemy
	_hurtbox.collision_mask = 0
	_hurtbox.monitoring = false
	var usado: Rect2i = _estados[0].get_image().get_used_rect()
	var forma := CollisionShape2D.new()
	var retangulo := RectangleShape2D.new()
	retangulo.size = Vector2(usado.size) * FolhaSprites.ESCALA
	forma.shape = retangulo
	forma.position = (Vector2(usado.position) + Vector2(usado.size) / 2.0 - _centro(tipo)) * FolhaSprites.ESCALA
	_hurtbox.add_child(forma)
	add_child(_hurtbox)
	_hurtbox.golpe_recebido.connect(_ao_levar_golpe)


func _ao_levar_golpe(_dano: int, de: Node) -> void:
	if quebrada:
		return
	var do_especial: bool = de is FeixeCanhao or (de is Projetil and (de as Projetil).e_especial)
	_apagar_brilho()
	_tremer()
	if so_especial and not do_especial:
		return
	_golpes += 1
	if do_especial or _golpes >= golpes_para_quebrar:
		_quebrar()
		return
	# racha aos poucos: o último desenho é o mais rachado
	var i: int = mini(int(float(_golpes) / golpes_para_quebrar * _estados.size()), _estados.size() - 1)
	_desenho.texture = _estados[i]


func _quebrar() -> void:
	quebrada = true
	_hurtbox.ligada = false
	_desenho.visible = false
	var cacos := AnimacaoQuadros.new()
	cacos.name = "Cacos"
	cacos.quadros = _quadros(tipo + "_quebra")
	cacos.loop = false
	cacos.fps = float(_dado(tipo + "_quebra").get("fps", 16))
	cacos.centered = false
	cacos.offset = -_centro(tipo + "_quebra")
	cacos.scale = Vector2.ONE * FolhaSprites.ESCALA
	add_child(cacos)
	quebrou.emit(self)


func _apagar_brilho() -> void:
	if _tween_brilho:
		_tween_brilho.kill()
		_tween_brilho = null
		_desenho.modulate = Color.WHITE


func _tremer() -> void:
	var t := create_tween()
	t.tween_property(_desenho, "position:x", TREMOR_PX, 0.03)
	t.tween_property(_desenho, "position:x", -TREMOR_PX, 0.05)
	t.tween_property(_desenho, "position:x", 0.0, 0.03)


## Quadros, centro e fps de um efeito do treino (efeitos.json): os redemoinhos do Saci também usam.
static func quadros_efeito(nome: String) -> Array[Texture2D]:
	return _quadros(nome)


static func centro_efeito(nome: String) -> Vector2:
	return _centro(nome)


static func fps_efeito(nome: String) -> float:
	return float(_dado(nome).get("fps", 12))


static func _quadros(nome: String) -> Array[Texture2D]:
	var lista: Array[Texture2D] = []
	for i in int(_dado(nome).get("quadros", 0)):
		lista.append(ArteFresca.textura("%s%s_%d.png" % [PASTA, nome, i + 1]))
	return lista


static func _centro(nome: String) -> Vector2:
	var c: Array = _dado(nome).get("centro", [0, 0])
	return Vector2(c[0], c[1])


static func _dado(nome: String) -> Dictionary:
	if _info.is_empty():
		var json: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA + "efeitos.json"))
		_info = json if json is Dictionary else {}
	return _info.get(nome, {})
