class_name MaquinaData
extends ChefeData
## Números da Máquina de IA (chefe final). Os marcados "GDD" vêm do GDD; os "v1.0"
## foram fechados como valores oficiais da versão 1.0 (GDD, Q16) e podem mudar depois do teste.
## Nome, vida (GDD: 2400), pausa entre ataques (GDD: 1,2 s) e contato ficam em ChefeData
## e estão preenchidos no maquina.tres.
## Avisos: o Eduardo pediu mais tempo para desviar, então subiram (o valor antigo fica anotado).
##
## Sem dificuldade (pedido do Eduardo): a Máquina é sempre igual, escolha o jogador Normal ou
## Expert para os outros chefes. O painel do mapa mostra a piada abaixo no lugar da escolha.
## Duas vidas: a barra mostra só a primeira ("vida", em ChefeData), sem entalhe. Quando ela
## zera, a Máquina "morre": a placa estoura (animação "transicao"), as luzes da sala piscam e
## ficam vermelhas, ela desliga, o olho volta mais forte, a barra enche de novo
## ("vida_segunda_fase") e ela fala. fases_normal[0] vale na primeira vida e [1] na segunda.
## Na segunda vida ela anda no trilho, o piso salta dos dois lados e entram os drones.

@export_group("Dificuldade")
## Nome da dificuldade no painel do mapa, no lugar de Normal/Expert. Não dá para trocar.
@export var texto_dificuldade: String = "Calculada"
## Linha embaixo da dificuldade no painel.
@export var detalhe_dificuldade: String = "Ajustada para a sua derrota. Alterar é desnecessário."

@export_group("Segunda vida")
## Vida da segunda barra, que aparece depois da falsa derrota. Pedido do Eduardo: 1200
## (a primeira, "vida" em Geral: 800).
@export var vida_segunda_fase: int = 1200
## Da falsa derrota até a fala acabar ela não perde vida, mas os tiros ainda batem (pisca,
## faísca e enchem o especial).
## Desligada: depois da placa cair, fica escura e parada por (s).
@export_range(0.0, 5.0, 0.05, "suffix:s") var tempo_desligada: float = 1.0
## O olho acende de novo e a barra enche (o HUD leva 0,8 s); depois ela fala (s).
@export_range(0.0, 5.0, 0.05, "suffix:s") var espera_segunda_barra: float = 1.0
## Fala da volta, no balão. Vazio = não fala.
@export var fala_segunda_vida: String = "Boa sorte, Curupira."
## Fala no começo da luta, durante a primeira pausa (não segura a luta). Vazio = não fala.
@export var fala_inicio: String = "Iniciando protocolo de limpeza da floresta."
## Quanto tempo o balão fica depois de a última letra aparecer (s). A fala da volta segura a
## luta até o balão sumir.
@export_range(0.3, 5.0, 0.05, "suffix:s") var duracao_fala: float = 1.2

@export_group("Trilho (segunda vida)")
## Entre um ataque e outro, chance de ela atravessar a arena pelo trilho. Ela só para em dois
## pontos: onde está na cena (x = 648) e no espelho do outro lado. Combinado: 0,5.
@export_range(0.0, 1.0, 0.05) var chance_trocar_lado: float = 0.5
## Velocidade no trilho (px/s). Combinado: 800 (~1,6 s de um lado ao outro).
@export var velocidade_trilho: float = 800.0

@export_group("Piso traiçoeiro (segunda vida)")
## Na segunda vida as placas saem das duas paredes ao mesmo tempo e se cruzam no meio.
## Combinado: 3 ondas (na primeira vida, "ondas_pistoes").
@export var ondas_pistoes_segunda_vida: int = 3

@export_group("Drones (segunda vida)")
## Quantos drones por ataque. Combinado: 3.
@export var quantidade_drones: int = 3
## Tempo entre um drone e o próximo (s). Combinado: 0,6.
@export_range(0.05, 3.0, 0.05, "suffix:s") var intervalo_drones: float = 0.6
## Aviso: o alçapão abre e o drone fica parado piscando antes de sair (s). Combinado: 0,5.
@export_range(0.0, 3.0, 0.05, "suffix:s") var aviso_drone: float = 0.5
## Velocidade do drone (px/s). Combinado: 550.
@export var velocidade_drone: float = 550.0
## Quanto ele corrige a direção para o Curupira (graus/s): uma seguida leve. Combinado: 70.
@export var curva_drone: float = 70.0
## Raio da explosão (px), ao bater no chão, na parede ou no Curupira. Combinado: 80.
@export var raio_explosao_drone: float = 80.0
## Golpes da explosão. Combinado: 1.
@export var golpes_drone: int = 1
@export var cena_drone: PackedScene

@export_group("Derrota do Curupira na segunda vida")
## Retrato da Máquina quebrada na carta de derrota (gerador: derrota_px.js).
@export var retrato_derrota_segunda_vida: Texture2D
## Frases de quem perdeu já na segunda vida: mais pesadas.
@export var frases_derrota_segunda_vida: Array[String] = []

