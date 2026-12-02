class_name SonsData
extends Resource
## Ajuste de volume dos efeitos sonoros, para balancear pelo inspetor sem mexer em código.
## Os sons ficam em assets/audio/efeitos/<nome>.wav e são gerados em art/audio/gerador/.
## Um som que não está na lista toca em 0 dB.

## Volume de cada efeito, em dB, somado ao do arquivo. Chave = nome do arquivo sem ".wav".
## Os arquivos já saem do gerador com a mesma altura percebida (-16 LUFS, art/audio/gerador),
## então 0 = igual a todos. Só os que tocam muitas vezes por segundo ficam um pouco abaixo
## (-4: Tiro de Folha, Feitiço, placa da Máquina, pouso, mover, tiro no tronco da Cuca; -2: acerto
## no chefe), porque a repetição faz eles parecerem mais altos. Para o jogador, valem os sliders
## das Opções.
@export var volumes_db: Dictionary = {}
## Tempo mínimo (s) entre duas vezes o mesmo som, para não embolar quando ele dispara em
## sequência (ex.: vários golpes no mesmo instante).
@export_range(0.0, 0.3, 0.01, "suffix:s") var intervalo_minimo: float = 0.05


func volume_db(nome: StringName) -> float:
	return float(volumes_db.get(nome, 0.0))
