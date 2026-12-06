/* saci_px.js — o Saci, guia do tutorial. Mesmo jeito do Curupira (cabeça grande de 3/4 olhando
   para a direita, contorno escuro por peça), uma perna só, calção vermelho e o
   gorro vermelho caído para trás. Tem duas versões: com o gorro e sem ele (o gorro se perdeu na
   floresta; achar o gorro é um segredo do mapa). Some e aparece num redemoinho de poeira e folhas.

   saciPx(cam, R, t) desenha com os pés (o pé) em (R.X, R.Y). R vem de saciBase(t) e das poses
   abaixo; a folha do jogo sai em exportarSaci() (exportar.js) e o mapa usa saciMapa (mapa_px.js). */

const PSA = {
  contorno: '#24120E',
  cabelo: '#1C1212', cabeloL: '#4A3632', cabeloO: '#0C0606',
  gorro: '#E4342A', gorroS: '#A01E20', gorroL: '#FF7650', gorroLL: '#FFB890', gorroO: '#4A0A12',
  calcao: '#B02824', calcaoS: '#7A1A1A', calcaoL: '#D8463A', calcaoO: '#3A0A10', remendo: '#D8B070',
  poeira: '#CDB58A', poeiraL: '#E8D8B4', poeiraS: '#9C8458', folha: '#5E9A3A', folhaS: '#3E6E2A'
};
// a pele e os olhos do Saci no lugar dos do Curupira (o corpo e o rosto são os mesmos):
// pele mais escura e íris âmbar, bem mais clara que a pele (escura, a íris sumia junto com a pupila;
// cor de mel, sumia na pele, e o olho virava um risco branco)
const PELE_SACI = {
  peleO: '#2A1220', peleD: '#4A2420', peleS: '#6A3A24', pele: '#8C5536', peleL: '#B07246',
  iris: '#E39A22', irisL: '#FFD86A', sobr: '#160C0C', rubor: '#B04E3E'
};
function comPaletaSaci(fn) {
  const antes = {};
  for (const k in PELE_SACI) { antes[k] = PM[k]; PM[k] = PELE_SACI[k]; }
  const pele = { ...MAPA_PELE }, olho = { ...MAPA_OLHO };
  Object.assign(MAPA_PELE, { S: PM.pele, d: PM.peleS, D: PM.peleD, L: PM.peleL, e: PM.peleD, r: PM.pele });
  Object.assign(MAPA_OLHO, { G: PM.iris, g: PM.irisL, S: PM.pele });
  try { return fn(); } finally {
    Object.assign(PM, antes); Object.assign(MAPA_PELE, pele); Object.assign(MAPA_OLHO, olho);
  }
}
// rostos do Saci (mesmo jeito das expressões do Curupira, em curupira.js)
EXPR.saci = { boca: 'convencido', sob: { ang: -12, dy: -0.03 } };
EXPR.saci_oba = { boca: 'oba', sob: { ang: -12, dy: -0.03 } };
EXPR.saci_o = { boca: 'o', sob: { ang: -12, dy: -0.03 } };
EXPR.saci_rindo = { olho: 'feliz', boca: 'risada', sob: { ang: -14, dy: -0.06 }, rubor: true };
// bravo (quem deixou garrafa inteira), maroto (avisos da luta), susto (levou tiro) e tonto (perdeu)
EXPR.saci_bravo = { sup: 0.36, supAng: 24, pupila: 0.8, boca: 'dentes', sob: { ang: 30, dy: 0.08, curva: -0.01, grossa: 1.3 }, veia: true };
EXPR.saci_maroto = { sup: 0.3, supAng: 10, pupila: 0.9, boca: 'convencido', sob: { ang: 16, dy: 0.04, curva: 0.01, grossa: 1.15 } };
EXPR.saci_susto = { olho: 'arregalado', pupila: 0.7, boca: 'o', sob: { ang: -6, dy: -0.12, curva: 0.08 } };
EXPR.saci_tonto = { olho: 'espiral', boca: 'tonto', sob: { ang: -10, dy: -0.04, curva: 0.05 }, estrelas: true };