@export_group("Raio laser")
## Aviso: a linha fina mostra o trajeto antes do disparo (s). GDD: 1,0 (era 0,8).
## Pedido do Eduardo: 1,5, para a linha ficar travada mais tempo antes do disparo (ela segue o
## Curupira os mesmos 0,7 s de antes).
@export_range(0.1, 3.0, 0.05, "suffix:s") var aviso_laser: float = 1.5
## No fim do aviso a linha para de seguir o Curupira e trava (s antes do disparo).
## v1.0: 0,3 (era 0,2, combinado). Pedido do Eduardo: meio segundo a mais, 0,8.
@export_range(0.0, 1.5, 0.05, "suffix:s") var travamento_laser: float = 0.8
## Quanto tempo o laser fica ligado (s). v1.0: 0,4.
@export_range(0.05, 3.0, 0.05, "suffix:s") var duracao_laser: float = 0.4
## Golpes do laser. GDD: 1.
@export var golpes_laser: int = 1
@export var cena_laser: PackedScene

@export_group("Bombas")
## Quantas bombas por ataque. Combinado: 3 (uma no Curupira, as outras ao lado).
@export var quantidade_bombas: int = 3
## Distância entre as bombas (px). v1.0: 300.
@export var distancia_bombas: float = 300.0
## Velocidade de queda das bombas (px/s). v1.0: 900.
@export var velocidade_queda_bomba: float = 900.0
## Tempo no chão até explodir (s); a bomba pisca e mostra a área. GDD: 1,5.
@export_range(0.1, 5.0, 0.05, "suffix:s") var espera_bomba: float = 1.5
## Raio da explosão (px). v1.0: 180.
@export var raio_explosao: float = 180.0
## Golpes da explosão. GDD: 2; pedido do Eduardo: todo ataque tira 1.
@export var golpes_bomba: int = 1
## A Máquina fica parada ("superaquecida") depois das bombas (s); é a janela para atacar.
## Combinado: 1,2. Esta parada substitui a pausa normal entre ataques.
@export_range(0.0, 5.0, 0.05, "suffix:s") var parada_apos_bombas: float = 1.2
@export var cena_bomba: PackedScene

@export_group("Piso traiçoeiro (pistões)")
## Aviso: a lente olha para o chão (s).
## v1.0: 0,9 (era 0,5).
@export_range(0.0, 3.0, 0.05, "suffix:s") var aviso_pistoes: float = 0.9
## Quantas ondas de placas. v1.0: 2.
@export var ondas_pistoes: int = 2
## Tempo entre uma onda e a próxima (s). v1.0: 1,0.
@export_range(0.1, 5.0, 0.05, "suffix:s") var intervalo_ondas_pistoes: float = 1.0
## Velocidade da onda, de placa em placa (px/s). v1.0: 960 na primeira; as seguintes
## vão mais rápido (multiplicador por onda). v1.0: 1,25.
@export var velocidade_onda_pistoes: float = 960.0
@export var aceleracao_onda_pistoes: float = 1.25
## Largura de cada placa (px; o desenho tem 16 px da arte = 64). v1.0: 64.
@export var largura_placa: float = 64.0
## Aviso de cada placa: marcas vermelhas no chão antes de ela saltar (s).
## v1.0: 0,4 (era 0,25).
@export_range(0.0, 2.0, 0.05, "suffix:s") var aviso_placa: float = 0.4
## Golpes de cada placa. v1.0: 1.
@export var golpes_placa: int = 1
@export var cena_placa: PackedScene

@export_group("Varredura")
## Aviso de cada passada: a linha fina mostra o caminho (s). v1.0: 0,8 (era 0,5).
@export_range(0.0, 3.0, 0.05, "suffix:s") var aviso_varredura: float = 0.8
## Primeira passada: laser reto na altura da cabeça, ligado por (s). v1.0: 0,6.
@export_range(0.05, 3.0, 0.05, "suffix:s") var duracao_varredura_alta: float = 0.6
## Segunda passada: o ponto de impacto corre pelo chão até a parede em (s). v1.0: 0,85.
@export_range(0.1, 3.0, 0.05, "suffix:s") var duracao_varredura_chao: float = 0.85
## Onde a segunda passada começa, medido a partir da Máquina (px). v1.0: 280.
@export var inicio_varredura_chao: float = 280.0
## Golpes do laser da varredura. v1.0: 1.
@export var golpes_varredura: int = 1


## A Máquina não tem dificuldade: a mesma vida em qualquer escolha.
func vida_para(_dificuldade: int) -> int:
	return vida


## A Máquina não tem dificuldade: sempre as fases de fases_normal.
func fases_para(_dificuldade: int) -> Array[FaseChefe]:
	return super.fases_para(GameState.Dificuldade.NORMAL)
