"""As músicas do jogo, compostas aqui (melodia original, sem trecho de música existente).

Tema do Curupira: 16 compassos em ré maior, com o dó (sétimo grau abaixado) do modo mixolídio no
compasso 13, que dá o sabor nordestino. Ele volta no mapa (mais animado) e na luta da Máquina
(por cima da eletrônica), como pede o GDD.
"""

from musica import (Musica, agogo, alfaia, aro, arpejo_sint, baixo, baixo_sint, bumbo_eletro,
                    caixa, caixinha, caixinha_torta, chimbal, chip_baixo, chip_lider, chip_ruido,
                    crepitar, curimbo, dedilhado, flauta, ganza, melodia, metais, pad, pandeiro,
                    surdo, triangulo, violao, zabumba, ACORDES)

# ----------------------------------------------------------- Tema do Curupira

HARMONIA_TEMA = ["D", "G", "A", "D", "Bm", "G", "Em", "A7",
                 "G", "A", "F#m", "Bm", "C", "G", "A", "D"]

MELODIA_TEMA = [
    [("F#5", 1.5), ("E5", 0.5), ("D5", 1), ("A4", 1)],
    [("B4", 1.5), ("D5", 0.5), ("G5", 2)],
    [("E5", 1.5), ("F#5", 0.5), ("E5", 1), ("C#5", 1)],
    [("D5", 3), (None, 1)],
    [("F#5", 1.5), ("A5", 0.5), ("B5", 1), ("A5", 1)],
    [("G5", 1.5), ("F#5", 0.5), ("E5", 1), ("D5", 1)],
    [("E5", 1), ("G5", 1), ("F#5", 1), ("E5", 1)],
    [("C#5", 1.5), ("D5", 0.5), ("E5", 2)],
    [("D5", 1), ("G5", 1), ("B5", 2)],
    [("A5", 1.5), ("G5", 0.5), ("F#5", 1), ("E5", 1)],
    [("F#5", 1.5), ("E5", 0.5), ("C#5", 2)],
    [("D5", 1), ("F#5", 1), ("B5", 2)],
    [("G5", 1.5), ("E5", 0.5), ("C5", 1), ("E5", 1)],
    [("D5", 1.5), ("B4", 0.5), ("G4", 2)],
    [("A4", 1), ("C#5", 1), ("E5", 1), ("G5", 1)],
    [("F#5", 2), ("D5", 2)],
]


def tema_violao_flauta():
    """A — como o GDD pede: violão dedilhado e flauta, calmo (toada, 76 bpm)."""
    m = Musica(76)
    m.compassos = 16
    for c, ac in enumerate(HARMONIA_TEMA):
        dedilhado(m, c, ac, 0.5)
    melodia(m, 0, MELODIA_TEMA, flauta, "flauta", 0.26)
    return m.renderizar({"violao": 1.0, "flauta": 1.0}, reverb=0.32)


def tema_com_percussao():
    """B — o mesmo tema com baixo, ganzá, triângulo e zabumba bem leves (88 bpm)."""
    m = Musica(88)
    m.compassos = 16
    for c, ac in enumerate(HARMONIA_TEMA):
        dedilhado(m, c, ac, 0.42)
        b, q, _ = ACORDES[ac]
        t = c * 4
        m.tocar(t, 1.8, baixo, b.replace("3", "2") if b.endswith("3") else b, 0.5, "baixo")
        m.tocar(t + 2, 1.8, baixo, q.replace("3", "2") if q.endswith("3") else q, 0.42, "baixo")
        m.tocar(t, 0, zabumba, None, 0.45, "perc")
        m.tocar(t + 2.5, 0, zabumba, None, 0.25, "perc")
        for k in range(8):
            m.tocar(t + k * 0.5, 0, ganza, None, 0.35 if k % 2 else 0.2, "perc")
        m.tocar(t + 1, 0.1, triangulo, None, 0.35, "perc")
        m.tocar(t + 3, 0.5, triangulo, None, 0.45, "perc")
    melodia(m, 0, MELODIA_TEMA, flauta, "flauta", 0.26)
    return m.renderizar({"violao": 1.0, "flauta": 1.0, "baixo": 1.0, "perc": 0.9}, reverb=0.25)


