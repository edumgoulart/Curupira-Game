class_name SaciChefe
extends Chefe
## O Saci na luta do fim do treino (tutorial.gd põe ele na clareira quando a luta começa).
## Três ataques, um por vez e espaçados (sem combos), sorteados em saco como os outros chefes:
##   redemoinho_baixo: agacha e gira a mão perto do chão; joga um redemoinho rasteiro (pular);
##   redemoinho_alto: gira a mão na altura do peito; joga um redemoinho no ar (abaixar);
##   travessia: o redemoinho grande sobe em volta dele e ele atravessa a clareira até o outro lado.
##     O redemoinho é mais alto que o pulo: só passa de dash.
## Na travessia a caixa de contato acompanha o desenho (caixa da animação no saci.json), então o
## redemoinho grande inteiro machuca, não só o Saci.
##
## Animações (folha saci, gerada; todas também com "_gorro" depois que o gorro voltou):
##   idle, dano, tonto (a derrota), aviso_baixo, joga_baixo, aviso_alto, joga_alto,
##   aviso_travessia, travessia, fim_travessia.
## O desenho do Saci olha para a direita (os outros chefes olham para a esquerda): virar() é o
## contrário da base.
##
## Ele ensina durante a luta (pedido do Eduardo): quando um ataque pega o Curupira, avisa pelo
## sinal curupira_apanhou e o tutorial põe a dica com a tecla no balão. Se a travessia pegar,
## ele repete a travessia até o Curupira passar de dash.

## Um ataque acertou o Curupira (redemoinho_baixo, redemoinho_alto ou travessia).
signal curupira_apanhou(ataque: StringName)

const CENA_BAIXO: PackedScene = preload("res://scenes/redemoinho_saci_baixo.tscn")
const CENA_ALTO: PackedScene = preload("res://scenes/redemoinho_saci_alto.tscn")

## Com o gorro (GameState.devolveu_gorro): usa as animações "_gorro".
var com_gorro: bool = false
## Paredes da clareira (x na cena). O tutorial põe antes de entrar na árvore.
var x_esquerda: float = 0.0
var x_direita: float = 1920.0


func _executar(nome: StringName, _encadeado: bool = false) -> void:
	match nome:
		&"redemoinho_baixo":
			await _redemoinho(false)
		&"redemoinho_alto":
			await _redemoinho(true)
		&"travessia":
			await _travessia()
		_:
			await esperar(0.5)


## Gira a mão (aviso) e joga um redemoinho pequeno para o lado do Curupira.
func _redemoinho(alto: bool) -> void:
	var d := dados as SaciData
	virar(lado_do_alvo() > 0.0)
	reiniciar(&"aviso_alto" if alto else &"aviso_baixo")
	Audio.tocar_som(&"saci_aviso_redemoinho")
	if not await esperar(d.aviso_redemoinho):
		return
	var lado: float = 1.0 if olhando_para_direita() else -1.0
	var r: RedemoinhoSaci = (CENA_ALTO if alto else CENA_BAIXO).instantiate()
	r.position = Vector2(global_position.x + lado * d.distancia_saida,
		global_position.y - (d.altura_redemoinho_alto if alto else 0.0))
	r.velocidade = lado * d.velocidade_redemoinho
	r.limite_esquerda = x_esquerda
	r.limite_direita = x_direita
	var ataque: StringName = &"redemoinho_alto" if alto else &"redemoinho_baixo"
	r.acertou.connect(func(_area: Area2D) -> void: curupira_apanhou.emit(ataque))
	lancar_na_cena(r)
	Audio.tocar_som(&"saci_redemoinho")
	await tocar_e_esperar(&"joga_alto" if alto else &"joga_baixo")


## O redemoinho grande sobe em volta dele e ele atravessa até o outro lado da clareira.
## Pegou o Curupira: avisa (o tutorial mostra "usa o dash") e faz de novo, até ele desviar.
func _travessia() -> void:
	var d := dados as SaciData
	while not derrotado:
		var pegou: Array[bool] = [false]
		var ao_acertar := func(_area: Area2D) -> void: pegou[0] = true
		contato.acertou.connect(ao_acertar)
		var terminou: bool = await _uma_travessia(d)
		contato.acertou.disconnect(ao_acertar)
		if not terminou or not pegou[0]:
			return
		curupira_apanhou.emit(&"travessia")
		if not await esperar(d.pausa_repetir_travessia):
			return


func _uma_travessia(d: SaciData) -> bool:
	var meio: float = (x_esquerda + x_direita) / 2.0
	var destino: float = x_esquerda + d.margem_parede if global_position.x > meio else x_direita - d.margem_parede
	virar(destino > global_position.x)
	reiniciar(&"aviso_travessia")
	Audio.tocar_som(&"saci_aviso_travessia")
	# o funil sobe (animação de aviso) e fica girando parado até a hora de sair
	var subir: float = FolhaSprites.duracao(sprite, animacao(&"aviso_travessia"))
	if not await esperar(minf(subir, d.aviso_travessia)):
		return false
	tocar(&"travessia")
	if not await esperar(maxf(d.aviso_travessia - subir, 0.0)):
		return false
	Audio.tocar_som(&"saci_travessia")
	if not await andar_ate(destino, d.velocidade_travessia):
		return false
	if not await tocar_e_esperar(&"fim_travessia"):
		return false
	virar(lado_do_alvo() > 0.0)
	return true


## A derrota é a animação "tonto"; com o gorro, as "_gorro".
func animacao(nome: StringName) -> StringName:
	if nome == &"derrota":
		nome = &"tonto"
	return StringName(String(nome) + "_gorro") if com_gorro else nome


func virar(para_direita: bool) -> void:
	sprite.scale.x = absf(sprite.scale.x) if para_direita else -absf(sprite.scale.x)
	_ajustar_caixas()


func olhando_para_direita() -> bool:
	return sprite.scale.x > 0.0
