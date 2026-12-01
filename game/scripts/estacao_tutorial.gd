class_name EstacaoTutorial
extends Resource
## Uma lição do treino do Saci (dados/tutorial.tres). O lugar da lição (onde começa, onde o Saci
## fica, para onde o Curupira volta e o objetivo) vem do dados.json do gerador, pelo id; aqui
## ficam só os textos, para trocar pelo inspetor.

## Id da lição no dados.json (andar, pular, atirar, mirar_cima, diagonal, agachar, dash,
## pulo_dash, travar_mira, especial, fim).
@export var id: String = ""
## O que o Saci fala quando a lição começa, uma fala por vez no balão.
@export var falas: Array[String] = []
## Dica fixa no alto da tela enquanto a lição não acaba (botões do controle e do teclado).
@export var dica: String = ""
## O que o Saci fala quando o Curupira cumpre a lição.
@export var fala_feito: String = ""