def tema_8bits():
    """C — o tema em 8 bits: quadrada na melodia, triangular no baixo, arpejo e ruído (96 bpm)."""
    m = Musica(96)
    m.compassos = 16
    for c, ac in enumerate(HARMONIA_TEMA):
        b, q, vozes = ACORDES[ac]
        t = c * 4
        for k in range(8):
            m.tocar(t + k * 0.5, 0.5, chip_baixo, b if k % 2 == 0 else q, 0.9, "chip")
        arp = vozes + vozes[1:2]
        for k in range(16):
            m.tocar(t + k * 0.25, 0.25, chip_lider, arp[k % 4], 0.18, "chip")
        m.tocar(t, 0, chip_ruido, "grave", 1.0, "chip")
        m.tocar(t + 2, 0, chip_ruido, "grave", 0.8, "chip")
        for k in range(8):
            m.tocar(t + k * 0.5, 0, chip_ruido, None, 1.0 if k % 2 else 0.6, "chip")
    melodia(m, 0, MELODIA_TEMA, chip_lider, "chip", 0.8)
    return m.renderizar({"chip": 1.0}, reverb=0.08)


def _oitava(n: str, k: int) -> str:
    return n[:-1] + str(int(n[-1]) + k)


def _baixo_grave(n: str) -> str:
    """Baixo sempre na oitava 2 (ou 1, se for muito agudo), para não brigar com o violão."""
    return n[:-1] + ("2" if n[:-1] in ("C", "C#", "D", "D#", "E", "F", "F#") else "1")


# ------------------------------------------------------------------- Mapa do mundo

def mapa():
    """Mapa: o tema do Curupira em baião (100 bpm), em laço. 1ª volta na flauta, 2ª no violão."""
    m = Musica(100)
    m.compassos = 32
    for c in range(32):
        ac = HARMONIA_TEMA[c % 16]
        dedilhado(m, c, ac, 0.4, padrao="baiao")
        b, q, _ = ACORDES[ac]
        t = c * 4
        for dt, n, v in ((0, b, 0.55), (0.75, q, 0.45), (2, b, 0.5), (2.75, q, 0.45)):
            m.tocar(t + dt, 0.7, baixo, _baixo_grave(n), v, "baixo")
        for dt, v in ((0, 0.7), (0.75, 0.45), (2, 0.6), (2.75, 0.45)):
            m.tocar(t + dt, 0, zabumba, None, v, "perc")
        for dt in (1, 1.5, 3, 3.5):
            m.tocar(t + dt, 0, aro, None, 0.35, "perc")
        for k in range(8):
            m.tocar(t + k * 0.5, 0.5 if k % 2 else 0.1, triangulo, None, 0.5 if k % 2 else 0.3, "perc")
    melodia(m, 0, MELODIA_TEMA, flauta, "flauta", 0.26)
    melodia(m, 16, MELODIA_TEMA, violao, "lider", 0.75)
    return m.renderizar({"violao": 1.0, "baixo": 1.0, "perc": 0.85, "flauta": 1.0, "lider": 1.0},
                        reverb=0.22)


# ----------------------------------------------------------- Mula sem Cabeça

HARMONIA_MULA = ["Dm", "Dm", "Eb", "Dm", "Dm", "C", "Bb", "A",
                 "Dm", "Dm", "Eb", "Dm", "Gm", "A", "Dm", "Dm"]

MELODIA_MULA = [
    [("D5", 0.5), ("D5", 0.25), ("F5", 0.25), ("E5", 0.5), ("D5", 0.5), ("C5", 0.5), ("A4", 0.5), ("D5", 1)],
    [("F5", 0.5), ("E5", 0.5), ("D5", 0.5), ("A5", 1), ("G5", 0.5), ("F5", 1)],
    [("D#5", 0.5), ("D5", 0.5), ("D#5", 0.5), ("F5", 0.5), ("G5", 1), ("F5", 0.5), ("D#5", 0.5)],
    [("D5", 2), (None, 0.5), ("A4", 0.5), ("C5", 0.5), ("D5", 0.5)],
    [("F5", 0.5), ("F5", 0.25), ("G5", 0.25), ("A5", 0.5), ("D6", 1), ("C6", 0.5), ("A5", 1)],
    [("G5", 0.5), ("E5", 0.5), ("C5", 0.5), ("E5", 0.5), ("G5", 1), ("E5", 1)],
    [("F5", 0.5), ("D5", 0.5), ("A#4", 0.5), ("D5", 0.5), ("F5", 1), ("D5", 1)],
    [("C#5", 1), ("E5", 1), ("A5", 1.5), (None, 0.5)],
]


