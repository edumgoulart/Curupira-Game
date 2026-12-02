extends SceneTree
## Teste do painel do mapa (headless): abre o painel com os três seres libertados (todos os
## ataques liberados), passa por cada básico e cada especial e confere a ficha: descrição, números
## e a foto (VitrineAtaque) atirando e acertando a garrafa. Confere também se o painel cabe na
## tela. Tira prints se FOTOS estiver ligado (PASTA_FOTOS = onde salvar).
##
## Rodar com --fixed-fps 60 --disable-vsync (senão espera o tempo de verdade).
## Trocar o ataque no painel salva o jogo (GameState.equipar): o teste guarda o save.cfg do
## começo e põe ele de volta no fim, para não deixar os três chefes "vencidos" no save de ninguém.

const QUADROS_POR_ATAQUE: int = 360   # 6 s: dá para o veneno de 8 s não acabar, mas os tiros saem
const QUADRO_FOTO: int = 100
const SAVE: String = "user://save.cfg"

var painel: Node
var gs: Node
var falhas := 0
var fotos := OS.get_environment("FOTOS") != ""
var pasta := OS.get_environment("PASTA_FOTOS")
var _quadro := 0
var _etapa := 0          # 0..3 básicos, 4..7 especiais
var _acertos := 0
var _vistos := {}
var _tinha_save := false
var _save_antes := PackedByteArray()


func _initialize() -> void:
	gs = root.get_node("GameState")
	_tinha_save = FileAccess.file_exists(SAVE)
	if _tinha_save:
		_save_antes = FileAccess.get_file_as_bytes(SAVE)
	painel = load("res://scenes/painel_fase.tscn").instantiate()
	root.add_child(painel)


func _ok(cond: bool, txt: String) -> void:
	print(("OK   " if cond else "FALHA ") + txt)
	if not cond:
		falhas += 1


func _foto(nome: String) -> void:
	if fotos:
		root.get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])


func _vitrine_da_etapa() -> Control:
	return painel.get_node("%VitrineBasico") if _etapa < 4 else painel.get_node("%VitrineEspecial")


func _process(_delta: float) -> bool:
	_quadro += 1
	if _quadro == 1:
		# No primeiro quadro: o GameState já leu o save (no _initialize ainda não).
		gs.concluidas.assign(["fase1", "fase2", "fase3"])
		painel.abrir("mula", load("res://dados/chefes/mula.tres"))
		_ok(painel.visible and paused, "painel abre e pausa")
		_ok(painel._basicos.size() == 4 and painel._especiais.size() == 4, "4 básicos e 4 especiais liberados")
		painel._i_basico = 0
		painel._i_especial = 0
		painel._salvar_escolha()
		painel.vitrine_basico.reiniciar()
		painel.vitrine_especial.reiniciar()
		return false
	if _quadro == 3:
		# Confere o tamanho, não a posição: no headless a janela é quadrada e o aspect "expand"
		# estica a tela na vertical, então o painel não fica no meio de 1080.
		var caixa: Rect2 = painel.get_node("Painel").get_global_rect()
		print("  painel: ", caixa)
		_ok(caixa.size.y <= 1080.0 - 40.0, "painel cabe na altura da tela, com folga (%d px)" % caixa.size.y)
		_ok(caixa.size.x <= 1920.0 - 80.0, "painel cabe na largura da tela, com folga (%d px)" % caixa.size.x)
		for nome in ["%NumerosBasico", "%NumerosEspecial", "%DescricaoBasico", "%DescricaoEspecial"]:
			var no: Control = painel.get_node(nome)
			print("  ", nome, " ", no.size)
	var vitrine := _vitrine_da_etapa()
	# Conta acertos pelas faíscas novas (efeito_acerto) na camada de tiros da foto. Pelo desenho,
	# não pelo nome: o Godot renomeia as repetidas para @Sprite2D@N.
	for no in vitrine.get_node("Tiros").get_children():
		if _vistos.has(no.get_instance_id()):
			continue
		_vistos[no.get_instance_id()] = true
		var quadros: Variant = no.get("quadros")
		if quadros is Array and not quadros.is_empty() and quadros[0].resource_path.contains("/acerto_"):
			_acertos += 1
	var local := _quadro - 3
	if local == QUADRO_FOTO:
		var nome: String = (painel._basicos[painel._i_basico].nome if _etapa < 4 else painel._especiais[painel._i_especial].nome)
		_foto("painel_%d_%s" % [_etapa, nome.to_snake_case().replace("'", "")])
	if local >= QUADROS_POR_ATAQUE:
		_conferir_etapa()
		_etapa += 1
		_acertos = 0
		_quadro = 3
		if _etapa == 4:
			painel._i_especial = 0
		if _etapa >= 8:
			painel.fechar()
			_ok(not painel.visible and not paused, "painel fecha e despausa")
			_restaurar_save()
			print("FALHAS: ", falhas)
			quit(1 if falhas > 0 else 0)
			return true
		if _etapa < 4:
			painel._trocar_basico(1)
		elif _etapa > 4:
			painel._trocar_especial(1)
		else:
			painel.vitrine_especial.reiniciar()
	return false


func _conferir_etapa() -> void:
	if _etapa < 4:
		var b: Resource = painel._basicos[painel._i_basico]
		var grade: GridContainer = painel.get_node("%NumerosBasico")
		print("== básico ", b.nome, ": ", _textos(grade))
		_ok(painel.get_node("%DescricaoBasico").text == b.descricao and b.descricao != "", "%s: descrição" % b.nome)
		_ok(grade.get_child_count() == 8, "%s: 4 linhas de números" % b.nome)
		# Em 6 s atirando 3 s por ciclo: pelo menos metade dos tiros da cadência acerta a garrafa.
		var esperado: int = int(b.tiros_por_segundo * 3.0 * 0.5)
		_ok(_acertos >= maxi(esperado, 1), "%s: foto acerta a garrafa (%d acertos, esperado >= %d)" % [b.nome, _acertos, esperado])
	else:
		var e: Resource = painel._especiais[painel._i_especial]
		var grade: GridContainer = painel.get_node("%NumerosEspecial")
		print("== especial ", e.nome, ": ", _textos(grade))
		_ok(painel.get_node("%DescricaoEspecial").text == e.descricao and e.descricao != "", "%s: descrição" % e.nome)
		_ok(grade.get_child_count() >= 4, "%s: linhas de números" % e.nome)
		var minimo: int = e.pulsos if e.pulsos > 0 else 1
		_ok(_acertos >= minimo, "%s: foto acerta a garrafa (%d acertos, esperado >= %d)" % [e.nome, _acertos, minimo])


func _textos(grade: GridContainer) -> String:
	var partes: PackedStringArray = []
	for i in range(0, grade.get_child_count(), 2):
		partes.append("%s = %s" % [grade.get_child(i).text, grade.get_child(i + 1).text])
	return " | ".join(partes)


func _restaurar_save() -> void:
	if _tinha_save:
		var arquivo := FileAccess.open(SAVE, FileAccess.WRITE)
		arquivo.store_buffer(_save_antes)
		arquivo.close()
	elif FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
