/* exportar.js — gera as folhas de sprites para o Godot a partir dos mesmos desenhos da página.
   Roda num Chrome sem janela (exportar.html) e escreve tudo como JSON num <pre id="saida">;
   o script exportar.py lê esse JSON e grava os PNGs e as descrições em game/assets/pixel/.

   Personagens: uma folha por personagem, células do mesmo tamanho, uma linha por animação,
   âncora (pés, linha d'água ou ponto do teto) no mesmo pixel de todas as células.
   Projéteis e efeitos: quadros PNG soltos (nome_1.png, nome_2.png...), como bola_fogo_1..4.png.
   Cenários: 8 quadros de 480×270 para o fundo e, quando há, para a frente. */

const saida = { personagens: {}, efeitos: {}, arenas: {} };
const png = tela => tela.toDataURL('image/png').split(',')[1];
const rel = (p, a) => [Math.round(p.x - a.x), Math.round(p.y - a.y)];

/* ---------- folha de personagem ----------
   quadros: [{ cam (Camada 480×270), pontos: { nome: pt } }] por animação; âncora em coordenadas da camada */
function montarFolha(nome, ancora, anims, celulaFixa) {
  let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
  for (const A of anims) for (const q of A.quadros) {
    const c = q.cam;
    if (c.x1 < 0) continue;
    x0 = Math.min(x0, c.x0 - ancora.x); y0 = Math.min(y0, c.y0 - ancora.y);
    x1 = Math.max(x1, c.x1 - ancora.x); y1 = Math.max(y1, c.y1 - ancora.y);
  }
  // margem de 1 px e célula com largura e altura pares
  let ax = -x0 + 1, ay = -y0 + 1, W = x1 - x0 + 3, H = y1 - y0 + 3;
  if (celulaFixa) { [W, H] = celulaFixa.celula; [ax, ay] = celulaFixa.ancora; }
  W += W % 2; H += H % 2;
  const colunas = Math.max(...anims.map(A => A.quadros.length));
  const tela = document.createElement('canvas');
  tela.width = colunas * W; tela.height = anims.length * H;
  const ctx = tela.getContext('2d');
  const meta = { imagem: nome + '.png', celula: [W, H], ancora: [ax, ay], escala_no_jogo: 4, animacoes: [] };
  anims.forEach((A, linha) => {
    const pontos = {};
    // caixa: o que todos os quadros da animação ocupam, relativo à âncora [x0, y0, x1, y1]
    // (x1 e y1 exclusivos). O jogo usa para a área de dano acompanhar a pose.
    let cx0 = Infinity, cy0 = Infinity, cx1 = -Infinity, cy1 = -Infinity;
    A.quadros.forEach((q, col) => {
      const t = q.cam.paraTela();
      ctx.drawImage(t, ancora.x - ax, ancora.y - ay, W, H, col * W, linha * H, W, H);
      for (const [k, p] of Object.entries(q.pontos || {})) (pontos[k] = pontos[k] || []).push(rel(p, ancora));
      const c = q.cam;
      if (c.x1 >= 0) { cx0 = Math.min(cx0, c.x0); cy0 = Math.min(cy0, c.y0); cx1 = Math.max(cx1, c.x1 + 1); cy1 = Math.max(cy1, c.y1 + 1); }
    });
    const caixa = cx1 > cx0 ? [cx0 - ancora.x, cy0 - ancora.y, cx1 - ancora.x, cy1 - ancora.y] : [0, 0, 0, 0];
    meta.animacoes.push({ nome: A.nome, linha, quadros: A.quadros.length, fps: Math.round(A.fps * 10) / 10, loop: A.loop, caixa, ...(Object.keys(pontos).length ? { pontos } : {}), ...(A.nota ? { nota: A.nota } : {}) });
  });
  saida.personagens[nome] = { meta, png: png(tela) };
}

