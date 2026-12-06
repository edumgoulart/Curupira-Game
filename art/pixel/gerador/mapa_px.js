/* mapa_px.js — o mapa do mundo: visão de cima, em diagonal (uns 45°), como um tabuleiro.
   1440×810 px de arte (×4 = 5760×3240, a câmera segue o Curupira; a tela mostra 480×270 por vez).
   No meio, a samaúma do Curupira, enorme, numa clareira de terra batida com uma placa na saída de
   cada trilha (fogo, caldeirão, boto e fábrica, apontando para a área). Dela saem trilhas de terra
   vermelha para as quatro áreas, por dentro da mata fechada (só os corredores das trilhas são
   abertos). A mata muda de jeito no caminho: para a Cuca fica escura, de árvores tortas com
   barba-de-velho; para a Mula fica cinza de fumaça (e volta a ficar verde quando ela é libertada);
   para a fábrica aparecem tocos, troncos caídos e árvores marcadas com X para o corte; e perto dos
   rios e do Boto, buritis, açaís e embaúbas brancas.
     - Mula (embaixo, à esquerda): mata pegando fogo; entra-se por um arco de castanheiras em chamas.
     - Cuca (em cima, à esquerda): mata fechada e escura, com névoa e a luz verde do caldeirão.
     - Boto (embaixo, à direita): o encontro das águas, como o desenho do Eduardo. O rio Negro
       (escuro) desce do alto, faz a curva e corre para a direita; o Solimões (barrento) sobe na
       diagonal de baixo e encosta nele por baixo, na ponta da praia de areia branca. Dali os dois
       seguem lado a lado até a borda do mapa, o Negro em cima e o Solimões embaixo, com praia
       nas margens do Negro e mata fechada em cima e embaixo. Da ponta da areia, olhando rio
       abaixo, o Negro fica à esquerda e o Solimões à direita: é a vista da luta (arenas_px.js,
       encontroDasAguasPx).
     - Máquina (em cima, à direita): o prédio da empresa, cercado, entre o Negro e o Solimões, com a
       mata derrubada em volta e o portão trancado até os três seres serem libertados. A trilha
       atravessa o rio Negro por uma ponte.
   As árvores são da Amazônia: castanheiras altas, embaúbas de tronco claro, touceiras de açaí e
   buritis na beira d'água. A samaúma do meio é a maior de todas.
   O mapa sai em partes:
     - fundo (16 quadros, laço de 2 s): chão, água, mata fechada, prédio, tudo que nunca fica
       na frente do Curupira e nunca muda com o progresso;
     - objetos: árvores, palmeiras, cerca, bandeiras, as criaturas libertadas... cada um com a base
       marcada; o jogo ordena pela altura (y-sort), então o Curupira passa atrás ou na frente deles.
       Alguns ficam numa camada fixa (z): o fogo da mata e a luz do caldeirão por baixo de tudo, a
       névoa e a fumaça por cima. Os que mudam com o progresso têm "mostrar": o fogo da Mula some
       depois que ela é libertada, a névoa da Cuca levanta, e cada criatura aparece na sua área.
   E uma máscara de onde dá para andar (andavel.png), tirada do mesmo desenho. */

const MAPA_W = 1440, MAPA_H = 810, QUADROS_MAPA = 16, LACO_MAPA = 2;
const voltaM = (t, k = 1) => (t / LACO_MAPA * k) % 1;
const CONTORNO_MAPA = '#14200E';

/* ---------- geometria ---------- */
const HUB = pt(720, 570);
const MAPA_INICIO = pt(720, 562);
const SAMAUMA = pt(720, 500);
// a clareira de terra em volta da samaúma (elipse: a vista é inclinada)
const CLAREIRA = { c: pt(720, 516), rx: 98, ry: 56 };
const naClareira = (x, y) => Math.hypot((x - CLAREIRA.c.x) / CLAREIRA.rx, (y - CLAREIRA.c.y) / CLAREIRA.ry);
// os rios: o Negro desce do alto, faz a curva e corre para a direita; o Solimões sobe na diagonal
// e encosta nele por baixo na ponta da areia (a entrada do Boto). Dali os dois correm lado a lado
// (cada um na sua faixa, coladas) até a borda, e a linha entre as duas águas fica onde elas se tocam
const ENCONTRO = pt(1245, 550);
const I_ENCONTRO = 9;   // o ponto do Negro onde ele passa a correr colado ao Solimões
const RIO_NEGRO = [pt(848, -24), pt(838, 92), pt(858, 206), pt(924, 308), pt(1030, 404), pt(1062, 466), pt(1098, 510), pt(1142, 532), pt(1190, 534),
  pt(1239, 528), pt(1306, 512), pt(1384, 490), pt(1474, 466)];
const RIO_SOLIMOES = [pt(1132, 850), pt(1138, 792), pt(1160, 728), pt(1196, 668), pt(1236, 618), pt(1272, 582),
  pt(1318, 556), pt(1396, 534), pt(1486, 510)];
// a ponta de areia entre os dois rios, que avança até a linha das duas águas (entrada do Boto)
const ESPIGA = [pt(1146, 612), pt(1240, 556)];
const TRILHAS = {
  cuca: [HUB, pt(600, 522), pt(548, 452), pt(483, 368), pt(423, 323), pt(406, 307)],
  mula: [HUB, pt(612, 588), pt(488, 638), pt(384, 660), pt(318, 675), pt(290, 689)],
  boto: [HUB, pt(820, 590), pt(890, 632), pt(970, 652), pt(1050, 648), pt(1120, 634)],
  // depois da ponte a calçada desce, contorna o canto da cerca e corre rente a ela até o portão,
  // que fica no meio da cerca, na frente da torre; dali sobe reto até a porta
  maquina: [HUB, pt(842, 522), pt(868, 430), pt(878, 348), pt(938, 303), pt(986, 312), pt(1028, 340), pt(1070, 354), pt(1230, 354), pt(1230, 300), pt(1230, 282)]
};
// as trilhas saem da clareira pelos lados (as de cima não passam por baixo da copa da samaúma)
// a trilha da Cuca termina na beira da floresta dela (o caldeirão fica lá dentro) e a da Mula na
// beira da mata em chamas (sem beco para dentro dela)
// placas em volta da samaúma, uma na saída de cada trilha, com a seta para a área e o desenho dela
const PLACAS = [
  { id: 'cuca', pos: pt(640, 512), dir: -1, icone: 'caldeirao' },
  { id: 'maquina', pos: pt(800, 512), dir: 1, icone: 'fabrica' },
  { id: 'mula', pos: pt(662, 552), dir: -1, icone: 'fogo' },
  { id: 'boto', pos: pt(778, 554), dir: 1, icone: 'boto' }
];
// a OGIREP: um pátio cercado de 368 px de largura (a copa da samaúma tem 255), com a sede no fundo.
// A cerca tem 52 px de altura (o Curupira do mapa tem 39) e o portão fica no meio, na frente da torre.
const CERCA = { x0: 1046, x1: 1414, y: 332, portao: [1198, 1262] };
// a sede, vista de cima em diagonal (o telhado em cima, a fachada embaixo): uma torre de vidro de
// 200 px de altura no meio, com o olho vermelho da IA no alto, que avança até a frente; e duas alas
// de data center mais baixas e recuadas, de cerca a cerca, com ventoinhas e chaminés no telhado
// A sede tem três blocos, de trás para a frente: o salão dos servidores (alto e fundo, só a parte de
// cima da fachada aparece por cima das alas), as duas alas baixas de data center e a torre no meio,
// com o olho da IA e a porta. A torre não pode passar de y ≈ 110: é o mais alto que a câmera mostra
// com o Curupira no portão (ver CAMERA_OGIREP).
const PREDIO = {
  salao: { x0: CERCA.x0 + 30, x1: CERCA.x1 - 30, teto: 30, frente: 96, base: 226 },
  ala: { x0: CERCA.x0 + 10, x1: CERCA.x1 - 10, teto: 144, frente: 184, base: 266 },
  torre: { x0: 1166, x1: 1294, teto: 110, frente: 134, base: 276 },
  porta: [1212, 1248], olho: pt(1230, 156),
  // chaminés no telhado da ala da direita: [x do meio, largura, topo, pé (y no telhado)]
  chamines: [[1384, 14, 70, 180], [1360, 10, 96, 176]]
};
// o caldeirão fica no fundo da floresta da Cuca: não tem trilha até ele, o Curupira acha pela luz verde
const CALDEIRAO = pt(232, 196);
// onde cada área começa (o jogo mostra o nome e abre o painel), e onde o Curupira volta depois da luta
// Os raios são largos (pedido do Eduardo: "um bom raio em volta"), para não ter que achar o ponto
// exato. O da Cuca é menor porque a Cuca libertada fica logo ao lado e precisa sobrar lugar para
// conversar com ela.
const ENTRADAS = {
  mula: { centro: pt(286, 691), raio: 44, volta: pt(369, 663) },
  cuca: { centro: pt(CALDEIRAO.x, CALDEIRAO.y + 14), raio: 34, volta: pt(CALDEIRAO.x, CALDEIRAO.y + 40) },
  // a do Boto pega a ponta da praia inteira, até o bico entre os dois rios (pedido do Eduardo)
  boto: { centro: pt(1192, 584), raio: 44, volta: pt(1104, 638) },
  maquina: { centro: pt(1230, 282), raio: 28, volta: pt(1230, 312) }
};
// placa de entrada de cada arena (pedido do Eduardo): uma tábua grande em dois postes com o desenho
// do ser, ao lado do ponto de entrada. A Máquina não tem: a entrada é a porta do prédio.
const PLACAS_ENTRADA = [
  { id: 'mula', pos: pt(266, 678), icone: 'fogo' },
  { id: 'cuca', pos: pt(CALDEIRAO.x + 22, CALDEIRAO.y + 18), icone: 'caldeirao' },
  { id: 'boto', pos: pt(1172, 592), icone: 'boto' }
];
const PORTAO = { retangulo: [CERCA.portao[0], CERCA.y - 8, CERCA.portao[1], CERCA.y + 3], aviso: pt(1230, 356), raio: 40 };
// perto da OGIREP a câmera sobe um pouco, para a torre caber na tela (o jogo soma o desvio à
// posição do Curupira dentro do retângulo e vai soltando na borda, em "borda" px)
const CAMERA_OGIREP = { retangulo: [1030, 330, 1430, 380], desvio: [0, -96], borda: 60 };
// as criaturas libertadas: onde ficam (base, nos pés ou na linha d'água) e o raio da conversa,
// contado da base: dá para falar chegando por qualquer lado, não só pela frente
const CRIATURAS = {
  mula: { base: pt(330, 612), raio: 54, progresso: 'fase1' },
  cuca: { base: pt(CALDEIRAO.x + 58, CALDEIRAO.y + 6), raio: 44, progresso: 'fase2' },
  boto: { base: pt(1222, 642), raio: 60, progresso: 'fase3' }
};
// tamanho das criaturas no mapa: a mesma proporção do combate. Na luta o Curupira tem 52 px de
// altura; no mapa, 39. Os chefes da arena são reduzidos na mesma razão.
const ESCALA_CRIATURA = 39 / 52;
// o Saci, no pé da samaúma (na frente das tábuas, à direita de onde o Curupira começa): conversa e
// leva para o treino. "volta" é onde o Curupira aparece quando sai do treino. Fica sem o gorro até o
// Curupira achar o gorro perdido na mata (um segredo do mapa) e devolver; daí aparece com ele.
const SACI = { base: pt(752, 534), raio: 42, volta: pt(728, 566) };
// o gorro fica caído atrás de uma árvore da mata de baixo, longe das trilhas (escolhido em
// montarMapa, depois de saber onde dá para andar); o raio é de onde dá para pegar
let GORRO_MAPA = null;
const GORRO_RAIO = 14;

/* ---------- utilidades ---------- */
function ruido(x, y, e, sem = 0) {
  const gx = x / e, gy = y / e, x0 = Math.floor(gx), y0 = Math.floor(gy), fx = suave(gx - x0), fy = suave(gy - y0);
  const h = (i, j) => hash(i * 127.1 + j * 311.7 + sem * 74.7);
  return mix(mix(h(x0, y0), h(x0 + 1, y0), fx), mix(h(x0, y0 + 1), h(x0 + 1, y0 + 1), fx), fy);
}
function distSeg(p, a, b) {
  const dx = b.x - a.x, dy = b.y - a.y, L = dx * dx + dy * dy || 1;
  const u = clamp(((p.x - a.x) * dx + (p.y - a.y) * dy) / L, 0, 1);
  return { d: Math.hypot(p.x - a.x - dx * u, p.y - a.y - dy * u), u };
}
function distPoli(p, pts) {
  let melhor = { d: Infinity, i: 0, u: 0 };
  for (let i = 0; i < pts.length - 1; i++) { const r = distSeg(p, pts[i], pts[i + 1]); if (r.d < melhor.d) melhor = { d: r.d, i, u: r.u }; }
  return melhor;
}
// as funções das arenas desenham numa camada do tamanho da arena (480×270); no mapa
// elas desenham numa camada da arena centrada no ponto, que depois é colada no lugar
function noMapa(cam, cx, cy, fn) {
  const l = new Camada(ARENA_W, ARENA_H), ox = Math.round(cx) - ARENA_W / 2, oy = Math.round(cy) - ARENA_H / 2;
  fn(l, cx - ox, cy - oy);
  cam.colar(l, ox, oy);
}
const _escuro = new Map();
// a mesma cor mais escura e puxada para o azul (sombra no chão)
function escurecer(hex, k = 0.74) {
  const ch = hex + k;
  if (!_escuro.has(ch)) {
    const [r, g, b] = hexRgb(hex);
    _escuro.set(ch, '#' + [r * k * 0.92, g * k, b * k + 10].map(v => clamp(Math.round(v), 0, 255).toString(16).padStart(2, '0')).join(''));
  }
  return _escuro.get(ch);
}
const _tinge = new Map();
function tingir(hex, alvo, k) {
  const ch = hex + alvo + k;
  if (!_tinge.has(ch)) {
    const a = hexRgb(hex), b = hexRgb(alvo);
    _tinge.set(ch, '#' + a.map((v, i) => clamp(Math.round(mix(v, b[i], k)), 0, 255).toString(16).padStart(2, '0')).join(''));
  }
  return _tinge.get(ch);
}
function sombraChao(cam, cx, cy, rx, ry) {
  for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
    const d = Math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry);
    if (d > 1 || (d > 0.8 && !pontilha(x, y, (1 - d) / 0.2))) continue;
    const c = cam.get(x, y);
    if (c) cam.set(x, y, escurecer(c));
  }
}

/* ---------- terreno ---------- */
const TRN = { GRAMA: 0, TRILHA: 1, AREIA: 2, AGUA: 3, MATA: 4, MATA_CUCA: 5, MATA_FOGO: 6, QUEIMADO: 7, DEVASTADO: 8, PATIO: 9, PONTE: 11, CLAREIRA: 12 };
const ANDAVEL = new Set([TRN.GRAMA, TRN.TRILHA, TRN.AREIA, TRN.QUEIMADO, TRN.DEVASTADO, TRN.PATIO, TRN.PONTE, TRN.CLAREIRA, TRN.MATA_CUCA]);
const PAL_CHAO = {
  grama: ['#4C8C36', '#5A9A3C', '#68A844'], tufo: '#80C056', flores: ['#FFFFFF', '#F4F0C8'],
  terra: '#B8683A', terraL: '#C67C48', terraD: '#A65C34', terraBorda: '#86462A', pedrinha: '#D8A070',
  // areia branca das praias do rio Negro
  areia: '#EEE2C4', areiaD: '#E0D0AC', areiaMolhada: '#BFAE8A', concha: '#FFFFFF',
  // rio Negro: água cor de chá, quase preta no fundo e âmbar no raso; reflete o céu em azul
  negro: ['#16120E', '#221A14', '#4A3420'], negroL: '#4E5A66', negroEspuma: '#D6CCB8',
  // Solimões: barrento, cor de café com leite
  solimoes: ['#946E40', '#A27C4E', '#B48E5E'], solimoesL: '#B08A5A', solimoesEspuma: '#EADCBE', solimoesRedemoinho: '#BA9666',
  queimado: ['#3E322C', '#4A3C34', '#56483E'], cinza: '#8A7E76', carvao: '#241C18',
  devastado: ['#967450', '#A88660', '#B8966C'], trilhoPneu: '#7E6044',
  patio: '#A8AEB4', patioJunta: '#8E949A', patioL: '#BAC0C6',
  bocaCuca: ['#1A2E26', '#22382E', '#2A4436'],
  mata: '#1E3E1E', mataCuca: '#0A1616', mataFogo: '#1A1010'
};
const COPA = {
  verde: { luz: '#4E9A3A', base: '#3A7A30', sombra: '#2A5C28', contorno: '#10200C' },
  cuca: { luz: '#2C5248', base: '#1C3834', sombra: '#122626', contorno: '#060E0E' },
  fogo: { luz: '#5A4038', base: '#3C2A26', sombra: '#2A1C1A', contorno: '#0E0606' },
  castanheira: { luz: '#6AAE4A', base: '#3E8A38', sombra: '#2A6430', contorno: CONTORNO_MAPA },
  castanheiraEsc: { luz: '#58A044', base: '#347A34', sombra: '#22562C', contorno: CONTORNO_MAPA },
  // embaúba: folhas grandes, verde-prateadas por baixo
  embauba: { luz: '#C2D6B0', base: '#86A87C', sombra: '#5A7A56', contorno: '#18281A' },
  // cinza de fumaça (a mata perto do fogo da Mula)
  cinza: { luz: '#9C9A8C', base: '#7A786C', sombra: '#5A584E', contorno: '#1C1C16' },
  samauma: { luz: '#62A848', base: '#3A8034', sombra: '#265C2A', contorno: '#0E1C0A' },
  broto: { luz: '#9AD86A', base: '#6AB04A', sombra: '#4A8A3A', contorno: '#1A2A10' }
};
const TRONCO_M = { luz: '#946240', base: '#6E462A', sombra: '#4C301C', risco: '#3A2416' };
const TRONCO_CAST = { luz: '#A08A72', base: '#7A6650', sombra: '#56463A', risco: '#3E3228' };
const TRONCO_EMB = { luz: '#E6E2D6', base: '#C6C0B0', sombra: '#948E80', anel: '#6E6A60' };
const TRONCO_CINZA = { luz: '#8E8880', base: '#6A645E', sombra: '#4C4844', risco: '#363230' };
const TRONCO_QUEIM = { luz: '#4A3630', base: '#2E2220', sombra: '#201816', risco: '#140E0C' };

let TER = null;    // código do terreno por pixel
let BLOQ = null;   // 1 = algo desenhado em cima (árvore, prédio, pedra): não dá para andar
let AGUA_COR = null; // 0 = rio Negro, 1 = Solimões
let PROF = null;   // quão longe da margem (px), na água
let AREIA_F = null; // largura da praia menos a distância até o rio: > 0 é areia; um pouco abaixo, a beira pontilhada
let DEV_F = null;  // força da devastação perto da fábrica: > 0 é terra arrasada; um pouco abaixo de 0, a beira pontilhada
let RIO_U = null;  // posição ao longo do rio (para a correnteza)
let LADO = null;   // no Amazonas: distância até a linha onde as duas águas se encontram (NaN fora)
// a trilha mais perto de cada pixel (até 30 px dela): qual (índice em NOMES_TRILHA), a distância e
// quanto dela já se andou, de 0 (a samaúma) a 1 (a área). É o que deixa a trilha no jeito da área
let TRILHA_ID = null, TRILHA_D = null, TRILHA_U = null;
const NOMES_TRILHA = Object.keys(TRILHAS);
const COMPR_TRILHA = Object.fromEntries(Object.entries(TRILHAS).map(([n, tr]) => {
  const acc = [0];
  for (let i = 1; i < tr.length; i++) acc.push(acc[i - 1] + Math.hypot(tr[i].x - tr[i - 1].x, tr[i].y - tr[i - 1].y));
  return [n, acc];
}));
const arcoTrilha = (nome, r) => { const acc = COMPR_TRILHA[nome]; return (acc[r.i] + r.u * (acc[r.i + 1] - acc[r.i])) / acc[acc.length - 1]; };
// o ponto da trilha a uma fração u do caminho
function pontoDaTrilha(nome, u) {
  const tr = TRILHAS[nome], acc = COMPR_TRILHA[nome], s = u * acc[acc.length - 1];
  let i = 0;
  while (i < tr.length - 2 && acc[i + 1] < s) i++;
  const f = (s - acc[i]) / (acc[i + 1] - acc[i]), dir = unit(sub(tr[i + 1], tr[i]));
  return { p: pt(mix(tr[i].x, tr[i + 1].x, f), mix(tr[i].y, tr[i + 1].y, f)), dir };
}
// onde a trilha da Máquina entra e sai da ponte (fração do caminho): da saída até a fábrica é calçada
let U_PONTE_INI = 0, U_PONTE_FIM = 1;
// a ponte alagada (barreira do Boto): o quadrado que bloqueia no meio dela e onde aparece o aviso
let BARREIRA_PONTE = null;

// de que lado de um rio (na ordem da correnteza) fica o ponto: > 0 à direita de quem desce o rio
function ladoRio(p, rio) {
  const r = distPoli(p, rio), a = rio[r.i], b = rio[r.i + 1], d = unit(sub(b, a));
  return { lado: d.x * (p.y - a.y) - d.y * (p.x - a.x), r };
}

function classificar() {
  const N = MAPA_W * MAPA_H;
  TER = new Uint8Array(N); AGUA_COR = new Uint8Array(N); PROF = new Float32Array(N); DEV_F = new Float32Array(N); AREIA_F = new Float32Array(N).fill(-99); RIO_U = new Float32Array(N); LADO = new Float32Array(N).fill(NaN);
  TRILHA_ID = new Int8Array(N).fill(-1); TRILHA_D = new Float32Array(N).fill(Infinity); TRILHA_U = new Float32Array(N);
  for (let y = 0; y < MAPA_H; y++) for (let x = 0; x < MAPA_W; x++) {
    const p = pt(x + 0.5, y + 0.5), i = y * MAPA_W + x;
    const n = ruido(x, y, 45, 1), n2 = ruido(x, y, 16, 2);
    // os dois rios: d < 0 é água
    const ln = ladoRio(p, RIO_NEGRO), rN = ln.r, ls = ladoRio(p, RIO_SOLIMOES), rS = ls.r;
    const dN = rN.d - (mix(14, 26, clamp((rN.i + rN.u) / I_ENCONTRO, 0, 1)) + (n2 - 0.5) * 3);
    const dS = rS.d - (mix(34, 26, clamp((rS.i + rS.u) / 6, 0, 1)) + (n2 - 0.5) * 3);
    // união suave das duas águas: a ponta da ilha entre os rios fica redonda, sem bico
    const kP = 64, hP = Math.max(kP - Math.abs(dN - dS), 0) / kP;
    const dAgua = Math.min(dN, dS) - hP * hP * kP / 4;
    let dTrilha = Infinity;
    NOMES_TRILHA.forEach((nome, k) => {
      const r = distPoli(p, TRILHAS[nome]);
      if (r.d < dTrilha) { dTrilha = r.d; if (r.d < 30) { TRILHA_ID[i] = k; TRILHA_D[i] = r.d; TRILHA_U[i] = arcoTrilha(nome, r); } }
    });
    const hwTrilha = 7 + (ruido(x, y, 10, 3) - 0.5) * 2.4;
    const borda = Math.min(x, y, MAPA_W - 1 - x, MAPA_H - 1 - y);
    // terra arrasada em volta da fábrica e na margem de cá da ponte: o contorno vem do ruído em duas
    // escalas, para não sair um canto reto (antes eram as retas x = 900 e y = 430)
    const fDev = Math.min((x - 905) / 26, (425 - y) / 26, (dAgua - 26) / 12)
      + (ruido(x, y, 24, 61) - 0.5) * 2.4 + (ruido(x, y, 8, 62) - 0.5) * 0.8;
    DEV_F[i] = fDev;
    const devast = fDev > 0;
    const larguraBorda = devast ? 12 + 15 * n : 27 + 27 * n;
    const cuca = (x / 562) ** 2 + (y / 428) ** 2 < 1 + (n - 0.5) * 0.14;
    const fogo = (x / 333) ** 2 + ((MAPA_H - y) / 210) ** 2 < 1 + (n - 0.5) * 0.16;
    const queim = (x / 543) ** 2 + ((MAPA_H - y) / 347) ** 2 < 1 + (n - 0.5) * 0.14;
    const patio = x > CERCA.x0 && x < CERCA.x1 && y < CERCA.y;
    // as margens de lá: embaixo do Solimões e em cima do Negro, mata fechada (não se chega lá),
    // com uma faixa de margem (praia no Negro, verde no Solimões) para a mata não cobrir a água
    const lesteRios = ls.lado > 0 && x > 1100;
    const lesteAmazonas = lesteRios && dAgua > 22 + n * 16;
    const norteNegro = ln.lado < 0 && x > 1070 + n * 24 && y > 392 + n * 34 && dAgua > 26 + n * 12;
    const ep = distSeg(p, ESPIGA[0], ESPIGA[1]), naEspiga = ep.d < mix(30, 5, ep.u) + (n2 - 0.5) * 3 && dAgua > -1;
    // praia de areia branca larga nas duas margens do Negro e na margem de dentro do Solimões (a da
    // ponta); a margem de fora do Solimões tem barranco e mata
    // ponta: em vez de cortar reto onde a praia começa, a faixa vai afinando até sumir colada no rio
    const larguraPraia = lesteRios ? 0 : (22 + n * 14)
      * suave((x - 950 - ruido(x, y, 20, 7) * 70) / 110) * suave((y - 380 - ruido(x, y, 20, 8) * 40) / 80);
    AREIA_F[i] = larguraPraia - dAgua;
    const praia = dAgua < larguraPraia;
    let t = TRN.GRAMA;
    if (naEspiga) t = TRN.AREIA;
    else if (dAgua < 0) {
      t = TRN.AGUA; PROF[i] = -dAgua;
      if (dN < 10 && dS < 10) {
        // onde os dois correm colados: a linha entre as águas fica onde as faixas se tocam e
        // ondula descendo o rio a partir da ponta da areia
        const u = (rN.i + rN.u - I_ENCONTRO) * 120, k = clamp(u / 40, 0, 1);
        RIO_U[i] = u; LADO[i] = (dN - dS) / 2 + (Math.sin(u * 0.05) * 1 + (ruido(x, y, 26, 12) - 0.5) * 1) * k;
        AGUA_COR[i] = LADO[i] < 0 ? 0 : 1;
      }
      else if (dN < dS) { AGUA_COR[i] = 0; RIO_U[i] = (rN.i + rN.u) * 110; }
      else { AGUA_COR[i] = 1; RIO_U[i] = (rS.i + rS.u) * 110; }
    }
    else if (cuca) t = TRN.MATA_CUCA;
    else if (fogo) t = TRN.MATA_FOGO;
    else if (patio) t = TRN.PATIO;
    else if (lesteAmazonas || norteNegro) t = TRN.MATA;
    // a beira do mapa é mata (com arbustos), menos na terra arrasada da fábrica: lá vão pilhas de toras
    else if (borda < larguraBorda && dTrilha > hwTrilha + 6 && dAgua > 20 && !devast) t = TRN.MATA;
    else if (praia) t = TRN.AREIA;
    else if (naClareira(x, y) + (n2 - 0.5) * 0.1 < 1) t = TRN.CLAREIRA;
    else if (dTrilha < hwTrilha) t = TRN.TRILHA;
    else if (queim) t = TRN.QUEIMADO;
    else if (devast) t = TRN.DEVASTADO;
    TER[i] = t;
    if (t !== TRN.AGUA) PROF[i] = -dAgua;   // em terra: menos a distância até a água (areia molhada perto)
  }
  // ponte: onde a trilha da Máquina cruza o rio Negro
  for (let y = 0; y < MAPA_H; y++) for (let x = 0; x < MAPA_W; x++) {
    const i = y * MAPA_W + x;
    if (TER[i] === TRN.AGUA && distPoli(pt(x + 0.5, y + 0.5), TRILHAS.maquina).d < 8) TER[i] = TRN.PONTE;
  }
  // depois da ponte a trilha vira calçada: largura certa, sem a beira irregular da terra
  const iMaq = NOMES_TRILHA.indexOf('maquina');
  U_PONTE_FIM = 0; U_PONTE_INI = 1;
  for (let i = 0; i < N; i++) if (TER[i] === TRN.PONTE && TRILHA_ID[i] === iMaq) { U_PONTE_FIM = Math.max(U_PONTE_FIM, TRILHA_U[i]); U_PONTE_INI = Math.min(U_PONTE_INI, TRILHA_U[i]); }
  // o quadrado de 16 px no meio da ponte atravessa a largura dela toda (a ponte tem 16 px e corre
  // na diagonal, e a diagonal do quadrado tem 22)
  {
    const m = pontoDaTrilha('maquina', (U_PONTE_INI + U_PONTE_FIM) / 2).p, a = pontoDaTrilha('maquina', U_PONTE_INI - 0.012).p;
    BARREIRA_PONTE = { retangulo: [Math.round(m.x) - 8, Math.round(m.y) - 8, Math.round(m.x) + 8, Math.round(m.y) + 8], aviso: a, raio: 30 };
  }
  for (let i = 0; i < N; i++) {
    if (TRILHA_ID[i] !== iMaq || TRILHA_U[i] <= U_PONTE_FIM) continue;
    const t = TER[i];
    if (t !== TRN.TRILHA && t !== TRN.GRAMA && t !== TRN.DEVASTADO) continue;
    const x = i % MAPA_W;
    TER[i] = TRILHA_D[i] < 7 ? TRN.TRILHA : (DEV_F[i] > 0 ? TRN.DEVASTADO : TRN.GRAMA);
  }
}
const ter = (x, y) => (x < 0 || y < 0 || x >= MAPA_W || y >= MAPA_H) ? TRN.MATA : TER[y * MAPA_W + x];
const ehAgua = (x, y) => { const v = ter(x, y); return v === TRN.AGUA || v === TRN.PONTE; };
const coresAgua = i => AGUA_COR[i] ? PAL_CHAO.solimoes : PAL_CHAO.negro;

