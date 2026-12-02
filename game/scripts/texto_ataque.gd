class_name TextoAtaque
extends RefCounted
## Os números da ficha de cada ataque no painel do mapa, calculados dos campos do AtaqueData /
## EspecialData. Nada de número escrito à mão aqui: mudou o .tres, a ficha muda junto.
## Cada linha é [rótulo, valor]; o painel põe uma embaixo da outra.


## Básico: dano, cadência (a "recarga" entre um tiro e outro), dano por segundo e quanto
## carrega o especial. carga_cheia = pontos que o especial escolhido precisa (GDD: 100).
static func numeros_basico(a: AtaqueData, carga_cheia: int) -> Array[PackedStringArray]:
	var linhas: Array[PackedStringArray] = []
	linhas.append(PackedStringArray(["Dano por tiro", str(a.dano)]))
	var recarga: float = 1.0 / a.tiros_por_segundo if a.tiros_por_segundo > 0.0 else 0.0
	var unidade: String = "tiro/s" if is_equal_approx(a.tiros_por_segundo, 1.0) else "tiros/s"
	linhas.append(PackedStringArray(["Cadência", "%s %s · recarga de %s s" % [numero(a.tiros_por_segundo), unidade, numero(recarga, 0.01)]]))
	linhas.append(PackedStringArray(["Dano por segundo", str(roundi(a.dano * a.tiros_por_segundo))]))
	var acertos: int = ceili(float(carga_cheia) / maxi(a.carga_por_acerto, 1))
	linhas.append(PackedStringArray(["Carga do especial", "+%d por acerto · enche com %d acertos" % [a.carga_por_acerto, acertos]]))
	return linhas


## Especial: dano, o efeito (feixe, veneno ou lentidão) e o custo na barra.
static func numeros_especial(e: EspecialData) -> Array[PackedStringArray]:
	var linhas: Array[PackedStringArray] = []
	if e.duracao_disparo > 0.0 and e.pulsos > 0:
		linhas.append(PackedStringArray(["Dano", "até %d · %d pulsos de %d" % [e.dano, e.pulsos, e.dano / e.pulsos]]))
		linhas.append(PackedStringArray(["Disparo", "%s s, parado no lugar" % numero(e.duracao_disparo)]))
	elif e.veneno_por_segundo > 0:
		var total: int = e.dano + roundi(e.veneno_por_segundo * e.duracao_veneno)
		linhas.append(PackedStringArray(["Dano", "%d no impacto" % e.dano]))
		linhas.append(PackedStringArray(["Veneno", "%d/s por %s s · %d no total" % [e.veneno_por_segundo, numero(e.duracao_veneno), total]]))
	else:
		linhas.append(PackedStringArray(["Dano", str(e.dano)]))
	if e.e_arremesso():
		linhas.append(PackedStringArray(["Arremesso", "em arco a %d°, sempre para a frente" % roundi(e.angulo_arremesso)]))
	if e.lentidao > 0.0:
		linhas.append(PackedStringArray(["Lentidão", "chefe %d%% mais lento por %s s" % [roundi(e.lentidao * 100.0), numero(e.duracao_lentidao)]]))
	linhas.append(PackedStringArray(["Custo", "a barra do especial cheia (%d)" % e.carga_necessaria]))
	return linhas


## 1.5 -> "1,5"; 5.0 -> "5"; 0.25 com passo 0.01 -> "0,25" (vírgula decimal, como no GDD).
static func numero(valor: float, passo: float = 0.1) -> String:
	var texto: String = String.num(snappedf(valor, passo), 2)
	if texto.contains("."):
		texto = texto.rstrip("0").trim_suffix(".")
	return texto.replace(".", ",")