def luta_mula():
    """Mula: maracatu (130 bpm) com alfaia, caixa, agogô e pífano, e fogo crepitando ao fundo.
    4 compassos só de tambor e depois o pífano duas vezes (a 2ª uma oitava acima no fim)."""
    m = Musica(130)
    m.compassos = 20
    for c in range(20):
        t = c * 4
        for dt, v in ((0, 1.0), (0.75, 0.6), (1.5, 0.7), (2.5, 0.6), (3, 0.9)):
            m.tocar(t + dt, 0, alfaia, None, v, "tambor")
        for k in range(16):
            v = 0.55 if k % 4 == 0 else (0.35 if k % 2 == 0 else 0.2)
            m.tocar(t + k * 0.25, 0, caixa, None, v, "caixa")
        for dt, n in ((0, "alto"), (0.5, "baixo"), (1, "baixo"), (1.5, "alto"),
                      (2, "alto"), (2.5, "baixo"), (3, "baixo"), (3.5, "baixo")):
            m.tocar(t + dt, 0, agogo, n, 0.5, "agogo")
        if c >= 4:
            ac = HARMONIA_MULA[(c - 4) % 16]
            b, q, _ = ACORDES[ac]
            for dt, n, v in ((0, b, 0.7), (0.75, b, 0.5), (1.5, q, 0.5), (2.5, b, 0.6), (3, q, 0.5)):
                m.tocar(t + dt, 0.6, baixo, _baixo_grave(n), v, "baixo")
    m.tocar(0, 4 * 20, crepitar, None, 1.0, "fogo")
    melodia(m, 4, MELODIA_MULA, flauta, "pifano", 0.24)
    melodia(m, 12, MELODIA_MULA, flauta, "pifano", 0.24)
    return m.renderizar({"tambor": 1.0, "caixa": 0.8, "agogo": 0.7, "baixo": 1.0, "fogo": 0.9,
                         "pifano": 1.0}, reverb=0.15)


# ---------------------------------------------------------------------- Cuca

HARMONIA_CUCA = ["Am", "Am", "Dm", "E7", "Am", "F", "Dm", "E7",
                 "F", "C", "Dm", "Am", "F", "Dm", "E7", "Am"]

MELODIA_CUCA = [  # canção de ninar original, em valsa (3 tempos)
    [("E5", 2), ("C5", 1)], [("A4", 2), ("B4", 1)], [("C5", 1), ("D5", 1), ("F5", 1)], [("E5", 3)],
    [("E5", 2), ("A5", 1)], [("G5", 1), ("F5", 1), ("E5", 1)], [("D5", 2), ("F5", 1)],
    [("E5", 2), ("G#4", 1)],
    [("A4", 2), ("C5", 1)], [("E5", 2), ("G5", 1)], [("F5", 1), ("E5", 1), ("D5", 1)],
    [("C5", 2), ("A4", 1)],
    [("C5", 1), ("D5", 1), ("E5", 1)], [("F5", 2), ("D5", 1)], [("B4", 1), ("D5", 1), ("G#4", 1)],
    [("A4", 3)],
]


def luta_cuca():
    """Cuca: noturna e misteriosa (valsa, 72 bpm). Caixinha de música velha tocando a canção de
    ninar, fundo de pad grave, um relógio batendo e, na 2ª volta, a flauta grave dobrando a melodia."""
    m = Musica(72, compasso=3)
    m.compassos = 32
    for c in range(32):
        ac = HARMONIA_CUCA[c % 16]
        b, q, vozes = ACORDES[ac]
        t = c * 3
        m.tocar(t, 3, pad, _baixo_grave(b), 0.9, "pad")
        for v in vozes:
            m.tocar(t, 3, pad, v, 0.45, "pad")
        m.tocar(t, 2.5, baixo, _baixo_grave(b), 0.45, "baixo")
        for k in range(3):
            m.tocar(t + k, 0, aro, None, 0.18 if k else 0.26, "relogio")
    oitava_acima = [[(None if n is None else _oitava(n, 1), d) for n, d in f] for f in MELODIA_CUCA]
    melodia(m, 0, oitava_acima, caixinha_torta, "caixinha", 0.55)
    melodia(m, 16, oitava_acima, caixinha_torta, "caixinha", 0.5)
    melodia(m, 16, MELODIA_CUCA, flauta, "flauta", 0.16, transpor_oitava=-1)
    return m.renderizar({"pad": 1.0, "baixo": 1.0, "relogio": 0.8, "caixinha": 1.0, "flauta": 1.0},
                        reverb=0.4)