/* ---------- a mata mudando no caminho de cada área ---------- */
// quanto um ponto puxa para cada área (0..1). A Cuca e a Mula pela distância da mata delas, a
// fábrica pela distância da terra devastada, e o rio pela distância da água e da praia do Boto.
function bioma(x, y) {
  const n = (ruido(x, y, 50, 21) - 0.5) * 0.5;
  const xi = clamp(Math.round(x), 0, MAPA_W - 1), yi = clamp(Math.round(y), 0, MAPA_H - 1), dAg = Math.max(0, -PROF[yi * MAPA_W + xi]);
  return {
    cuca: clamp((1.6 - Math.hypot(x / 562, y / 428)) / 0.6 + n, 0, 1),
    mula: clamp((1.42 - Math.hypot(x / 543, (MAPA_H - y) / 347)) / 0.42 + n, 0, 1),
    maquina: clamp(1 - Math.hypot(Math.max(0, 905 - x), Math.max(0, y - 430)) / 230 + n, 0, 1),
    rio: clamp(Math.max(1 - dAg / 120, 1 - Math.hypot(x - 1150, y - 660) / 430) + n, 0, 1)
  };
}
// a área que mais puxa: [nome, força]
function biomaForte(x, y) {
  const b = bioma(x, y);
  return Object.entries(b).sort((p, q) => q[1] - p[1])[0];
}
// mistura duas paletas de copa em degraus de 1/4 (poucas cores, como pixel art)
const _palMix = new Map();
function palMix(a, b, k) {
  k = Math.round(clamp(k, 0, 1) * 4) / 4;
  if (!k) return a;
  if (k >= 1) return b;
  const ch = a.luz + a.base + b.luz + b.base + k;
  if (!_palMix.has(ch)) {
    const p = {};
    for (const nome of Object.keys(a)) p[nome] = nome === 'contorno' ? (k >= 0.5 ? b.contorno : a.contorno) : b[nome] ? tingir(a[nome], b[nome], k) : a[nome];
    _palMix.set(ch, p);
  }
  return _palMix.get(ch);
}
// cor do chão puxada para a área: escuro-esverdeado na Cuca, cinza de cinza na Mula, terra seca na
// fábrica. A força vira degraus com pontilhado na borda, para não sair um degradê liso
const ALVO_CHAO = { cuca: ['#22403A', 0.62], mula: ['#6E685A', 0.66], maquina: ['#A89060', 0.5] };
function chaoDoBioma(c, x, y) {
  const [qual, w] = biomaForte(x, y), alvo = ALVO_CHAO[qual];
  if (!alvo || w < 0.05) return c;
  const v = w * 4, k = Math.floor(v) + (pontilha(x, y, v - Math.floor(v)) ? 1 : 0);
  return k ? tingir(c, alvo[0], alvo[1] * k / 4) : c;
}

// a trilha muda conforme chega perto da área: cinza de cinzas para a Mula, areia para o Boto, chão de
// musgo escuro para a Cuca (a névoa verde vem por cima, em camadasDoProgresso) e, depois da ponte
// da Máquina, uma calçada de pedra com meio-fio. Pontilhado com ruído: a troca vem em manchas
const TRILHA_TEMA = {
  mula: { de: 0.3, ate: 0.8, borda: '#3A3430', cores: ['#8A8278', '#7A7268', '#9C948A'], pedrinha: '#2A2220', brasa: true },
  boto: { de: 0.3, ate: 0.75, borda: '#C8B48C', cores: ['#E6D8B8', '#D8C8A2', '#F0E6CC'], pedrinha: '#FFFFFF' },
  cuca: { de: 0.35, ate: 0.85, borda: '#16221C', cores: ['#3A4632', '#30392A', '#4A563C'], pedrinha: '#6A7A4A' }
};
const CALCADA = { pedras: ['#C8C0B0', '#BAB2A2', '#D4CCBC'], junta: '#8A8478', meioFio: '#E8E4DC', beira: '#5A5650' };
function corDaTrilha(x, y, i, borda, h) {
  const P = PAL_CHAO, nome = NOMES_TRILHA[TRILHA_ID[i]], u = TRILHA_U[i];
  if (nome === 'maquina' && u > U_PONTE_FIM) {
    // calçada: pedras retangulares desencontradas, meio-fio claro e a beira escura
    if (borda) return CALCADA.beira;
    if (TRILHA_D[i] > 5.6) return CALCADA.meioFio;
    const linha = Math.floor(y / 4), off = linha % 2 ? 3 : 0, col = Math.floor((x + off) / 7);
    if (y % 4 === 0 || (x + off) % 7 === 0) return CALCADA.junta;
    return CALCADA.pedras[Math.floor(hash(col * 7.7 + linha * 3.1) * 3)];
  }
  let c = borda ? P.terraBorda : ruido(x, y, 5, 6) > 0.7 ? P.terraL : ruido(x, y, 7, 7) < 0.25 ? P.terraD : P.terra;
  if (!borda && h > 0.985) c = P.pedrinha;
  const tema = TRILHA_TEMA[nome];
  if (!tema) return c;
  const w = clamp((u - tema.de) / (tema.ate - tema.de), 0, 1);
  // manchas: o ruído decide onde a troca já chegou; só na beira de cada mancha um pontilhado
  const m = ruido(x, y, 6, 61) * 0.9 + 0.05 - w;
  if (m > 0.04 || (m > -0.04 && !pontilha(x, y, 0.5))) return c;
  if (borda) return tema.borda;
  c = ruido(x, y, 5, 6) > 0.7 ? tema.cores[2] : ruido(x, y, 7, 7) < 0.25 ? tema.cores[1] : tema.cores[0];
  if (h > 0.985) c = tema.pedrinha;
  else if (tema.brasa && w > 0.7 && h < 0.006) c = '#C8501A';
  return c;
}

function pintarChao(cam) {
  const P = PAL_CHAO;
  const nivel = (x, y, cores, e, sem) => {
    const v = ruido(x, y, e, sem) * (cores.length - 0.01) * 1.15 - 0.08;
    const k = clamp(Math.floor(v), 0, cores.length - 1), fr = v - Math.floor(v);
    return k < cores.length - 1 && pontilha(x, y, (fr - 0.6) / 0.4) ? cores[k + 1] : cores[k];
  };
  for (let y = 0; y < MAPA_H; y++) for (let x = 0; x < MAPA_W; x++) {
    const i = y * MAPA_W + x, t = TER[i], h = hash(x * 0.71 + y * 13.13);
    let c;
    switch (t) {
      case TRN.GRAMA: {
        c = nivel(x, y, P.grama, 33, 4);
        if (h > 0.986) c = P.tufo;
        if (ruido(x, y, 13, 5) > 0.78 && h > 0.965) c = P.flores[Math.floor(hash(x * 3.1 + y) * 2)];
        // folhas secas caídas no chão da mata
        else if (h < 0.012) c = h < 0.006 ? '#B8863A' : '#7A5A2E';
        c = chaoDoBioma(c, x, y);
        // perto da terra arrasada a grama vai rareando num pontilhado (sem beira reta)
        if (DEV_F[i] > -0.45 && pontilha(x, y, (DEV_F[i] + 0.45) / 0.45)) c = P.devastado[h > 0.5 ? 1 : 0];
        // e perto da praia a areia vai entrando na grama aos poucos
        else if (AREIA_F[i] > -5 && pontilha(x, y, (AREIA_F[i] + 5) / 5.5)) c = h > 0.5 ? P.areiaD : P.areia;
        break;
      }
      case TRN.CLAREIRA: {
        // terra batida, mais gasta num anel em volta do tronco (onde todo mundo passa)
        const borda = [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => { const v = ter(x + dx, y + dy); return v !== TRN.CLAREIRA && v !== TRN.TRILHA; });
        const e = naClareira(x, y), anel = Math.abs(e - 0.66) < 0.07 && pontilha(x, y, 1 - Math.abs(e - 0.66) / 0.07);
        c = borda ? P.terraBorda : anel ? P.terraL : ruido(x, y, 6, 40) > 0.7 ? P.terraL : ruido(x, y, 9, 41) < 0.24 ? P.terraD : P.terra;
        if (!borda && h > 0.988) c = P.pedrinha;
        else if (!borda && h < 0.01) c = h < 0.005 ? '#D8A848' : '#8A5A2E';
        break;
      }
      case TRN.TRILHA: {
        const borda = [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => { const v = ter(x + dx, y + dy); return v !== TRN.TRILHA && v !== TRN.PONTE && v !== TRN.CLAREIRA; });
        c = corDaTrilha(x, y, i, borda, h);
        break;
      }
      case TRN.AREIA: {
        c = PROF[i] > -3 ? P.areiaMolhada : PROF[i] > -5 && pontilha(x, y, 0.5) ? P.areiaMolhada : ruido(x, y, 8, 8) > 0.62 ? P.areiaD : P.areia;
        if (h > 0.994) c = P.concha;
        break;
      }
      case TRN.AGUA: case TRN.PONTE: {
        const cores = coresAgua(i), pr = PROF[i];
        // raso na beira (o Negro fica âmbar, o Solimões mais claro), fundo no meio
        c = pr < 3 ? cores[2] : pr < 8 ? (pontilha(x, y, (8 - pr) / 5) ? cores[2] : cores[1]) : pr > 22 ? cores[0] : pr > 15 ? (pontilha(x, y, (pr - 15) / 7) ? cores[0] : cores[1]) : cores[1];
        break;
      }
      case TRN.MATA: {
        // chão da mata fechada: grama escura, à sombra das copas, com folhas caídas
        c = escurecer(nivel(x, y, P.grama, 33, 4), 0.8);
        if (h < 0.02) c = h < 0.01 ? '#7A5A2E' : '#5A6A2A';
        c = chaoDoBioma(c, x, y);
        break;
      }
      case TRN.MATA_CUCA: {
        // chão da floresta da Cuca: escuro, úmido, folhas podres e cogumelos
        c = nivel(x, y, P.bocaCuca, 25, 30);
        if (h < 0.018) c = h < 0.009 ? '#4A3A2A' : '#3A4A30';
        else if (h > 0.996) c = '#C8D8A0';
        break;
      }
      case TRN.MATA_FOGO: {
        c = escurecer(nivel(x, y, P.queimado, 21, 9), 0.82);
        if (h > 0.975) c = P.carvao; else if (h < 0.012) c = '#8A3A1A';
        break;
      }
      case TRN.QUEIMADO: {
        c = nivel(x, y, P.queimado, 21, 9);
        if (h > 0.975) c = P.cinza; else if (h < 0.02) c = P.carvao;
        break;
      }
      case TRN.DEVASTADO: {
        c = nivel(x, y, P.devastado, 24, 10);
        // marcas de pneu do trator
        const u = Math.sin(x * 0.013 + 1) * 45 + 180 - y;
        if (Math.abs(u) < 1 || Math.abs(u - 7) < 1) c = P.trilhoPneu;
        if (h > 0.985) c = P.devastado[2];
        break;
      }
      case TRN.PATIO: c = (x - CERCA.x0) % 16 === 0 || y % 16 === 0 ? P.patioJunta : h > 0.97 ? P.patioL : P.patio; break;
    }
    cam.set(x, y, c);
  }
  // margem dos rios: uma linha escura na grama e um degrau (barranco) visto de cima
  for (let y = 1; y < MAPA_H - 1; y++) for (let x = 1; x < MAPA_W - 1; x++) {
    const t = ter(x, y);
    if (t !== TRN.GRAMA && t !== TRN.DEVASTADO && t !== TRN.AREIA) continue;
    if (ter(x, y - 1) === TRN.AGUA || ter(x - 1, y) === TRN.AGUA || ter(x + 1, y) === TRN.AGUA) cam.set(x, y, escurecer(cam.get(x, y), 0.8));
    if (ter(x, y + 1) === TRN.AGUA) cam.set(x, y + 1, t === TRN.AREIA ? '#A89874' : '#3A5A2A');
  }
}

/* ---------- mata fechada (fundo) ---------- */
const CHAMAS_MATA = [];
function bloquear(cam, dx, dy) {
  for (const [x, y] of cam.pixels()) if (cam.get(x, y)) { const X = x + dx, Y = y + dy; if (X >= 0 && Y >= 0 && X < MAPA_W && Y < MAPA_H) BLOQ[Y * MAPA_W + X] = 1; }
}
function bloquearElipse(cx, cy, rx, ry) {
  for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++)
    if (x >= 0 && y >= 0 && x < MAPA_W && y < MAPA_H && ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1) BLOQ[y * MAPA_W + x] = 1;
}
// cola uma camada local (desenhada em volta de (ox, oy)) no mapa, e marca como bloqueada
function colarObjeto(cam, local, ox, oy, bloqueia = true) {
  cam.colar(local, ox, oy);
  if (bloqueia) bloquear(local, ox, oy);
}
// chamas no chão da mata em chamas (entre as castanheiras pegando fogo)
function chamasDaMata() {
  for (let gy = 450; gy < MAPA_H; gy += 22) for (let gx = 0; gx < 360; gx += 26) {
    const k = gx * 0.31 + gy * 1.7, x = gx + (hash(k) - 0.5) * 20, y = gy + (hash(k + 5) - 0.5) * 14;
    if (ter(Math.round(x), Math.round(y)) !== TRN.MATA_FOGO || hash(k + 2) < 0.45) continue;
    CHAMAS_MATA.push({ x, y, larg: 8 + hash(k) * 6, alt: 8 + hash(k + 1) * 9, sem: k });
  }
}
// arbustos na beira do mapa, no jeito da área (escuros na Cuca, chamuscados no fogo). Na beira de
// baixo não tem (pedido do Eduardo): lá o limite são as próprias árvores, que continuam para fora
function arbustosDaBorda(cam) {
  for (let gy = 4; gy < MAPA_H; gy += 9) for (let gx = 4; gx < MAPA_W; gx += 12) {
    const k = gx * 0.53 + gy * 2.1, x = Math.round(gx + (hash(k) - 0.5) * 8), y = Math.round(gy + (hash(k + 3) - 0.5) * 6);
    if (MAPA_H - 1 - y < Math.min(x, y, MAPA_W - 1 - x)) continue;
    const borda = Math.min(x, y, MAPA_W - 1 - x, MAPA_H - 1 - y);
    if (borda > 10 + hash(k + 7) * 10 || x < 0 || y < 0 || x >= MAPA_W || y >= MAPA_H) continue;
    const t = ter(x, y);
    if (t === TRN.AGUA || t === TRN.PONTE || t === TRN.TRILHA || t === TRN.AREIA || t === TRN.PATIO || t === TRN.DEVASTADO || PROF[y * MAPA_W + x] > -8) continue;
    const [qual, w] = biomaForte(x, y);
    const pal = t === TRN.MATA_CUCA ? COPA.cuca : t === TRN.MATA_FOGO || t === TRN.QUEIMADO ? COPA.fogo
      : qual === 'mula' ? palMix(COPA.castanheiraEsc, COPA.cinza, w) : qual === 'cuca' ? palMix(COPA.castanheiraEsc, COPA.cuca, w) : COPA.castanheiraEsc;
    arbustoMapa(cam, x, y, Math.floor(k), pal);
  }
}

/* ---------- objetos ---------- */
// { nome, x, y, desenhar(cam, x, y, t), animado, quadros, mostrar, pe, z, transparente, caixa }
//   quadros: quantos quadros no laço de 2 s (padrão 16; menos para objetos grandes e lentos);
//   z: camada fixa (-9 = logo acima do chão, 9 = por cima de tudo); sem z, entra no y-sort;
//   transparente: a copa fica translúcida quando o Curupira passa atrás;
//   chave: objetos com a mesma chave são o mesmo desenho e dividem os quadros no atlas.
const OBJETOS = [];
function objeto(nome, x, y, desenhar, { animado = false, quadros = QUADROS_MAPA, mostrar = '', pe = [3, 2], sombra = null, z = null, transparente = false, caixa = [200, 180, 100, 160], chave = null } = {}) {
  OBJETOS.push({ nome, x: Math.round(x), y: Math.round(y), desenhar, animado, quadros, mostrar, pe, sombra, z, transparente, caixa, chave });
}
// camada que cobre um retângulo do mapa (fogo, névoa, luz): o objeto fica no canto de cima
function sobreposicao(nome, x0, y0, x1, y1, desenhar, opcoes) {
  x0 = Math.floor(x0); y0 = Math.floor(y0);
  objeto(nome, x0, y0, (c, X, Y, t) => desenhar(c, t, x0, y0), { pe: [0, 0], caixa: [Math.ceil(x1) - x0, Math.ceil(y1) - y0, 0, 0], ...opcoes });
}