// pose parada: pulando num pé só, devagar (t em segundos; um pulinho a cada 0,5 s)
function saciBase(t) {
  const u = (t * 2) % 1, salto = Math.sin(u * Math.PI);
  return {
    X: 240, Y: CHAO_PX, gorro: true, pulo: salto * 3, aperta: u > 0.85 || u < 0.08 ? 1 : 0,
    olho: 'aberto', boca: 'convencido', braco: 'baixo', fala: 0, piscando: false, olhar: 0
  };
}

// caracóis: pontinhos claros soltos, em fileiras desencontradas (sem formar listras)
function caracoisPx(c) {
  for (const [x, y] of c.pixels()) {
    if (!c.get(x, y) || !c.get(x, y - 1) || !c.get(x - 1, y) || !c.get(x + 1, y)) continue;
    if (y % 2 === 0 && (x + (y % 4 === 0 ? 0 : 2)) % 4 === 0) c.set(x, y, PSA.cabeloL);
  }
}
// cabelo crespo curtinho: touca rente ao crânio com a borda de cima em caracóis
function cabeloSaciPx(cam, hx, hy, comGorro) {
  const c = new Camada(cam.W, cam.H);
  for (let x = 0; x < 19; x++) {
    const topo = TOPO_CABECA[x];
    if (topo < 0) continue;
    // até onde desce: nuca atrás, testa na frente (as sobrancelhas ficam na linha 6)
    const fim = x < 3 ? 11 : x < 5 ? 10 : x < 7 ? 6 : 4;
    const volume = 1 + (x % 3 === 1 ? 1 : 0);
    for (let y = topo - volume; y <= fim; y++) {
      if (comGorro && y < 4) continue;          // embaixo do gorro só aparece a nuca e a costeleta
      c.set(hx + x, hy + y, PSA.cabelo);
    }
  }
  // caracóis: pontinhos claros em xadrez espaçado
  caracoisPx(c);
  // borda de baixo da nuca recortada (não é uma linha reta)
  for (let x = 0; x < 6; x++) if (x % 2) c.apagar(hx + x, hy + (x < 3 ? 11 : x < 5 ? 10 : 6));
  cam.colar(c.contornar(PSA.cabeloO));
}

// gorro: faixa em volta da cabeça e a ponta caindo para trás, balançando com o pulo.
// Nada passa da faixa para baixo (a faixa fica na linha 3 da cabeça, acima das sobrancelhas).
// largura e alto: o tamanho (o do mapa, de frente, é um pouco menor)
function gorroSaciPx(cam, hx, hy, balanco, frente = false) {
  const g = new Camada(cam.W, cam.H), faixa = hy + 3;
  const base = pt(hx + 9.5, hy + 1), meio = pt(hx + (frente ? 10 : 9), hy - (frente ? 13 : 16));
  const ponta = pt(hx - (frente ? 4 : 6) - balanco * 0.3, hy + 2 + balanco);
  const curva = u => { const a = lerp(base, meio, u), b = lerp(meio, ponta, u); return lerp(a, b, u); };
  const N = 40, larg = u => mix(frente ? 19.5 : 19, 2.2, Math.pow(u, 0.5));
  for (let k = 0; k <= N; k++) { const u = k / N, p = curva(u); g.disco(p.x, p.y, larg(u) / 2, PSA.gorro); }
  for (const [x, y] of g.pixels()) if (y > faixa) g.apagar(x, y);
  // sombra na barriga da curva (embaixo e atrás) e brilho em cima
  const muda = [];
  for (const [x, y] of g.pixels()) {
    if (g.get(x, y) !== PSA.gorro) continue;
    if (!g.get(x, y + 1) && y < faixa - 1) muda.push([x, y, PSA.gorroS]);
    else if (!g.get(x - 1, y) && !g.get(x - 1, y + 1)) muda.push([x, y, PSA.gorroS]);
  }
  for (const [x, y, cor] of muda) g.set(x, y, cor);
  for (let k = 5; k < 27; k++) { const u = k / N, p = curva(u), w = larg(u); g.set(p.x + w * 0.15, p.y - w * 0.3, k > 9 && k < 16 ? PSA.gorroLL : PSA.gorroL); }
  // faixa dobrada na testa
  for (let x = hx; x <= hx + 19; x++) if (g.get(x, faixa) || g.get(x, faixa - 1)) {
    g.set(x, faixa, PSA.gorroS); g.set(x, faixa - 1, x > hx + 11 ? PSA.gorroL : PSA.gorro);
  }
  cam.colar(g.contornar(PSA.gorroO));
}

