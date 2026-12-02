extends SceneTree
## Teste headless da Poção Maldita em arco (pedido do Eduardo: jogada como poção, sempre a 45° para
## a frente, de perto):
##   1. Na arena da Mula, com ela sem caixa: mirando para cima, a poção sai mesmo assim a 45° para
##      a frente, volta à altura de onde saiu no alcance do .tres e quebra no chão.
##   2. Em cada arena, com o chefe parado (congelado depois da entrada): o Curupira joga do chão e
##      do alto do pulo de vários lugares onde consegue ficar, e o teste conta de onde acerta.
##      Falha se algum chefe não puder ser acertado de lugar nenhum.
## Imprime "FALHOU" em cada conferência que não bate e "FIM" no final.
##   godot --headless --path game --fixed-fps 60 --disable-vsync --script res://testes/teste_pocao.gd

const POCAO: String = "res://dados/ataques/pocao_maldita.tres"
const NIVEIS := ["level1", "level2", "level3", "level4"]
## Passo entre um lugar e outro (px) e a folga das paredes da arena.
const PASSO_X: float = 60.0
const BORDA_ARENA: float = 900.0
const ESPERA_ENTRADA: int = 150

var _falhas: int = 0
var _nivel: Node
var _cur: Node
var _chefe: Node
var _pocao: Resource
var _i_nivel: int = -1
var _t: int = 0
var _etapa: String = ""
# Lugares a testar no nível atual: [x, no_pulo].
var _lugares: Array = []
var _i_lugar: int = 0
var _chao_y: float = 0.0
var _projetil: Node = null
var _acertou: bool = false
var _apertou: bool = false
var _trajeto := PackedVector2Array()
var _acertos: Array = []


func _initialize() -> void:
	var gs: Node = root.get_node("GameState")
	gs.basico_equipado = "res://dados/ataques/tiro_de_folha.tres"
	gs.especial_equipado = POCAO
	_pocao = load(POCAO)
	_proximo_nivel()


func _conferir(ok: bool, texto: String) -> void:
	print(("  ok      " if ok else "  FALHOU  ") + texto)
	if not ok:
		_falhas += 1


func _soltar() -> void:
	for a in ["move_left", "move_right", "crouch", "aim_up", "aim_lock", "jump", "attack_basic", "attack_special", "dash"]:
		Input.action_release(a)


func _proximo_nivel() -> void:
	if _nivel:
		_nivel.queue_free()
		_nivel = null
	_i_nivel += 1
	if _i_nivel >= NIVEIS.size():
		print("FIM", "  (", _falhas, " falhas)")
		quit(1 if _falhas > 0 else 0)
		return
	print("== ", NIVEIS[_i_nivel])
	_nivel = load("res://scenes/%s.tscn" % NIVEIS[_i_nivel]).instantiate()
	# Pega o projétil no instante em que entra na cena, ainda no ponto de onde saiu.
	_nivel.child_entered_tree.connect(_ao_entrar)
	root.add_child(_nivel)
	current_scene = _nivel
	_cur = _nivel.find_child("Curupira", true, false)
	_chefe = null
	for n in _nivel.get_children():
		if n.has_method("limiares_fase"):
			_chefe = n
	_etapa = "entrada"
	_t = 0
	_acertos = []


func _physics_process(_delta: float) -> bool:
	if _nivel == null:
		return false
	_t += 1
	_soltar()
	_cur._tempo_invencivel = 999.0
	_chefe.vida.atual = _chefe.vida.maximo
	match _etapa:
		"entrada":
			if _t == 30:
				_chao_y = _cur.global_position.y
			if _t >= ESPERA_ENTRADA:
				_congelar_chefe()
				_montar_lugares()
				_etapa = "alcance" if _i_nivel == 0 else "lugar"
				_i_lugar = 0
				_t = 0
		"alcance":
			_passo_alcance()
		"lugar":
			_passo_lugar()
	return false


## O chefe para onde está (sem atacar nem andar), mas a caixa que leva dano continua na física.
## Na Mula, o teste do alcance tira a caixa também (o arco não pode bater nela).
func _congelar_chefe() -> void:
	_chefe.process_mode = Node.PROCESS_MODE_DISABLED
	for area: Area2D in _chefe.find_children("*", "Area2D", true, false):
		if area.collision_layer & 8:  # layer 4, enemy (hurtbox)
			area.process_mode = Node.PROCESS_MODE_ALWAYS
	for p in _nivel.get_children():
		if _classe(p) == &"ProjetilChefe" or p.is_in_group("ataques_chefe"):
			p.queue_free()


## Lugares onde o Curupira consegue ficar: dentro da arena e, no Boto, na areia (entre os limites).
func _montar_lugares() -> void:
	var minimo: float = -BORDA_ARENA
	var maximo: float = BORDA_ARENA
	var esq := _nivel.get_node_or_null("LimiteAreiaEsquerdo") as Node2D
	var dir := _nivel.get_node_or_null("LimiteAreiaDireito") as Node2D
	if esq:
		minimo = esq.global_position.x + 60.0
	if dir:
		maximo = dir.global_position.x - 60.0
	var caixa: Rect2 = _caixa_chefe()
	print("  caixa do chefe: ", caixa, "   lugares de ", minimo, " a ", maximo)
	_lugares = []
	var x: float = minimo
	while x <= maximo:
		# Encostado no chefe não vale (o contato já dá dano).
		if x < caixa.position.x - 60.0 or x > caixa.end.x + 60.0:
			_lugares.append([x, false])
			_lugares.append([x, true])
		x += PASSO_X


