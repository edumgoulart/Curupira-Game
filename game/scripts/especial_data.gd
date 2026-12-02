class_name EspecialData
extends Resource
## Dados de um ataque especial. Um .tres por especial em dados/ataques/.
## Valores de dano vêm da tabela "Especiais" do GDD.

## Nome mostrado na tela de seleção de ataques.
@export var nome: String = ""
## O que o especial faz e como funciona, mostrado na ficha do painel do mapa (uma ou duas
## frases). Os números (dano, veneno, lentidão) a ficha calcula sozinha dos campos abaixo.
@export_multiline var descricao: String = ""
## Dano total do especial. Instinto Selvagem (GDD): 150. Canhão Flamejante (GDD): até 200.
@export var dano: int = 150
## Velocidade do projétil (px/s), para especiais que são projétil. Instinto Selvagem: 1200 (combinado).
@export var velocidade_projetil: float = 1200.0
## Quanto tempo o Curupira fica parado disparando (s). 0 = dispara e segue (Instinto Selvagem).
## Canhão Flamejante (GDD): 1,5.
@export_range(0.0, 5.0, 0.05, "suffix:s") var duracao_disparo: float = 0.0
## Em quantos pulsos o dano é dividido, para especiais contínuos (feixe). 0 = acerto único.
## Canhão Flamejante (combinado): 10 pulsos de 20.
@export var pulsos: int = 0
## Pontos de carga para poder disparar. GDD: a barra tem 100 pontos.
@export var carga_necessaria: int = 100
## Veneno aplicado no chefe ao acertar (dano por segundo). 0 = sem veneno.
## Poção Maldita (GDD): 20 por segundo.
@export var veneno_por_segundo: int = 0
## Duração do veneno (s); reaplicar só renova o tempo. Poção Maldita (GDD): 8.
@export var duracao_veneno: float = 0.0
## Lentidão aplicada no chefe ao acertar (0,4 = 40% mais lento). 0 = sem lentidão.
## Bolha Abissal (GDD): 40%.
@export_range(0.0, 0.9, 0.05) var lentidao: float = 0.0
## Duração da lentidão (s); reaplicar renova. Bolha Abissal (GDD): 6.
@export var duracao_lentidao: float = 0.0
## Arremesso (Poção Maldita, pedido do Eduardo): o projétil sai sempre para a frente, a
## angulo_arremesso, não importa a mira, sobe e cai. É a distância (px) em que ele volta à altura
## da mão; a gravidade sai dela e da velocidade_projetil (gravidade_arremesso). 0 = voa reto na
## mira, como os outros especiais.
@export var alcance_arremesso: float = 0.0
## Ângulo de saída do arremesso, em graus acima da horizontal. Poção Maldita (Eduardo): 45.
@export_range(10.0, 80.0, 1.0, "suffix:°") var angulo_arremesso: float = 45.0
## Cena do especial: um Projetil (sai voando) ou um FeixeCanhao (preso ao Curupira).
@export var cena_projetil: PackedScene
## Gesto do Curupira ao disparar: as animações especial_<animacao>_<mira>_inicio/_loop/_fim da
## folha (onca, canhao, pocao ou bolha). Só visual; o golpe sai quando acaba o "_inicio".
@export var animacao: String = "onca"
## Fase cujo chefe libera este especial ("" = especial inicial). Ex.: "fase1" = Mula sem Cabeça.
@export var fase_que_libera: String = ""
## Som ao disparar (Audio.tocar_som: assets/audio/efeitos/<som>.wav). Vazio = sem som.
@export var som: StringName = &""


## true = sai em arco (ver alcance_arremesso), false = voa reto na mira.
func e_arremesso() -> bool:
	return alcance_arremesso > 0.0


## Gravidade (px/s²) do arremesso: saindo a velocidade_projetil e a angulo_arremesso, o projétil
## volta à altura da mão a alcance_arremesso de distância (alcance = v²·sen(2θ)/g). 0 = sem arco.
func gravidade_arremesso() -> float:
	if not e_arremesso():
		return 0.0
	return velocidade_projetil * velocidade_projetil * sin(deg_to_rad(2.0 * angulo_arremesso)) / alcance_arremesso