# ---------------------------------------------------------------------- Boto

HARMONIA_BOTO = ["G", "G", "C", "D7", "G", "Em", "Am", "D7",
                 "G", "G", "C", "Cm", "G", "Em", "Am", "G"]

MELODIA_BOTO = [
    [("D5", 0.5), ("B4", 0.5), ("D5", 0.5), ("G5", 1), ("F#5", 0.5), ("E5", 1)],
    [("D5", 1.5), ("B4", 0.5), ("G4", 2)],
    [("E5", 0.5), ("G5", 0.5), ("E5", 0.5), ("C5", 1), ("D5", 0.5), ("E5", 1)],
    [("F#5", 1.5), ("E5", 0.5), ("D5", 2)],
    [("B5", 0.5), ("A5", 0.5), ("G5", 0.5), ("D5", 1), ("E5", 0.5), ("G5", 1)],
    [("B5", 1), ("A5", 0.5), ("G5", 0.5), ("E5", 2)],
    [("C6", 0.5), ("B5", 0.5), ("A5", 0.5), ("E5", 1), ("G5", 0.5), ("A5", 1)],
    [("A5", 1.5), ("G5", 0.5), ("F#5", 2)],
    [("D5", 0.5), ("B4", 0.5), ("D5", 0.5), ("G5", 1), ("A5", 0.5), ("B5", 1)],
    [("D6", 1.5), ("B5", 0.5), ("G5", 2)],
    [("E5", 0.5), ("G5", 0.5), ("C6", 0.5), ("B5", 1), ("A5", 0.5), ("G5", 1)],
    [("D#5", 1.5), ("D5", 0.5), ("C5", 2)],
    [("B4", 0.5), ("D5", 0.5), ("G5", 0.5), ("F#5", 1), ("E5", 0.5), ("D5", 1)],
    [("E5", 1), ("G5", 1), ("B5", 2)],
    [("A5", 1), ("G5", 0.5), ("E5", 0.5), ("F#5", 1), ("A5", 1)],
    [("G5", 3), (None, 1)],
]


def luta_boto():
    """Boto: carimbó (116 bpm), curimbó, maracá, violão batido no contratempo e flauta dengosa."""
    m = Musica(116)
    m.compassos = 16
    for c, ac in enumerate(HARMONIA_BOTO):
        b, q, vozes = ACORDES[ac]
        t = c * 4
        for dt, n, v in ((0, "grave", 0.9), (0.75, "tapa", 0.6), (1.5, "tapa", 0.5),
                         (2, "grave", 0.8), (2.75, "tapa", 0.6), (3.5, "tapa", 0.5)):
            m.tocar(t + dt, 0, curimbo, n, v, "curimbo")
        for k in range(8):
            m.tocar(t + k * 0.5, 0, ganza, None, 0.5 if k % 2 else 0.3, "maraca")
        for dt in (0.5, 1.5, 2.5, 3.5):
            for v in vozes:
                m.tocar(t + dt, 0.3, violao, v, 0.32, "violao")
        for dt, n, v in ((0, b, 0.6), (1, q, 0.45), (2, b, 0.55), (3, q, 0.45)):
            m.tocar(t + dt, 0.9, baixo, _baixo_grave(n), v, "baixo")
    melodia(m, 0, MELODIA_BOTO, flauta, "flauta", 0.25)
    return m.renderizar({"curimbo": 1.0, "maraca": 0.8, "violao": 1.0, "baixo": 1.0, "flauta": 1.0},
                        reverb=0.28)


# --------------------------------------------------------- Máquina (IA)

