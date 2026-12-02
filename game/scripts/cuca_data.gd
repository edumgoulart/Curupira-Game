class_name CucaData
extends ChefeData
## Números da Cuca. Os marcados "GDD" vêm do GDD; os "v1.0" foram
## fechados como valores oficiais da versão 1.0 (GDD, Q16) e podem mudar depois do teste.
## Nome, vida (GDD: 1600; agora 1200, igual à Mula e ao Boto), pausa entre ataques (GDD: 1,6 s), contato, fases e combos ficam em
## ChefeData e estão preenchidos no cuca.tres.
## Ataques (nomes usados nas fases): ceu, pocao, bote, ninar, troncos.
## Avisos: o Eduardo pediu mais tempo para desviar, então todos subiram (o valor antigo fica
## anotado).

@export_group("Feitiço do céu")
## Pedido do Eduardo (substituiu o leque de três feitiços): ela ergue a garra verde (aviso),
## aponta para o Curupira e saem bolas verdes do alto, na diagonal, que vão na direção dele.
## Aviso: a garra erguida com a bola crescendo (s). Era o do leque: 0,8.
@export_range(0.0, 3.0, 0.05, "suffix:s") var aviso_feitico: float = 0.8
## Golpes por bola. Pedido do Eduardo: todo ataque tira 1.
@export var golpes_feitico: int = 1
## Quantas bolas por ataque. Pedido do Eduardo: 2 por enquanto.
@export var quantidade_bolas_ceu: int = 2
## Tempo entre uma bola e a próxima (s). Combinado: 0,8.
@export_range(0.0, 3.0, 0.05, "suffix:s") var intervalo_bolas_ceu: float = 0.8
## A bola aparece no alto e pisca crescendo, parada, antes de sair (s). Combinado: 0,6.
@export_range(0.0, 3.0, 0.05, "suffix:s") var brilho_bola_ceu: float = 0.6
## Velocidade máxima descendo (px/s). Era 700; pedido do Eduardo: 25% mais lenta, 525.
@export var velocidade_queda_ceu: float = 525.0
## Velocidade máxima de lado, atrás do Curupira (px/s). Era 750; pedido do Eduardo: 50% mais
## lenta, 375. Menor que a corrida dele (600): andando dá para fugir.
@export var velocidade_lado_ceu: float = 375.0
## Longe do Curupira, a bola desce mais devagar para ir em linha reta até ele (sai da ponta e
## vem na diagonal). Mas nunca menos que esta fração da velocidade_queda_ceu, para não ficar
## parada no ar enquanto ele foge.
@export_range(0.1, 1.0, 0.05) var fracao_queda_minima_ceu: float = 0.5
## Normal: as duas velocidades vezes isto (pedido do Eduardo: no Normal mais lenta).
## 0,8 = 420 descendo e 300 de lado.
@export_range(0.1, 1.0, 0.05) var fator_velocidade_ceu_normal: float = 0.8
## Vida da bola. Pedido do Eduardo: 2 ou 3 tiros. 12 = 3 tiros de Folha (4 cada).
@export var vida_bola_ceu: int = 12
## Onde a bola aparece: no alto, na diagonal, a esta distância de lado do Curupira (px), para
## vir na direção dele e não nascer em cima da cabeça (pedido do Eduardo). A primeira sai do
## lado da Cuca e a segunda do outro; se o lado cair fora da arena, sai do outro lado. Com 500,
## no Expert ela chega nele em ~1,3 s, em 45°.
@export var distancia_lado_bola_ceu: float = 500.0
## Altura em que a bola aparece, acima do chão (px). O chão fica em y = 340 e o alto da tela
## em -540: 800 = um pouco abaixo da barra de vida do chefe.
@export var altura_bola_ceu: float = 800.0
@export var cena_bola_ceu: PackedScene