// calção vermelho no lugar da saia: só a barra da perna que tem desce; do outro lado, um remendo
function calcaoSaciPx(cam, q) {
  const c = new Camada(cam.W, cam.H), x0 = Math.round(q.x), y0 = Math.round(q.y);
  for (let y = y0 - 3; y <= y0 + 4; y++) for (let x = x0 - 6; x <= x0 + 5; x++) {
    if (y > y0 + 1 && (x < x0 - 3 || x > x0 + 3)) continue;
    if (y === y0 + 1 && x < x0 - 5) continue;
    c.set(x, y, y === y0 - 3 ? PSA.calcaoS : x < x0 - 3 ? PSA.calcaoS : x > x0 + 1 ? PSA.calcaoL : PSA.calcao);
  }
  c.carimbo(['rr', 'rr'], x0 - 5, y0 - 1, { r: PSA.remendo });
  cam.colar(c.contornar(PSA.calcaoO));
}

/* O Saci da luta e do treino: o mesmo corpo do Curupira (curupiraPixel, com as mesmas proporções:
   pernas compridas, tronco curto, cabeça grande de 3/4), com uma perna só, calção, cabelo crespo
   e o gorro. Desenha com o pé em (R.X, R.Y). */
function saciPose(R, t) {
  const U = 1 / SM, sobe = R.pulo * U, aperta = R.aperta ? 1 : 0;
  const q0 = pt(R.dx || 0, -51 + aperta * 6 + (R.agacha || 0) - sobe), inc = 4 + (R.inclina || 0), o = ombrosDe(q0, inc);
  const W = d => soma(q0, rot(d, inc));
  const pes = [pe(2, -sobe, sobe > 2 ? 12 : 0), pe(2, -sobe, sobe > 2 ? 12 : 0)];
  let maos = [pendura(o.longe, -0.15, 40), pendura(o.perto, 0.25, 40)], forma = ['punho', 'punho'], cot = [1, 1];
  if (R.braco === 'cintura') { maos[1] = W(pt(9, -5)); cot = [1, -1]; }
  if (R.braco === 'fala') { const g = Math.sin(t * 7) * 4; maos[1] = soma(o.perto, pt(34, 12 + g)); forma = ['punho', 'palma']; cot = [1, -1]; }
  if (R.braco === 'aceno') { const g = Math.sin(t * 14) * 6; maos[1] = soma(o.perto, pt(45, -6 + g)); forma = ['punho', 'palma']; cot = [1, -1]; }
  if (R.braco === 'aponta') { maos[1] = soma(o.perto, pt(42, -2)); cot = [1, -1]; }
  // luta: mão girando o redemoinho perto do chão, erguida, apontando para baixo; as duas na cintura
  // (bravo) e os braços balançando moles (tonto)
  if (R.braco === 'gira_baixo') { const a = t * 20; maos[1] = soma(o.perto, pt(30 + Math.cos(a) * 3, 32 + Math.sin(a) * 2)); forma = ['punho', 'palma']; cot = [1, -1]; }
  if (R.braco === 'gira_alto') { const a = t * 20; maos[1] = soma(o.perto, pt(36 + Math.cos(a) * 3, -10 + Math.sin(a) * 2)); forma = ['punho', 'palma']; cot = [1, -1]; }
  if (R.braco === 'aponta_baixo') { maos[1] = soma(o.perto, pt(40, 20)); forma = ['punho', 'palma']; cot = [1, -1]; }
  if (R.braco === 'aponta_reto') { maos[1] = soma(o.perto, pt(44, -4)); forma = ['punho', 'palma']; cot = [1, -1]; }
  if (R.braco === 'cintura2') { maos = [W(pt(-8, -5)), W(pt(9, -5))]; cot = [-1, -1]; }
  if (R.braco === 'mole') { const g = Math.sin(t * 5); maos = [pendura(o.longe, -0.3 + g * 0.25, 40), pendura(o.perto, 0.35 - g * 0.25, 40)]; }
  if (R.braco === 'susto') { maos = [soma(o.longe, pt(-8, -30)), soma(o.perto, pt(14, -32))]; forma = ['palma', 'palma']; cot = [1, -1]; }
  if (R.braco === 'abre') { maos = [soma(o.longe, pt(-40, -6)), soma(o.perto, pt(40, -6))]; forma = ['palma', 'palma']; cot = [1, -1]; }
  let ex = 'saci';
  if (R.olho === 'feliz') ex = 'saci_rindo';
  else if (R.fala > 0.5) ex = 'saci_oba';
  else if (R.fala > 0) ex = 'saci_o';
  if (R.cara) ex = R.cara;
  return { quadril: q0, inclina: inc, pes, maos, formaMao: forma, cotovelo: cot, cabeca: { dy: aperta * 2 }, ex, olhar: R.olhar || 0 };
}
function saciPx(cam, R, t) {
  return comPaletaSaci(() => {
    const balanco = R.pulo * 0.7 + Math.sin(t * 4) * 0.6;
    const r = curupiraPixel(saciPose(R, t), t, R.piscando, false, '', {
      umaPerna: true,
      saia: calcaoSaciPx,
      cabelo: (c, hx, hy) => cabeloSaciPx(c, hx, hy, R.gorro),
      chapeu: (c, hx, hy) => { if (R.gorro) gorroSaciPx(c, hx, hy, balanco); }
    });
    const dx = Math.round(R.X) - OX, dy = Math.round(R.Y) - OY;
    cam.colar(r.cam, dx, dy);
    return { cabeca: pt(r.cabeca.x + dx, r.cabeca.y + dy), mao: pt(r.mao.x + dx, r.mao.y + dy) };
  });
}

