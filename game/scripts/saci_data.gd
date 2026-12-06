class_name SaciData
extends ChefeData
## Números da luta com o Saci, no fim do treino (dados/chefes/saci.tres). A vida (600) e a
## pausa entre ataques ficam nos campos do ChefeData. Pedido do Eduardo: redemoinhos pequenos,
## um por vez e espaçados, que o Curupira pula (rasteiro) ou abaixa (no ar), e às vezes o Saci
## troca de lado num redemoinho grande, que só se passa de dash.
## Os números abaixo não estão no GDD: são propostas do Claude, para ajustar jogando.

@export_group("Redemoinhos pequenos")
## Aviso antes de jogar: ele gira a mão com o redemoinho crescendo (s). A animação de aviso dura
## ~0,67 s; mais que isso, ele segura o último quadro.
@export_range(0.1, 3.0, 0.05, "suffix:s") var aviso_redemoinho: float = 1.1
## Velocidade do redemoinho (px/s). A onda de fogo da Mula anda 800.
@export var velocidade_redemoinho: float = 450.0
## Onde o redemoinho nasce, na frente do Saci (px).
@export var distancia_saida: float = 70.0
## Altura da base do redemoinho do ar acima do chão (px). Agachado, o Curupira tem 86 px de
## altura e de pé 172: a 110 ele acerta quem está de pé e passa por cima de quem abaixa.
@export var altura_redemoinho_alto: float = 110.0

@export_group("Travessia")
## Aviso: o redemoinho grande sobe em volta dele (s).
@export_range(0.1, 3.0, 0.05, "suffix:s") var aviso_travessia: float = 1.4
## Velocidade da travessia, de um lado da clareira ao outro (px/s).
@export var velocidade_travessia: float = 650.0
## Distância da parede onde ele para depois de atravessar (px).
@export var margem_parede: float = 320.0
## Pausa antes de repetir a travessia quando ela pegou o Curupira (s): dá tempo de ler a dica.
@export_range(0.1, 5.0, 0.05, "suffix:s") var pausa_repetir_travessia: float = 1.6