/* ---------- Curupira ---------- */
function exportarCurupira() {
  const anims = [];
  const quadroCur = (pose, t) => {
    const r = curupiraPixel(pose, t);
    const cam = new Camada(QW, QH); cam.colar(r.cam);
    return { cam, pontos: { mao: r.mao } };
  };
  const porAnim = (id, nome, opcoes = {}) => {
    const A = ANIMS_PX.find(a => a.id === id), n = opcoes.n || NQ_EXP[id];
    const quadros = Array.from({ length: n }, (_, k) => { const p = k / n, t = p * A.ciclo; return quadroCur(A.pose(p, t), t); });
    anims.push({ nome, quadros, fps: n / A.ciclo, loop: opcoes.loop ?? true, nota: opcoes.nota });
  };
  const porPoses = (nome, lista, fps, loop, nota) => anims.push({ nome, quadros: lista.map(([pose, t]) => quadroCur(pose, t)), fps, loop, nota });
  porAnim('parado', 'idle');
  porAnim('correr', 'correr');
  // pulo em três partes: sobe, cai e pousa (a altura vem do código, aqui é só o corpo)
  const P = s => [posePularPx(s / 1.5, s), s];
  porPoses('pular', [0.02, 0.06, 0.12, 0.2, 0.3, 0.4].map(P), 12, false, 'impulso e subida; para no último quadro');
  porPoses('cair', [0.5, 0.58, 0.66, 0.74, 0.82].map(P), 10, false, 'queda; para no último quadro');
  porPoses('pouso', [0.868, 0.9, 0.94, 0.98].map(P), 20, false);
  // dash: o trecho de 0,2 s do dash e o freio
  const D = s => [poseDash(s / 1.4, s), s];
  porPoses('dash', [0.12, 0.17, 0.22, 0.27].map(D), 20, true, '0,2 s, como no GDD');
  porPoses('freio', [0.31, 0.36, 0.42, 0.48].map(D), 16, false);
  // Tiros: o braço fica esticado e o jogo recomeça o coice a cada tiro, no ritmo do ataque equipado
  // (Tiro de Folha 5/s, Bolha d'Água 0,8/s...). Sem atirar (mira travada, cadência lenta) fica firme
  // no último quadro. Quadros: coice forte, médio, fraco e firme.
  const COICES = [1, 0.55, 0.2, 0];
  const porCoice = (id, nome, nota) => {
    const A = ANIMS_PX.find(a => a.id === id);
    porPoses(nome, COICES.map((c, k) => { COICE_FORCADO = c; const t = k * 0.05, r = [A.pose(0, t), t]; COICE_FORCADO = null; return r; }), 20, false, nota);
  };
  porCoice('atacar', 'atirar', 'coice de um tiro; o jogo recomeça a cada tiro e para no último quadro (firme)');
  porCoice('atirar_diag_cima', 'atirar_diag_cima');
  porCoice('atirar_cima', 'atirar_cima');
  porCoice('atirar_diag_baixo', 'atirar_diag_baixo', 'no chão, só com a mira travada');
  // correndo as pernas não podem parar: o braço fica firme e, a cada tiro, o jogo troca por uns
  // instantes para a versão "_coice", no mesmo quadro das pernas
  const porCorrida = (id, nome) => {
    const A = ANIMS_PX.find(a => a.id === id), n = NQ_EXP[id];
    for (const [c, suf] of [[0, ''], [0.8, '_coice']]) {
      COICE_FORCADO = c;
      porPoses(nome + suf, Array.from({ length: n }, (_, k) => { const p = k / n, t = p * A.ciclo; return [A.pose(p, t), t]; }), n / A.ciclo, true, suf ? 'mesmas pernas, braço no coice do tiro' : 'braço firme');
      COICE_FORCADO = null;
    }
  };
  porCorrida('atacar_correndo', 'correr_atirar');
  porCorrida('correr_atirar_diag_cima', 'correr_atirar_diag_cima');
  // no ar: cinco direções, a mesma pose para subir e cair
  for (const k of ['cima', 'diag_cima', 'lado', 'diag_baixo', 'baixo']) porCoice('ar_atirar_' + k, 'ar_atirar_' + k, k === 'baixo' ? 'para baixo só existe no ar' : undefined);
  // agachar: descer, ficar, atirar, levantar
  const AB = ANIMS_PX.find(a => a.id === 'abaixar');
  porPoses('abaixar', [0, 0.025, 0.05, 0.08, 0.11].map(p => [AB.pose(p, p * AB.ciclo), p * AB.ciclo]), 18, false);
  porPoses('agachado', Array.from({ length: 8 }, (_, k) => { const t = k / 8 * (TAU / 4); return [agachadoPx(t), t]; }), 5.1, true);
  porCoice('agachado_atirar', 'agachado_atirar');
  porPoses('levantar', [0.87, 0.91, 0.95, 0.99].map(p => [AB.pose(p, p * AB.ciclo), p * AB.ciclo]), 16, false);
  // especiais: cada um com o seu gesto, na frente, na diagonal para cima, para cima e agachado.
  // O golpe sai quando acaba o "inicio"; o Canhão segura o "loop" enquanto o feixe dura.
  for (const [tipo, E] of Object.entries(ESPECIAIS_PX)) for (const mira of [...Object.keys(MIRAS_ESPECIAL), 'agachado']) {
    const base = `especial_${tipo}_${mira}`, lista = (parte, n, fps) => Array.from({ length: n }, (_, k) => { const t = k / fps; return [poseEspecialMira(tipo, mira, parte, k, t), t]; });
    porPoses(base + '_inicio', lista('inicio', E.inicio, E.fpsInicio), E.fpsInicio, false, 'preparo; o golpe sai quando termina');
    if (E.loop) porPoses(base + '_loop', lista('loop', E.loop, E.fpsLoop), E.fpsLoop, true, 'segurando o feixe');
    porPoses(base + '_fim', lista('fim', E.fim, E.fpsFim), E.fpsFim, false, 'quadro 0 = golpe saindo; depois volta à pose parada');
  }
  porPoses('dano', [0, 1, 2, 3, 4].map(k => { const t = 0.1 + k / 15; return [poseDanoPx(k, t), t]; }), 15, false, 'tranco para trás e volta (0,33 s); o código pisca o sprite durante a invencibilidade');
  porAnim('derrota', 'derrota', { loop: false });
  montarFolha('curupira', pt(OX, OY), anims);
  // tiros do Curupira: folha nas cinco direções e a onça do especial
  for (const a of [-90, -45, 0, 45, 90]) {
    const nome = 'folha_' + { '-90': 'cima', '-45': 'diag_cima', 0: 'lado', 45: 'diag_baixo', 90: 'baixo' }[a];
    efeito('curupira', nome, [0, 0.06].map(t => folhaDirecao(a, t)), 12, true, [7, 7], 'olhando para a direita; espelhar para a esquerda');
  }
  // onça do Instinto Selvagem nas três miras do especial, todas no mesmo recorte (mesmo centro)
  const oncaEm = (t, ang) => {
    const cam = nova(); cam.colar(oncaPixel(t), C0.x - 10, C0.y - 10);
    return ang === -90 ? girar90(cam, 3) : ang ? girarLivre(cam, ang) : cam;
  };
  efeitosJuntos('curupira', [['onca', 0], ['onca_diag_cima', -45], ['onca_cima', -90]].map(([nome, ang]) =>
    [nome, [0, 0.07].map(t => oncaEm(t, ang)), 12, true, 'olhando para a direita; espelhar para a esquerda']));
  efeito('curupira', 'acerto', seq(6, (c, x, y, u, k) => acertoPx(c, x, y, u, k)), 20, false, [C0.x, C0.y], 'onde o tiro bate no chefe; simétrico, não gira');
}
const NQ_EXP = { parado: 12, correr: 6, atacar: 4, atacar_correndo: 6, derrota: 22, atirar_cima: 4, atirar_diag_cima: 4, atirar_diag_baixo: 4, correr_atirar_diag_cima: 6, agachado_atirar: 4, ar_atirar_cima: 4, ar_atirar_diag_cima: 4, ar_atirar_lado: 4, ar_atirar_diag_baixo: 4, ar_atirar_baixo: 4 };

/* ---------- efeitos (quadros soltos) ---------- */
function efeito(pasta, nome, camadas, fps, loop, centro, nota) {
  // recorta todos os quadros na mesma caixa, para o centro não pular entre um e outro
  let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
  for (const c of camadas) if (c.x1 >= 0) { x0 = Math.min(x0, c.x0); y0 = Math.min(y0, c.y0); x1 = Math.max(x1, c.x1); y1 = Math.max(y1, c.y1); }
  const W = x1 - x0 + 1, H = y1 - y0 + 1;
  const quadros = camadas.map(c => { const t = document.createElement('canvas'); t.width = W; t.height = H; t.getContext('2d').drawImage(c.paraTela(), x0, y0, W, H, 0, 0, W, H); return png(t); });
  saida.efeitos[pasta + '/' + nome] = { pasta, nome, fps, loop, tamanho: [W, H], centro: [centro[0] - x0, centro[1] - y0], quadros, ...(nota ? { nota } : {}) };
}
// vários efeitos recortados na mesma caixa (o centro fica no mesmo pixel em todos): lista de
// [nome, camadas, fps, loop, nota], desenhados em volta de C0
function efeitosJuntos(pasta, lista) {
  let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
  for (const [, camadas] of lista) for (const c of camadas) if (c.x1 >= 0) { x0 = Math.min(x0, c.x0); y0 = Math.min(y0, c.y0); x1 = Math.max(x1, c.x1); y1 = Math.max(y1, c.y1); }
  const W = x1 - x0 + 1, H = y1 - y0 + 1;
  for (const [nome, camadas, fps, loop, nota] of lista) {
    const quadros = camadas.map(c => { const t = document.createElement('canvas'); t.width = W; t.height = H; t.getContext('2d').drawImage(c.paraTela(), x0, y0, W, H, 0, 0, W, H); return png(t); });
    saida.efeitos[pasta + '/' + nome] = { pasta, nome, fps, loop, tamanho: [W, H], centro: [C0.x - x0, C0.y - y0], quadros, ...(nota ? { nota } : {}) };
  }
}
// gira uma camada desenhada em volta de C0 (graus, negativo = anti-horário na tela), pixel mais
// perto: só para efeitos de energia, que não têm contorno fino para quebrar
function girarLivre(cam, graus) {
  const n = nova(), r = -graus * Math.PI / 180, c = Math.cos(r), s = Math.sin(r);
  for (const [x, y] of cam.pixels(12)) {
    const dx = x + 0.5 - C0.x, dy = y + 0.5 - C0.y;
    const cor = cam.get(Math.floor(C0.x + dx * c - dy * s), Math.floor(C0.y + dx * s + dy * c));
    if (cor) n.set(x, y, cor);
  }
  return n;
}
// desenha um efeito centrado no meio da arena e devolve a camada
const C0 = pt(240, 135);
const em = fn => { const cam = nova(); fn(cam, C0.x, C0.y); return cam; };
const seq = (n, fn) => Array.from({ length: n }, (_, k) => em((cam, x, y) => fn(cam, x, y, k / n, k)));
function girar90(cam, vezes) {
  let c = cam;
  for (let v = 0; v < vezes; v++) {
    const n = nova();
    for (const [x, y] of c.pixels()) n.set(C0.x - (y - C0.y), C0.y + (x - C0.x), c.get(x, y));
    c = n;
  }
  return c;
}

