extends Node
## Toca música e efeitos nos barramentos certos, para o volume das opções valer para tudo
## (configuracoes.gd). Licença de cada arquivo no CREDITS.md; os sons gerados por código
## (art/audio/gerador/) são do projeto.
##   - música pelo nome: Audio.tocar_trilha(&"mapa") no _ready da cena toca
##     assets/audio/musica/mapa.wav. Troca com fade, e pedir a música que já está tocando não
##     recomeça ela. Se o arquivo não existir, a música anterior para (silêncio, não a errada).
##     As de laço têm "Loop: Forward" na aba Importar; as vinhetas (vitoria, derrota), não.
##     Trilhas: tema (abertura, menu, créditos), mapa, luta_mula, luta_cuca, luta_boto,
##     luta_maquina, vitoria, derrota;
##   - música avulsa: Audio.tocar_musica(stream);
##   - efeito pelo nome: Audio.tocar_som(&"pulo") toca assets/audio/efeitos/pulo.wav, com o
##     volume de dados/audio/sons.tres. Se o arquivo ainda não existir, não toca nada (sem erro);
##   - efeito avulso: Audio.tocar_efeito(preload("res://...wav")), ou um AudioStreamPlayer /
##     AudioStreamPlayer2D na própria cena com bus = "Efeitos".
## A música continua tocando com o jogo pausado (este node tem process_mode "sempre").
##
## Sons de interface, aqui num lugar só para não repetir em cada tela:
##   - "mover": o foco passou de um botão para outro (navegando no menu);
##   - "confirmar": apertou um botão; se o botão for de voltar (nome ou texto começa com
##     "Voltar"), toca "voltar";
##   - "voltar": apertou ui_cancel (Esc / B) com algum menu em foco.
## O primeiro foco de uma tela (o grab_focus de quando ela abre) não toca "mover".

## Duração da troca de música (s). Só áudio.
const FADE: float = 0.6
## Volume de onde a música nova começa a subir (dB).
const SILENCIO_DB: float = -40.0
const PASTA_EFEITOS: String = "res://assets/audio/efeitos/"
const PASTA_MUSICA: String = "res://assets/audio/musica/"
const CAMINHO_DADOS: String = "res://dados/audio/sons.tres"
## Logo depois de apertar um botão ou voltar, a tela nova pega o foco: isso não é "mover" (ms).
const SILENCIO_FOCO_MS: int = 200

var _musica: AudioStreamPlayer
var _tween: Tween
var _dados: SonsData
## nome -> AudioStream (ou null, se o arquivo não existe), para não carregar de novo.
var _cache: Dictionary = {}
## nome -> Time.get_ticks_msec() da última vez que tocou.
var _ultima_vez: Dictionary = {}
var _foco_anterior: Control
var _ultimo_botao_ms: int = -100000


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_musica = AudioStreamPlayer.new()
	_musica.name = "Musica"
	_musica.bus = &"Musica"
	add_child(_musica)
	_dados = load(CAMINHO_DADOS) as SonsData
	get_viewport().gui_focus_changed.connect(_ao_mudar_foco)
	get_tree().node_added.connect(_ao_adicionar_no)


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


## Toca assets/audio/musica/<nome>.wav. Sem o arquivo, para a que estiver tocando.
func tocar_trilha(nome: StringName, fade: float = FADE) -> void:
	var caminho: String = PASTA_MUSICA + String(nome) + ".wav"
	if ResourceLoader.exists(caminho):
		tocar_musica(load(caminho), fade)
	else:
		parar_musica(fade)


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


## Toca assets/audio/efeitos/<nome>.wav com o volume do sons.tres. Sem o arquivo, não faz nada.
func tocar_som(nome: StringName) -> void:
	if nome == &"":
		return
	var som: AudioStream = _carregar(nome)
	if som == null:
		return
	var agora: int = Time.get_ticks_msec()
	var intervalo_ms: int = int((_dados.intervalo_minimo if _dados else 0.05) * 1000.0)
	if agora - int(_ultima_vez.get(nome, -100000)) < intervalo_ms:
		return
	_ultima_vez[nome] = agora
	tocar_efeito(som, _dados.volume_db(nome) if _dados else 0.0)


func _carregar(nome: StringName) -> AudioStream:
	if not _cache.has(nome):
		var caminho: String = PASTA_EFEITOS + String(nome) + ".wav"
		_cache[nome] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _cache[nome]


func _novo_tween() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()


# ------------------------------------------------------------------- interface


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and get_viewport().gui_get_focus_owner() != null:
		_ultimo_botao_ms = Time.get_ticks_msec()
		tocar_som(&"voltar")


func _ao_mudar_foco(controle: Control) -> void:
	var navegando: bool = _foco_anterior != null and is_instance_valid(_foco_anterior) \
			and _foco_anterior.is_visible_in_tree() \
			and Time.get_ticks_msec() - _ultimo_botao_ms > SILENCIO_FOCO_MS
	_foco_anterior = controle
	if navegando:
		tocar_som(&"mover")


func _ao_adicionar_no(no: Node) -> void:
	var botao := no as BaseButton
	# A marca evita ligar duas vezes quando o botão sai e volta para a árvore.
	if botao and not botao.has_meta(&"som_ligado"):
		botao.set_meta(&"som_ligado", true)
		botao.pressed.connect(_ao_apertar_botao.bind(botao))


func _ao_apertar_botao(botao: BaseButton) -> void:
	_ultimo_botao_ms = Time.get_ticks_msec()
	var texto: String = (botao as Button).text if botao is Button else ""
	var volta: bool = String(botao.name).begins_with("Voltar") or texto.begins_with("Voltar")
	tocar_som(&"voltar" if volta else &"confirmar")
