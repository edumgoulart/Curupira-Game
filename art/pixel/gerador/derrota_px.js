/* derrota_px.js — a carta da tela de derrota (o Curupira perdeu a luta).
   Um cartão de papel velho com o retrato do chefe zombando num círculo, a frase dele (texto do
   jogo), a trilha do progresso e as opções. Exportado já ampliado 4×, como os botões.
     - derrota_carta: o papel, com moldura dupla e marcas de dobra
     - derrota_retrato_<chefe>: o chefe numa pose de deboche, recortado num círculo colorido
     - derrota_chip: o chip na ponta da trilha (o que falta para libertar o chefe)
     - derrota_titulo: "VOCÊ FOI DERROTADO!" em letras grossas, no mesmo pixel da carta
   Tudo no mesmo tamanho de pixel (4×): a frase e os botões usam a fonte sem contorno
   (fonte_texto) a 48 px, que é a fonte de 12 linhas ampliada 4×. */

const DERROTA_PX = { carta: [196, 230], retrato: 84 };
const PD = { papel: '#E6D9BC', papelL: '#F1E7CF', papelD: '#D3C3A0', papelDD: '#BFAE88', tinta: '#4A3628', tintaL: '#7A6046' };

function cartaDerrotaPx() {
  const [W, H] = DERROTA_PX.carta, cam = new Camada(W, H);
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    // papel: manchas grandes e grão miúdo, mais escuro nas beiras
    const borda = Math.min(x, y, W - 1 - x, H - 1 - y);
    const mancha = Math.sin(x * 0.07 + y * 0.03) * Math.sin(y * 0.05 - x * 0.02) + (hash(Math.floor(x / 6) * 7.1 + Math.floor(y / 6) * 3.3) - 0.5) * 0.6;
    let c = mancha > 0.45 ? PD.papelD : mancha < -0.55 ? PD.papelL : PD.papel;
    if (borda < 6 && pontilha(x, y, (6 - borda) / 7)) c = PD.papelDD;
    const g = hash(x * 12.9 + y * 78.2);
    if (g > 0.985) c = PD.papelDD; else if (g < 0.012) c = PD.papelL;
    cam.set(x, y, c);
  }
  // marcas de dobra: uma linha clara com sombra ao lado, em cruz
  for (let y = 4; y < H - 4; y++) { if (hash(y * 0.31) > 0.25) cam.set(W / 2, y, PD.papelL); if (hash(y * 0.53) > 0.5) cam.set(W / 2 + 1, y, PD.papelD); }
  const dobra = Math.floor(H / 2);
  for (let x = 4; x < W - 4; x++) { if (hash(x * 0.37) > 0.25) cam.set(x, dobra, PD.papelL); if (hash(x * 0.59) > 0.5) cam.set(x, dobra + 1, PD.papelD); }
  // moldura dupla de tinta, com falhas
  const linhaRet = (m, cor) => {
    for (let x = m; x < W - m; x++) for (const y of [m, H - 1 - m]) if (hash(x * 3.7 + y) > 0.06) cam.set(x, y, cor);
    for (let y = m; y < H - m; y++) for (const x of [m, W - 1 - m]) if (hash(y * 5.3 + x) > 0.06) cam.set(x, y, cor);
  };
  linhaRet(0, PD.tinta); linhaRet(4, PD.tinta); linhaRet(6, PD.tintaL);
  // cantos com um losango
  for (const [cx, cy] of [[5, 5], [W - 6, 5], [5, H - 6], [W - 6, H - 6]]) cam.carimbo(['.t.', 'ttt', '.t.'], cx - 1, cy - 1, { t: PD.tinta });
  return cam;
}

