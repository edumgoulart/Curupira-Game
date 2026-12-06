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
@export var tempo_fala_min: float = 3.5
@export var tempo_por_letra: float = 0.085
## Segundos até o Saci encher o especial de novo, na lição do garrafão, se ele foi gasto sem
## quebrar o garrafão.
@export var recarga_especial: float = 1.5
## Tempo do redemoinho que leva o Curupira de volta quando ele tenta passar com a garrafa
## inteira (s).
@export var tempo_puxar: float = 0.8
## Fala do Saci (bravo) quando o redemoinho traz o Curupira de volta para a garrafa.
@export var fala_garrafa: String = ""

@export_group("Luta com o Saci")
## As falas aceitam as chaves dos botões ({jump}, {dash}...), como as dicas.
## Quando o redemoinho rasteiro pega o Curupira.
@export var fala_luta_pular: String = ""
## Quando o redemoinho do ar pega o Curupira.
@export var fala_luta_abaixar: String = ""
## Quando a travessia pega o Curupira (e o Saci faz a travessia de novo).
@export var fala_luta_dash: String = ""
## Quando a barra do especial enche durante a luta.
@export var fala_especial_cheio: String = ""
## Quando o Curupira perde a luta (a luta recomeça depois).
@export var fala_derrota_luta: String = ""
## Segundos entre perder e o Saci falar (para ver a queda do Curupira).
@export var espera_derrota_luta: float = 1.2
## Segundos entre vencer e o Saci falar (para ver ele ficar tonto).
@export var espera_vitoria_luta: float = 1.0
