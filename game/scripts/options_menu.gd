extends Control
## Opções: volume geral, da música e dos efeitos (0 a 100, de 10 em 10) e o modo de teste.
## Quem guarda e aplica é o autoload Configuracoes; esta tela só mostra e muda.
## No controle: ↑/↓ escolhe a linha, ←/→ muda o volume, A liga/desliga o modo de teste.
## O modo de teste só aparece rodando pelo Godot (no jogo exportado ele não existe).
##
## Abre de dois jeitos: como cena inteira, pelo menu principal (Voltar troca de volta para ele),
## ou por cima da pausa da luta e do mapa ("sobreposta": sem o fundo animado; Voltar, B, Esc ou
## Start fecham, avisando a pausa pelo sinal "fechou").

signal fechou

## true quando é aberta por cima de uma pausa (quem abre põe antes do add_child).
var sobreposta: bool = false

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
	%Teste.visible = Configuracoes.modo_teste_disponivel()
	%ModoTeste.button_pressed = Configuracoes.modo_teste()
	_mostrar_modo_teste()
	%ModoTeste.toggled.connect(func(ligado: bool) -> void:
		Configuracoes.ligar_modo_teste(ligado)
		_mostrar_modo_teste())
	# Foco no primeiro volume para dar para navegar com o controle.
	%VolumeGeral.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	# B no controle / Esc no teclado volta (para o menu principal, ou fecha por cima da pausa).
	if event.is_action_pressed("ui_cancel") or (sobreposta and event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		_on_voltar_pressed()


func _mostrar_valor(nome: String) -> void:
	(_linhas[nome][1] as Label).text = "%d%%" % Configuracoes.volume(nome)


func _mostrar_modo_teste() -> void:
	%ModoTeste.text = "Modo de teste: " + ("ligado" if Configuracoes.modo_teste() else "desligado")


func _on_voltar_pressed() -> void:
	if sobreposta:
		fechou.emit()
		queue_free()
		return
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