// retratos de frente, olhando para o jogador, ainda possuídos (olho e fogo vermelhos)
const DEBOCHE = {
  mula: { fundo: ['#F0A850', '#E08A3A', '#C86A2A'], desenhar: frenteMulaPx },
  cuca: { fundo: ['#9CCB7A', '#7AB062', '#5E944E'], desenhar: frenteCucaPx },
  boto: { fundo: ['#8CC8E8', '#6AAED6', '#4E90BE'], desenhar: frenteBotoPx },
  maquina: { fundo: ['#F08A78', '#D86A5A', '#B84E44'], desenhar: frenteMaquinaPx },
  // a Máquina da segunda vida: quebrada, com o olho de raiva (carta de quem perdeu já na fase 2)
  maquina_2: { fundo: ['#C8402E', '#A02A22', '#78181A'], desenhar: frenteMaquina2Px }
};
const FOGO_VERMELHO = ['#3A0610', '#7A0E14', '#B8141A', '#E0241B', '#FF4A3A', '#FF9A84'];
const parteR = () => new Camada(DERROTA_PX.retrato, DERROTA_PX.retrato);
const lado = (c, w) => (x, y) => x > c + w;
// olho de frente: branco, íris vermelha acesa, pupila, pálpebra de deboche e sobrancelha
function olhoFrentePx(cam, x, y, r, { pele, contorno, esq = true, palpebra = 0.35 }) {
  const o = parteR();
  o.disco(x, y, r, '#FFF8EC');
  o.disco(x + (esq ? 0.6 : -0.6), y + 0.4, r * 0.62, '#E0241B');
  o.disco(x + (esq ? 0.6 : -0.6), y + 0.4, r * 0.3, '#3A0606');
  o.set(x + (esq ? -0.6 : -1.4), y - 0.8, '#FFD0C0');
  // pálpebra caída por cima (cara de deboche): corta a parte de cima em diagonal
  for (const [px, py] of o.pixels()) if (o.get(px, py) && py < y - r + r * 2 * palpebra + (esq ? 1 : -1) * (px - x) * 0.25) o.set(px, py, pele);
  cam.colar(o.contornar(contorno));
  // sobrancelha inclinada para o meio
  const s = esq ? 1 : -1;
  cam.traco([pt(x - s * (r + 1), y - r - 2.5), pt(x + s * (r + 0.5), y - r)], 1.6, contorno);
  // brilho vermelho em volta do olho
  for (let i = 0; i < 6; i++) { const a = i / 6 * TAU + 0.4; if (!cam.get(x + Math.cos(a) * (r + 3), y + Math.sin(a) * (r + 3))) continue; }
}
function frenteMulaPx(cam) {
  // crina escura atrás do pescoço
  const cr = parteR();
  for (let k = 0; k < 7; k++) elipse(cr, 42 + (k % 2 ? 9 : -9), 34 + k * 5, 5, 4, PMU.crina[1 + (k % 3)]);
  cam.colar(cr.contornar(PMU.crinaO));
  const c = parteR();
  // patas da frente e peito
  c.traco([pt(26, 72), pt(23, 92)], 10, PMU.pelo); c.traco([pt(58, 72), pt(61, 92)], 10, PMU.pelo);
  elipse(c, 42, 80, 29, 20, PMU.pelo);
  // pescoço subindo até o toco
  poli(c, [pt(29, 76), pt(55, 76), pt(51, 30), pt(33, 30)], PMU.pelo);
  dentro(c, (x, y) => x > 47 + (76 - y) * 0.08, PMU.peloS);
  dentro(c, (x, y) => x < 35 + (76 - y) * 0.06 && y < 74, PMU.peloL);
  elipse(c, 42, 84, 13, 10, PMU.barriga);
  dentro(c, (x, y) => y > 70 && x > 60, PMU.peloD); dentro(c, (x, y) => y > 70 && x < 24, PMU.peloS);
  cam.colar(c.contornar(PMU.peloO));
  // toco do pescoço e o fogo vermelho saindo dele
  const t = parteR(); elipse(t, 42, 30, 9, 3.5, PMU.toco); elipse(t, 42, 29.5, 6, 2, '#E0241B');
  cam.colar(t.contornar(PMU.peloO));
  chamaPx(cam, 42, 31, 270, 22, 30, 1.3, { n: 5, rampa: FOGO_VERMELHO, contorno: '#2A040A', vel: 9, amp: 1.2 });
}
// 1 = mesmo pixel da carta (fica menor que os outros); 2 = ampliada, com o pixel dobrado
const RETRATO_CUCA_ESCALA = 1;
function frenteCucaPx(cam) {
  // o próprio desenho da luta (pose parada, no mesmo pixel), sem o chip do peito: só a luz
  // vermelha do chapéu e o olho vermelho. Recorta da ponta do chapéu para baixo.
  const B = CHEFES_PX.find(b => b.id === 'cuca'), q = B.estados.idle.quadro(0.3, 0.3);
  Object.assign(q.R, { X: 240, x: 0, sx: 1, chipPeito: false });
  const arena = nova();
  cucaPx(arena, q.R, 0.3, null);
  let topo = ARENA_H, xMin = ARENA_W, xMax = 0;
  for (let y = 0; y < ARENA_H && topo === ARENA_H; y++) for (let x = 0; x < ARENA_W; x++) if (arena.get(x, y)) { topo = y; break; }
  // centro: a cabeça (do focinho aos cachos) em 1×; ampliada, o meio do rosto
  const e = RETRATO_CUCA_ESCALA, faixa = e === 1 ? [0, 60] : [20, 45];
  for (let y = topo + faixa[0]; y < topo + faixa[1]; y++) for (let x = 0; x < ARENA_W; x++) if (arena.get(x, y)) { xMin = Math.min(xMin, x); xMax = Math.max(xMax, x); }
  const cx = (xMin + xMax) / 2, cy = e === 1 ? topo + 34 : topo + 29;
  for (let y = 0; y < 84; y++) for (let x = 0; x < 84; x++) {
    const c = arena.get(Math.floor(cx + (x - 42) / e), Math.floor(cy + (y - 42) / e));
    if (c) cam.set(x, y, c);
  }
}
function frenteBotoPx(cam) {
  // nadadeiras
  const n = parteR();
  elipse(n, 10, 80, 6, 12, PBO.rosaS, 35); elipse(n, 74, 80, 6, 12, PBO.rosaS, -35);
  cam.colar(n.contornar(PBO.rosaO));
  // cabeça (o melão) e corpo numa peça só, sem o contorno do pescoço entre os dois
  const b = parteR();
  elipse(b, 42, 90, 31, 26, PBO.rosa);
  // embaixo da cabeça afina um pouco e abre de novo nos ombros, como um funil
  poli(b, [pt(31, 50), pt(53, 50), pt(57, 68), pt(27, 68)], PBO.rosa);
  elipse(b, 42, 42, 21, 18, PBO.rosa);
  dentro(b, (x, y) => x > 55 + Math.max(0, y - 46) * 0.3, PBO.rosaS); dentro(b, (x, y) => x < 32 && y < 40, PBO.rosaL);
  elipse(b, 42, 94, 17, 18, PBO.barriga);
  // o bico vindo para a frente
  elipse(b, 42, 55, 10, 7, PBO.rosaL); elipse(b, 42, 53, 5, 2.5, PBO.barriga);
  cam.colar(b.contornar(PBO.rosaO));
  // gravata borboleta
  const gv = parteR();
  poli(gv, [pt(42, 68), pt(33, 63), pt(33, 73)], PBO.gravata); poli(gv, [pt(42, 68), pt(51, 63), pt(51, 73)], PBO.gravata);
  gv.disco(42, 68, 2.2, PBO.gravataL);
  cam.colar(gv.contornar(PBO.rosaO));
  // sorrisinho de lado
  for (let x = 34; x <= 51; x++) { const u = (x - 42) / 9; cam.set(x, Math.round(58 + 1.5 * (1 - u * u) - (x > 47 ? (x - 47) * 0.8 : 0)), PBO.rosaO); }
  cam.set(52, 55, PBO.rosaO); cam.set(33, 58, PBO.rosaO);
  olhoFrentePx(cam, 31, 43, 3.4, { pele: PBO.rosa, contorno: PBO.rosaO, esq: true, palpebra: 0.45 });
  olhoFrentePx(cam, 53, 43, 3.4, { pele: PBO.rosa, contorno: PBO.rosaO, esq: false, palpebra: 0.45 });
  // chapéu panamá branco com fita escura
  const ch = parteR();
  poli(ch, [pt(29, 25), pt(55, 25), pt(53, 12), pt(42, 9), pt(31, 12)], PBO.chapeu);
  elipse(ch, 42, 26, 25, 4.5, PBO.chapeu);
  dentro(ch, (x, y) => y >= 20 && y <= 22 && x > 29 && x < 55, PBO.fita);
  dentro(ch, (x, y) => y > 26 || x > 52, PBO.chapeuS);
  dentro(ch, (x, y) => y === 13 && x > 36 && x < 48, PBO.chapeuS);
  cam.colar(ch.contornar(PBO.chapeuO));
  // um beijinho voando
  coracaoPx(cam, 68, 46, 0); coracaoPx(cam, 74, 34, 0.2);
}
function frenteMaquinaPx(cam) {
  // braço do trilho
  const a = parteR();
  a.traco([pt(42, -2), pt(42, 22)], 5, PMQ.metalL); a.disco(42, 16, 4, PMQ.metal); a.disco(42, 16, 1.5, PMQ.metalL);
  cam.colar(a.contornar(PMQ.contorno));
  // corpo: só a esfera branca (sem abas nem fios, como na luta)
  const b = parteR();
  elipse(b, 42, 48, 28, 25, PMQ.branco);
  dentro(b, (x, y) => y > 60 || x > 64, PMQ.brancoS); dentro(b, (x, y) => (y > 68 && x > 50) || x > 68, PMQ.brancoD);
  dentro(b, (x, y) => y === 30 && x > 30 && x < 54, PMQ.brancoS);
  cam.colar(b.contornar(PMQ.contorno));
  // lente vermelha no meio, brilhando
  brilhoPx(cam, pt(42, 45), 17, '#FF8A6A', 0.4);
  const l = parteR();
  l.disco(42, 45, 12, PMQ.metal); l.disco(42, 45, 10, PMQ.metalD); l.disco(42, 45, 8, PMQ.lenteD);
  l.disco(42, 45, 6, PMQ.lente); l.disco(42, 45, 2.5, PMQ.lenteL); l.set(39, 41, PMQ.laserL); l.set(40, 41, PMQ.laserL);
  cam.colar(l.contornar(PMQ.contorno));
  // tela de LED embaixo da lente: um sorrisinho verde
  for (let x = 31; x <= 53; x += 2) { const u = (x - 42) / 11; cam.set(x, Math.round(64 - 3.5 * u * u), PMQ.verde); }
  // luzinhas do lado
  for (const [x, y, c] of [[22, 44, PMQ.azul], [22, 48, PMQ.verde], [62, 44, PMQ.amarelo], [62, 48, PMQ.azul]]) cam.set(x, y, c);
}
// a Máquina quebrada da segunda vida: o painel de baixo, à direita, caiu (circuitos e um fio
// pendurado soltando faísca), a casca rachada, o olho muito mais vermelho e apertado de raiva e,
// na tela de LED, um sorriso de dentes vermelhos
function frenteMaquina2Px(cam) {
  const a = parteR();
  a.traco([pt(42, -2), pt(42, 22)], 5, PMQ.metalL); a.disco(42, 16, 4, PMQ.metal); a.disco(42, 16, 1.5, PMQ.metalL);
  cam.colar(a.contornar(PMQ.contorno));
  const b = parteR();
  elipse(b, 42, 48, 28, 25, PMQ.branco);
  dentro(b, (x, y) => y > 60 || x > 64, PMQ.brancoS); dentro(b, (x, y) => (y > 68 && x > 50) || x > 68, PMQ.brancoD);
  dentro(b, (x, y) => y === 30 && x > 30 && x < 54, PMQ.brancoS);
  // o buraco do painel que caiu: circuitos no fundo escuro
  const buraco = (x, y) => x >= 50 && y >= 54 && x + y >= 109;
  dentro(b, buraco, PMQ.metalD);
  for (const [x, y, c] of [[58, 60, PMQ.verde], [62, 58, PMQ.amarelo], [60, 64, PMQ.verde], [56, 66, PMQ.azul], [64, 62, PMQ.verde]]) if (b.get(x, y)) b.set(x, y, c);
  for (let x = 56; x <= 64; x++) if (b.get(x, 62) === PMQ.metalD) b.set(x, 62, PMQ.metal);
  // rachaduras na casca, saindo do buraco
  for (const [x, y] of [[52, 54], [51, 53], [50, 53], [49, 52], [48, 51], [47, 51], [52, 52], [53, 50], [53, 49]]) b.set(x, y, PMQ.brancoD);
  cam.colar(b.contornar(PMQ.contorno));
  // borda do buraco
  for (const [x, y] of b.pixels()) if (buraco(x, y) && b.get(x, y) && (!buraco(x - 1, y) || !buraco(x, y - 1))) cam.set(x, y, PMQ.contorno);
  // fio pendurado com faísca na ponta
  const f = parteR();
  f.traco([pt(60, 68), pt(61, 74), pt(64, 78)], 1.4, PMQ.metal);
  cam.colar(f);
  for (const [x, y, c] of [[65, 79, PMQ.laserL], [66, 78, PMQ.azul], [64, 80, PMQ.azul], [67, 80, PMQ.laserL], [65, 81, PM.branco]]) cam.set(x, y, c);
  // lente bem mais vermelha e maior, com o brilho forte
  brilhoPx(cam, pt(42, 45), 20, '#FF4A3A', 0.45);
  const l = parteR();
  l.disco(42, 45, 12, PMQ.metal); l.disco(42, 45, 10, PMQ.metalD); l.disco(42, 45, 8.5, PMQ.lenteD);
  l.disco(42, 45, 7, PMQ.laser); l.disco(42, 45, 3, PMQ.laserL); l.disco(42, 45, 1.5, PM.branco);
  // pálpebra de metal descida até o meio, reta e um pouco inclinada (olho apertado de raiva)
  const palpebra = (x, y) => y < 42 + (x - 42) * 0.12;
  for (const [x, y] of l.pixels()) if (l.get(x, y) && palpebra(x, y)) l.set(x, y, (x + y) % 5 === 0 ? PMQ.metal : PMQ.metalL);
  cam.colar(l.contornar(PMQ.contorno));
  for (let x = 32; x <= 52; x++) cam.set(x, Math.floor(42 + (x - 42) * 0.12), PMQ.contorno);
  // sorriso de dentes vermelhos na tela de LED
  for (let x = 31; x <= 53; x++) { const u = (x - 42) / 11, y = Math.round(63 - 3 * u * u); cam.set(x, y, PMQ.laser); if (x % 3 === 0) cam.set(x, y + 1, PMQ.laser); }
  // luzinhas do lado, todas vermelhas
  for (const [x, y] of [[22, 44], [22, 48], [62, 44], [62, 48]]) cam.set(x, y, PMQ.laser);
}
function retratoDerrotaPx(id) {
  const D = DEBOCHE[id], N = DERROTA_PX.retrato, c = N / 2, raio = c - 4;
  const corpo = parteR();
  D.desenhar(corpo);
  const cam = new Camada(N, N);
  for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
    const d = Math.hypot(x + 0.5 - c, y + 0.5 - c);
    if (d <= raio) {
      // fundo em três faixas com raios de sol, e o chefe por cima
      const ang = Math.atan2(y + 0.5 - c, x + 0.5 - c), raioSol = Math.floor((ang / TAU + 1) * 16) % 2 === 0;
      const faixa = d < raio * 0.45 ? 0 : d < raio * 0.8 ? 1 : 2;
      cam.set(x, y, corpo.get(x, y) || D.fundo[raioSol && faixa > 0 ? faixa - 1 : faixa]);
    } else if (d <= raio + 1.2) cam.set(x, y, PD.papelL);
    else if (d <= raio + 3.2) cam.set(x, y, PD.tinta);
  }
  return cam;
}
function chipDerrotaPx() {
  const cam = new Camada(11, 11);
  cam.carimbo(CHIP_PX, 2, 2, { y: '#E8B84A', K: '#1F3A2A', k: '#2E5A3E', R: '#FF3A2A' });
  return cam.contornar('#0E1A14');
}

