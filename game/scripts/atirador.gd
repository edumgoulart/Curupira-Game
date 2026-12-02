class_name Atirador
extends Marker2D
## Dispara o ataque básico e o especial equipados. Filho do Curupira; a posição deste Marker2D
## é o ponto de onde o projétil sai. O Curupira põe ele na mão a cada frame (ponto "mao" da
## folha de pixel art); sem isso, vale a posição do editor, espelhada pelo lado.
##
## Cuida só da cadência e de criar o projétil. Quem decide QUANDO tentar atirar é o Curupira.

## Avisa que um tiro BÁSICO acertou, com quanto ele carrega o especial (GDD: carga por acerto).
signal acerto_basico(carga: int)
## Avisa que um ataque saiu de fato (básico ou especial). O Curupira usa para tocar a animação de ataque.
signal disparou

## Ataque básico equipado. Depois a tela de seleção troca este recurso antes da fase.
@export var ataque: AtaqueData
## Especial equipado. Depois a tela de seleção troca este recurso antes da fase.
@export var especial: EspecialData

## true = o Curupira põe o Atirador na mão a cada frame (não espelha pela posição do editor).
var seguindo_mao: bool = false
var _tempo_recarga: float = 0.0
# Distância horizontal do ponto de tiro ao centro do Curupira, olhando para a direita.
var _x_base: float = 0.0


func _ready() -> void:
	_x_base = absf(position.x)
	# Usa os ataques escolhidos na tela de seleção; se não houver escolha, fica com os do inspetor.
	if GameState.basico_equipado != "":
		ataque = load(GameState.basico_equipado)
	if GameState.especial_equipado != "":
		especial = load(GameState.especial_equipado)


func _physics_process(delta: float) -> void:
	_tempo_recarga -= delta


## Chamado a cada frame enquanto o botão de ataque está segurado.
## Só dispara se a recarga (1 / tiros_por_segundo) já passou.
## multiplicador < 1 deixa a cadência mais lenta (lentidão da poça da Cuca).
## angulo: mira em graus (0 = frente, -90 = cima, 90 = baixo).
func tentar_atirar(direcao: int, multiplicador: float = 1.0, angulo: float = 0.0) -> void:
	if ataque == null:
		return
	# is_zero_approx: mesmo motivo do dash — 0,2 - 12 × (1/60) não dá 0 exato em float.
	if _tempo_recarga > 0.0 and not is_zero_approx(_tempo_recarga):
		return
	_tempo_recarga = 1.0 / (ataque.tiros_por_segundo * multiplicador)

	var projetil: Projetil = _criar(ataque.cena_projetil, ataque.dano, ataque.velocidade_projetil, direcao, angulo)
	projetil.curva = ataque.curva
	projetil.duracao_maxima = ataque.duracao_maxima
	projetil.som_impacto = ataque.som_impacto
	_lancar(projetil)
	Audio.tocar_som(ataque.som)
	# Só o básico carrega o especial: cada acerto soma a carga do ataque equipado.
	var carga: int = ataque.carga_por_acerto
	projetil.acertou.connect(func(alvo: Area2D) -> void:
		if not (alvo is Hurtbox) or (alvo as Hurtbox).carrega_especial:
			acerto_basico.emit(carga))
	disparou.emit()


## Dispara o especial. Quem confere se a barra está cheia é o Curupira.
## Dois tipos: projétil (sai voando, ex.: Instinto Selvagem) ou feixe preso ao Curupira
## (ex.: Canhão Flamejante, que fica como filho deste Atirador e anda/cai junto com ele).
## angulo: mira em graus (0 = frente, -45 = diagonal para cima, -90 = cima).
## chao_y: altura (global) do chão sob o Curupira, ou INF se ele está no ar. Ver _tirar_do_chao.
func atirar_especial(direcao: int, angulo: float = 0.0, chao_y: float = INF) -> void:
	if especial == null:
		return
	var no: Node = especial.cena_projetil.instantiate()
	if no is FeixeCanhao:
		if not seguindo_mao:
			position.x = _x_base * direcao
		no.configurar(especial, float(direcao), angulo)
		add_child(no)
	else:
		no.free()
		# Arremesso (Poção Maldita): sempre para a frente, no ângulo do .tres, não importa a mira.
		var angulo_golpe: float = -especial.angulo_arremesso if especial.e_arremesso() else angulo
		var projetil: Projetil = _criar(especial.cena_projetil, especial.dano, especial.velocidade_projetil, direcao, angulo_golpe)
		projetil.gravidade = especial.gravidade_arremesso()
		projetil.veneno_por_segundo = especial.veneno_por_segundo
		projetil.duracao_veneno = especial.duracao_veneno
		projetil.lentidao = especial.lentidao
		projetil.duracao_lentidao = especial.duracao_lentidao
		projetil.e_especial = true
		_tirar_do_chao(projetil, chao_y)
		_lancar(projetil)
	Audio.tocar_som(especial.som)
	disparou.emit()


## Cria o projétil SEM pôr na cena: quem chama ainda preenche curva/veneno antes,
## porque o _ready do projétil já usa esses valores.
func _criar(cena: PackedScene, dano: int, velocidade: float, direcao: int, angulo: float = 0.0) -> Projetil:
	if not seguindo_mao:
		position.x = _x_base * direcao
	var projetil: Projetil = cena.instantiate()
	projetil.configurar(dano, velocidade, float(direcao), angulo)
	projetil.global_position = global_position
	return projetil


## Agachado, a mão fica a 24-32 px do chão, e a caixa dos especiais é maior que isso (onça com
## raio 48). O projétil nascia encostando no chão e sumia no mesmo frame (o projétil some ao
## tocar o mundo). Aqui ele sobe só o bastante para a caixa ficar acima do chão.
func _tirar_do_chao(projetil: Projetil, chao_y: float) -> void:
	if is_inf(chao_y):
		return
	var forma := projetil.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if forma == null or forma.shape == null:
		return
	var metade: float = forma.shape.get_rect().size.y / 2.0
	var limite: float = chao_y - forma.position.y - metade - 2.0
	projetil.global_position.y = minf(projetil.global_position.y, limite)


func _lancar(projetil: Projetil) -> void:
	# Projétil vai para a cena atual, não para o Curupira: assim não anda junto com ele.
	get_tree().current_scene.add_child(projetil)
