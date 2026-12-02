extends CanvasLayer
## Tela de derrota: aparece quando o Curupira leva o último golpe (GDD: tentar de novo
## ou voltar para o mapa). Escuta o sinal "derrotado" do Curupira da arena.
## Mesmo esquema da pausa: congela a luta e fica com process_mode "sempre".
##
## É uma carta de papel, no estilo das telas de derrota de jogos de chefe: o retrato do chefe
## zombando, de frente, uma frase de deboche sorteada (ChefeData.frases_derrota) e a trilha
## de até onde o jogador chegou na vida do chefe, com os entalhes das fases.
## Tudo no mesmo tamanho de pixel (4×): o título é desenho (derrota_titulo.png), a frase e os
## botões usam a fonte sem contorno (fonte_texto) a 48 px, e o Curupira da trilha está a 4×.

## Fora da luta, o jogo volta para o mapa do mundo (antes era a tela de seleção de fase).
const CENA_SELECAO: String = "res://scenes/mapa.tscn"
## Espera antes de mostrar a tela, para o jogador ver o Curupira derrotado (s). Só visual.
const ATRASO: float = 1.0
## A carta desce de cima até o lugar (s). Só visual.
const DURACAO_ENTRADA: float = 0.35

## O Curupira da arena. Apontar no inspetor da cena da arena.
@export var curupira: Node
## O chefe da arena (retrato, frases e quanto da vida dele o jogador tirou).
@export var chefe: Node

@onready var carta: Control = %Carta
@onready var retrato: TextureRect = %Retrato
@onready var frase: Label = %Frase
@onready var trilha: Control = %Trilha
@onready var tentar_de_novo: Button = %TentarDeNovo


func _ready() -> void:
	visible = false
	if curupira == null:
		push_warning("Tela de derrota sem Curupira no campo 'curupira'.")
		return
	curupira.derrotado.connect(_ao_derrotar)


func _ao_derrotar() -> void:
	Audio.tocar_trilha(&"derrota", 0.2)
	# process_always = false: se o jogador pausar nesse 1 s, a espera também pausa.
	await get_tree().create_timer(ATRASO, false).timeout
	_preencher()
	get_tree().paused = true
	visible = true
	# a carta cai no lugar; os botões só respondem depois
	var destino: float = carta.position.y
	carta.position.y = destino - 120.0
	var tween: Tween = create_tween()
	tween.tween_property(carta, "position:y", destino, DURACAO_ENTRADA).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void:
		tentar_de_novo.grab_focus()
		trilha.mostrar(_progresso(), _limiares()))


func _preencher() -> void:
	var dados: ChefeData = chefe.dados if chefe != null else null
	if dados == null:
		return
	# A Máquina muda retrato e frases na segunda vida (quebrada, e zombando mais).
	retrato.texture = chefe.retrato_derrota_atual() if chefe.has_method("retrato_derrota_atual") else dados.retrato_derrota
	var frases: Array[String] = chefe.frases_derrota_atuais() if chefe.has_method("frases_derrota_atuais") else dados.frases_derrota
	if not frases.is_empty():
		# todas cabem em até 3 linhas no mesmo tamanho (pixel 4×, como o resto da carta)
		frase.text = "\"%s\"" % frases.pick_random()


## Fração da vida do chefe que o jogador tirou, contando todas as fases.
## A Máquina, que tem duas barras de vida, conta as duas (progresso_derrota()).
func _progresso() -> float:
	if chefe != null and chefe.has_method("progresso_derrota"):
		return chefe.progresso_derrota()
	if chefe == null or not chefe.has_node("Vida"):
		return 0.0
	var vida: Node = chefe.get_node("Vida")
	return 1.0 - float(vida.atual) / float(maxi(vida.maximo, 1))


func _limiares() -> PackedFloat32Array:
	if chefe != null and chefe.has_method("limiares_derrota"):
		return chefe.limiares_derrota()
	if chefe != null and chefe.has_method("limiares_fase"):
		return chefe.limiares_fase()
	return PackedFloat32Array()


func _on_tentar_de_novo_pressed() -> void:
	# Recarregar a cena recomeça a luta com vida cheia (GDD: sem cura, vida volta a cada tentativa).
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_selecao_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(CENA_SELECAO)
