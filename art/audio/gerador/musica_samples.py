"""As mesmas músicas de trilhas.py, tocadas com instrumentos gravados (SoundFont) em vez dos
sintetizados. É um caminho a mais: o sintetizado continua igual.

Como funciona:
  1. Roda a função da trilha (ex.: trilhas.mapa) e, em vez de deixar ela renderizar, pega a
     lista de eventos (notas, instrumento, força, canal) que ela montou.
  2. Troca cada instrumento sintetizado pelo instrumento General MIDI equivalente do banco
     (violao -> violão de nylon, zabumba -> bumbo, triângulo -> triângulo...), na tabela abaixo.
     O que não tem equivalente (o fogo crepitando da Mula) continua sintetizado.
  3. Ajusta o volume de cada instrumento para ficar com a mesma altura que tinha na versão
     sintetizada (a mistura que o Arthur aprovou de ouvido), mede uma amostra de notas das duas.
  4. Mistura em estéreo, com cada instrumento num lugar (pan) e um reverb Freeverb estéreo,
     emenda o fim no começo (laço sem corte) e põe no alvo de sonoridade do jogo.
  5. Grava também um .mid com as mesmas notas, para abrir numa DAW ou no MuseScore e trocar
     os instrumentos por outros melhores, se quiserem.

O banco de instrumentos não vai no Git (tem ~140 MB). Ele é procurado em, nesta ordem:
  - a variável de ambiente CURUPIRA_SF2 (caminho de um .sf2);
  - art/audio/soundfonts/*.sf2 (pasta ignorada pelo Git);
  - /usr/share/sounds/sf2/FluidR3_GM.sf2 e /usr/share/soundfonts/FluidR3_GM.sf2
    (no Ubuntu: sudo apt install fluid-soundfont-gm).
"""

import glob
import math
import os
import random
import struct
import wave

from musica import Musica
from sintetizador import (ALVO_MUSICA, LIMITE_MAXIMO_DB, PICO_MAXIMO, TAXA, _filtro_k, _limitar,
                          _lufs, NOTAS)
from soundfont import SoundFont

PASTA = os.path.dirname(os.path.abspath(__file__))
LUGARES_SF2 = [
    os.path.join(PASTA, "..", "soundfonts", "*.sf2"),
    "/usr/share/sounds/sf2/FluidR3_GM.sf2",
    "/usr/share/soundfonts/FluidR3_GM.sf2",
]

# ------------------------------------------------------------- instrumentos
# Instrumento sintetizado (nome da função em musica.py) -> (programa General MIDI, pan).
# Pan de -1 (esquerda) a 1 (direita): cada instrumento num lugar, como numa banda no palco.
MELODICOS = {
    "violao": (24, -0.3),         # Nylon String Guitar
    "flauta": (73, 0.25),         # Flute
    "baixo": (32, 0.0),           # Acoustic Bass
    "caixinha": (10, 0.15),       # Music Box
    "caixinha_torta": (10, 0.15),
    "pad": (89, 0.0),             # Warm Pad
    "baixo_sint": (38, 0.0),      # Synth Bass 1
    "arpejo_sint": (80, -0.35),   # Square Lead
    "chip_lider": (80, 0.15),
    "chip_baixo": (38, 0.0),
    "metais": (56, 0.2),          # Trumpet
}
# Canais em que o mesmo instrumento sintetizado faz outro papel.
POR_CANAL = {
    "cavaco": (25, -0.35),        # cavaquinho: Steel String Guitar
    "trombone": (57, 0.15),       # Trombone
    "pifano": (72, 0.2),          # pífano: Piccolo
    "lider": (24, 0.2),           # violão solando no mapa, do outro lado do acompanhamento
}
KIT_PADRAO, KIT_808 = 0, 25       # bancos de bateria (banco 128): Standard e TR-808


