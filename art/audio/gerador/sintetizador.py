"""Sintetizador simples, só com a biblioteca padrão do Python (sem numpy).

Cada som é uma lista de floats entre -1 e 1, a 44100 amostras por segundo, mono.
As peças (osciladores, envelopes, filtros, ruído, corda dedilhada) são combinadas
nos arquivos de definição (efeitos.py) para montar cada efeito do jogo.

Os sons gerados aqui são do projeto: não têm licença de terceiros para registrar.
"""

import math
import random
import struct
import wave

TAXA = 44100


# --------------------------------------------------------------------------- tempo

def amostras(segundos: float) -> int:
    return max(1, int(segundos * TAXA))


def silencio(segundos: float) -> list:
    return [0.0] * amostras(segundos)


# ---------------------------------------------------------------------- curvas

def curva(inicio: float, fim: float, n: int, forma: str = "lin") -> list:
    """Valores de 'inicio' a 'fim' em n passos. forma: lin, exp (para frequência), quad."""
    if n <= 1:
        return [fim]
    saida = []
    for i in range(n):
        t = i / (n - 1)
        if forma == "exp" and inicio > 0 and fim > 0:
            saida.append(inicio * (fim / inicio) ** t)
        elif forma == "quad":
            saida.append(inicio + (fim - inicio) * t * t)
        elif forma == "raiz":
            saida.append(inicio + (fim - inicio) * math.sqrt(t))
        else:
            saida.append(inicio + (fim - inicio) * t)
    return saida


def envelope(n: int, ataque: float = 0.005, queda: float = 0.0, sustentar: float = 1.0,
             soltar: float = 0.05, forma_soltar: float = 2.0) -> list:
    """ADSR em segundos; o resto do tempo fica no nível 'sustentar' até o 'soltar' final."""
    a = amostras(ataque)
    d = amostras(queda) if queda > 0 else 0
    r = amostras(soltar)
    env = []
    for i in range(n):
        if i < a:
            v = i / a
        elif i < a + d:
            v = 1.0 - (1.0 - sustentar) * ((i - a) / d)
        else:
            v = sustentar
        resto = n - i
        if resto < r:
            v *= (resto / r) ** forma_soltar
        env.append(v)
    return env


def decaimento(n: int, meia_vida: float) -> list:
    """Queda exponencial: o volume cai pela metade a cada 'meia_vida' segundos."""
    k = math.log(2) / max(meia_vida * TAXA, 1)
    return [math.exp(-k * i) for i in range(n)]


# ------------------------------------------------------------------ osciladores

def _fase(freqs) -> list:
    fase = 0.0
    saida = []
    for f in freqs:
        saida.append(fase)
        fase = (fase + f / TAXA) % 1.0
    return saida


def oscilador(forma: str, freqs, duty: float = 0.5, vibrato: float = 0.0,
              vel_vibrato: float = 6.0) -> list:
    """forma: seno, quadrada, triangulo, serra. 'freqs' é uma lista (uma frequência por amostra)."""
    if vibrato:
        freqs = [f * (1 + vibrato * math.sin(2 * math.pi * vel_vibrato * i / TAXA))
                 for i, f in enumerate(freqs)]
    saida = []
    for p in _fase(freqs):
        if forma == "seno":
            saida.append(math.sin(2 * math.pi * p))
        elif forma == "quadrada":  # sem offset: a média da onda fica em zero com qualquer duty
            saida.append((1.0 if p < duty else -1.0) - (2 * duty - 1))
        elif forma == "triangulo":
            saida.append(4 * p - 1 if p < 0.5 else 3 - 4 * p)
        elif forma == "serra":
            saida.append(2 * p - 1)
        else:
            raise ValueError(forma)
    return saida


def tom(forma: str, f_inicio: float, f_fim: float, segundos: float, curva_freq: str = "exp",
        **kw) -> list:
    n = amostras(segundos)
    return oscilador(forma, curva(f_inicio, f_fim, n, curva_freq), **kw)


