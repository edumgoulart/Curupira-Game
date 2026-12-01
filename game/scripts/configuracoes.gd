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


func _ready() -> void:
	_garantir_barramentos()
	carregar()
	aplicar_volumes()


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


func volume(nome: String) -> int:
	return int(volumes.get(nome, VOLUME_INICIAL))


func mudar_volume(nome: String, valor: int) -> void:
	volumes[nome] = clampi(valor, 0, 100)
	aplicar_volumes()
	salvar()
	mudou.emit()


## Passa os volumes para os barramentos. Em 0 o barramento fica mudo (linear_to_db(0) é -inf).
func aplicar_volumes() -> void:
	for nome: String in BARRAMENTOS:
		var i: int = AudioServer.get_bus_index(BARRAMENTOS[nome])
		if i < 0:
			continue
		var v: float = volume(nome) / 100.0
		AudioServer.set_bus_mute(i, v <= 0.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))


func salvar() -> void:
	var cfg := ConfigFile.new()
	for nome: String in volumes:
		cfg.set_value("volume", nome, volumes[nome])
	cfg.set_value("teste", "modo_teste", _modo_teste)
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