// título: letras de 6×9 com traço de 2 px, laranja com as duas linhas de cima claras, contorno
// escuro e uma sombra de 1 px embaixo
const TITULO_DERROTA = 'VOCÊ FOI DERROTADO!';
const LETRAS_TITULO = {
  V: ['##..##', '##..##', '##..##', '##..##', '##..##', '.####.', '.####.', '..##..', '..##..'],
  O: ['.####.', '######', '##..##', '##..##', '##..##', '##..##', '##..##', '######', '.####.'],
  C: ['.#####', '######', '##....', '##....', '##....', '##....', '##....', '######', '.#####'],
  E: ['######', '######', '##....', '##....', '#####.', '#####.', '##....', '######', '######'],
  F: ['######', '######', '##....', '##....', '#####.', '#####.', '##....', '##....', '##....'],
  I: ['####', '####', '.##.', '.##.', '.##.', '.##.', '.##.', '####', '####'],
  D: ['#####.', '######', '##..##', '##..##', '##..##', '##..##', '##..##', '######', '#####.'],
  R: ['#####.', '######', '##..##', '##..##', '######', '#####.', '##.##.', '##..##', '##..##'],
  T: ['######', '######', '..##..', '..##..', '..##..', '..##..', '..##..', '..##..', '..##..'],
  A: ['.####.', '######', '##..##', '##..##', '######', '######', '##..##', '##..##', '##..##'],
  '!': ['##', '##', '##', '##', '##', '##', '..', '##', '##']
};
function tituloDerrotaPx() {
  const letra = ch => LETRAS_TITULO[ch === 'Ê' ? 'E' : ch];
  const larg = [...TITULO_DERROTA].reduce((s, ch) => s + (ch === ' ' ? 4 : letra(ch)[0].length + 1), 0) - 1;
  const cam = new Camada(larg + 2, 3 + 9 + 3), corpo = new Set(), claro = new Set();
  const marca = (x, y, luz) => { corpo.add(x + ',' + y); if (luz) claro.add(x + ',' + y); };
  let x = 1;
  for (const ch of TITULO_DERROTA) {
    if (ch === ' ') { x += 4; continue; }
    const L = letra(ch);
    L.forEach((l, y) => [...l].forEach((c, i) => { if (c === '#') marca(x + i, 4 + y, y < 2); }));
    if (ch === 'Ê') for (const [i, y] of [[2, 1], [3, 1], [1, 2], [4, 2]]) marca(x + i, y, true);
    x += L[0].length + 1;
  }
  for (const k of corpo) {
    const [a, b] = k.split(',').map(Number);
    for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 2; dy++) if (!corpo.has((a + dx) + ',' + (b + dy))) cam.set(a + dx, b + dy, '#2A0E08');
  }
  for (const k of corpo) { const [a, b] = k.split(',').map(Number); cam.set(a, b, claro.has(k) ? '#FFA850' : '#F56628'); }
  return cam;
}

function exportarDerrota() {
  const ui = (nome, cam) => { saida.ui[nome] = { png: png(ampliarCamada(cam, 4)), tamanho: [cam.W * 4, cam.H * 4] }; };
  ui('derrota_carta', cartaDerrotaPx());
  for (const id of Object.keys(DEBOCHE)) ui('derrota_retrato_' + id, retratoDerrotaPx(id));
  ui('derrota_chip', chipDerrotaPx());
  ui('derrota_titulo', tituloDerrotaPx());
}