// castanheira: tronco alto e reto, copa larga e achatada lá em cima
function castanheiraMapa(cam, x, y, { sem = 0, h = 56, r = 24, pal = COPA.castanheira, tronco = TRONCO_CAST, marca = false } = {}) {
  troncoArvPx(cam, x, y - h, y, 8, tronco, { sem, curva: 1.2, raiz: 1.3, wTopo: 4.5, contorno: pal.contorno });
  // marcada para o corte (perto da fábrica): um X de tinta vermelha no tronco
  if (marca) for (let k = -2; k <= 2; k++) { cam.set(x + k, y - 16 + k, '#D8261B'); cam.set(x + k, y - 16 - k, '#D8261B'); cam.set(x + k + 1, y - 16 + k, '#A81A12'); }
  const topo = y - h;
  for (const [a, L] of [[-150, r * 0.7], [-30, r * 0.75], [-100, r * 0.4]]) {
    const b = pt(x + Math.cos(rad(a)) * L, topo + 6 + Math.sin(rad(a)) * L * 0.5);
    galhoPx(cam, pt(x, topo + 8), pt(mix(x, b.x, 0.5), topo + 4), b, 2.2, tronco.sombra);
  }
  copaPx(cam, x - r * 0.85, topo + 2, r * 0.7, pal, sem + 1, pal.contorno);
  copaPx(cam, x + r * 0.9, topo + 1, r * 0.72, pal, sem + 2, pal.contorno);
  copaPx(cam, x, topo - r * 0.35, r, pal, sem + 3, pal.contorno);
}
// embaúba: tronco fino e claro, com anéis, e guarda-chuvas de folhas grandes nas pontas
function embaubaMapa(cam, x, y, { sem = 0, h = 50 } = {}) {
  const p = nova(), c = TRONCO_EMB, topo = pt(x + (hash(sem) - 0.5) * 8, y - h);
  const pts = curvaQ(pt(x, y), pt(x + (hash(sem + 1) - 0.5) * 6, y - h * 0.5), topo, Math.ceil(h / 2));
  pts.forEach((q, i) => { p.traco([q, q], i < 3 ? 5 : 3.6, c.base); p.set(q.x - 1, q.y, c.luz); p.set(q.x + 1, q.y, c.sombra); if (i % 3 === 0) p.set(q.x, q.y, c.anel); });
  const pontas = [];
  for (const [a, L] of [[-155, 18], [-120, 20], [-90, 10], [-60, 20], [-25, 18]]) {
    const b = pt(topo.x + Math.cos(rad(a + (hash(sem + a) - 0.5) * 14)) * L, topo.y + Math.sin(rad(a)) * L * 0.6);
    galhoPx(p, topo, pt(mix(topo.x, b.x, 0.5), topo.y - 4), b, 2, c.sombra);
    pontas.push(b);
  }
  cam.colar(p.contornar(COPA.embauba.contorno));
  // cada folha é uma mão aberta (vista meio de cima): leque achatado com lobos
  const f = nova(), pal = COPA.embauba;
  for (const [k, b] of pontas.entries()) {
    for (let j = 0; j < 9; j++) {
      const a = rad(-200 + j * 27.5 + (hash(sem + k + j) - 0.5) * 10), L = 12 + hash(sem + j * 2 + k) * 4;
      const q = pt(b.x + Math.cos(a) * L, b.y + Math.sin(a) * L * 0.5 + 2);
      f.traco([b, lerp(b, q, 0.6), q], 4.4, j < 2 || j > 6 ? pal.sombra : j === 4 ? pal.luz : pal.base);
    }
    f.disco(b.x, b.y, 3, pal.luz);
  }
  cam.colar(f.contornar(pal.contorno));
}
// touceira de açaí: três ou quatro palmeiras finas e altas, com o cacho roxo embaixo da coroa
function acaiMapa(cam, x, y, t, sem) {
  const c = { tronco: '#8E8A74', troncoS: '#6A6656', folha: '#4E9A44', folhaL: '#7CC060', folhaS: '#2E6A30', coco: '#3A1E3A', contorno: CONTORNO_MAPA };
  const n = 3 + (hash(sem) > 0.5 ? 1 : 0);
  for (let k = 0; k < n; k++) {
    const dx = (k - (n - 1) / 2) * 5 + (hash(sem + k) - 0.5) * 3;
    palmeiraPx(cam, x + dx, y + (k % 2), 46 + hash(sem + k * 3) * 22, dx * 1.6 + (hash(sem + k * 5) - 0.5) * 6, t, c, sem + k);
  }
}
// buriti: palmeira grossa da beira d'água
function buritiMapa(cam, x, y, t, sem) {
  palmeiraPx(cam, x, y, 44 + hash(sem) * 12, (hash(sem + 1) - 0.5) * 10, t, {
    tronco: '#9A7A52', troncoS: '#76603E', folha: '#5AA048', folhaL: '#8ACC66', folhaS: '#346E30', coco: '#7A3A1E', contorno: CONTORNO_MAPA
  }, sem);
  palmeiraPx(cam, x + 3, y + 1, 30 + hash(sem + 2) * 8, 8, t, {
    tronco: '#9A7A52', troncoS: '#76603E', folha: '#5AA048', folhaL: '#8ACC66', folhaS: '#346E30', coco: '#7A3A1E', contorno: CONTORNO_MAPA
  }, sem + 7);
}
// árvore seca e queimada; brasa = 1 ainda tem brasa nos galhos, brasa = 0 já brotou folha nova
function arvoreQueimada(cam, x, y, t, sem, { brasa = 1, k = 1.6 } = {}) {
  const g = nova(), cor = TRONCO_QUEIM.base, alto = Math.round(18 * k);
  for (let yy = y - alto; yy <= y; yy++) for (let xx = x - 1; xx <= x + 2 + (yy > y - 4 ? 1 : 0); xx++) g.set(xx, yy, xx === x - 1 ? TRONCO_QUEIM.luz : cor);
  const pontas = [];
  for (const [a, L] of [[-130, 9], [-60, 10], [-95, 7]]) {
    const b = pt(x + Math.cos(rad(a + (hash(sem) - 0.5) * 20)) * L * k, y - alto * 0.78 + Math.sin(rad(a)) * L * k);
    galhoPx(g, pt(x, y - alto * 0.66), pt(mix(x, b.x, 0.5), y - alto * 0.84), b, 2.2, cor);
    pontas.push(b);
  }
  cam.colar(g.contornar('#0E0808'));
  if (brasa) {
    for (const p of pontas) cam.set(p.x, p.y, Math.sin(voltaM(t) * TAU * 2 + sem + p.x) > 0 ? '#FF8A2A' : '#C8401A');
    if (hash(sem * 1.9) > 0.7) noMapa(cam, pontas[1].x, pontas[1].y + 1, (l, X, Y) => chamaPx(l, X, Y, 270, 5, 5, voltaM(t) * TAU * 2 + sem, { n: 2, vel: 1, semente: sem }));
  } else {
    // folhinhas novas brotando nos galhos e no pé
    for (const p of pontas) if (hash(sem + p.x) > 0.25) { const f = nova(); tufoPx(f, p.x, p.y - 1, 3.2, COPA.broto, sem + p.y); cam.colar(f.contornar(COPA.broto.contorno)); }
    for (const dx of [-4, 4]) { cam.set(x + dx, y, COPA.broto.base); cam.set(x + dx, y - 1, COPA.broto.luz); }
  }
}
// castanheira grande pegando fogo (o arco da entrada da Mula)
function castanheiraEmChamas(cam, x, y, t, sem) {
  castanheiraMapa(cam, x, y, { sem, h: 50, r: 22, pal: COPA.fogo, tronco: TRONCO_QUEIM });
  const v = voltaM(t) * TAU * 2;
  for (const [dx, dy, l, a] of [[-18, -52, 12, 16], [16, -54, 13, 18], [0, -74, 12, 16], [-8, -62, 9, 12]])
    noMapa(cam, x + dx, y + dy, (l2, X, Y) => chamaPx(l2, X, Y, 270, l, a, v + sem + dx, { n: 3, vel: 1, semente: sem + dx }));
}
// a mesma castanheira depois do fogo: tronco carvão, galhos pelados e brotos verdes
function castanheiraRebrotando(cam, x, y, sem) {
  troncoArvPx(cam, x, y - 50, y, 8, TRONCO_QUEIM, { sem, curva: 1.2, raiz: 1.3, wTopo: 4.5, contorno: '#0E0606' });
  const g = nova(), pontas = [];
  for (const [a, L] of [[-155, 20], [-120, 16], [-60, 17], [-25, 20], [-90, 12]]) {
    const b = pt(x + Math.cos(rad(a)) * L, y - 48 + Math.sin(rad(a)) * L * 0.8);
    galhoPx(g, pt(x, y - 44), pt(mix(x, b.x, 0.5), y - 52), b, 2, TRONCO_QUEIM.base);
    pontas.push(b);
  }
  cam.colar(g.contornar('#0E0606'));
  for (const [i, p] of pontas.entries()) { const f = nova(); tufoPx(f, p.x, p.y - 2, 5 + hash(sem + i) * 2, COPA.broto, sem + i); cam.colar(f.contornar(COPA.broto.contorno)); }
}
function arvoreTorta(cam, x, y, sem, pal = COPA.cuca, barba = true, e = 1) {
  const g = nova(), cor = '#2A2420', alto = Math.round(26 * e);
  for (let k = 0; k <= alto; k++) {
    const xx = x + Math.round(Math.sin(k * 0.24 / e + sem) * 3 * e), larg = e > 1.2 && k < alto * 0.3 ? 1 : 0;
    g.set(xx - 1 - larg, y - k, '#3E3430'); for (let j = -larg; j <= 2 + larg; j++) g.set(xx + j, y - k, cor);
  }
  galhoPx(g, pt(x, y - 19 * e), pt(x - 12 * e, y - 31 * e), pt(x - 20 * e, y - 27 * e), 2.6, cor);
  galhoPx(g, pt(x + 1, y - 22 * e), pt(x + 12 * e, y - 30 * e), pt(x + 18 * e, y - 36 * e), 2.2, cor);
  cam.colar(g.contornar(pal.contorno));
  if (e > 1.2) { copaPx(cam, x - 13 * e, y - 33 * e, 10 * e, pal, sem + 7, pal.contorno); copaPx(cam, x + 16 * e, y - 37 * e, 10 * e, pal, sem + 8, pal.contorno); }
  copaPx(cam, x + 3, y - 40 * e, 18 * e, pal, sem, pal.contorno);
  // barba-de-velho pendurada, com um brilho verde da luz do caldeirão
  if (barba) for (const [dx, l] of [[-14, 10], [-6, 15], [4, 12], [13, 9], [-20, 7], [18, 6]]) for (let k = 0; k < l * e; k++) cam.set(x + dx * e + (k % 3 === 2 ? 1 : 0), y - 30 * e + k, k >= l * e - 1 ? '#7ABF7A' : '#4A6A5A');
}
const SAMAUMA_E = 1.32;   // tamanho da samaúma (1 = a de antes)
function samaumaMapa(cam, x, y) {
  const E = SAMAUMA_E;
  const base = new Camada(cam.W, cam.H);
  baseSamaumaPx(base, x, y);
  cam.colar(base.contornar(CONTORNO_MAPA));
  // copa enorme em três andares de tufos
  for (const [dx, dy, r, s] of [[-52, -66, 38, 1], [52, -63, 40, 2], [0, -87, 44, 3], [-27, -117, 36, 4], [30, -120, 37, 5], [0, -144, 33, 6]])
    copaPx(cam, x + dx * E, y + dy * E, r * E, COPA.samauma, s + 40, COPA.samauma.contorno);
  // cipós caindo da copa
  for (const [dx, l] of [[-64, 24], [-39, 33], [45, 27], [66, 18], [-12, 20], [22, 30]]) for (let k = 0; k < l * E; k++) {
    const yy = y - 57 * E + k, xx = x + dx * E + Math.round(Math.sin(k * 0.3) * 1.2);
    cam.set(xx, yy, k % 4 === 0 ? '#86B83C' : '#2C6A2C');
  }
}
// Tronco e sapopemas da samaúma: um relevo só. As sapopemas são tábuas finas e altas ("raiz chata",
// em tupi) que saem do tronco lá no alto e descem em curva até o chão, serpenteando. Em vez de pintar
// cada uma chapada, o desenho guarda a altura de cada ponto do chão (tronco e tábuas juntos, com a
// emenda arredondada) e pinta pela inclinação: a cor, a sombra entre as tábuas e os riscos da casca
// seguem a forma de cada raiz.
//   a = direção no chão (graus, 0 = direita, 90 = para a frente), L = comprimento, H = altura junto
//   do tronco, s = semente (o jeito como serpenteia), w = grossura na emenda.
const SAPOPEMAS = [
  { a: -160, L: 48, H: 38, s: 1, w: 5.5 }, { a: -124, L: 30, H: 30, s: 2, w: 5 }, { a: -88, L: 24, H: 34, s: 3, w: 5 },
  { a: -54, L: 34, H: 32, s: 4, w: 5 }, { a: -16, L: 50, H: 42, s: 5, w: 5.5 },
  { a: 174, L: 58, H: 48, s: 6, w: 6 }, { a: 140, L: 40, H: 34, s: 7, w: 5.5 }, { a: 106, L: 36, H: 44, s: 8, w: 6.5 },
  { a: 72, L: 44, H: 36, s: 9, w: 6 }, { a: 38, L: 46, H: 46, s: 10, w: 6 }, { a: 6, L: 56, H: 40, s: 11, w: 6 },
  // galhos de tábua: saem do meio de outra e seguem para o lado, mais baixos
  { de: 5, u: 0.42, a: 150, L: 26, H: 14, s: 12, w: 4 }, { de: 10, u: 0.45, a: 28, L: 22, H: 12, s: 13, w: 3.8 },
  { de: 0, u: 0.5, a: -140, L: 18, H: 10, s: 14, w: 3.5 }, { de: 8, u: 0.5, a: 90, L: 16, H: 11, s: 15, w: 3.8 }
];
// casca da samaúma: cinza puxado para o marrom, do fundo da fresta até a luz
const CASCA_SAM = ['#2C221E', '#43362E', '#5C4C40', '#766452', '#907C66', '#AA967C', '#C4B294', '#D8CAAC'];
const MUSGO_SAM = ['#4A5430', '#5E6A3A', '#76824A'];
function baseSamaumaPx(cam, x, y) {
  const E = SAMAUMA_E, K = 0.5;              // K: quanto um passo no chão sobe na tela (visão de cima)
  const DX = 0.5, DY = 0.25, X0 = -100, Y0 = -80, NI = 401, NJ = 681;
  const H = new Float32Array(NI * NJ), HF = new Float32Array(NI * NJ), FID = new Int16Array(NI * NJ).fill(-1), FU = new Float32Array(NI * NJ);
  const idx = (i, j) => j * NI + i;
  // tronco: coluna que alarga embaixo (o pé) e afina devagar para cima
  const R = 10 * E, F = 6 * E, ZF = 16 * E, ALTO = 52 * E, AFINA = 0.07;
  const alturaTronco = d => {
    if (d <= R) return Math.min(ALTO, ZF + (R - d) / AFINA);
    if (d >= R + F) return 0;
    return ZF * Math.pow(1 - (d - R) / F, 2.2);
  };
  for (let j = 0; j < NJ; j++) for (let i = 0; i < NI; i++) H[idx(i, j)] = alturaTronco(Math.hypot(X0 + i * DX, Y0 + j * DY));
  // tábuas: cada uma é varrida ao longo do seu caminho, com o corte arredondado em cima
  const carimbar = (id, cam0, alturaEm, largEm, L, passo = 0.3) => {
    const n = Math.ceil(L / passo);
    for (let k = 0; k <= n; k++) {
      const u = k / n, p = cam0(u), h = alturaEm(u), w = largEm(u);
      if (h <= 0.05) continue;
      const ia = Math.max(0, Math.floor((p.x - w - X0) / DX)), ib = Math.min(NI - 1, Math.ceil((p.x + w - X0) / DX));
      const ja = Math.max(0, Math.floor((p.y - w - Y0) / DY)), jb = Math.min(NJ - 1, Math.ceil((p.y + w - Y0) / DY));
      for (let j = ja; j <= jb; j++) for (let i = ia; i <= ib; i++) {
        const t = Math.hypot(X0 + i * DX - p.x, Y0 + j * DY - p.y) / w;
        if (t >= 1) continue;
        const v = h * (1 - t * t), q = idx(i, j);
        if (v > HF[q]) { HF[q] = v; FID[q] = id; FU[q] = u; }
      }
    }
  };
  const caminhos = [];
  SAPOPEMAS.forEach((f, id) => {
    const L = f.L * E, H0 = f.H * E, w0 = f.w * E, ar = rad(f.a);
    // o caminho no chão: começa dentro do tronco e serpenteia (a direção vai e volta)
    const pts = [];
    let px = Math.cos(ar) * R * 0.35, py = Math.sin(ar) * R * 0.35, h0 = H0;
    if (f.de !== undefined) { const m = caminhos[f.de], q = m.em(f.u); px = q.x; py = q.y; h0 = Math.min(H0, m.alt(f.u) * 0.9); }
    const N = 80;
    for (let k = 0; k <= N; k++) {
      const u = k / N;
      pts.push(pt(px, py));
      const dir = ar + rad(36) * Math.sin(u * 3.6 + f.s * 1.9) * suave(u * 2.5) + rad(14) * Math.sin(u * 9 + f.s * 4.3);
      px += Math.cos(dir) * (L / N); py += Math.sin(dir) * (L / N);
    }
    const em = u => { const t = u * N, k = Math.min(N - 1, Math.floor(t)), r = t - k; return pt(mix(pts[k].x, pts[k + 1].x, r), mix(pts[k].y, pts[k + 1].y, r)); };
    // a beira de cima: alta junto do tronco e caindo em curva, com uma ondulação leve; a ponta
    // afunda no chão
    const alt = u => (f.de !== undefined ? h0 * Math.pow(1 - u, 1.6) * suave(u * 6 + 0.3) : h0 * Math.pow(1 - u, 2.3)) * (1 + 0.25 * Math.sin(u * 8 + f.s * 2.7) * u * (1 - u) * 4) + 2.2 * E * (1 - u) * suave((1 - u) * 5);
    const larg = u => mix(w0, 1.6 * E, Math.pow(u, 0.6));
    caminhos.push({ em, alt, larg, L });
    carimbar(id, em, alt, larg, L);
  });
  // emenda arredondada entre o tronco e as tábuas (máximo suave)
  const KS = 5 * E;
  for (let q = 0; q < H.length; q++) {
    const a = H[q], b = HF[q], h = clamp(0.5 + 0.5 * (b - a) / KS, 0, 1);
    H[q] = Math.max(a, b, mix(a, b, h) + KS * h * (1 - h) * (a > 0.5 && b > 0.5 ? 1 : 0));
  }
  const alturaEm = (gx, gy) => {
    const i = Math.round((gx - X0) / DX), j = Math.round((gy - Y0) / DY);
    return i < 0 || j < 0 || i >= NI || j >= NJ ? 0 : H[idx(i, j)];
  };
  // pinta de trás para a frente: cada ponto do chão é uma coluna da altura dele; o que fica na
  // frente cobre o de trás
  const W = cam.W, Hh = cam.H, quem = new Int32Array(W * Hh).fill(-1), zEm = new Float32Array(W * Hh);
  const i0 = Math.round((0.5 - X0) / DX);   // coluna da grade no meio do pixel x
  for (let j = 0; j < NJ; j++) {
    const gy = Y0 + j * DY, sy = y + 0.5 + gy * K;
    for (let sx = Math.max(0, Math.floor(x + X0)); sx < Math.min(W, Math.ceil(x + X0 + NI * DX)); sx++) {
      const i = i0 + (sx - x) * 2;
      if (i < 1 || i >= NI - 1) continue;
      const h = H[idx(i, j)];
      if (h < 0.35) continue;
      for (let r = Math.ceil(sy - h - 0.5); r + 0.5 <= sy; r++) {
        if (r < 0 || r >= Hh) continue;
        quem[r * W + sx] = idx(i, j); zEm[r * W + sx] = sy - (r + 0.5);
      }
    }
  }
  // luz de cima, da esquerda e um pouco da frente
  const LX = -0.6, LY = 0.45, LZ = 0.66, ln = Math.hypot(LX, LY, LZ);
  const tom = new Int8Array(W * Hh).fill(-1), musgo = new Uint8Array(W * Hh);
  const prof = q => Math.floor(q / NI);   // a linha da grade: quanto mais alta, mais para a frente
  for (let p = 0; p < W * Hh; p++) {
    const q = quem[p];
    if (q < 0) continue;
    const i = q % NI, j = prof(q), sx = p % W, sy = (p - sx) / W, z = zEm[p];
    const gx = X0 + i * DX, gy = Y0 + j * DY;
    const hx = (H[idx(Math.min(NI - 1, i + 1), j)] - H[idx(Math.max(0, i - 1), j)]) / (2 * DX);
    const hy = (H[idx(i, Math.min(NJ - 1, j + 2))] - H[idx(i, Math.max(0, j - 2))]) / (4 * DY);
    const nn = Math.hypot(hx, hy, 1), nx = -hx / nn, ny = -hy / nn, nz = 1 / nn;
    let luz = Math.max(0, (nx * LX + ny * LY + nz * LZ) / ln);
    // fresta: o que está fundo entre paredes altas recebe menos luz
    let oc = 0;
    for (let a = 0; a < 8; a++) for (const d of [3, 7]) {
      const ex = alturaEm(gx + Math.cos(a * TAU / 8) * d, gy + Math.sin(a * TAU / 8) * d) - z;
      if (ex > 0) oc += Math.min(1, ex / (d * 2.2));
    }
    oc /= 16;
    let v = 0.14 + luz * 0.84 - oc * 0.5;
    // o pé no chão escurece (terra e sombra da copa) e o alto do tronco fica na sombra da copa
    v -= 0.2 * (1 - suave(z / 5)) + 0.22 * suave((z - ALTO * 0.6) / (ALTO * 0.4));
    // riscos da casca, seguindo a forma: nas tábuas correm junto da beira de cima (a uma fração da
    // altura); no tronco sobem em pé, retorcendo de leve
    const f = FID[q];
    let risco = 0;
    if (f >= 0 && HF[q] >= H[q] - 2.5 && f < 100) {
      const c = caminhos[f], hu = c.alt(FU[q]), rel = z / Math.max(1, hu), uu = FU[q] * c.L;
      for (const [nivel, sem] of [[0.3, 1], [0.58, 2], [0.8, 3]]) {
        const alvo = nivel + (ruido(uu, f * 9 + sem, 7, 5) - 0.5) * 0.14;
        if (Math.abs(rel - alvo) * hu < 0.55 && ruido(uu, f * 13 + sem * 3, 5, 9) < 0.66 && hu > 6) risco = 1;
      }
    } else if (f < 0 || HF[q] < H[q] - 2.5) {
      const th = Math.atan2(gy, gx), n = 11;
      const fr = th * n / TAU + 0.06 * Math.sin(z * 0.12 + th * 4) + (ruido(z, th * 10, 9, 3) - 0.5) * 0.25;
      if (Math.abs(fr - Math.round(fr)) < 0.06 && z > ZF * 0.5 && ruido(z, Math.round(fr) * 7, 6, 11) < 0.75) risco = 1;
    }
    let t = v * (CASCA_SAM.length - 1);
    const b = Math.floor(t), fr = t - b;
    t = clamp(b + (fr > 0.62 || (fr > 0.38 && pontilha(sx, sy, (fr - 0.38) / 0.24)) ? 1 : 0), 0, CASCA_SAM.length - 1);
    if (risco) t = Math.max(0, t - (t >= 4 ? 2 : 1));
    tom[p] = t;
    // musgo: rente ao chão, no que olha para cima e pega pouca luz
    if (z < 5 && nz > 0.35 && oc > 0.12 && ruido(gx, gy, 3, 41) > 0.45) musgo[p] = 1 + (luz > 0.6 ? 1 : 0);
  }
  // beiras: onde uma tábua passa na frente de outra coisa, o de trás escurece (sombra de contato)
  // e a beira de cima da tábua da frente pega luz
  const final = tom.slice();
  for (let p = 0; p < W * Hh; p++) {
    if (tom[p] < 0) continue;
    const sx = p % W, dj = prof(quem[p]);
    for (const o of [-1, 1, -W, W]) {
      const n = p + o;
      if (n < 0 || n >= W * Hh || (o === 1 && sx === W - 1) || (o === -1 && sx === 0) || tom[n] < 0) continue;
      if (prof(quem[n]) - dj > 10) { final[p] = Math.max(0, Math.min(final[p], tom[p] - 2)); break; }
    }
    const cima = p - W;
    if (cima >= 0 && (tom[cima] < 0 || dj - prof(quem[cima]) > 10) && tom[p] >= 3 && zEm[p] > 4) final[p] = Math.min(CASCA_SAM.length - 1, tom[p] + 1);
  }
  for (let p = 0; p < W * Hh; p++) {
    if (final[p] < 0) continue;
    const sx = p % W, sy = (p - sx) / W;
    cam.set(sx, sy, musgo[p] ? MUSGO_SAM[Math.min(2, musgo[p] - 1 + (final[p] > 4 ? 1 : 0))] : CASCA_SAM[final[p]]);
  }
}
// placa de madeira com a seta para a área e o desenho dela (sem texto: dá para ler de longe)
const ICONES_PLACA = {
  fogo: { px: ['...r...', '..rr.r.', '.rryrr.', '.ryyyr.', 'rryWyrr', 'ryyWyyr', '.rrrrr.'], cores: { r: '#D83A1A', y: '#F2A02A', W: '#FFE07A' } },
  caldeirao: { px: ['..g.G..', '.g..g..', 'KGGGGGK', '.kkkkk.', 'kkkkkkk', '.kkkkk.', '.k...k.'], cores: { g: '#A8FFB0', G: '#5AF07A', K: '#6E6C78', k: '#26242C' } },
  boto: { px: ['...p...', '..ppp..', '.ppppp.', 'LLLLLLL', 'bLbbLbb', 'bbbbbbb'], cores: { p: '#E88AB0', L: '#8AC8F0', b: '#2E6AB0' } },
  fabrica: { px: ['.....s.', '....ss.', '.....c.', 'd..d.c.', 'dd.ddcd', 'ddddddd', 'dydydyd', 'ddddddd'], cores: { s: '#D8D4D0', c: '#C8261B', d: '#4A5058', y: '#F2C230' } }
};
function placaDirecaoMapa(cam, x, y, dir, icone) {
  const p = new Camada(cam.W, cam.H), W = 15, H = 11, topo = y - 25;
  for (let yy = topo + 3; yy <= y; yy++) { p.set(x, yy, '#7A4A28'); p.set(x + 1, yy, '#5A341C'); }
  // tábua (i = 0..W-1) e a ponta da seta (i = W..W+4), espelhada quando aponta para a esquerda
  const X = i => dir > 0 ? x - 4 + i : x + 5 - i;
  for (let j = 0; j < H; j++) {
    const ponta = Math.max(0, 5 - Math.round(Math.abs(j - (H - 1) / 2) * 0.95));
    for (let i = 0; i < W + ponta; i++) {
      const cor = j === 0 && i < W ? '#C8925A' : j === H - 1 && i < W ? '#7A4A28' : (i * 7 + j * 3) % 11 === 0 ? '#966434' : '#A8743E';
      p.set(X(i), topo + j, cor);
    }
  }
  for (const i of [1, W - 2]) p.set(X(i), topo + 2, '#5A341C');   // pregos
  const I = ICONES_PLACA[icone], wI = I.px[0].length, hI = I.px.length;
  const meio = (X(0) + X(W - 1)) / 2;
  p.carimbo(I.px, Math.round(meio - wI / 2 + 0.5), topo + Math.round((H - hI) / 2), I.cores);
  cam.colar(p.contornar(CONTORNO_MAPA));
}
// placa de entrada da arena: tábua larga em dois postes, com moldura escura e o desenho do ser em
// dobro (lido de longe), e duas tochas nos postes, que piscam (é a "porta" da luta)
function placaEntradaMapa(cam, x, y, icone, t) {
  const p = new Camada(cam.W, cam.H), W = 24, H = 20, topo = y - 34, x0 = x - W / 2;
  for (const px of [x0 + 2, x0 + W - 4]) for (let yy = topo + 4; yy <= y; yy++) { p.set(px, yy, '#7A4A28'); p.set(px + 1, yy, '#5A341C'); }
  for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
    const borda = i === 0 || j === 0 || i === W - 1 || j === H - 1, moldura = i === 1 || j === 1 || i === W - 2 || j === H - 2;
    const cor = borda ? '#5A341C' : moldura ? (j === 1 ? '#D8A26A' : '#7A4A28') : (i * 5 + j * 3) % 13 === 0 ? '#966434' : j % 5 === 0 ? '#9A6838' : '#B07C44';
    p.set(x0 + i, topo + j, cor);
  }
  for (const [i, j] of [[2, 2], [W - 3, 2], [2, H - 3], [W - 3, H - 3]]) p.set(x0 + i, topo + j, '#E8E0C8');   // pregos
  const I = ICONES_PLACA[icone], wI = I.px[0].length * 2, hI = I.px.length * 2;
  carimbo2(p, I.px, Math.round(x - wI / 2), topo + Math.round((H - hI) / 2), I.cores);
  // tochas em cima dos postes
  for (const [k, px] of [[0, x0 + 2], [1, x0 + W - 4]]) {
    const fase = voltaM(t, 1) * TAU + k * 2.1, alto = 3 + Math.round(1 + Math.sin(fase * 2));
    p.set(px, topo - 1, '#3A2416'); p.set(px + 1, topo - 1, '#3A2416');
    for (let j = 0; j < alto; j++) { p.set(px, topo - 2 - j, j < 2 ? '#E8360E' : '#FFA82A'); p.set(px + 1, topo - 2 - j, j < alto - 1 ? '#FF6F1A' : '#FFD84A'); }
    p.set(px + (Math.sin(fase * 3) > 0 ? 1 : 0), topo - 2 - alto, '#FFF6BF');
  }
  cam.colar(p.contornar(CONTORNO_MAPA));
}
function bandeiraMapa(cam, x, y, t) {
  for (let yy = y - 22; yy <= y; yy++) { cam.set(x, yy, '#6B3A20'); cam.set(x + 1, yy, '#A86A38'); }
  cam.set(x, y - 23, '#FFD84A'); cam.set(x + 1, y - 23, '#FFD84A');
  // bandeira verde com a folha do Curupira, tremulando
  const v = voltaM(t, 2) * TAU;
  for (let i = 0; i < 12; i++) {
    const dy = Math.round(Math.sin(v - i * 0.5) * 1.2);
    for (let j = 0; j < 8; j++) {
      const borda = j === 0 || j === 7 || i === 11;
      cam.set(x + 2 + i, y - 21 + j + dy, borda ? '#2C6A2C' : '#4E8C33');
    }
  }
  const dy = Math.round(Math.sin(v - 3) * 1.2);
  cam.carimbo(['..L..', '.LVL.', 'LVVVL', '.LVL.', '..L..'], x + 6, y - 20 + dy, { L: '#C6E070', V: '#86B83C' });
}
/* ---------- OGIREP: cerca, portão e a sede ---------- */
// cores da OGIREP: o branco e o metal da Máquina, vidro azul-escuro e o vermelho do olho da IA
const OG = {
  branco: '#F2F4F5', brancoS: '#DCE1E5', brancoM: '#C2CAD1', brancoD: '#8E98A2',
  metalL: '#7E868E', metal: '#4A5058', metalD: '#2E3238', escuro: '#1A1C20', contorno: '#121418',
  vidroD: '#132030', vidro: '#1B2D42', vidroM: '#27425E', vidroL: '#40688E', vidroB: '#8CC4E8', luzSala: '#CFE8F4',
  vermelho: '#E3261B', vermelhoL: '#FF8A6A', vermelhoD: '#7A1010', brilhoV: '#A8342A',
  azul: '#4AB8FF', verde: '#5CF28A',
  teto: '#B4BCC4', tetoL: '#CDD3D8', tetoD: '#98A0A8', tetoJ: '#A6AEB6',
  concreto: '#B0B6BC', concretoL: '#D0D5DA', concretoD: '#848A90', amarelo: '#F2C230'
};
// retângulo cheio; a cor pode ser uma função (x, y) => cor
function ogRet(c, x0, y0, x1, y1, cor) {
  for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) c.set(x, y, typeof cor === 'function' ? cor(x, y) : cor);
}
// desenho em texto com cada pixel virando 2×2 (os símbolos da placa do portão, lidos de longe)
function carimbo2(c, linhas, x0, y0, mapa) {
  linhas.forEach((l, j) => [...l].forEach((ch, i) => {
    if (mapa[ch]) for (let k = 0; k < 4; k++) c.set(x0 + i * 2 + (k & 1), y0 + j * 2 + (k >> 1), mapa[ch]);
  }));
}
// texto na fonte do menu (GLIFOS), com cada pixel virando e×e e uma sombra embaixo à direita
function letreiroOg(c, texto, xm, y0, e, cor, sombra) {
  const larg = [...texto].reduce((s, ch) => s + (GLIFOS[ch][0].length + 1) * e, -e);
  let x = Math.round(xm - larg / 2);
  for (const ch of texto) {
    const g = GLIFOS[ch];
    for (const [dx, dy, cr] of [[1, 1, sombra], [0, 0, cor]]) g.forEach((linha, j) => [...linha].forEach((q, i) => {
      if (q === '#') for (let a = 0; a < e; a++) for (let b = 0; b < e; b++) c.set(x + i * e + a + dx, y0 + j * e + b + dy, cr);
    }));
    x += (g[0].length + 1) * e;
  }
}

