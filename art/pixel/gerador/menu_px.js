/* menu_px.js — interface em pixel art: fonte, título, botões e painéis, e o fundo dos menus.
   A fonte vai para o Godot como BMFont (.fnt + .png); o resto como PNG.
   Botões e painéis saem já ampliados 4× (StyleBoxTexture usa o tamanho da imagem). */

/* ---------- fonte ----------
   Cada letra em texto: linhas de cima para baixo, a partir do topo da maiúscula (linha 0)
   até o fim da descendente (linha 8); a minúscula começa na linha 2. '#' pinta.
   Acentos são compostos por código: em cima da minúscula (linhas 0 e 1) ou acima da maiúscula. */
const GLIFOS = {
  A: ['.###.', '#...#', '#...#', '#####', '#...#', '#...#', '#...#'],
  B: ['####.', '#...#', '#...#', '####.', '#...#', '#...#', '####.'],
  C: ['.###.', '#...#', '#....', '#....', '#....', '#...#', '.###.'],
  D: ['####.', '#...#', '#...#', '#...#', '#...#', '#...#', '####.'],
  E: ['#####', '#....', '#....', '####.', '#....', '#....', '#####'],
  F: ['#####', '#....', '#....', '####.', '#....', '#....', '#....'],
  G: ['.###.', '#...#', '#....', '#.###', '#...#', '#...#', '.####'],
  H: ['#...#', '#...#', '#...#', '#####', '#...#', '#...#', '#...#'],
  I: ['###', '.#.', '.#.', '.#.', '.#.', '.#.', '###'],
  J: ['..###', '...#.', '...#.', '...#.', '#..#.', '#..#.', '.##..'],
  K: ['#...#', '#..#.', '#.#..', '##...', '#.#..', '#..#.', '#...#'],
  L: ['#....', '#....', '#....', '#....', '#....', '#....', '#####'],
  M: ['#...#', '##.##', '#.#.#', '#.#.#', '#...#', '#...#', '#...#'],
  N: ['#...#', '##..#', '#.#.#', '#..##', '#...#', '#...#', '#...#'],
  O: ['.###.', '#...#', '#...#', '#...#', '#...#', '#...#', '.###.'],
  P: ['####.', '#...#', '#...#', '####.', '#....', '#....', '#....'],
  Q: ['.###.', '#...#', '#...#', '#...#', '#.#.#', '#..#.', '.##.#'],
  R: ['####.', '#...#', '#...#', '####.', '#.#..', '#..#.', '#...#'],
  S: ['.####', '#....', '#....', '.###.', '....#', '....#', '####.'],
  T: ['#####', '..#..', '..#..', '..#..', '..#..', '..#..', '..#..'],
  U: ['#...#', '#...#', '#...#', '#...#', '#...#', '#...#', '.###.'],
  V: ['#...#', '#...#', '#...#', '#...#', '.#.#.', '.#.#.', '..#..'],
  W: ['#...#', '#...#', '#...#', '#.#.#', '#.#.#', '##.##', '#...#'],
  X: ['#...#', '#...#', '.#.#.', '..#..', '.#.#.', '#...#', '#...#'],
  Y: ['#...#', '#...#', '.#.#.', '..#..', '..#..', '..#..', '..#..'],
  Z: ['#####', '....#', '...#.', '..#..', '.#...', '#....', '#####'],
  a: ['', '', '.###.', '....#', '.####', '#...#', '.####'],
  b: ['#....', '#....', '####.', '#...#', '#...#', '#...#', '####.'],
  c: ['', '', '.###.', '#....', '#....', '#....', '.###.'],
  d: ['....#', '....#', '.####', '#...#', '#...#', '#...#', '.####'],
  e: ['', '', '.###.', '#...#', '#####', '#....', '.###.'],
  f: ['..##', '.#..', '.#..', '###.', '.#..', '.#..', '.#..'],
  g: ['', '', '.####', '#...#', '#...#', '#...#', '.####', '....#', '.###.'],
  h: ['#....', '#....', '####.', '#...#', '#...#', '#...#', '#...#'],
  i: ['.#.', '', '##.', '.#.', '.#.', '.#.', '###'],
  j: ['..#', '', '..#', '..#', '..#', '..#', '..#', '#.#', '.#.'],
  k: ['#...', '#...', '#..#', '#.#.', '##..', '#.#.', '#..#'],
  l: ['##.', '.#.', '.#.', '.#.', '.#.', '.#.', '###'],
  m: ['', '', '##.#.', '#.#.#', '#.#.#', '#.#.#', '#...#'],
  n: ['', '', '####.', '#...#', '#...#', '#...#', '#...#'],
  o: ['', '', '.###.', '#...#', '#...#', '#...#', '.###.'],
  p: ['', '', '####.', '#...#', '#...#', '#...#', '####.', '#....', '#....'],
  q: ['', '', '.####', '#...#', '#...#', '#...#', '.####', '....#', '....#'],
  r: ['', '', '#.##', '##..', '#...', '#...', '#...'],
  s: ['', '', '.####', '#....', '.###.', '....#', '####.'],
  t: ['.#..', '.#..', '###.', '.#..', '.#..', '.#..', '..##'],
  u: ['', '', '#...#', '#...#', '#...#', '#...#', '.####'],
  v: ['', '', '#...#', '#...#', '.#.#.', '.#.#.', '..#..'],
  w: ['', '', '#...#', '#...#', '#.#.#', '#.#.#', '.#.#.'],
  x: ['', '', '#...#', '.#.#.', '..#..', '.#.#.', '#...#'],
  y: ['', '', '#...#', '#...#', '#...#', '#...#', '.####', '....#', '.###.'],
  z: ['', '', '#####', '...#.', '..#..', '.#...', '#####'],
  0: ['.###.', '#...#', '#..##', '#.#.#', '##..#', '#...#', '.###.'],
  1: ['..#..', '.##..', '..#..', '..#..', '..#..', '..#..', '.###.'],
  2: ['.###.', '#...#', '....#', '...#.', '..#..', '.#...', '#####'],
  3: ['####.', '....#', '....#', '.###.', '....#', '....#', '####.'],
  4: ['...#.', '..##.', '.#.#.', '#..#.', '#####', '...#.', '...#.'],
  5: ['#####', '#....', '####.', '....#', '....#', '#...#', '.###.'],
  6: ['.###.', '#....', '#....', '####.', '#...#', '#...#', '.###.'],
  7: ['#####', '....#', '...#.', '..#..', '.#...', '.#...', '.#...'],
  8: ['.###.', '#...#', '#...#', '.###.', '#...#', '#...#', '.###.'],
  9: ['.###.', '#...#', '#...#', '.####', '....#', '....#', '.###.'],
  ' ': ['...'],
  '.': ['', '', '', '', '', '', '#'],
  ',': ['', '', '', '', '', '', '#', '#'],
  ':': ['', '', '#', '', '', '', '#'],
  ';': ['', '', '#', '', '', '', '#', '#'],
  '!': ['#', '#', '#', '#', '#', '', '#'],
  '?': ['.###.', '#...#', '....#', '...#.', '..#..', '', '..#..'],
  '-': ['', '', '', '###'],
  '—': ['', '', '', '#####'],
  '–': ['', '', '', '####'],
  '+': ['', '..#..', '..#..', '#####', '..#..', '..#..'],
  '=': ['', '', '####', '', '####'],
  '/': ['....#', '...#.', '...#.', '..#..', '.#...', '.#...', '#....'],
  '(': ['.#', '#.', '#.', '#.', '#.', '#.', '.#'],
  ')': ['#.', '.#', '.#', '.#', '.#', '.#', '#.'],
  '"': ['#.#', '#.#'],
  "'": ['#', '#'],
  '%': ['##...', '##..#', '...#.', '..#..', '.#...', '#..##', '...##'],
  '×': ['', '', '#...#', '.#.#.', '..#..', '.#.#.', '#...#'],
  '·': ['', '', '', '#'],
  '…': ['', '', '', '', '', '', '#.#.#'],
  '‹': ['', '', '..#', '.#.', '#..', '.#.', '..#'],
  '›': ['', '', '#..', '.#.', '..#', '.#.', '#..'],
  '<': ['', '...#', '..#.', '.#..', '#...', '.#..', '..#.', '...#'],
  '>': ['', '#...', '.#..', '..#.', '...#', '..#.', '.#..', '#...'],
  '*': ['', '#.#', '.#.', '#.#'],
  '_': ['', '', '', '', '', '', '', '', '#####'],
  '°': ['.#.', '#.#', '.#.']
};
const ACENTOS = {
  agudo: ['..#', '.#.'], grave: ['#..', '.#.'], circunflexo: ['.#.', '#.#'], til: ['.##.#', '#.##.']
};
const COMPOSTOS = {
  'á': ['a', 'agudo'], 'à': ['a', 'grave'], 'â': ['a', 'circunflexo'], 'ã': ['a', 'til'],
  'é': ['e', 'agudo'], 'ê': ['e', 'circunflexo'], 'í': ['i', 'agudo'], 'ó': ['o', 'agudo'],
  'ô': ['o', 'circunflexo'], 'õ': ['o', 'til'], 'ú': ['u', 'agudo'],
  'Á': ['A', 'agudo'], 'À': ['A', 'grave'], 'Â': ['A', 'circunflexo'], 'Ã': ['A', 'til'],
  'É': ['E', 'agudo'], 'Ê': ['E', 'circunflexo'], 'Í': ['I', 'agudo'], 'Ó': ['O', 'agudo'],
  'Ô': ['O', 'circunflexo'], 'Õ': ['O', 'til'], 'Ú': ['U', 'agudo']
};
// grade do glifo: 2 linhas para o acento da maiúscula + 9 (maiúscula e descendente)
const FONTE_TOPO = 2, FONTE_LINHAS = FONTE_TOPO + 9, FONTE_BASE = FONTE_TOPO + 7;