/* O Saci do mapa: o mesmo jeito do Curupira do mapa (mapa_curupira_px.js), virado na diagonal
   para baixo, pulando num pé só. Âncora: o pé, na linha do chão. */
const SMAPA_W = 40, SMAPA_H = 60, SMAPA_ANCORA = pt(20, 56);
function saciMapaPx(t, gorro) {
  return comPaletaSaci(() => {
    const cam = new Camada(SMAPA_W, SMAPA_H), giro = 1;
    const u = (t * 2) % 1, salto = Math.round(Math.sin(u * Math.PI) * 2), aperta = u > 0.85 || u < 0.08 ? 1 : 0;
    const chao = SMAPA_ANCORA.y, cx = SMAPA_ANCORA.x, quadril = chao - 7 - salto + aperta;
    const corTras = { S: PM.peleS, d: PM.peleD, L: PM.pele }, corFrente = { S: PM.pele, d: PM.peleS, L: PM.peleL };
    const rampaTras = { S: PM.peleS, d: PM.peleD, D: PM.peleD, L: PM.pele, e: PM.peleD };
    // braço do lado de lá, meio escondido atrás do tronco
    bracoMapa(cam, pt(cx + 4 + giro, quadril - 5), pt(cx + 6, quadril - 1), corTras, rampaTras);
    // a perna, no meio, com o pé virado para a frente (o do Curupira é virado para trás)
    pernaMapa(cam, pt(cx + 1, quadril), pt(cx + 1, chao - salto), corFrente, null);
    const p = new Camada(cam.W, cam.H);
    p.carimbo(['.SSS.', 'SSSSL', 'ddddd'], cx - 1, chao - salto - 1, MAPA_PELE);
    cam.colar(p.contornar(PM.peleO));
    const tr = new Camada(cam.W, cam.H);
    tr.carimbo(TRONCO_FRENTE, cx - 4 + giro, quadril - TRONCO_FRENTE.length + 1, MAPA_PELE);
    cam.colar(tr.contornar(PM.peleO));
    // calção
    const c = new Camada(cam.W, cam.H), x0 = cx + giro;
    for (let y = quadril - 1; y <= quadril + 3; y++) for (let x = x0 - 4; x <= x0 + 4; x++) {
      if (y > quadril + 1 && (x < x0 - 2 || x > x0 + 2)) continue;
      c.set(x, y, y === quadril - 1 ? PSA.calcaoS : x < x0 - 2 ? PSA.calcaoS : x > x0 + 1 ? PSA.calcaoL : PSA.calcao);
    }
    c.set(x0 - 3, quadril + 1, PSA.remendo);
    cam.colar(c.contornar(PSA.calcaoO));
    // braço do lado de cá: mão na cintura (pose de sapeca)
    bracoMapa(cam, pt(cx - 4 + giro, quadril - 5), pt(cx - 6 + giro * 2, quadril - 1), corFrente, MAPA_PELE);
    const hx = cx - 9 + giro, hy = quadril - TRONCO_FRENTE.length - 15;
    const o = new Camada(cam.W, cam.H);
    o.carimbo(ORELHA, hx - 2, hy + 7, MAPA_PELE);
    cam.colar(o.contornar(PM.peleO));
    const cab = new Camada(cam.W, cam.H); cab.carimbo(CABECA_FRENTE, hx, hy, MAPA_PELE); cam.colar(cab.contornar(PM.peleO));
    // cabelo crespo de frente
    const ca = new Camada(cam.W, cam.H);
    for (let x = 0; x < CABECA_FRENTE[0].length; x++) {
      const topo = TOPO_FRENTE[x];
      if (topo < 0) continue;
      const fim = (x < 3 || x > 15 ? 7 : 4) + (x < 4 ? 2 : 0), volume = 1 + (x % 3 === 1 ? 1 : 0);
      for (let y = topo - volume; y <= fim; y++) if (!gorro || y >= 4) ca.set(hx + x, hy + y, PSA.cabelo);
    }
    caracoisPx(ca);
    cam.colar(ca.contornar(PSA.cabeloO));
    // rosto: o do Curupira do mapa na diagonal, com a sobrancelha de lá levantada e o sorriso de lado
    for (let i = 0; i < 5; i++) cam.set(hx + 5 + i, hy + 6 - (i > 1 ? 1 : 0), PM.sobr);
    for (let i = 0; i < 4; i++) cam.set(hx + 12 + i, hy + 5 - (i > 0 ? 1 : 0), PM.sobr);
    cam.carimbo(OLHOS.aberto.perto, hx + 5, hy + 7, MAPA_OLHO);
    cam.carimbo(OLHOS.aberto.longe, hx + 12, hy + 7, MAPA_OLHO);
    for (const x of [4, 5, 17]) cam.set(hx + x, hy + 12, PM.rubor);
    cam.set(hx + 17, hy + 11, PM.peleS);
    cam.carimbo(BOCAS.convencido, hx + 10, hy + 13, MAPA_BOCA);
    if (gorro) gorroSaciPx(cam, hx, hy, salto * 0.7 + Math.sin(t * 4) * 0.6, true);
    return cam;
  });
}