// cerca da OGIREP: tela de arame em losango entre postes grossos, alta (52 px; o Curupira do mapa
// tem 39), com rolos de arame farpado em cima, placas de perigo e câmeras. A da frente é objeto (o
// Curupira passa na frente dela); as dos lados são pintadas no chão, vistas de lado. O portão fica
// entre dois pilares de concreto mais altos que a cerca, com uma luz vermelha em cima.
const ALTURA_CERCA = 52, ALTURA_PORTAO = 50, ALTURA_PILAR = 62, LARG_PILAR = 10, PASSO_POSTE = 16;
// um rolo de arame visto de frente (eixo = 'x', a cerca da frente) ou de lado ('y', as dos lados).
// parte = 0 desenha a metade de trás (escura), 1 a da frente (clara, com farpas brilhando)
function roloDeArame(c, cx, cy, rx, ry, parte) {
  for (let yy = Math.floor(cy - ry - 1); yy <= cy + ry + 1; yy++) for (let xx = Math.floor(cx - rx - 1); xx <= cx + rx + 1; xx++) {
    const d = Math.hypot((xx + 0.5 - cx) / rx, (yy + 0.5 - cy) / ry);
    if (d < 0.74 || d > 1.12) continue;
    const frente = yy + 0.5 >= cy;
    if (frente !== (parte === 1)) continue;
    c.set(xx, yy, frente ? (hash(xx * 1.7 + yy * 3.1) > 0.78 ? '#E2E6EA' : '#7E868E') : '#2E3238');
  }
}
// farpas: pontinhos escuros espetados para fora do rolo
function farpas(c, cx, cy, rx, ry, sem) {
  for (let k = 0; k < 5; k++) {
    const a = hash(sem * 2.3 + k * 7.1) * TAU, xx = Math.round(cx + Math.cos(a) * (rx + 1)), yy = Math.round(cy + Math.sin(a) * (ry + 1));
    if (!c.get(xx, yy)) c.set(xx, yy, '#2A2E34');
  }
}
// placa amarela de alta tensão (raio preto) e placa vermelha de entrada proibida, presas na tela
const PLACA_PERIGO = ['.....Y.....', '....YYY....', '....YkY....', '...YYkYY...', '...YkkkY...', '..YYYkkYY..', '..YYYkYYY..', '.YYYkYYYYY.', 'YYYYYYYYYYY'];
const PLACA_PROIBIDO = ['..RRRRR..', '.RRRRRRR.', 'RRRRRRRRR', 'RWWWWWWWR', 'RWWWWWWWR', 'RRRRRRRRR', '.RRRRRRR.', '..RRRRR..'];
function pilarPortao(c, x0, y) {
  const x1 = x0 + LARG_PILAR - 1, topo = y - ALTURA_PILAR;
  // pé mais largo, corpo de concreto com juntas, a quina da esquerda clara e a da direita na sombra
  ogRet(c, x0 - 1, y - 3, x1 + 1, y, (x, yy) => yy === y - 3 ? OG.concretoL : OG.concretoD);
  ogRet(c, x0, topo + 3, x1, y - 4, (x, yy) => x === x0 ? OG.concretoL : x === x1 ? OG.concretoD : (yy - topo) % 12 === 0 ? OG.concretoD : OG.concreto);
  // capitel e a luz vermelha de alerta em cima
  ogRet(c, x0 - 1, topo, x1 + 1, topo + 2, (x, yy) => yy === topo ? OG.branco : yy === topo + 2 ? OG.brancoD : OG.brancoS);
  const m = x0 + Math.floor(LARG_PILAR / 2);
  ogRet(c, m - 2, topo - 3, m + 1, topo - 1, (x, yy) => yy === topo - 3 ? OG.vermelhoL : OG.vermelho);
  // o olho da empresa no meio do pilar
  c.carimbo(['.WWW.', 'WkrkW', 'WrRrW', 'WkrkW', '.WWW.'], m - 3, topo + 14, { W: OG.branco, k: OG.metalD, r: OG.vermelho, R: OG.vermelhoL });
}
function cercaMapa(cam, x0, x1, y, aberturas = []) {
  const H = ALTURA_CERCA, livre = x => aberturas.every(([a, b]) => x < a - LARG_PILAR || x > b + LARG_PILAR);
  // tela em losango de 6 px (sem contorno, para os furos ficarem abertos), mais escura no pé
  const tela = new Camada(cam.W, cam.H);
  for (let x = x0; x <= x1; x++) if (livre(x)) for (let yy = y - H + 3; yy < y - 1; yy++)
    if ((x + yy) % 6 === 0 || (x - yy + 6000) % 6 === 0) tela.set(x, yy, yy > y - 9 ? '#565E66' : (x + yy) % 12 === 0 ? '#8E969E' : '#6E767E');
  cam.colar(tela);
  // postes de 3 px com o pé de concreto, o tubo de cima e o arame esticado embaixo, com contorno escuro
  const ferro = new Camada(cam.W, cam.H), postes = [];
  for (let x = x0; x <= x1; x++) {
    if (!livre(x)) continue;
    ferro.set(x, y - H + 1, '#C8CED4'); ferro.set(x, y - H + 2, '#7E868E');
    ferro.set(x, y - 2, '#6E767E');
    if (((x - x0) % PASSO_POSTE === 0 && livre(x + 2)) || x === x1 - 2 || (livre(x) && !livre(x + 3) && livre(x + 2))) postes.push(x);
  }
  for (const px of postes) {
    for (let yy = y - H - 1; yy <= y - 3; yy++) { ferro.set(px, yy, '#B6BEC6'); ferro.set(px + 1, yy, '#8A929A'); ferro.set(px + 2, yy, '#4A5058'); }
    ogRet(ferro, px - 1, y - H - 3, px + 3, y - H - 2, (x, yy) => yy === y - H - 3 ? '#E2E6EA' : '#9AA2AA');
    ogRet(ferro, px - 1, y - 3, px + 3, y, (x, yy) => yy === y - 3 ? '#B8B6AE' : '#8A8880');
  }
  cam.colar(ferro.contornar('#1A1C20'));
  // placas de perigo na tela, de vez em quando, e câmeras de vigilância no alto de alguns postes
  const extra = new Camada(cam.W, cam.H);
  postes.forEach((px, k) => {
    const prox = postes[k + 1];
    if (prox && prox - px > 10 && k % 5 === 2) extra.carimbo(PLACA_PERIGO, Math.round((px + prox) / 2) - 5, y - 32, { Y: OG.amarelo, k: OG.escuro });
    if (prox && prox - px > 10 && k % 5 === 4) extra.carimbo(PLACA_PROIBIDO, Math.round((px + prox) / 2) - 4, y - 31, { R: OG.vermelho, W: OG.branco });
    if (k % 4 === 1) extra.carimbo(['.kkkkk', 'kWWWWWk', 'kWWWWKr', '.kkkkk.', '...k...'], px - 2, y - H - 9, { W: '#E2E6EA', K: OG.brancoD, k: OG.metalD, r: OG.vermelho });
  });
  cam.colar(extra.contornar('#1A1C20'));
  // pilares do portão
  const pilares = new Camada(cam.W, cam.H);
  for (const [a, b] of aberturas) { pilarPortao(pilares, a - LARG_PILAR, y); pilarPortao(pilares, b + 1, y); }
  cam.colar(pilares.contornar('#1A1C20'));
  // rolos de arame farpado em cima, encavalados (primeiro as metades de trás, depois as da frente)
  const rolos = new Camada(cam.W, cam.H), centros = [];
  for (let x = x0 + 3; x <= x1 - 3; x += 7) if (livre(x - 6) && livre(x + 6)) centros.push(x);
  for (const parte of [0, 1]) for (const cx of centros) roloDeArame(rolos, cx + 0.5, y - H - 7, 5.6, 5.2, parte);
  for (const cx of centros) farpas(rolos, cx + 0.5, y - H - 7, 5.6, 5.2, cx);
  cam.colar(rolos);
}
// cerca do lado, de y0 até y1 (pés), vista de lado: uma faixa da altura da cerca acima de cada pé.
// A parte de trás (atrás da sede) é pintada antes do prédio; a da frente, depois.
function cercaLadoMapa(cam, x, y0, y1, sombra = true) {
  const H = ALTURA_CERCA, c = new Camada(cam.W, cam.H);
  // sombra no chão do lado de fora (a luz vem da esquerda)
  if (sombra) for (let y = y0; y <= y1; y++) for (const dx of [2, 3, 4]) { const cor = cam.get(x + dx, y); if (cor) cam.set(x + dx, y, escurecer(cor, 0.82)); }
  // a tela vista de lado vira uma faixa de 4 px, com os postes e o boné claro no alto deles
  for (let y = y0 - H; y <= y1; y++) {
    c.set(x - 1, y, '#9AA2AA'); c.set(x, y, (y % 3 === 0) ? '#B6BEC6' : '#6E767E'); c.set(x + 1, y, (y % 3 === 1) ? '#8A929A' : '#5A626A'); c.set(x + 2, y, '#4A5058');
  }
  for (let y = y1; y >= y0; y -= PASSO_POSTE) {
    for (let k = 0; k < 2; k++) for (let dx = -2; dx <= 3; dx++) c.set(x + dx, y - H + k, k === 0 ? '#E2E6EA' : '#8A929A');
    for (let k = 0; k < 3; k++) for (let dx = -2; dx <= 3; dx++) c.set(x + dx, y - k, k === 2 ? '#B8B6AE' : '#8A8880');
  }
  cam.colar(c.contornar('#1A1C20'));
  // rolos de arame em cima, um atrás do outro ao longo da cerca
  const rolos = new Camada(cam.W, cam.H);
  for (const parte of [0, 1]) for (let y = y0; y <= y1 - 2; y += 5) roloDeArame(rolos, x + 1, y - H - 3, 5.6, 3.6, parte);
  for (let y = y0; y <= y1 - 2; y += 5) farpas(rolos, x + 1, y - H - 3, 5.6, 3.6, y);
  cam.colar(rolos);
}
const MEIO_PORTAO = (CERCA.portao[1] - CERCA.portao[0]) / 2;
// uma folha do portão: grade de aço com quadro grosso, barras com ponta de lança, travessas e um X
// de reforço embaixo. Fechada, de frente; aberta, girada para dentro do pátio (vista quase de lado)
function folhaPortao(c, a, b, y, aberta, dir) {
  const H = ALTURA_PORTAO, L = b - a;
  // aberta: cada coluna da folha sobe e anda para dentro conforme se afasta da dobradiça
  const col = i => aberta ? [Math.round((dir > 0 ? a : b) + dir * i * 0.35), -Math.round(i * 0.62)] : [a + i, 0];
  const travessa = [H - 1, H, Math.round(H * 0.55), Math.round(H * 0.55) - 1, 1, 2];
  for (let i = 0; i <= L; i++) {
    const [x, dy] = col(i), borda = i <= 1 || i >= L - 1;
    for (let k = 0; k <= H; k++) {
      const yy = y - k + dy, alto = H - k;
      if (borda || travessa.includes(k)) c.set(x, yy, k >= H - 1 ? '#8A929A' : '#3A3F48');
      else if (i % 4 === 2) c.set(x, yy, alto < 2 ? '#B6BEC6' : '#6E767E');
      // X de reforço na metade de baixo
      else if (k < H * 0.55 && (Math.abs(k - i * H * 0.55 / L) < 0.8 || Math.abs(k - (L - i) * H * 0.55 / L) < 0.8)) c.set(x, yy, '#4A5058');
    }
    // ponta de lança em cima das barras
    if (i % 4 === 2) { c.set(x, y - H - 1 + dy, '#B6BEC6'); c.set(x, y - H - 2 + dy, '#E2E6EA'); }
  }
}
function portaoMapa(cam, aberto, xm, y) {
  const a = Math.round(xm - MEIO_PORTAO), b = Math.round(xm + MEIO_PORTAO), m = Math.round((a + b) / 2);
  const c = new Camada(cam.W, cam.H);
  if (!aberto) {
    folhaPortao(c, a, m, y, false, 1);
    folhaPortao(c, m + 1, b, y, false, -1);
    cam.colar(c.contornar('#1A1C20'));
    // corrente grossa e cadeado no meio, placa de proibido numa folha e de alta tensão na outra
    for (let k = -6; k <= 6; k++) cam.set(m + k, y - 26 + Math.round(Math.abs(k) * 0.3), (k + 6) % 2 ? '#C8CED4' : '#8A929A');
    cam.carimbo(['.ooooo.', 'oo...oo', 'o.....o', 'YYYYYYY', 'YYYkYYY', 'YYkkkYY', 'YYYkYYY', 'YYYYYYY'], m - 3, y - 27, { o: '#B6BEC6', Y: OG.amarelo, k: OG.escuro });
    cam.carimbo(PLACA_PROIBIDO, a + 9, y - 40, { R: OG.vermelho, W: OG.branco });
    cam.carimbo(PLACA_PERIGO, b - 19, y - 41, { Y: OG.amarelo, k: OG.escuro });
  } else {
    // as duas folhas abertas para dentro do pátio, encostadas na cerca
    folhaPortao(c, a, m, y, true, 1);
    folhaPortao(c, m + 1, b, y, true, -1);
    cam.colar(c.contornar('#1A1C20'));
  }
}

