"""Gera as opções de um lote de efeitos e uma página HTML para ouvir e escolher.

Uso:
  python3 art/audio/gerador/gerar.py <lote> <pasta_de_saida>
      gera <pasta>/<som>_<A|B|C>.wav e <pasta>/ouvir_lote_<lote>.html
  python3 art/audio/gerador/gerar.py exportar <som> <opcao> <arquivo.wav> [lote]
      grava só a opção escolhida (é assim que o som entra em game/assets/audio/). Destino em
      .../musica/ procura nas músicas, senão nos efeitos; o lote mais novo vence. Sai já no
      alvo de sonoridade (sintetizador.ALVO_EFEITO / ALVO_MUSICA).
  python3 art/audio/gerador/gerar.py nivelar <arquivo.wav>...
      põe arquivos já exportados no alvo de sonoridade.
"""

import base64
import html
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from efeitos import LOTES as LOTES_EFEITOS  # noqa: E402
from trilhas import LOTES as LOTES_MUSICA, VINHETAS  # noqa: E402

LOTES = {**LOTES_EFEITOS, **LOTES_MUSICA}
from sintetizador import gravar_wav, ler_wav, no_alvo, salvar_wav  # noqa: E402

LETRAS = "ABC"
ESTILOS = {"A": "8 bits", "B": "natural", "C": "misto"}


def _todas_opcoes(lotes: dict):
    # O lote mais novo primeiro: um som refeito (ex.: luta_boto no lote "boto") vence o antigo.
    for lote in reversed(list(lotes.values())):
        for nome, _desc, funcs in lote["sons"]:
            yield nome, funcs


def exportar(som: str, opcao: str, destino: str, lote: str = "") -> None:
    """Procura o som só nos lotes de música se o destino for a pasta musica/, senão só nos de
    efeitos: 'derrota' é ao mesmo tempo um efeito do Curupira e a vinheta de derrota."""
    if lote:
        lotes = {lote: LOTES[lote]}
    elif "/musica/" in destino.replace("\\", "/"):
        lotes = LOTES_MUSICA
    else:
        lotes = LOTES_EFEITOS
    for nome, funcs in _todas_opcoes(lotes):
        if nome == som:
            musica = som in _nomes_musica()
            salvar_wav(destino, funcs[LETRAS.index(opcao.upper())](), 0.22 if musica else 0.2,
                       cortar_fim=not musica or som in VINHETAS)
            falta = nivelar_arquivo(destino, not musica)
            print(f"{som} {opcao.upper()} -> {destino}" + (f" (faltaram {falta:+.1f} dB: pôr no sons.tres)" if falta > 0.05 else ""))
            return
    raise SystemExit(f"som desconhecido: {som}")


def nivelar_arquivo(caminho: str, efeito: bool) -> float:
    """Regrava o .wav no alvo de sonoridade (ALVO_EFEITO ou ALVO_MUSICA). Devolve os dB que não
    couberam por causa do pico (0 quase sempre)."""
    s, taxa = ler_wav(caminho)
    s, falta = no_alvo(s, efeito, taxa)
    gravar_wav(caminho, s, taxa)
    return falta


def _nomes_musica():
    return {nome for lote in LOTES_MUSICA.values() for nome, _d, _f in lote["sons"]}


def gerar_lote(chave: str, pasta: str) -> str:
    lote = LOTES[chave]
    musica = chave in LOTES_MUSICA
    estilos = lote.get("estilos", ESTILOS)
    os.makedirs(pasta, exist_ok=True)
    linhas = []
    for nome, desc, funcs in lote["sons"]:
        celulas = []
        for letra, f in zip(LETRAS, funcs):
            arq = os.path.join(pasta, f"{nome}_{letra}.wav")
            if musica:  # prévia em 22 kHz, para a página não ficar pesada
                salvar_wav(arq, f(), 0.22, reduzir=2, cortar_fim=nome in VINHETAS)
            else:
                salvar_wav(arq, f())
            with open(arq, "rb") as fh:
                dados = base64.b64encode(fh.read()).decode()
            celulas.append(
                f'<label class="opcao"><input type="radio" name="{nome}" value="{letra}">'
                f'<span class="letra">{letra}</span><span class="estilo">{estilos[letra]}</span>'
                f'<audio controls preload="metadata" src="data:audio/wav;base64,{dados}"></audio></label>')
        linhas.append(f'<section class="som"><h2>{html.escape(desc)}</h2>'
                      f'<p class="id">{nome}</p><div class="opcoes">{"".join(celulas)}</div></section>')
        print("ok", nome)
    pagina = MODELO.replace("%TITULO%", html.escape(lote["titulo"])).replace(
        "%LOTE%", chave).replace("%SONS%", "\n".join(linhas))
    saida = os.path.join(pasta, f"ouvir_lote_{chave}.html")
    with open(saida, "w") as fh:
        fh.write(pagina)
    return saida


