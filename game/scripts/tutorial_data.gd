class_name TutorialData
extends Resource
## Textos e ajustes do treino do Saci (dados/tutorial.tres). A geometria do percurso (chão,
## obstáculos, garrafas, onde cada lição começa) vem do gerador, em
## assets/pixel/tutorial/dados.json.

## As lições, na ordem do percurso (o id liga cada uma ao lugar dela no dados.json).
@export var estacoes: Array[EstacaoTutorial] = []
## Tiros que cada garrafa aguenta antes de quebrar (racha no meio do caminho). O garrafão só
## quebra com o especial.
@export_range(1, 20) var golpes_garrafa: int = 3
## Fala do Saci quando o Curupira se espeta (e volta para o começo da lição).
@export var fala_espinho: String = ""
## Fala do Saci quando o Curupira cai no barranco.
@export var fala_queda: String = ""
## Fala do Saci quando enche o especial de novo no garrafão.
@export var fala_recarga: String = ""
## Segundos mínimos de cada fala no balão; falas compridas ficam mais (tempo_por_letra).
@export var tempo_fala_min: float = 2.2
@export var tempo_por_letra: float = 0.055
## Segundos até o Saci encher o especial de novo, na lição do garrafão, se ele foi gasto sem
## quebrar o garrafão.
@export var recarga_especial: float = 1.5
