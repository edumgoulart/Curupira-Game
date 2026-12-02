class_name AlarmeMaquina
extends Node2D
## Luzes da sala da Máquina na segunda vida (pedido do Eduardo). A Máquina põe na cena na
## falsa derrota e apaga na derrota de verdade. Só visual, montado por código (sem arte):
##   - o fundo da sala escurece (um retângulo preto logo acima do fundo, atrás dos personagens:
##     o Curupira, a Máquina e os tiros continuam claros);
##   - na falsa derrota as luzes piscam forte por um tempo (piscar_forte); depois continuam
##     dando umas piscadas de vez em quando;
##   - duas luzes de alarme vermelhas no teto pulsam alternadas, e a sala toda fica avermelhada
##     no ritmo delas.
## O brilho é um degradê redondo em degraus, ampliado 4× como a pixel art (textura_brilho()).

## Logo acima do fundo da arena (-10), atrás dos personagens (0).
const Z: int = -9
const TAMANHO_ARENA: Vector2 = Vector2(1920.0, 1080.0)
## Escuro do fundo: aceso (entre piscadas), apagado (piscada) e quanto escurece de vez.
const ESCURO_ACESO: float = 0.42
const ESCURO_APAGADO: float = 0.8
const ESCURO_CLARAO: float = 0.1
## Piscadas soltas depois da troca: uma a cada 2 a 5 s, de 0,15 a 0,35 s cada.
const PISCADA_INTERVALO: Vector2 = Vector2(2.0, 5.0)
const PISCADA_DURACAO: Vector2 = Vector2(0.15, 0.35)
## Na piscada, a luz troca de estado a cada (s).
const PASSO_PISCADA: float = 0.07
## Luzes de alarme: onde ficam (no teto, perto dos alçapões) e o ritmo (voltas por segundo).
const LUZES: Array[Vector2] = [Vector2(-560.0, -470.0), Vector2(560.0, -470.0)]
const RITMO_ALARME: float = 0.8
const COR_ALARME: Color = Color(1.0, 0.12, 0.08)
## Quanto a sala avermelha no pico do pulso.
const VERMELHO_MAX: float = 0.16

var _escuro: ColorRect
var _vermelho: ColorRect
var _luzes: Array[Sprite2D] = []
var _tempo: float = 0.0
var _forca: float = 0.0  # 0 = sem alarme, 1 = inteiro (entra e sai devagar)
var _piscando: float = 0.0  # tempo de pisca forte que falta
var _piscada: float = 0.0  # tempo da piscada solta que falta
var _proxima_piscada: float = 3.0
var _passo: float = 0.0
var _escuro_piscada: float = ESCURO_ACESO  # o degrau atual da piscada
var _apagada: bool = false


## Degradê redondo em degraus (pixel art): "lado" pixels da arte, ampliar 4× no Sprite2D.
static func textura_brilho(cor: Color, lado: int) -> GradientTexture2D:
	var degrade := Gradient.new()
	degrade.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	degrade.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75])
	degrade.colors = PackedColorArray([cor, Color(cor, 0.6), Color(cor, 0.3), Color(cor, 0.0)])
	var textura := GradientTexture2D.new()
	textura.gradient = degrade
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = lado
	textura.height = lado
	return textura


## Sprite de brilho somado à cor de baixo (luz), centrado.
static func novo_brilho(cor: Color, lado: int) -> Sprite2D:
	var brilho := Sprite2D.new()
	brilho.texture = textura_brilho(cor, lado)
	brilho.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	brilho.scale = Vector2.ONE * FolhaSprites.ESCALA
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	brilho.material = material
	return brilho


func _ready() -> void:
	z_index = Z
	_escuro = _retangulo(Color(0.0, 0.0, 0.0, 0.0))
	_vermelho = _retangulo(Color(COR_ALARME, 0.0))
	var soma := CanvasItemMaterial.new()
	soma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_vermelho.material = soma
	for p in LUZES:
		var luz := novo_brilho(COR_ALARME, 96)
		luz.position = p
		luz.modulate.a = 0.0
		add_child(luz)
		_luzes.append(luz)
	create_tween().tween_property(self, "_forca", 1.0, 0.6)


func _retangulo(cor: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = cor
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.position = -TAMANHO_ARENA / 2.0
	r.size = TAMANHO_ARENA
	add_child(r)
	return r


## As luzes piscam forte (liga, desliga) por "duracao" s: a placa da Máquina estourando.
func piscar_forte(duracao: float) -> void:
	_piscando = duracao


## A Máquina foi derrotada de verdade: o alarme some devagar e a sala volta ao normal.
func apagar() -> void:
	if _apagada:
		return
	_apagada = true
	_piscando = 0.0
	_piscada = 0.0
	var saida := create_tween()
	saida.tween_property(self, "_forca", 0.0, 1.2)
	saida.tween_callback(queue_free)


func _process(delta: float) -> void:
	_tempo += delta
	var escuro: float = ESCURO_ACESO
	if _piscando > 0.0 or _piscada > 0.0:
		_piscando = maxf(_piscando - delta, 0.0)
		_piscada = maxf(_piscada - delta, 0.0)
		# Liga e desliga em degraus, ao acaso (lâmpada falhando).
		_passo -= delta
		if _passo <= 0.0:
			_passo = PASSO_PISCADA
			_escuro_piscada = ESCURO_APAGADO if randf() < 0.55 else ESCURO_CLARAO
		escuro = _escuro_piscada
	elif not _apagada:
		_proxima_piscada -= delta
		if _proxima_piscada <= 0.0:
			_proxima_piscada = randf_range(PISCADA_INTERVALO.x, PISCADA_INTERVALO.y)
			_piscada = randf_range(PISCADA_DURACAO.x, PISCADA_DURACAO.y)
	_escuro.color.a = escuro * _forca
	# Alarme: as duas luzes pulsam alternadas e a sala avermelha junto.
	var pulso: float = 0.5 + 0.5 * sin(_tempo * TAU * RITMO_ALARME)
	_luzes[0].modulate.a = pulso * _forca
	_luzes[1].modulate.a = (1.0 - pulso) * _forca
	_vermelho.color.a = VERMELHO_MAX * (0.4 + 0.6 * maxf(pulso, 1.0 - pulso)) * _forca