/* ---------- a sede da OGIREP (fundo) ---------- */
// o que pisca e gira na sede (o olho, a luz da antena, as ventoinhas e as luzinhas): mapaQuadro desenha
let PREDIO_ANIM = null;
// uma ventoinha de refrigeração no telhado: caixa clara com a hélice num buraco redondo
function ventoinhaOg(c, x, y, anim) {
  ogRet(c, x, y, x + 15, y + 8, (xx, yy) => yy === y ? OG.branco : xx === x || yy === y + 8 ? OG.brancoM : OG.brancoS);
  ogRet(c, x, y + 9, x + 15, y + 11, (xx, yy) => yy === y + 11 ? OG.metal : (xx - x) % 3 === 0 ? OG.metalL : OG.brancoD);
  elipse(c, x + 8, y + 4.5, 5.6, 3.8, OG.metalD);
  elipse(c, x + 8, y + 4.5, 4.4, 2.8, OG.escuro);
  anim.ventoinhas.push({ x: x + 8, y: y + 4.5, fase: hash(x * 0.7 + y * 1.3) });
}
// antena parabólica no telhado
function parabolicaOg(c, x, y) {
  for (let k = 0; k < 9; k++) c.set(x, y - k, OG.metal);
  elipse(c, x - 1, y - 13, 8, 6, OG.brancoS, -0.5);
  elipse(c, x, y - 13.5, 5.5, 4, OG.brancoM, -0.5);
  c.traco([pt(x - 1, y - 13), pt(x + 5, y - 19)], 1, OG.metal);
  c.set(x + 5, y - 20, OG.vermelho);
}
// as alas de data center: telhado com ventoinhas, parabólica e chaminés; fachada de placas brancas
// com faixas de grelhas de ventilação e luzinhas azuis e verdes; embaixo, docas e portas
function alaMapa(p, A, anim) {
  const T = PREDIO.torre;
  // telhado: manta clara com juntas, mureta em volta
  ogRet(p, A.x0, A.teto, A.x1, A.frente - 1, (x, y) => {
    if (y === A.teto || x === A.x0 || x === A.x1) return OG.brancoS;
    if (y >= A.frente - 2) return y === A.frente - 1 ? OG.brancoM : OG.branco;
    return (x - A.x0) % 22 === 0 || (y - A.teto) % 14 === 0 ? OG.tetoJ : hash(x * 0.31 + y * 1.7) > 0.96 ? OG.tetoL : OG.teto;
  });
  // um cano grosso correndo pelo fundo do telhado
  for (const [xa, xb] of [[A.x0 + 6, T.x0 - 4], [T.x1 + 4, A.x1 - 6]]) ogRet(p, xa, A.teto + 4, xb, A.teto + 6, (x, y) => y === A.teto + 4 ? OG.brancoS : y === A.teto + 6 ? OG.brancoD : OG.brancoM);
  // ventoinhas em duas fileiras; parabólica na ponta da esquerda; chaminés na ponta da direita
  for (const yv of [A.teto + 11, A.teto + 25]) {
    for (let x = A.x0 + 26; x + 15 < T.x0 - 6; x += 19) ventoinhaOg(p, x, yv, anim);
    for (let x = T.x1 + 8; x + 15 < PREDIO.chamines[1][0] - 9; x += 19) ventoinhaOg(p, x, yv, anim);
  }
  parabolicaOg(p, A.x0 + 12, A.teto + 30);
  // fachada
  const F = A.frente, B = A.base;
  ogRet(p, A.x0, F, A.x1, B, (x, y) => {
    const dy = y - F;
    // mureta, a faixa vermelha da empresa e o friso
    if (dy < 3) return dy === 0 ? OG.branco : OG.brancoS;
    if (dy === 3) return OG.vermelho;
    if (dy === 4) return OG.vermelhoD;
    if (dy < 7) return OG.brancoM;
    // pilastras a cada 40 px
    const px = (x - A.x0 + 18) % 40;
    if (px < 4) return px === 0 ? OG.branco : px === 3 ? OG.brancoD : OG.brancoS;
    // embaixo, o rodapé de concreto
    if (y > B - 30) return y === B - 29 ? OG.brancoD : (x + y) % 9 === 0 ? OG.concretoD : OG.concreto;
    // faixas: 10 px de grelha (aletas escuras) e 6 px de placa branca
    const f = (dy - 7) % 16;
    if (f < 10) return f === 0 ? OG.escuro : f % 2 ? OG.metalD : (x % 2 ? OG.metal : OG.metalL);
    return f === 10 ? OG.branco : (x - A.x0) % 24 === 0 ? OG.brancoM : OG.brancoS;
  });
  // luzinhas na segunda aleta de cada faixa de grelha
  for (let y = F + 9; y < B - 30; y += 16) for (let x = A.x0 + 3; x <= A.x1 - 3; x += 5) {
    if ((x - A.x0 + 18) % 40 < 5 || (x >= T.x0 - 2 && x <= T.x1 + 2)) continue;
    const cor = hash(x * 1.9 + y * 0.7) > 0.5 ? OG.azul : OG.verde;
    p.set(x, y, cor);
    anim.leds.push({ x, y, cor, fase: hash(x * 3.1 + y * 0.37) });
  }
  // ala da esquerda: porta de emergência com a plaquinha verde, grelha grande e a casa de força
  {
    const pe = A.x0 + 60;
    ogRet(p, pe, B - 22, pe + 13, B, (x, y) => x === pe || x === pe + 13 || y === B - 22 ? OG.metalD : x === pe + 11 && y > B - 13 && y < B - 9 ? OG.brancoS : OG.metal);
    ogRet(p, pe + 3, B - 27, pe + 10, B - 25, OG.verde);
    p.set(pe + 5, B - 26, OG.branco); p.set(pe + 7, B - 26, OG.branco);
    ogRet(p, A.x0 + 84, B - 24, A.x0 + 108, B - 6, (x, y) => x === A.x0 + 84 || x === A.x0 + 108 || y === B - 24 || y === B - 6 ? OG.metalD : y % 2 ? OG.metalD : OG.metal);
    ogRet(p, A.x0 + 8, B - 24, A.x0 + 30, B, (x, y) => x === A.x0 + 8 || x === A.x0 + 30 || y === B - 24 ? OG.metalD : (x + y) % 5 === 0 ? OG.metal : OG.metalL);
    p.carimbo(PLACA_PERIGO, A.x0 + 14, B - 20, { Y: OG.amarelo, k: OG.escuro });
  }
  // ala da direita: duas docas de carga com porta de enrolar e a faixa zebrada
  for (const xd of [T.x1 + 18, T.x1 + 62]) {
    ogRet(p, xd, B - 26, xd + 28, B - 24, (x, y) => ((x + y) >> 1) % 2 ? OG.amarelo : OG.escuro);
    ogRet(p, xd, B - 23, xd + 28, B, (x, y) => x === xd || x === xd + 28 ? OG.metalD : (y - B) % 3 === 0 ? OG.metal : OG.metalL);
    ogRet(p, xd - 3, B - 6, xd - 1, B, OG.escuro); ogRet(p, xd + 29, B - 6, xd + 31, B, OG.escuro);
  }
  // chaminés no fim da ala da direita: cilindros listrados de vermelho e branco, com anéis e escada
  for (const [cx, w, topo, pe] of PREDIO.chamines) {
    const x0 = cx - Math.floor(w / 2), x1 = x0 + w - 1;
    ogRet(p, x0 - 2, pe - 2, x1 + 2, pe + 3, (x, y) => y === pe - 2 ? OG.brancoS : OG.brancoD);
    ogRet(p, x0, topo + 3, x1, pe - 3, (x, y) => {
      const faixa = Math.floor((y - topo) / 9) % 2, sombra = x >= x1 - 2, luz = x <= x0 + 1;
      if (faixa) return sombra ? OG.vermelhoD : luz ? OG.vermelhoL : OG.vermelho;
      return sombra ? OG.brancoD : luz ? OG.branco : OG.brancoS;
    });
    ogRet(p, x0 - 1, topo, x1 + 1, topo + 2, (x, y) => y === topo ? OG.metalD : OG.metal);
    elipse(p, cx, topo + 0.5, w / 2 - 1, 1.2, OG.escuro);
    for (let y = topo + 6; y < pe - 4; y += 3) p.set(x0 - 1, y, OG.metal);
  }
}
// a torre: telhado com heliponto, casa de máquinas e antena; fachada com pilastras brancas, a coroa com
// o olho vermelho da IA, a parede de vidro, o letreiro OGIREP, a marquise e o saguão com a porta
function torreMapa(p, T, anim) {
  const m = Math.round((T.x0 + T.x1) / 2);
  // telhado
  ogRet(p, T.x0, T.teto, T.x1, T.frente - 1, (x, y) => {
    if (y === T.teto || x === T.x0 || x === T.x1) return OG.branco;
    if (y >= T.frente - 2) return y === T.frente - 1 ? OG.brancoM : OG.branco;
    return (x - T.x0) % 16 === 0 || (y - T.teto) % 10 === 0 ? OG.tetoJ : OG.teto;
  });
  // heliponto: círculo escuro com o anel e o H brancos
  elipse(p, T.x0 + 34, T.teto + 16, 17, 11, OG.metalD);
  elipse(p, T.x0 + 34, T.teto + 16, 14, 8.6, OG.brancoS);
  elipse(p, T.x0 + 34, T.teto + 16, 12.4, 7.2, OG.metalD);
  p.carimbo(['W...W', 'W...W', 'WWWWW', 'W...W', 'W...W'], T.x0 + 32, T.teto + 14, { W: OG.amarelo });
  // casa de máquinas do elevador, com porta
  ogRet(p, T.x1 - 40, T.teto + 4, T.x1 - 12, T.teto + 13, (x, y) => y === T.teto + 4 ? OG.branco : OG.brancoS);
  ogRet(p, T.x1 - 40, T.teto + 14, T.x1 - 12, T.teto + 22, (x, y) => x >= T.x1 - 22 && x <= T.x1 - 17 && y > T.teto + 15 ? OG.metal : y === T.teto + 22 ? OG.brancoD : OG.brancoM);
  // antena de treliça no canto de trás, com a luz vermelha no alto (pisca em mapaQuadro)
  const ax = T.x1 - 7, ab = T.teto + 8, at = T.teto - 44;
  for (let y = at; y <= ab; y++) {
    p.set(ax - 1, y, OG.metal); p.set(ax + 1, y, OG.metalD);
    if ((y - at) % 4 === 0) p.set(ax, y, OG.metalL); else if ((y - at) % 4 === 2) { p.set(ax, y, OG.metal); }
  }
  for (const y of [at + 10, at + 22]) { for (let k = -3; k <= 3; k++) p.set(ax + k, y, OG.metal); p.set(ax - 4, y + 1, OG.brancoS); p.set(ax + 4, y + 1, OG.brancoS); }
  p.set(ax, at - 1, OG.vermelhoD); p.set(ax, at - 2, OG.vermelhoD);
  anim.antena = pt(ax, at - 2);

  // fachada
  const F = T.frente, B = T.base, v0 = T.x0 + 12, v1 = T.x1 - 12;
  const coroa = F + 44, letreiro = B - 70, marquise = B - 52;
  // pilastras brancas dos lados, com a quina clara e um filete vermelho aceso por dentro
  for (const [x0, lado] of [[T.x0, -1], [v1 + 1, 1]]) ogRet(p, x0, F, x0 + 11, B, (x, y) => {
    const i = x - x0, dentro = lado < 0 ? i === 11 : i === 0;
    if (dentro) return y > F + 4 && y < B - 16 ? OG.vermelho : OG.brancoM;
    if (y > B - 16) return y === B - 15 ? OG.brancoD : i === (lado < 0 ? 0 : 10) ? OG.concretoL : OG.concreto;
    if ((y - F) % 25 === 0) return OG.brancoM;
    return lado < 0 ? (i === 0 ? OG.branco : i > 8 ? OG.brancoM : OG.brancoS) : (i === 10 ? OG.branco : i < 3 ? OG.brancoM : OG.brancoS);
  });
  // coroa: faixa branca com frestas escuras dos dois lados do olho e o friso vermelho embaixo
  ogRet(p, v0, F, v1, coroa, (x, y) => {
    if (y === F) return OG.branco;
    if (y >= coroa - 1) return y === coroa ? OG.vermelhoD : OG.vermelho;
    const fresta = (y - F - 8) % 7, longe = Math.abs(x - m) > 28;
    if (longe && fresta >= 0 && fresta < 2 && y < coroa - 6 && x > v0 + 3 && x < v1 - 3) return fresta ? OG.metal : OG.escuro;
    return (y - F) % 16 === 0 ? OG.brancoM : OG.brancoS;
  });
  // o olho da IA: brilho vermelho em volta, carcaça branca, anel escuro, lente vermelha e a pupila
  const O = PREDIO.olho;
  for (let y = F + 2; y < coroa - 2; y++) for (let x = v0 + 2; x <= v1 - 2; x++) {
    const d = Math.hypot(x + 0.5 - O.x, y + 0.5 - O.y);
    if (d > 20 && d < 30 && pontilha(x, y, (1 - (d - 20) / 10) * 0.7)) p.set(x, y, OG.brilhoV);
  }
  p.disco(O.x, O.y, 20, OG.brancoM); p.disco(O.x - 0.6, O.y - 0.8, 19, OG.brancoS); p.disco(O.x - 1.4, O.y - 1.8, 16.5, OG.branco);
  p.disco(O.x, O.y, 15, OG.metalD); p.disco(O.x, O.y, 13.5, OG.escuro);
  p.disco(O.x, O.y, 11, OG.vermelhoD); p.disco(O.x, O.y, 9.5, OG.vermelho);
  // parede de vidro: montantes, lajes e reflexos em diagonal; umas salas acesas
  ogRet(p, v0, coroa + 1, v1, letreiro - 1, (x, y) => {
    const i = x - v0, j = y - coroa - 1;
    if (i % 8 === 0) return OG.metal;
    if (j % 10 === 0) return OG.brancoM;
    if (j % 10 === 1) return OG.vidroD;
    const s = ((i + j * 0.75) % 52 + 52) % 52;
    if (s < 3) return OG.vidroL;
    if (s < 7 || (s > 20 && s < 22)) return OG.vidroM;
    const sala = hash(Math.floor(i / 8) * 7.3 + Math.floor(j / 10) * 3.7) > 0.86;
    return sala ? (j % 10 > 6 ? '#3A6488' : '#2E5272') : j % 10 < 4 ? OG.vidroD : OG.vidro;
  });
  // letreiro: faixa escura com o nome em vermelho aceso
  ogRet(p, v0, letreiro, v1, marquise - 2, (x, y) => y === letreiro || y === marquise - 2 ? OG.metalL : OG.escuro);
  letreiroOg(p, 'OGIREP', m, letreiro + 3, 2, OG.vermelho, OG.vermelhoD);
  // marquise: laje fina saindo da fachada, com luz embaixo
  ogRet(p, v0 - 4, marquise - 1, v1 + 4, marquise + 4, (x, y) => y <= marquise ? OG.brancoS : y === marquise + 4 ? OG.metalD : OG.branco);
  // saguão de vidro (mais claro: dá para ver a luz lá dentro) com montantes largos
  ogRet(p, v0, marquise + 5, v1, B, (x, y) => {
    const i = x - v0, j = y - marquise - 5;
    if (y >= B - 1) return OG.concretoD;
    if (i % 13 === 0) return OG.metal;
    if (j < 2) return pontilha(x, y, 0.6) ? OG.luzSala : OG.vidroL;
    const s = ((i + j * 0.75) % 40 + 40) % 40;
    return s < 3 ? OG.vidroB : s < 6 ? OG.vidroL : j > 30 ? OG.vidro : OG.vidroM;
  });
  // a porta: duas folhas de vidro escuro com puxadores, e a escadinha na frente
  const [pa, pb] = PREDIO.porta, pt0 = B - 40, pm = Math.round((pa + pb) / 2);
  ogRet(p, pa - 2, pt0 - 2, pb + 2, B - 2, (x, y) => {
    if (x < pa || x > pb || y < pt0) return OG.metalD;
    if (x === pm || x === pm + 1) return OG.metalD;
    const s = ((x - pa) + (y - pt0) * 0.6) % 24;
    return s < 2 ? OG.vidroL : OG.vidroD;
  });
  ogRet(p, pm - 3, B - 24, pm - 2, B - 16, OG.brancoS); ogRet(p, pm + 3, B - 24, pm + 4, B - 16, OG.brancoS);
  ogRet(p, pa - 6, B - 2, pb + 6, B, (x, y) => y === B - 2 ? OG.concretoL : y === B ? OG.concretoD : OG.concreto);
}
// caixa d'água redonda em pé, sobre quatro pernas
function caixaDaguaOg(c, x, y) {
  for (const dx of [-6, -2, 2, 6]) for (let k = 0; k < 8; k++) c.set(x + dx, y - k, dx < 0 ? OG.metalL : OG.metal);
  ogRet(c, x - 8, y - 24, x + 8, y - 8, (xx, yy) => xx < x - 5 ? OG.branco : xx > x + 5 ? OG.brancoD : (yy - y) % 5 === 0 ? OG.brancoM : OG.brancoS);
  elipse(c, x, y - 24, 8.4, 2.6, OG.brancoM);
  elipse(c, x, y - 24.5, 6.6, 1.6, OG.tetoD);
  ogRet(c, x - 3, y - 18, x + 3, y - 14, OG.vermelho);
}
// unidade de resfriamento grande: caixa com quatro ventoinhas grandes em cima
function resfriadorOg(c, x0, y0, anim) {
  ogRet(c, x0, y0, x0 + 59, y0 + 17, (x, y) => y === y0 ? OG.branco : x === x0 || x === x0 + 59 ? OG.brancoM : OG.brancoS);
  ogRet(c, x0, y0 + 18, x0 + 59, y0 + 25, (x, y) => y === y0 + 25 ? OG.metalD : (x - x0) % 4 === 0 ? OG.metal : OG.metalL);
  for (let k = 0; k < 4; k++) {
    const cx = x0 + 8 + k * 14.5;
    elipse(c, cx, y0 + 9, 6.4, 4.6, OG.metalD); elipse(c, cx, y0 + 9, 5, 3.5, OG.escuro);
    anim.ventoinhas.push({ x: Math.round(cx), y: y0 + 9, fase: hash(k * 2.9 + x0) });
  }
}
// o salão dos servidores, atrás das alas: telhado grande com ventoinhas, resfriadores e a caixa d'água;
// da fachada só aparece o alto, por cima do telhado das alas, com aletas brancas e a luz dos servidores
function salaoMapa(p, S, anim) {
  ogRet(p, S.x0, S.teto, S.x1, S.frente - 1, (x, y) => {
    if (y === S.teto || x === S.x0 || x === S.x1) return OG.brancoS;
    if (y >= S.frente - 2) return y === S.frente - 1 ? OG.brancoM : OG.branco;
    return (x - S.x0) % 26 === 0 || (y - S.teto) % 16 === 0 ? OG.tetoJ : hash(x * 0.43 + y * 1.3) > 0.96 ? OG.tetoL : OG.teto;
  });
  const m = Math.round((S.x0 + S.x1) / 2);
  resfriadorOg(p, m - 70, S.teto + 18, anim);
  resfriadorOg(p, m + 10, S.teto + 18, anim);
  for (const yv of [S.teto + 8, S.teto + 26, S.teto + 44]) {
    for (let x = S.x0 + 34; x + 15 < m - 76; x += 19) ventoinhaOg(p, x, yv, anim);
    for (let x = m + 76; x + 15 < S.x1 - 8; x += 19) ventoinhaOg(p, x, yv, anim);
  }
  caixaDaguaOg(p, S.x0 + 16, S.teto + 40);
  // cano que corre na beira do telhado e desce para as alas
  ogRet(p, S.x0 + 4, S.frente - 8, S.x1 - 4, S.frente - 6, (x, y) => y === S.frente - 8 ? OG.brancoS : y === S.frente - 6 ? OG.brancoD : OG.brancoM);
  // fachada: mureta, faixa vermelha e aletas brancas com vidro escuro e as luzinhas dos servidores
  ogRet(p, S.x0, S.frente, S.x1, S.base, (x, y) => {
    const dy = y - S.frente, i = (x - S.x0) % 7;
    if (dy < 3) return dy === 0 ? OG.branco : OG.brancoS;
    if (dy === 3) return OG.vermelho;
    if (dy === 4) return OG.vermelhoD;
    if (i < 2) return i === 0 ? OG.branco : OG.brancoM;
    return (dy - 5) % 12 === 0 ? OG.vidroM : OG.vidroD;
  });
  for (let y = S.frente + 8; y < S.base; y += 4) for (let x = S.x0 + 3; x < S.x1; x += 7) {
    if (hash(x * 1.3 + y * 2.1) < 0.45) continue;
    const cor = hash(x * 0.7 + y * 3.3) > 0.35 ? OG.azul : OG.verde, dx = Math.floor(hash(x + y * 0.3) * 4);
    p.set(x + dx, y, cor);
    anim.leds.push({ x: x + dx, y, cor, fase: hash(x * 3.1 + y * 0.37) });
  }
}
function predioMapa(cam) {
  const anim = { ventoinhas: [], leds: [], antena: null }, tudo = new Camada(MAPA_W, MAPA_H);
  // cada bloco numa camada, com contorno, colado por cima do de trás
  for (const [desenha, B] of [[salaoMapa, PREDIO.salao], [alaMapa, PREDIO.ala], [torreMapa, PREDIO.torre]]) {
    const p = new Camada(MAPA_W, MAPA_H);
    desenha(p, B, anim);
    tudo.colar(p.contornar(OG.contorno));
  }
  // as luzinhas tapadas pelo bloco da frente não piscam
  anim.leds = anim.leds.filter(l => tudo.get(l.x, l.y) === l.cor);
  colarObjeto(cam, tudo, 0, 0);
  PREDIO_ANIM = anim;
}
// o chão do pátio na frente da sede: o caminho de granito do portão até a porta, com as bordas
// vermelhas e o olho da empresa no meio, e floreiras de concreto com arbustos podados (a única
// planta que sobrou ali)
function patioOgirepMapa(cam) {
  const T = PREDIO.torre, [pa, pb] = PREDIO.porta, xa = pa - 2, xb = pb + 2;
  for (let y = T.base + 1; y <= CERCA.y; y++) for (let x = xa; x <= xb; x++) {
    let cor = x === xa || x === xb ? OG.vermelho : x === xa + 1 || x === xb - 1 ? OG.vermelhoD : (y - T.base) % 9 === 0 || (x - xa) % 19 === 0 ? '#3A3E46' : hash(x * 1.3 + y * 2.9) > 0.9 ? '#5E646C' : '#4A4F57';
    cam.set(x, y, cor);
  }
  const om = pt(Math.round((xa + xb) / 2), Math.round((T.base + CERCA.y) / 2) + 2);
  elipse(cam, om.x, om.y, 8, 5, OG.branco); elipse(cam, om.x, om.y, 5.6, 3.4, OG.escuro); elipse(cam, om.x, om.y, 3.4, 2, OG.vermelho);
  cam.set(om.x - 1, om.y - 1, OG.vermelhoL);
  // floreiras dos dois lados do caminho
  for (const fx of [xa - 26, xb + 10]) {
    const f = new Camada(MAPA_W, MAPA_H), fy = T.base + 18;
    ogRet(f, fx, fy - 4, fx + 15, fy, (x, y) => y === fy - 4 ? OG.concretoL : x === fx ? OG.concreto : OG.concretoD);
    for (const [dx, r] of [[4, 4.2], [11, 4.2], [7.5, 4.6]]) {
      f.disco(fx + dx, fy - 8, r, '#3E8A38'); f.disco(fx + dx - 1, fy - 9, r * 0.6, '#5AAE4A');
    }
    f.contornar(CONTORNO_MAPA);
    colarObjeto(cam, f, 0, 0);
  }
}
// torre de holofotes nos cantos do pátio: treliça alta (104 px) com seis refletores virados para baixo
const ALTURA_TORRE_LUZ = 104;
function torreDeLuzMapa(cam, x, y) {
  const p = new Camada(cam.W, cam.H), H = ALTURA_TORRE_LUZ;
  ogRet(p, x - 4, y - 3, x + 4, y, (xx, yy) => yy === y - 3 ? OG.concretoL : OG.concretoD);
  for (let k = 3; k <= H; k++) {
    const yy = y - k, w = k < H * 0.5 ? 3 : 2;
    p.set(x - w, yy, OG.metalL); p.set(x + w, yy, OG.metalD);
    // X da treliça a cada 8 px
    const f = k % 8, d = Math.round((f < 4 ? f : 8 - f) * w / 2) - w;
    p.set(x + d, yy, OG.metal); p.set(x - d, yy, OG.metal);
  }
  // escada de serviço e a plataforma com os refletores
  ogRet(p, x - 9, y - H - 2, x + 9, y - H, (xx, yy) => yy === y - H - 2 ? OG.metalL : OG.metalD);
  ogRet(p, x - 9, y - H - 13, x + 9, y - H - 3, OG.metal);
  for (const [dx, dy] of [[-8, -12], [-2, -12], [4, -12], [-8, -7], [-2, -7], [4, -7]]) ogRet(p, x + dx, y - H + dy, x + dx + 4, y - H + dy + 3, (xx, yy) => yy === y - H + dy ? '#FFFFFF' : '#F4F0C8');
  p.contornar('#1A1C20');
  cam.colar(p);
}
function tratorMapa(cam, x, y) {
  const p = new Camada(MAPA_W, MAPA_H);
  // lâmina, esteiras, corpo amarelo e cabine
  for (let i = -2; i < 26; i++) for (let j = 0; j < 4; j++) p.set(x + i, y + j, j === 0 ? '#3A3E44' : '#2A2E34');
  for (let i = 0; i < 24; i++) for (let j = -12; j < 0; j++) p.set(x + i, y + j, j < -9 ? '#FFE070' : i > 18 ? '#C8961E' : '#F2C230');
  for (let i = 6; i < 18; i++) for (let j = -22; j < -12; j++) p.set(x + i, y + j, j === -22 ? '#4A5058' : (i < 9 || i > 15) ? '#4A5058' : '#7AB0D0');
  for (let i = -6; i < 30; i++) for (let j = 0; j < 3; j++) if (i < 0 || i > 24) p.set(x + i, y - 4 + j, '#6E767E');
  p.contornar('#121418');
  colarObjeto(cam, p, 0, 0);
}
// perto da cerca da fábrica (dos lados ou logo embaixo da da frente) não vai toco nem tronco caído:
// eles são pintados no chão e ficavam atravessados por cima da cerca
function pertoDaCerca(x, y, d) {
  const lados = y < CERCA.y + 8 && (Math.abs(x - CERCA.x0) < d || Math.abs(x - CERCA.x1) < d);
  const frente = y > CERCA.y - 4 && y < CERCA.y + 12 && x > CERCA.x0 - d && x < CERCA.x1 + d;
  return lados || frente;
}
function tocoMapa(cam, x, y, sem) {
  if (pertoDaCerca(x, y, 13)) return;
  const p = new Camada(MAPA_W, MAPA_H), r = 4 + Math.round(hash(sem) * 3);
  for (let yy = y - 5; yy <= y; yy++) for (let xx = x - r; xx <= x + r; xx++) p.set(xx, yy, xx < x - r + 2 ? '#8A5A34' : '#6B4428');
  elipse(p, x + 0.5, y - 5.5, r + 0.5, 2.4, '#D6A86E');
  p.set(x, y - 6, '#B88A54'); p.set(x + 1, y - 5, '#B88A54');
  p.contornar(CONTORNO_MAPA);
  colarObjeto(cam, p, 0, 0);
}
function pedraMapa(cam, x, y, w) {
  const p = new Camada(MAPA_W, MAPA_H);
  elipse(p, x, y - w * 0.3, w, w * 0.6, '#9A9890');
  elipse(p, x - w * 0.25, y - w * 0.5, w * 0.6, w * 0.3, '#C2BEB4');
  p.contornar('#2E2C28');
  colarObjeto(cam, p, 0, 0);
}
// moita baixa; algumas com helicônias (flor vermelha da beira da mata)
function arbustoMapa(cam, x, y, sem, pal = COPA.castanheiraEsc) {
  const p = new Camada(64, 64);
  tufoPx(p, 32, 26, 7 + hash(sem) * 2, pal, sem);
  tufoPx(p, 26, 29, 5, pal, sem + 1); tufoPx(p, 38, 29, 5, pal, sem + 2);
  if (hash(sem + 3) > 0.6) for (const [dx, dy] of [[-4, -3], [3, -5], [5, 0]]) p.carimbo(['r', 'R', 'y'], 32 + dx, 24 + dy, { r: '#E84A2A', R: '#B8301E', y: '#F2C84A' });
  p.contornar(pal.contorno);
  colarObjeto(cam, p, x - 32, y - 33);
}
function canoaMapa(cam, x, y) {
  const p = new Camada(MAPA_W, MAPA_H);
  elipse(p, x, y, 18, 4.5, '#8A5A34', -12);
  elipse(p, x, y - 1, 15, 2.6, '#5A3A20', -12);
  for (const k of [-7, 0, 7]) p.set(x + k, y - 1 - Math.round(k * -0.2), '#A8743E');
  p.contornar(CONTORNO_MAPA);
  colarObjeto(cam, p, 0, 0);
  // o remo largado na areia
  for (let k = 0; k < 16; k++) cam.set(x + 12 + k, y + 8 - Math.round(k * 0.3), k > 12 ? '#C8925A' : '#7A4A28');
}
function caldeiraoMapa(cam, x, y) {
  const p = new Camada(MAPA_W, MAPA_H);
  elipse(p, x, y - 5, 12, 8, '#26242C');
  elipse(p, x, y - 11, 12, 4, '#3A3842');
  elipse(p, x, y - 11, 9.5, 2.6, '#3EA83A');
  p.set(x - 7, y - 7, '#4E4C58'); p.set(x - 6, y - 6, '#4E4C58');
  p.contornar('#060408');
  colarObjeto(cam, p, 0, 0);
}
function vitoriaRegia(cam, x, y, r) {
  const p = new Camada(MAPA_W, MAPA_H);
  elipse(p, x, y, r, r * 0.55, '#4E9A3A');
  elipse(p, x - r * 0.2, y - r * 0.1, r * 0.6, r * 0.3, '#6CB050');
  for (let k = 0; k < r; k++) p.apagar(x + k, y);   // o corte da folha
  p.contornar('#1E4A1E');
  cam.colar(p);
}
// a placa do portão com os três seres que a Máquina prendeu: fogo (Mula), caldeirão (Cuca) e boto.
// Fica no alto, presa em dois mastros que saem dos pilares do portão, com os símbolos em dobro
// (cada pixel vira 2×2) para ler de longe
const SELOS = [{ icone: 'fogo', fase: 'fase1' }, { icone: 'caldeirao', fase: 'fase2' }, { icone: 'boto', fase: 'fase3' }];
const TOPO_SELOS = 98, ALTURA_PLACA = 26, PASSO_SELO = 26;   // topo da placa acima do pé do portão; distância entre os símbolos
function placaSelosMapa(cam, xm, y) {
  const p = new Camada(cam.W, cam.H), a = Math.round(xm - MEIO_PORTAO), b = Math.round(xm + MEIO_PORTAO);
  const topo = y - TOPO_SELOS, fundo = topo + ALTURA_PLACA, xa = a - LARG_PILAR - 2, xb = b + LARG_PILAR + 2;
  // mastros: dos capitéis dos pilares até a placa
  for (const x of [a - LARG_PILAR, b + LARG_PILAR - 2]) for (let yy = fundo; yy < y - ALTURA_PILAR; yy++) { p.set(x, yy, '#B6BEC6'); p.set(x + 1, yy, '#7E868E'); p.set(x + 2, yy, '#4A5058'); }
  // painel escuro com moldura de aço (clara em cima e à esquerda), uma casa para cada símbolo e parafusos
  ogRet(p, xa, topo, xb, fundo, (x, yy) => {
    if (yy === topo || x === xa) return '#B6BEC6';
    if (yy === fundo || x === xb) return '#4A5058';
    if (yy === topo + 1 || x === xa + 1 || yy === fundo - 1 || x === xb - 1) return '#7E868E';
    return yy === topo + 2 ? '#3A3F46' : '#2A2E34';
  });
  SELOS.forEach((s, k) => {
    const sx = xm + (k - 1) * PASSO_SELO;
    ogRet(p, sx - 9, topo + 4, sx + 9, topo + 22, (x, yy) => x === sx - 9 || yy === topo + 4 ? '#1A1C20' : x === sx + 9 || yy === topo + 22 ? '#4A5058' : '#202328');
  });
  for (const xx of [xa + 3, xb - 3]) for (const yy of [topo + 3, fundo - 3]) p.set(xx, yy, '#C8CED4');
  cam.colar(p.contornar(CONTORNO_MAPA));
}
// um símbolo da placa: aceso (colorido, com um brilho em volta) ou apagado (cinza, com o risco verde de livre)
function seloMapa(cam, x, y, icone, aceso) {
  const I = ICONES_PLACA[icone], topo = y - TOPO_SELOS, x0 = x - 7, y0 = topo + 13 - I.px.length;
  if (aceso) {
    const brilho = Object.values(I.cores)[0];
    for (let yy = topo + 5; yy <= topo + 21; yy++) for (let xx = x - 8; xx <= x + 8; xx++) {
      const d = Math.hypot(xx + 0.5 - x, (yy + 0.5 - topo - 13) * 1.1);
      if (d > 6 && pontilha(xx, yy, (1 - (d - 6) / 6) * 0.5)) cam.set(xx, yy, escurecer(brilho, 0.55));
    }
    carimbo2(cam, I.px, x0, y0, I.cores);
  } else {
    const cinza = Object.fromEntries(Object.keys(I.cores).map(k => [k, '#5E646C']));
    carimbo2(cam, I.px, x0, y0, cinza);
    carimbo2(cam, ['.....V', '....V.', 'V..V..', '.VV...', '..V...'], x0 + 1, y0 + 3, { V: '#7AE07A' });
  }
}
// magia verde da Cuca: uma fumaça verde grossa tapando o portão, rolando e subindo em tufos, com
// cipó de espinho nas grades e faíscas verdes
const FUMACA_CUCA = { luz: '#B8F0B0', base: '#6CC88A', sombra: '#3E8A5E' };
// cipós com espinhos subindo pelas grades do portão (objeto à parte, atrás do fogo da Mula)
function cipoPortaoMapa(cam, xm, y) {
  const a = Math.round(xm - MEIO_PORTAO), b = Math.round(xm + MEIO_PORTAO);
  const cipo = new Camada(cam.W, cam.H);
  for (const [x0, s] of [[a + 3, 1], [a + 13, 2], [a + 24, 3], [b - 23, 4], [b - 12, 5], [b - 3, 6]]) {
    const alto = ALTURA_PORTAO - 4 - Math.round(hash(s * 3.7) * 12);
    for (let k = 0; k <= alto; k++) {
      const xx = x0 + Math.round(Math.sin(k * 0.32 + s * 2) * 2.5);
      cipo.set(xx, y - k, k % 3 === 0 ? '#4AA05A' : '#2E6A3A'); cipo.set(xx + 1, y - k, '#1E4A28');
      // espinhos e folhinhas
      if (k % 5 === 2) cipo.set(xx + (s % 2 ? 2 : -1), y - k, '#D8E8B0');
      if (k % 9 === 6) cipo.carimbo(['.ll', 'lLl', 'll.'], xx + (k % 2 ? 1 : -3), y - k - 1, { l: '#2E7A3A', L: '#6CC86A' });
    }
  }
  cam.colar(cipo.contornar('#0E2A14'));
}
const FRENTE_FUMACA = 20;   // quanto a frente do arco de fumaça da Cuca passa da cerca (px; atrás da calçada, em y ≈ 354)
function magiaPortaoMapa(cam, xm, yFrente, t) {
  const v = voltaM(t), E = 1.35;   // E: tamanho dos tufos (o portão cresceu)
  // a fumaça faz um arco deitado no chão em volta do portão e do fogo da Mula (sem subir, senão
  // parece a fumaça do fogo): sai da cerca de um lado, passa na frente das chamas e volta para a
  // cerca do outro. O objeto fica na frente do arco (y + FRENTE_FUMACA), para tapar o pé do fogo.
  const cerca = yFrente - FRENTE_FUMACA, RX = 62, RY = FRENTE_FUMACA - 1;
  const noArco = (th, dr = 0) => [xm + (RX + dr) * Math.cos(th), cerca + (RY + dr * 0.45) * Math.sin(th)];
  // o corpo do arco: uma parede de névoa em duas camadas (embaixo, tufos grandes colados; em
  // cima, menores, deixando o alto irregular), respirando e balançando no lugar; de trás para a frente
  const tufos = [];
  for (let k = 0; k < 43; k++) {
    const th = -0.1 + (Math.PI + 0.2) * k / 42, fase = v * TAU + k * 0.9;
    const [x, yy] = noArco(th, Math.sin(fase) * 1.6);
    tufos.push([yy, x, (5.6 + Math.sin(fase * 2) * 0.6) * E, 0.6, k]);
    if (k % 2 === 0) tufos.push([yy - 0.1, x + Math.sin(fase) * 2, (4.2 + hash(k * 1.9) * 1.4 + Math.cos(fase * 2) * 0.5) * E, 2.1 + hash(k * 2.7) * 0.5, k + 50]);
  }
  tufos.sort((p, q) => p[0] - q[0]);
  for (const [yy, x, r, alto, k] of tufos) tufoPx(cam, x + Math.cos(v * TAU + k) * 0.8, yy - r * alto, r, FUMACA_CUCA, k, true);
  // fiapos correndo pelo arco, de uma ponta à outra, nascendo e sumindo
  for (let k = 0; k < 8; k++) {
    const u = (v + k / 8) % 1, th = k % 2 ? Math.PI * u : Math.PI * (1 - u);
    const [x, yy] = noArco(th, 3 * Math.sin(u * TAU + k)), r = Math.sin(u * Math.PI) * 2.8 * E;
    if (r > 0.8) tufoPx(cam, x, yy - 14 * E, r, FUMACA_CUCA, k + 30, true);
  }
  // faíscas verdes pulando baixinho em cima do arco
  for (let i = 0; i < 14; i++) {
    const u = (v * 2 + hash(i * 3.1)) % 1, [xx, yy] = noArco(Math.PI * hash(i * 5.3), 0);
    if (u < 0.8) cam.set(Math.round(xx + Math.sin(u * TAU + i) * 1.5), Math.round(yy - 12 * E - u * 13), u < 0.35 ? '#E8FFE0' : '#5AF07A');
  }
}
// fogo da Mula: uma fileira de chamas na frente do portão, com brasas pulando
function fogoPortaoMapa(cam, xm, y, t) {
  const v = voltaM(t), a = Math.round(xm - MEIO_PORTAO), b = Math.round(xm + MEIO_PORTAO);
  for (let k = 0; k < 8; k++) {
    const x = mix(a - 4, b + 4, k / 7), alt = 11 + (k % 2) * 5 + hash(k * 2.3) * 3;
    noMapa(cam, x, y, (l, X, Y) => chamaPx(l, X, Y, 270, 9, alt, v * TAU * 2 + k * 1.7, { n: 3, vel: 1, semente: k * 5 }));
  }
  for (let i = 0; i < 16; i++) {
    const u = (v * 2 + hash(i * 1.7)) % 1, x = a - 4 + hash(i * 4.3) * (b - a + 8) + Math.sin(u * TAU + i) * 3, yy = y - 6 - u * 28;
    if (u < 0.8) cam.set(x, yy, u < 0.35 ? '#FFD07A' : '#E0602A');
  }
  // chão em brasa embaixo das chamas
  for (let x = a - 7; x <= b + 7; x++) for (let yy = y - 1; yy <= y + 2; yy++) if (pontilha(x, yy, 0.55)) cam.set(x, yy, Math.sin(v * TAU * 2 + x * 0.7) > 0 ? '#C8401A' : '#7A2A12');
}
function ponteMapa(cam) {
  // tábuas atravessadas na direção da trilha, com corrimão nas beiras
  for (let y = 0; y < MAPA_H; y++) for (let x = 0; x < MAPA_W; x++) {
    if (TER[y * MAPA_W + x] !== TRN.PONTE) continue;
    const p = pt(x + 0.5, y + 0.5), r = distPoli(p, TRILHAS.maquina);
    const a = TRILHAS.maquina[r.i], b = TRILHAS.maquina[r.i + 1], dir = unit(sub(b, a));
    const ao = (p.x - a.x) * dir.x + (p.y - a.y) * dir.y;
    const beira = r.d > 6.6;
    cam.set(x, y, beira ? '#4A2A16' : Math.floor(ao) % 4 === 0 ? '#7A4A28' : (ao % 4) < 1.5 ? '#C8925A' : '#A8743E');
  }
}