// glifo como lista de pontos [x, y] na grade, e a largura
function glifo(ch) {
  const pontos = [];
  const pintar = (linhas, dy, dx = 0) => linhas.forEach((l, y) => [...l].forEach((c, x) => { if (c === '#') pontos.push([x + dx, y + dy]); }));
  let base = ch, acento = null;
  if (COMPOSTOS[ch]) [base, acento] = COMPOSTOS[ch];
  if (ch === 'ç' || ch === 'Ç') base = ch === 'ç' ? 'c' : 'C';
  let linhas = GLIFOS[base];
  if (!linhas) return null;
  if (base === 'i' && acento) linhas = ['', '', ...linhas.slice(2)];   // o acento toma o lugar do pingo
  const w = Math.max(...linhas.map(l => l.length));
  pintar(linhas, FONTE_TOPO);
  if (acento) {
    const a = ACENTOS[acento], aw = Math.max(...a.map(l => l.length)), dx = Math.floor((w - aw) / 2);
    const maiuscula = base === base.toUpperCase();
    pintar(a, maiuscula ? 0 : FONTE_TOPO, dx);   // maiúscula: acento nas 2 linhas de cima da grade
  }
  if (ch === 'ç' || ch === 'Ç') pintar(['..#..', '.##..'], FONTE_BASE, Math.floor((w - 5) / 2));
  return { pontos, w };
}
const FONTE_CARACTERES = [...Object.keys(GLIFOS), ...Object.keys(COMPOSTOS), 'ç', 'Ç'];
const FONTE_CORPO = '#FFFFFF', FONTE_CONTORNO = '#1E0E16';

// folha da fonte: cada glifo com contorno de 1 px (cabe 1 px de cada lado)
// duas fontes com o mesmo desenho e a mesma medida: "pixel" com contorno (menus, por cima de
// fundo animado) e "texto" sem contorno (texto escuro em papel, como a carta de derrota)
function exportarFonte() {
  saida.fontes = { pixel: folhaFonte(true), texto: folhaFonte(false) };
}
function folhaFonte(comContorno) {
  const W = 256, glifos = [];
  let x = 0, y = 0;
  const lista = FONTE_CARACTERES.map(ch => ({ ch, g: glifo(ch) })).filter(e => e.g);
  const altura = FONTE_LINHAS + 2;
  const linhasFolha = Math.ceil(lista.reduce((s, e) => s + e.g.w + 3, 0) / W) + 1;
  const tela = document.createElement('canvas'); tela.width = W; tela.height = linhasFolha * altura;
  const ctx = tela.getContext('2d');
  for (const { ch, g } of lista) {
    const gw = g.w + 2;
    if (x + gw > W) { x = 0; y += altura; }
    const cam = new Camada(gw, altura);
    for (const [px, py] of g.pontos) cam.set(px + 1, py + 1, FONTE_CORPO);
    if (comContorno) cam.contornar(FONTE_CONTORNO);
    ctx.drawImage(cam.paraTela(), x, y);
    glifos.push({ id: ch.codePointAt(0), x, y, w: gw, h: altura, xoffset: -1, yoffset: -1, xadvance: g.w + 1 });
    x += gw + 1;
  }
  return { png: png(tela), glifos, tamanho: FONTE_LINHAS + 1, altura_linha: FONTE_LINHAS + 1, base: FONTE_BASE, largura: W, altura: tela.height };
}