// espelha uma camada em volta da coluna X (para o giro do redemoinho)
function espelharSaci(cam, X) {
  const n = nova();
  for (const [x, y] of cam.pixels()) { const c = cam.get(x, y); if (c) n.set(2 * X - x, y, c); }
  return n;
}

// redemoinho de poeira e folhas em volta de (X, Y): forca 0..1 é a altura e a largura do funil;
// parte 'tras' ou 'frente' (o Saci fica no meio)
function redemoinhoSaciPx(cam, X, Y, t, forca, parte, poeira = true, cheio = 0.55) {
  if (forca <= 0) return;
  const H = Math.round(64 * forca);
  for (let k = 0; k < H; k++) {
    const y = Y - k, r = (3 + k * 0.32) * mix(0.5, 1, forca), giro = t * 14 + k * 0.23;
    const n = Math.max(6, Math.round(r * 1.6));
    for (let i = 0; i < n; i++) {
      const a = giro + i / n * TAU, frente = Math.sin(a) > 0;
      if ((parte === 'frente') !== frente) continue;
      if (hash(i * 7.3 + k * 1.7 + Math.floor(t * 12)) > cheio) continue;
      const x = X + Math.cos(a) * r, yy = y + Math.sin(a) * r * 0.22;
      const cor = hash(i + k * 3.1) > 0.92 ? PSA.folha : frente ? (k % 5 === 0 ? PSA.poeiraL : PSA.poeira) : PSA.poeiraS;
      cam.set(x, yy, cor);
    }
  }
  // folhinhas voando em volta
  if (parte === 'frente') for (let i = 0; i < 6; i++) {
    const a = t * 9 + i * 1.05, k = (i * 11 + t * 40) % H, r = 6 + k * 0.32;
    cam.carimbo(['fF', 'Ff'], Math.round(X + Math.cos(a) * r), Math.round(Y - k), { f: PSA.folha, F: PSA.folhaS });
  }
  // poeira levantando no chão
  if (poeira) for (let i = -10; i <= 10; i++) if (hash(i * 3.3 + Math.floor(t * 10)) < 0.5 * forca) cam.set(X + i * (1 + forca), Y - (Math.abs(i) < 4 ? 1 : 0), PSA.poeiraS);
}
// o redemoinho inteiro (atrás e na frente) num quadro só: os da luta e o que pega o Curupira
function redemoinhoInteiroPx(cam, X, Y, t, forca, poeira = true, cheio = 0.55) {
  redemoinhoSaciPx(cam, X, Y, t, forca, 'tras', poeira, cheio);
  redemoinhoSaciPx(cam, X, Y, t, forca, 'frente', poeira, cheio);
}

