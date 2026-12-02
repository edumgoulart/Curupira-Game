extends Node

#Arquivo para salvar info que o user quer que tenha quando abrir o jogo, audio, video, progresso
# Neste codigo, progresso:  Quais inimgos foram derrotados, ja da pra enfrentar o boss final?
const SAVE_PATH := "user://save.cfg"

# Ids de progresso: fase1 = Mula, fase2 = Cuca, fase3 = Boto.
const FASES := ["fase1", "fase2", "fase3"]
const BOSS := "boss"

## Dificuldade, escolhida na tela de seleção antes de cada luta (combinado com o Eduardo).
## Normal: Mula, Cuca e Boto com 1 fase. Expert: Mula, Cuca e Boto com 1 fase (mais difícil
## desde o começo). A Máquina não tem dificuldade: sempre duas vidas (MaquinaData). As fases de cada chefe ficam no .tres dele (ChefeData).
enum Dificuldade { NORMAL, EXPERT }
const NOMES_DIFICULDADE := ["Normal", "Expert"]

var concluidas: Array[String] = []
## Chefes vencidos no Expert (só um selo na seleção; vencer no Normal já libera tudo).
var concluidas_expert: Array[String] = []
var dificuldade: Dificuldade = Dificuldade.NORMAL
# Ataques escolhidos na seleção (caminho do .tres). "" = usa o padrão do Curupira
# (Tiro de Folha / Instinto Selvagem). Salvos junto com o progresso.
var basico_equipado: String = ""
var especial_equipado: String = ""
## Última área do mapa do mundo de onde o Curupira saiu para lutar ("mula", "cuca", "boto",
## "maquina"). Ao voltar para o mapa ele aparece na frente dela. Só na memória: ao abrir o jogo
## de novo ele começa no pé da samaúma.
var entrada_mapa: String = ""
## Segredo do mapa: o gorro do Saci, perdido na mata. achou = o Curupira pegou do chão;
## devolveu = entregou ao Saci, que daí aparece com o gorro (no mapa e no treino).
## O que mais o gorro faz ainda não foi decidido (PENDENCIAS.md).
var achou_gorro: bool = false
var devolveu_gorro: bool = false


# Lê o save ao abrir o jogo: assim, vencer uma fase aberta direto (F6) não
# grava por cima do arquivo e apaga o progresso que já existia.
func _ready() -> void:
	carregar()


func tem_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func concluiu(id: String) -> bool:
	return id in concluidas


func marcar_concluida(id: String) -> void:
	var mudou: bool = false
	if not concluiu(id):
		concluidas.append(id)
		mudou = true
	# A Máquina não tem dificuldade: vencê-la nunca conta como Expert.
	if dificuldade == Dificuldade.EXPERT and id != BOSS and not concluiu_expert(id):
		concluidas_expert.append(id)
		mudou = true
	if mudou:
		salvar()


func concluiu_expert(id: String) -> bool:
	return id in concluidas_expert


## Guarda a dificuldade escolhida na seleção (vale para a próxima luta).
func escolher_dificuldade(nova: Dificuldade) -> void:
	dificuldade = nova
	salvar()


func nome_dificuldade() -> String:
	return NOMES_DIFICULDADE[dificuldade]


func boss_liberado() -> bool:
	if _liberar_para_teste():
		return true
	for fase in FASES:
		if not concluiu(fase):
			return false
	return true


func pegar_gorro() -> void:
	if not achou_gorro:
		achou_gorro = true
		salvar()


func devolver_gorro() -> void:
	if achou_gorro and not devolveu_gorro:
		devolveu_gorro = true
		salvar()


func zerou() -> bool:
	return concluiu(BOSS)


## Um ataque está liberado se é inicial ("") ou se a fase que o libera foi concluída.
func liberado(fase_que_libera: String) -> bool:
	return fase_que_libera == "" or concluiu(fase_que_libera) or _liberar_para_teste()


## Modo de teste (Opções, só rodando pelo Godot): a Máquina e todos os ataques liberados sem
## precisar vencer as fases. Desligado, vale só o progresso do save.
func _liberar_para_teste() -> bool:
	return Configuracoes.modo_teste()


## Guarda a escolha da tela de seleção (só pode trocar antes da fase, GDD).
func equipar(caminho_basico: String, caminho_especial: String) -> void:
	basico_equipado = caminho_basico
	especial_equipado = caminho_especial
	salvar()

# Mem para Save, chamada pela funçao marcar concluida ao derrotar o boss
func salvar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progresso", "concluidas", concluidas)
	cfg.set_value("progresso", "concluidas_expert", concluidas_expert)
	cfg.set_value("progresso", "achou_gorro", achou_gorro)
	cfg.set_value("progresso", "devolveu_gorro", devolveu_gorro)
	cfg.set_value("opcoes", "dificuldade", dificuldade)
	cfg.set_value("equipamento", "basico", basico_equipado)
	cfg.set_value("equipamento", "especial", especial_equipado)
	var erro := cfg.save(SAVE_PATH)
	if erro != OK:
		push_error("Falha ao salvar: %s" % error_string(erro))

# Save para Mem, chamada pelo main_menu
func carregar() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return false
	concluidas.assign(cfg.get_value("progresso", "concluidas", []))
	concluidas_expert.assign(cfg.get_value("progresso", "concluidas_expert", []))
	achou_gorro = bool(cfg.get_value("progresso", "achou_gorro", false))
	devolveu_gorro = bool(cfg.get_value("progresso", "devolveu_gorro", false))
	dificuldade = clampi(int(cfg.get_value("opcoes", "dificuldade", Dificuldade.NORMAL)), 0, Dificuldade.size() - 1) as Dificuldade
	basico_equipado = cfg.get_value("equipamento", "basico", "")
	especial_equipado = cfg.get_value("equipamento", "especial", "")
	return true


func apagar_save() -> void:
	concluidas.clear()
	concluidas_expert.clear()
	achou_gorro = false
	devolveu_gorro = false
	dificuldade = Dificuldade.NORMAL
	basico_equipado = ""
	especial_equipado = ""
	entrada_mapa = ""
	if tem_save():
		DirAccess.remove_absolute(SAVE_PATH)