// escreve um texto numa camada com a fonte, ampliado "escala" vezes; cor(x, y) escolhe a cor do corpo
function escreverPx(cam, texto, x0, y0, escala, cor, contorno, espessura = 1) {
  const corpo = new Camada(cam.W, cam.H);
  let x = x0;
  for (const ch of texto) {
    const g = glifo(ch);
    if (!g) { x += 4 * escala; continue; }
    for (const [px, py] of g.pontos) for (let i = 0; i < escala; i++) for (let j = 0; j < escala; j++) {
      const X = x + px * escala + i, Y = y0 + (py - FONTE_TOPO) * escala + j;
      corpo.set(X, Y, cor(X - x0, Y - y0));
    }
    x += (g.w + 1) * escala;
  }
  for (let k = 0; k < espessura; k++) corpo.contornar(contorno);
  cam.colar(corpo);
  return x - x0;
}
const larguraTexto = (texto, escala) => [...texto].reduce((s, ch) => { const g = glifo(ch); return s + (g ? (g.w + 1) * escala : 4 * escala); }, 0);

/* ---------- título ----------
   A logo antiga em pixel art: "CURUPIRA" em tábuas de madeira pregadas (cada letra são tábuas
   com veio, contorno escuro e uma sombra), espinhos de pau no C, cipó trançado passando na
   frente e atrás das letras, musgo no alto e cogumelos que brilham (verdes e laranja). Embaixo,
   uma tábua comprida com "O PROTETOR DA FLORESTA" entalhado. */