// some (u de 0 a 1): o redemoinho sobe em volta, o Saci gira e some dentro dele, e o funil vai
// embora. aparece é o mesmo de trás para frente.
function saciRedemoinhoPx(cam, base, t, u) {
  const forca = u < 0.45 ? suave(u / 0.4) : u < 0.75 ? 1 : 1 - suave((u - 0.75) / 0.25);
  const sobe = u > 0.75 ? Math.round((u - 0.75) / 0.25 * 30) : 0;
  redemoinhoSaciPx(cam, base.X, base.Y - sobe, t, forca, 'tras');
  if (u < 0.62) {
    const l = nova(), R = { ...base, braco: u < 0.15 ? 'aceno' : 'baixo', olho: u < 0.15 ? 'feliz' : 'aberto', boca: 'risada', pulo: Math.round(Math.min(u, 0.5) * 16) };
    saciPx(l, R, t);
    // gira: espelha em quadros alternados, mais rápido no fim
    cam.colar(u > 0.2 && Math.floor(u * 40) % 2 ? espelharSaci(l, base.X) : l);
  }
  redemoinhoSaciPx(cam, base.X, base.Y - sobe, t, forca, 'frente');
}

// o gorro sozinho, caído no chão (o segredo do mapa): de lado, com a ponta dobrada
function gorroCaidoPx(cam, x, y) {
  const g = new Camada(cam.W, cam.H);
  for (let k = 0; k <= 18; k++) { const u = k / 18, w = mix(8, 1.6, u); g.disco(x - 7 + k * 0.85, y - 4 - Math.sin(u * 2.4) * 4, w / 2, PSA.gorro); }
  for (const [px, py] of g.pixels()) if (g.get(px, py) && !g.get(px, py + 1)) g.set(px, py, PSA.gorroS);
  for (const [dx, dy] of [[-5, -7], [-4, -8], [-3, -8], [-2, -8]]) g.set(x + dx, y + dy, PSA.gorroL);
  g.set(x - 3, y - 7, PSA.gorroLL);
  // a boca do gorro, de pé na ponta larga: a faixa dobrada e o escuro de dentro
  for (let dy = -8; dy <= 0; dy++) {
    const borda = dy === -8 || dy === 0;
    g.set(x - 10, y + dy, borda ? null : PSA.gorroO);
    if (!borda) g.set(x - 9, y + dy, dy < -5 || dy > -2 ? PSA.gorroS : PSA.gorroO);
    g.set(x - 8, y + dy, PSA.gorroS); g.set(x - 7, y + dy, dy < -4 ? PSA.gorroL : PSA.gorro);
  }
  cam.colar(g.contornar(PSA.gorroO));
}