def luta_maquina():
    """Máquina: eletrônica e fria (128 bpm). 16 compassos só de máquina, em si menor; depois o
    tema do Curupira entra na flauta por cima, com a harmonia dele (ré maior, relativo de si menor)."""
    m = Musica(128)
    m.compassos = 32
    frio = ["Bm", "G", "D", "A"] * 4
    for c in range(32):
        ac = frio[c] if c < 16 else HARMONIA_TEMA[c - 16]
        b, q, vozes = ACORDES[ac]
        t = c * 4
        for k in range(4):
            m.tocar(t + k, 0, bumbo_eletro, None, 1.0, "bateria")
        for k in range(8):
            m.tocar(t + k * 0.5, 0, chimbal, "aberto" if k % 2 else None, 0.7 if k % 2 else 0.4, "bateria")
        if c % 2 == 1:
            m.tocar(t + 3.75, 0, chimbal, None, 0.5, "bateria")
        for k in range(8):
            m.tocar(t + k * 0.5, 0.45, baixo_sint, _baixo_grave(b if k % 4 != 3 else q), 0.9, "baixo")
        arp = [_oitava(v, 1) for v in vozes] + [_oitava(vozes[1], 1)]
        for k in range(16):
            m.tocar(t + k * 0.25, 0.25, arpejo_sint, arp[k % 4], 0.6, "arpejo")
        m.tocar(t, 4, pad, _baixo_grave(b).replace("1", "2"), 0.6, "pad")
        for v in vozes:
            m.tocar(t, 4, pad, v, 0.35, "pad")
    melodia(m, 16, MELODIA_TEMA, flauta, "flauta", 0.3)
    return m.renderizar({"bateria": 0.8, "baixo": 1.0, "arpejo": 0.7, "pad": 1.0, "flauta": 1.0},
                        reverb=0.2)


# ------------------------------------------------- Boto, 2ª tentativa: frevo

HARMONIA_FREVO = ["F", "F", "C7", "C7", "C7", "C7", "F", "F7",
                  "Bb", "Bbm", "F", "D7", "Gm", "C7", "F", "C7"]

MELODIA_FREVO = [  # fá maior, com cromatismo de malandro (sol sustenido, si bemol menor)
    [("C5", .25), ("D5", .25), ("F5", .5), ("A5", .5), ("G5", .25), ("F5", .25), ("A5", .5), ("C6", 1), (None, .5)],
    [("A5", .5), ("G#5", .25), ("A5", .25), ("C6", .5), ("A5", .5), ("F5", .5), ("D5", .5), ("F5", 1)],
    [("E5", .25), ("F5", .25), ("G5", .5), ("A#5", .5), ("G5", .25), ("E5", .25), ("C5", .5), ("E5", .5), ("G5", 1)],
    [("A#5", 1.5), ("A5", .5), ("G5", .5), ("E5", .5), ("C5", 1)],
    [("G5", .25), ("G#5", .25), ("A5", .5), ("A#5", .5), ("C6", .5), ("A#5", .25), ("A5", .25), ("G5", .5), ("E5", 1)],
    [("F5", .5), ("E5", .5), ("D5", .5), ("C5", .5), ("A#4", .5), ("G4", .5), ("C5", 1)],
    [("A4", .25), ("C5", .25), ("F5", .5), ("A5", .5), ("C6", .5), ("A5", .25), ("F5", .25), ("C5", .5), ("F5", 1)],
    [("D#5", .5), ("D5", .5), ("C5", .5), ("A4", .5), ("F4", 1), (None, 1)],
    [("D5", .25), ("F5", .25), ("A#5", .5), ("D6", .5), ("C6", .25), ("A#5", .25), ("A5", .5), ("A#5", .5), ("F5", 1)],
    [("C#6", .5), ("A#5", .5), ("F5", .5), ("C#5", .5), ("C5", 1), ("A#4", 1)],
    [("A4", .25), ("C5", .25), ("F5", .5), ("A5", 1), ("G5", .5), ("F5", .5), ("C5", 1)],
    [("F#5", .5), ("A5", .5), ("C6", .5), ("A5", .5), ("F#5", .5), ("D5", .5), ("C5", 1)],
    [("A#4", .25), ("D5", .25), ("G5", .5), ("A#5", .5), ("D6", .5), ("C6", .25), ("A#5", .25), ("A5", .5), ("G5", 1)],
    [("E5", .5), ("G5", .5), ("A#5", .5), ("D6", .5), ("C6", 1), ("A#5", 1)],
    [("A5", .25), ("A#5", .25), ("A5", .25), ("G5", .25), ("F5", .5), ("C5", .5), ("D5", .5), ("F5", .5), ("A5", 1)],
    [("G5", .25), ("A5", .25), ("A#5", .25), ("B5", .25), ("C6", 1), (None, 1), ("C5", .5), (None, .5)],
]


