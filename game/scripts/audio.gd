extends Node
## Toca música e efeitos nos barramentos certos, para o volume das opções valer para tudo
## (configuracoes.gd). Ainda não há música nem som no jogo; quando houver (licença de cada
## arquivo no CREDITS.md):
##   - música: Audio.tocar_musica(preload("res://assets/audio/musica_mapa.ogg")) no _ready da
##     cena. Troca com fade, e pedir a música que já está tocando não recomeça ela. Para a música
##     repetir, ligar o "Loop" do arquivo na aba Importar;
##   - efeito: Audio.tocar_efeito(preload("res://assets/audio/pulo.wav")) de qualquer script; ou
##     um AudioStreamPlayer / AudioStreamPlayer2D na própria cena com bus = "Efeitos".
## A música continua tocando com o jogo pausado (este node tem process_mode "sempre").

## Duração da troca de música (s). Só áudio.
const FADE: float = 0.6
## Volume de onde a música nova começa a subir (dB).
const SILENCIO_DB: float = -40.0

var _musica: AudioStreamPlayer
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_musica = AudioStreamPlayer.new()
	_musica.name = "Musica"
	_musica.bus = &"Musica"
	add_child(_musica)


## Troca a música (fade de saída na que está tocando, fade de entrada na nova).
func tocar_musica(musica: AudioStream, fade: float = FADE) -> void:
	if musica == _musica.stream and _musica.playing:
		return
	_novo_tween()
	if _musica.playing:
		_tween.tween_property(_musica, "volume_db", SILENCIO_DB, fade * 0.5)
	_tween.tween_callback(func() -> void:
		_musica.stream = musica
		_musica.volume_db = SILENCIO_DB
		_musica.play())
	_tween.tween_property(_musica, "volume_db", 0.0, fade * 0.5)


func parar_musica(fade: float = FADE) -> void:
	if not _musica.playing:
		return
	_novo_tween()
	_tween.tween_property(_musica, "volume_db", SILENCIO_DB, fade)
	_tween.tween_callback(_musica.stop)


func musica_atual() -> AudioStream:
	return _musica.stream if _musica.playing else null


## Toca um som uma vez, no barramento de efeitos; o tocador some sozinho no fim.
func tocar_efeito(som: AudioStream, volume_db: float = 0.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = som
	p.bus = &"Efeitos"
	p.volume_db = volume_db
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()
	return p


func _novo_tween() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