def bateria(nome: str, n, dur_s: float):
    """Percussão sintetizada -> (kit, tecla GM, segundos segurando, pan), ou None.
    'dur_s' é a duração em segundos, como o instrumento sintetizado recebe (o triângulo usa)."""
    if nome == "zabumba":
        return KIT_PADRAO, 35, 1.0, 0.0           # Acoustic Bass Drum
    if nome == "aro":
        return KIT_PADRAO, 37, 0.3, 0.15          # Side Stick (o bacalhau)
    if nome == "triangulo":
        if dur_s > 0.3:
            return KIT_PADRAO, 81, 1.5, 0.45      # Open Triangle
        return KIT_PADRAO, 80, 0.12, 0.45         # Mute Triangle
    if nome == "ganza":
        return KIT_PADRAO, 70, 0.3, -0.4          # Maracas
    if nome == "alfaia":
        return KIT_PADRAO, 41, 1.0, -0.1          # Low Floor Tom
    if nome == "caixa":
        return KIT_PADRAO, 38, 0.4, 0.1           # Acoustic Snare
    if nome == "agogo":
        return KIT_PADRAO, 67 if n == "alto" else 68, 0.5, 0.35  # High / Low Agogo
    if nome == "curimbo":
        if n == "grave":
            return KIT_PADRAO, 64, 0.8, -0.1      # Low Conga
        return KIT_PADRAO, 63, 0.6, -0.1          # Open High Conga
    if nome == "surdo":
        return KIT_PADRAO, 41, 1.0 if n == "aberto" else 0.08, 0.0
    if nome == "pandeiro":
        if n == "grave":
            return KIT_PADRAO, 61, 0.3, 0.3       # Low Bongo
        return KIT_PADRAO, 54, 0.3, 0.3           # Tambourine
    if nome == "bumbo_eletro":
        return KIT_808, 36, 1.0, 0.0
    if nome == "chimbal":
        return (KIT_808, 46, 0.25, 0.25) if n == "aberto" else (KIT_808, 42, 0.2, 0.25)
    if nome == "chip_ruido":
        return (KIT_808, 36, 0.5, 0.0) if n == "grave" else (KIT_808, 42, 0.1, 0.0)
    return None


# Ajuste fino de volume por instrumento, em dB, depois do casamento com a versão sintetizada.
# Chave: (canal, instrumento). Ex.: {("perc", "triangulo"): -3}. Mexer aqui depois de ouvir.
AJUSTE_DB = {}

FORCA_REFERENCIA = 100   # força MIDI da nota mais forte de cada instrumento (127 = máximo)
FREEVERB_SALA = 0.5      # tamanho da sala (0..1): 0,5 dá ~1,2 s de cauda, perto do reverb do sintetizado
FREEVERB_ABAFAR = 0.45   # quanto o reverb abafa os agudos (0..1)


# ---------------------------------------------------------------- apoio

_banco = None


def banco() -> SoundFont:
    global _banco
    if _banco is None:
        caminho = os.environ.get("CURUPIRA_SF2")
        if not caminho:
            for lugar in LUGARES_SF2:
                achados = sorted(glob.glob(lugar))
                if achados:
                    caminho = achados[0]
                    break
        if not caminho or not os.path.exists(caminho):
            raise SystemExit("Banco de instrumentos (.sf2) não encontrado. Pôr um em art/audio/soundfonts/, "
                             "ou instalar: sudo apt install fluid-soundfont-gm")
        _banco = SoundFont(caminho)
        print("banco:", os.path.relpath(caminho), "-", _banco.info.get("INAM", ""))
    return _banco


def tecla(nome: str) -> int:
    """'A4' -> 69 (como sintetizador.nota, mas em número de tecla MIDI)."""
    return 69 + NOTAS[nome[:-1]] + (int(nome[-1]) - 4) * 12


def capturar(funcao) -> dict:
    """Roda a função de uma trilha e devolve a música (eventos) sem renderizar."""
    pego = {}
    original = Musica.renderizar

    def so_guardar(self, volumes=None, reverb=0.25, laco=True):
        pego.update(m=self, volumes=volumes or {}, reverb=reverb, laco=laco)
        return []

    Musica.renderizar = so_guardar
    try:
        funcao()
    finally:
        Musica.renderizar = original
    return pego


