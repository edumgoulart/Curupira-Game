class_name CreditosData
extends Resource
## Texto da tela de créditos (creditos.tscn), para trocar pelo inspetor sem mexer em código.
## Atualizar junto com o CREDITS.md da raiz do repositório, que tem o mesmo conteúdo.
##
## Uma linha por linha da tela:
##   "# Título"        título de seção (amarelo, com um espaço antes)
##   "> texto"         texto menor e mais apagado
##   "@licenca_godot"  a licença do Godot, lida do próprio motor (Engine.get_license_text())
##   linha vazia       espaço
##   qualquer outra    texto normal

@export_multiline var texto: String = ""
## Velocidade com que os créditos sobem sozinhos (px/s). ↑/↓ rolam na mão.
@export_range(0.0, 300.0, 5.0, "suffix:px/s") var velocidade: float = 70.0
## Espera antes de começar a subir.
@export_range(0.0, 5.0, 0.1, "suffix:s") var espera: float = 2.0
