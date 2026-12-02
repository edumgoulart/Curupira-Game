extends Control
## Opções: volume geral, da música e dos efeitos (0 a 100, de 10 em 10), tela cheia ou janela, os
## controles e o modo de teste. O botão "Controles" é criado aqui (sem mexer na cena) e abre a
## tela_controles.gd por cima.
## Quem guarda e aplica é o autoload Configuracoes; esta tela só mostra e muda.
## No controle: ↑/↓ escolhe a linha, ←/→ muda o volume, A liga/desliga a tela cheia e o modo de
## teste. A tela cheia não aparece no R36S.
## O modo de teste só aparece rodando pelo Godot (no jogo exportado ele não existe).
##
## Abre de dois jeitos: como cena inteira, pelo menu principal (Voltar troca de volta para ele),
## ou por cima da pausa da luta e do mapa ("sobreposta": sem o fundo animado; Voltar, B, Esc ou
## Start fecham, avisando a pausa pelo sinal "fechou").

signal fechou

const TelaControles: GDScript = preload("res://scripts/tela_controles.gd")

## true quando é aberta por cima de uma pausa (quem abre põe antes do add_child).
var sobreposta: bool = false
var _controles: Control
var _botao_controles: Button

## Slider e texto do valor de cada volume (o nome é a chave em Configuracoes.volumes).
@onready var _linhas: Dictionary = {
	"geral": [%VolumeGeral, %ValorGeral],
	"musica": [%VolumeMusica, %ValorMusica],
	"efeitos": [%VolumeEfeitos, %ValorEfeitos],
}


func _ready() -> void:
	if sobreposta:
		$Fundo.visible = false
	for nome: String in _linhas:
		var slider: HSlider = _linhas[nome][0]
		slider.value = Configuracoes.volume(nome)
		_mostrar_valor(nome)
		slider.value_changed.connect(func(v: float) -> void:
			Configuracoes.mudar_volume(nome, roundi(v))
			_mostrar_valor(nome))
	%TelaCheia.visible = Configuracoes.tela_disponivel()
	%TelaCheia.button_pressed = Configuracoes.tela_cheia()
	_mostrar_tela_cheia()
	%TelaCheia.toggled.connect(func(ligada: bool) -> void:
		Configuracoes.mudar_tela_cheia(ligada)
		_mostrar_tela_cheia())
	%Teste.visible = Configuracoes.modo_teste_disponivel()
	%ModoTeste.button_pressed = Configuracoes.modo_teste()
	_mostrar_modo_teste()
	%ModoTeste.toggled.connect(func(ligado: bool) -> void:
		Configuracoes.ligar_modo_teste(ligado)
		_mostrar_modo_teste())
	_botao_controles = Button.new()
	_botao_controles.name = "Controles"
	_botao_controles.text = "Controles"
	_botao_controles.custom_minimum_size = Vector2(0, 72)
	_botao_controles.pressed.connect(_abrir_controles)
	# logo depois do som, antes do modo de teste
	%Teste.add_sibling(_botao_controles)
	%Teste.get_parent().move_child(_botao_controles, %Teste.get_index())
	# Foco no primeiro volume para dar para navegar com o controle.
	%VolumeGeral.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if _controles != null:
		return
	# B no controle / Esc no teclado volta (para o menu principal, ou fecha por cima da pausa).
	if event.is_action_pressed("ui_cancel") or (sobreposta and event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		_on_voltar_pressed()


func _abrir_controles() -> void:
	$Painel.visible = false
	var tela: Control = TelaControles.new()
	tela.name = "TelaControles"
	tela.connect("fechou", _controles_fechou)
	_controles = tela
	add_child(tela)


func _controles_fechou() -> void:
	_controles = null
	$Painel.visible = true
	_botao_controles.grab_focus()


func _mostrar_valor(nome: String) -> void:
	(_linhas[nome][1] as Label).text = "%d%%" % Configuracoes.volume(nome)


func _mostrar_tela_cheia() -> void:
	%TelaCheia.text = "Tela cheia: " + ("ligada" if Configuracoes.tela_cheia() else "desligada (janela)")


func _mostrar_modo_teste() -> void:
	%ModoTeste.text = "Modo de teste: " + ("ligado" if Configuracoes.modo_teste() else "desligado")


func _on_voltar_pressed() -> void:
	if sobreposta:
		fechou.emit()
		queue_free()
		return
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