const LOGO = {
  W: 276, H: 100,
  madeira: ['#3E1E0E', '#6A3818', '#8E5226', '#B06C34', '#D08E4A', '#EAB46E'],   // do escuro ao claro
  contorno: '#1E0C06', sombra: '#140804',
  cipo: '#2E6A22', cipoS: '#1C4416', cipoL: '#5AA03A', folha: '#4E9A30', folhaL: '#8CCB4A',
  musgo: '#5E8E26', musgoL: '#9CC23E',
  verde: ['#1E7A3A', '#3ED06A', '#9CFFB0', '#E0FFE6'], laranja: ['#A8400E', '#F08A1E', '#FFC85A', '#FFF0C0'],
  pe: '#E8E0C8', peS: '#B8AE94',
  entalhe: '#F6E4B4', entalheS: '#4A2410', prego: '#D8D2C2'
};
// traços de cada letra numa caixa de 24×32 (linhas de tábuas); o arco vira uma lista de pontos
const arcoLogo = (cx, cy, r, a0, a1, passo = 12) => {
  const pts = [];
  for (let a = a0; a0 < a1 ? a <= a1 + 0.01 : a >= a1 - 0.01; a += a0 < a1 ? passo : -passo) pts.push(pt(cx + Math.cos(a * Math.PI / 180) * r, cy + Math.sin(a * Math.PI / 180) * r));
  return pts;
};
const BOJO_LOGO = [pt(4, 4.5), pt(13, 4.5), ...arcoLogo(13, 11, 6.5, -90, 90).slice(1, -1), pt(13, 17.5), pt(4, 17.5)];
const LETRAS_LOGO = {
  C: { w: 24, tabuas: [arcoLogo(13, 16, 11.5, 50, 310)] },
  U: { w: 24, tabuas: [[pt(4, 2), pt(4, 21), ...arcoLogo(12, 21, 8, 180, 0).slice(1, -1), pt(20, 21), pt(20, 2)]] },
  R: { w: 23, tabuas: [[pt(4, 2), pt(4, 31)], BOJO_LOGO, [pt(10, 17.5), pt(20, 31)]] },
  P: { w: 22, tabuas: [[pt(4, 2), pt(4, 31)], BOJO_LOGO] },
  I: { w: 14, tabuas: [[pt(7, 2), pt(7, 31)], [pt(2.5, 3.5), pt(11.5, 3.5)], [pt(2.5, 29.5), pt(11.5, 29.5)]] },
  A: { w: 24, tabuas: [[pt(2.5, 31), pt(12, 2)], [pt(12, 2), pt(21.5, 31)], [pt(6.5, 20.5), pt(17.5, 20.5)]] }
};
// distância de p ao segmento ab, e o quanto anda ao longo dele (u) e para o lado (d, com sinal)
function noSegmento(p, a, b) {
  const vx = b.x - a.x, vy = b.y - a.y, L = Math.hypot(vx, vy) || 1, ux = vx / L, uy = vy / L;
  const t = clamp((p.x - a.x) * ux + (p.y - a.y) * uy, 0, L);
  const qx = a.x + ux * t, qy = a.y + uy * t;
  return { dist: Math.hypot(p.x - qx, p.y - qy), d: (p.x - a.x) * -uy + (p.y - a.y) * ux, ao: t };
}
// uma tábua: a linha "pts" com largura w, veio correndo ao longo dela, luz em cima e contorno
function tabuaLogo(W, H, pts, w, sem) {
  const t = new Camada(W, H), M = LOGO.madeira;
  let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
  for (const q of pts) { x0 = Math.min(x0, q.x); y0 = Math.min(y0, q.y); x1 = Math.max(x1, q.x); y1 = Math.max(y1, q.y); }
  let comprimento = 0;
  const inicio = pts.map((q, i) => { const c = comprimento; if (i < pts.length - 1) comprimento += Math.hypot(pts[i + 1].x - q.x, pts[i + 1].y - q.y); return c; });
  for (let y = Math.floor(y0 - w); y <= y1 + w; y++) for (let x = Math.floor(x0 - w); x <= x1 + w; x++) {
    const p = pt(x + 0.5, y + 0.5);
    let melhor = null;
    for (let i = 0; i < pts.length - 1; i++) {
      const r = noSegmento(p, pts[i], pts[i + 1]);
      if (!melhor || r.dist < melhor.dist) melhor = { ...r, ao: r.ao + inicio[i] };
    }
    // ponta da tábua um pouco lascada (não fica redonda)
    if (!melhor || melhor.dist > w / 2) continue;
    // veio: faixas ao longo da tábua que ondulam devagar, com nós de vez em quando
    const lado = melhor.d + w / 2 + Math.sin(melhor.ao * 0.35 + sem) * 0.9;
    const no = Math.hypot(melhor.ao - (7 + hash(sem) * 10), melhor.d - (hash(sem * 3) - 0.5) * 2) < 1.6;
    const veio = (Math.floor(lado * 1.3) + Math.floor(hash(Math.floor(melhor.ao / 5) + sem * 7) * 2)) % 3 === 0;
    t.set(x, y, no ? M[1] : veio ? M[2] : M[3]);
  }
  // luz na borda de cima e na da esquerda; sombra embaixo e à direita
  const muda = [];
  for (const [x, y] of t.pixels()) {
    if (!t.get(x, y)) continue;
    if (!t.get(x, y - 1)) muda.push([x, y, M[5]]);
    else if (!t.get(x, y - 2) || !t.get(x - 1, y)) muda.push([x, y, M[4]]);
    else if (!t.get(x, y + 1) || !t.get(x + 1, y)) muda.push([x, y, M[1]]);
  }
  for (const [x, y, c] of muda) t.set(x, y, c);
  // prego perto da ponta de cima
  const pg = pts[0].y < pts[pts.length - 1].y ? pts[0] : pts[pts.length - 1];
  if (pts.length === 2) { t.set(Math.round(pg.x) - 1, Math.round(pg.y) + 2, LOGO.prego); t.set(Math.round(pg.x) - 1, Math.round(pg.y) + 3, M[0]); }
  return t.contornar(LOGO.contorno);
}
// cogumelo: chapéu redondo com pintas claras, pé claro; "c" é a paleta (escuro, base, luz, brilho)
function cogumeloLogo(cam, x, y, r, c) {
  const k = new Camada(cam.W, cam.H);
  for (let j = 0; j < Math.max(3, r); j++) { k.set(x, y - j, LOGO.pe); k.set(x + 1, y - j, j % 2 ? LOGO.peS : LOGO.pe); }
  const topo = y - Math.max(3, r) - 1;
  for (let j = -r; j <= 1; j++) for (let i = -r - 1; i <= r + 1; i++) {
    const u = (i / (r + 1.2)) ** 2 + ((j + 0.5) / (r * 0.9 + 0.6)) ** 2;
    if (u > 1 || j > 0 && Math.abs(i) > r - 1) continue;
    k.set(x + i, topo + j, j >= 0 ? c[0] : u < 0.35 && j < -r / 2 ? c[2] : c[1]);
  }
  if (r >= 3) { k.set(x - 1, topo - r + 1, c[3]); k.set(x + 2, topo - 1, c[2]); }
  cam.colar(k.contornar(LOGO.contorno));
}
function tituloPx() {
  const { W, H } = LOGO, cam = new Camada(W, H);
  const letras = [...'CURUPIRA'];
  // tamanho, inclinação e altura de cada letra (a logo antiga é toda torta, de propósito)
  const jeito = [[1.12, -6, 1], [1, 3, -1], [1, -2, 1], [1.02, 4, -2], [1.04, -3, 0], [1, 2, -1], [1.02, -4, 1], [1.1, 5, -2]];
  const ESP = 3, Y0 = 16;
  const larguraTotal = letras.reduce((s, ch, i) => s + LETRAS_LOGO[ch].w * jeito[i][0] + ESP, -ESP);
  let xl = Math.round((W - larguraTotal) / 2);
  const caixas = [];
  const corpo = new Camada(W, H);
  letras.forEach((ch, i) => {
    const L = LETRAS_LOGO[ch], [esc, ang, dy] = jeito[i];
    const cx = L.w / 2, cy = 16;
    const tr = q => { const r = rot(pt(q.x - cx, q.y - cy), ang); return pt(xl + (r.x + cx) * esc, Y0 + dy + (r.y + cy) * esc); };
    // espinhos de pau no lado de fora do C (atrás dele)
    if (ch === 'C') for (let k = 0; k < 6; k++) {
      const a = (125 + k * 23) * Math.PI / 180, base = tr(pt(13 + Math.cos(a) * 14, 16 + Math.sin(a) * 14));
      const ponta = tr(pt(13 + Math.cos(a) * (21 + hash(k) * 3), 16 + Math.sin(a) * (21 + hash(k) * 3)));
      const e = new Camada(W, H);
      for (let s = 0; s <= 1; s += 0.05) e.traco([lerp(base, ponta, s), lerp(base, ponta, s)], mix(5, 1, s), s < 0.5 ? LOGO.madeira[3] : LOGO.madeira[4]);
      corpo.colar(e.contornar(LOGO.contorno));
    }
    L.tabuas.forEach((tab, j) => corpo.colar(tabuaLogo(W, H, tab.map(tr), 7.4 * esc, i * 11 + j * 3)));
    caixas.push({ x0: xl, x1: xl + L.w * esc, ch });
    xl += L.w * esc + ESP;
  });
  corpo.contornar(LOGO.contorno);   // contorno de 2 px em volta da palavra, para separar do fundo
  // musgo no alto de algumas letras
  const musgo = [];
  for (const [x, y] of corpo.pixels()) {
    if (!corpo.get(x, y) || corpo.get(x, y - 1) || corpo.get(x, y) === LOGO.contorno && corpo.get(x, y + 1) === null) continue;
    const n = hash(Math.floor(x / 5) * 3.7 + 1);
    if (n > 0.45 && y < Y0 + 30) { musgo.push([x, y, LOGO.musgo]); musgo.push([x, y + 1, hash(x * 1.7) > 0.5 ? LOGO.musgoL : LOGO.musgo]); if (hash(x * 2.3) > 0.6) musgo.push([x, y - 1, LOGO.musgoL]); }
  }
  for (const [x, y, c] of musgo) corpo.set(x, y, c);
  // a tábua de baixo com o subtítulo entalhado
  const sub = 'O PROTETOR DA FLORESTA';
  const larg = [...sub].reduce((s, ch) => s + (ch === ' ' ? 4 : GLIFOS[ch][0].length + 1), -1);
  const tx0 = Math.round((W - larg) / 2), ty = 64, bx0 = tx0 - 12, bx1 = tx0 + larg + 12;
  const tabua = tabuaLogo(W, H, [pt(bx0, 70.5), pt(bx1, 69.5)], 15, 99);
  // entalhe: o corte escuro um pixel abaixo e a letra clara por cima
  let x = tx0;
  for (const ch of sub) {
    if (ch === ' ') { x += 4; continue; }
    const g = GLIFOS[ch];
    g.forEach((l, j) => [...l].forEach((q, i) => { if (q === '#') { tabua.set(x + i, ty + j + 1, LOGO.entalheS); } }));
    g.forEach((l, j) => [...l].forEach((q, i) => { if (q === '#') tabua.set(x + i, ty + j, LOGO.entalhe); }));
    x += g[0].length + 1;
  }
  for (const px of [bx0 + 3, bx1 - 4]) { tabua.set(px, 67, LOGO.prego); tabua.set(px, 68, LOGO.madeira[0]); }
  // cipó: uma onda que sai da ponta da tábua, sobe pelo C e corre pelas letras, trançando
  const cipo = [];
  // (passa no pé das letras: na frente nas voltas de baixo, atrás nas de cima)
  for (let s = 0; s <= 1; s += 0.004) {
    const xx = mix(6, W - 6, s), onda = Math.sin(s * TAU * 5.5 + 0.4);
    cipo.push({ q: pt(xx, Y0 + 40 + onda * 6 - Math.pow(Math.abs(s - 0.5) * 2, 3) * 10), frente: onda > 0.15 });
  }
  const tras = new Camada(W, H), frente = new Camada(W, H);
  for (const { q, frente: naFrente } of cipo) (naFrente ? frente : tras).traco([q, q], 2.6, LOGO.cipo);
  // e um segundo que corre na beira de baixo da tábua e enrola nas pontas
  for (let s = 0; s <= 1; s += 0.003) {
    const xx = mix(bx0 - 8, bx1 + 8, s), ponta = Math.max(0, 1 - Math.min(s, 1 - s) * 14);
    const yy = 78 + Math.sin(s * TAU * 6) * 1.5 - ponta * 9 * Math.abs(Math.sin(s * TAU * 9));
    (ponta > 0.2 || Math.sin(s * TAU * 6) > 0.3 ? frente : tras).traco([pt(xx, yy), pt(xx, yy)], 2.2, LOGO.cipo);
  }
  for (const c of [tras, frente]) {
    const muda = [];
    for (const [px, py] of c.pixels()) if (c.get(px, py) && !c.get(px, py - 1)) muda.push([px, py, LOGO.cipoL]);
    for (const [px, py, cor] of muda) c.set(px, py, cor);
    c.contornar(LOGO.cipoS);
  }
  // folhinhas no cipó da frente
  for (let i = 10; i < cipo.length; i += 23) {
    const q = cipo[i].q, lado = i % 2 ? 1 : -1;
    frente.carimbo(lado > 0 ? ['.LL', 'LFF', 'FF.'] : ['LL.', 'FFL', '.FF'], Math.round(q.x) + (lado > 0 ? 1 : -3), Math.round(q.y) + (lado > 0 ? -3 : 1), { L: LOGO.folhaL, F: LOGO.folha });
  }
  // sombra de tudo, deslocada para baixo e para a direita
  const tudo = new Camada(W, H);
  tudo.colar(tras); tudo.colar(tabua); tudo.colar(corpo); tudo.colar(frente);
  for (const [px, py] of tudo.pixels()) if (tudo.get(px, py)) { if (!tudo.get(px + 2, py + 3)) cam.set(px + 2, py + 3, LOGO.sombra); }
  cam.colar(tras); cam.colar(tabua); cam.colar(corpo); cam.colar(frente);
  // cogumelos: verdes em cima do primeiro R e no pé do segundo U, laranja no I e na ponta do A
  const topoEm = xm => { for (let y = 0; y < H; y++) if (corpo.get(xm, y) && corpo.get(xm, y) !== LOGO.musgoL) return y; return 30; };
  const meio = i => Math.round((caixas[i].x0 + caixas[i].x1) / 2);
  cogumeloLogo(cam, meio(2) - 2, topoEm(meio(2) - 2) + 1, 4, LOGO.verde);
  cogumeloLogo(cam, meio(2) + 5, topoEm(meio(2) + 5) + 1, 2, LOGO.verde);
  cogumeloLogo(cam, Math.round(caixas[3].x1) - 1, Y0 + 33, 3, LOGO.verde);
  cogumeloLogo(cam, Math.round(caixas[3].x1) + 4, Y0 + 34, 2, LOGO.verde);
  cogumeloLogo(cam, meio(5) + 3, topoEm(meio(5) + 3) + 1, 4, LOGO.laranja);
  cogumeloLogo(cam, meio(5) - 4, topoEm(meio(5) - 4) + 1, 2, LOGO.laranja);
  cogumeloLogo(cam, Math.round(caixas[7].x1) + 2, Y0 + 26, 3, LOGO.laranja);
  cogumeloLogo(cam, bx1 - 6, 62, 3, LOGO.laranja);
  // esporos brilhando em volta dos cogumelos
  for (const [cx, cy, c] of [[meio(2), Y0 - 10, LOGO.verde], [caixas[3].x1, Y0 + 26, LOGO.verde], [meio(5), Y0 - 10, LOGO.laranja], [caixas[7].x1, Y0 + 18, LOGO.laranja]])
    for (let k = 0; k < 7; k++) {
      const px = Math.round(cx + (hash(cx + k * 3.1) - 0.5) * 22), py = Math.round(cy + (hash(cy + k * 5.3) - 0.5) * 12);
      if (!cam.get(px, py)) cam.set(px, py, k % 3 ? c[2] : c[3]);
    }
  return cam;
}