def _base_frevo(m: Musica, c: int, ac: str, cavaco: bool):
    """Um compasso de cozinha: surdo, caixa, pandeiro, baixo (tuba) e as 'pancadas' dos metais
    (ou o cavaquinho, na versão malandra)."""
    b, q, vozes = ACORDES[ac]
    t = c * 4
    for dt, n, v in ((0, "abafado", 0.5), (1, "aberto", 1.0), (2, "abafado", 0.5), (3, "aberto", 1.0)):
        m.tocar(t + dt, 0, surdo, n, v, "surdo")
    for k in range(16):  # caixa de frevo: rufada em semicolcheias, acento no contratempo
        v = 0.6 if k % 4 == 2 else (0.4 if k % 4 == 3 else 0.22)
        m.tocar(t + k * 0.25, 0, caixa, None, v, "caixa")
    for k in range(16):
        m.tocar(t + k * 0.25, 0, pandeiro, "grave" if k % 4 == 0 else "platinela",
                0.5 if k % 4 == 0 else (0.45 if k % 2 else 0.25), "pandeiro")
    for dt, n, v in ((0, b, 0.7), (1, q, 0.55), (2, b, 0.65), (3, q, 0.55)):
        m.tocar(t + dt, 0.8, baixo, _baixo_grave(n), v, "baixo")
    if cavaco:  # cavaquinho batido em semicolcheias, abafando nas fracas
        for k in range(16):
            if k % 4 in (0, 2, 3) or k % 8 == 5:
                for v in vozes:
                    m.tocar(t + k * 0.25, 0.2, violao, _oitava(v, 1), 0.22 if k % 4 else 0.3, "cavaco")
    else:  # pancadas dos metais no contratempo: "pá ... pá"
        for dt in (0.5, 2.5):
            for v in vozes:
                m.tocar(t + dt, 0.3, metais, _oitava(v, 0), 0.28, "pancada")


def boto_frevo():
    """A — frevo de rua (160 bpm): metais na melodia, caixa rufando, surdo e pancadas no contratempo.
    1ª volta nos metais; 2ª na flauta (pífano), com o trombone respondendo em notas longas."""
    m = Musica(160)
    m.compassos = 32
    for c in range(32):
        _base_frevo(m, c, HARMONIA_FREVO[c % 16], cavaco=False)
    melodia(m, 0, MELODIA_FREVO, metais, "metais", 1.0)
    melodia(m, 16, MELODIA_FREVO, flauta, "pifano", 0.6)
    for c in range(16, 32):  # trombone: terça do acorde, longa, uma oitava abaixo
        _b, _q, vozes = ACORDES[HARMONIA_FREVO[c % 16]]
        m.tocar(c * 4, 3.5, metais, vozes[1], 0.3, "trombone")
    return m.renderizar({"surdo": 1.0, "caixa": 0.7, "pandeiro": 0.7, "baixo": 1.0, "pancada": 0.8,
                         "metais": 1.0, "pifano": 1.0, "trombone": 0.8}, reverb=0.18)


def boto_malandro():
    """B — frevo malandro (138 bpm, com suingue de samba): cavaquinho no lugar das pancadas,
    trombone (metais uma oitava abaixo) na melodia e a flauta respondendo na 2ª volta."""
    m = Musica(138, suingue=0.06)
    m.compassos = 32
    for c in range(32):
        _base_frevo(m, c, HARMONIA_FREVO[c % 16], cavaco=True)
    melodia(m, 0, MELODIA_FREVO, metais, "trombone", 1.0, transpor_oitava=-1)
    melodia(m, 16, MELODIA_FREVO, flauta, "flauta", 0.6)
    melodia(m, 16, MELODIA_FREVO, metais, "trombone", 0.45, transpor_oitava=-1)
    return m.renderizar({"surdo": 1.0, "caixa": 0.55, "pandeiro": 0.8, "baixo": 1.0, "cavaco": 0.9,
                         "trombone": 1.0, "flauta": 1.0}, reverb=0.2)