/* ---------- as criaturas libertadas (os mesmos desenhos das lutas, sem o chip) ---------- */
// desenha um chefe da arena numa camada da arena e cola com a base (pés ou linha d'água) em (x, y)
function chefeNoMapa(cam, x, y, desenhar, X, Y, escala = ESCALA_CRIATURA) {
  const l = nova();
  desenhar(l);
  cam.colar(reduzir(l, escala, X, Y), Math.round(x - X), Math.round(y - Y));
}
// reduz uma camada pela fração f em volta de (ax, ay), sem misturar cores: cada pixel novo
// pega a cor que mais aparece no pedaço que ele cobre (o contorno escuro ganha nos empates)
function reduzir(l, f, ax, ay) {
  const r = new Camada(l.W, l.H), k = 3;
  if (l.x1 < 0) return r;
  const X0 = Math.floor(ax + (l.x0 - ax) * f) - 1, X1 = Math.ceil(ax + (l.x1 + 1 - ax) * f) + 1;
  const Y0 = Math.floor(ay + (l.y0 - ay) * f) - 1, Y1 = Math.ceil(ay + (l.y1 + 1 - ay) * f) + 1;
  for (let Y = Y0; Y <= Y1; Y++) for (let X = X0; X <= X1; X++) {
    const conta = new Map();
    let cheio = 0;
    for (let j = 0; j < k; j++) for (let i = 0; i < k; i++) {
      const sx = Math.floor(ax + (X + (i + 0.5) / k - ax) / f), sy = Math.floor(ay + (Y + (j + 0.5) / k - ay) / f);
      const c = sx >= 0 && sy >= 0 && sx < l.W && sy < l.H ? l.c[sy * l.W + sx] : 0;
      if (!c) continue;
      cheio++;
      conta.set(c, (conta.get(c) || 0) + 1);
    }
    if (cheio * 2 < k * k) continue;
    let melhor = 0, n = -1;
    for (const [c, v] of conta) if (v > n || (v === n && luzCor(CORES_LISTA[c]) < luzCor(CORES_LISTA[melhor]))) { melhor = c; n = v; }
    r.setI(X, Y, melhor);
  }
  return r;
}
// o Saci no mapa: o mesmo desenho do treino, reduzido como as criaturas
// o Saci é pequeno na luta e o Curupira do mapa é cabeçudo: na escala dos chefes ele ficava com
// cara de bebê. Com 0,9 ele fica da altura do Curupira do mapa.
// o Saci do mapa é desenhado no jeito do Curupira do mapa (saciMapaPx, em saci_px.js)
function saciMapa(cam, x, y, t, gorro) {
  cam.colar(saciMapaPx(t, gorro), Math.round(x - SMAPA_ANCORA.x), Math.round(y - SMAPA_ANCORA.y));
}
// o gorro caído no chão, com um brilhinho de vez em quando (para quem passa perto reparar)
function gorroPerdidoMapa(cam, x, y, t) {
  gorroCaidoPx(cam, Math.round(x), Math.round(y));
  const v = voltaM(t);
  // brilho grande em cima da ponta e um menor na boca do gorro, em tempos trocados
  const estrela = (bx, by, r) => {
    cam.set(bx, by, '#FFFFFF');
    for (let k = 1; k <= r; k++) for (const [dx, dy] of [[k, 0], [-k, 0], [0, k], [0, -k]]) cam.set(bx + dx, by + dy, k === r ? '#FFE8A0' : '#FFFFFF');
  };
  if (v > 0.3 && v < 0.9) estrela(x + 4, y - 10, v < 0.45 || v > 0.75 ? 1 : v < 0.55 || v > 0.65 ? 2 : 3);
  if (v < 0.2 || v > 0.95) estrela(x - 8, y - 9, 1);
}
// onde o gorro fica: dá para pisar em volta, longe das trilhas e das entradas, na mata verde de baixo,
// longe da queimada (vermelho perto das brasas não dá para ver), encostado no pé de uma árvore. A mata de baixo é tão fechada que
// sempre tem copa na frente; então o gorro caiu numa clareirinha: as poucas árvores que tapariam ele
// saem (tiraArvoresDoGorro), para dar para ver de longe. Escolhe o lugar onde menos árvores saem.
// Roda antes de marcar os pés das árvores, para as que saem não deixarem parede invisível.
const tapaGorro = (o, x, y) => (o.pe[0] > 0 || o.pe[1] > 0) && !o.mostrar && !/^(placa|poste|cerca|portao|samauma)/.test(o.nome)
  && o.y - y > -2 && o.y - y < 90 && Math.abs(o.x - x) < (o.y - y < 12 ? 6 : 26);
function lugarDoGorro() {
  const arvores = OBJETOS.filter(o => o.transparente && o.nome !== 'samauma');
  const dePe = OBJETOS.filter(o => o.pe[0] > 0 || o.pe[1] > 0);
  // as árvores queimadas (com brasa vermelha, que confunde com o gorro) e as que rebrotam no lugar delas
  const queimadas = OBJETOS.filter(o => /^(arvore_queimada|castanheira_fogo|arvore_rebrota|castanheira_rebrota)/.test(o.nome));
  const distQueimada = (x, y) => Math.min(...queimadas.map(o => Math.hypot(o.x - x, (o.y - y) * 1.3)));
  let melhor = null, nota = -Infinity;
  for (let y = 600; y < MAPA_H - 30; y += 2) for (let x = 700; x < MAPA_W - 60; x += 2) {
    let livre = true;
    for (let dy = -4; dy <= 4 && livre; dy++) for (let dx = -6; dx <= 6 && livre; dx++) {
      const i = (y + dy) * MAPA_W + x + dx;
      if (!ANDAVEL.has(TER[i]) || BLOQ[i]) livre = false;
    }
    if (!livre || ter(x, y) === TRN.QUEIMADO || ter(x, y) === TRN.AREIA) continue;
    // o pé de uma árvore logo atrás (sem pisar no tronco dela)
    if (!arvores.some(o => y - o.y >= 4 && y - o.y <= 9 && Math.abs(o.x - x) <= 8)) continue;
    if (dePe.some(o => Math.abs(o.x - x) < o.pe[0] + 7 && Math.abs(o.y - y) < o.pe[1] + 5 && !tapaGorro(o, x, y))) continue;
    const dTrilha = Math.min(...Object.values(TRILHAS).map(tr => distPoli(pt(x, y), tr).d));
    if (dTrilha < 56 || Object.values(ENTRADAS).some(e => Math.hypot(e.centro.x - x, e.centro.y - y) < 90)) continue;
    const dq = distQueimada(x, y);
    if (dq < 200 || bioma(x, y).mula > 0.1) continue;
    const saem = dePe.filter(o => tapaGorro(o, x, y)).length;
    const n = dTrilha * 0.3 - saem * 20 + hash(x * 0.37 + y * 0.71) * 6;
    if (n > nota) { nota = n; melhor = pt(x, y); }
  }
  return melhor || pt(820, 740);
}
function tiraArvoresDoGorro(g) {
  for (let i = OBJETOS.length - 1; i >= 0; i--) if (tapaGorro(OBJETOS[i], g.x, g.y)) OBJETOS.splice(i, 1);
}
function luzCor(cor) {
  const v = parseInt(cor.slice(1, 7), 16);
  return ((v >> 16) & 255) * 0.3 + ((v >> 8) & 255) * 0.59 + (v & 255) * 0.11;
}
function mulaLivre(cam, x, y, t) {
  const R = mulaBase(t);
  R.X = 240; R.chip = false;
  chefeNoMapa(cam, x, y, l => mulaPx(l, R, t, '#2A201C'), 240, CHAO_PX);
}
function cucaLivre(cam, x, y, t) {
  const R = cucaBase(t);
  R.X = 240; R.chip = false; R.iris = PCU.irisCalma; R.sorriso = true;
  chefeNoMapa(cam, x, y, l => cucaPx(l, R, t, '#2E5A26'), 240, CHAO_PX);
}
function botoLivre(cam, x, y, t) {
  const R = botoBase(t);
  R.X = 240; R.chip = false; R.iris = PBO.irisCalma;
  chefeNoMapa(cam, x, y, l => {
    botoPx(l, R, t);
    // só a parte de fora d'água; embaixo, a sombra rosada no rio escuro
    for (const [px, py] of l.pixels()) if (py > AGUA_Y && l.get(px, py)) { if (py < AGUA_Y + 6 && (px + py) % 2) l.set(px, py, '#5A3A3A'); else l.apagar(px, py); }
  }, 240, AGUA_Y);
  // anéis na água em volta
  const v = voltaM(t);
  for (let k = 0; k < 2; k++) {
    const u = (v + k / 2) % 1, rx = (14 + u * 16) * ESCALA_CRIATURA, ry = rx * 0.32;
    for (let a = 0; a < TAU; a += 0.06) if (pontilha(Math.round(x + Math.cos(a) * rx), Math.round(y + Math.sin(a) * ry), 1 - u)) cam.set(x + Math.cos(a) * rx, y + 1 + Math.sin(a) * ry, PAL_CHAO.negroEspuma);
  }
}

// tronco derrubado no chão, com o corte claro na ponta (perto da fábrica)
function troncoCaidoMapa(cam, x, y, sem) {
  if (pertoDaCerca(x, y, 22)) return;
  const p = new Camada(MAPA_W, MAPA_H), L = 20 + Math.round(hash(sem) * 10), dir = hash(sem + 1) > 0.5 ? 1 : -1;
  for (let i = 0; i <= L; i++) for (let j = -3; j <= 2; j++) p.set(x + dir * (i - L / 2), y + j - Math.round(i * 0.12), j < -1 ? TRONCO_CAST.luz : j > 0 ? TRONCO_CAST.sombra : TRONCO_CAST.base);
  const ponta = pt(x + dir * L / 2, y - Math.round(L * 0.12) - 0.5);
  elipse(p, ponta.x, ponta.y, 2.4, 3.4, '#D6A86E');
  p.set(ponta.x, ponta.y, '#B88A54');
  p.contornar(CONTORNO_MAPA);
  colarObjeto(cam, p, 0, 0);
}
// pilha de toras cortadas, com as pontas viradas para a frente: 3 embaixo, 2 no meio e 1 em cima
function pilhaDeTorasMapa(cam, x, y, sem) {
  const p = new Camada(MAPA_W, MAPA_H), r = 3.2, n = hash(sem) > 0.5 ? 3 : 2;
  const pontas = [];
  for (let fila = 0; fila < n; fila++) for (let j = 0; j < n - fila; j++) pontas.push([x + (j - (n - fila - 1) / 2) * 6.4, y - 3 - fila * 5.4]);
  // o corpo das toras, indo para trás (para cima na tela)
  for (const [cx, cy] of pontas) for (let yy = Math.round(cy - 9); yy <= cy; yy++) for (let xx = Math.round(cx - r); xx <= cx + r; xx++)
    p.set(xx, yy, xx < cx - 1.5 ? TRONCO_CAST.luz : xx > cx + 1.5 ? TRONCO_CAST.sombra : TRONCO_CAST.base);
  // as pontas cortadas: casca escura, madeira clara e os anéis
  for (const [cx, cy] of pontas) {
    elipse(p, cx + 0.5, cy + 0.5, r + 0.6, r + 0.6, TRONCO_CAST.sombra);
    elipse(p, cx + 0.5, cy + 0.5, r - 0.3, r - 0.3, '#D6A86E');
    p.set(Math.round(cx), Math.round(cy), '#B88A54'); p.set(Math.round(cx) + 1, Math.round(cy) - 1, '#B88A54');
  }
  p.contornar(CONTORNO_MAPA);
  sombraChao(cam, x + 2, y + 1, n * 4 + 2, 3);
  colarObjeto(cam, p, 0, 0);
}
// um tronco grande derrubado no meio da trilha da fábrica: casca, galhos quebrados com folha murcha e
// o corte de motosserra na ponta. Devolve a camada (com contorno), do tamanho de cam. É objeto, e não
// chão, porque some: quando o Curupira devolve o gorro, o Saci manda um redemoinho levar o tronco
function troncoNaTrilhaPx(cam, x, y) {
  const p = new Camada(cam.W, cam.H), L = TRONCO_TRILHA_L;
  for (let i = 0; i <= L; i++) {
    const yy = y - Math.round((i - L / 2) * 0.18);
    for (let j = -4; j <= 3; j++) p.set(x + i - L / 2, yy + j, j < -2 ? TRONCO_M.luz : j > 1 ? TRONCO_M.sombra : (i * 3 + j * 5) % 11 === 0 ? TRONCO_M.risco : TRONCO_M.base);
  }
  // galhos quebrados saindo de cima, com umas folhas secas
  for (const [i, alto, inc] of [[10, 7, -1], [24, 9, 1], [31, 5, 1]]) {
    const yy = y - Math.round((i - L / 2) * 0.18) - 4;
    for (let k = 0; k < alto; k++) { p.set(x + i - L / 2 + Math.round(k * 0.5 * inc), yy - k, TRONCO_M.base); p.set(x + i - L / 2 + Math.round(k * 0.5 * inc) + 1, yy - k, TRONCO_M.sombra); }
    const fx = x + i - L / 2 + Math.round(alto * 0.5 * inc), fy = yy - alto;
    for (const [dx, dy, cor] of [[0, -1, '#8A7A3A'], [1, 0, '#6A5A2A'], [-1, 0, '#A08A44'], [1, -2, '#8A7A3A'], [-1, -1, '#6A5A2A']]) p.set(fx + dx, fy + dy, cor);
  }
  // o corte na ponta da direita (a madeira clara, com os anéis)
  const ponta = pt(x + L / 2, y - Math.round(L / 2 * 0.18) - 0.5);
  elipse(p, ponta.x, ponta.y, 2.6, 4.2, '#D6A86E');
  elipse(p, ponta.x, ponta.y, 1.4, 2.4, '#C49058');
  p.set(ponta.x, ponta.y, '#A87848');
  // a ponta da esquerda lascada (onde quebrou)
  for (const [dx, dy] of [[-1, -3], [-2, -1], [-1, 1], [-2, 2]]) p.set(x - L / 2 + dx, y + Math.round(L / 2 * 0.18) + dy, TRONCO_M.luz);
  return p.contornar(CONTORNO_MAPA);
}
// o que fica no chão onde o tronco estava (e continua lá depois que o redemoinho leva ele): lascas
// de casca e a serragem do corte de motosserra, na ponta da direita
function rastroDoTronco(cam, x, y) {
  const L = TRONCO_TRILHA_L;
  for (let k = 0; k < 14; k++) {
    const i = hash(k * 5.1 + 900) * L, lado = hash(k * 2.3 + 900) < 0.5 ? -1 : 1;
    const px = Math.round(x + i - L / 2), py = Math.round(y - (i - L / 2) * 0.18 + lado * (6 + hash(k + 901) * 3));
    cam.set(px, py, k % 3 ? TRONCO_M.sombra : TRONCO_M.base);
  }
  const ponta = pt(x + L / 2, y - Math.round(L / 2 * 0.18));
  for (let k = 0; k < 16; k++) {
    const a = hash(k * 3.7 + 950) * TAU, r = 3 + hash(k * 1.9 + 950) * 6;
    cam.set(Math.round(ponta.x + 2 + Math.cos(a) * r), Math.round(ponta.y + 2 + Math.sin(a) * r * 0.5), k % 2 ? '#D6A86E' : '#C49058');
  }
}
// sombra no chão de um objeto: a cor do chão (MAPA_BASE) embaixo dele, escurecida. (mx, my) é o ponto
// do mapa que fica em (X, Y) na camada do objeto
function sombraDoObjeto(c, X, Y, mx, my, cx, cy, rx, ry) {
  if (rx <= 0.5 || ry <= 0.5) return;
  for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
    const d = Math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry);
    if (d > 1 || (d > 0.8 && !pontilha(x, y, (1 - d) / 0.2))) continue;
    const chao = MAPA_BASE.get(x - X + mx, y - Y + my);
    if (chao) c.set(x, y, escurecer(chao));
  }
}
// o tronco deitado na trilha, com a sombra (objeto 'tronco_trilha')
function troncoNaTrilhaObjeto(c, X, Y) {
  sombraDoObjeto(c, X, Y, TRONCO_TRILHA.x, TRONCO_TRILHA.y, X + 2, Y + 4, TRONCO_TRILHA_L * 0.55, 4);
  c.colar(troncoNaTrilhaPx(c, X, Y));
}
// redemoinho de poeira e folhas do tamanho do mapa, largo para caber o tronco (o do Saci, no
// saci_px.js, é estreito). forca 0..1 é a altura e a largura; parte 'tras' ou 'frente'
function redemoinhoTroncoPx(cam, X, Y, t, forca, parte) {
  if (forca <= 0) return;
  const H = Math.round(62 * forca);
  for (let k = 0; k < H; k++) {
    const y = Y - k, r = (13 + k * 0.3) * mix(0.45, 1, forca), giro = t * 13 + k * 0.21;
    const n = Math.max(8, Math.round(r * 1.5));
    for (let i = 0; i < n; i++) {
      const a = giro + i / n * TAU, frente = Math.sin(a) > 0;
      if ((parte === 'frente') !== frente) continue;
      if (hash(i * 7.3 + k * 1.7 + Math.floor(t * 12)) > 0.72 - k / H * 0.25) continue;
      const x = X + Math.cos(a) * r, yy = y + Math.sin(a) * r * 0.24;
      const cor = hash(i + k * 3.1) > 0.94 ? PSA.folha : frente ? (k % 5 === 0 ? PSA.poeiraL : PSA.poeira) : PSA.poeiraS;
      cam.set(x, yy, cor);
    }
  }
  // três faixas de poeira em espiral, subindo e girando (é o que se lê como redemoinho)
  for (let f = 0; f < 3; f++) for (let k = 0; k < H; k++) {
    const r = (13 + k * 0.3) * mix(0.45, 1, forca), a = t * 13 + f * TAU / 3 + k * 0.13;
    if ((parte === 'frente') !== (Math.sin(a) > 0)) continue;
    const x = X + Math.cos(a) * r, yy = Y - k + Math.sin(a) * r * 0.24;
    cam.set(x, yy, parte === 'frente' ? PSA.poeiraL : PSA.poeiraS);
    cam.set(x, yy + 1, parte === 'frente' ? PSA.poeira : PSA.poeiraS);
  }
  if (parte !== 'frente') return;
  // folhas (verdes e as secas do tronco) voando em volta
  for (let i = 0; i < 9; i++) {
    const a = t * 8 + i * 0.7, k = (i * 13 + t * 46) % H, r = 15 + k * 0.3;
    cam.carimbo(['fF', 'Ff'], Math.round(X + Math.cos(a) * r), Math.round(Y - k + Math.sin(a) * r * 0.24), i % 3 ? { f: PSA.folha, F: PSA.folhaS } : { f: '#A08A44', F: '#6A5A2A' });
  }
  // poeira levantando no chão
  for (let i = -16; i <= 16; i++) if (hash(i * 3.3 + Math.floor(t * 10)) < 0.55 * forca) cam.set(X + i * (1 + forca), Y + 1 - (Math.abs(i) < 6 ? 1 : 0), PSA.poeiraS);
}
// o redemoinho do Saci levando o tronco (objeto 'tronco_some', toca uma vez quando o gorro é
// devolvido; u de 0 a 1). O funil desce em volta do tronco, o tronco treme, sobe girando e some lá
// dentro, e o funil sobe e se desfaz. Em u = 0 é igual ao tronco parado
const QUADROS_TRONCO_SOME = 20, FPS_TRONCO_SOME = 12;
function troncoSomeObjeto(c, X, Y, u, t) {
  const forca = u < 0.3 ? suave(u / 0.3) : u < 0.72 ? 1 : 1 - suave((u - 0.72) / 0.28);
  const sobeFunil = u > 0.72 ? Math.round((u - 0.72) / 0.28 * 34) : 0;
  const sobe = Math.round(suave(clamp((u - 0.22) / 0.4, 0, 1)) * 38);
  // a sombra encolhe enquanto ele sobe
  const s = 1 - sobe / 38;
  sombraDoObjeto(c, X, Y, TRONCO_TRILHA.x, TRONCO_TRILHA.y, X + 2, Y + 4, TRONCO_TRILHA_L * 0.55 * s, 4 * s);
  redemoinhoTroncoPx(c, X, Y - sobeFunil, t, forca, 'tras');
  if (u < 0.64) {
    const l = troncoNaTrilhaPx(c, X, Y);
    // treme antes de sair do chão; depois gira em volta do eixo de pé (encurta e vira do avesso) e
    // fica menor, como se fosse para longe dentro do funil
    const treme = u > 0.08 && u < 0.24 ? (Math.floor(u * 60) % 2 ? 1 : -1) : 0;
    const giro = Math.max(0, u - 0.2) * 30, gx = Math.cos(giro), esc = 1 - 0.45 * clamp((u - 0.36) / 0.28, 0, 1);
    const ex = Math.sign(gx || 1) * Math.max(Math.abs(gx), 0.14) * esc, ey = esc;
    const cy = Y - 3;
    for (let y = l.y0 - 50; y <= l.y1 + 4; y++) for (let x = l.x0 - 4; x <= l.x1 + 4; x++) {
      const sx = Math.round(X + (x - X - treme) / ex), sy = Math.round(cy + (y - cy + sobe) / ey);
      const cor = l.get(sx, sy);
      if (cor) c.set(x, y, cor);
    }
  }
  redemoinhoTroncoPx(c, X, Y - sobeFunil, t, forca, 'frente');
}
// poste de luz da calçada da OGIREP: alto (58 px), de aço claro com a faixa vermelha da empresa,
// pé de concreto e um braço em T com uma luminária de cada lado
const ALTURA_POSTE = 58;
function posteMapa(cam, x, y) {
  const p = new Camada(cam.W, cam.H), H = ALTURA_POSTE;
  ogRet(p, x - 2, y - 3, x + 3, y, (xx, yy) => yy === y - 3 ? OG.concretoL : xx === x - 2 ? OG.concreto : OG.concretoD);
  for (let k = 4; k <= H; k++) {
    const faixa = k >= 24 && k <= 27;
    p.set(x, y - k, faixa ? OG.vermelhoL : '#C8CED4'); p.set(x + 1, y - k, faixa ? OG.vermelho : '#7E868E');
  }
  // braço em T e as duas luminárias acesas viradas para baixo
  for (let k = -8; k <= 9; k++) { p.set(x + k, y - H - 1, '#B6BEC6'); p.set(x + k, y - H, '#5A626A'); }
  for (const lx of [x - 10, x + 6]) p.carimbo(['oooooo', 'oWWWWo', '.LLLL.'], lx, y - H - 2, { o: '#4A5058', W: '#C8CED4', L: '#FFF6C8' });
  cam.colar(p.contornar('#1A1C20'));
}
// quantos desenhos diferentes de cada tipo de árvore (as árvores repetem o desenho)
const VARIANTES_ARV = 10;
// uma árvore no jeito da área que mais puxa ali (bioma); longe = longe o bastante da trilha para
// um tronco caído (que é mais largo que um tronco em pé)
function arvoreDoBioma(cam, x, y, k, longe) {
  const [qual, w] = biomaForte(x, y), r = hash(k * 3.3), sem = 400 + k % VARIANTES_ARV;
  const h = 46 + Math.round(hash(sem * 4.4) * 22), rc = 20 + Math.round(hash(sem * 5.5) * 8), he = 44 + Math.round(hash(sem * 4.4) * 16);
  const verde = hash(k) > 0.5 ? COPA.castanheira : COPA.castanheiraEsc;
  const castanheira = (nome, op, extra = {}) => objeto(nome, x, y, (c, X, Y) => castanheiraMapa(c, X, Y, { sem, h, r: rc, ...op }), {
    pe: [5, 2], sombra: [rc * 1.2, rc * 0.42], transparente: true, chave: ['cast', (op.pal || verde).base, (op.tronco || TRONCO_CAST).base, sem, op.marca ? 1 : 0].join('|'), ...extra });
  const embauba = () => objeto('embauba', x, y, (c, X, Y) => embaubaMapa(c, X, Y, { sem, h: he }), { pe: [3, 1], sombra: [18, 6], transparente: true, chave: 'emb|' + sem });
  const palmeira = (nome, fn, anima, pe, sombra) => objeto(nome, x, y, (c, X, Y, t) => fn(c, X, Y, t, sem), { animado: anima, quadros: 8, pe, sombra, transparente: true, chave: nome + '|' + sem + (anima ? 'a' : '') });
  if (w > 0.15 && r < w) {
    if (qual === 'cuca') {
      // escurece e entorta; perto da floresta dela, com barba-de-velho
      const pal = palMix(verde, COPA.cuca, w);
      if (r < w * 0.6) objeto('arvore_cuca', x, y, (c, X, Y) => arvoreTorta(c, X, Y, sem, pal, w > 0.5, 1.5), { pe: [4, 2], sombra: [20, 7], transparente: true, chave: ['torta', pal.base, w > 0.5 ? 1 : 0, sem].join('|') });
      else castanheira('castanheira', { pal: palMix(verde, COPA.cuca, w * 0.8) });
    } else if (qual === 'mula') {
      // cinza de fumaça enquanto a Mula está presa; verde de novo quando ela é libertada
      castanheira('castanheira_cinza', { pal: palMix(verde, COPA.cinza, w), tronco: palMix(TRONCO_CAST, TRONCO_CINZA, w) }, { mostrar: 'nao_concluiu:fase1' });
      castanheira('castanheira', { pal: verde }, { mostrar: 'concluiu:fase1' });
    } else if (qual === 'maquina') {
      // o desmatamento chegando: tocos, troncos no chão e árvores marcadas para o corte
      if (r < w * 0.35) tocoMapa(cam, x, y, k);
      else if (r < w * 0.55 && longe) troncoCaidoMapa(cam, x, y, k);
      else castanheira('castanheira', { pal: verde, marca: hash(k * 9.1) < 0.6 });
    } else {
      // rio e Boto: buritis, açaís e embaúbas brancas (só algumas balançam)
      const anima = hash(k * 2.2) < 0.25;
      if (r < w * 0.4) palmeira('buriti', buritiMapa, anima, [2, 1], [16, 5]);
      else if (r < w * 0.65) palmeira('acai', acaiMapa, anima, [5, 2], [18, 6]);
      else embauba();
    }
    return;
  }
  const s2 = hash(k * 7.1);
  if (s2 < 0.66) castanheira('castanheira', { pal: verde });
  else if (s2 < 0.88) embauba();
  else palmeira('acai', acaiMapa, hash(k * 2.2) < 0.3, [5, 2], [18, 6]);
}
// uma árvore em qualquer ponto do mapa, conforme o chão: na mata em chamas, castanheiras pegando
// fogo; no chão queimado, árvores peladas com brasa; na floresta da Cuca, árvores tortas e
// castanheiras escuras; na praia, palmeiras; no resto, a árvore do bioma
// t: o terreno que decide a árvore (as de baixo, com o pé fora do mapa, usam o da beira)
function arvoreDoChao(cam, x, y, k, longe, t = ter(x, y)) {
  const v = k % VARIANTES_ARV, r = hash(k * 3.7);
  if (t === TRN.MATA_FOGO) {
    const sem = 100 + v % 6;
    objeto('castanheira_fogo', x, y, (c, X, Y, tt) => castanheiraEmChamas(c, X, Y, tt, sem), { animado: true, quadros: 8, mostrar: 'nao_concluiu:fase1', pe: [5, 2], sombra: [22, 7], transparente: true, chave: 'fogo|' + sem });
    objeto('castanheira_rebrota', x, y, (c, X, Y) => castanheiraRebrotando(c, X, Y, sem), { mostrar: 'concluiu:fase1', pe: [5, 2], transparente: true, chave: 'rebrota|' + sem });
  } else if (t === TRN.QUEIMADO) {
    const sem = 200 + v;
    objeto('arvore_queimada', x, y, (c, X, Y, tt) => arvoreQueimada(c, X, Y, tt, sem, { k: 2.7 }), { animado: true, quadros: 8, mostrar: 'nao_concluiu:fase1', pe: [3, 1], sombra: [14, 5], chave: 'queim|' + sem });
    objeto('arvore_rebrota', x, y, (c, X, Y, tt) => arvoreQueimada(c, X, Y, tt, sem, { brasa: 0, k: 2.7 }), { mostrar: 'concluiu:fase1', pe: [3, 1], chave: 'queimrebrota|' + sem });
  } else if (t === TRN.MATA_CUCA) {
    const sem = 300 + v;
    if (r < 0.62) objeto('arvore_cuca', x, y, (c, X, Y) => arvoreTorta(c, X, Y, sem, COPA.cuca, true, 1.5), { pe: [4, 2], sombra: [20, 7], transparente: true, chave: 'tortacuca|' + sem });
    else objeto('castanheira', x, y, (c, X, Y) => castanheiraMapa(c, X, Y, { sem, h: 50 + v * 2, r: 22 + v % 5, pal: COPA.cuca, tronco: TRONCO_QUEIM }), { pe: [5, 2], sombra: [26, 9], transparente: true, chave: 'castcuca|' + sem });
  } else if (t === TRN.AREIA) {
    if (r < 0.5) objeto('buriti', x, y, (c, X, Y, tt) => buritiMapa(c, X, Y, tt, 500 + v), { animado: v < 3, quadros: 8, pe: [2, 1], sombra: [16, 5], transparente: true, chave: 'buriti|' + (500 + v) + (v < 3 ? 'a' : '') });
  } else if (t === TRN.DEVASTADO || bioma(x, y).maquina > 0.6) {
    // em volta da empresa a mata foi toda derrubada: só tocos e troncos no chão
    if (r < 0.62) tocoMapa(cam, x, y, k);
    else if (r < 0.85 && longe) troncoCaidoMapa(cam, x, y, k);
  } else arvoreDoBioma(cam, x, y, k, longe);
}

