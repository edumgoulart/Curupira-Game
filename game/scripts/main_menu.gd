extends Control
## Tela principal. O Curupira parado na floresta usa a animação "idle" do curupira_frames.tres.
## Novo jogo passa pelas cenas de abertura e depois vai ao mapa do mundo; Continuar vai direto
## ao mapa, onde se escolhe o chefe andando até ele.
## O guia dos controles saiu daqui: fica embaixo da tela de pausa (faixa_controles.tscn).

const CENA_MAPA: String = "res://scenes/mapa.tscn"
const CENA_ABERTURA: String = "res://scenes/abertura.tscn"


## Onde o Curupira fica parado no desenho do fundo (pixels da arte; y é o chão da mata).
const PES_CURUPIRA := Vector2(75.0, 220.0)


func _ready() -> void:
	Audio.tocar_trilha(&"tema")
	# Âncora da folha (os pés) na posição do node, como nas fases.
	FolhaSprites.preparar($Curupira)
	# O fundo amplia para cobrir telas que não são 16:9; o Curupira vai junto, com os pés no chão.
	$Fundo.ajustou.connect(_por_curupira_no_chao)
	_por_curupira_no_chao()
	# Desabilita o botao continuar se nao tem save
	%Continuar.disabled = not GameState.tem_save()
	# Foco no primeiro botão para dar para navegar com o controle.
	get_node("%Novo Jogo").grab_focus()


func _on_novo_jogo_pressed() -> void:
	GameState.apagar_save()
	get_tree().change_scene_to_file(CENA_ABERTURA)


func _on_continuar_pressed() -> void:
	if GameState.carregar():
		get_tree().change_scene_to_file(CENA_MAPA)


func _on_opcoes_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/options_menu.tscn")


func _on_sair_pressed() -> void:
	get_tree().quit()


func _por_curupira_no_chao() -> void:
	$Curupira.position = $Fundo.ponto_na_tela(PES_CURUPIRA)
	$Curupira.scale = Vector2.ONE * 4.0 * $Fundo.escala