def ruido(segundos: float, cor: str = "branco", passo_hz: float = 0.0, semente: int = 1) -> list:
    """Ruído branco; com 'passo_hz' vira ruído de 8 bits (segura o valor por um tempo, mais grave)."""
    rng = random.Random(semente)
    n = amostras(segundos)
    if passo_hz <= 0:
        base = [rng.uniform(-1, 1) for _ in range(n)]
    else:
        base, valor, acc = [], 0.0, 1.0
        for _ in range(n):
            acc += passo_hz / TAXA
            if acc >= 1.0:
                acc -= 1.0
                valor = rng.uniform(-1, 1)
            base.append(valor)
    if cor == "rosa":
        return passa_baixa(base, 1800)
    if cor == "marrom":
        return passa_baixa(base, 300)
    return base


def corda(freq: float, segundos: float, brilho: float = 0.5, semente: int = 3) -> list:
    """Corda dedilhada (Karplus-Strong): soa como violão / berimbau, dependendo do brilho."""
    rng = random.Random(semente)
    periodo = max(2, int(TAXA / freq))
    buf = [rng.uniform(-1, 1) for _ in range(periodo)]
    saida = []
    n = amostras(segundos)
    perda = 0.996
    for i in range(n):
        a = buf[i % periodo]
        b = buf[(i + 1) % periodo]
        novo = perda * (brilho * a + (1 - brilho) * (a + b) * 0.5)
        saida.append(a)
        buf[i % periodo] = novo
    return saida


# ---------------------------------------------------------------------- filtros

def passa_baixa(sinal: list, corte, ressonancia: float = 0.0) -> list:
    """Filtro de 2 polos. Sai com pico 1, para o 'ganho' de cada camada valer igual em qualquer
    filtro (ruído filtrado sai muito mais baixo que o original)."""
    return normalizar(_filtro(sinal, corte, ressonancia), 1.0)


def _filtro(sinal: list, corte, ressonancia: float = 0.0) -> list:
    """State variable de 2 polos, sem normalizar. 'corte' pode ser número ou lista (varredura)."""
    if not isinstance(corte, list):
        corte = [corte] * len(sinal)
    baixo = banda = 0.0
    q = 1.0 - min(max(ressonancia, 0.0), 0.95)
    saida = []
    for x, c in zip(sinal, corte):
        f = 2 * math.sin(math.pi * min(c, TAXA / 6) / TAXA)
        baixo += f * banda
        alto = x - baixo - q * banda
        banda += f * alto
        saida.append(baixo)
    return saida


def passa_alta(sinal: list, corte) -> list:
    baixo = _filtro(sinal, corte)
    return normalizar([x - b for x, b in zip(sinal, baixo)], 1.0)


def passa_banda(sinal: list, centro, ressonancia: float = 0.6) -> list:
    return passa_alta(passa_baixa(sinal, centro, ressonancia), centro if not isinstance(centro, list)
                      else [c * 0.5 for c in centro])


def esmagar(sinal: list, bits: int = 6, reducao: int = 1) -> list:
    """Bitcrusher: menos bits e taxa menor, para o som ficar mais 'de videogame'."""
    niveis = 2 ** (bits - 1)
    saida, segura = [], 0.0
    for i, x in enumerate(sinal):
        if i % reducao == 0:
            segura = round(x * niveis) / niveis
        saida.append(segura)
    return saida


def eco(sinal: list, atraso: float = 0.08, retorno: float = 0.35, vezes: int = 3) -> list:
    d = amostras(atraso)
    saida = sinal + [0.0] * d * vezes
    for k in range(1, vezes + 1):
        ganho = retorno ** k
        for i, x in enumerate(sinal):
            saida[i + d * k] += x * ganho
    return saida


# ------------------------------------------------------------------- combinação

def vezes(sinal: list, env: list) -> list:
    return [x * e for x, e in zip(sinal, env)]


def ganho(sinal: list, g: float) -> list:
    return [x * g for x in sinal]


def misturar(*faixas) -> list:
    """Soma faixas. Cada item é uma lista ou um par (lista, início em segundos)."""
    partes = []
    for f in faixas:
        if isinstance(f, tuple):
            partes.append((f[0], amostras(f[1]) if f[1] else 0))
        else:
            partes.append((f, 0))
    n = max(len(s) + ini for s, ini in partes)
    saida = [0.0] * n
    for s, ini in partes:
        for i, x in enumerate(s):
            saida[ini + i] += x
    return saida


def emendar(*partes) -> list:
    saida = []
    for p in partes:
        saida.extend(p)
    return saida


def normalizar(sinal: list, pico: float = 0.9) -> list:
    m = max((abs(x) for x in sinal), default=0.0)
    return sinal if m == 0 else [x * pico / m for x in sinal]


