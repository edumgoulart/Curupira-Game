"""Definição de cada efeito sonoro, em opções (A, B, C) para escolher de ouvido.

Estilos:
  A — 8 bits: ondas quadradas e ruído de videogame antigo, como a pixel art.
  B — natural: madeira, folhas, violão dedilhado, sopro de vento.
  C — misto: entre os dois.

Para gerar: python3 art/audio/gerador/gerar.py (ver gerar.py).
"""

import math

from sintetizador import (amostras, corda, curva, decaimento, emendar, envelope, esmagar, eco,
                          ganho, misturar, nota, oscilador, passa_alta, passa_baixa, passa_banda,
                          ruido, saturar, silencio, tom, vezes)


def _env(s, **kw):
    return vezes(s, envelope(len(s), **kw))


def _dec(s, meia_vida):
    return vezes(s, decaimento(len(s), meia_vida))


def _pluck(n, dur=0.35, brilho=0.6, semente=3):
    return _env(corda(nota(n) if isinstance(n, str) else n, dur, brilho, semente), ataque=0.001,
                soltar=0.08)


def _arpejo(forma, notas, passo, dur_nota=None, duty=0.5, meia_vida=0.06):
    dur_nota = dur_nota or passo * 1.6
    faixas = []
    for i, n in enumerate(notas):
        s = tom(forma, nota(n), nota(n), dur_nota, duty=duty)
        faixas.append((_dec(_env(s, ataque=0.002, soltar=0.02), meia_vida), i * passo))
    return misturar(*faixas)


# =========================================================================== INTERFACE

def mover_a():
    return _dec(_env(tom("quadrada", 880, 880, 0.045, duty=0.25), soltar=0.01), 0.02)


def mover_b():  # toc de madeira
    clique = _dec(passa_banda(ruido(0.03, semente=4), 2500, 0.7), 0.004)
    corpo = _dec(tom("seno", 1100, 700, 0.05), 0.012)
    return misturar(ganho(clique, 0.6), corpo)


def mover_c():
    return _pluck(1320, 0.12, 0.8)


def confirmar_a():
    return _arpejo("quadrada", ["E5", "B5"], 0.06, duty=0.25, meia_vida=0.05)


def confirmar_b():
    return misturar(_pluck("G4", 0.5), (_pluck("D5", 0.5, semente=5), 0.07))


def confirmar_c():
    sino = [_dec(tom("seno", nota(n), nota(n), 0.5), 0.12) for n in ("C5", "E5", "G5")]
    sobe = _dec(tom("triangulo", 600, 1400, 0.08), 0.03)
    return misturar(ganho(sobe, 0.4), *[(ganho(s, 0.5), 0.04 + i * 0.03) for i, s in enumerate(sino)])


def voltar_a():
    return _arpejo("quadrada", ["B5", "E5"], 0.06, duty=0.25, meia_vida=0.05)


def voltar_b():
    return misturar(_pluck("D5", 0.4), (_pluck("G4", 0.45, semente=5), 0.07))


def voltar_c():
    return _env(tom("triangulo", 700, 330, 0.13), soltar=0.05)


def portao_trancado_a():
    pulso = _env(tom("quadrada", 110, 100, 0.09, duty=0.3), soltar=0.02)
    return misturar(pulso, (pulso, 0.13))


def portao_trancado_b():  # corrente e cadeado de metal
    batidas = []
    for i, t in enumerate((0.0, 0.05, 0.09, 0.16)):
        tilin = _dec(passa_banda(ruido(0.12, semente=10 + i), 2600 + 400 * i, 0.85), 0.02)
        batidas.append((ganho(tilin, 0.7 - i * 0.1), t))
    baque = _dec(passa_baixa(ruido(0.2, semente=7), 180), 0.04)
    return misturar(ganho(baque, 1.4), *batidas)


def portao_trancado_c():
    cliques = [(_dec(passa_alta(ruido(0.02, semente=20 + i), 3000), 0.003), i * 0.045)
               for i in range(3)]
    bonk = _dec(tom("triangulo", 180, 120, 0.25), 0.07)
    return misturar(*cliques, (bonk, 0.15))


# ============================================================================ CURUPIRA

def pulo_a():
    return _env(tom("quadrada", 300, 750, 0.12, duty=0.5), soltar=0.04)


def pulo_b():  # sopro de vento subindo
    n = amostras(0.16)
    vento = _env(passa_banda(ruido(0.16, semente=2), curva(600, 2200, n, "exp"), 0.5),
                 ataque=0.02, soltar=0.08)
    corpo = _env(tom("seno", 250, 520, 0.12), soltar=0.05)
    return misturar(ganho(vento, 1.2), ganho(corpo, 0.5))


def pulo_c():
    return _env(tom("triangulo", 220, 660, 0.15, vibrato=0.02, vel_vibrato=30), soltar=0.05)


def pouso_a():
    chiado = _dec(ruido(0.07, passo_hz=2500, semente=3), 0.015)
    grave = _dec(tom("quadrada", 90, 70, 0.06), 0.02)
    return misturar(ganho(chiado, 0.6), grave)


def pouso_b():  # pé na terra e folhas secas
    baque = _dec(passa_baixa(ruido(0.12, semente=5), 220), 0.03)
    folhas = _dec(passa_alta(ruido(0.15, semente=6), 3500), 0.04)
    return misturar(ganho(baque, 1.6), (ganho(folhas, 0.25), 0.01))


def pouso_c():
    return misturar(_dec(tom("seno", 150, 60, 0.09), 0.03),
                    ganho(_dec(passa_baixa(ruido(0.05, semente=8), 1200), 0.01), 0.4))


def dash_a():
    n = amostras(0.2)
    s = []
    base = ruido(0.2, semente=9)
    passos = curva(9000, 1200, n, "exp")
    valor, acc = 0.0, 1.0
    for i in range(n):  # ruído 8 bits com o passo caindo: "fsssh" que desce
        acc += passos[i] / 44100
        if acc >= 1:
            acc -= 1
            valor = base[i]
        s.append(valor)
    return _env(s, ataque=0.005, soltar=0.08)


def dash_b():  # rajada de vento com folhas
    n = amostras(0.24)
    vento = _env(passa_banda(ruido(0.24, semente=11), curva(3200, 700, n, "exp"), 0.55),
                 ataque=0.01, soltar=0.12)
    folhas = [(_dec(passa_alta(ruido(0.04, semente=30 + i), 4000), 0.008), 0.03 + i * 0.035)
              for i in range(5)]
    return misturar(ganho(vento, 1.3), *[(ganho(f, 0.35), t) for f, t in folhas])


def dash_c():
    varre = _env(tom("quadrada", 1200, 250, 0.16, duty=0.4), soltar=0.06)
    chiado = _env(passa_alta(ruido(0.16, semente=12), 2000), soltar=0.08)
    return misturar(ganho(varre, 0.5), ganho(chiado, 0.5))


def golpe_recebido_a():
    tom_cai = _env(tom("quadrada", 600, 140, 0.2, duty=0.5), soltar=0.05)
    chiado = _dec(ruido(0.1, passo_hz=4000, semente=13), 0.03)
    return misturar(ganho(tom_cai, 0.7), chiado)


def golpe_recebido_b():  # pancada abafada + "ai"
    baque = _dec(passa_baixa(ruido(0.2, semente=14), 400), 0.05)
    ai = _env(tom("seno", 520, 260, 0.18, vibrato=0.03, vel_vibrato=18), ataque=0.01, soltar=0.06)
    return misturar(ganho(baque, 1.5), (ganho(ai, 0.6), 0.02))


def golpe_recebido_c():
    return esmagar(_env(tom("serra", 420, 100, 0.22), soltar=0.06), bits=4, reducao=3)


def derrota_a():
    return misturar(_arpejo("quadrada", ["C5", "G4", "E4", "C4"], 0.14, dur_nota=0.2, duty=0.5,
                            meia_vida=0.12),
                    (_env(tom("quadrada", nota("C4"), nota("C3"), 0.5, duty=0.5), soltar=0.3), 0.56))


def derrota_b():  # violão descendo e um suspiro
    notas = ["E4", "C4", "A3", "E3"]
    faixas = [(_pluck(n, 0.9, 0.5, semente=40 + i), i * 0.22) for i, n in enumerate(notas)]
    suspiro = _env(passa_banda(ruido(0.6, semente=15), curva(1400, 500, amostras(0.6), "exp"), 0.5),
                   ataque=0.1, soltar=0.3)
    return misturar(*faixas, (ganho(suspiro, 0.5), 0.75))


def derrota_c():
    return _env(tom("triangulo", 600, 90, 0.9, vibrato=0.04, vel_vibrato=7), ataque=0.01,
                soltar=0.3)


def onca_acende_a():
    sobe = _arpejo("quadrada", ["C5", "E5", "G5", "C6", "E6"], 0.045, duty=0.25, meia_vida=0.08)
    brilho = _dec(ruido(0.25, passo_hz=9000, semente=16), 0.06)
    return misturar(sobe, (ganho(brilho, 0.25), 0.18))