/* ---------- folha do Saci para o jogo (tutorial) ----------
   Uma linha por animação, cada uma com e sem o gorro ("_gorro" no fim do nome). */
function exportarSaci() {
  const anims = [], ancora = pt(240, CHAO_PX);
  const quadro = (R, t) => { const cam = nova(); const r = saciPx(cam, R, t); return { cam, pontos: { cabeca: r.cabeca } }; };
  for (const [suf, gorro] of [['', false], ['_gorro', true]]) {
    anims.push({ nome: 'idle' + suf, fps: 8, loop: true, quadros: Array.from({ length: 8 }, (_, k) => { const t = k / 8; return quadro({ ...saciBase(t), gorro, piscando: k === 5 }, t); }) });
    const FALA = [1, 0.3, 1, 0, 0.6, 1, 0.3, 0];
    anims.push({ nome: 'falar' + suf, fps: 8, loop: true, quadros: FALA.map((f, k) => { const t = k / 8; return quadro({ ...saciBase(t), gorro, braco: 'fala', fala: f, piscando: k === 6 }, t); }) });
    anims.push({ nome: 'acenar' + suf, fps: 10, loop: true, quadros: Array.from({ length: 6 }, (_, k) => { const t = k / 10; return quadro({ ...saciBase(t), gorro, braco: 'aceno', olho: 'feliz', boca: 'risada' }, t); }) });
    const some = Array.from({ length: 12 }, (_, k) => { const u = k / 11, t = k / 16, cam = nova(); saciRedemoinhoPx(cam, { ...saciBase(0), gorro }, t, u); return { cam }; });
    anims.push({ nome: 'some' + suf, fps: 16, loop: false, quadros: some, nota: 'redemoinho sobe, o Saci gira e some; o último quadro fica vazio' });
    anims.push({ nome: 'aparece' + suf, fps: 16, loop: false, quadros: some.slice().reverse(), nota: 'o some de trás para frente' });
    // bravo: as duas mãos na cintura, batendo o pé (pulinhos curtos e duros)
    anims.push({ nome: 'bravo' + suf, fps: 10, loop: true, quadros: Array.from({ length: 6 }, (_, k) => { const t = k / 10; return quadro({ ...saciBase(0), gorro, braco: 'cintura2', cara: 'saci_bravo', pulo: [0, 3, 0, 0, 3, 0][k], aperta: k % 3 === 2 ? 1 : 0 }, t); }) });
    // tonto (perdeu a luta): balança de um lado para o outro, braços moles, estrelinhas
    const tonto = Array.from({ length: 8 }, (_, k) => { const t = k / 8; return quadro({ ...saciBase(0), gorro, braco: 'mole', cara: 'saci_tonto', pulo: 0, aperta: 0, dx: Math.round(Math.sin(k / 8 * TAU) * 2), inclina: Math.sin(k / 8 * TAU) * 6 }, t); });
    anims.push({ nome: 'tonto' + suf, fps: 8, loop: true, quadros: tonto, nota: 'luta perdida (é a "derrota" do chefe) e a fala do fim' });
    // susto ao levar tiro, parado entre ataques
    anims.push({ nome: 'dano' + suf, fps: 12, loop: false, quadros: [0, 1, 1, 0].map((s2, k) => quadro({ ...saciBase(0), gorro, braco: 'susto', cara: 'saci_susto', pulo: s2 * 4, dx: -s2 }, k / 12)) });
    // redemoinho rasteiro: agacha e gira a mão perto do chão, com um redemoinho pequeno crescendo
    // na frente, e aponta para baixo quando joga (o redemoinho sai dali, rente ao chão)
    const N_AVISO = 8;
    anims.push({ nome: 'aviso_baixo' + suf, fps: 12, loop: false, quadros: Array.from({ length: N_AVISO }, (_, k) => {
      const t = k / 12, u = k / (N_AVISO - 1), cam = nova();
      const r = saciPx(cam, { ...saciBase(0), gorro, braco: 'gira_baixo', cara: 'saci_maroto', pulo: 0, aperta: 1, agacha: 4 }, t);
      redemoinhoInteiroPx(cam, 240 + 16, CHAO_PX, t, mix(0.1, 0.36, u));
      return { cam, pontos: { cabeca: r.cabeca } };
    }), nota: 'segura o último quadro até o fim do aviso' });
    anims.push({ nome: 'joga_baixo' + suf, fps: 12, loop: false, quadros: [0, 1, 2, 3].map(k => quadro({ ...saciBase(0), gorro, braco: 'aponta_baixo', cara: 'saci_maroto', pulo: 0, aperta: k < 2 ? 1 : 0, dx: k < 2 ? 2 : 1 }, k / 12)) });
    // redemoinho alto: na ponta do pé, gira a mão na altura do peito com o redemoinho crescendo no
    // ar na frente dele, e joga reto
    anims.push({ nome: 'aviso_alto' + suf, fps: 12, loop: false, quadros: Array.from({ length: N_AVISO }, (_, k) => {
      const t = k / 12, u = k / (N_AVISO - 1), cam = nova();
      const r = saciPx(cam, { ...saciBase(0), gorro, braco: 'gira_alto', cara: 'saci_maroto', pulo: 3, aperta: 0 }, t);
      redemoinhoInteiroPx(cam, 240 + 20, CHAO_PX - 30, t, mix(0.12, 0.46, u), false);
      return { cam, pontos: { cabeca: r.cabeca } };
    }), nota: 'segura o último quadro até o fim do aviso' });
    anims.push({ nome: 'joga_alto' + suf, fps: 12, loop: false, quadros: [0, 1, 2, 3].map(k => quadro({ ...saciBase(0), gorro, braco: 'aponta_reto', cara: 'saci_maroto', pulo: k < 2 ? 3 : 1, aperta: 0, dx: k < 2 ? 2 : 1 }, k / 12)) });
    // travessia: abre os braços e o redemoinho grande sobe em volta dele (aviso); depois gira lá
    // dentro, atravessando a arena (laço); no fim o redemoinho baixa e ele para
    const FORCA_TRAVESSIA = 1.25;
    const giroSaci = (t, forca, k, girando) => {
      const cam = nova(), base = { ...saciBase(0), gorro, braco: 'abre', cara: 'saci_rindo', olho: 'feliz', pulo: 4, aperta: 0 };
      redemoinhoSaciPx(cam, 240, CHAO_PX, t, forca, 'tras');
      const l = nova(); saciPx(l, base, t);
      cam.colar(girando && k % 2 ? espelharSaci(l, 240) : l);
      redemoinhoSaciPx(cam, 240, CHAO_PX, t, forca, 'frente');
      return { cam };
    };
    const avisoTrav = Array.from({ length: 10 }, (_, k) => giroSaci(k / 16, FORCA_TRAVESSIA * suave(k / 9), k, k > 4));
    anims.push({ nome: 'aviso_travessia' + suf, fps: 14, loop: false, quadros: avisoTrav, nota: 'o redemoinho sobe em volta; segura o último quadro até o fim do aviso' });
    anims.push({ nome: 'travessia' + suf, fps: 16, loop: true, quadros: Array.from({ length: 6 }, (_, k) => giroSaci(k / 16, FORCA_TRAVESSIA, k, true)), nota: 'girando dentro do redemoinho; o jogo leva ele de um lado ao outro' });
    anims.push({ nome: 'fim_travessia' + suf, fps: 14, loop: false, quadros: avisoTrav.slice().reverse() });
  }
  montarFolha('saci', ancora, anims);
}