def saturar(sinal: list, forca: float = 2.0) -> list:
    return [math.tanh(x * forca) / math.tanh(forca) for x in sinal]


def aparar(sinal: list, limiar: float = 0.0015) -> list:
    """Tira o silêncio do fim e faz um fade curto para não estalar."""
    fim = len(sinal)
    while fim > 1 and abs(sinal[fim - 1]) < limiar:
        fim -= 1
    s = sinal[:fim]
    r = min(amostras(0.006), len(s))
    for i in range(r):
        s[len(s) - r + i] *= 1 - (i + 1) / r
    return s


# ------------------------------------------------------------------------ notas

NOTAS = {"C": -9, "C#": -8, "D": -7, "D#": -6, "E": -5, "F": -4, "F#": -3, "G": -2, "G#": -1,
         "A": 0, "A#": 1, "B": 2}


def nota(nome: str) -> float:
    """'A4' -> 440. Aceita sustenido: 'F#3'."""
    oitava = int(nome[-1])
    return 440.0 * 2 ** ((NOTAS[nome[:-1]] + (oitava - 4) * 12) / 12)


# ------------------------------------------------------------------------ salvar

def nivelar(sinal: list, rms_alvo: float = 0.2, pico: float = 0.89) -> list:
    """Ajusta o volume pela parte mais forte do som (janela de 50 ms), não pelo pico, para uma onda
    quadrada e um violão soarem com volume parecido. O pico nunca passa de 'pico'."""
    j = amostras(0.05)
    quadrados = [x * x for x in sinal]
    soma = sum(quadrados[:j])
    maior = soma
    for i in range(j, len(sinal)):
        soma += quadrados[i] - quadrados[i - j]
        maior = max(maior, soma)
    rms = math.sqrt(maior / min(j, len(sinal)))
    m = max((abs(x) for x in sinal), default=0.0)
    if rms == 0 or m == 0:
        return sinal
    g = min(rms_alvo / rms, pico / m)
    return [x * g for x in sinal]


def salvar_wav(caminho: str, sinal: list, rms_alvo: float = 0.2, reduzir: int = 1,
               cortar_fim: bool = True) -> None:
    """'reduzir' = 2 grava em 22 kHz (prévia mais leve). Música em laço usa cortar_fim=False,
    para o arquivo ter o tamanho exato do laço."""
    s = nivelar(aparar(sinal) if cortar_fim else sinal, rms_alvo)
    if reduzir > 1:
        s = [sum(s[i:i + reduzir]) / reduzir for i in range(0, len(s) - reduzir + 1, reduzir)]
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA // reduzir)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, x)) * 32767)) for x in s))


# ------------------------------------------------------------- sonoridade (LUFS)
# Medida da ITU-R BS.1770 (a mesma de TV e streaming): filtro "K" (realça os agudos como o
# ouvido, corta o grave fundo), média de energia em blocos e conversão para LUFS. Serve para
# deixar todos os sons com a mesma altura percebida, e não só o mesmo pico.

def _biquad(sinal: list, b: tuple, a: tuple) -> list:
    b0, b1, b2 = b
    _, a1, a2 = a
    x1 = x2 = y1 = y2 = 0.0
    saida = [0.0] * len(sinal)
    for i, x in enumerate(sinal):
        y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, x, y1, y
        saida[i] = y
    return saida


def _filtro_k(sinal: list, taxa: int) -> list:
    # 1) prateleira de agudos (+4 dB acima de ~1,7 kHz), 2) passa-alta em ~38 Hz.
    f0, ganho_db, q = 1681.974450955533, 3.999843853973347, 0.7071752369554196
    k = math.tan(math.pi * f0 / taxa)
    vh = 10 ** (ganho_db / 20)
    vb = vh ** 0.4996667741545416
    a0 = 1 + k / q + k * k
    b = ((vh + vb * k / q + k * k) / a0, 2 * (k * k - vh) / a0, (vh - vb * k / q + k * k) / a0)
    a = (1.0, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0)
    s = _biquad(sinal, b, a)
    f0, q = 38.13547087602444, 0.5003270373238773
    k = math.tan(math.pi * f0 / taxa)
    a0 = 1 + k / q + k * k
    return _biquad(s, (1.0, -2.0, 1.0), (1.0, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0))