/* ---------- montagem ---------- */
const FRASCOS = [[CALDEIRAO.x - 18, CALDEIRAO.y + 2, '#5AF07A'], [CALDEIRAO.x + 17, CALDEIRAO.y - 3, '#A06AF0'], [CALDEIRAO.x + 22, CALDEIRAO.y + 6, '#5AF07A'], [CALDEIRAO.x - 12, CALDEIRAO.y + 10, '#F06AA8']];
let MAPA_BASE = null, ANDA = null, AGUA_PIX = null, BRASAS = null;

// espaço mínimo entre dois troncos (px; em y conta 1,4×): menor = mata mais densa. A floresta da
// Cuca é a mais fechada.
const ESPACO_ARV = 25, ESPACO_ARV_CUCA = 21, ESPACO_ARV_QUEIM = 19;
// até onde, abaixo do mapa, ainda se plantam árvores (px): as mais de baixo só mostram a copa, que
// é a última coisa que se vê na beira (como se a mata continuasse para baixo)
const ALEM_DE_BAIXO = 78;
// o tronco caído atravessado na trilha da Máquina, antes da ponte (dá para dar a volta por ele). Some
// quando o Curupira devolve o gorro ao Saci. O jogo bloqueia o pé do Curupira no polígono enquanto o
// tronco está lá (a máscara andavel.png não conta com ele)
const TRONCO_TRILHA = pt(855, 470), TRONCO_TRILHA_L = 40;
const TRONCO_TRILHA_POLI = [[-22, -1], [22, -9], [22, 1], [-22, 9]].map(([dx, dy]) => [TRONCO_TRILHA.x + dx, TRONCO_TRILHA.y + dy]);

function montarMapa() {
  if (MAPA_BASE) return;
  classificar();
  BLOQ = new Uint8Array(MAPA_W * MAPA_H);
  const cam = new Camada(MAPA_W, MAPA_H);
  pintarChao(cam);
  ponteMapa(cam);
  chamasDaMata();
  arbustosDaBorda(cam);

  // samaúma do Curupira, no meio da clareira, e as placas em volta dela
  objeto('samauma', SAMAUMA.x, SAMAUMA.y, (c, x, y) => samaumaMapa(c, x, y), { pe: [30, 9], sombra: [56, 12], transparente: true, caixa: [440, 270, 220, 238] });   // as peças desenham em camadas de 480×270: a caixa não passa disso (a copa sobe ~234 px, as tábuas da frente descem ~30)
  for (const pl of PLACAS) objeto('placa_' + pl.id, pl.pos.x, pl.pos.y, (c, x, y) => placaDirecaoMapa(c, x, y, pl.dir, pl.icone), { pe: [2, 1], caixa: [60, 40, 30, 32] });
  for (const pl of PLACAS_ENTRADA) objeto('placa_entrada_' + pl.id, pl.pos.x, pl.pos.y, (c, x, y, t) => placaEntradaMapa(c, x, y, pl.icone, t), { animado: true, pe: [12, 2], caixa: [48, 48, 24, 44] });

  // OGIREP: a sede, a cerca, o portão, o trator e os tocos da mata derrubada.
  // A cerca dos lados vai do alto do mapa até a cerca da frente e a sede encosta nela dos dois lados:
  // o pedaço atrás da sede é pintado antes dela e o da frente, depois.
  for (const x of [CERCA.x0, CERCA.x1]) cercaLadoMapa(cam, x, 24, PREDIO.ala.base);
  predioMapa(cam);
  patioOgirepMapa(cam);
  for (const x of [CERCA.x0, CERCA.x1]) {
    cercaLadoMapa(cam, x, PREDIO.ala.base + 1, CERCA.y);
    // a cerca do lado fecha o pátio do alto do mapa até a cerca da frente (sem fresta nas pontas)
    for (let y = 0; y <= CERCA.y; y++) for (let k = -1; k <= 1; k++) BLOQ[y * MAPA_W + x + k] = 1;
  }
  // o pátio atrás da linha da sede não é lugar de andar (as frestas entre a sede e a cerca)
  for (let y = 0; y <= PREDIO.ala.base; y++) for (let x = CERCA.x0; x <= CERCA.x1; x++) BLOQ[y * MAPA_W + x] = 1;
  // torres de holofote nos cantos do pátio
  for (const x of [CERCA.x0 + 18, CERCA.x1 - 18]) objeto('torre_luz', x, CERCA.y - 12, (c, X, Y) => torreDeLuzMapa(c, X, Y), { pe: [4, 2], caixa: [28, ALTURA_TORRE_LUZ + 22, 14, ALTURA_TORRE_LUZ + 18] });
  const meioCerca = Math.round((CERCA.x1 - CERCA.x0) / 2);
  objeto('cerca', CERCA.x0 + meioCerca, CERCA.y, (c, x, y) => cercaMapa(c, x - meioCerca, x + meioCerca, y,
    [[x - meioCerca + CERCA.portao[0] - CERCA.x0, x - meioCerca + CERCA.portao[1] - CERCA.x0]]), { pe: [0, 0], caixa: [meioCerca * 2 + 16, ALTURA_PILAR + 14, meioCerca + 8, ALTURA_PILAR + 10] });
  for (let x = CERCA.x0; x <= CERCA.x1; x++) if (x < CERCA.portao[0] || x > CERCA.portao[1]) for (let y = CERCA.y - 2; y <= CERCA.y; y++) BLOQ[y * MAPA_W + x] = 1;
  const mPortao = Math.round((CERCA.portao[0] + CERCA.portao[1]) / 2);
  objeto('portao_fechado', mPortao, CERCA.y, (c, x, y) => portaoMapa(c, false, x, y), { mostrar: 'trancado', pe: [0, 0], caixa: [MEIO_PORTAO * 2 + 10, ALTURA_PORTAO + 10, MEIO_PORTAO + 5, ALTURA_PORTAO + 6] });
  objeto('portao_aberto', mPortao, CERCA.y - 1, (c, x, y) => portaoMapa(c, true, x, y + 1), { mostrar: 'aberto', pe: [0, 0], caixa: [MEIO_PORTAO * 2 + 16, ALTURA_PORTAO + 32, MEIO_PORTAO + 8, ALTURA_PORTAO + 27] });
  // as três barreiras do portão, uma de cada ser ainda preso pela Máquina: a placa em cima do portão
  // com o símbolo de cada um (aceso enquanto falta libertar, apagado depois), o fogo da Mula na
  // frente do portão e a fumaça verde da Cuca num arco em volta dos dois. A do Boto é a ponte alagada.
  objeto('placa_selos', mPortao, CERCA.y - 1, (c, x, y) => placaSelosMapa(c, x, y + 1), { mostrar: 'trancado', pe: [0, 0], caixa: [MEIO_PORTAO * 2 + 32, TOPO_SELOS + 6, MEIO_PORTAO + 16, TOPO_SELOS + 3] });
  SELOS.forEach((s, k) => {
    for (const aceso of [true, false])
      objeto('selo_' + s.icone + (aceso ? '' : '_apagado'), mPortao + (k - 1) * PASSO_SELO, CERCA.y, (c, x, y) => seloMapa(c, x, y, s.icone, aceso),
        { mostrar: (aceso ? 'barreira:' : 'livre:') + s.fase, pe: [0, 0], caixa: [22, TOPO_SELOS + 4, 11, TOPO_SELOS + 2] });
  });
  objeto('cipo_portao', mPortao, CERCA.y + 1, (c, x, y) => cipoPortaoMapa(c, x, y), { mostrar: 'barreira:fase2', pe: [0, 0], caixa: [MEIO_PORTAO * 2 + 16, ALTURA_PORTAO + 12, MEIO_PORTAO + 8, ALTURA_PORTAO + 8] });
  objeto('magia_portao', mPortao, CERCA.y + FRENTE_FUMACA, (c, x, y, t) => magiaPortaoMapa(c, x, y, t), { animado: true, quadros: 8, mostrar: 'barreira:fase2', pe: [0, 0], caixa: [160, 100, 80, 88] });
  objeto('fogo_portao', mPortao, CERCA.y + 5, (c, x, y, t) => fogoPortaoMapa(c, x, y, t), { animado: true, mostrar: 'barreira:fase1', pe: [0, 0], caixa: [100, 64, 50, 56] });
  tratorMapa(cam, 978, 168);
  for (let k = 0; k < 70; k++) {
    const x = 915 + hash(k * 3.7) * 510, y = 30 + hash(k * 5.1) * 390;
    const t = ter(Math.round(x), Math.round(y));
    if (t !== TRN.DEVASTADO || distPoli(pt(x, y), TRILHAS.maquina).d < 18) continue;
    tocoMapa(cam, Math.round(x), Math.round(y), k);
  }
  // a margem de cá da ponte também foi derrubada: tocos e troncos caídos, fora da trilha
  {
    const postos = [];
    for (let k = 0; k < 600 && postos.length < 16; k++) {
      const x = Math.round(885 + hash(k * 7.3 + 900) * 130), y = Math.round(325 + hash(k * 4.9 + 900) * 112);
      const i = y * MAPA_W + x, caido = postos.filter(q => q[2]).length < 5 && hash(k * 2.1 + 900) < 0.6;
      if (TER[i] !== TRN.DEVASTADO || DEV_F[i] < 0.3 || PROF[i] > -12) continue;
      if (distPoli(pt(x, y), TRILHAS.maquina).d < (caido ? 20 : 15)) continue;
      if (postos.some(([px, py]) => Math.hypot(px - x, (py - y) * 1.4) < 20)) continue;
      let livre = true;
      for (let dy = -6; dy <= 1 && livre; dy++) for (let dx = caido ? -16 : -8; dx <= (caido ? 16 : 8); dx++) if (BLOQ[(y + dy) * MAPA_W + x + dx]) { livre = false; break; }
      if (!livre) continue;
      postos.push([x, y, caido]);
      if (caido) troncoCaidoMapa(cam, x, y, k + 700); else tocoMapa(cam, x, y, k + 700);
    }
  }

  // na beira do mapa em volta da fábrica: pilhas de toras cortadas (no lugar dos arbustos)
  {
    const lugares = [];
    for (let x = 14; x < MAPA_W - 10; x += 30) lugares.push([x, 13]);
    for (let y = 40; y < MAPA_H - 10; y += 26) lugares.push([MAPA_W - 15, y]);
    lugares.forEach(([x0, y0], k) => {
      const x = Math.round(x0 + (hash(k * 3.3 + 70) - 0.5) * 8), y = Math.round(y0 + (hash(k * 4.1 + 70) - 0.5) * 4);
      const i = y * MAPA_W + x;
      if (TER[i] !== TRN.DEVASTADO || DEV_F[i] < 0.4 || BLOQ[i] || pertoDaCerca(x, y, 22)) return;
      if (distPoli(pt(x, y), TRILHAS.maquina).d < 22) return;
      pilhaDeTorasMapa(cam, x, y, k);
    });
  }
  // o tronco em si é objeto (some com o gorro devolvido); no chão ficam só as lascas e a serragem
  rastroDoTronco(cam, TRONCO_TRILHA.x, TRONCO_TRILHA.y);
  objeto('tronco_trilha', TRONCO_TRILHA.x, TRONCO_TRILHA.y, (c, X, Y) => troncoNaTrilhaObjeto(c, X, Y), { mostrar: 'tronco_na_trilha', pe: [0, 0], caixa: [64, 40, 32, 26] });
  objeto('tronco_some', TRONCO_TRILHA.x, TRONCO_TRILHA.y, (c, X, Y, t) => {
    const k = Math.round(t * QUADROS_TRONCO_SOME / LACO_MAPA);
    troncoSomeObjeto(c, X, Y, k / (QUADROS_TRONCO_SOME - 1), k / FPS_TRONCO_SOME);
  }, { animado: true, quadros: QUADROS_TRONCO_SOME, mostrar: 'redemoinho_tronco', pe: [0, 0], caixa: [100, 124, 50, 108] });
  // a calçada da fábrica tem postes de luz, um de cada lado, alternando
  {
    const L = COMPR_TRILHA.maquina[COMPR_TRILHA.maquina.length - 1];
    let lado = 1;
    for (let s = U_PONTE_FIM * L + 14; s < L; s += 40) {
      const { p, dir } = pontoDaTrilha('maquina', s / L), q = pt(Math.round(p.x - dir.y * 12 * lado), Math.round(p.y + dir.x * 12 * lado));
      lado = -lado;
      const tq = ter(q.x, q.y);
      // nenhum poste na frente do portão (atrapalha ver as barreiras) nem colado na cerca (tapa a cerca)
      if ((tq !== TRN.GRAMA && tq !== TRN.DEVASTADO) || Math.hypot(q.x - PORTAO.aviso.x, q.y - CERCA.y) < 64) continue;
      if (q.y < CERCA.y + 18 && q.x > CERCA.x0 - 24 && q.x < CERCA.x1 + 24) continue;
      objeto('poste', q.x, q.y, (c, X, Y) => posteMapa(c, X, Y), { pe: [2, 1], caixa: [32, ALTURA_POSTE + 8, 16, ALTURA_POSTE + 5] });
    }
  }

  // Mula: castanheiras grandes pegando fogo dos dois lados da trilha (o arco da entrada).
  // Depois que a Mula é libertada, o fogo apaga e elas rebrotam.
  for (const [x, y, s] of [[268, 654, 1], [338, 766, 2], [222, 640, 3], [258, 768, 4]]) {
    objeto('castanheira_fogo', x, y, (c, X, Y, t) => castanheiraEmChamas(c, X, Y, t, s), { animado: true, mostrar: 'nao_concluiu:fase1', pe: [5, 2], sombra: [22, 7], transparente: true });
    objeto('castanheira_rebrota', x, y, (c, X, Y) => castanheiraRebrotando(c, X, Y, s), { mostrar: 'concluiu:fase1', pe: [5, 2], transparente: true });
  }

  // Cuca: caldeirão e frascos no fundo da floresta dela, numa clareirinha
  caldeiraoMapa(cam, CALDEIRAO.x, CALDEIRAO.y);
  bloquearElipse(CALDEIRAO.x, CALDEIRAO.y - 2, 12, 5);
  FRASCOS.forEach(([x, y, cor]) => cam.carimbo(['.k.', '.k.', 'GLG', 'GGG', '.G.'], x - 1, y - 4, { k: '#6E5A44', G: cor, L: tingir(cor, '#FFFFFF', 0.5) }));

  // Boto: canoa na praia, vitórias-régias no remanso do Negro e buritis na beira
  canoaMapa(cam, 1120, 552);
  for (const [x, y, r] of [[1104, 512, 7], [1080, 470, 9], [1150, 506, 6], [1120, 690, 8], [1096, 712, 6]]) if (ter(x, y) === TRN.AGUA && AGUA_COR[y * MAPA_W + x] === 0) vitoriaRegia(cam, x, y, r);
  for (const [x, y, s] of [[1000, 690, 1], [1030, 594, 2], [968, 610, 3], [1012, 740, 4], [1080, 580, 5], [1180, 760, 6]]) {
    if (ter(x, y) !== TRN.AREIA && ter(x, y) !== TRN.GRAMA) continue;
    objeto('buriti', x, y, (c, X, Y, t) => buritiMapa(c, X, Y, t, s), { animado: true, pe: [2, 1], sombra: [16, 5], transparente: true });
  }

  // pedras na beira do rio
  for (const [x, y, w] of [[810, 180, 7], [894, 240, 6], [960, 450, 8], [795, 60, 6], [1250, 470, 6]]) if (ANDAVEL.has(ter(x, y))) pedraMapa(cam, x, y, w);

  // árvores soltas nos campos: castanheiras, embaúbas e touceiras de açaí; queimadas perto do fogo
  // fino: árvore queimada, só galho, sem copa: pode ficar bem mais perto das entradas e da Mula.
  // Em volta do caldeirão a mata fica fechada (ele tem que ser achado lá dentro)
  const longeDeTudo = (x, y, d, fino = false) => Object.values(TRILHAS).every(tr => distPoli(pt(x, y), tr).d > d)
    && Object.entries(ENTRADAS).every(([id, e]) => {
      const [dc, dv, dcopa] = id === 'cuca' ? [30, 22, 34] : fino ? [30, 22, 0] : [64, 40, 72];
      // a copa fica uns 50 px acima do tronco: também não pode tapar as entradas
      return Math.hypot(e.centro.x - x, e.centro.y - y) > dc && Math.hypot(e.volta.x - x, e.volta.y - y) > dv && Math.hypot(e.centro.x - x, e.centro.y - (y - 50)) > dcopa;
    })
    // a copa não tampa o caldeirão: fica uma janelinha na mata, só do tamanho dele e da luz
    && Math.hypot(CALDEIRAO.x - x, CALDEIRAO.y - (y - 50)) > 48
    && Object.entries(CRIATURAS).every(([id, e]) => Math.hypot(e.base.x - x, e.base.y - y) > (id === 'cuca' ? 40 : fino ? 30 : 60))
    && Math.hypot(x - CALDEIRAO.x, y - CALDEIRAO.y) > 30
    && Math.hypot(x - TRONCO_TRILHA.x, (y - TRONCO_TRILHA.y) * 1.3) > 34
    // nem a copa (uns 45 px acima do tronco) por cima da clareira e das placas
    && naClareira(x, y) > 1.12 && naClareira(x, y - 45) > 1.3 && naClareira(x, y - 55) > 1.4 && PLACAS.every(pl => Math.hypot(pl.pos.x - x, pl.pos.y - y) > 18 && Math.hypot(pl.pos.x - x, pl.pos.y - 12 - (y - 50)) > 50)
    // as placas de entrada das arenas também ficam à vista (nem tronco do lado, nem copa por cima)
    && PLACAS_ENTRADA.every(pl => Math.hypot(pl.pos.x - x, pl.pos.y - y) > 20 && Math.hypot(pl.pos.x - x, pl.pos.y - 18 - (y - 50)) > (fino ? 0 : 50));
  // pontos da copa (em relação ao pé) para ver se ela tampa a trilha
  const COPA_PONTOS = [], GALHOS_PONTOS = [];
  for (const dy of [30, 46, 62, 78, 94]) for (const dx of [-36, -18, 0, 18, 36]) if (Math.abs(dx) < 30 || (dy > 40 && dy < 90)) COPA_PONTOS.push([dx, dy]);
  for (const dy of [30, 50, 70, 90]) for (const dx of [-18, 0, 18]) GALHOS_PONTOS.push([dx, dy]);
  // e o próprio tronco, que sobe por cima da trilha se a árvore estiver logo abaixo dela
  for (const dy of [8, 16, 24]) { COPA_PONTOS.push([0, dy]); GALHOS_PONTOS.push([0, dy]); }
  // árvores no mapa todo: numa grade fina, cada ponto vira árvore se ficar longe o bastante das
  // outras (as mais perto de uma trilha podem pôr a copa por cima dela)
  const perto = new Map(), celula = 32, chaveCel = (cx, cy) => cx * 1000 + cy;
  const temVizinha = (x, y, d) => {
    const cx = Math.floor(x / celula), cy = Math.floor(y / celula);
    for (let i = cx - 1; i <= cx + 1; i++) for (let j = cy - 1; j <= cy + 1; j++)
      for (const [px, py] of perto.get(chaveCel(i, j)) || []) if (Math.hypot(px - x, (py - y) * 1.4) < d) return true;
    return false;
  };
  let k = 0;
  // Embaixo a mata continua para fora do mapa: mais fileiras com o pé abaixo da beira, das quais só
  // aparece a copa (senão a beira de baixo fica vazia). O
  // terreno delas é o da beira (ya), para não pôr árvore em cima do rio.
  for (let gy = 6; gy < MAPA_H + ALEM_DE_BAIXO; gy += 11) for (let gx = 6; gx < MAPA_W; gx += 13) {
    k++;
    const x = Math.round(gx + (hash(k * 1.3 + 50) - 0.5) * 12), y = Math.round(gy + (hash(k * 2.9 + 50) - 0.5) * 10);
    if (x < 6 || y < 8 || x > MAPA_W - 7 || y > MAPA_H + ALEM_DE_BAIXO) continue;
    const ya = Math.min(y, MAPA_H - 6), i = ya * MAPA_W + x;
    let t = ter(x, ya);
    // a mata da beira perto do fogo também queimou: árvores peladas, como na queimada
    if (t === TRN.MATA && bioma(x, ya).mula > 0.45) t = TRN.QUEIMADO;
    if (t === TRN.AGUA || t === TRN.PONTE || t === TRN.TRILHA || t === TRN.CLAREIRA || t === TRN.PATIO || (y === ya && BLOQ[i])) continue;
    if (Math.min(x, y, MAPA_W - 1 - x) < 18) continue;   // a beira de cima e as dos lados são dos arbustos
    if (PROF[i] > (t === TRN.AREIA ? -10 : -16)) continue;
    const fino = t === TRN.QUEIMADO;
    if (!longeDeTudo(x, y, 12, fino)) continue;
    // as copas não tampam a trilha, só em uns poucos trechos (onde o ruído passa de 0,8)
    if (ruido(x, y, 60, 33) < 0.9 && (fino ? GALHOS_PONTOS : COPA_PONTOS).some(([dx, dy]) => Object.values(TRILHAS).some(tr => distPoli(pt(x + dx, y - dy), tr).d < 9))) continue;
    if (temVizinha(x, y, t === TRN.MATA_CUCA ? ESPACO_ARV_CUCA : t === TRN.AREIA ? 40 : fino ? ESPACO_ARV_QUEIM : ESPACO_ARV)) continue;
    const cel = chaveCel(Math.floor(x / celula), Math.floor(y / celula));
    if (!perto.has(cel)) perto.set(cel, []);
    perto.get(cel).push([x, y]);
    arvoreDoChao(cam, x, y, k, longeDeTudo(x, y, 22), t);
  }

  // bandeiras: aparecem depois de libertar cada ser
  for (const [id, prog, dx, dy] of [['mula', 'fase1', 26, -26], ['cuca', 'fase2', 32, 10], ['boto', 'fase3', -10, -24], ['maquina', 'boss', 44, -6]]) {
    const v = ENTRADAS[id].volta;
    objeto('bandeira_' + id, v.x + dx, v.y + dy, (c, x, y, t) => bandeiraMapa(c, x, y, t), { animado: true, mostrar: 'concluiu:' + prog, pe: [1, 1] });
  }

  // as criaturas libertadas, cada uma na sua área (não bloqueiam: aparecem só depois da luta)
  objeto('mula_livre', CRIATURAS.mula.base.x, CRIATURAS.mula.base.y, (c, x, y, t) => mulaLivre(c, x, y, t), { animado: true, mostrar: 'concluiu:fase1', pe: [0, 0], caixa: [200, 140, 100, 128] });
  objeto('cuca_livre', CRIATURAS.cuca.base.x, CRIATURAS.cuca.base.y, (c, x, y, t) => cucaLivre(c, x, y, t), { animado: true, mostrar: 'concluiu:fase2', pe: [0, 0], caixa: [180, 160, 90, 150] });
  objeto('boto_livre', CRIATURAS.boto.base.x, CRIATURAS.boto.base.y, (c, x, y, t) => botoLivre(c, x, y, t), { animado: true, mostrar: 'concluiu:fase3', pe: [0, 0], caixa: [180, 130, 90, 110] });
  // o Saci (sem o gorro até o Curupira achar; não some, então bloqueia um pezinho)
  objeto('saci', SACI.base.x, SACI.base.y, (c, x, y, t) => saciMapa(c, x, y, t, false), { animado: true, mostrar: 'saci_sem_gorro', pe: [4, 2], caixa: [80, 70, 40, 62] });
  objeto('saci_gorro', SACI.base.x, SACI.base.y, (c, x, y, t) => saciMapa(c, x, y, t, true), { animado: true, mostrar: 'saci_com_gorro', pe: [4, 2], caixa: [80, 70, 40, 62] });

  // o gorro do Saci, caído numa clareirinha no pé de uma árvore, longe das trilhas
  GORRO_MAPA = lugarDoGorro();
  tiraArvoresDoGorro(GORRO_MAPA);
  objeto('gorro_perdido', GORRO_MAPA.x, GORRO_MAPA.y, (c, x, y, t) => gorroPerdidoMapa(c, x, y, t), { animado: true, quadros: 8, mostrar: 'gorro_no_chao', pe: [0, 0], caixa: [30, 24, 15, 16] });

  // sombras no chão e pés dos objetos (bloqueiam só o tronco)
  for (const o of OBJETOS) {
    if (o.sombra) sombraChao(cam, o.x + 2, o.y + 1, o.sombra[0], o.sombra[1]);
    if (o.pe[0] > 0) bloquearElipse(o.x, o.y, o.pe[0], o.pe[1]);
  }

  // onde dá para andar
  ANDA = new Uint8Array(MAPA_W * MAPA_H);
  for (let y = 4; y < MAPA_H - 4; y++) for (let x = 4; x < MAPA_W - 4; x++) {
    const i = y * MAPA_W + x;
    ANDA[i] = ANDAVEL.has(TER[i]) && !BLOQ[i] ? 1 : 0;
  }
  // a ponte passa por cima de tudo
  for (let i = 0; i < ANDA.length; i++) if (TER[i] === TRN.PONTE) ANDA[i] = 1;


  // listas para animar
  AGUA_PIX = [];
  for (let i = 0; i < TER.length; i++) if (TER[i] === TRN.AGUA) AGUA_PIX.push(i);
  BRASAS = [];
  for (let k2 = 0; k2 < 600; k2++) {
    const x = Math.round(hash(k2 * 9.1) * 570), y = Math.round(450 + hash(k2 * 4.3) * 360);
    if (ter(x, y) === TRN.QUEIMADO) BRASAS.push([x, y, hash(k2)]);
  }
  MAPA_BASE = cam;
  camadasDoProgresso();
}

