class_name ConversaData
extends Resource
## Conversa com uma criatura libertada no mapa do mundo (dados/mapa/conversa_<id>.tres).
## Cada fala é "Quem: texto". "Curupira: ..." é o jogador; qualquer outro nome é a criatura.
## Dá para trocar, tirar ou pôr falas pelo inspetor; a caixa de diálogo mostra uma por vez.

## Nome que aparece no aviso "A / Espaço: conversar".
@export var nome: String = ""
@export var falas: Array[String] = []
## Pergunta no fim da conversa (ex.: "Treinar com o Saci?"). Vazia = sem pergunta.
@export var pergunta: String = ""
## Respostas da pergunta, na ordem; a caixa avisa qual foi escolhida (sinal escolheu).
## B / Esc escolhe a última (a do "não").
@export var opcoes: Array[String] = []
