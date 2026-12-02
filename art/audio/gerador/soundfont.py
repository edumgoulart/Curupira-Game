"""Leitor de SoundFont 2 (.sf2) e tocador de notas, só com a biblioteca padrão do Python.

Um SoundFont é um banco de instrumentos gravados: cada instrumento tem amostras (gravações de
notas de verdade) e regras de como tocá-las (qual amostra vale para cada tecla e força, afinação,
envelope de volume, laço para notas longas). Aqui ele é lido e cada nota vira uma lista de
amostras em estéreo, para o 'musica_samples.py' misturar.

O que é seguido da especificação SoundFont 2.01: presets e instrumentos com zonas (global e
por faixa de tecla e de força), os geradores somados entre preset e instrumento, afinação
(tecla raiz, coarse/fine, scaleTuning, correção da amostra), laço (modos 1 e 3), envelope de
volume (delay, attack, hold, decay, sustain, release, com o ajuste por tecla), atenuação,
pan e o filtro passa-baixa da zona.

O que fica de fora, por ser pouco audível nas nossas músicas: LFOs (vibrato e tremolo do banco;
as gravações já têm o vibrato natural), envelope de modulação, moduladores e chorus/reverb do
banco (o reverb é posto depois, na mistura), e 'exclusiveClass' (o chimbal aberto cortado pelo
fechado).
"""

import math
import struct
import sys
from array import array

TAXA = 44100

G_INICIO, G_FIM, G_LACO_INICIO, G_LACO_FIM, G_INICIO_GROSSO = 0, 1, 2, 3, 4
G_CORTE, G_RESSONANCIA, G_FIM_GROSSO, G_PAN = 8, 9, 12, 17
G_DELAY, G_ATAQUE, G_HOLD, G_DECAY, G_SUSTAIN, G_RELEASE = 33, 34, 35, 36, 37, 38
G_TECLA_HOLD, G_TECLA_DECAY, G_INSTRUMENTO = 39, 40, 41
G_TECLAS, G_FORCAS, G_LACO_INICIO_GROSSO, G_TECLA_FIXA = 43, 44, 45, 46
G_ATENUACAO, G_LACO_FIM_GROSSO, G_AFINACAO_GROSSA, G_AFINACAO_FINA = 48, 50, 51, 52
G_AMOSTRA, G_MODO, G_ESCALA, G_TECLA_RAIZ = 53, 54, 56, 58

PADRAO = {G_CORTE: 13500, G_DELAY: -12000, G_ATAQUE: -12000, G_HOLD: -12000,
          G_DECAY: -12000, G_RELEASE: -12000, G_ESCALA: 100, G_TECLA_RAIZ: -1, G_TECLA_FIXA: -1}

# Geradores que só valem no instrumento (no preset são ignorados, e os outros são somados).
SO_NO_INSTRUMENTO = {0, 1, 2, 3, 4, 12, 45, 46, 47, 50, 53, 54, 57, 58}
SEM_SINAL = {G_INSTRUMENTO, G_AMOSTRA}
FAIXAS = {G_TECLAS, G_FORCAS}

# O EMU 10K1, para o qual a maioria dos bancos GM foi feita, aplica 0,4 da atenuação escrita;
# o FluidSynth faz o mesmo.
FATOR_ATENUACAO = 0.4
BLOCO = 32  # o envelope é calculado a cada 32 amostras e interpolado entre elas


def _segundos(timecents: float) -> float:
    return 2.0 ** (max(timecents, -12000) / 1200.0)


def _cb_para_amp(cb: float) -> float:
    return 10.0 ** (-cb / 200.0)


class Amostra:
    __slots__ = ("nome", "inicio", "fim", "laco_inicio", "laco_fim", "taxa", "raiz", "correcao")

    def __init__(self, dados: bytes):
        nome, ini, fim, li, lf, taxa, raiz, corr, _lig, _tipo = struct.unpack("<20sIIIIIBbHH", dados)
        self.nome = nome.split(b"\0")[0].decode("latin1")
        self.inicio, self.fim, self.laco_inicio, self.laco_fim = ini, fim, li, lf
        self.taxa, self.raiz, self.correcao = taxa, raiz, corr


