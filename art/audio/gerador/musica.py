"""Motor de música: instrumentos sintetizados, sequenciador por compasso e reverb.

Uma música é uma lista de eventos (tempo em batidas, duração em batidas, instrumento, nota,
intensidade). 'renderizar' toca tudo no andamento pedido, põe reverb e emenda o fim no começo
para o laço não ter corte.

Instrumentos (todos sintetizados aqui, sem amostras de terceiros):
  violao, flauta, baixo, caixinha (de música), zabumba, aro, triangulo, ganza,
  e os de 8 bits: chip_lider, chip_baixo, chip_ruido.
"""

import math
import random

from sintetizador import TAXA, amostras, nota, _filtro

# ------------------------------------------------------------------------ apoio


def _freq(n):
    return nota(n) if isinstance(n, str) else float(n)


def _soltar(sinal: list, segundos: float) -> list:
    r = min(amostras(segundos), len(sinal))
    for i in range(r):
        sinal[len(sinal) - r + i] *= (1 - (i + 1) / r) ** 2
    return sinal


def _ataque(sinal: list, segundos: float) -> list:
    a = min(amostras(segundos), len(sinal))
    for i in range(a):
        sinal[i] *= i / a
    return sinal


# --------------------------------------------------------------- instrumentos


def violao(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Corda de nylon dedilhada (Karplus-Strong com o ataque já abafado)."""
    f = _freq(n)
    rng = random.Random(semente * 7919 + int(f))
    periodo = max(2, int(round(TAXA / f)))
    buf = [rng.uniform(-1, 1) for _ in range(periodo)]
    for _ in range(2):  # dedo, não palheta: tira o brilho do começo
        buf = [(buf[i] + buf[i - 1]) * 0.5 for i in range(periodo)]
    total = amostras(min(dur + 0.6, 3.5))
    perda = 0.998 if f < 200 else 0.9965
    saida = [0.0] * total
    for i in range(total):
        j = i % periodo
        a = buf[j]
        saida[i] = a
        buf[j] = perda * 0.5 * (a + buf[(j + 1) % periodo])
    return [x * vel for x in _soltar(saida, 0.15)]


def flauta(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Flauta doce / pífano: seno com um pouco de 2º harmônico, sopro e vibrato que entra devagar."""
    f = _freq(n)
    total = amostras(dur + 0.12)
    rng = random.Random(semente + int(f))
    fase = 0.0
    saida = [0.0] * total
    sopro = 0.0
    for i in range(total):
        t = i / TAXA
        vib = 1 + 0.0055 * math.sin(2 * math.pi * 5.2 * t) * min(1.0, max(0.0, (t - 0.18) / 0.3))
        fase = (fase + f * vib / TAXA) % 1.0
        sopro = 0.93 * sopro + 0.07 * rng.uniform(-1, 1)
        x = math.sin(2 * math.pi * fase) + 0.22 * math.sin(4 * math.pi * fase) \
            + 0.06 * math.sin(6 * math.pi * fase)
        saida[i] = x + 0.5 * sopro * (1 + math.sin(2 * math.pi * fase))
    _ataque(saida, 0.045)
    _soltar(saida, 0.11)
    return [x * vel * 0.8 for x in saida]


def baixo(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Baixo acústico: corda grave e redonda."""
    s = violao(n, dur, 1.0, semente + 99)
    s = _filtro(s, 700)
    return [x * vel * 1.6 for x in s]


def caixinha(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Caixinha de música: lâmina de metal, ataque seco, parciais um pouco fora do harmônico."""
    f = _freq(n)
    total = amostras(1.6)
    saida = [0.0] * total
    parciais = ((1.0, 1.0, 0.9), (2.0, 0.35, 0.35), (3.01, 0.18, 0.2), (5.4, 0.08, 0.08))
    for k, (mult, amp, meia) in enumerate(parciais):
        dec = math.log(2) / (meia * TAXA)
        w = 2 * math.pi * f * mult / TAXA
        for i in range(total):
            saida[i] += amp * math.sin(w * i) * math.exp(-dec * i)
    return [x * vel * 0.7 for x in _soltar(saida, 0.2)]


def zabumba(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Bumbo da zabumba: pele grave que desce de tom, com um pouco de batida."""
    total = amostras(0.45)
    saida = [0.0] * total
    fase = 0.0
    rng = random.Random(semente)
    for i in range(total):
        t = i / TAXA
        f = 55 + 70 * math.exp(-t * 28)
        fase += f / TAXA
        corpo = math.sin(2 * math.pi * fase) * math.exp(-t * 7)
        batida = rng.uniform(-1, 1) * math.exp(-t * 90) * 0.35
        saida[i] = corpo + batida
    return [x * vel for x in saida]


def aro(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Bacalhau da zabumba / aro: estalo seco e agudo."""
    rng = random.Random(semente + 5)
    total = amostras(0.08)
    s = [rng.uniform(-1, 1) * math.exp(-i / TAXA * 70) for i in range(total)]
    s = [x - y for x, y in zip(s, _filtro(s, 1800))]
    tom_ = [0.5 * math.sin(2 * math.pi * 820 * i / TAXA) * math.exp(-i / TAXA * 60) for i in range(total)]
    return [(a + b) * vel * 0.6 for a, b in zip(s, tom_)]


def triangulo(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Triângulo: 'aberto' se dur > 0.3 batida (soa mais), 'fechado' se curto."""
    aberto = dur > 0.3
    total = amostras(0.9 if aberto else 0.12)
    meia = 0.25 if aberto else 0.025
    dec = math.log(2) / (meia * TAXA)
    saida = [0.0] * total
    for mult, amp in ((1.0, 1.0), (2.76, 0.6), (5.40, 0.4), (8.93, 0.25)):
        w = 2 * math.pi * 1400 * mult / TAXA
        for i in range(total):
            saida[i] += amp * math.sin(w * i) * math.exp(-dec * i)
    return [x * vel * 0.25 for x in saida]


def ganza(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Ganzá / chocalho: chiado curto de sementes."""
    rng = random.Random(semente + 11)
    total = amostras(0.09)
    s = [rng.uniform(-1, 1) for _ in range(total)]
    s = [x - y for x, y in zip(s, _filtro(s, 4500))]
    env = [min(1.0, i / amostras(0.012)) * math.exp(-i / TAXA * 40) for i in range(total)]
    return [x * e * vel * 0.5 for x, e in zip(s, env)]


def chip_lider(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Onda quadrada de videogame, com vibrato curto."""
    f = _freq(n)
    total = amostras(dur + 0.03)
    saida = [0.0] * total
    fase = 0.0
    for i in range(total):
        t = i / TAXA
        vib = 1 + 0.008 * math.sin(2 * math.pi * 6 * t) * min(1.0, max(0.0, (t - 0.15) / 0.15))
        fase = (fase + f * vib / TAXA) % 1.0
        saida[i] = (1.0 if fase < 0.25 else -1.0) + 0.5
    env_q = math.log(2) / (0.6 * TAXA)
    saida = [x * (0.55 + 0.45 * math.exp(-env_q * i)) for i, x in enumerate(saida)]
    return [x * vel * 0.32 for x in _soltar(saida, 0.03)]


def chip_baixo(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Onda triangular de 4 bits, o baixo clássico de console."""
    f = _freq(n)
    total = amostras(dur * 0.9)
    saida = [0.0] * total
    fase = 0.0
    for i in range(total):
        fase = (fase + f / TAXA) % 1.0
        tri = 4 * fase - 1 if fase < 0.5 else 3 - 4 * fase
        saida[i] = round(tri * 7) / 7
    return [x * vel * 0.7 for x in _soltar(saida, 0.02)]


def chip_ruido(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Ruído de 8 bits: grave (n='grave') faz o bumbo, agudo faz o chimbal."""
    rng = random.Random(semente + 3)
    grave = n == "grave"
    total = amostras(0.16 if grave else 0.05)
    passo = 1800 if grave else 16000
    saida, valor, acc = [0.0] * total, 0.0, 1.0
    for i in range(total):
        acc += passo / TAXA
        if acc >= 1:
            acc -= 1
            valor = rng.choice((-1.0, 1.0))
        saida[i] = valor * math.exp(-i / TAXA * (25 if grave else 90))
    return [x * vel * (0.5 if grave else 0.18) for x in saida]


def alfaia(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Alfaia do maracatu: tambor grande, mais grave e mais longo que a zabumba."""
    total = amostras(0.7)
    rng = random.Random(semente + 21)
    saida = [0.0] * total
    fase = 0.0
    for i in range(total):
        t = i / TAXA
        f = 48 + 55 * math.exp(-t * 18)
        fase += f / TAXA
        saida[i] = math.sin(2 * math.pi * fase) * math.exp(-t * 4.5) \
            + rng.uniform(-1, 1) * math.exp(-t * 60) * 0.3
    return [x * vel * 1.1 for x in saida]


def caixa(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Caixa (tarol): pele aguda com esteira chiando."""
    rng = random.Random(semente + 31)
    total = amostras(0.22)
    ruido_ = [rng.uniform(-1, 1) for _ in range(total)]
    esteira = [x - y for x, y in zip(ruido_, _filtro(ruido_, 1500))]
    saida = [0.0] * total
    for i in range(total):
        t = i / TAXA
        saida[i] = 0.7 * esteira[i] * math.exp(-t * 22) + 0.5 * math.sin(2 * math.pi * 190 * t) * math.exp(-t * 35)
    return [x * vel * 0.6 for x in saida]


def agogo(n="alto", dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Agogô: sino de metal de duas bocas ('alto' ou 'baixo')."""
    f = 920.0 if n == "alto" else 690.0
    total = amostras(0.35)
    saida = [0.0] * total
    for mult, amp in ((1.0, 1.0), (2.41, 0.45), (4.1, 0.2)):
        w = 2 * math.pi * f * mult / TAXA
        for i in range(total):
            saida[i] += amp * math.sin(w * i) * math.exp(-i / TAXA * 14)
    return [x * vel * 0.3 for x in saida]


def curimbo(n="grave", dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Curimbó do carimbó: tambor de tronco, 'grave' (mão aberta no meio) ou 'tapa' (na borda)."""
    total = amostras(0.4)
    rng = random.Random(semente + 41)
    saida = [0.0] * total
    fase = 0.0
    f0 = 95.0 if n == "grave" else 210.0
    for i in range(total):
        t = i / TAXA
        fase += (f0 + 40 * math.exp(-t * 40)) / TAXA
        corpo = math.sin(2 * math.pi * fase) * math.exp(-t * (9 if n == "grave" else 22))
        tapa = rng.uniform(-1, 1) * math.exp(-t * (80 if n == "grave" else 45)) * (0.2 if n == "grave" else 0.5)
        saida[i] = corpo + tapa
    return [x * vel for x in saida]


def pad(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Fundo de sintetizador: três serras um pouco desafinadas, abafadas, entrada e saída lentas."""
    f = _freq(n)
    total = amostras(dur + 0.6)
    saida = [0.0] * total
    for desafino in (-0.006, 0.0, 0.007):
        fase = random.Random(semente + int(desafino * 1000)).random()
        passo = f * (1 + desafino) / TAXA
        for i in range(total):
            fase = (fase + passo) % 1.0
            saida[i] += 2 * fase - 1
    saida = _filtro(saida, 900)
    _ataque(saida, min(0.6, dur * 0.4))
    _soltar(saida, 0.6)
    return [x * vel * 0.22 for x in saida]


def caixinha_torta(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Caixinha de música velha: um pouco desafinada e com a corda perdendo força (para a Cuca)."""
    f = _freq(n) * (1 + random.Random(semente).uniform(-0.012, 0.012))
    return caixinha(f, dur, vel, semente)


def baixo_sint(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Baixo eletrônico: serra com filtro que fecha rápido."""
    f = _freq(n)
    total = amostras(dur + 0.02)
    fase = 0.0
    bruto = [0.0] * total
    for i in range(total):
        fase = (fase + f / TAXA) % 1.0
        bruto[i] = 2 * fase - 1
    corte = [250 + 1800 * math.exp(-i / TAXA * 18) for i in range(total)]
    s = _filtro(bruto, corte, 0.5)
    return [x * vel * 0.5 for x in _soltar(s, 0.02)]


def arpejo_sint(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Nota curta de quadrada com filtro: o arpejo frio da Máquina."""
    f = _freq(n)
    total = amostras(min(dur, 0.25) + 0.05)
    fase = 0.0
    bruto = [0.0] * total
    for i in range(total):
        fase = (fase + f / TAXA) % 1.0
        bruto[i] = 1.0 if fase < 0.5 else -1.0
    s = _filtro(bruto, [600 + 3000 * math.exp(-i / TAXA * 25) for i in range(total)], 0.4)
    env = [math.exp(-i / TAXA * 9) for i in range(total)]
    return [x * e * vel * 0.35 for x, e in zip(_soltar(s, 0.02), env)]


def bumbo_eletro(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    total = amostras(0.3)
    saida = [0.0] * total
    fase = 0.0
    for i in range(total):
        t = i / TAXA
        fase += (45 + 110 * math.exp(-t * 35)) / TAXA
        saida[i] = math.sin(2 * math.pi * fase) * math.exp(-t * 9)
    return [x * vel for x in saida]


def chimbal(n=None, dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    rng = random.Random(semente + 51)
    total = amostras(0.06 if n != "aberto" else 0.25)
    s = [rng.uniform(-1, 1) for _ in range(total)]
    s = [x - y for x, y in zip(s, _filtro(s, 7000))]
    q = 60 if n != "aberto" else 14
    return [x * math.exp(-i / TAXA * q) * vel * 0.35 for i, x in enumerate(s)]


def crepitar(n=None, dur: float = 1.0, vel: float = 1.0, semente: int = 0) -> list:
    """Fogo de fundo: chiado grave com estalos soltos (para a arena da Mula)."""
    rng = random.Random(semente + 61)
    total = amostras(dur)
    bruto = [rng.uniform(-1, 1) for _ in range(total)]
    chiado = _filtro(bruto, 500)
    saida = [x * 0.5 for x in chiado]
    i = 0
    while i < total:
        i += int(rng.expovariate(1 / (TAXA * 0.09)))
        tam = amostras(0.006)
        for k in range(min(tam, total - i)):
            saida[i + k] += rng.uniform(-1, 1) * (1 - k / tam) * rng.uniform(0.3, 1.0)
    return [x * vel * 0.25 for x in saida]


def metais(n, dur: float, vel: float = 1.0, semente: int = 0) -> list:
    """Trompete / trombone de frevo: duas serras com filtro que abre no sopro, entrada um pouco
    abaixo da nota (o 'scoop' do metal) e vibrato só nas notas longas."""
    f = _freq(n)
    total = amostras(dur + 0.04)
    rng = random.Random(semente + int(f))
    fases = [rng.random(), rng.random()]
    bruto = [0.0] * total
    for i in range(total):
        t = i / TAXA
        scoop = 1 - 0.05 * math.exp(-t * 45)
        vib = 1 + 0.006 * math.sin(2 * math.pi * 5.5 * t) * min(1.0, max(0.0, (t - 0.25) / 0.2))
        x = 0.0
        for k, desafino in enumerate((-0.003, 0.003)):
            fases[k] = (fases[k] + f * scoop * vib * (1 + desafino) / TAXA) % 1.0
            x += 2 * fases[k] - 1
        bruto[i] = x * 0.5
    brilho = min(5200.0, f * 6)
    corte = [f * 1.5 + brilho * (1 - math.exp(-i / TAXA * 30)) * (0.75 + 0.25 * math.exp(-i / TAXA * 4))
             for i in range(total)]
    s = _filtro(bruto, corte, 0.25)
    _ataque(s, 0.018)
    _soltar(s, min(0.06, dur * 0.3))
    return [x * vel * 0.9 for x in s]


def surdo(n="aberto", dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Surdo: 'aberto' soa grave e longo; 'abafado' é a mão segurando a pele."""
    total = amostras(0.6 if n == "aberto" else 0.15)
    saida = [0.0] * total
    fase = 0.0
    queda = 5.0 if n == "aberto" else 30.0
    for i in range(total):
        t = i / TAXA
        fase += (62 + 30 * math.exp(-t * 30)) / TAXA
        saida[i] = math.sin(2 * math.pi * fase) * math.exp(-t * queda)
    return [x * vel * 1.1 for x in saida]


def pandeiro(n="platinela", dur: float = 0.0, vel: float = 1.0, semente: int = 0) -> list:
    """Pandeiro: 'platinela' (o chiado das soalhas) ou 'grave' (dedão no couro)."""
    rng = random.Random(semente + 71)
    if n == "grave":
        total = amostras(0.15)
        return [math.sin(2 * math.pi * 140 * i / TAXA) * math.exp(-i / TAXA * 30) * vel * 0.6
                for i in range(total)]
    total = amostras(0.12)
    s = [rng.uniform(-1, 1) for _ in range(total)]
    s = [x - y for x, y in zip(s, _filtro(s, 5000))]
    metal = [0.4 * math.sin(2 * math.pi * 6200 * i / TAXA) for i in range(total)]
    return [(a + b) * math.exp(-i / TAXA * 35) * vel * 0.35 for i, (a, b) in enumerate(zip(s, metal))]


# ------------------------------------------------------------------ sequenciador


class Musica:
    """Coleção de eventos em batidas. 'bpm' define o andamento; 'compasso' as batidas por compasso."""

    def __init__(self, bpm: float, compasso: int = 4, suingue: float = 0.0):
        self.bpm = bpm
        self.compasso = compasso
        # Atraso (em batidas) das semicolcheias de contratempo: dá o balanço do samba. 0 = reto.
        self.suingue = suingue
        self.eventos = []  # (batida, duracao, instrumento, nota, intensidade, canal)
        self.compassos = 0

    def tocar(self, batida, duracao, instrumento, n=None, vel=1.0, canal="geral"):
        self.eventos.append((batida, duracao, instrumento, n, vel, canal))

    def seg(self, batidas: float) -> float:
        return batidas * 60.0 / self.bpm

    def renderizar(self, volumes: dict = None, reverb: float = 0.25, laco: bool = True) -> list:
        volumes = volumes or {}
        dur_total = self.seg(self.compassos * self.compasso)
        n = amostras(dur_total)
        cauda = amostras(4.0)
        saida = [0.0] * (n + cauda)
        humano = random.Random(42)
        for k, (b, d, inst, nt, vel, canal) in enumerate(self.eventos):
            # um pouco de imprecisão humana no tempo e na força
            frac = round((b % 0.5) * 4) / 4  # 0,25 = semicolcheia de contratempo
            b_tocada = b + (self.suingue if abs(frac - 0.25) < 1e-6 else 0.0)
            ini = amostras(self.seg(b_tocada)) + (humano.randint(-90, 90) if canal != "chip" else 0)
            ini = max(0, ini)
            g = vel * volumes.get(canal, 1.0) * (1 + humano.uniform(-0.06, 0.06))
            som = inst(nt, self.seg(d), 1.0, k)
            fim = min(len(saida), ini + len(som))
            for i in range(ini, fim):
                saida[i] += som[i - ini] * g
        if reverb > 0:
            molhado = _reverb(saida)
            saida = [s + reverb * m for s, m in zip(saida, molhado)]
        if laco:  # o que passa do fim (cauda, reverb) volta no começo
            corpo = saida[:n]
            for i in range(cauda):
                corpo[i] += saida[n + i]
            return corpo
        return saida


def _reverb(sinal: list) -> list:
    """Reverb de Schroeder (4 pentes + 2 passa-tudo), com o agudo abafado: sala de madeira."""
    escala = TAXA / 44100
    combs = [int(d * escala) for d in (1557, 1617, 1491, 1422)]
    n = len(sinal)
    soma = [0.0] * n
    for d in combs:
        buf = [0.0] * d
        filtrado = 0.0
        for i in range(n):
            j = i % d
            y = buf[j]
            filtrado = y * 0.6 + filtrado * 0.4
            buf[j] = sinal[i] + filtrado * 0.82
            soma[i] += y
    saida = [x * 0.25 for x in soma]
    for d in (int(556 * escala), int(225 * escala)):
        buf = [0.0] * d
        for i in range(n):
            j = i % d
            b = buf[j]
            x = saida[i]
            y = -x + b
            buf[j] = x + b * 0.5
            saida[i] = y
    return saida


# --------------------------------------------------------------------- acordes

ACORDES = {
    # nome: (baixo, quinta do baixo, vozes de cima do violão)
    "D": ("D3", "A2", ["A3", "D4", "F#4"]),
    "G": ("G2", "D3", ["B3", "D4", "G4"]),
    "A": ("A2", "E3", ["C#4", "E4", "A4"]),
    "A7": ("A2", "E3", ["C#4", "G4", "A4"]),
    "Bm": ("B2", "F#3", ["B3", "D4", "F#4"]),
    "Em": ("E2", "B2", ["G3", "B3", "E4"]),
    "F#m": ("F#2", "C#3", ["A3", "C#4", "F#4"]),
    "C": ("C3", "G2", ["G3", "C4", "E4"]),
    "Dm": ("D3", "A2", ["A3", "D4", "F4"]),
    "Am": ("A2", "E3", ["A3", "C4", "E4"]),
    "E7": ("E2", "B2", ["G#3", "D4", "E4"]),
    "F": ("F2", "C3", ["A3", "C4", "F4"]),
    "Bb": ("A#2", "F3", ["A#3", "D4", "F4"]),
    "Gm": ("G2", "D3", ["A#3", "D4", "G4"]),
    "Eb": ("D#3", "A#2", ["G3", "A#3", "D#4"]),
    "D7": ("D3", "A2", ["C4", "F#4", "A4"]),
    "Cm": ("C3", "G2", ["G3", "C4", "D#4"]),
    "E": ("E2", "B2", ["G#3", "B3", "E4"]),
    "C7": ("C3", "G2", ["E3", "A#3", "C4"]),
    "F7": ("F2", "C3", ["A3", "D#4", "F4"]),
    "Bbm": ("A#2", "F3", ["A#3", "C#4", "F4"]),
}


def dedilhado(m: Musica, compasso: int, acorde: str, vel: float = 0.55, padrao: str = "toada"):
    """Violão dedilhado em colcheias. 'toada': baixo, médio, agudo, médio, quinta, médio, agudo, médio."""
    b, q, (v1, v2, v3) = ACORDES[acorde]
    ini = compasso * m.compasso
    if padrao == "toada":
        seq = [(0, b, 1.0), (0.5, v1, 0.7), (1, v2, 0.75), (1.5, v3, 0.7),
               (2, q, 0.9), (2.5, v1, 0.65), (3, v2, 0.75), (3.5, v3, 0.7)]
    else:  # baião: baixo sincopado e acorde batido em cima
        seq = [(0, b, 1.0), (0.75, q, 0.8), (1.5, b, 0.6),
               (0.5, v1, 0.5), (0.5, v2, 0.5), (0.5, v3, 0.5),
               (2.5, v1, 0.55), (2.5, v2, 0.55), (2.5, v3, 0.55),
               (2, q, 0.9), (3.5, v2, 0.45), (3.5, v3, 0.45)]
    for t, n, v in seq:
        m.tocar(ini + t, 1.5, violao, n, vel * v, "violao")


def melodia(m: Musica, inicio_compasso: int, frases: list, inst=flauta, canal="flauta",
            vel: float = 1.0, transpor_oitava: int = 0):
    """Frases: uma lista por compasso, com pares (nota ou None para pausa, duração em batidas)."""
    for c, frase in enumerate(frases):
        t = (inicio_compasso + c) * m.compasso
        for n, d in frase:
            if n is not None:
                if transpor_oitava:
                    n = n[:-1] + str(int(n[-1]) + transpor_oitava)
                m.tocar(t, d, inst, n, vel, canal)
            t += d
