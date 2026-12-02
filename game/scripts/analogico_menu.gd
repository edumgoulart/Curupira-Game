class_name AnalogicoMenu
extends RefCounted
## O analógico esquerdo como as setas ◀ / ▶ de um menu: cada empurrão para o lado é um toque.
##
## Por que existe: o direcional manda um "apertou" e um "soltou", mas o analógico manda um evento
## a cada mudança de posição. São dezenas por empurrão (o valor subindo e a tremedeira do dedo), e
## o Godot conta como "apertado" cada um que passa da zona morta. Tratando evento a evento, como o
## direcional, um empurrão trocava o ataque do painel umas 13 vezes.
## Aqui o empurrão só conta quando o analógico sai do meio e passa da metade (APERTA), e só conta de
## novo depois que ele volta quase ao meio (SOLTA). A folga entre os dois segura a tremedeira.
## Empurrão mais para cima ou para baixo do que para o lado não conta: é o jogador indo de uma linha
## do menu para outra. Cada controle ligado tem a sua posição: a tremedeira de um parado na mesa não
## "solta" o analógico de quem está jogando.
##
## Uso: chamar passo() em todo evento do eixo de lado (e_horizontal), mesmo os que não vão trocar
## nada, para ele saber onde o analógico está; e reiniciar() quando o menu abre.

## Quanto o analógico precisa ir para o lado para contar um toque (0 = meio, 1 = no fim).
const APERTA: float = 0.5
## Abaixo disso ele voltou ao meio e pode contar de novo.
const SOLTA: float = 0.3

## Para onde o analógico de cada controle está empurrado agora: -1 esquerda, 0 meio, 1 direita.
## A chave é o aparelho (InputEvent.device); controle que ainda não mexeu está no meio.
var _lados: Dictionary[int, int] = {}


## Evento do analógico esquerdo, no eixo de lado.
static func e_horizontal(event: InputEvent) -> bool:
	return event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_X


## Ao abrir o menu: se o analógico já está empurrado (o Curupira chegou andando), só conta depois de
## voltar ao meio. Sem isso, a primeira tremidinha do dedo trocaria a opção sozinha.
func reiniciar() -> void:
	_lados.clear()
	for aparelho: int in Input.get_connected_joypads():
		var x: float = Input.get_joy_axis(aparelho, JOY_AXIS_LEFT_X)
		if absf(x) > SOLTA:
			_lados[aparelho] = 1 if x > 0.0 else -1


## -1 ou 1 quando este evento é um empurrão novo para o lado; 0 nos outros.
func passo(event: InputEventJoypadMotion) -> int:
	var x: float = event.axis_value
	var lado: int = _lados.get(event.device, 0)
	# Voltou ao meio (ou foi direto para o outro lado): libera para o próximo toque.
	if lado != 0 and x * lado < SOLTA:
		lado = 0
		_lados[event.device] = 0
	if lado != 0 or absf(x) < APERTA:
		return 0
	if absf(Input.get_joy_axis(event.device, JOY_AXIS_LEFT_Y)) > absf(x):
		return 0
	lado = 1 if x > 0.0 else -1
	_lados[event.device] = lado
	return lado