/* ---------- chefes ----------
   Cada animação pega um trecho [s0, s1] de um estado da página (ou um s fixo com o tempo correndo),
   desenha só o corpo (os projéteis viram efeitos à parte) e trava o chefe no lugar: quem anda,
   pula ou desce na arena é o código. depois = true inclui efeitos presos ao corpo (estrelas, chip). */
function exportarChefe(B, desenhar, ancoraDe, lista, pontosDe) {
  const anims = lista.map(([nome, e, s0, s1, fps, loop, op = {}]) => {
    const n = op.n || Math.max(1, Math.round((s1 - s0) * fps));
    op.antes?.();
    const quadros = Array.from({ length: n }, (_, k) => {
      const u = loop ? k / n : (n === 1 ? 0 : k / (n - 1));
      const s = op.sFixo ?? mix(s0, s1, u), t = op.sFixo !== undefined ? mix(s0, s1, u) : s;
      const q = B.estados[e].quadro(s, t);
      op.ajuste?.(q.R);
      const cam = nova(), info = desenhar(cam, q.R, t);
      if (op.depois && q.depois) q.depois(cam, info);
      return { cam, pontos: pontosDe(info) };
    });
    op.fim?.();
    return { nome, quadros, fps, loop, nota: op.nota };
  });
  montarFolha(B.id, ancoraDe, anims);
}
const noLugar = X => R => { R.X = X; R.x = 0; R.sx = 1; };
// igual, mas mantém o deslocamento pequeno do quadro (tranco, tremida, recuo do golpe)
const tremendoNoLugar = aj => R => { const dx = R.x; aj(R); R.x = dx; };