def _papel(inst, canal: str, nt, dur_s: float):
    """Como um evento é tocado com o banco: ('melodico', programa, pan), ('bateria', ...) ou
    None (continua sintetizado)."""
    nome = inst.__name__
    if nome in MELODICOS and isinstance(nt, str):
        prog, pan = POR_CANAL.get(canal, MELODICOS[nome])
        return ("melodico", 0, prog, tecla(nt), pan)
    b = bateria(nome, nt, dur_s)
    if b:
        kit, tec, seg, pan = b
        return ("bateria", kit, tec, seg, pan)
    return None


# ------------------------------------------------------------- renderizar

def eventos(funcao) -> tuple:
    """(musica, lista de eventos prontos). Cada evento: dict com início (amostra), instrumento,
    canal, força MIDI, como tocar e o ganho humano. Repete o sorteio do Musica.renderizar
    (semente 42), para as notas caírem no mesmo lugar da versão sintetizada."""
    pego = capturar(funcao)
    m = pego["m"]
    humano = random.Random(42)
    lista = []
    for k, (b, d, inst, nt, vel, canal) in enumerate(m.eventos):
        frac = round((b % 0.5) * 4) / 4
        b_tocada = b + (m.suingue if abs(frac - 0.25) < 1e-6 else 0.0)
        ini = int(m.seg(b_tocada) * TAXA) + (humano.randint(-90, 90) if canal != "chip" else 0)
        g_humano = 1 + humano.uniform(-0.06, 0.06)
        dur_s = m.seg(d)
        lista.append({"k": k, "batida": b_tocada, "ini": max(0, ini), "inst": inst, "nt": nt,
                      "vel": vel, "canal": canal, "dur_s": dur_s, "humano": g_humano,
                      "papel": _papel(inst, canal, nt, dur_s), "chave": (canal, inst.__name__)})
    # força MIDI: a nota mais forte de cada instrumento sai com FORCA_REFERENCIA, as outras na
    # mesma proporção de amplitude que tinham (a amplitude do banco vai com o quadrado da força)
    maior = {}
    for e in lista:
        maior[e["chave"]] = max(maior.get(e["chave"], 0.0), e["vel"])
    for e in lista:
        r = e["vel"] / maior[e["chave"]] if maior[e["chave"]] else 1.0
        e["forca"] = max(20, min(127, round(FORCA_REFERENCIA * math.sqrt(r))))
    return pego, lista


def _tocar_banco(e) -> tuple:
    sf = banco()
    p = e["papel"]
    if p[0] == "melodico":
        _, bnk, prog, tec, pan = p
        cents = 0
        if e["inst"].__name__ == "caixinha_torta":  # a caixinha velha, um pouco desafinada
            cents = round(random.Random(e["k"]).uniform(-20, 20))
        return sf.nota(bnk, prog, tec, e["forca"], max(e["dur_s"], 0.05), pan, cents)
    _, kit, tec, seg, pan = p
    return sf.nota(128, kit, tec, e["forca"], seg, pan)


def _energia_k(sinais: list, janela: int) -> float:
    total = 0.0
    for s in sinais:
        if s:
            total += sum(x * x for x in _filtro_k(s[:janela], TAXA))
    return total