def onca_acende_b():  # rosnado de onça + brilho subindo
    n = amostras(0.7)
    serra = oscilador("serra", [70 + 8 * ((i // 1800) % 2) for i in range(n)])
    rosnado = passa_baixa(vezes(serra, [0.6 + 0.4 * abs(x) for x in ruido(0.7, passo_hz=35,
                                                                       semente=17)]), 500)
    rosnado = _env(saturar(rosnado, 2.5), ataque=0.05, soltar=0.25)
    brilho = _env(passa_banda(ruido(0.5, semente=18), curva(1500, 6000, amostras(0.5), "exp"), 0.7),
                  ataque=0.2, soltar=0.15)
    return misturar(ganho(rosnado, 1.2), (ganho(brilho, 0.35), 0.15))


def onca_acende_c():
    sobe = _env(tom("seno", 300, 1200, 0.3), soltar=0.05)
    sino = [_dec(tom("triangulo", nota(n), nota(n), 0.7), 0.18) for n in ("C5", "G5", "C6")]
    return misturar(ganho(sobe, 0.5), *[(ganho(s, 0.45), 0.28) for s in sino])


# ====================================================================== ATAQUES DO CURUPIRA
# Os básicos saem várias vezes por segundo: curtos e macios, para não cansar o ouvido.

def tiro_folha_a():
    return _dec(_env(tom("quadrada", 1400, 700, 0.06, duty=0.125), soltar=0.02), 0.02)


def tiro_folha_b():  # folha cortando o ar: "fwip" curto
    n = amostras(0.08)
    sopro = _env(passa_banda(ruido(0.08, semente=50), curva(5000, 1800, n, "exp"), 0.6),
                 ataque=0.004, soltar=0.05)
    estalo = _dec(passa_alta(ruido(0.015, semente=51), 3000), 0.003)
    return misturar(sopro, ganho(estalo, 0.4))


def tiro_folha_c():
    n = amostras(0.07)
    assobio = _env(tom("seno", 2200, 1300, 0.07), soltar=0.03)
    sopro = _env(passa_alta(ruido(0.07, semente=52), 4000), soltar=0.04)
    return misturar(ganho(assobio, 0.6), ganho(sopro, 0.35))


def tiro_fogo_a():
    grave = _env(tom("quadrada", 300, 120, 0.2, duty=0.5), soltar=0.08)
    chiado = _dec(ruido(0.25, passo_hz=3000, semente=53), 0.08)
    return misturar(ganho(grave, 0.6), chiado)


def tiro_fogo_b():  # labareda: "fuuum" de fogo acendendo
    n = amostras(0.35)
    chama = _env(passa_banda(ruido(0.35, semente=54), curva(400, 1600, n, "exp"), 0.4),
                 ataque=0.03, soltar=0.2)
    estalos = [(_dec(passa_alta(ruido(0.01, semente=60 + i), 2500), 0.002), 0.05 + i * 0.06)
               for i in range(4)]
    return misturar(ganho(chama, 1.2), *[(ganho(e, 0.5), t) for e, t in estalos])


def tiro_fogo_c():
    sobe = _env(tom("serra", 120, 260, 0.25), ataque=0.02, soltar=0.12)
    return misturar(ganho(passa_baixa(sobe, 900), 0.7),
                    ganho(_env(passa_banda(ruido(0.25, semente=55), 1200, 0.3), soltar=0.15), 0.6))


def explosao_fogo_a():
    return _dec(ruido(0.45, passo_hz=1500, semente=56), 0.1)


def explosao_fogo_b():  # estouro abafado com brasa estalando depois
    estouro = _dec(passa_baixa(ruido(0.5, semente=57), 700), 0.09)
    brasa = [(_dec(passa_alta(ruido(0.008, semente=70 + i), 3000), 0.002), 0.08 + i * 0.05)
             for i in range(6)]
    return misturar(ganho(estouro, 1.5), *[(ganho(b, 0.4), t) for b, t in brasa])


def explosao_fogo_c():
    grave = _dec(tom("seno", 160, 45, 0.4), 0.1)
    return misturar(grave, ganho(_dec(passa_baixa(ruido(0.4, semente=58), 2000), 0.06), 0.8))


def tiro_feitico_a():
    return _arpejo("quadrada", ["E6", "B6"], 0.025, dur_nota=0.05, duty=0.25, meia_vida=0.02)


def tiro_feitico_b():  # brilho mágico: sininhos rápidos e um sopro
    sinos = [(_dec(tom("seno", nota(n), nota(n), 0.15), 0.03), i * 0.02)
             for i, n in enumerate(("G6", "D7", "B6"))]
    sopro = _env(passa_banda(ruido(0.1, semente=59), 3500, 0.5), soltar=0.06)
    return misturar(*[(ganho(s, 0.5), t) for s, t in sinos], ganho(sopro, 0.3))


def tiro_feitico_c():
    return _env(tom("triangulo", 900, 1800, 0.08, vibrato=0.05, vel_vibrato=40), soltar=0.04)


def tiro_bolha_a():
    return _env(tom("quadrada", 200, 600, 0.12, duty=0.5), soltar=0.05)


def tiro_bolha_b():  # "blup": bolha de água saindo
    blup = _env(tom("seno", 280, 900, 0.1, curva_freq="quad"), ataque=0.005, soltar=0.04)
    agua = _env(passa_banda(ruido(0.12, semente=61), 1200, 0.5), soltar=0.08)
    return misturar(blup, ganho(agua, 0.25))


def tiro_bolha_c():
    blups = [(_env(tom("seno", 300 + 150 * i, 800 + 200 * i, 0.06, curva_freq="quad"), soltar=0.03),
              i * 0.05) for i in range(2)]
    return misturar(*blups)


def especial_onca_a():
    rugido = esmagar(_env(tom("serra", 140, 70, 0.6, vibrato=0.08, vel_vibrato=25),
                          ataque=0.02, soltar=0.25), bits=4, reducao=4)
    return misturar(rugido, (_arpejo("quadrada", ["C5", "G5", "C6"], 0.04, duty=0.25), 0.0))


def especial_onca_b():  # rugido de onça
    n = amostras(0.9)
    serra = oscilador("serra", [95 + 20 * math.sin(i / 2200) for i in range(n)])
    aspero = [0.5 + 0.5 * abs(x) for x in ruido(0.9, passo_hz=60, semente=62)]
    rugido = passa_baixa(vezes(serra, aspero), 900)
    rugido = _env(saturar(rugido, 3.0), ataque=0.06, queda=0.3, sustentar=0.7, soltar=0.35)
    ar = _env(passa_banda(ruido(0.9, semente=63), 700, 0.3), ataque=0.06, soltar=0.4)
    return misturar(ganho(rugido, 1.2), ganho(ar, 0.4))


def especial_onca_c():
    rugido = _env(passa_baixa(tom("serra", 110, 75, 0.7), 1200), ataque=0.03, soltar=0.3)
    brilho = _env(tom("seno", 400, 1600, 0.4), soltar=0.1)
    return misturar(rugido, ganho(brilho, 0.35))


def especial_canhao_a():
    n = amostras(1.5)
    ruido8 = ruido(1.5, passo_hz=2500, semente=64)
    zumbido = oscilador("quadrada", [90 + 10 * math.sin(i / 1500) for i in range(n)], duty=0.3)
    return _env(misturar(ganho(ruido8, 0.6), ganho(zumbido, 0.4)), ataque=0.05, soltar=0.2)


def especial_canhao_b():  # lança-chamas: rugido de fogo contínuo por 1,5 s
    n = amostras(1.5)
    base = ruido(1.5, semente=65)
    corte = [700 + 300 * math.sin(i / 3000) for i in range(n)]
    fogo = _env(passa_banda(base, corte, 0.35), ataque=0.08, soltar=0.25)
    grave = _env(passa_baixa(ruido(1.5, semente=66), 180), ataque=0.08, soltar=0.25)
    estalos = [(_dec(passa_alta(ruido(0.01, semente=80 + i), 2500), 0.002), 0.1 + i * 0.11)
               for i in range(12)]
    return misturar(ganho(fogo, 1.1), ganho(grave, 0.9), *[(ganho(e, 0.35), t) for e, t in estalos])


def especial_canhao_c():
    n = amostras(1.5)
    tom_ = oscilador("serra", [70 + 6 * math.sin(i / 900) for i in range(n)])
    return _env(misturar(ganho(passa_baixa(tom_, 600), 0.7),
                         ganho(passa_banda(ruido(1.5, semente=67), 1500, 0.4), 0.6)),
                ataque=0.05, soltar=0.2)


def especial_pocao_a():
    jogar = _env(tom("quadrada", 400, 900, 0.1, duty=0.25), soltar=0.03)
    quebra = _dec(ruido(0.3, passo_hz=7000, semente=68), 0.05)
    return misturar(jogar, (quebra, 0.12))


def especial_pocao_b():  # frasco girando, vidro quebrando e o veneno borbulhando
    giro = _env(passa_banda(ruido(0.15, semente=69), curva(1500, 3000, amostras(0.15), "exp"), 0.6),
                soltar=0.08)
    cacos = [(_dec(tom("seno", f, f, 0.15), 0.025), 0.18 + i * 0.012)
             for i, f in enumerate((3200, 4100, 5300, 2700, 4700))]
    estilhaco = _dec(passa_alta(ruido(0.2, semente=70), 3500), 0.03)
    bolhas = [(_env(tom("seno", 250 + 40 * i, 500 + 60 * i, 0.05, curva_freq="quad"), soltar=0.02),
               0.3 + i * 0.07) for i in range(5)]
    return misturar(ganho(giro, 0.5), *[(ganho(c, 0.3), t) for c, t in cacos],
                    (ganho(estilhaco, 0.8), 0.18), *[(ganho(b, 0.35), t) for b, t in bolhas])


def especial_pocao_c():
    quebra = _dec(passa_alta(ruido(0.25, semente=71), 2500), 0.04)
    gosma = _env(tom("triangulo", 300, 120, 0.35, vibrato=0.1, vel_vibrato=12), soltar=0.15)
    return misturar((quebra, 0.0), (ganho(gosma, 0.6), 0.05))


def especial_bolha_a():
    return _env(tom("quadrada", 80, 300, 0.4, duty=0.5, vibrato=0.05, vel_vibrato=10), soltar=0.15)


def especial_bolha_b():  # bolha grande e funda: "bloooom" grave com água
    corpo = _env(tom("seno", 90, 260, 0.5, curva_freq="quad", vibrato=0.04, vel_vibrato=8),
                 ataque=0.02, soltar=0.2)
    agua = _env(passa_baixa(ruido(0.6, semente=72), 600), ataque=0.05, soltar=0.3)
    bolhinhas = [(_env(tom("seno", 500 + 90 * i, 1100 + 120 * i, 0.04, curva_freq="quad"),
                       soltar=0.02), 0.15 + i * 0.06) for i in range(5)]
    return misturar(corpo, ganho(agua, 0.5), *[(ganho(b, 0.25), t) for b, t in bolhinhas])


def especial_bolha_c():
    return misturar(_env(tom("seno", 70, 200, 0.5, curva_freq="quad"), soltar=0.2),
                    ganho(_env(tom("triangulo", 140, 400, 0.5, curva_freq="quad"), soltar=0.2), 0.4))


# ======================================================================== CHEFES (comuns)

def _tinks(inicio, n=3, f=3200, semente=90):
    """Pedacinho de metal quicando no chão: batidas cada vez mais fracas e mais próximas."""
    faixas, t_, gap = [], inicio, 0.16
    for i in range(n):
        s = _dec(misturar(tom("seno", f, f, 0.12), ganho(tom("seno", f * 2.7, f * 2.7, 0.12), 0.4)), 0.03)
        faixas.append((ganho(s, 0.6 * (0.7 ** i)), t_))
        t_ += gap
        gap *= 0.65
    return faixas


def chefe_acerto_a():
    return _dec(ruido(0.05, passo_hz=6000, semente=91), 0.012)


def chefe_acerto_b():  # tapa abafado
    corpo = _dec(tom("seno", 160, 90, 0.07), 0.02)
    tapa = _dec(passa_baixa(ruido(0.06, semente=92), 1500), 0.01)
    return misturar(corpo, ganho(tapa, 0.7))


def chefe_acerto_c():  # tapa com um "tic" de metal (o chip)
    return misturar(_dec(tom("seno", 140, 90, 0.06), 0.02),
                    ganho(_dec(tom("seno", 2600, 2600, 0.05), 0.01), 0.35))


def chefe_transicao_a():
    sobe = _arpejo("quadrada", ["C4", "E4", "G4", "C5", "E5", "G5", "C6"], 0.07, duty=0.5, meia_vida=0.1)
    return misturar(_dec(ruido(1.2, passo_hz=1200, semente=93), 0.3), (sobe, 0.1))


def chefe_transicao_b():  # estrondo, rosnado crescendo e um brilho subindo
    estrondo = _dec(passa_baixa(ruido(1.5, semente=94), 160), 0.35)
    n = amostras(1.8)
    rosnado = _env(passa_baixa(vezes(oscilador("serra", [60 + 10 * math.sin(i / 3000) for i in range(n)]),
                                     [0.6 + 0.4 * abs(x) for x in ruido(1.8, passo_hz=40, semente=95)]), 500),
                   ataque=0.5, soltar=0.4)
    brilho = _env(passa_banda(ruido(1.4, semente=96), curva(800, 5000, amostras(1.4), "exp"), 0.6),
                  ataque=0.8, soltar=0.2)
    return misturar(ganho(estrondo, 1.4), ganho(rosnado, 0.8), (ganho(brilho, 0.4), 0.4))


def chefe_transicao_c():  # som "ao contrário" crescendo até um baque
    n = amostras(1.2)
    cresce = vezes(passa_banda(ruido(1.2, semente=97), 1500, 0.3), curva(0, 1, n, "quad"))
    baque = _dec(tom("seno", 120, 40, 0.8), 0.18)
    return misturar(ganho(cresce, 0.8), (baque, 1.15))


def chefe_derrota_a():
    cai = _env(tom("quadrada", 600, 60, 0.8, duty=0.5), soltar=0.2)
    estouro = _dec(ruido(0.6, passo_hz=2000, semente=98), 0.15)
    plim = _arpejo("quadrada", ["C6", "G6"], 0.06, duty=0.25)
    return misturar(estouro, ganho(cai, 0.6), (plim, 0.9))


def chefe_derrota_b():  # pancada, chip estalando em curto e quicando no chão
    pancada = _dec(passa_baixa(ruido(0.6, semente=99), 300), 0.12)
    n = amostras(0.5)
    zumbido = oscilador("quadrada", [120 + 40 * (1 if (i // 900) % 2 else 0) for i in range(n)], duty=0.3)
    choque = _env(vezes(zumbido, [abs(x) for x in ruido(0.5, passo_hz=200, semente=100)]),
                  ataque=0.005, soltar=0.2)
    return misturar(ganho(pancada, 1.5), (ganho(passa_baixa(choque, 2500), 0.5), 0.05),
                    *_tinks(0.6, 4))


def chefe_derrota_c():  # máquina desligando e o chip caindo
    desliga = _env(passa_baixa(tom("serra", 400, 35, 1.0), 1500), soltar=0.3)
    return misturar(ganho(desliga, 0.8), *_tinks(0.85, 3, 2800, 101))


# ==================================================================== MULA SEM CABEÇA

def mula_aviso_bolas_a():
    return _env(ruido(0.8, passo_hz=500, semente=110), ataque=0.6, soltar=0.1)


def mula_aviso_bolas_b():  # fogo juntando na boca: chiado que cresce, com estalos
    n = amostras(0.8)
    fogo = vezes(passa_banda(ruido(0.8, semente=111), curva(300, 1400, n, "exp"), 0.4), curva(0.1, 1, n, "quad"))
    estalos = [(_dec(passa_alta(ruido(0.008, semente=120 + i), 2500), 0.002), 0.1 + i * 0.08)
               for i in range(8)]
    return misturar(fogo, *[(ganho(e, 0.3), t_) for e, t_ in estalos])


def mula_aviso_bolas_c():
    return _env(passa_baixa(tom("serra", 80, 220, 0.8), 1000), ataque=0.5, soltar=0.1)


def mula_cuspe_a():
    return _dec(misturar(tom("quadrada", 250, 90, 0.2), ruido(0.2, passo_hz=3000, semente=112)), 0.06)


def mula_cuspe_b():  # "fuóóm" curto: bola de fogo saindo da boca
    n = amostras(0.28)
    sopro = _env(passa_banda(ruido(0.28, semente=113), curva(1600, 350, n, "exp"), 0.45), ataque=0.01, soltar=0.15)
    return misturar(sopro, ganho(_dec(tom("seno", 130, 70, 0.15), 0.04), 0.6))


def mula_cuspe_c():
    return _env(passa_baixa(misturar(tom("serra", 180, 80, 0.22), ruido(0.22, semente=114)), 1200), soltar=0.1)


def _relincho(forma, semente, filtro=True):
    """Relincho: tom que sobe e desce com um tremido rápido (o 'iiiiihh' do cavalo)."""
    n = amostras(0.95)
    contorno = []
    for i in range(n):
        t_ = i / 44100
        base = 520 + 380 * math.sin(math.pi * min(t_ / 0.35, 1.0) * 0.5) - 260 * max(0.0, t_ - 0.35)
        tremido = 1 + 0.07 * math.sin(2 * math.pi * 16 * t_)
        contorno.append(base * tremido)
    s = oscilador(forma, contorno, duty=0.3)
    if filtro:
        s = misturar(passa_banda(s, 1100, 0.6), ganho(passa_banda(s, 2600, 0.6), 0.5),
                     ganho(passa_alta(ruido(0.95, semente=semente), 3000), 0.15))
    return _env(s, ataque=0.03, soltar=0.35)


def mula_relincho_a():
    return _relincho("quadrada", 115, filtro=False)


def mula_relincho_b():
    return _relincho("serra", 116)


def mula_relincho_c():
    return _relincho("triangulo", 117)


def mula_pisada_a():
    return misturar(_dec(tom("quadrada", 80, 40, 0.3), 0.08), _dec(ruido(0.5, passo_hz=1500, semente=118), 0.15))


def mula_pisada_b():  # patas batendo forte e a onda de fogo correndo
    pisao = _dec(passa_baixa(ruido(0.4, semente=119), 150), 0.08)
    corpo = _dec(tom("seno", 75, 45, 0.3), 0.08)
    n = amostras(0.7)
    onda = _env(passa_banda(ruido(0.7, semente=121), curva(500, 1500, n, "exp"), 0.4), ataque=0.05, soltar=0.35)
    return misturar(ganho(pisao, 1.2), corpo, (ganho(onda, 0.7), 0.05))


def mula_pisada_c():
    return misturar(_dec(tom("seno", 90, 40, 0.4), 0.1),
                    (ganho(_env(passa_banda(ruido(0.5, semente=122), 900, 0.3), soltar=0.3), 0.5), 0.05))


def _raspada(semente, inicio):
    n = amostras(0.22)
    grao = [abs(x) for x in ruido(0.22, passo_hz=90, semente=semente + 1)]
    s = vezes(passa_banda(ruido(0.22, semente=semente), 1600, 0.4), grao)
    return (_env(s, ataque=0.02, soltar=0.08), inicio)


def mula_raspar_a():
    return misturar((_dec(ruido(0.15, passo_hz=2500, semente=123), 0.05), 0.0),
                    (_dec(ruido(0.15, passo_hz=2500, semente=124), 0.05), 0.35))


def mula_raspar_b():  # casco raspando a terra duas vezes, jogando terra
    terra = [(ganho(_dec(passa_alta(ruido(0.03, semente=130 + i), 2500), 0.01), 0.3), 0.15 + 0.35 * (i // 3) + 0.03 * (i % 3))
             for i in range(6)]
    return misturar(_raspada(125, 0.0), _raspada(127, 0.35), *terra)


def mula_raspar_c():
    return misturar(_raspada(128, 0.0), _raspada(129, 0.35),
                    (_dec(tom("seno", 120, 80, 0.08), 0.02), 0.0), (_dec(tom("seno", 120, 80, 0.08), 0.02), 0.35))


def _galope(batida, passo=0.4, vezes_=3):
    faixas = []
    for k in range(vezes_):
        for j, dt in enumerate((0.0, 0.09, 0.2)):
            faixas.append((ganho(batida(k * 3 + j), 0.8 if j == 2 else 0.6), k * passo + dt))
    return misturar(*faixas)


def mula_galope_a():
    return _galope(lambda s: _dec(misturar(tom("quadrada", 110, 70, 0.06), ruido(0.06, passo_hz=3000, semente=s)), 0.02))


def mula_galope_b():  # cascos na terra: "ta-ra-tam" três vezes
    return _galope(lambda s: misturar(_dec(tom("seno", 140, 90, 0.08), 0.025),
                                       ganho(_dec(passa_banda(ruido(0.06, semente=140 + s), 900, 0.4), 0.012), 0.6)))


def mula_galope_c():
    return _galope(lambda s: misturar(_dec(tom("seno", 220, 160, 0.05), 0.012),
                                       ganho(_dec(passa_alta(ruido(0.04, semente=150 + s), 2000), 0.006), 0.5)),
                   passo=0.36)


def mula_batida_a():
    return _dec(misturar(tom("quadrada", 120, 40, 0.5), ruido(0.6, passo_hz=1200, semente=160)), 0.12)


def mula_batida_b():  # bate na parede: baque fundo, madeira estalando e pedrinhas
    baque = _dec(passa_baixa(ruido(0.6, semente=161), 200), 0.1)
    corpo = _dec(tom("seno", 70, 40, 0.5), 0.12)
    estalo = _dec(passa_banda(ruido(0.1, semente=162), 1800, 0.5), 0.02)
    pedras = [(ganho(_dec(passa_alta(ruido(0.02, semente=170 + i), 2000), 0.006), 0.3), 0.08 + i * 0.06)
              for i in range(6)]
    return misturar(ganho(baque, 1.3), corpo, ganho(estalo, 0.6), *pedras)


def mula_batida_c():
    return misturar(_dec(tom("seno", 90, 35, 0.6), 0.15), ganho(_dec(passa_baixa(ruido(0.4, semente=163), 800), 0.06), 0.8))


def mula_meteoro_sobe_a():
    return _env(tom("quadrada", 150, 900, 0.45, duty=0.4), soltar=0.15)


def mula_meteoro_sobe_b():  # pedra em brasa subindo, assobiando
    n = amostras(0.55)
    fogo = _env(passa_banda(ruido(0.55, semente=164), curva(400, 2400, n, "exp"), 0.5), ataque=0.02, soltar=0.3)
    assobio = _env(tom("seno", 500, 1500, 0.55), ataque=0.05, soltar=0.3)
    return misturar(fogo, ganho(assobio, 0.25))


def mula_meteoro_sobe_c():
    return _env(passa_baixa(tom("serra", 100, 400, 0.5), 1500), soltar=0.2)


def mula_meteoro_cai_a():
    return _dec(ruido(0.6, passo_hz=1000, semente=165), 0.14)


def mula_meteoro_cai_b():  # pedra estourando no chão
    estouro = _dec(passa_baixa(ruido(0.8, semente=166), 500), 0.13)
    corpo = _dec(tom("seno", 80, 35, 0.6), 0.14)
    cascalho = [(ganho(_dec(passa_banda(ruido(0.03, semente=180 + i), 2200, 0.4), 0.008), 0.35), 0.06 + i * 0.045)
                for i in range(8)]
    return misturar(ganho(estouro, 1.4), corpo, *cascalho)


def mula_meteoro_cai_c():
    return misturar(_dec(tom("seno", 100, 30, 0.7), 0.15), ganho(_dec(ruido(0.5, passo_hz=4000, semente=167), 0.08), 0.6))


# ============================================================================== CUCA

def _brilho_magico(dur, semente, notas=("E6", "G#6", "B6", "E7"), passo=0.07):
    return misturar(*[(ganho(_dec(tom("seno", nota(n), nota(n), 0.3), 0.06), 0.4), i * passo)
                      for i, n in enumerate(notas)],
                    ganho(_env(passa_banda(ruido(dur, semente=semente), 5000, 0.6), ataque=dur * 0.6, soltar=dur * 0.3), 0.3))


def cuca_aviso_feitico_a():
    return _arpejo("quadrada", ["E5", "G5", "B5", "E6", "G6"], 0.12, duty=0.25, meia_vida=0.1)


def cuca_aviso_feitico_b():  # garra erguida juntando magia: sininhos subindo e um zumbido grave
    zumbido = _env(passa_baixa(tom("serra", 90, 110, 0.8, vibrato=0.03, vel_vibrato=7), 500), ataque=0.4, soltar=0.15)
    return misturar(ganho(zumbido, 0.6), _brilho_magico(0.8, 200, passo=0.14))


def cuca_aviso_feitico_c():
    return _env(tom("seno", 300, 900, 0.8, vibrato=0.06, vel_vibrato=9), ataque=0.3, soltar=0.15)


def cuca_feitico_a():
    return _dec(_env(tom("quadrada", 1200, 300, 0.25, duty=0.25), soltar=0.08), 0.08)


def cuca_feitico_b():  # três feitiços saindo: "fuíí" mágico
    n = amostras(0.4)
    sopro = _env(passa_banda(ruido(0.4, semente=201), curva(3000, 700, n, "exp"), 0.5), soltar=0.2)
    return misturar(sopro, _brilho_magico(0.3, 202, ("B6", "G#6", "E6"), 0.04))


def cuca_feitico_c():
    return misturar(*[(_env(tom("triangulo", 1500 - i * 200, 500, 0.25), soltar=0.1), i * 0.05) for i in range(3)])


def cuca_aviso_pocao_a():
    return misturar(*[(_env(tom("quadrada", 300 + 60 * i, 500 + 60 * i, 0.05, curva_freq="quad", duty=0.5), soltar=0.02), i * 0.1)
                      for i in range(7)])


def _bolhas(n, inicio, semente, base=250):
    return [(_env(tom("seno", base + 40 * (k % 4), base * 2.2 + 50 * (k % 3), 0.05, curva_freq="quad"), soltar=0.02),
             inicio + k * 0.085 + 0.02 * ((k * 7 + semente) % 3)) for k in range(n)]


def cuca_aviso_pocao_b():  # frasco borbulhando e vidro tilintando
    tilin = [(ganho(_dec(tom("seno", f, f, 0.1), 0.02), 0.25), t_) for f, t_ in ((3400, 0.1), (4100, 0.35), (3700, 0.6))]
    return misturar(*[(ganho(s, 0.5), t_) for s, t_ in _bolhas(9, 0.0, 1)], *tilin)


def cuca_aviso_pocao_c():
    return _env(tom("seno", 150, 300, 0.8, vibrato=0.15, vel_vibrato=14), ataque=0.1, soltar=0.15)


def cuca_pocao_a():
    return _env(tom("quadrada", 300, 800, 0.2, duty=0.25), soltar=0.05)


def cuca_pocao_b():  # frasco girando no ar
    n = amostras(0.35)
    giro = vezes(passa_banda(ruido(0.35, semente=203), 2500, 0.6), [0.5 + 0.5 * math.sin(i / 600) ** 2 for i in range(n)])
    return _env(giro, ataque=0.02, soltar=0.15)


def cuca_pocao_c():
    return misturar(_env(passa_banda(ruido(0.3, semente=204), 1800, 0.4), soltar=0.15),
                    ganho(_dec(tom("seno", 3800, 3800, 0.1), 0.02), 0.3))


def cuca_aviso_bote_a():
    return _env(ruido(0.8, passo_hz=7000, semente=205), ataque=0.2, soltar=0.2)


def cuca_aviso_bote_b():  # jacaré abrindo a boca: sibilo e um rosnado grave
    sibilo = _env(passa_alta(ruido(0.8, semente=206), 3500), ataque=0.15, soltar=0.25)
    n = amostras(0.8)
    rosnado = _env(passa_baixa(vezes(oscilador("serra", [55] * n), [0.5 + 0.5 * abs(x) for x in ruido(0.8, passo_hz=30, semente=207)]), 300),
                   ataque=0.2, soltar=0.3)
    return misturar(ganho(sibilo, 0.7), rosnado)


def cuca_aviso_bote_c():
    return _env(passa_banda(ruido(0.8, semente=208), 2500, 0.3), ataque=0.3, soltar=0.2)


def cuca_bote_a():
    return misturar(_env(ruido(0.5, passo_hz=1500, semente=209), soltar=0.2),
                    *[(_dec(tom("quadrada", 200, 200, 0.05), 0.015), 0.3 + k * 0.12) for k in range(2)])


def cuca_bote_b():  # desliza de barriga e abocanha: "nhac nhac"
    n = amostras(0.6)
    desliza = _env(passa_banda(ruido(0.6, semente=210), curva(700, 400, n), 0.3), ataque=0.03, soltar=0.25)
    nhac = [(misturar(_dec(passa_banda(ruido(0.05, semente=211 + k), 1500, 0.6), 0.008), _dec(tom("seno", 180, 120, 0.06), 0.015)),
             0.3 + k * 0.14) for k in range(2)]
    return misturar(ganho(desliza, 0.8), *[(ganho(s, 0.9), t_) for s, t_ in nhac])


def cuca_bote_c():
    return misturar(_env(passa_baixa(ruido(0.6, semente=212), 600), soltar=0.25),
                    *[(_dec(passa_alta(ruido(0.03, semente=213 + k), 2000), 0.006), 0.32 + k * 0.13) for k in range(2)])


def cuca_aviso_ninar_a():
    return misturar(*[(_dec(ruido(0.02, passo_hz=8000, semente=214 + k), 0.004), k * 0.09) for k in range(8)])


def cuca_aviso_ninar_b():  # dando corda na caixinha: catraca de metal
    cliques = [(ganho(misturar(_dec(passa_alta(ruido(0.015, semente=215 + k), 3000), 0.003),
                               _dec(tom("seno", 2800, 2800, 0.03), 0.006)), 0.8), k * 0.1) for k in range(8)]
    return misturar(*cliques)


def cuca_aviso_ninar_c():
    return misturar(*[(_dec(tom("triangulo", 1800, 1800, 0.03), 0.006), k * 0.1) for k in range(8)])


def _nota_caixinha(f, desafino=0.0, semente=0):
    f *= 1 + desafino
    s = misturar(_dec(tom("seno", f, f, 1.0), 0.25), ganho(_dec(tom("seno", f * 2, f * 2, 0.6), 0.1), 0.35),
                 ganho(_dec(tom("seno", f * 3.01, f * 3.01, 0.4), 0.06), 0.15))
    return s


def cuca_nota_grave_a():
    return _dec(_env(tom("quadrada", nota("A3"), nota("A3"), 0.5, duty=0.5), soltar=0.1), 0.2)


def cuca_nota_grave_b():  # caixinha um pouco desafinada, grave
    return _nota_caixinha(nota("A4"), -0.012)


def cuca_nota_grave_c():
    return misturar(_nota_caixinha(nota("A3")), ganho(_env(tom("seno", nota("A2"), nota("A2"), 0.6), soltar=0.3), 0.4))


def cuca_nota_aguda_a():
    return _dec(_env(tom("quadrada", nota("E5"), nota("E5"), 0.5, duty=0.25), soltar=0.1), 0.2)


def cuca_nota_aguda_b():
    return _nota_caixinha(nota("E6"), 0.012)


def cuca_nota_aguda_c():
    return _nota_caixinha(nota("E6"))


# Canção de ninar: "Nana neném, que a Cuca vem pegar" (sol mi fá sol | sol sol lá sol fá mi ré).
# Uma nota por som, com o nome da nota (cuca_nota_d5 ... cuca_nota_a5). O ataque da Cuca escolhe
# o som pela nota da melodia (melodia_ninar no cuca_data.gd).
NOTAS_NINAR = ["D5", "E5", "F5", "G5", "A5"]


def _nota_ninar_a(n):  # a mesma caixinha velha das notas antigas, desafinada igual em todas
    return _nota_caixinha(nota(n), -0.012)


def _nota_ninar_b(n):  # caixinha afinada
    return _nota_caixinha(nota(n))


def _nota_ninar_c(n):  # caixinha com um grave por baixo, uma oitava abaixo
    f = nota(n) / 2
    return misturar(_nota_caixinha(nota(n)), ganho(_env(tom("seno", f, f, 0.6), soltar=0.3), 0.3))


# ============================================================================== BOTO

def boto_aviso_jato_a():
    return _env(tom("quadrada", 200, 600, 0.8, duty=0.5, vibrato=0.1, vel_vibrato=20), ataque=0.1, soltar=0.1)


def boto_aviso_jato_b():  # água gorgolejando no bico, crescendo
    gorgolejo = [(_env(tom("seno", 300 + 30 * (k % 5), 700 + 50 * (k % 4), 0.04, curva_freq="quad"), soltar=0.02),
                  k * 0.05) for k in range(16)]
    n = amostras(0.85)
    agua = vezes(passa_banda(ruido(0.85, semente=220), 1100, 0.4), curva(0.1, 1, n, "quad"))
    return misturar(*[(ganho(s, 0.35 + 0.04 * i), t_) for i, (s, t_) in enumerate(gorgolejo)], ganho(agua, 0.6))


def boto_aviso_jato_c():
    return _env(passa_banda(ruido(0.8, semente=221), curva(500, 2000, amostras(0.8), "exp"), 0.5), ataque=0.5, soltar=0.1)


def boto_jato_a():
    return _env(ruido(1.0, passo_hz=5000, semente=222), ataque=0.02, soltar=0.3)


def boto_jato_b():  # jato de mangueira forte
    n = amostras(1.0)
    jato = passa_banda(ruido(1.0, semente=223), [1600 + 200 * math.sin(i / 2000) for i in range(n)], 0.3)
    grave = passa_baixa(ruido(1.0, semente=224), 300)
    return _env(misturar(jato, ganho(grave, 0.6)), ataque=0.03, soltar=0.35)


def boto_jato_c():
    return _env(misturar(passa_alta(ruido(1.0, semente=225), 2500), ganho(tom("seno", 180, 160, 1.0), 0.3)), ataque=0.03, soltar=0.3)


def boto_beijo_a():
    return _arpejo("quadrada", ["C6", "E6"], 0.04, duty=0.25, meia_vida=0.04)


def boto_beijo_b():  # "smack" de beijo e um brilhinho
    estalo = _dec(passa_banda(ruido(0.04, semente=226), 2000, 0.6), 0.006)
    chupa = _env(tom("seno", 900, 1400, 0.05), soltar=0.02)
    return misturar(ganho(chupa, 0.5), (estalo, 0.04), (ganho(_dec(tom("seno", 2637, 2637, 0.3), 0.06), 0.3), 0.07))


def boto_beijo_c():
    return misturar(_env(tom("seno", 700, 1500, 0.08, curva_freq="quad"), soltar=0.03),
                    (ganho(_dec(tom("triangulo", 2093, 2093, 0.25), 0.05), 0.4), 0.06))


def boto_aviso_chapeu_a():
    return _env(tom("quadrada", 400, 420, 0.6, duty=0.25, vibrato=0.04, vel_vibrato=25), soltar=0.1)


def boto_aviso_chapeu_b():  # tira o chapéu (pano) e segura tremendo
    tira = _env(passa_banda(ruido(0.2, semente=227), 1800, 0.5), ataque=0.03, soltar=0.1)
    n = amostras(0.5)
    treme = vezes(passa_banda(ruido(0.5, semente=228), 1200, 0.5), [0.3 + 0.7 * abs(math.sin(i / 400)) for i in range(n)])
    return misturar(tira, (ganho(_env(treme, ataque=0.05, soltar=0.1), 0.5), 0.2))


def boto_aviso_chapeu_c():
    return misturar(_env(passa_banda(ruido(0.2, semente=229), 1500, 0.4), soltar=0.1),
                    (_env(tom("seno", 300, 500, 0.4), ataque=0.2, soltar=0.1), 0.2))


def boto_chapeu_a():
    n = amostras(0.9)
    return _env(oscilador("quadrada", [500 + 200 * math.sin(i / 700) for i in range(n)], duty=0.25), soltar=0.2)


def boto_chapeu_b():  # chapéu girando no ar: "vuvuvuvu"
    n = amostras(0.9)
    giro = vezes(passa_banda(ruido(0.9, semente=230), 1400, 0.5), [0.2 + 0.8 * abs(math.sin(math.pi * 9 * i / 44100)) for i in range(n)])
    return _env(giro, ataque=0.03, soltar=0.25)


def boto_chapeu_c():
    n = amostras(0.9)
    return _env(passa_baixa(oscilador("serra", [180 + 60 * abs(math.sin(math.pi * 9 * i / 44100)) for i in range(n)]), 1200),
                ataque=0.03, soltar=0.25)


def _splash(dur, semente, forca=1.0):
    estouro = _dec(passa_banda(ruido(dur, semente=semente), 1300, 0.3), dur * 0.25)
    gotas = [(ganho(_env(tom("seno", 900 + 150 * (k % 5), 1800 + 200 * (k % 3), 0.03, curva_freq="quad"), soltar=0.015), 0.3),
              0.05 + k * dur / 10) for k in range(8)]
    return misturar(ganho(estouro, forca), *gotas)


def boto_mergulho_a():
    return _env(tom("quadrada", 600, 150, 0.5, duty=0.5), soltar=0.2)


def boto_mergulho_b():  # afunda: "glub" e bolhas
    glub = _env(tom("seno", 400, 120, 0.25, curva_freq="quad"), soltar=0.1)
    return misturar(glub, ganho(_splash(0.4, 231, 0.5), 0.6), *[(ganho(s, 0.35), t_) for s, t_ in _bolhas(6, 0.25, 2, 350)])


def boto_mergulho_c():
    return misturar(_env(tom("seno", 300, 90, 0.4), soltar=0.15), ganho(_env(passa_baixa(ruido(0.5, semente=232), 700), soltar=0.3), 0.6))


def boto_splash_a():
    return _dec(ruido(0.6, passo_hz=4000, semente=233), 0.12)


def boto_splash_b():  # sai da água num salto: splash grande
    return _splash(0.7, 234)


def boto_splash_c():
    return misturar(_dec(tom("seno", 150, 60, 0.4), 0.08), ganho(_dec(passa_alta(ruido(0.6, semente=235), 1500), 0.1), 0.9))


def boto_cauda_a():
    return misturar(_dec(ruido(0.1, passo_hz=6000, semente=236), 0.02), (_dec(ruido(0.1, passo_hz=6000, semente=237), 0.02), 0.25))


def boto_cauda_b():  # cauda batendo na água duas vezes, espirrando
    tapa = lambda s: misturar(_dec(passa_banda(ruido(0.12, semente=s), 1600, 0.4), 0.015), ganho(_dec(tom("seno", 200, 130, 0.08), 0.02), 0.5))
    return misturar(tapa(238), (tapa(239), 0.25), (ganho(_splash(0.4, 240, 0.4), 0.6), 0.3))


def boto_cauda_c():
    return misturar(_splash(0.3, 241), (_splash(0.3, 242), 0.25))


# ============================================================================ MÁQUINA

def maq_aviso_laser_a():
    bipes = []
    t_, gap = 0.0, 0.18
    while t_ < 0.95:
        bipes.append((_env(tom("quadrada", 1800, 1800, 0.04, duty=0.5), soltar=0.01), t_))
        t_ += gap
        gap = max(0.05, gap * 0.8)
    return misturar(*bipes)


def maq_aviso_laser_b():  # mira travando: bipes acelerando e um zumbido subindo
    zumbido = _env(tom("seno", 300, 1200, 1.0), ataque=0.2, soltar=0.05)
    return misturar(ganho(zumbido, 0.4), ganho(maq_aviso_laser_a(), 0.6))


def maq_aviso_laser_c():
    return _env(tom("serra", 200, 1600, 1.0, vibrato=0.02, vel_vibrato=30), ataque=0.3, soltar=0.05)


def maq_laser_a():
    return _env(tom("quadrada", 1400, 300, 0.4, duty=0.125), soltar=0.15)


def maq_laser_b():  # disparo de laser: "pííuu" com um chiado elétrico
    raio = _env(tom("serra", 2400, 600, 0.45), soltar=0.2)
    chiado = _env(passa_alta(ruido(0.45, semente=250), 4000), soltar=0.2)
    return misturar(passa_baixa(raio, 5000), ganho(chiado, 0.4))


def maq_laser_c():
    n = amostras(0.5)
    return _env(oscilador("quadrada", [900 + 300 * math.sin(i / 60) for i in range(n)], duty=0.3), soltar=0.2)


def maq_aviso_bombas_a():
    return misturar(*[(_env(tom("quadrada", f, f, 0.2, duty=0.5), soltar=0.02), k * 0.22)
                      for k, f in enumerate((880, 660, 880, 660))])


def maq_aviso_bombas_b():  # sirene de alarme e o alçapão destravando
    n = amostras(0.9)
    sirene = _env(oscilador("triangulo", [700 + 250 * math.sin(2 * math.pi * 2.2 * i / 44100) for i in range(n)]), soltar=0.1)
    trava = _dec(passa_banda(ruido(0.1, semente=251), 2500, 0.6), 0.02)
    return misturar(ganho(sirene, 0.7), (trava, 0.75))


def maq_aviso_bombas_c():
    return misturar(*[(_env(tom("seno", 1000, 1000, 0.12), soltar=0.03), k * 0.18) for k in range(5)])


def maq_bomba_cai_a():
    return _env(tom("quadrada", 1600, 500, 0.5, duty=0.5), soltar=0.1)


def maq_bomba_cai_b():  # alçapão abrindo (metal) e a bomba assobiando
    clank = misturar(_dec(tom("seno", 420, 420, 0.3), 0.06), ganho(_dec(tom("seno", 1130, 1130, 0.3), 0.04), 0.5),
                     ganho(_dec(passa_banda(ruido(0.05, semente=252), 3000, 0.5), 0.01), 0.6))
    assobio = _env(tom("seno", 1800, 800, 0.5), ataque=0.05, soltar=0.1)
    return misturar(clank, (ganho(assobio, 0.35), 0.08))


def maq_bomba_cai_c():
    return misturar(_dec(tom("triangulo", 500, 500, 0.2), 0.05), (_env(tom("seno", 1500, 700, 0.45), soltar=0.1), 0.05))


def maq_explosao_a():
    return _dec(ruido(0.8, passo_hz=1200, semente=253), 0.18)


def maq_explosao_b():  # explosão com estilhaços de metal
    estouro = _dec(passa_baixa(ruido(0.9, semente=254), 400), 0.15)
    corpo = _dec(tom("seno", 70, 30, 0.7), 0.15)
    metal = [(ganho(_dec(tom("seno", f, f, 0.15), 0.03), 0.15), 0.1 + k * 0.07) for k, f in enumerate((2300, 3100, 1900, 2700))]
    return misturar(ganho(estouro, 1.4), corpo, *metal)


def maq_explosao_c():
    return misturar(_dec(tom("seno", 90, 25, 0.9), 0.2), ganho(_dec(ruido(0.6, passo_hz=6000, semente=255), 0.1), 0.6))


def maq_aviso_pistoes_a():
    return _env(ruido(0.9, passo_hz=3000, semente=256), ataque=0.6, soltar=0.05)


def maq_aviso_pistoes_b():  # pressão hidráulica subindo
    n = amostras(0.9)
    chiado = vezes(passa_banda(ruido(0.9, semente=257), curva(1500, 4500, n, "exp"), 0.5), curva(0.2, 1, n, "quad"))
    motor = _env(passa_baixa(tom("serra", 70, 110, 0.9), 400), ataque=0.3, soltar=0.05)
    return misturar(chiado, ganho(motor, 0.6))


def maq_aviso_pistoes_c():
    return _env(tom("serra", 60, 240, 0.9), ataque=0.5, soltar=0.05)


def maq_placa_a():
    return _dec(misturar(tom("quadrada", 150, 60, 0.15), ruido(0.15, passo_hz=3000, semente=258)), 0.04)


def maq_placa_b():  # placa de metal saltando: "tchan" metálico
    clang = misturar(_dec(tom("seno", 330, 330, 0.4), 0.06), ganho(_dec(tom("seno", 870, 870, 0.4), 0.05), 0.5),
                     ganho(_dec(tom("seno", 1420, 1420, 0.3), 0.03), 0.3))
    pancada = _dec(passa_baixa(ruido(0.15, semente=259), 600), 0.03)
    return misturar(clang, ganho(pancada, 1.2))


def maq_placa_c():
    return misturar(_dec(tom("seno", 120, 60, 0.2), 0.04), ganho(_dec(passa_banda(ruido(0.1, semente=260), 2000, 0.5), 0.015), 0.6))


def maq_varredura_a():
    n = amostras(1.2)
    return _env(oscilador("quadrada", [600 + 80 * math.sin(i / 300) for i in range(n)], duty=0.3), ataque=0.05, soltar=0.2)


def maq_varredura_b():  # laser contínuo varrendo: zumbido elétrico que muda de tom
    n = amostras(1.2)
    zumbido = oscilador("serra", [220 + 60 * math.sin(2 * math.pi * 0.8 * i / 44100) for i in range(n)])
    crepita = [0.6 + 0.4 * abs(x) for x in ruido(1.2, passo_hz=120, semente=261)]
    return _env(passa_baixa(vezes(zumbido, crepita), 2500), ataque=0.05, soltar=0.2)


def maq_varredura_c():
    return _env(misturar(tom("seno", 800, 800, 1.2, vibrato=0.05, vel_vibrato=12), ganho(passa_alta(ruido(1.2, semente=262), 5000), 0.3)),
                ataque=0.05, soltar=0.2)


# ===================================================================== LOTES PARA OUVIR

# =========================================================================== CUCA: TRONCOS
# Ataque novo (pedido do Arthur): a Cuca enfia as garras no chão e dois troncos com espinhos
# sobem entre ela e o Curupira; só saem a tiro.

def _rangido(dur, f0, f1, semente):
    """Madeira rangendo: ruído estreito numa frequência que escorrega, com tremido."""
    n = amostras(dur)
    r = passa_banda(ruido(dur, semente=semente), curva(f0, f1, n, "exp"), 0.85)
    return _env(vezes(r, [0.55 + 0.45 * math.sin(i / 44100 * 2 * math.pi * 23) for i in range(n)]), ataque=0.05, soltar=0.15)


def _estalos(n, inicio, espaco, semente, corte=1800):
    return [(_dec(passa_alta(ruido(0.025, semente=semente + k), corte), 0.004), inicio + k * espaco * (0.7 + 0.6 * ((k * 5 + semente) % 4) / 3)) for k in range(n)]


def cuca_aviso_troncos_a():
    n = amostras(0.9)
    ronco = _env(ruido(0.9, passo_hz=300, semente=301), ataque=0.5, soltar=0.1)
    sobe = _env(tom("quadrada", 70, 140, 0.9, duty=0.25), ataque=0.6, soltar=0.1)
    return misturar(ganho(ronco, 0.6), ganho(sobe, 0.35))


def cuca_aviso_troncos_b():  # chão roncando e rachando, madeira rangendo embaixo da terra
    n = amostras(1.0)
    ronco = _env(passa_baixa(ruido(1.0, semente=302), curva(90, 260, n, "exp")), ataque=0.6, soltar=0.08)
    rangido = _rangido(0.8, 260, 420, 303)
    brilho = _env(tom("seno", 520, 780, 0.9, vibrato=0.04, vel_vibrato=9), ataque=0.5, soltar=0.1)
    return misturar(ganho(ronco, 1.6), (ganho(rangido, 0.5), 0.15), (ganho(brilho, 0.12), 0.1),
                    *[(ganho(x, 0.35), t_) for x, t_ in _estalos(6, 0.35, 0.1, 304, 1400)])


def cuca_aviso_troncos_c():
    n = amostras(0.9)
    ronco = _env(passa_baixa(ruido(0.9, semente=305), 200), ataque=0.5, soltar=0.1)
    return misturar(ganho(ronco, 1.4), (ganho(_rangido(0.6, 300, 500, 306), 0.4), 0.25))


def cuca_troncos_a():
    return misturar(_dec(tom("quadrada", 110, 45, 0.35), 0.08), _dec(ruido(0.4, passo_hz=2000, semente=307), 0.1))


def cuca_troncos_b():  # troncos rasgando a terra: pancada, madeira estalando e terra caindo
    pancada = _dec(passa_baixa(ruido(0.4, semente=308), 180), 0.07)
    corpo = _dec(tom("seno", 85, 45, 0.35), 0.09)
    rasgo = _env(passa_banda(ruido(0.35, semente=309), curva(700, 1600, amostras(0.35), "exp"), 0.5), ataque=0.01, soltar=0.2)
    terra = _env(passa_alta(ruido(0.5, semente=310), 2500), ataque=0.02, soltar=0.35)
    return misturar(ganho(pancada, 1.5), corpo, (ganho(rasgo, 0.6), 0.01), (ganho(terra, 0.15), 0.08),
                    *[(ganho(x, 0.5), t_) for x, t_ in _estalos(5, 0.02, 0.05, 311)])


def cuca_troncos_c():
    return misturar(_dec(tom("seno", 120, 50, 0.3), 0.07), ganho(_rangido(0.3, 500, 300, 312), 0.6))


def tronco_acerto_a():
    return _dec(tom("quadrada", 220, 160, 0.07, duty=0.25), 0.02)


def tronco_acerto_b():  # tiro batendo na madeira: "toc" oco
    toc = _dec(passa_banda(ruido(0.1, semente=313), 650, 0.8), 0.018)
    oco = _dec(tom("seno", 240, 200, 0.1), 0.025)
    return misturar(ganho(toc, 1.2), ganho(oco, 0.7))


def tronco_acerto_c():
    return misturar(_dec(tom("seno", 300, 220, 0.08), 0.02), ganho(_dec(passa_alta(ruido(0.03, semente=314), 2000), 0.005), 0.4))


def tronco_quebra_a():
    return misturar(_dec(ruido(0.45, passo_hz=3000, semente=315), 0.1), _dec(tom("quadrada", 160, 60, 0.3), 0.07))


def tronco_quebra_b():  # madeira partindo: estalos em sequência, baque e lascas caindo
    estalos = [(ganho(x, 0.9), t_) for x, t_ in _estalos(7, 0.0, 0.03, 316, 1200)]
    racha = _env(passa_banda(ruido(0.25, semente=317), curva(1800, 600, amostras(0.25), "exp"), 0.6), ataque=0.003, soltar=0.15)
    baque = _dec(passa_baixa(ruido(0.35, semente=318), 220), 0.06)
    lascas = [(ganho(_dec(passa_banda(ruido(0.05, semente=319 + k), 900 + 300 * (k % 3), 0.7), 0.012), 0.35), 0.25 + k * 0.07) for k in range(5)]
    return misturar(*estalos, ganho(racha, 0.8), (ganho(baque, 1.4), 0.05), *lascas)


def tronco_quebra_c():
    return misturar(*[(ganho(x, 0.8), t_) for x, t_ in _estalos(5, 0.0, 0.04, 324)], (_dec(tom("seno", 140, 60, 0.3), 0.06), 0.04))


# =========================================================================== SACI (treino)
# Luta no fim do treino (pedido do Eduardo: "adiciona som nos ataques dele"). Redemoinhos de
# vento e o assobio do Saci.

def _giro(dur, f0, f1, vel_giro, semente, largura=0.35, ressonancia=0.7):
    """Vento girando: ruído numa faixa estreita cujo centro sobe e desce (o giro) e escorrega de
    f0 a f1, com o volume pulsando junto."""
    n = amostras(dur)
    base = curva(f0, f1, n, "exp")
    centro = [b * (1 + largura * math.sin(2 * math.pi * vel_giro * i / 44100)) for i, b in enumerate(base)]
    r = passa_banda(ruido(dur, semente=semente), centro, ressonancia)
    return vezes(r, [0.65 + 0.35 * math.sin(2 * math.pi * vel_giro * i / 44100 + 1.2) for i in range(n)])


def _assobio(notas, passo, dur_nota, vibrato=0.012):
    """Assobio do Saci: seno puro com um pouco de sopro, uma nota escorregando para a outra."""
    faixas = []
    for k, (f0, f1) in enumerate(notas):
        t = _env(tom("seno", f0, f1, dur_nota, vibrato=vibrato, vel_vibrato=7), ataque=0.03, soltar=0.06)
        sopro = _env(passa_banda(ruido(dur_nota, semente=400 + k), (f0 + f1) / 2, 0.8), ataque=0.03, soltar=0.06)
        faixas.append((misturar(t, ganho(sopro, 0.25)), k * passo))
    return misturar(*faixas)


def saci_aviso_redemoinho_a():
    n = amostras(0.8)
    s = esmagar(_env(_giro(0.8, 500, 1600, 7, 401), ataque=0.6, soltar=0.08), bits=5)
    sobe = _env(tom("quadrada", 220, 660, 0.8, duty=0.25), ataque=0.6, soltar=0.08)
    return misturar(ganho(s, 1.2), ganho(sobe, 0.15))


def saci_aviso_redemoinho_b():  # a mão girando e o vento juntando, cada vez mais rápido
    n = amostras(0.85)
    vento = _env(_giro(0.85, 450, 1400, 6, 402), ataque=0.65, soltar=0.06)
    poeira = _env(passa_alta(ruido(0.85, semente=403), 3500), ataque=0.7, soltar=0.06)
    return misturar(ganho(vento, 1.5), ganho(poeira, 0.12))


def saci_aviso_redemoinho_c():
    vento = _env(_giro(0.8, 600, 1500, 8, 404, largura=0.25), ataque=0.6, soltar=0.08)
    return misturar(ganho(vento, 1.3), (ganho(_assobio([(1400, 1900)], 0, 0.5), 0.25), 0.25))


def saci_redemoinho_a():
    varre = _env(tom("quadrada", 900, 300, 0.35, duty=0.4), ataque=0.005, soltar=0.15)
    chiado = esmagar(_env(_giro(0.4, 1800, 700, 12, 405), ataque=0.01, soltar=0.25), bits=5)
    return misturar(ganho(varre, 0.35), ganho(chiado, 1.1))


def saci_redemoinho_b():  # o redemoinho sai girando: "fuuu" de vento e o assobio curto do Saci
    vento = _env(_giro(0.5, 1500, 600, 11, 406), ataque=0.01, soltar=0.3)
    folhas = [(_dec(passa_alta(ruido(0.04, semente=410 + k), 4000), 0.008), 0.04 + k * 0.05) for k in range(5)]
    fiu = _assobio([(1500, 2300)], 0, 0.16)
    return misturar(ganho(vento, 1.5), *[(ganho(f, 0.3), t_) for f, t_ in folhas], (ganho(fiu, 0.3), 0.0))


def saci_redemoinho_c():
    vento = _env(_giro(0.45, 1300, 600, 10, 407), ataque=0.01, soltar=0.25)
    return misturar(ganho(vento, 1.3), ganho(_env(tom("quadrada", 1500, 2200, 0.12, duty=0.25), soltar=0.04), 0.15))


def saci_aviso_travessia_a():
    s = esmagar(_env(_giro(1.2, 200, 900, 5, 420), ataque=0.9, soltar=0.1), bits=5)
    sobe = _env(tom("quadrada", 110, 440, 1.2, duty=0.25), ataque=0.9, soltar=0.1)
    return misturar(ganho(s, 1.3), ganho(sobe, 0.2))


def saci_aviso_travessia_b():  # o redemoinho grande subindo em volta dele: ronco e assobio longo
    n = amostras(1.25)
    ronco = _env(passa_baixa(ruido(1.25, semente=421), curva(120, 400, n, "exp")), ataque=0.8, soltar=0.08)
    vento = _env(_giro(1.25, 250, 1000, 4, 422, largura=0.45), ataque=0.9, soltar=0.08)
    fiu = _assobio([(1200, 1700), (1700, 2400)], 0.45, 0.5)
    return misturar(ganho(ronco, 1.3), ganho(vento, 1.2), (ganho(fiu, 0.22), 0.2))


def saci_aviso_travessia_c():
    vento = _env(_giro(1.2, 300, 1100, 5, 423), ataque=0.9, soltar=0.1)
    ronco = _env(ruido(1.2, passo_hz=250, semente=424), ataque=0.9, soltar=0.1)
    return misturar(ganho(vento, 1.3), ganho(ronco, 0.4))


def saci_travessia_a():
    s = esmagar(_env(_giro(1.3, 900, 300, 9, 430), ataque=0.02, soltar=0.6), bits=5)
    return misturar(ganho(s, 1.3), ganho(_env(ruido(1.3, passo_hz=500, semente=431), ataque=0.02, soltar=0.7), 0.35))


def saci_travessia_b():  # o redemoinho grande atravessando a clareira: rajada forte que passa
    n = amostras(1.4)
    vento = _env(_giro(1.4, 800, 350, 7, 432, largura=0.4), ataque=0.03, soltar=0.7)
    ronco = _env(passa_baixa(ruido(1.4, semente=433), curva(400, 120, n, "exp")), ataque=0.03, soltar=0.8)
    folhas = [(_dec(passa_alta(ruido(0.05, semente=440 + k), 3500), 0.01), 0.05 + k * 0.09) for k in range(10)]
    return misturar(ganho(vento, 1.4), ganho(ronco, 1.1), *[(ganho(f, 0.25), t_) for f, t_ in folhas])


def saci_travessia_c():
    vento = _env(_giro(1.3, 900, 400, 8, 434), ataque=0.03, soltar=0.6)
    return misturar(ganho(vento, 1.4), (ganho(_assobio([(2200, 1500)], 0, 0.3), 0.2), 0.0))


LOTES = {
    "1": {
        "titulo": "Interface e Curupira (movimento)",
        "sons": [
            ("mover", "Interface: mover entre os botões", [mover_a, mover_b, mover_c]),
            ("confirmar", "Interface: confirmar", [confirmar_a, confirmar_b, confirmar_c]),
            ("voltar", "Interface: voltar", [voltar_a, voltar_b, voltar_c]),
            ("portao_trancado", "Mapa: portão trancado",
             [portao_trancado_a, portao_trancado_b, portao_trancado_c]),
            ("pulo", "Curupira: pulo", [pulo_a, pulo_b, pulo_c]),
            ("pouso", "Curupira: pouso", [pouso_a, pouso_b, pouso_c]),
            ("dash", "Curupira: dash", [dash_a, dash_b, dash_c]),
            ("golpe_recebido", "Curupira: golpe recebido",
             [golpe_recebido_a, golpe_recebido_b, golpe_recebido_c]),
            ("derrota", "Curupira: derrota", [derrota_a, derrota_b, derrota_c]),
            ("onca_acende", "Curupira: onça acende (especial cheio)",
             [onca_acende_a, onca_acende_b, onca_acende_c]),
        ],
    },    "2": {
        "titulo": "Ataques do Curupira (tiros e especiais)",
        "sons": [
            ("tiro_folha", "Tiro de Folha (5 por segundo: tem que ser curto)",
             [tiro_folha_a, tiro_folha_b, tiro_folha_c]),
            ("tiro_fogo", "Bola de Fogo: o tiro", [tiro_fogo_a, tiro_fogo_b, tiro_fogo_c]),
            ("explosao_fogo", "Bola de Fogo: a explosão no impacto",
             [explosao_fogo_a, explosao_fogo_b, explosao_fogo_c]),
            ("tiro_feitico", "Feitiço Perseguidor (4 por segundo)",
             [tiro_feitico_a, tiro_feitico_b, tiro_feitico_c]),
            ("tiro_bolha", "Bolha d'Água (lenta e pesada)", [tiro_bolha_a, tiro_bolha_b, tiro_bolha_c]),
            ("especial_onca", "Especial: Instinto Selvagem (cabeça de onça)",
             [especial_onca_a, especial_onca_b, especial_onca_c]),
            ("especial_canhao", "Especial: Canhão Flamejante (feixe de 1,5 s)",
             [especial_canhao_a, especial_canhao_b, especial_canhao_c]),
            ("especial_pocao", "Especial: Poção Maldita (joga, quebra, borbulha)",
             [especial_pocao_a, especial_pocao_b, especial_pocao_c]),
            ("especial_bolha", "Especial: Bolha Abissal (bolha grande e funda)",
             [especial_bolha_a, especial_bolha_b, especial_bolha_c]),
        ],
    },    "3": {
        "titulo": "Chefes: sons comuns e Mula sem Cabeça",
        "sons": [
            ("chefe_acerto", "Todos os chefes: tiro acertando (toca muito: tem que ser discreto)", [chefe_acerto_a, chefe_acerto_b, chefe_acerto_c]),
            ("chefe_transicao", "Todos os chefes: troca de fase (tremor e clarão, ~2 s)", [chefe_transicao_a, chefe_transicao_b, chefe_transicao_c]),
            ("chefe_derrota", "Todos os chefes: derrota, com o chip saltando", [chefe_derrota_a, chefe_derrota_b, chefe_derrota_c]),
            ("mula_aviso_bolas", "Mula: aviso da rajada (fogo juntando na boca)", [mula_aviso_bolas_a, mula_aviso_bolas_b, mula_aviso_bolas_c]),
            ("mula_cuspe", "Mula: cada bola de fogo cuspida", [mula_cuspe_a, mula_cuspe_b, mula_cuspe_c]),
            ("mula_relincho", "Mula: aviso do pisoteio (empina relinchando)", [mula_relincho_a, mula_relincho_b, mula_relincho_c]),
            ("mula_pisada", "Mula: patas no chão e a onda de fogo", [mula_pisada_a, mula_pisada_b, mula_pisada_c]),
            ("mula_raspar", "Mula: aviso da investida (raspa a pata duas vezes)", [mula_raspar_a, mula_raspar_b, mula_raspar_c]),
            ("mula_galope", "Mula: galope da investida", [mula_galope_a, mula_galope_b, mula_galope_c]),
            ("mula_batida", "Mula: bate na parede", [mula_batida_a, mula_batida_b, mula_batida_c]),
            ("mula_meteoro_sobe", "Mula: cada meteoro cuspido para o céu", [mula_meteoro_sobe_a, mula_meteoro_sobe_b, mula_meteoro_sobe_c]),
            ("mula_meteoro_cai", "Mula: meteoro caindo no chão", [mula_meteoro_cai_a, mula_meteoro_cai_b, mula_meteoro_cai_c]),
        ],
    },    "4": {
        "titulo": "Cuca",
        "sons": [
            ("cuca_aviso_feitico", "Aviso do feitiço (garra erguida)", [cuca_aviso_feitico_a, cuca_aviso_feitico_b, cuca_aviso_feitico_c]),
            ("cuca_feitico", "Os três feitiços saindo", [cuca_feitico_a, cuca_feitico_b, cuca_feitico_c]),
            ("cuca_aviso_pocao", "Aviso da poção (frasco borbulhando)", [cuca_aviso_pocao_a, cuca_aviso_pocao_b, cuca_aviso_pocao_c]),
            ("cuca_pocao", "Poção jogada (girando no ar)", [cuca_pocao_a, cuca_pocao_b, cuca_pocao_c]),
            ("cuca_aviso_bote", "Aviso do bote (jacaré abrindo a boca)", [cuca_aviso_bote_a, cuca_aviso_bote_b, cuca_aviso_bote_c]),
            ("cuca_bote", "Bote: desliza e abocanha", [cuca_bote_a, cuca_bote_b, cuca_bote_c]),
            ("cuca_aviso_ninar", "Aviso da canção de ninar (dando corda)", [cuca_aviso_ninar_a, cuca_aviso_ninar_b, cuca_aviso_ninar_c]),
            ("cuca_nota_grave", "Nota grave da canção (pular)", [cuca_nota_grave_a, cuca_nota_grave_b, cuca_nota_grave_c]),
            ("cuca_nota_aguda", "Nota aguda da canção (abaixar)", [cuca_nota_aguda_a, cuca_nota_aguda_b, cuca_nota_aguda_c]),
        ],
    },
    "5": {
        "titulo": "Boto cor-de-rosa",
        "sons": [
            ("boto_aviso_jato", "Aviso do jato (água subindo no bico)", [boto_aviso_jato_a, boto_aviso_jato_b, boto_aviso_jato_c]),
            ("boto_jato", "Jato de água", [boto_jato_a, boto_jato_b, boto_jato_c]),
            ("boto_beijo", "Cada coração (beijo)", [boto_beijo_a, boto_beijo_b, boto_beijo_c]),
            ("boto_aviso_chapeu", "Aviso do chapéu (tira e segura tremendo)", [boto_aviso_chapeu_a, boto_aviso_chapeu_b, boto_aviso_chapeu_c]),
            ("boto_chapeu", "Chapéu girando (bumerangue)", [boto_chapeu_a, boto_chapeu_b, boto_chapeu_c]),
            ("boto_mergulho", "Aviso do salto (afunda)", [boto_mergulho_a, boto_mergulho_b, boto_mergulho_c]),
            ("boto_splash", "Salto: sai e cai na água", [boto_splash_a, boto_splash_b, boto_splash_c]),
            ("boto_cauda", "Aviso do rasante (cauda batendo)", [boto_cauda_a, boto_cauda_b, boto_cauda_c]),
        ],
    },
    "6": {
        "titulo": "Máquina controlada por IA",
        "sons": [
            ("maq_aviso_laser", "Aviso do laser (mira travando)", [maq_aviso_laser_a, maq_aviso_laser_b, maq_aviso_laser_c]),
            ("maq_laser", "Disparo do laser", [maq_laser_a, maq_laser_b, maq_laser_c]),
            ("maq_aviso_bombas", "Aviso das bombas (alarme)", [maq_aviso_bombas_a, maq_aviso_bombas_b, maq_aviso_bombas_c]),
            ("maq_bomba_cai", "Cada bomba caindo do alçapão", [maq_bomba_cai_a, maq_bomba_cai_b, maq_bomba_cai_c]),
            ("maq_explosao", "Bomba explodindo", [maq_explosao_a, maq_explosao_b, maq_explosao_c]),
            ("maq_aviso_pistoes", "Aviso do piso (pressão subindo)", [maq_aviso_pistoes_a, maq_aviso_pistoes_b, maq_aviso_pistoes_c]),
            ("maq_placa", "Cada placa do piso saltando", [maq_placa_a, maq_placa_b, maq_placa_c]),
            ("maq_varredura", "Varredura do laser (contínua)", [maq_varredura_a, maq_varredura_b, maq_varredura_c]),
        ],
    },
    "7": {
        "titulo": "Cuca: troncos com espinhos",
        "sons": [
            ("cuca_aviso_troncos", "Aviso: garras no chão, terra rachando", [cuca_aviso_troncos_a, cuca_aviso_troncos_b, cuca_aviso_troncos_c]),
            ("cuca_troncos", "Os troncos rasgando a terra", [cuca_troncos_a, cuca_troncos_b, cuca_troncos_c]),
            ("tronco_acerto", "Tiro batendo no tronco", [tronco_acerto_a, tronco_acerto_b, tronco_acerto_c]),
            ("tronco_quebra", "Tronco quebrando", [tronco_quebra_a, tronco_quebra_b, tronco_quebra_c]),
        ],
    },
    "8": {
        "titulo": "Cuca: notas da canção de ninar",
        "sons": [
            ("cuca_nota_" + n.lower(), f"Nota {n} da canção de ninar",
             [lambda n=n: _nota_ninar_a(n), lambda n=n: _nota_ninar_b(n), lambda n=n: _nota_ninar_c(n)])
            for n in NOTAS_NINAR
        ],
    },
    "9": {
        "titulo": "Saci: redemoinhos da luta do treino",
        "sons": [
            ("saci_aviso_redemoinho", "Aviso: a mão girando e o vento juntando", [saci_aviso_redemoinho_a, saci_aviso_redemoinho_b, saci_aviso_redemoinho_c]),
            ("saci_redemoinho", "O redemoinho pequeno saindo (com o assobio)", [saci_redemoinho_a, saci_redemoinho_b, saci_redemoinho_c]),
            ("saci_aviso_travessia", "Aviso: o redemoinho grande subindo em volta dele", [saci_aviso_travessia_a, saci_aviso_travessia_b, saci_aviso_travessia_c]),
            ("saci_travessia", "O redemoinho grande atravessando a clareira", [saci_travessia_a, saci_travessia_b, saci_travessia_c]),
        ],
    },
}