@export_group("Poção")
## Aviso antes de jogar a poção (s). GDD: 0,8 (era 0,6).
@export_range(0.0, 3.0, 0.05, "suffix:s") var aviso_pocao: float = 0.8
## A Cuca fica parada depois da poção (s); é a janela para atacar. Combinado: 1,5.
@export_range(0.0, 5.0, 0.05, "suffix:s") var parada_apos_pocao: float = 1.5
## Velocidade horizontal da poção em arco (px/s). v1.0: 600.
@export var velocidade_horizontal_pocao: float = 600.0
## Gravidade da poção (px/s²). v1.0: 1800. Maior = arco mais baixo.
@export var gravidade_pocao: float = 1800.0
## Chance de a poção virar poça de veneno (o resto é lentidão), nas duas dificuldades.
## Era 0,5; pedido do Arthur (quase não via o veneno no Normal): 0,75.
@export_range(0.0, 1.0, 0.05) var chance_veneno: float = 0.75
@export var cena_pocao: PackedScene

@export_group("Poça")
## Quanto tempo a poça fica na arena (s). GDD: 5.
@export_range(0.5, 20.0, 0.5, "suffix:s") var duracao_poca: float = 5.0
## Máximo de poças ao mesmo tempo; a mais antiga some quando cai uma nova. GDD: 2.
@export var max_pocas: int = 2
## Veneno: tempo seguido dentro da poça para perder um golpe (s). GDD: 1.
@export_range(0.1, 5.0, 0.1, "suffix:s") var tempo_veneno: float = 1.0
## O mesmo tempo no Expert. Pedido do Arthur (o veneno do Expert pega mais rápido): 0,5.
@export_range(0.1, 5.0, 0.1, "suffix:s") var tempo_veneno_expert: float = 0.5
## Veneno: golpes tirados. GDD: 1.
@export var golpes_veneno: int = 1
## Lentidão: quanto o Curupira fica mais lento dentro da poça (0,4 = 40%). GDD: 40%.
@export_range(0.0, 0.9, 0.05) var lentidao: float = 0.4
@export var cena_poca: PackedScene

@export_group("Bote de jacaré")
## Aviso: agacha com a bocarra aberta (s). v1.0: 0,9 (era 0,6).
@export_range(0.1, 3.0, 0.05, "suffix:s") var aviso_bote: float = 0.9
## Velocidade do deslize de barriga (px/s). v1.0: 1100.
@export var velocidade_bote: float = 1100.0
## Onde ela para, medido da parede (px). Desliza até a parede do lado do Curupira e fica lá.
## v1.0: 150 (o mesmo limite de antes).
@export var margem_parede_bote: float = 150.0
## Golpes de quem for abocanhado. v1.0: 1.
@export var golpes_bote: int = 1

@export_group("Canção de ninar (melodia)")
## As notas vêm uma de cada vez: grave (rente ao chão; pula-se) ou aguda (na altura do peito;
## abaixa-se). Antes eram duas fileiras com uma brecha menor que o Curupira em pé.
## Aviso antes da primeira nota (s). v1.0: 0,9.
@export_range(0.0, 3.0, 0.05, "suffix:s") var aviso_ninar: float = 0.9
## A melodia, uma nota por sílaba de "Na-na ne-ném, que a Cu-ca vem pe-gar" (pedido do
## Eduardo): sol mi fá sol | sol sol lá sol fá mi ré, 11 notas. Antes eram 6 notas sorteadas.
## Cada nota toca o som com o nome dela (cuca_nota_g5 ...); nota nova precisa do som no
## gerador de áudio (lote 8 do efeitos.py).
@export var melodia_ninar: PackedStringArray = ["G5", "E5", "F5", "G5", "G5", "G5", "A5", "G5", "F5", "E5", "D5"]
## Tempo entre uma nota e a próxima (s). v1.0: 0,7 (dá para pular uma e abaixar para a
## seguinte: o pulo dura ~0,79 s).
@export_range(0.1, 2.0, 0.05, "suffix:s") var intervalo_notas: float = 0.7
## Velocidade das notas (px/s). v1.0: 400.
@export var velocidade_notas: float = 400.0
## Altura do meio da nota acima do chão (px); a nota tem raio 14.
## Grave: 36 (de 22 a 50 px; acerta o Curupira agachado, pula-se). v1.0.
## Aguda: 128 (de 114 a 142 px; passa por cima do Curupira agachado, que tem 86). v1.0.
@export var altura_nota_grave: float = 36.0
@export var altura_nota_aguda: float = 128.0
## Desta nota para cima, a nota vem aguda (abaixa-se); abaixo dela, grave (pula-se). Com "G5",
## sol e lá são agudas e ré, mi e fá graves: 6 agudas e 5 graves na canção.
@export var nota_aguda_desde: String = "G5"
## Golpes por nota. v1.0: 1.
@export var golpes_nota: int = 1
@export var cena_nota: PackedScene