## Junta as caixas que levam dano do chefe (globais).
func _caixa_chefe() -> Rect2:
	var caixa := Rect2()
	var primeira := true
	for area: Area2D in _chefe.find_children("*", "Area2D", true, false):
		if not (area.collision_layer & 8):
			continue
		for forma: CollisionShape2D in area.find_children("*", "CollisionShape2D", false, false):
			if forma.shape == null or forma.disabled:
				continue
			var r: Rect2 = forma.shape.get_rect()
			var xf: Transform2D = forma.global_transform
			var global := Rect2(xf * r.position, Vector2.ZERO).expand(xf * r.end)
			caixa = global if primeira else caixa.merge(global)
			primeira = false
	return caixa


# --- 1. alcance no chão, mirando para cima --------------------------------------------------------

func _passo_alcance() -> void:
	if _t == 1:
		for area: Area2D in _chefe.find_children("*", "Area2D", true, false):
			area.monitorable = false
		_preparar_lugar(-700.0, 1)
	if _t >= 5 and _t < 20:
		Input.action_press("aim_up")
	if _t == 15:
		_apertar()
	if _projetil != null and is_instance_valid(_projetil):
		_trajeto.append(_projetil.global_position)
	# O golpe sai depois do preparo (0,2 s): espera ele sair e quebrar.
	var quebrou: bool = _projetil_visto and not is_instance_valid(_projetil)
	if quebrou or _t > 240:
		_conferir(_projetil_visto, "poção saiu")
		if _trajeto.size() > 3:
			var saida: Vector2 = _trajeto[0]
			var a: float = rad_to_deg((_trajeto[2] - _trajeto[1]).angle())
			_conferir(absf(a + 45.0) < 3.0, "mirando para cima, sai a 45° para a frente (%.1f°)" % a)
			# Onde voltou à altura da saída (interpolando entre os dois quadros).
			var volta: float = NAN
			for i in range(2, _trajeto.size()):
				if _trajeto[i - 1].y < saida.y and _trajeto[i].y >= saida.y:
					var f: float = (saida.y - _trajeto[i - 1].y) / (_trajeto[i].y - _trajeto[i - 1].y)
					volta = lerpf(_trajeto[i - 1].x, _trajeto[i].x, f) - saida.x
			var alcance: float = _pocao.alcance_arremesso
			_conferir(absf(volta - alcance) < 12.0, "volta à altura da mão a %.0f px (alcance do .tres: %.0f)" % [volta, alcance])
			var topo: float = saida.y
			for p in _trajeto:
				topo = minf(topo, p.y)
			print("    sobe %.0f px acima da mão e voa %.2f s" % [saida.y - topo, _trajeto.size() / 60.0])
			var fim: Vector2 = _trajeto[_trajeto.size() - 1]
			_conferir(fim.y > saida.y, "quebrou no chão (y final %.0f, chão %.0f)" % [fim.y, _chao_y])
		for area: Area2D in _chefe.find_children("*", "Area2D", true, false):
			area.monitorable = true
		_etapa = "lugar"
		_i_lugar = 0
		_t = 0


# --- 2. de onde acerta cada chefe --------------------------------------------------------------

func _passo_lugar() -> void:
	if _i_lugar >= _lugares.size():
		_resumo()
		_proximo_nivel()
		return
	var x: float = _lugares[_i_lugar][0]
	var no_pulo: bool = _lugares[_i_lugar][1]
	var caixa: Rect2 = _caixa_chefe()
	var dir: int = 1 if caixa.get_center().x > x else -1
	if _t == 1:
		_preparar_lugar(x, dir)
	if no_pulo:
		# Segura o pulo até o alto (pulo variável) e joga lá.
		if _t >= 6 and not _apertou:
			Input.action_press("jump")
		if _t > 10 and not _apertou and _cur.velocity.y >= 0.0:
			_apertar()
	elif _t == 6:
		_apertar()
	var acabou: bool = _apertou and _t > 12 and (_projetil == null or not is_instance_valid(_projetil)) and _projetil_visto
	if acabou or _t > 200:
		if _acertou:
			_acertos.append([x, no_pulo])
		_i_lugar += 1
		_t = 0


func _resumo() -> void:
	var chao: Array = _acertos.filter(func(a: Array) -> bool: return not a[1]).map(func(a: Array) -> float: return a[0])
	var pulo: Array = _acertos.filter(func(a: Array) -> bool: return a[1]).map(func(a: Array) -> float: return a[0])
	print("  acerta do chão em x = ", chao)
	print("  acerta do alto do pulo em x = ", pulo)
	_conferir(not _acertos.is_empty(), "%s: dá para acertar a poção de algum lugar (%d de %d)" % [NIVEIS[_i_nivel], _acertos.size(), _lugares.size()])


# --- comum --------------------------------------------------------------------------------------

var _projetil_visto: bool = false


func _preparar_lugar(x: float, dir: int) -> void:
	_cur.global_position = Vector2(x, _chao_y)
	_cur.velocity = Vector2.ZERO
	_cur.olhando_para = dir
	_cur.carga.adicionar(1000)
	_projetil = null
	_projetil_visto = false
	_acertou = false
	_apertou = false
	_trajeto = PackedVector2Array()


func _apertar() -> void:
	Input.action_press("attack_special")
	_apertou = true


func _ao_entrar(n: Node) -> void:
	if _projetil_visto or _classe(n) != &"Projetil" or not n.e_especial:
		return
	_projetil = n
	_projetil_visto = true
	n.acertou.connect(_ao_acertar)
	_trajeto = PackedVector2Array([n.global_position])


func _ao_acertar(_alvo: Area2D) -> void:
	_acertou = true


# Sem citar as classes pelo nome: no modo --script este arquivo compila antes dos autoloads.
func _classe(n: Node) -> StringName:
	var s: Script = n.get_script()
	return s.get_global_name() if s else &""
