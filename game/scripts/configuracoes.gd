extends Node
## Configurações do jogador, guardadas à parte do progresso (user://configuracoes.cfg): o
## "Novo Jogo" apaga o save, mas não mexe no volume nem no modo de teste.
##   - Volume (0 a 100) de cada barramento de áudio: "Master" (geral), "Musica" e "Efeitos". Os
##     barramentos estão no default_bus_layout.tres; se faltar algum, ele é criado aqui. Toda
##     música toca em "Musica" e todo som em "Efeitos" (ver audio.gd), então o volume das opções
##     vale para tudo sem cada cena precisar saber dele.
##   - Modo de teste: libera a Máquina (portão aberto, sem as barreiras) e todos os ataques no
##     painel, sem vencer as lutas. Só existe rodando pelo Godot (F5/F6, feature "editor"): no
##     jogo exportado fica sempre desligado e nem aparece nas opções. Desligado, o jogo funciona
##     normal, com o progresso do save.
##   - Tela cheia ou janela. Começa em tela cheia (project.godot). Não aparece no R36S, que só
##     tem a tela dele.
##   - Controles trocados na tela de Controles: só as ações diferentes do project.godot, na seção
##     "controles" (a troca em si fica no TrocaControles). "Restaurar padrão" apaga a seção.

signal mudou

const CAMINHO: String = "user://configuracoes.cfg"
## Nome do barramento (AudioServer) de cada volume.
const BARRAMENTOS: Dictionary = {"geral": &"Master", "musica": &"Musica", "efeitos": &"Efeitos"}
## Volume de quem abre o jogo pela primeira vez (0 a 100).
const VOLUME_INICIAL: int = 80

var volumes: Dictionary = {"geral": VOLUME_INICIAL, "musica": VOLUME_INICIAL, "efeitos": VOLUME_INICIAL}
var _modo_teste: bool = false
var _tela_cheia: bool = true


func _ready() -> void:
	_garantir_barramentos()
	carregar()
	aplicar_volumes()
	# O project.godot já abre em tela cheia: ao abrir, só muda se a pessoa escolheu janela (assim
	# não briga com a janela do jogo embutida no editor).
	if not _tela_cheia:
		aplicar_tela()


## O modo de teste só existe rodando pelo editor do Godot.
func modo_teste_disponivel() -> bool:
	return OS.has_feature("editor")


func modo_teste() -> bool:
	return _modo_teste and modo_teste_disponivel()


func ligar_modo_teste(ligado: bool) -> void:
	_modo_teste = ligado
	salvar()
	mudou.emit()


## Troca a tecla (controle = false) ou o botão principal da ação, salva e avisa as dicas.
## Devolve o que o TrocaControles.trocar devolve (qual outra ação perdeu ou trocou a tecla).
func trocar_controle(acao: StringName, evento: InputEvent, controle: bool) -> Dictionary:
	var resultado: Dictionary = TrocaControles.trocar(acao, evento, controle)
	salvar()
	Controles.mudou.emit()
	return resultado


func restaurar_controles() -> void:
	TrocaControles.restaurar()
	salvar()
	Controles.mudou.emit()


## Só no PC: no R36S o jogo ocupa a tela do aparelho e não existe janela.
func tela_disponivel() -> bool:
	return not OS.has_feature("r36s")


func tela_cheia() -> bool:
	return _tela_cheia


func mudar_tela_cheia(ligada: bool) -> void:
	_tela_cheia = ligada
	aplicar_tela()
	salvar()
	mudou.emit()


## Tela cheia ou janela. A janela abre com 3/4 da tela, em 16:9 e no meio, senão ela ficaria do
## tamanho da tela cheia (só sem a moldura).
func aplicar_tela() -> void:
	if not tela_disponivel() or DisplayServer.get_name() == "headless":
		return
	var modo: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	var cheia_agora: bool = modo == DisplayServer.WINDOW_MODE_FULLSCREEN \
		or modo == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if _tela_cheia == cheia_agora:
		return
	if _tela_cheia:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var tela: int = DisplayServer.window_get_current_screen()
	var area: Rect2i = DisplayServer.screen_get_usable_rect(tela)
	var largura: int = mini(area.size.x * 3 / 4, area.size.y * 3 / 4 * 16 / 9)
	var tamanho := Vector2i(largura, largura * 9 / 16)
	DisplayServer.window_set_size(tamanho)
	DisplayServer.window_set_position(area.position + (area.size - tamanho) / 2)


func volume(nome: String) -> int:
	return int(volumes.get(nome, VOLUME_INICIAL))


func mudar_volume(nome: String, valor: int) -> void:
	volumes[nome] = clampi(valor, 0, 100)
	aplicar_volumes()
	salvar()
	mudou.emit()


## Passa os volumes para os barramentos. Em 0 o barramento fica mudo (linear_to_db(0) é -inf).
## Curva quadrática (como o volume de uma mesa de som): o ouvido percebe volume em escala de
## dB, então com a escala linear quase nada mudava de 100% a 30% e tudo sumia no fim. Assim:
## 100% = 0 dB, 80% = -4 dB, 50% = -12 dB (soa como "metade"), 30% = -21 dB, 10% = -40 dB.
func aplicar_volumes() -> void:
	for nome: String in BARRAMENTOS:
		var i: int = AudioServer.get_bus_index(BARRAMENTOS[nome])
		if i < 0:
			continue
		var v: float = volume(nome) / 100.0
		AudioServer.set_bus_mute(i, v <= 0.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v * v, 0.0001)))


func salvar() -> void:
	var cfg := ConfigFile.new()
	for nome: String in volumes:
		cfg.set_value("volume", nome, volumes[nome])
	cfg.set_value("teste", "modo_teste", _modo_teste)
	cfg.set_value("tela", "tela_cheia", _tela_cheia)
	var controles: Dictionary = TrocaControles.exportar()
	for acao: String in controles:
		cfg.set_value("controles", acao, controles[acao])
	var erro := cfg.save(CAMINHO)
	if erro != OK:
		push_error("Falha ao salvar as configurações: %s" % error_string(erro))


func carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CAMINHO) != OK:
		return
	for nome: String in volumes:
		volumes[nome] = clampi(int(cfg.get_value("volume", nome, VOLUME_INICIAL)), 0, 100)
	_modo_teste = bool(cfg.get_value("teste", "modo_teste", false))
	_tela_cheia = bool(cfg.get_value("tela", "tela_cheia", true))
	if cfg.has_section("controles"):
		var controles: Dictionary = {}
		for acao: String in cfg.get_section_keys("controles"):
			controles[acao] = cfg.get_value("controles", acao)
		TrocaControles.aplicar(controles)


## Se o default_bus_layout.tres sumir, cria os barramentos de música e efeitos mandando para o geral.
func _garantir_barramentos() -> void:
	for nome: StringName in [&"Musica", &"Efeitos"]:
		if AudioServer.get_bus_index(nome) >= 0:
			continue
		AudioServer.add_bus()
		var i: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, nome)
		AudioServer.set_bus_send(i, &"Master")