function exportarMula() {
  const B = CHEFES_PX.find(b => b.id === 'mula'), X = 240, aj = noLugar(X), ajT = tremendoNoLugar(aj);
  exportarChefe(B, (cam, R, t) => mulaPx(cam, R, t, null), pt(X, CHAO_PX), [
    ['idle', 'idle', 0, 2.4, 12, true, { ajuste: aj }],
    ['aviso_bolas', 'bolas', 0, 0.5, 12, false, { ajuste: aj, nota: 'abaixa o peito até a altura das bolas' }],
    ['bolas', 'bolas', 0.55, 1.0, 12, true, { ajuste: aj, nota: 'um coice por bola: recomeçar a cada tiro' }],
    ['fim_bolas', 'bolas', 2.0, 2.5, 12, false, { ajuste: aj }],
    ['aviso_bolas_alto', 'bolas_alto', 0, 0.5, 12, false, { ajuste: aj, nota: 'Expert: abaixa só um pouco, pescoço esticado para a frente (bola na altura do peito)' }],
    ['bolas_alto', 'bolas_alto', 0.55, 1.0, 12, true, { ajuste: aj, nota: 'um coice por bola alta: recomeçar a cada tiro' }],
    ['fim_bolas_alto', 'bolas_alto', 2.0, 2.5, 12, false, { ajuste: aj }],
    ['bolas_sobe', 'bolas_troca', 0, 0.25, 12, false, { ajuste: aj, nota: 'no meio da rajada: da pose baixa para a alta' }],
    ['bolas_desce', 'bolas_troca', 0.25, 0.5, 12, false, { ajuste: aj, nota: 'no meio da rajada: da pose alta para a baixa' }],
    ['aviso_pisoteio', 'pisoteio', 0, 0.55, 12, false, { ajuste: aj }],
    ['pisoteio_alto', 'pisoteio', 0.55, 0.85, 12, true, { ajuste: aj, nota: 'segura no alto tremendo; dura o resto do aviso' }],
    ['pisoteio', 'pisoteio', 0.85, 1.5, 12, false, { ajuste: aj, nota: 'a onda de fogo sai no quadro 2' }],
    ['aviso_investida', 'investida', 0, INVESTIDA_AVISO, 12, false, { ajuste: aj, depois: true, nota: 'agacha e raspa a pata da frente na terra duas vezes; dura o aviso_investida' }],
    ['galope', 'investida', 1.15, 1.15 + 1 / 4.5, 27, true, { ajuste: aj, n: 6 }],
    ['batida', 'investida', 1.7, 1.95, 12, false, { ajuste: aj, depois: true }],
    ['tonta', 'investida', 2.0, 2.6, 12, true, { ajuste: aj, depois: true, nota: 'janela de punição' }],
    ['trote', 'investida', 2.8, 2.8 + 1 / 2.6, 16, true, { ajuste: aj, n: 6, nota: 'voltando ao lugar; o código espelha' }],
    ['aviso_meteoros', 'meteoros', 0, 0.5, 12, false, { ajuste: aj }],
    ['meteoros', 'meteoros', 0.5, 1.1, 12, true, { ajuste: aj, nota: 'cada pedra sai da ponta do fogo' }],
    ['cansada', 'meteoros', 0, 1.0, 12, true, { ajuste: aj, sFixo: 2.2 }],
    ['derrota', 'derrota', 0, 3.6, 10, false, { ajuste: aj, depois: true }],
    ['transicao', 'transicao', 0, 2.0, 12, false, { ajuste: ajT, depois: true, nota: 'troca de fase: empina, o fogo cresce e pisa levantando poeira (quadro 17)' }],
    ['dano', 'dano', 0, 0.33, 12, false, { ajuste: ajT, depois: true, nota: 'começa do idle e volta perto dele' }]
  ], info => ({ boca: info.boca, ponta_fogo: info.pontaFogo, frente: info.frente }));
  efeito('mula', 'bola_fogo', [0, 0.08, 0.16, 0.24].map(t => em((c, x, y) => bolaFogoPx(c, x, y, 4.5, t))), 12, true, [C0.x, C0.y], 'anda para a esquerda; espelhar para a direita');
  efeito('mula', 'onda_fogo', [0, 0.08, 0.16, 0.24].map(t => em((c, x, y) => { for (let i = 0; i < 3; i++) chamaPx(c, x - 7 + i * 7, y, 270 + i * 8, 9, 16 - i * 4, t + i, { n: 3, vel: 16 }); })), 12, true, [C0.x, C0.y], 'base no chão (centro = ponto de apoio)');
  efeito('mula', 'rocha', seq(8, (c, x, y, u) => desenharRocha(c, x, y, u * TAU / 3, true)), 12, true, [C0.x, C0.y], 'subindo');
  efeito('mula', 'rocha_caindo', seq(4, (c, x, y, u) => desenharRocha(c, x, y, u * 0.33, true, true)), 12, true, [C0.x, C0.y]);
  efeito('mula', 'sombra_meteoro', seq(8, (c, x, y, u) => aviso(() => { elipse(c, x, y, 2 + 9 * u, 1 + 1.5 * u, '#3A2324'); anelAviso(c, x, y, 4 + 10 * u, 2 + 2 * u, u * 2, PM.fogo2); })), 8, false, [C0.x, C0.y], 'aviso no chão; tocar durante o tempo de queda');
  efeito('mula', 'brilho_meteoro', seq(12, (c, x, y, u, k) => brilhoMeteoroPx(c, x, y, (Math.floor(k / 2) + 1) / 6, k % 2)), 12, false, [C0.x, C0.y], 'brilho no céu antes do meteoro: 6 forças × 2 piscadas (quadro = 2 × força + piscada)');
  efeito('mula', 'explosao', seq(8, (c, x, y, u) => explosaoPx(c, x, y, u, 15)), 24, false, [C0.x, C0.y]);
  efeito('mula', 'fogo_chao', [0, 0.08, 0.16, 0.24].map(t => em((c, x, y) => chamaPx(c, x, y, 270, 10, 9, t, { n: 3 }))), 12, true, [C0.x, C0.y], 'base no chão');
  efeito('mula', 'poeira', seq(6, (c, x, y, u) => poeiraPx(c, x, y, u)), 15, false, [C0.x, C0.y], 'base no chão');
}
function exportarCuca() {
  const B = CHEFES_PX.find(b => b.id === 'cuca'), X = 240, aj = noLugar(X), ajT = tremendoNoLugar(aj);
  exportarChefe(B, (cam, R, t) => cucaPx(cam, R, t, null), pt(X, CHAO_PX), [
    ['idle', 'idle', 0, 2.4, 12, true, { ajuste: aj }],
    ['aviso_ceu', 'ceu', 0, 0.75, 12, false, { ajuste: aj, depois: true, nota: 'ergue a garra para o céu e a bola verde cresce nela; segura no último quadro até o fim do aviso' }],
    ['ceu', 'ceu', 0.75, 1.25, 12, false, { ajuste: aj, depois: true, nota: 'desce o braço apontando para o Curupira; as bolas aparecem no alto da tela' }],
    ['fim_ceu', 'ceu', 1.6, 2.1, 12, false, { ajuste: aj }],
    ['aviso_pocao', 'pocao', 0, 0.75, 12, false, { ajuste: aj, depois: true, nota: 'tira a poção do cinto e chacoalha rindo' }],
    ['pocao', 'pocao', 0.75, 0.9, 12, false, { ajuste: aj, nota: 'arremesso; o frasco sai da garra' }],
    ['fim_pocao', 'pocao', 1.5, 2.0, 12, false, { ajuste: aj }],
    ['aviso_bote', 'bote', 0, 0.6, 12, false, { ajuste: aj, nota: 'agacha com a bocarra aberta' }],
    ['mergulho', 'bote', 0.6, 0.9, 16, false, { ajuste: aj, nota: 'sai do chão com os braços para a frente e cai de barriga; o código já move' }],
    ['bote', 'bote', 0, 0.7, 12, true, { ajuste: aj, sFixo: 1.0, nota: 'deslizando de barriga; o código move' }],
    ['levantar', 'bote', 1.6, 1.95, 12, false, { ajuste: aj }],
    ['andar', 'bote', 2.2, 2.2 + TAU / 5, 12, true, { ajuste: aj, nota: 'voltando ao lugar; o código espelha' }],
    ['aviso_ninar', 'ninar', 0, 0.35, 12, false, { ajuste: aj }],
    ['ninar', 'ninar', 0, TAU / 4, 12, true, { ajuste: aj, sFixo: 1.5, nota: 'cantando; as notas saem da boca' }],
    ['fim_ninar', 'ninar', 2.9, 3.3, 12, false, { ajuste: aj }],
    ['aviso_troncos', 'troncos', 0, 0.75, 12, false, { ajuste: aj, depois: true, nota: 'agacha e enfia as garras na terra, brilho verde; segura no último quadro até o fim do aviso' }],
    ['troncos', 'troncos', 0.75, 1.0, 12, false, { ajuste: aj, depois: true, nota: 'arranca as garras para cima; os troncos sobem no quadro 1' }],
    ['fim_troncos', 'troncos', 1.5, 2.0, 12, false, { ajuste: aj }],
    ['derrota', 'derrota', 0, 3.6, 10, false, { ajuste: aj, depois: true }],
    ['transicao', 'transicao', 0, 2.0, 12, false, { ajuste: ajT, depois: true, nota: 'troca de fase: ergue as garras e gargalha, bolas verdes girando' }],
    ['dano', 'dano', 0, 0.33, 12, false, { ajuste: ajT, depois: true, nota: 'começa do idle e volta perto dele' }]
  ], info => ({ garra: info.mao[0], boca: info.boca }));
  efeito('cuca', 'feitico', [0, 0.08, 0.16, 0.24].map(t => em((c, x, y) => orbePx(c, x, y, 6.5, t))), 12, true, [C0.x, C0.y]);
  const fr = em((c, x, y) => frascoPx(c, pt(x, y), PCU.roxo, 0, true));
  efeito('cuca', 'feitico_estouro', seq(6, (c, x, y, u) => explosaoPx(c, x, y, u, 9, [PCU.magia, PCU.magiaL, PM.branco], PCU.magiaO)), 20, false, [C0.x, C0.y], 'bola do céu estourando (tiro ou chão)');
  efeito('cuca', 'espinheiro', [em((c, x) => espinheiroPx(c, x, 0))], 1, false, [C0.x, CHAO_PX], 'Expert: trecho que emenda de lado (repetir); base na linha do chão; cresce para a direita');
  efeito('cuca', 'espinheiro_ponta', [em((c, x) => espinheiroPx(c, x, 0, true))], 1, false, [C0.x, CHAO_PX], 'ponta do espinheiro (vai na frente do trecho); cresce para a direita');
  efeito('cuca', 'pocao_veneno', [0, 1, 2, 3].map(v => girar90(fr, v)), 12, true, [C0.x, C0.y], 'girando no voo');
  const frA = em((c, x, y) => frascoPx(c, pt(x, y), '#3B82C4', 0, true));
  efeito('cuca', 'pocao_lentidao', [0, 1, 2, 3].map(v => girar90(frA, v)), 12, true, [C0.x, C0.y], 'girando no voo');
  efeito('cuca', 'poca_veneno', seq(6, (c, x, y, u) => pocaPx(c, x, 18, u * 2.5)), 8, true, [C0.x, CHAO_PX], 'centro na linha do chão');
  efeito('cuca', 'poca_lentidao', seq(6, (c, x, y, u) => pocaPx(c, x, 18, u * 2.5, ['#1C2A58', '#3B82C4', '#8CC0EC'])), 8, true, [C0.x, CHAO_PX], 'centro na linha do chão');
  efeito('cuca', 'vidro_quebrando', seq(6, (c, x, y, u) => explosaoPx(c, x, y, u, 10, [PCU.roxo, PCU.roxoL, PM.branco], PCU.roxoD)), 20, false, [C0.x, C0.y]);
  efeito('cuca', 'nota', [0, 1, 2, 3].map(k => em((c, x, y) => notaPx(c, x, y, k, 0))), 6, true, [C0.x, C0.y]);
  // troncos com espinhos: um quadro por estado de dano (inteiro, trincado, quase quebrando)
  efeito('cuca', 'tronco', [0, 1, 2].map(d => em((c, x) => troncoCucaPx(c, x, TRONCO_ALT, d, 0))), 1, false, [C0.x, CHAO_PX], 'quadro = estado de dano (0, 1, 2); base na linha do chão; o código faz subir e afundar');
  efeito('cuca', 'tronco_racha', seq(12, (c, x, y, u) => rachaduraPx(c, x, u, u * 1.2)), 12, false, [C0.x, CHAO_PX], 'a terra rachando durante o aviso (o código ajusta o fps ao aviso)');
  efeito('cuca', 'tronco_brilho', seq(12, (c, x, y, u) => brilhoTroncoPx(c, x, u, u * 1.2)), 12, false, [C0.x, CHAO_PX], 'aviso: luz verde subindo do chão onde o tronco vai nascer (o código ajusta o fps ao aviso; mistura aditiva)');
  efeito('cuca', 'tronco_terra', seq(7, (c, x, y, u) => terraTroncoPx(c, x, u)), 20, false, [C0.x, CHAO_PX], 'terra espirrando quando o tronco sobe');
  efeito('cuca', 'tronco_quebra', seq(10, (c, x, y, u) => quebraTroncoPx(c, x, u)), 20, false, [C0.x, CHAO_PX], 'lascas voando quando o tronco quebra');
}
function exportarBoto() {
  const B = CHEFES_PX.find(b => b.id === 'boto'), X = 240, aj = noLugar(X), ajT = tremendoNoLugar(aj);
  const ajSalto = R => { aj(R); R.y = 0; };
  // animação com água desenhada (gotas, respingo, o espiráculo espirrando): sai duas vezes, com a
  // água do Solimões (margem direita, o nome normal) e com a do rio Negro ("_azul", margem
  // esquerda). O código escolhe pelo lado do Boto (boto.gd, animacao()).
  const comAgua = ([nome, e, s0, s1, fps, loop, op]) => [
    [nome, e, s0, s1, fps, loop, { ...op, antes: () => usarAguaBoto('barro'), fim: () => usarAguaBoto(null), nota: (op.nota ? op.nota + ' ' : '') + '(água do Solimões, margem direita)' }],
    [nome + '_azul', e, s0, s1, fps, loop, { ...op, antes: () => usarAguaBoto('azul'), fim: () => usarAguaBoto(null), nota: 'igual, com a água do rio Negro (margem esquerda)' }]
  ];
  const A = BOTO_APAIXONADO;
  exportarChefe(B, (cam, R, t) => botoPx(cam, R, t), pt(X, AGUA_Y), [
    ['idle', 'idle', 0, 2.4, 12, true, { ajuste: aj }],
    ...comAgua(['aviso_jato', 'jato', 0, 0.8, 12, false, { ajuste: aj, depois: true, nota: 'incha e puxa gotas para o bico' }]),
    ['jato', 'jato', 0, 0.5, 12, true, { ajuste: aj, sFixo: 1.2, nota: 'boca aberta; o jato sai reto do bico' }],
    ['fim_jato', 'jato', 1.9, 2.4, 12, false, { ajuste: aj }],
    ['aviso_beijos', 'beijos', 0, A + 0.45, 12, false, { ajuste: aj, depois: true, nota: 'olha o Curupira apaixonado (olho de coração) e faz bico' }],
    ['beijos', 'beijos', A + 0.45, A + 0.9, 12, true, { ajuste: aj, nota: 'um beijo por volta' }],
    ['fim_beijos', 'beijos', A + 2.0, A + 2.4, 12, false, { ajuste: aj }],
    ['aviso_chapeu', 'chapeu', 0, 0.55, 12, false, { ajuste: aj, nota: 'pega o chapéu da cabeça, tira e puxa o braço para trás, na altura do arremesso' }],
    ['segura_chapeu', 'chapeu', 0, TAU / 40, 12, true, { ajuste: aj, sFixo: 0.6, n: 4, nota: 'segura o chapéu atrás, tremendo; dura o resto do aviso' }],
    ['arremesso', 'chapeu', 0.75, 0.95, 12, false, { ajuste: aj, n: 3, nota: 'solta no último quadro: o chapéu sai da ponta da nadadeira (ponto "nadadeira")' }],
    ...comAgua(['fim_arremesso', 'chapeu', 1.0, 1.25, 12, false, { ajuste: aj, nota: 'o braço acompanha e para esticado na frente' }]),
    ...comAgua(['sem_chapeu', 'chapeu', 0, 0.5, 12, true, { ajuste: aj, sFixo: 1.5, nota: 'esperando o chapéu voltar, com a nadadeira esticada na altura da volta (ponto "nadadeira"); o espiráculo espirra' }]),
    ...comAgua(['pega_chapeu', 'chapeu', 2.4, 2.95, 12, false, { ajuste: aj, nota: 'pega no quadro 0, na ponta da nadadeira, e põe na cabeça' }]),
    ['mergulho', 'salto', 0, 0.45, 12, false, { ajuste: aj, nota: 'toma ar e afunda; no jogo o código afunda ele inteiro' }],
    ['salto', 'salto', 0.45, 1.5, 12, false, { ajuste: ajSalto, nota: 'só o giro; o arco do salto é do código' }],
    ['emergir', 'salto', 3.15, 3.5, 12, false, { ajuste: aj }],
    ['aviso_rasante', 'rasante', 0, 0.55, 12, false, { ajuste: aj, nota: 'deita na diagonal e bate a cauda; os respingos são do código, na linha d\'água' }],
    ['rasante', 'rasante', 0, 2 / 3, 12, true, { ajuste: ajSalto, sFixo: 1.0, n: 8, nota: 'voando deitado; o caminho é do código. Sem as gotas da galeria: elas aumentariam a caixa de dano' }],
    ...comAgua(['derrota', 'derrota', 0, 3.6, 10, false, { ajuste: aj, depois: true }]),
    ...comAgua(['transicao', 'transicao', 0, 2.0, 12, false, { ajuste: ajT, depois: true, nota: 'troca de fase: sobe girando da água, no lugar (a âncora fica na linha d\'água)' }]),
    ['dano', 'dano', 0, 0.33, 12, false, { ajuste: ajT, depois: true, nota: 'começa do idle e volta perto dele' }]
  ], info => ({ bico: info.bico, nadadeira: info.fin, olho: info.olho }));
  // jato: pedaço do meio (repete na horizontal), boca e ponta, e a bola d'água (as bolhas), na cor da
  // água de cada margem (o código escolhe pelo lado do Boto)
  for (const cor of Object.keys(AGUA_JATO)) {
    usarAguaBoto(cor);
    efeito('boto', 'jato_meio_' + cor, [0, 1, 2, 3].map(k => em((c, x, y) => {
      for (let i = 0; i < 18; i++) { const xx = x - 9 + i; for (let d = -3; d <= 3; d++) c.set(xx, y + d, Math.abs(d) === 3 ? PBO.aguaO : d >= 2 ? PBO.aguaD : PBO.agua); if ((i + k * 2) % 9 < 3) c.set(xx, y - 2 + ((i + k * 2) % 9 === 2 ? 1 : 0), PBO.aguaL); }
    })), 16, true, [C0.x, C0.y], 'emendar lado a lado (18 px); rolar os quadros dá o movimento');
    efeito('boto', 'jato_ponta_' + cor, [0, 0.1, 0.2, 0.3].map(t => em((c, x, y) => { const b = nova(); b.disco(x, y, 4.5, PBO.agua); b.disco(x - 1, y - 1.5, 1.8, PBO.aguaL); c.colar(b.contornar(PBO.aguaO)); for (let i = 0; i < 3; i++) gotaPx(c, x - 4 - i * 3, y - 5 - ((t * 5 + i * 0.3) % 1) * 10); })), 12, true, [C0.x, C0.y]);
    efeito('boto', 'bola_agua_' + cor, seq(6, (c, x, y, u) => { const b = nova(); b.disco(x, y, 1 + 5 * u, PBO.agua); b.disco(x - 1, y - 1.5, 2 * u, PBO.aguaL); c.colar(b.contornar(PBO.aguaO)); }), 8, false, [C0.x, C0.y], 'aviso no bico; cresce durante o aviso');
  }
  usarAguaBoto(null);
  efeito('boto', 'gota', [em((c, x, y) => gotaPx(c, x, y))], 1, false, [C0.x, C0.y]);
  efeito('boto', 'coracao', [0, 0.2].map(t => em((c, x, y) => coracaoPx(c, x, y, t))), 6, true, [C0.x, C0.y]);
  efeito('boto', 'coracao_estoura', seq(4, (c, x, y, u) => coracaoPx(c, x, y, 0, 0.15 + u)), 16, false, [C0.x, C0.y]);
  efeito('boto', 'chapeu', seq(8, (c, x, y, u) => chapeuPx(c, x, y, u * 360, 0)), 16, true, [C0.x, C0.y], 'girando no voo');
  efeito('boto', 'respingo', seq(6, (c, x, y, u) => respingoPx(c, x, y, u)), 15, false, [C0.x, C0.y], 'na linha da água');
  // a água em volta dele: duas camadas (atrás e na frente do corpo), uma para cada margem
  for (const [cor, P] of Object.entries(AGUA_BOTO_PALETAS)) {
    for (const camada of ['atras', 'frente'])
      efeito('boto', `agua_${camada}_${cor}`, seq(AGUA_BOTO_QUADROS, (c, x, y, u) => aguaBotoPx(c, x, y, u, P, camada)), 12, true, [C0.x, C0.y], 'centro na linha d\'água, no x do Boto');
    efeito('boto', `agua_respingo_${cor}`, seq(8, (c, x, y, u) => aguaRespingoPx(c, x, y, u, P)), 16, false, [C0.x, C0.y], 'centro na linha d\'água');
    efeito('boto', `agua_borbulha_${cor}`, seq(8, (c, x, y, u) => aguaBorbulhaPx(c, x, y, u, P)), 12, true, [C0.x, C0.y], 'mergulhado inteiro, antes do salto; centro na linha d\'água');
  }
  // aviso do jato: JATO_CRESCENDO_NIVEIS tamanhos, duas variantes cada (quadro = nível × 2 + variante)
  for (const cor of Object.keys(AGUA_JATO)) {
    usarAguaBoto(cor);
    efeito('boto', 'jato_crescendo_' + cor, Array.from({ length: JATO_CRESCENDO_NIVEIS * 2 }, (_, q) => em((c, x, y) => jatoCrescendoPx(c, x, y, Math.floor(q / 2) / (JATO_CRESCENDO_NIVEIS - 1), q % 2))), 12, false, [C0.x, C0.y], 'centro no bico; aponta para a esquerda; o código escolhe o quadro pelo tempo do aviso');
  }
  usarAguaBoto(null);
}
function exportarMaquina() {
  const B = CHEFES_PX.find(b => b.id === 'maquina'), X = 240;
  // a âncora é o ponto do trilho no teto: o braço e a descida já estão no desenho
  const aj = R => { const dx = X - R.X; R.X = X; R.cx += dx; };
  const lista = [
    ['idle', 'idle', 0, 2.4, 12, true, { ajuste: aj }],
    ['aviso_laser', 'laser', 0, 0.4, 12, false, { ajuste: aj, nota: 'a lente abre; a linha de mira é do código' }],
    ['mirando', 'laser', 0, 0.5, 12, true, { ajuste: aj, sFixo: 0.8 }],
    ['laser', 'laser', 0, 0.3, 20, true, { ajuste: aj, sFixo: 1.6, nota: 'disparando; o feixe sai da lente' }],
    ['fim_laser', 'laser', 2.0, 2.3, 12, false, { ajuste: aj }],
    ['aviso_bombas', 'bombas', 0, 0.4, 12, false, { ajuste: aj, nota: 'recolhe para o alto' }],
    ['bombas', 'bombas', 0, 1.0, 12, true, { ajuste: aj, sFixo: 1.0 }],
    ['fim_bombas', 'bombas', 2.4, 2.9, 12, false, { ajuste: aj }],
    ['aviso_pistoes', 'pistoes', 0, 0.5, 12, false, { ajuste: aj }],
    ['pistoes', 'pistoes', 0, 1.0, 12, true, { ajuste: aj, sFixo: 1.0 }],
    ['descer', 'varredura', 0, 0.5, 12, false, { ajuste: aj, nota: 'desce até a altura do Curupira' }],
    ['varredura', 'varredura', 0, 0.5, 12, true, { ajuste: aj, sFixo: 1.2, nota: 'laser reto' }],
    ['varredura_chao', 'varredura', 0, 0.5, 12, true, { ajuste: aj, sFixo: 2.5, nota: 'lente apontada para o chão' }],
    ['subir', 'varredura', 3.0, 3.6, 12, false, { ajuste: aj }],
    ['derrota', 'derrota', 0, 3.8, 10, false, { ajuste: aj, depois: true, nota: 'nasce um broto da rachadura' }],
    ['transicao', 'transicao', 0, 2.0, 12, false, { ajuste: aj, depois: true, nota: 'troca de fase: treme, abre as abas, a lente brilha e os cabos soltam faíscas' }],
    ['dano', 'dano', 0, 0.33, 12, false, { ajuste: aj, depois: true, nota: 'começa do idle e volta perto dele' }]
  ];
  // estágio 2 (da primeira troca de fase em diante): a mesma lista com o sufixo _2, estragada
  // (sem o painel, com o fio dando choque e o olho mais vermelho). A derrota já é estragada, e a
  // transicao_2 é a segunda troca do Expert, que começa estragada.
  const estragada = R => { aj(R); R.estagio = 2; };
  for (const [nome, e, s0, s1, fps, loop, op = {}] of lista.slice()) {
    if (nome === 'derrota') continue;
    if (nome === 'transicao') lista.push(['transicao_2', 'transicao_2', s0, s1, fps, loop, { ...op, nota: 'segunda troca de fase (Expert): já estragada' }]);
    else lista.push([nome + '_2', e, s0, s1, fps, loop, { ...op, ajuste: estragada, nota: 'fase 2: estragada' + (op.nota ? '; ' + op.nota : '') }]);
  }
  exportarChefe(B, (cam, R, t) => maquinaPx(cam, R, t), pt(X + 22, MAQ_TETO), lista, info => ({ lente: info.lente }));
  efeito('maquina', 'laser_meio', [0, 1, 2, 3].map(k => em((c, x, y) => laserPx(c, pt(x - 8, y), pt(x + 7, y), 2.4, k / 30))), 20, true, [C0.x, C0.y], 'emendar lado a lado (16 px)');
  efeito('maquina', 'laser_impacto', seq(4, (c, x, y, u) => { explosaoPx(c, x, y, u * 0.5, 7, [PMQ.laser, PMQ.laserL, PM.branco], PMQ.laserD); faiscasPx(c, x, y, u, 6, 3); }), 16, true, [C0.x, C0.y]);
  efeito('maquina', 'bomba', [0, 0.1, 0.2, 0.3].map(t => em((c, x, y) => bombaPx(c, x, y, t, true))), 8, true, [C0.x, C0.y], 'em fps 8 pisca devagar; no fim do aviso subir para 16');
  // drone-míssil (segunda vida): voando e no aviso, recortados juntos (mesmo centro)
  efeitosJuntos('maquina', [
    ['drone', [0, 1, 2, 3].map(k => em((c, x, y) => dronePx(c, x, y, k, false))), 16, true, 'hélice girando; o jogo inclina pela velocidade'],
    ['drone_aviso', [0, 1, 2, 3].map(k => em((c, x, y) => dronePx(c, x, y, k, true))), 16, true, 'lente piscando rápido antes de sair']
  ]);
  efeito('maquina', 'explosao', seq(8, (c, x, y, u) => explosaoPx(c, x, y, u, 16, [PM.fogo3, PM.fogo6, PM.branco])), 24, false, [C0.x, C0.y]);
  efeito('maquina', 'alcapao', seq(4, (c, x, y, u) => alcapaoPx(c, x, (u + 0.25))), 12, false, [C0.x, MAQ_TETO], 'abrindo; o centro fica na linha do teto');
  efeito('maquina', 'placa', seq(6, (c, x, y, u) => placaPx(c, x, 15 * Math.sin((u + 1 / 12) * Math.PI))), 20, false, [C0.x, CHAO_PX], 'sobe e desce; centro na linha do chão');
  efeito('maquina', 'faiscas', seq(6, (c, x, y, u) => faiscasPx(c, x, y, u, 8, 1)), 15, false, [C0.x, C0.y]);
}
function exportarArenas() {
  for (const id of Object.keys(ARENAS_PX)) {
    const quadros = Array.from({ length: QUADROS_ARENA }, (_, k) => ARENAS_PX[id].quadro(k * LACO_ARENA / QUADROS_ARENA));
    saida.arenas[id] = {
      fps: QUADROS_ARENA / LACO_ARENA, fundo: quadros.map(q => png(q.cam.paraTela())),
      frente: quadros[0].frente ? quadros.map(q => png(q.frente.paraTela())) : null,
      chao_y: CHAO_PX, curupira_x: ARENAS_PX[id].x
    };
  }
}