/* ---------- fundo do menu: a mata fechada ----------
   Dentro da floresta amazônica quase não se vê céu: fileiras de troncos finos, cada uma mais
   clara e azulada que a da frente (a umidade do ar), copas emendadas no alto, açaís, cipós, e
   feixes de luz entrando pelos buracos do dossel. Nas beiras, troncos grandes escuros emolduram
   a tela; no meio fica uma clareira mais clara, onde ficam a logo e os botões. Embaixo, a trilha
   onde o Curupira fica parado. t (0..4) anima vaga-lumes, folhas caindo e o brilho da luz. */
const MATA_MENU = {
  ceu: ['#CFE4D2', '#DCEACB', '#EAEDC0'],
  longe: ['#9DBFA8', '#8CB098', '#7FA28B', '#B4D0BA'], longeTronco: ['#B2C8B6', '#9CB4A2'],
  meio: ['#5F9070', '#517F61', '#446F53', '#74A47E'], meioTronco: ['#869A86', '#6E826E', '#9EB09A'],
  perto: ['#2F5E3A', '#244C2E', '#1A3C24', '#447A44'], pertoTronco: ['#4E4A38', '#3C392C', '#66604A'],
  dossel: ['#1C3A22', '#132C18', '#2A5232', '#3A6A3C'],
  grandeTronco: ['#3A2A1E', '#2A1E16', '#4E3A2A', '#1C140E'],
  luz: '#F4F0C8', vagalume: ['#FFF6A0', '#D8F060'],
  terra: ['#6A4428', '#553420', '#3E2416', '#8A5C36'], grama: ['#4E8E34', '#3A7028', '#7AB84A'],
  samambaia: ['#2E6A2C', '#22502A', '#4E8C3A', '#78B04A']
};
const ruidoMenu = (x, y, e, sem = 0) => {
  const gx = x / e, gy = y / e, x0 = Math.floor(gx), y0 = Math.floor(gy), fx = suave(gx - x0), fy = suave(gy - y0);
  const h = (i, j) => hash(i * 127.1 + j * 311.7 + sem * 74.7);
  return mix(mix(h(x0, y0), h(x0 + 1, y0), fx), mix(h(x0, y0 + 1), h(x0 + 1, y0 + 1), fx), fy);
};
const ditMenu = (x, y, u) => { const m = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5][(y % 4) * 4 + (x % 4)]; return u * 16 > m + 0.5; };
// mistura duas cores hex (u = 0 dá a primeira)
function misturaHex(a, b, u) {
  const A = hexRgb(a), B = hexRgb(b);
  return '#' + A.map((v, i) => Math.round(mix(v, B[i], u)).toString(16).padStart(2, '0')).join('').toUpperCase();
}
const CHAO_MENU = 220;
function fileiraMenu(cam, o) {
  const W = cam.W, [base, sombra, sombra2, luz] = o.folha, [tc, ts, tl] = [o.tronco[0], o.tronco[1], o.tronco[2] || o.tronco[0]];
  const folhagem = (x, y, borda) => {
    const n = ruidoMenu(x, y, 3, o.sem * 5), m = ruidoMenu(x, y, 9, o.sem * 5 + 1);
    return borda ? luz : n > 0.74 ? luz : n < 0.2 ? sombra2 : m < 0.4 ? sombra : base;
  };
  const topo = x => o.copa - 10 + ruidoMenu(x, 0, 22, o.sem * 7) * 26 + ruidoMenu(x, 0, 6, o.sem * 7 + 1) * 6;
  const fundoCopa = x => topo(x) + 26 + ruidoMenu(x, 0, 14, o.sem * 9) * 30;
  const sub = x => o.sub + ruidoMenu(x, 0, 10, o.sem * 11) * 16 - (ruidoMenu(x, 0, 4, o.sem * 11 + 1) > 0.66 ? 6 : 0);
  if (o.parede) for (let x = 0; x < W; x++) for (let y = Math.max(0, Math.floor(topo(x))); y < CHAO_MENU; y++) cam.set(x, y, folhagem(x, y, y - topo(x) < 1.5));
  for (let x0 = 0, k = 0; x0 < W; k++) {
    const w = Math.round(mix(o.larg[0], o.larg[1], hash(k * 3.1 + o.sem))), x = Math.round(x0 + hash(k * 7.3 + o.sem) * o.passo * 0.6);
    const torto = (hash(k * 1.3 + o.sem) - 0.5) * 0.06;
    for (let y = Math.floor(topo(x) + 8); y < CHAO_MENU; y++) {
      const dx = Math.round((CHAO_MENU - y) * torto);
      for (let i = 0; i < w; i++) cam.set(x + i + dx, y, i === 0 ? tl : i >= w - 1 - (w > 4 ? 1 : 0) ? ts : (w > 4 && (y + k * 5) % 23 === 0) ? ts : tc);
    }
    x0 += o.passo * (0.6 + hash(k * 5.9 + o.sem) * 0.8);
  }
  for (let x = 0; x < W; x++) {
    const t0 = topo(x), t1 = fundoCopa(x), s0 = sub(x);
    for (let y = Math.max(0, Math.floor(t0)); y < t1; y++) cam.set(x, y, folhagem(x, y, y - t0 < 1.5));
    if (hash(x * 0.37 + o.sem) > 0.8) for (let y = Math.floor(t1); y < t1 + 2 + hash(x + o.sem) * 6; y++) cam.set(x, y, sombra);
    for (let y = Math.floor(s0); y < CHAO_MENU; y++) cam.set(x, y, folhagem(x, y + 40, y - s0 < 1.5));
  }
}
function acaiMenu(cam, x, topo, folha, tronco, sem) {
  x = Math.round(x);
  for (let y = Math.floor(topo); y < CHAO_MENU; y++) { cam.set(x, y, tronco[0]); cam.set(x + 1, y, (y % 7) ? tronco[1] : tronco[0]); }
  for (let k = 0; k < 7; k++) {
    const a = (-170 + k * 26.6 + (hash(sem + k) - 0.5) * 12) * Math.PI / 180, L = 14 + hash(sem * 3 + k) * 8;
    for (let i = 0; i <= L; i++) {
      const u = i / L, px = x + 0.5 + Math.cos(a) * i, py = topo + Math.sin(a) * i + 0.9 * L * u * u;
      cam.set(px, py, folha[1]);
      if (i > 2 && i % 2 === 0) for (let j = 1; j <= 2 + Math.round((1 - u) * 3); j++) cam.set(px + (j > 2 ? Math.sign(Math.cos(a)) : 0), py + j, j === 1 ? folha[0] : folha[k % 2 ? 1 : 3]);
    }
  }
}
// tronco grande da frente, nas beiras da tela, com sapopemas no pé e cipós pendurados
function troncoGrandeMenu(cam, x, w, sem) {
  const C = MATA_MENU.grandeTronco, t = new Camada(cam.W, cam.H);
  for (let y = 0; y <= CHAO_MENU + 2; y++) {
    const raiz = y > CHAO_MENU - 30 ? Math.pow((y - (CHAO_MENU - 30)) / 30, 2) * 26 : 0, ww = w + raiz;
    const ondula = Math.sin(y * 0.025 + sem) * 2;
    for (let i = -ww / 2; i < ww / 2; i++) {
      const u = (i + ww / 2) / ww, px = Math.round(x + i + ondula);
      const risco = Math.round(px * 0.6 + Math.sin(y * 0.15 + px) * 1.5) % 6 === 0 && ruidoMenu(px, y, 3, sem) > 0.35;
      t.set(px, y, u < 0.2 ? C[1] : u > 0.8 ? C[2] : risco ? C[3] : C[0]);
    }
  }
  // musgo subindo pelo tronco
  for (const [px, py] of [...t.pixels()]) if (t.get(px, py) && ruidoMenu(px, py, 5, sem + 3) > 0.72 && py > 60) t.set(px, py, ruidoMenu(px, py, 2, sem) > 0.5 ? '#3E5E2A' : '#2E4A22');
  t.contornar('#0E0A08');
  cam.colar(t);
}
function cipoMenu(cam, x0, y0, x1, y1, curva, sem) {
  const pts = [];
  for (let s = 0; s <= 1; s += 0.01) pts.push(pt(mix(x0, x1, s), mix(y0, y1, s) + Math.sin(s * Math.PI) * curva));
  const c = new Camada(cam.W, cam.H);
  pts.forEach((q, i) => { c.set(q.x, q.y, '#3A5E26'); c.set(q.x, q.y + 1, '#24401A'); if (i % 9 === 4) c.carimbo(['gG', 'G.'], Math.round(q.x), Math.round(q.y) + 2, { g: '#6E9E3A', G: '#3E6E2A' }); });
  cam.colar(c);
}
// samambaia (folha comprida que se curva com folíolos dos dois lados)
function samambaiaMenu(cam, x, y, L, ang, sem, t) {
  const S = MATA_MENU.samambaia, mexe = Math.sin(t * TAU / 2 + sem) * 3;
  for (let i = 0; i < L; i++) {
    const u = i / L, a = (ang + u * 50 * Math.sign(Math.cos(ang * Math.PI / 180)) + mexe * u) * Math.PI / 180;
    const px = x + Math.cos(a) * i, py = y + Math.sin(a) * i + u * u * L * 0.5;
    cam.set(px, py, S[1]);
    if (i % 2 === 0 && i > 1) {
      const fol = Math.round((1 - u) * 4) + 1;
      for (let j = 1; j <= fol; j++) { cam.set(px - Math.sin(a) * j, py + Math.cos(a) * j * 0.6 + j * 0.4, j === fol ? S[2] : S[0]); cam.set(px + Math.sin(a) * j, py - Math.cos(a) * j * 0.6 + j * 0.4, j === fol ? S[3] : S[0]); }
    }
  }
}
function mataMenuPx(t) {
  const W = 480, H = 270, cam = new Camada(W, H), M = MATA_MENU;
  // céu claro e nublado, quase todo tapado
  for (let y = 0; y < CHAO_MENU; y++) {
    const u = clamp(y / 120, 0, 0.999) * (M.ceu.length - 1), i = Math.floor(u), f = u - i;
    for (let x = 0; x < W; x++) cam.set(x, y, ditMenu(x, y, f) ? M.ceu[Math.min(i + 1, M.ceu.length - 1)] : M.ceu[i]);
  }
  fileiraMenu(cam, { folha: M.longe, tronco: M.longeTronco, copa: 16, sub: 120, passo: 9, larg: [2, 3], parede: true, sem: 1 });
  for (let k = 0; k < 7; k++) acaiMenu(cam, 30 + k * 70 + hash(k * 2.9) * 40, 74 + hash(k * 4.1) * 26, M.longe, M.longeTronco, k * 1.7);
  fileiraMenu(cam, { folha: M.meio, tronco: M.meioTronco, copa: 28, sub: 152, passo: 18, larg: [3, 5], sem: 2 });
  for (let k = 0; k < 5; k++) acaiMenu(cam, 60 + k * 95 + hash(k * 3.3) * 50, 100 + hash(k * 5.7) * 24, M.meio, M.meioTronco, k * 2.3 + 9);
  for (let k = 0; k < 14; k++) {
    const x = hash(k * 6.1 + 2) * W, L = 50 + hash(k * 2.2) * 110;
    for (let y = 24; y < L; y++) cam.set(x + Math.sin(y * 0.06 + k) * 2.5, y, M.meio[2]);
  }
  fileiraMenu(cam, { folha: M.perto, tronco: M.pertoTronco, copa: 40, sub: 184, passo: 34, larg: [5, 8], sem: 3 });
  for (let k = 0; k < 4; k++) acaiMenu(cam, 90 + k * 110 + hash(k * 7.7) * 50, 118 + hash(k * 1.9) * 22, M.perto, M.pertoTronco, k * 3.1 + 20);
  // feixes de luz entrando na diagonal pelos buracos do dossel (clareiam a cor de baixo)
  const feixes = [[150, 22, 0.32], [232, 16, 0.42], [300, 12, 0.3], [356, 18, 0.24]];
  const brilho = 0.85 + 0.15 * Math.sin(t * TAU / 4);
  for (let y = 0; y < CHAO_MENU; y++) for (let x = 0; x < W; x++) {
    let u = 0;
    for (const [fx, larg, forca] of feixes) {
      const d = Math.abs(x - (fx - y * 0.45));
      if (d < larg / 2) u = Math.max(u, forca * (1 - d / (larg / 2)) * (0.4 + 0.6 * y / CHAO_MENU) * brilho);
    }
    if (u > 0.04) { const c = cam.get(x, y); if (c) cam.set(x, y, misturaHex(c, M.luz, ditMenu(x, y, (u * 3) % 1) ? Math.ceil(u * 3) / 3 * 0.55 : Math.floor(u * 3) / 3 * 0.55)); }
  }
  // dossel fechando o alto
  const [db, ds, dl, dl2] = M.dossel;
  for (let x = 0; x < W; x++) {
    const fundo = 6 + ruidoMenu(x, 0, 30, 41) * 22 + ruidoMenu(x, 0, 7, 42) * 8 + Math.pow(Math.abs(x - 240) / 240, 2) * 30;
    for (let y = 0; y < fundo; y++) {
      if (ruidoMenu(x, y, 6, 43) > 0.88 && y < fundo - 4 && Math.abs(x - 240) < 140) continue;
      const n = ruidoMenu(x, y, 3, 44);
      cam.set(x, y, fundo - y < 2 ? ds : n > 0.8 ? dl2 : n > 0.62 ? dl : n < 0.25 ? ds : db);
    }
    if (hash(x * 0.53 + 7) > 0.84) for (let y = Math.floor(fundo); y < fundo + 3 + hash(x) * 8; y++) cam.set(x, y, y % 3 ? ds : db);
  }
  // chão: terra batida com uma faixa de grama em cima e folhas secas, mais escura embaixo
  for (let y = CHAO_MENU; y < H; y++) for (let x = 0; x < W; x++) {
    const n = ruidoMenu(x, y, 4, 61), fundo = (y - CHAO_MENU) / (H - CHAO_MENU);
    let c = n > 0.8 ? M.terra[3] : n < 0.3 ? M.terra[1] : M.terra[0];
    if (fundo > 0.45) c = ditMenu(x, y, (fundo - 0.45) * 3) ? M.terra[2] : M.terra[1];
    if (hash(x * 1.93 + y * 7.31) > 0.985) c = '#B08A4A';
    cam.set(x, y, c);
  }
  for (let x = 0; x < W; x++) {
    const tufo = ruidoMenu(x, 0, 5, 63) > 0.6 ? 2 : 0;
    for (let y = CHAO_MENU - 1 - tufo; y < CHAO_MENU + 3 + (hash(x * 0.71) > 0.6 ? 1 : 0); y++) cam.set(x, y, y < CHAO_MENU ? M.grama[2] : y === CHAO_MENU ? M.grama[0] : M.grama[1]);
    if (hash(x * 1.31) > 0.82) cam.set(x, CHAO_MENU - 2 - tufo, M.grama[0]);
  }
  // troncos grandes nas beiras, cipós pendurados entre eles
  troncoGrandeMenu(cam, 18, 30, 1); troncoGrandeMenu(cam, 466, 34, 2); troncoGrandeMenu(cam, 64, 14, 3); troncoGrandeMenu(cam, 420, 16, 4);
  cipoMenu(cam, 30, 40, 140, 30, 34, 1); cipoMenu(cam, 340, 26, 456, 44, 30, 2); cipoMenu(cam, 64, 70, 110, 60, 22, 3);
  for (const [x, y0, L] of [[96, 46, 70], [384, 50, 96], [130, 34, 40]]) for (let y = y0; y < y0 + L; y++) { const px = x + Math.sin(y * 0.09 + x + t * TAU / 4) * 1.5; cam.set(px, y, '#3A5E26'); cam.set(px + 1, y, '#24401A'); if (y % 8 === 0) cam.carimbo(['gG'], Math.round(px), y, { g: '#6E9E3A', G: '#3E6E2A' }); }
  // samambaias e folhas grandes nos cantos de baixo
  for (const [x, y, L, a, s] of [[4, 226, 40, -50, 1], [16, 228, 34, -25, 2], [34, 224, 26, -65, 3], [476, 226, 40, -130, 4], [462, 228, 34, -155, 5], [446, 224, 26, -115, 6], [84, 222, 20, -55, 7], [398, 222, 20, -125, 8]])
    samambaiaMenu(cam, x, y, L, a, s, t);
  // folhas caindo e vaga-lumes
  for (let k = 0; k < 6; k++) {
    const fase = (t / 4 + hash(k * 3.3)) % 1, x = 80 + hash(k * 7.1) * 320 + Math.sin(fase * TAU * 2 + k) * 8, y = 20 + fase * 200;
    cam.carimbo(fase * 8 % 2 < 1 ? ['oO', 'O.'] : ['.O', 'Oo'], Math.round(x), Math.round(y), { o: '#C8A040', O: '#8A6A2A' });
  }
  for (let k = 0; k < 16; k++) {
    const x = Math.round(40 + hash(k * 1.7) * 400 + Math.sin(t * TAU / 4 + k) * 6), y = Math.round(90 + hash(k * 2.3) * 120 + Math.cos(t * TAU / 4 + k * 2) * 4);
    const aceso = Math.sin(t * TAU / 2 + k * 1.9) > -0.2;
    if (!aceso) continue;
    cam.set(x, y, M.vagalume[0]);
    if (Math.sin(t * TAU / 2 + k * 1.9) > 0.6) { cam.set(x - 1, y, M.vagalume[1]); cam.set(x + 1, y, M.vagalume[1]); cam.set(x, y - 1, M.vagalume[1]); cam.set(x, y + 1, M.vagalume[1]); }
  }
  return cam;
}