class SoundFont:
    def __init__(self, caminho: str):
        with open(caminho, "rb") as fh:
            riff, _tam, forma = struct.unpack("<4sI4s", fh.read(12))
            if riff != b"RIFF" or forma != b"sfbk":
                raise ValueError(f"{caminho} não é um SoundFont 2")
            blocos = {}
            while True:
                cab = fh.read(12)
                if len(cab) < 12:
                    break
                _lista, tam, tipo = struct.unpack("<4sI4s", cab)
                fim_lista = fh.tell() + tam - 4
                while fh.tell() < fim_lista:
                    cid, ctam = struct.unpack("<4sI", fh.read(8))
                    if cid == b"smpl":
                        self.dados = array("h")
                        self.dados.frombytes(fh.read(ctam))
                        if sys.byteorder == "big":
                            self.dados.byteswap()
                    else:
                        blocos[cid] = fh.read(ctam)
                    if ctam & 1:
                        fh.read(1)
                fh.seek(fim_lista)
        self.info = {k.decode(): v.split(b"\0")[0].decode("latin1", "replace")
                     for k, v in blocos.items() if k in (b"INAM", b"ICOP", b"ICMT", b"IENG")}
        self.amostras = [Amostra(blocos[b"shdr"][i:i + 46])
                         for i in range(0, len(blocos[b"shdr"]) - 46, 46)]
        gens_p = self._geradores(blocos[b"pgen"])
        gens_i = self._geradores(blocos[b"igen"])
        bags_p = [struct.unpack_from("<HH", blocos[b"pbag"], i)[0] for i in range(0, len(blocos[b"pbag"]), 4)]
        bags_i = [struct.unpack_from("<HH", blocos[b"ibag"], i)[0] for i in range(0, len(blocos[b"ibag"]), 4)]

        inst = [struct.unpack_from("<20sH", blocos[b"inst"], i) for i in range(0, len(blocos[b"inst"]), 22)]
        self.instrumentos = []
        for k in range(len(inst) - 1):
            zonas = [gens_i[bags_i[b]:bags_i[b + 1]] for b in range(inst[k][1], inst[k + 1][1])]
            self.instrumentos.append(self._zonas(zonas, G_AMOSTRA))

        phdr = [struct.unpack_from("<20sHHH", blocos[b"phdr"], i) for i in range(0, len(blocos[b"phdr"]), 38)]
        self.presets = {}
        self.nomes = {}
        for k in range(len(phdr) - 1):
            nome, programa, banco, bag = phdr[k]
            zonas = [gens_p[bags_p[b]:bags_p[b + 1]] for b in range(bag, phdr[k + 1][3])]
            self.presets[(banco, programa)] = self._zonas(zonas, G_INSTRUMENTO)
            self.nomes[(banco, programa)] = nome.split(b"\0")[0].decode("latin1")
        self._cache = {}

    @staticmethod
    def _geradores(bruto: bytes) -> list:
        saida = []
        for i in range(0, len(bruto), 4):
            op, lo, hi = struct.unpack_from("<HBB", bruto, i)
            if op in FAIXAS:
                saida.append((op, (lo, hi)))
            elif op in SEM_SINAL:
                saida.append((op, lo | (hi << 8)))
            else:
                saida.append((op, struct.unpack_from("<h", bruto, i + 2)[0]))
        return saida

    @staticmethod
    def _zonas(zonas: list, terminal: int) -> tuple:
        """(global, [zonas]): a 1ª zona sem o gerador terminal é a global; as outras sem ele são
        ignoradas, como manda a especificação."""
        glob, lista = {}, []
        for k, z in enumerate(zonas):
            d = dict(z)
            if terminal in d:
                lista.append(d)
            elif k == 0:
                glob = d
        return glob, lista

    def tem(self, banco: int, programa: int) -> bool:
        return (banco, programa) in self.presets

    def vozes(self, banco: int, programa: int, tecla: int, forca: int) -> list:
        """Os geradores finais de cada voz que a nota toca (uma nota pode tocar várias amostras:
        esquerda e direita de uma gravação em estéreo, ou camadas)."""
        if (banco, programa) not in self.presets:
            programa = 0
        pglob, pzonas = self.presets[(banco, programa)]
        saida = []
        for pz in pzonas:
            if not _dentro(pz, pglob, tecla, forca):
                continue
            iglob, izonas = self.instrumentos[pz[G_INSTRUMENTO]]
            somar = dict(pglob)
            somar.update(pz)
            for iz in izonas:
                if not _dentro(iz, iglob, tecla, forca):
                    continue
                g = dict(PADRAO)
                g.update(iglob)
                g.update(iz)
                for op, v in somar.items():
                    if op not in SO_NO_INSTRUMENTO and op not in FAIXAS and op != G_INSTRUMENTO:
                        g[op] = g.get(op, 0) + v
                saida.append(g)
        return saida

    def nota(self, banco: int, programa: int, tecla: int, forca: int, segundos: float,
             pan: float = 0.0, cents: int = 0) -> tuple:
        """(esquerda, direita): a nota tocada por 'segundos' (até soltar a tecla) e o release
        depois. 'pan' de -1 (esquerda) a 1 soma ao pan de cada amostra; 'cents' desafina."""
        chave = (banco, programa, tecla, forca, round(segundos, 3), round(pan, 2), cents)
        if chave in self._cache:
            return self._cache[chave]
        esq, dir_ = [], []
        for g in self.vozes(banco, programa, tecla, forca):
            mono = self._voz(g, tecla, forca, segundos, cents)
            p = max(-1.0, min(1.0, g.get(G_PAN, 0) / 500.0 + pan))
            ge, gd = math.cos((p + 1) * math.pi / 4), math.sin((p + 1) * math.pi / 4)
            if len(esq) < len(mono):
                esq.extend([0.0] * (len(mono) - len(esq)))
                dir_.extend([0.0] * (len(mono) - len(dir_)))
            for i, x in enumerate(mono):
                esq[i] += x * ge
                dir_[i] += x * gd
        self._cache[chave] = (esq, dir_)
        return esq, dir_

    def _voz(self, g: dict, tecla: int, forca: int, segundos: float, cents_extra: int) -> list:
        a = self.amostras[g[G_AMOSTRA]]
        ini = a.inicio + g.get(G_INICIO, 0) + 32768 * g.get(G_INICIO_GROSSO, 0)
        fim = a.fim + g.get(G_FIM, 0) + 32768 * g.get(G_FIM_GROSSO, 0)
        li = a.laco_inicio + g.get(G_LACO_INICIO, 0) + 32768 * g.get(G_LACO_INICIO_GROSSO, 0)
        lf = a.laco_fim + g.get(G_LACO_FIM, 0) + 32768 * g.get(G_LACO_FIM_GROSSO, 0)
        modo = g.get(G_MODO, 0) & 3
        laco = modo in (1, 3) and ini <= li < lf <= fim and lf - li > 1
        raiz = g[G_TECLA_RAIZ] if g[G_TECLA_RAIZ] >= 0 else a.raiz
        afinacao = ((tecla - raiz) * g[G_ESCALA] + g.get(G_AFINACAO_GROSSA, 0) * 100
                    + g.get(G_AFINACAO_FINA, 0) + a.correcao + cents_extra)
        passo = 2.0 ** (afinacao / 1200.0) * a.taxa / TAXA

        # envelope de volume, em amostras de saída
        n_delay = int(_segundos(g[G_DELAY]) * TAXA)
        n_ataque = max(1, int(_segundos(g[G_ATAQUE]) * TAXA))
        n_hold = int(_segundos(g[G_HOLD] + g.get(G_TECLA_HOLD, 0) * (60 - tecla)) * TAXA)
        n_decay = max(1, int(_segundos(g[G_DECAY] + g.get(G_TECLA_DECAY, 0) * (60 - tecla)) * TAXA))
        # no mínimo 10 ms: soltar a tecla com release de 1 ms (comum na bateria) dá estalo
        n_release = max(int(0.01 * TAXA), int(_segundos(g[G_RELEASE]) * TAXA))
        sustain = 1.0 - max(0, min(1440, g.get(G_SUSTAIN, 0))) / 960.0  # normalizado: 1 = 0 dB, 0 = -96 dB
        solta = int(segundos * TAXA)
        atenuacao = max(0, g.get(G_ATENUACAO, 0)) * FATOR_ATENUACAO
        ganho = _cb_para_amp(atenuacao) * (forca / 127.0) ** 2 / 32768.0

        def antes_de_soltar(t: int) -> float:
            """Amplitude (0..1) no instante t, com a tecla ainda apertada."""
            t -= n_delay
            if t < 0:
                return 0.0
            if t < n_ataque:
                return t / n_ataque
            t -= n_ataque + n_hold
            if t < 0:
                return 1.0
            v = max(sustain, 1.0 - t / n_decay)
            return _cb_para_amp(960.0 * (1.0 - v)) if v > 0 else 0.0

        amp_solta = antes_de_soltar(solta)
        v_solta = 1.0 + 20 * math.log10(amp_solta) / 96.0 if amp_solta > 1e-5 else 0.0

        def envelope(t: int) -> float:
            if t < solta:
                return antes_de_soltar(t)
            v = v_solta - (t - solta) / n_release
            return _cb_para_amp(960.0 * (1.0 - v)) if v > 0 else 0.0

        total = solta + int(n_release * max(v_solta, 0.0)) + BLOCO
        if not laco:  # sem laço, acaba junto com a gravação
            total = min(total, int((fim - ini - 1) / passo))
        total = max(total, 0)
        dados = self.dados
        saida = [0.0] * total
        pos = float(ini)
        tam_laco = lf - li
        amp = envelope(0)
        i = 0
        while i < total:
            fim_bloco = min(total, i + BLOCO)
            alvo = envelope(fim_bloco)
            damp = (alvo - amp) / (fim_bloco - i)
            em_laco = laco and (modo == 1 or i < solta)
            for j in range(i, fim_bloco):
                ip = int(pos)
                x0 = dados[ip]
                saida[j] = (x0 + (dados[ip + 1] - x0) * (pos - ip)) * amp
                amp += damp
                pos += passo
                if em_laco:
                    if pos >= lf:
                        pos -= tam_laco
                elif pos >= fim - 1:
                    del saida[j + 1:]
                    total = j + 1
                    break
            i = fim_bloco
        saida = [x * ganho for x in saida]

        corte_hz = 8.176 * 2.0 ** (g[G_CORTE] / 1200.0)
        if corte_hz < 15000:
            saida = _passa_baixa(saida, corte_hz, g.get(G_RESSONANCIA, 0))
        return saida


def _dentro(zona: dict, glob: dict, tecla: int, forca: int) -> bool:
    lo, hi = zona.get(G_TECLAS, glob.get(G_TECLAS, (0, 127)))
    if not lo <= tecla <= hi:
        return False
    lo, hi = zona.get(G_FORCAS, glob.get(G_FORCAS, (0, 127)))
    return lo <= forca <= hi


def _passa_baixa(sinal: list, corte_hz: float, ressonancia_cb: int) -> list:
    """Passa-baixa de 2 polos (RBJ), com a ressonância da zona em centibéis."""
    q = max(0.5, 10 ** (max(0, ressonancia_cb) / 200.0) * 0.7071)
    w = 2 * math.pi * min(corte_hz, TAXA * 0.45) / TAXA
    alfa = math.sin(w) / (2 * q)
    c = math.cos(w)
    a0 = 1 + alfa
    b0 = b2 = (1 - c) / 2 / a0
    b1 = (1 - c) / a0
    a1 = -2 * c / a0
    a2 = (1 - alfa) / a0
    x1 = x2 = y1 = y2 = 0.0
    saida = [0.0] * len(sinal)
    for i, x in enumerate(sinal):
        y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, x, y1, y
        saida[i] = y
    return saida