MODELO = """<!doctype html>
<html lang="pt-BR"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sons do Curupira</title>
<style>
:root { --fundo:#f6f1e7; --cartao:#fffdf8; --texto:#2b2620; --suave:#6f6658; --linha:#e2d8c6;
        --acento:#2f7a4a; --acento-texto:#fff; }
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) {
  --fundo:#191714; --cartao:#232019; --texto:#eee6d8; --suave:#a69c8b; --linha:#3a352c;
  --acento:#5fbf7f; --acento-texto:#10140f; } }
:root[data-theme="dark"] { --fundo:#191714; --cartao:#232019; --texto:#eee6d8; --suave:#a69c8b;
  --linha:#3a352c; --acento:#5fbf7f; --acento-texto:#10140f; }
* { box-sizing:border-box; }
body { margin:0; background:var(--fundo); color:var(--texto);
       font:16px/1.5 system-ui, sans-serif; padding:24px 16px 120px; }
main { max-width:880px; margin:0 auto; }
h1 { font-size:24px; margin:0 0 4px; }
.sub { color:var(--suave); margin:0 0 24px; }
.som { background:var(--cartao); border:1px solid var(--linha); border-radius:8px;
       padding:16px; margin-bottom:12px; }
.som h2 { font-size:16px; margin:0; }
.id { font:13px ui-monospace, monospace; color:var(--suave); margin:0 0 12px; }
.opcoes { display:grid; grid-template-columns:repeat(auto-fit, minmax(240px, 1fr)); gap:8px; }
.opcao { display:grid; grid-template-columns:auto auto 1fr; align-items:center; gap:8px;
         border:1px solid var(--linha); border-radius:8px; padding:8px; cursor:pointer; }
.opcao:has(input:checked) { border-color:var(--acento); box-shadow:0 0 0 1px var(--acento); }
.letra { font-weight:700; }
.estilo { color:var(--suave); font-size:14px; }
.opcao audio { grid-column:1 / -1; width:100%; height:36px; }
.escolhas { position:fixed; left:0; right:0; bottom:0; background:var(--cartao);
            border-top:1px solid var(--linha); padding:12px 16px; }
.escolhas div { max-width:880px; margin:0 auto; display:flex; gap:8px; align-items:center; }
.escolhas code { flex:1; font:14px ui-monospace, monospace; overflow-wrap:anywhere; }
.escolhas button { background:var(--acento); color:var(--acento-texto); border:0;
                   border-radius:8px; padding:8px 16px; font:inherit; font-weight:600; cursor:pointer; }
</style></head>
<body><main>
<h1>Lote %LOTE%: %TITULO%</h1>
<p class="sub">Escute as três opções de cada som e marque a que preferir. A linha de baixo junta as
escolhas; copie e cole na conversa. Se nenhuma servir, diga o que mudar (mais grave, mais curto...).</p>
%SONS%
</main>
<div class="escolhas"><div><code id="resumo">Nada escolhido ainda.</code>
<button id="copiar" type="button">Copiar escolhas</button></div></div>
<script>
const resumo = document.getElementById('resumo');
function atualizar() {
  const marcados = [...document.querySelectorAll('input[type=radio]:checked')]
    .map(i => i.name + '=' + i.value);
  resumo.textContent = marcados.length ? 'Lote %LOTE%: ' + marcados.join(', ') : 'Nada escolhido ainda.';
}
document.addEventListener('change', atualizar);
document.querySelectorAll('audio').forEach(a => a.addEventListener('play', () =>
  document.querySelectorAll('audio').forEach(o => { if (o !== a) { o.pause(); o.currentTime = 0; } })));
document.getElementById('copiar').addEventListener('click', async () => {
  try { await navigator.clipboard.writeText(resumo.textContent); } catch (e) {}
});
</script></body></html>
"""


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "nivelar":
        # nivelar <arquivos...>: os de .../musica/ vão para o alvo de música, o resto para o de efeito
        for arq in sys.argv[2:]:
            falta = nivelar_arquivo(arq, "/musica/" not in arq.replace("\\", "/"))
            print(f"{arq}" + (f"  faltaram {falta:+.1f} dB" if falta > 0.05 else ""))
    elif len(sys.argv) in (5, 6) and sys.argv[1] == "exportar":
        exportar(*sys.argv[2:])
    elif len(sys.argv) == 3:
        print(gerar_lote(sys.argv[1], sys.argv[2]))
    else:
        print(__doc__)