/* ---------- botões e painéis (9 fatias) ----------
   16×12 px de arte: borda de madeira, miolo plano; a sombra embaixo dá volume. */
function caixaUi(w, h, { fundo, borda, luz, sombra, contorno, cantos = true }) {
  const cam = new Camada(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const canto = cantos && (x === 0 || x === w - 1) && (y === 0 || y === h - 1);
    if (canto) continue;
    const bordaExt = x === 0 || y === 0 || x === w - 1 || y === h - 1;
    const bordaInt = x === 1 || y === 1 || x === w - 2 || y === h - 2;
    let cor = fundo;
    if (bordaExt) cor = contorno;
    else if (bordaInt) cor = y === h - 2 ? sombra : y === 1 ? luz : borda;
    cam.set(x, y, cor);
  }
  return cam;
}
const ESTILOS_UI = {
  normal: { fundo: '#2C3A2A', borda: '#6B3A20', luz: '#A86A38', sombra: '#3A1C10', contorno: '#160E12' },
  foco: { fundo: '#B8401A', borda: '#FFA82A', luz: '#FFD84A', sombra: '#A81A14', contorno: '#5C0F24' },
  hover: { fundo: '#3E6A2C', borda: '#86B83C', luz: '#C6E070', sombra: '#2C6A2C', contorno: '#0E1E2A' },
  apertado: { fundo: '#8A2A10', borda: '#E8360E', luz: '#FF6F1A', sombra: '#5C0F24', contorno: '#3A0C18' },
  desabilitado: { fundo: '#33363A', borda: '#55585C', luz: '#6E7276', sombra: '#26282C', contorno: '#141518' },
  painel: { fundo: '#1A2620', borda: '#4A3426', luz: '#6B4A2E', sombra: '#2A1E1A', contorno: '#0C1210' }
};
// amplia uma camada n vezes (para o StyleBoxTexture usar a imagem no tamanho da tela)
function ampliarTela(origem, n) {
  const tela = document.createElement('canvas'); tela.width = origem.width * n; tela.height = origem.height * n;
  const ctx = tela.getContext('2d'); ctx.imageSmoothingEnabled = false;
  ctx.drawImage(origem, 0, 0, tela.width, tela.height);
  return tela;
}
const ampliarCamada = (cam, n) => ampliarTela(cam.paraTela(), n);

function exportarMenu() {
  exportarFonte();
  saida.ui = {};
  // título recortado no que foi pintado, já ampliado 4×
  const r = tituloPx().recorte();
  saida.ui.titulo = { png: png(ampliarTela(r.tela, 4)), tamanho: [r.tela.width * 4, r.tela.height * 4] };
  for (const [nome, estilo] of Object.entries(ESTILOS_UI)) {
    const cam = caixaUi(16, 12, estilo);
    if (nome === 'foco') { cam.set(2, 2, PM.fogo6); cam.set(13, 2, PM.fogo6); }
    saida.ui['botao_' + nome] = { png: png(ampliarCamada(cam, 4)), tamanho: [64, 48], margem: 12 };
  }
  // fundo dos menus: a mata fechada, 8 quadros (vaga-lumes, folhas caindo e samambaias mexendo)
  saida.arenas.menu = {
    fps: 4, fundo: Array.from({ length: 8 }, (_, k) => png(mataMenuPx(k * 0.5).paraTela())),
    frente: null, chao_y: 220, curupira_x: 110
  };
}