def _lufs(media_quadrados: float) -> float:
    return -0.691 + 10 * math.log10(max(media_quadrados, 1e-12))


def sonoridade(sinal: list, taxa: int = TAXA, efeito: bool = True) -> float:
    """LUFS. Efeito: o máximo 'momentâneo' (janela de 300 ms, o tempo que o ouvido leva para somar
    um som curto). Música: o integrado da faixa inteira, com os cortes de silêncio da norma."""
    k = _filtro_k(sinal, taxa)
    quad = [x * x for x in k]
    j = int(0.3 * taxa) if efeito else int(0.4 * taxa)
    passo = max(1, j // 4)
    if efeito:
        if len(quad) <= j:
            return _lufs(sum(quad) / j)
        soma = sum(quad[:j])
        maior = soma
        for i in range(j, len(quad)):
            soma += quad[i] - quad[i - j]
            if (i - j) % passo == 0:
                maior = max(maior, soma)
        return _lufs(maior / j)
    blocos = [sum(quad[i:i + j]) / j for i in range(0, max(1, len(quad) - j), passo)]
    blocos = [b for b in blocos if _lufs(b) > -70]
    if not blocos:
        return -70.0
    rel = _lufs(sum(blocos) / len(blocos)) - 10
    blocos = [b for b in blocos if _lufs(b) > rel] or blocos
    return _lufs(sum(blocos) / len(blocos))


# Alvos de sonoridade do jogo (LUFS). Todo efeito sai com a mesma altura percebida, e a música
# fica uns 7 LU abaixo, para os avisos dos ataques aparecerem por cima dela. Quem quiser mais ou
# menos de cada um usa os sliders das Opções (Música e Efeitos).
ALVO_EFEITO = -16.0
ALVO_MUSICA = -23.0
PICO_MAXIMO = 0.95


LIMITE_MAXIMO_DB = 3.0


def _limitar(sinal: list, joelho: float = 0.7, teto: float = PICO_MAXIMO) -> list:
    """Limitador suave: abaixo do joelho não mexe; acima, arredonda até o teto (sem estalo)."""
    faixa = teto - joelho
    saida = []
    for x in sinal:
        a = abs(x)
        if a > joelho:
            a = joelho + faixa * math.tanh((a - joelho) / faixa)
            x = a if x > 0 else -a
        saida.append(x)
    return saida


def no_alvo(sinal: list, efeito: bool, taxa: int = TAXA) -> tuple:
    """Põe o som no alvo de sonoridade. Se o pico passaria de PICO_MAXIMO, arredonda os picos com o
    limitador (até LIMITE_MAXIMO_DB a mais); o que ainda faltar é devolvido em dB, para compensar
    no volume do jogo (sons.tres). Devolve (sinal, dB que faltaram)."""
    alvo = ALVO_EFEITO if efeito else ALVO_MUSICA
    pico = max((abs(x) for x in sinal), default=0.0)
    if pico == 0:
        return sinal, 0.0
    ganho_db = alvo - sonoridade(sinal, taxa, efeito)
    teto_db = 20 * math.log10(PICO_MAXIMO / pico)
    if ganho_db <= teto_db:
        g = 10 ** (ganho_db / 20)
        return [x * g for x in sinal], 0.0
    # Passa do pico: sobe até o teto + o que o limitador permite, e confere de novo (o limitador
    # tira um pouco de sonoridade dos picos).
    extra = min(ganho_db - teto_db, LIMITE_MAXIMO_DB)
    saida = sinal
    for _ in range(3):
        g = 10 ** ((teto_db + extra) / 20)
        saida = _limitar([x * g for x in sinal])
        falta = alvo - sonoridade(saida, taxa, efeito)
        if falta <= 0.2 or extra >= LIMITE_MAXIMO_DB:
            break
        extra = min(extra + falta, LIMITE_MAXIMO_DB)
    return saida, max(0.0, alvo - sonoridade(saida, taxa, efeito))


def gravar_wav(caminho: str, sinal: list, taxa: int = TAXA) -> None:
    with wave.open(caminho, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(taxa)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, x)) * 32767)) for x in sinal))


def ler_wav(caminho: str) -> tuple:
    with wave.open(caminho) as w:
        d = w.readframes(w.getnframes())
        return [x / 32768 for x in struct.unpack("<%dh" % (len(d) // 2), d)], w.getframerate()