/* ---------- camadas que mudam com o progresso (objetos com z e "mostrar") ---------- */
function camadasDoProgresso() {
  // Mula: o fogo da mata e as brasas no chão queimado (somem quando ela é libertada)
  {
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
    for (const ch of CHAMAS_MATA) { x0 = Math.min(x0, ch.x - 20); x1 = Math.max(x1, ch.x + 20); y0 = Math.min(y0, ch.y - 30); y1 = Math.max(y1, ch.y + 6); }
    sobreposicao('fogo_mata', Math.max(0, x0), y0, Math.min(MAPA_W, x1), Math.min(MAPA_H, y1), (c, t, ox, oy) => {
      const v = voltaM(t);
      for (const ch of CHAMAS_MATA) noMapa(c, ch.x - ox, ch.y - oy, (l, x, y) => chamaPx(l, x, y, 270, ch.larg, ch.alt, v * TAU * 2 + ch.sem, { n: 4, vel: 1, semente: ch.sem }));
    }, { animado: true, z: -9, mostrar: 'nao_concluiu:fase1' });
    sobreposicao('brasas', 0, 450, 572, MAPA_H, (c, t, ox, oy) => {
      const v = voltaM(t);
      for (const [x, y, f] of BRASAS) { const s = Math.sin((v * 2 + f) * TAU); if (s > 0.2) c.set(x - ox, y - oy, s > 0.8 ? '#FFB04A' : '#C8501A'); }
    }, { animado: true, quadros: 8, z: -9, mostrar: 'nao_concluiu:fase1' });
    // fumaça e brasas subindo, por cima de tudo
    sobreposicao('fumaca_mata', 0, 460, 420, MAPA_H, (c, t, ox, oy) => {
      const v = voltaM(t);
      for (const [x, y, s] of [[60, 645, 1], [165, 705, 2], [90, 757, 3], [240, 772, 4], [30, 720, 5]]) for (let k = 0; k < 3; k++) {
        const u = (v + k / 3 + hash(s) * 0.3) % 1;
        if (u < 0.85) tufoPx(c, x - ox + Math.sin(u * 3 + s) * 6 + u * 15, y - oy - u * 69, (3 + u * 10) * (u > 0.6 ? 1 - (u - 0.6) * 1.6 : 1), { luz: '#7A6A62', base: '#5E504A', sombra: '#4A3E3A' }, s + k, true);
      }
      for (let i = 0; i < 34; i++) {
        const u = (v + hash(i * 5)) % 1, x = hash(i) * 390 + Math.sin(u * TAU + i) * 7, y = 790 - hash(i * 3) * 180 - u * 105;
        if (u < 0.85) c.set(x - ox, y - oy, u < 0.5 && i % 3 === 0 ? '#FFB04A' : '#E0602A');
      }
    }, { animado: true, quadros: 8, z: 9, mostrar: 'nao_concluiu:fase1' });
    // depois: brotos verdes no chão queimado
    sobreposicao('brotos', 0, 450, 572, MAPA_H, (c, t, ox, oy) => {
      for (let k2 = 0; k2 < 900; k2++) {
        const x = Math.round(hash(k2 * 2.7 + 1) * 570), y = Math.round(452 + hash(k2 * 6.1 + 2) * 356);
        if (ter(x, y) !== TRN.QUEIMADO || BLOQ[y * MAPA_W + x]) continue;
        const cor = hash(k2) > 0.5 ? COPA.broto.base : COPA.broto.luz;
        c.set(x - ox, y - oy, cor);
        if (hash(k2 * 1.3) > 0.4) { c.set(x - ox - 1, y - oy - 1, cor); c.set(x - ox + 1, y - oy - 1, COPA.broto.sombra); }
      }
    }, { z: -9, mostrar: 'concluiu:fase1' });
  }
  // Cuca: a luz verde do caldeirão pulsando (tinge o chão), a névoa com vaga-lumes e a névoa verde
  // que vai engrossando na trilha dela
  {
    const R = 52;
    sobreposicao('luz_caldeirao', CALDEIRAO.x - R, CALDEIRAO.y - R, CALDEIRAO.x + R, CALDEIRAO.y + R, (c, t, ox, oy) => {
      const v = voltaM(t), pulso = 0.8 + 0.2 * Math.sin(v * TAU * 2);
      for (let y = CALDEIRAO.y - R; y < CALDEIRAO.y + R; y++) for (let x = CALDEIRAO.x - R; x < CALDEIRAO.x + R; x++) {
        const d = Math.hypot((x - CALDEIRAO.x) * 0.9, y - CALDEIRAO.y) / R;
        if (d >= 1) continue;
        const cor = MAPA_BASE.get(x, y);
        if (cor && pontilha(x, y, (1 - d) * pulso * 1.3)) c.set(x - ox, y - oy, tingir(cor, '#5AF07A', 0.55 * (1 - d) + 0.12));
      }
      for (let i = 0; i < 4; i++) {
        const u = (v * 2 + i / 4) % 1, x = CALDEIRAO.x - 7 + hash(i) * 14, y = CALDEIRAO.y - 13 - u * 10;
        if (u < 0.8) c.disco(x - ox, y - oy, 1 + u * 1.2, '#8AFA8A'); else c.set(x - ox, y - oy, '#C8FFC8');
      }
      FRASCOS.forEach(([x, y, cor], i) => {
        if (Math.sin((v * 2 + i / FRASCOS.length) * TAU) > 0.3) for (const [dx, dy] of [[-2, -2], [2, -2], [0, -5], [-3, 0], [3, 0]]) c.set(x + dx - ox, y + dy - oy, tingir(cor, '#FFFFFF', 0.4));
      });
    }, { animado: true, z: -9, mostrar: 'nao_concluiu:fase2' });
    sobreposicao('nevoa', 0, 0, 600, 450, (c, t, ox, oy) => {
      const v = voltaM(t);
      for (let i = 0; i < 20; i++) {
        const cx = 30 + hash(i * 2.3) * 500 + Math.sin(v * TAU + i) * 7, cy = 30 + hash(i * 4.1) * 360 + Math.cos(v * TAU + i * 1.7) * 3;
        const rx = 51 + hash(i * 6.1) * 45, ry = rx * 0.32 * (1 + 0.08 * Math.sin(v * TAU * 2 + i));
        for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
          const d = Math.hypot((x - cx) / rx, (y - cy) / ry) + (ruido(x, y, 13, i) - 0.5) * 0.5;
          if (d >= 1 || x < 0 || y < 0) continue;
          // a névoa não cobre a beira onde se entra
          if (ter(x, y) !== TRN.MATA_CUCA || Math.hypot(x - ENTRADAS.cuca.centro.x, y - ENTRADAS.cuca.centro.y) < 64) continue;
          if (pontilha(x, y, (1 - d) * 0.45)) c.set(x - ox, y - oy, d < 0.3 ? '#8AA4A0' : '#5E7C80');
        }
      }
      for (let i = 0; i < 16; i++) {
        const x = hash(i * 3.3) * 450 + 15, y = hash(i * 7.7) * 330 + 15 + Math.sin(v * TAU + i) * 6, on = Math.sin(v * TAU * 2 + i * 1.9);
        if (on > 0.2 && ter(Math.round(x), Math.round(y)) === TRN.MATA_CUCA) { c.set(x - ox, y - oy, '#C8FF9A'); if (on > 0.8) for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) c.set(x + dx - ox, y + dy - oy, '#4AC85A'); }
      }
    }, { animado: true, quadros: 8, z: 9, mostrar: 'nao_concluiu:fase2' });
    // névoa verde rente ao chão na trilha da Cuca: rala na saída da samaúma, grossa na beira da
    // floresta. Gira devagar (o deslocamento dá a volta num círculo, para o laço fechar)
    const iCuca = NOMES_TRILHA.indexOf('cuca');
    sobreposicao('nevoa_trilha', 380, 280, 640, 500, (c, t, ox, oy) => {
      const v = voltaM(t), dx = Math.cos(v * TAU) * 9, dy = Math.sin(v * TAU) * 4;
      for (let y = 280; y < 500; y++) for (let x = 380; x < 640; x++) {
        const i = y * MAPA_W + x;
        if (TRILHA_ID[i] !== iCuca || TRILHA_D[i] > 15) continue;
        const w = clamp((TRILHA_U[i] - 0.3) / 0.55, 0, 1) * clamp((15 - TRILHA_D[i]) / 6, 0, 1);
        const m = ruido(x + dx, y + dy, 14, 71) * 0.7 + ruido(x - dx * 0.6, y + dy * 0.8, 7, 72) * 0.3;
        const f = (m - 0.3) * 2.2 * w;
        if (f > 0 && pontilha(x, y, f)) c.set(x - ox, y - oy, f > 0.55 ? '#A8E0B4' : f > 0.3 ? '#6CC08A' : '#3E8A5E');
      }
    }, { animado: true, quadros: 8, z: -8, mostrar: 'nao_concluiu:fase2' });
  }
  // Boto: ainda possuído, nada na linha das duas águas (só a barbatana, com um brilho vermelho)
  {
    const c0 = pt(1282, 540);
    sobreposicao('boto_possuido', c0.x - 40, c0.y - 24, c0.x + 40, c0.y + 24, (c, t, ox, oy) => {
      const a = voltaM(t) * TAU, p = pt(c0.x + Math.cos(a) * 26 - ox, c0.y + Math.sin(a) * 11 - oy);
      for (let k = 1; k < 8; k++) { const b = pt(p.x - Math.cos(a + Math.PI / 2) * k * 2, p.y - Math.sin(a + Math.PI / 2) * k); c.set(b.x + k * 0.6, b.y + 1, PAL_CHAO.negroEspuma); c.set(b.x - k * 0.6, b.y + 1, PAL_CHAO.negroEspuma); }
      c.carimbo(['..o..', '.oPo.', 'oPPLo', 'oPPPL'], Math.round(p.x) - 2, Math.round(p.y) - 3, { o: '#6A2A40', P: '#E88AB0', L: '#FFC0D8' });
      if (Math.sin(a * 3) > 0.6) c.set(p.x, p.y - 5, '#FF2A1A');
    }, { animado: true, z: -9, mostrar: 'nao_concluiu:fase3' });
  }
  // Boto: o rio Negro subiu e passa por cima da ponte (some quando o Boto é libertado). Sobram de
  // fora d'água os postes do corrimão, com espuma do lado de onde a água vem, e a cheia molha um
  // pedaço da trilha nas duas pontas.
  {
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
    for (let i = 0; i < TER.length; i++) if (TER[i] === TRN.PONTE) { const x = i % MAPA_W, y = (i - x) / MAPA_W; x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); }
    x0 -= 10; y0 -= 10; x1 += 10; y1 += 10;
    const CORR = unit(pt(0.61, 0.79));   // a correnteza ali desce para a direita
    sobreposicao('ponte_alagada', x0, y0, x1 + 1, y1 + 1, (c, t, ox, oy) => {
      const v = voltaM(t), postes = [];
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
        const i = y * MAPA_W + x, tt = TER[i];
        const p = pt(x + 0.5, y + 0.5), r = distPoli(p, TRILHAS.maquina);
        const s = x * CORR.x + y * CORR.y, q = -x * CORR.y + y * CORR.x;   // ao longo e através da correnteza
        if (tt === TRN.PONTE) {
          const A = TRILHAS.maquina[r.i], B = TRILHAS.maquina[r.i + 1], dir = unit(sub(B, A)), ao = (p.x - A.x) * dir.x + (p.y - A.y) * dir.y;
          // água barrenta da cheia por cima das tábuas (as frestas aparecem de leve)
          let cor = Math.floor(ao) % 4 === 0 && pontilha(x, y, 0.5) ? '#3A2A1C' : '#4A3828';
          // ondas atravessando a ponte no rumo da correnteza
          const k = Math.sin(s * 0.5 - v * TAU * 4 + Math.sin(q * 0.35) * 1.2);
          if (k > 0.8) cor = PAL_CHAO.negroEspuma; else if (k > 0.5) cor = '#7A6A58';
          // o corrimão: uma linha pontilhada logo acima da água, com postes de 6 em 6
          if (r.d > 6.2) { cor = pontilha(x, y, 0.6) ? '#6A4024' : cor; if (Math.round(ao) % 6 === 0) postes.push(pt(x, y)); }
          c.set(x - ox, y - oy, cor);
        } else if ((tt === TRN.TRILHA || tt === TRN.GRAMA) && r.d < 9 && ehAgua(x + 3, y) + ehAgua(x - 3, y) + ehAgua(x, y + 3) + ehAgua(x, y - 3) > 0) {
          // a cheia passando da beira: poça na trilha que vai e volta
          const f = 0.55 + 0.25 * Math.sin(v * TAU * 2 + s * 0.3);
          if (pontilha(x, y, f)) c.set(x - ox, y - oy, Math.sin(s * 0.8 - v * TAU * 2) > 0.6 ? PAL_CHAO.negroL : PAL_CHAO.negro[2]);
        }
      }
      // espuma na beira de onde a água vem, batendo e voltando
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
        if (TER[y * MAPA_W + x] !== TRN.PONTE || ter(x - Math.round(CORR.x * 2), y - Math.round(CORR.y * 2)) === TRN.PONTE) continue;
        if (Math.sin(v * TAU * 4 + (x + y) * 0.5) > -0.2) c.set(x - ox, y - oy, PAL_CHAO.negroEspuma);
      }
      // postes do corrimão para fora d'água, cada um com espuma do lado da correnteza
      // a água que passa por cima cai do outro lado: espuma revolta na beira de baixo
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
        if (!ehAgua(x, y) || TER[y * MAPA_W + x] === TRN.PONTE || ter(x - Math.round(CORR.x * 2), y - Math.round(CORR.y * 2)) !== TRN.PONTE) continue;
        for (let k = 0; k < 4; k++) if (Math.sin(v * TAU * 4 - k * 1.3 + (x - y) * 0.6) > 0.2 && pontilha(x, y, 1 - k * 0.25)) c.set(x + Math.round(CORR.x * k) - ox, y + Math.round(CORR.y * k) - oy, k < 2 ? PAL_CHAO.negroEspuma : PAL_CHAO.negroL);
      }
      for (const p of postes) {
        c.set(p.x - ox, p.y - 3 - oy, '#A8743E'); c.set(p.x - ox, p.y - 2 - oy, '#7A4A28'); c.set(p.x - ox, p.y - 1 - oy, '#4A2A16'); c.set(p.x - ox, p.y - oy, '#4A2A16');
        const e = Math.sin(v * TAU * 4 + p.x) > 0;
        c.set(p.x - Math.round(CORR.x) - ox, p.y - Math.round(CORR.y) - oy, PAL_CHAO.negroEspuma);
        if (e) c.set(p.x - Math.round(CORR.x * 2) - ox, p.y - oy, PAL_CHAO.negroEspuma);
      }
    }, { animado: true, quadros: 8, z: -8, mostrar: 'barreira:fase3' });
  }
  // OGIREP: fumaça das chaminés, por cima de tudo
  PREDIO.chamines.forEach(([cx, w, topo], n) => {
    const cy = topo - 2, e = w / 14;
    sobreposicao('fumaca_chamine', cx - 24, cy - 76, cx + 56, cy + 14, (c, t, ox, oy) => {
      const v = voltaM(t);
      for (let i = 0; i < 4; i++) {
        const u = (v + i / 4 + n * 0.37) % 1;
        noMapa(c, cx + u * 26 - ox, cy - u * 50 - oy, (l, x, y) => fumacaPx(l, x, y, (4 + u * 9) * e, { claro: '#B8B4B0', medio: '#9A9690', contorno: '#6E6A66' }));
      }
    }, { animado: true, z: 9 });
  });
}

/* um quadro do fundo: a água correndo, a linha das duas águas ondulando e a luz da antena */
function mapaQuadro(t) {
  montarMapa();
  const v = voltaM(t), cam = new Camada(MAPA_W, MAPA_H);
  cam.colar(MAPA_BASE);
  for (const i of AGUA_PIX) {
    const x = i % MAPA_W, y = (i - x) / MAPA_W, h = hash(x * 0.37 + y * 1.71), u = RIO_U[i];
    let cor = AGUA_COR[i];
    // a linha onde as duas águas se encontram: quase reta, com uma ondinha leve descendo o rio
    if (!Number.isNaN(LADO[i]) && Math.abs(LADO[i]) < 9) {
      const s = LADO[i] + Math.sin(u * 0.06 - v * TAU) * 1 + Math.sin(u * 0.2 + y * 0.05 + v * TAU * 2) * 0.5;
      cor = s < 0 ? 0 : 1;
      const cores = cor ? PAL_CHAO.solimoes : PAL_CHAO.negro;
      cam.set(x, y, Math.abs(s) < 1.2 && pontilha(x, y, 0.5) ? (cor ? PAL_CHAO.negro[2] : PAL_CHAO.solimoes[0]) : PROF[i] > 22 ? cores[0] : cores[1]);
    }
    // Solimões: redemoinhos claros, compridos no rumo da água, que escorrem com ela
    if (cor && PROF[i] > 3) {
      const r = Math.sin(u * 0.16 - v * TAU * 2 + Math.sin(PROF[i] * 0.35 + u * 0.03) * 2.2) * Math.sin(PROF[i] * 0.5 + u * 0.05);
      if (r > 0.62 && pontilha(x, y, (r - 0.62) / 0.25)) cam.set(x, y, PAL_CHAO.solimoesRedemoinho);
    }
    // correnteza: risquinhos claros descendo o rio, em faixas (cada faixa no seu ritmo)
    const faixa = Math.floor(PROF[i] / 3), k = Math.floor(u * 0.25 - v * 2 * 10 + hash(faixa * 7.3) * 11);
    if (((k % 9) + 9) % 9 === 0 && hash(faixa * 3.1 + Math.floor(k / 9) * 1.7) > 0.6) cam.set(x, y, cor ? PAL_CHAO.solimoesL : PAL_CHAO.negroL);
    const beira = [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => !ehAgua(x + dx, y + dy));
    if (beira && Math.sin(v * TAU * 2 + x * 0.21 + y * 0.13) > 0.1) cam.set(x, y, cor ? PAL_CHAO.solimoesEspuma : PAL_CHAO.negroEspuma);
  }
  // OGIREP: a luz da antena piscando, o olho da IA pulsando, as ventoinhas girando e as luzinhas
  const A = PREDIO_ANIM;
  if (Math.floor(t * 2) % 2) ogRet(cam, A.antena.x - 1, A.antena.y - 1, A.antena.x, A.antena.y, '#FF2A1A');
  const O = PREDIO.olho, pulso = 0.5 + 0.5 * Math.sin(v * TAU * 2);
  cam.disco(O.x, O.y, 4.5 + pulso * 2.5, OG.vermelhoL);
  cam.disco(O.x, O.y, 2.2, '#FFE6D8');
  ogRet(cam, O.x - 6, O.y - 6, O.x - 5, O.y - 5, '#FFFFFF');
  for (const f of A.ventoinhas) {
    const g = v * TAU * 4 / 3 + f.fase * TAU;   // 480° por volta do laço: as 3 pás voltam ao lugar
    for (let b = 0; b < 3; b++) {
      const a = g + b * TAU / 3;
      cam.traco([pt(f.x, f.y), pt(f.x + Math.cos(a) * 4.2, f.y + Math.sin(a) * 2.6)], 1.2, OG.metalL);
    }
    cam.set(f.x, f.y, OG.brancoS);
  }
  for (const l of A.leds) if ((v * 4 + l.fase) % 1 > 0.7) cam.set(l.x, l.y, OG.metalD);
  return { cam };
}

/* um objeto num quadro: camada pequena com a base em (ax, ay) */
function objetoQuadro(o, t) {
  const [W, H, ax, ay] = o.caixa, cam = new Camada(W, H);
  o.desenhar(cam, ax, ay, t);
  return { cam, ax, ay };
}