@export_group("Troncos com espinhos")
## Ataque novo (pedido do Arthur). A Cuca enfia as garras no chão (aviso), a terra racha dos dois
## lados do Curupira e sobem troncos com espinhos, mais altos que o pulo: encostar tira um golpe e
## o tiro não passa por cima. Prendem o Curupira (pedido do Eduardo): só o dash (invencível) passa.
## Ficam até quebrarem a tiro, até ela fazer o ataque de novo (afundam) ou até o bote dela.
## Aviso: garras na terra, e a racha e uma coluna de luz verde crescendo onde cada tronco vai
## sair (s). Era 1,0; pedido do Eduardo ("avisar melhor onde ele vai nascer"): 1,4.
@export_range(0.1, 3.0, 0.05, "suffix:s") var aviso_troncos: float = 1.4
## Um tronco de cada lado do Curupira, a esta distância dele (px). Sobra um vão de ~250 px:
## andando ele fica preso; o dash (300 px) atravessa. Combinado: 180.
@export var distancia_lado_troncos: float = 180.0
## Um tronco não sobe colado na Cuca nem na parede: se cairia a menos disto dela (px), ele não
## sobe (ela mesma fecha esse lado; encostar nela machuca). Perto da parede, idem: a parede fecha.
@export var margem_cuca_troncos: float = 160.0
## O segundo tronco sobe um pouco depois do primeiro (s).
@export_range(0.0, 1.0, 0.05, "suffix:s") var atraso_entre_troncos: float = 0.15
## Tempo do tronco saindo da terra (s). Machuca desde o começo da subida.
@export_range(0.05, 1.0, 0.01, "suffix:s") var subida_tronco: float = 0.18
## Vida de cada tronco, no mesmo dano dos tiros. Era 24; pedido do Eduardo (+3 tiros de Folha):
## 36 = 9 Folhas, 3 Bolas de Fogo, 2 Bolhas d'Água ou 12 Feitiços.
@export var vida_tronco: int = 36
## Golpes de quem encostar nos espinhos. Pedido do Eduardo: todo ataque tira 1.
@export var golpes_tronco: int = 1
## A Cuca fica parada depois de erguer os troncos (s); é a janela para atacar.
@export_range(0.0, 5.0, 0.05, "suffix:s") var parada_apos_troncos: float = 0.8
## Expert (pedido do Eduardo): depois que os troncos sobem, cresce de cada um um espinheiro (três
## cipós com espinhos) em direção ao Curupira, até os dois se encontrarem. Encostar tira um
## golpe, e quem fica dentro continua perdendo (um golpe a cada fim da invencibilidade). Quebrar
## um tronco leva o espinheiro dele junto.
@export var espinheiro_expert: bool = true
## Tempo para o espinheiro crescer até o encontro (s). Combinado: 1,5.
@export_range(0.1, 5.0, 0.05, "suffix:s") var tempo_espinheiro: float = 1.5
@export var cena_tronco: PackedScene


## Tempo seguido na poça de veneno para perder um golpe, nesta dificuldade.
func tempo_veneno_para(dificuldade: int) -> float:
	return tempo_veneno_expert if dificuldade == GameState.Dificuldade.EXPERT else tempo_veneno


## true se os troncos ganham o espinheiro nesta dificuldade (só no Expert).
## Quanto as velocidades da bola do céu valem nesta dificuldade (Normal mais lento).
func fator_ceu_para(dificuldade: int) -> float:
	return 1.0 if dificuldade == GameState.Dificuldade.EXPERT else fator_velocidade_ceu_normal


func espinheiro_para(dificuldade: int) -> bool:
	return espinheiro_expert and dificuldade == GameState.Dificuldade.EXPERT