def ganhos_por_instrumento(lista: list) -> dict:
    """Ganho de cada (canal, instrumento) para o banco soar com a mesma altura que o sintetizado.
    Compara até 8 notas espalhadas de cada um, no começo de cada nota (até 1 s), com o filtro K
    da norma de sonoridade (pesa os agudos como o ouvido)."""
    grupos = {}
    for e in lista:
        if e["papel"]:
            grupos.setdefault(e["chave"], []).append(e)
    ganhos = {}
    for chave, evs in grupos.items():
        passo = max(1, len(evs) // 8)
        amostra = evs[::passo][:8]
        e_sint = e_banco = 0.0
        for e in amostra:
            janela = int(min(max(e["dur_s"], 0.15), 1.0) * TAXA)
            sint = [x * e["vel"] for x in e["inst"](e["nt"], e["dur_s"], 1.0, e["k"])]
            esq, dir_ = _tocar_banco(e)
            e_sint += _energia_k([sint], janela)
            e_banco += _energia_k([esq, dir_], janela)
        g = math.sqrt(e_sint / e_banco) if e_banco > 0 else 1.0
        ganhos[chave] = g * 10 ** (AJUSTE_DB.get(chave, 0.0) / 20)
    return ganhos


def renderizar(funcao, verbose: bool = True) -> tuple:
    """(esquerda, direita) da trilha tocada com o banco, já com reverb e laço (sem nivelar)."""
    pego, lista = eventos(funcao)
    m, volumes = pego["m"], pego["volumes"]
    ganhos = ganhos_por_instrumento(lista)
    if verbose:
        for (canal, nome), g in sorted(ganhos.items()):
            print(f"  {canal:>9} {nome:<15} {20 * math.log10(g):+6.1f} dB")
    n = int(m.seg(m.compassos * m.compasso) * TAXA)
    cauda = int(4.0 * TAXA)
    esq = [0.0] * (n + cauda)
    dir_ = [0.0] * (n + cauda)
    c = math.cos(math.pi / 4)
    for e in lista:
        g = volumes.get(e["canal"], 1.0) * e["humano"]
        if e["papel"]:
            se, sd = _tocar_banco(e)
            g *= ganhos[e["chave"]]
        else:  # sem equivalente no banco: o sintetizado, no meio
            som = e["inst"](e["nt"], e["dur_s"], 1.0, e["k"])
            g *= e["vel"]
            se = sd = [x * c for x in som]
        ini = e["ini"]
        fim = min(len(esq), ini + len(se))
        for i in range(ini, fim):
            esq[i] += se[i - ini] * g
            dir_[i] += sd[i - ini] * g
    if pego["reverb"] > 0:
        we, wd = freeverb(esq, dir_)
        r = pego["reverb"]
        esq = [a + r * b for a, b in zip(esq, we)]
        dir_ = [a + r * b for a, b in zip(dir_, wd)]
    if pego["laco"]:  # o que passa do fim (cauda, reverb) volta no começo
        corpo_e, corpo_d = esq[:n], dir_[:n]
        for i in range(cauda):
            corpo_e[i] += esq[n + i]
            corpo_d[i] += dir_[n + i]
        return corpo_e, corpo_d
    return _aparar(esq, dir_)


def _aparar(esq: list, dir_: list, limiar: float = 0.0015) -> tuple:
    """Vinheta: corta o silêncio do fim, com 20 ms de saída suave."""
    pico = max(max(map(abs, esq)), max(map(abs, dir_))) or 1.0
    fim = len(esq)
    while fim > 0 and abs(esq[fim - 1]) < limiar * pico and abs(dir_[fim - 1]) < limiar * pico:
        fim -= 1
    esq, dir_ = esq[:fim], dir_[:fim]
    r = min(int(0.02 * TAXA), fim)
    for i in range(r):
        f = 1 - (i + 1) / r
        esq[fim - r + i] *= f
        dir_[fim - r + i] *= f
    return esq, dir_


# ------------------------------------------------------------------ reverb

# Calibrado para o Freeverb deixar a mesma energia de reverb que o _reverb do musica.py, assim
# o 'reverb=0.25' de cada trilha vale igual nas duas versões.
FREEVERB_ESCALA = 1.78  # vale para FREEVERB_SALA = 0.5; recalibrar se mudar a sala


def freeverb(esq: list, dir_: list) -> tuple:
    """Freeverb (Jezar, domínio público): 8 pentes com o agudo abafado e 4 passa-tudo por lado,
    com os lados um pouco diferentes (abre o estéreo). Roda a 22 kHz para ficar mais rápido; o
    reverb não tem quase nada acima de 10 kHz mesmo."""
    n = len(esq) // 2
    entrada = [(esq[2 * i] + esq[2 * i + 1] + dir_[2 * i] + dir_[2 * i + 1]) * 0.25 * 0.015
               for i in range(n)]
    retorno = FREEVERB_SALA * 0.28 + 0.7
    abafa = FREEVERB_ABAFAR * 0.4
    lados = []
    for espalha in (0, 23):
        soma = [0.0] * n
        for d in (1116, 1188, 1277, 1356, 1422, 1491, 1557, 1617):
            d = (d + espalha) // 2
            buf = [0.0] * d
            filtrado = 0.0
            j = 0
            for i in range(n):
                y = buf[j]
                filtrado = y * (1 - abafa) + filtrado * abafa
                buf[j] = entrada[i] + filtrado * retorno
                soma[i] += y
                j += 1
                if j == d:
                    j = 0
        for d in (556, 441, 341, 225):
            d = (d + espalha) // 2
            buf = [0.0] * d
            j = 0
            for i in range(n):
                b = buf[j]
                x = soma[i]
                buf[j] = x + b * 0.5
                soma[i] = b - x
                j += 1
                if j == d:
                    j = 0
        lados.append(soma)
    saida = []
    for lado in lados:  # volta para 44,1 kHz, interpolando
        s = [0.0] * len(esq)
        for i in range(n):
            a = lado[i]
            b = lado[i + 1] if i + 1 < n else 0.0
            s[2 * i] = a * 3.0 * FREEVERB_ESCALA
            s[2 * i + 1] = (a + b) * 1.5 * FREEVERB_ESCALA
        saida.append(s)
    return saida[0], saida[1]


# ----------------------------------------------------------- nivelar e gravar

def sonoridade_estereo(esq: list, dir_: list, taxa: int = TAXA) -> float:
    """LUFS integrado (ITU-R BS.1770) de um sinal estéreo: soma a energia dos dois lados."""
    ke, kd = _filtro_k(esq, taxa), _filtro_k(dir_, taxa)
    quad = [a * a + b * b for a, b in zip(ke, kd)]
    j = int(0.4 * taxa)
    passo = max(1, j // 4)
    blocos = [sum(quad[i:i + j]) / j for i in range(0, max(1, len(quad) - j), passo)]
    blocos = [b for b in blocos if _lufs(b) > -70]
    if not blocos:
        return -70.0
    rel = _lufs(sum(blocos) / len(blocos)) - 10
    blocos = [b for b in blocos if _lufs(b) > rel] or blocos
    return _lufs(sum(blocos) / len(blocos))


def no_alvo_estereo(esq: list, dir_: list, taxa: int = TAXA) -> tuple:
    """Como sintetizador.no_alvo, para estéreo e música: (esq, dir, dB que faltaram)."""
    pico = max(max(map(abs, esq), default=0.0), max(map(abs, dir_), default=0.0))
    if pico == 0:
        return esq, dir_, 0.0
    ganho_db = ALVO_MUSICA - sonoridade_estereo(esq, dir_, taxa)
    teto_db = 20 * math.log10(PICO_MAXIMO / pico)
    if ganho_db <= teto_db:
        g = 10 ** (ganho_db / 20)
        return [x * g for x in esq], [x * g for x in dir_], 0.0
    extra = min(ganho_db - teto_db, LIMITE_MAXIMO_DB)
    g = 10 ** ((teto_db + extra) / 20)
    se, sd = _limitar([x * g for x in esq]), _limitar([x * g for x in dir_])
    return se, sd, max(0.0, ALVO_MUSICA - sonoridade_estereo(se, sd, taxa))


def gravar_wav_estereo(caminho: str, esq: list, dir_: list, taxa: int = TAXA) -> None:
    quadros = bytearray()
    for a, b in zip(esq, dir_):
        quadros += struct.pack("<hh", int(max(-1, min(1, a)) * 32767), int(max(-1, min(1, b)) * 32767))
    with wave.open(caminho, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(taxa)
        w.writeframes(bytes(quadros))


def ler_wav_estereo(caminho: str) -> tuple:
    with wave.open(caminho) as w:
        canais, taxa = w.getnchannels(), w.getframerate()
        d = w.readframes(w.getnframes())
    s = [x / 32768 for x in struct.unpack("<%dh" % (len(d) // 2), d)]
    if canais == 1:
        return s, list(s), taxa
    return s[0::2], s[1::2], taxa


def exportar_wav(funcao, destino: str) -> float:
    """Renderiza com o banco, põe no alvo de sonoridade e grava. Devolve os dB que faltaram."""
    esq, dir_ = renderizar(funcao)
    esq, dir_, falta = no_alvo_estereo(esq, dir_)
    gravar_wav_estereo(destino, esq, dir_)
    return falta


# ----------------------------------------------------------------------- MIDI

def exportar_midi(funcao, destino: str) -> None:
    """Grava um .mid (tipo 1, 480 por batida) com as mesmas notas: uma faixa por instrumento,
    com o programa General MIDI da tabela. O fogo (sem equivalente) fica de fora."""
    pego, lista = eventos(funcao)
    m = pego["m"]
    ppq = 480
    faixas = {}
    for e in lista:
        if e["papel"]:
            faixas.setdefault(e["chave"], []).append(e)
    canais_livres = [c for c in range(16) if c != 9]
    blocos = []
    tempo = int(60_000_000 / m.bpm)
    cab = [(0, bytes([0xFF, 0x51, 3]) + tempo.to_bytes(3, "big")),
           (0, bytes([0xFF, 0x58, 4, m.compasso, 2, 24, 8]))]
    blocos.append(_faixa_midi(cab, "Curupira"))
    for (canal_nome, nome), evs in faixas.items():
        p = evs[0]["papel"]
        if p[0] == "bateria":
            ch, prog = 9, p[1]
        else:
            ch, prog = canais_livres.pop(0) if canais_livres else 0, p[2]
        msgs = [(0, bytes([0xC0 | ch, prog]))]
        for e in evs:
            ini = round(e["batida"] * ppq)
            if p[0] == "bateria":
                tec, dur = e["papel"][2], ppq // 4
            else:
                tec, dur = e["papel"][3], max(1, round(e["dur_s"] / m.seg(1) * ppq))
            msgs.append((ini, bytes([0x90 | ch, tec, e["forca"]])))
            msgs.append((ini + dur, bytes([0x80 | ch, tec, 0])))
        blocos.append(_faixa_midi(msgs, f"{canal_nome} ({nome})"))
    with open(destino, "wb") as fh:
        fh.write(b"MThd" + struct.pack(">IHHH", 6, 1, len(blocos), ppq))
        for b in blocos:
            fh.write(b)


def _vlq(n: int) -> bytes:
    saida = [n & 0x7F]
    n >>= 7
    while n:
        saida.append((n & 0x7F) | 0x80)
        n >>= 7
    return bytes(reversed(saida))


def _faixa_midi(msgs: list, nome: str) -> bytes:
    # nota desligando antes de ligar no mesmo instante, para não cortar a nota seguinte
    msgs = sorted(msgs, key=lambda t: (t[0], 0 if t[1][0] & 0xF0 == 0x80 else 1))
    nome_b = nome.encode("utf-8")
    dados = bytearray(_vlq(0) + bytes([0xFF, 0x03]) + _vlq(len(nome_b)) + nome_b)
    agora = 0
    for t, msg in msgs:
        dados += _vlq(t - agora) + msg
        agora = t
    dados += _vlq(0) + bytes([0xFF, 0x2F, 0])
    return b"MTrk" + struct.pack(">I", len(dados)) + bytes(dados)