# ------------------------------------------------------------------ vinhetas

def vitoria():
    """Vinheta de vitória (~4 s, sem laço): violão, flauta subindo e triângulo."""
    m = Musica(100)
    m.compassos = 3
    for k, n in enumerate(("D3", "A3", "D4", "F#4", "A4")):
        m.tocar(k * 0.12, 3, violao, n, 0.6, "violao")
    m.tocar(0, 0, zabumba, None, 0.8, "perc")
    m.tocar(4, 0, zabumba, None, 0.8, "perc")
    for k, n in enumerate(("A4", "D5", "F#5", "A5")):
        m.tocar(k * 0.5, 0.5, flauta, n, 0.28, "flauta")
    m.tocar(2, 2.5, flauta, "D6", 0.26, "flauta")
    for k, n in enumerate(("D3", "A3", "D4", "F#4", "A4", "D5")):
        m.tocar(4 + k * 0.08, 4, violao, n, 0.6, "violao")
    m.tocar(4, 0.8, triangulo, None, 0.6, "perc")
    return m.renderizar({"violao": 1.0, "flauta": 1.0, "perc": 1.0}, reverb=0.3, laco=False)


def derrota():
    """Vinheta de derrota (~5 s, sem laço): flauta descendo em ré menor sobre o violão."""
    m = Musica(66)
    m.compassos = 3
    for k, n in enumerate(("D3", "A3", "D4", "F4")):
        m.tocar(k * 0.5, 4, violao, n, 0.5, "violao")
    for b, (n, d) in zip((0, 1, 2, 3), (("A4", 1), ("G4", 1), ("F4", 1), ("E4", 1))):
        m.tocar(b, d, flauta, n, 0.26, "flauta")
    m.tocar(4, 3, flauta, "D4", 0.26, "flauta")
    for k, n in enumerate(("D2", "A2", "D3", "F3")):
        m.tocar(4 + k * 0.15, 4, violao, n, 0.5, "violao")
    return m.renderizar({"violao": 1.0, "flauta": 1.0}, reverb=0.35, laco=False)


VINHETAS = {"vitoria", "derrota"}


# --------------------------------------------------------------------- lotes

LOTES = {
    "tema": {
        "titulo": "Tema do Curupira (abertura, menu e créditos)",
        "sons": [
            ("tema", "Tema do Curupira — a mesma melodia em três arranjos",
             [tema_violao_flauta, tema_com_percussao, tema_8bits]),
        ],
        "estilos": {"A": "violão e flauta", "B": "com percussão leve", "C": "8 bits"},
    },    "trilhas": {
        "titulo": "As outras músicas (no estilo do tema escolhido)",
        "sons": [
            ("mapa", "Mapa do mundo: o tema em baião, mais animado (laço de ~77 s)", [mapa]),
            ("luta_mula", "Mula sem Cabeça: maracatu, pífano e fogo (laço de ~37 s)", [luta_mula]),
            ("luta_cuca", "Cuca: valsa noturna com caixinha de música (laço de ~80 s)", [luta_cuca]),
            ("luta_boto", "Boto cor-de-rosa: carimbó (laço de ~33 s)", [luta_boto]),
            ("luta_maquina", "Máquina: eletrônica fria, o tema entra na metade (laço de 60 s)",
             [luta_maquina]),
            ("vitoria", "Vinheta de vitória (sem laço)", [vitoria]),
            ("derrota", "Vinheta de derrota (sem laço)", [derrota]),
        ],
        "estilos": {"A": "proposta"},
    },    "boto": {
        "titulo": "Boto, 2ª tentativa: frevo",
        "sons": [
            ("luta_boto", "Boto cor-de-rosa em frevo — a mesma melodia nova em dois jeitos",
             [boto_frevo, boto_malandro]),
        ],
        "estilos": {"A": "frevo de rua (160 bpm)", "B": "frevo malandro (138 bpm, com suingue)"},
    },
}