/* ---------- mapa do mundo ---------- */
function exportarMapa() {
  // Curupira do mapa: parado (respira, 2 s) e andando (4 passos) nas 5 direções; a esquerda é espelho
  const anims = [];
  for (const dir of CMAPA_DIRECOES) {
    anims.push({ nome: 'parado_' + dir, quadros: Array.from({ length: 8 }, (_, k) => ({ cam: curupiraMapaPx(dir, 0, k * 0.25) })), fps: 4, loop: true, nota: 'olhando para a direita; espelhar para a esquerda' });
    anims.push({ nome: 'andar_' + dir, quadros: [1, 2, 3, 4].map(p => ({ cam: curupiraMapaPx(dir, p, p * 0.125) })), fps: 8, loop: true });
  }
  montarFolha('curupira_mapa', CMAPA_ANCORA, anims);

  const quadros = Array.from({ length: QUADROS_MAPA }, (_, k) => mapaQuadro(k * LACO_MAPA / QUADROS_MAPA));
  // máscara de onde dá para andar: branco = chão livre
  const tela = document.createElement('canvas');
  tela.width = MAPA_W; tela.height = MAPA_H;
  const ctx = tela.getContext('2d'), im = ctx.createImageData(MAPA_W, MAPA_H);
  for (let i = 0; i < ANDA.length; i++) if (ANDA[i]) im.data.fill(255, i * 4, i * 4 + 4);
  ctx.putImageData(im, 0, 0);

  // Onde começa o tronco de uma árvore (linha do desenho; dela para baixo é tronco): o jogo deixa só
  // a copa transparente com o Curupira atrás, e o tronco continua inteiro. Subindo do pé, o tronco
  // é a parte estreita (as sapopemas e as raízes do pé podem ser largas); a copa começa na primeira
  // linha bem mais larga que ele. Árvore sem copa (pelada): nenhuma linha passa, fica toda tronco.
  // Mede do pé (ay) para cima: abaixo dele só tem a ponta das tábuas da frente, que é estreita e
  // enganava a conta.
  const linhaDoTronco = (cam, y0, y1, ay) => {
    const larg = y => { let n = 0; for (let x = cam.x0; x <= cam.x1; x++) if (cam.c[y * cam.W + x]) n++; return n; };
    const pe = Math.min(y1, ay - 2), h = pe - y0 + 1;
    let yMin = pe, wMin = Infinity;
    for (let y = pe; y >= pe - Math.floor(h * 0.6); y--) { const w = larg(y); if (w > 0 && w <= wMin) { wMin = w; yMin = y; } }
    for (let y = yMin; y >= y0; y--) if (larg(y) > Math.max(wMin * 2.2, wMin + 8)) return y + 1;
    return y0;
  };
  // objetos: todos os quadros num atlas só, empilhados em prateleiras
  const LARG_ATLAS = 2048, lista = [], blocos = [], porChave = new Map();
  for (const o of OBJETOS) {
    // o mesmo desenho (mesma chave) já está no atlas: só aponta para os mesmos quadros
    const igual = o.chave && porChave.get(o.chave);
    if (igual) {
      const item = { nome: o.nome, pos: [o.x, o.y], deslocamento: igual.deslocamento, tamanho: igual.tamanho, quadros: igual.quadros };
      if (o.mostrar) item.mostrar = o.mostrar;
      if (o.z !== null) item.z = o.z;
      if (o.transparente) { item.transparente = true; item.tronco = igual.tronco; }
      lista.push(item);
      continue;
    }
    // n quadros espalhados pelo laço de 2 s (o jogo mostra o quadro q·n/16 do relógio de 16)
    const n = o.animado ? o.quadros : 1;
    const qs = Array.from({ length: n }, (_, k) => objetoQuadro(o, k * LACO_MAPA / n));
    let x0 = Infinity, y0 = Infinity, x1 = -1, y1 = -1;
    for (const q of qs) if (q.cam.x1 >= 0) { x0 = Math.min(x0, q.cam.x0); y0 = Math.min(y0, q.cam.y0); x1 = Math.max(x1, q.cam.x1); y1 = Math.max(y1, q.cam.y1); }
    if (x1 < 0) continue;
    const w = x1 - x0 + 1, h = y1 - y0 + 1, item = { nome: o.nome, pos: [o.x, o.y], deslocamento: [x0 - qs[0].ax, y0 - qs[0].ay], tamanho: [w, h], quadros: [] };
    if (o.mostrar) item.mostrar = o.mostrar;
    if (o.z !== null) item.z = o.z;
    if (o.transparente) { item.transparente = true; item.tronco = linhaDoTronco(qs[0].cam, y0, y1, qs[0].ay) - qs[0].ay; }
    qs.forEach(q => blocos.push({ item, tela: q.cam.paraTela(), x0, y0, w, h }));
    lista.push(item);
    if (o.chave) porChave.set(o.chave, item);
  }
  let px = 0, py = 0, alturaLinha = 0;
  for (const b of blocos.sort((a, c) => c.h - a.h)) {
    if (px + b.w > LARG_ATLAS) { px = 0; py += alturaLinha + 1; alturaLinha = 0; }
    b.ax = px; b.ay = py; px += b.w + 1; alturaLinha = Math.max(alturaLinha, b.h);
  }
  const atlas = document.createElement('canvas');
  atlas.width = LARG_ATLAS; atlas.height = py + alturaLinha;
  const actx = atlas.getContext('2d');
  // a ordem dos quadros de cada objeto é a ordem em que foram gerados (o sort é estável por altura igual)
  for (const b of blocos) { actx.drawImage(b.tela, b.x0, b.y0, b.w, b.h, b.ax, b.ay, b.w, b.h); b.item.quadros.push([b.ax, b.ay]); }

  const v = p => [Math.round(p.x), Math.round(p.y)];
  saida.mapa = {
    fundo: quadros.map(q => png(q.cam.paraTela())),
    andavel: png(tela), objetos: png(atlas),
    dados: {
      tamanho: [MAPA_W, MAPA_H], fps: QUADROS_MAPA / LACO_MAPA, quadros: QUADROS_MAPA, escala_no_jogo: 4,
      inicio: v(MAPA_INICIO),
      entradas: Object.fromEntries(Object.entries(ENTRADAS).map(([id, e]) => [id, { centro: v(e.centro), raio: e.raio, volta: v(e.volta) }])),
      portao: { retangulo: PORTAO.retangulo, aviso: v(PORTAO.aviso), raio: PORTAO.raio },
      // barreiras que bloqueiam além do portão (a ponte alagada do Boto)
      barreiras: { fase3: { retangulo: BARREIRA_PONTE.retangulo, aviso: v(BARREIRA_PONTE.aviso), raio: BARREIRA_PONTE.raio } },
      conversas: Object.fromEntries(Object.entries(CRIATURAS).map(([id, c]) => [id, { centro: v(c.base), raio: c.raio, mostrar: 'concluiu:' + c.progresso }])),
      // o Saci (conversa e treino) e o gorro dele, perdido na mata
      saci: { centro: v(SACI.base), raio: SACI.raio, volta: v(SACI.volta) },
      gorro: { centro: v(GORRO_MAPA), raio: GORRO_RAIO },
      // perto da cerca da OGIREP a câmera sobe para mostrar a sede (ver CAMERA_OGIREP no mapa_px.js)
      camera: { retangulo: CAMERA_OGIREP.retangulo, desvio: CAMERA_OGIREP.desvio, borda: CAMERA_OGIREP.borda },
      // o tronco caído na trilha da fábrica: bloqueia até o gorro ser devolvido, e o redemoinho que leva ele
      tronco_trilha: { centro: v(TRONCO_TRILHA), poligono: TRONCO_TRILHA_POLI, fps: FPS_TRONCO_SOME },
      objetos: lista
    }
  };
}

/* ---------- cenas de abertura: quatro imagens paradas de 480×270 ---------- */
function exportarAbertura() {
  saida.abertura = ABERTURA_CENAS.map(cena => png(cena().paraTela()));
}

try {
  exportarCurupira(); exportarAtaquesJogador(); exportarMula(); exportarCuca(); exportarBoto(); exportarMaquina(); exportarArenas(); exportarMenu(); exportarHud(); exportarMapa(); exportarAbertura(); exportarDerrota(); exportarSaci(); exportarTutorial(); exportarBotoes();
  document.getElementById('saida').textContent = JSON.stringify(saida);
  document.title = 'pronto';
} catch (e) { document.getElementById('saida').textContent = 'ERRO ' + e.stack; }
