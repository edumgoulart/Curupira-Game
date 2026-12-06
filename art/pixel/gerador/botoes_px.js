/* botoes_px.js — ícones dos botões para as dicas na tela ("[A] pular" em vez de "A / Espaço: pular").
   O jogo (scripts/controles.gd) descobre se a pessoa está no teclado ou no controle, e qual controle,
   e escolhe o ícone. Todos têm 13 px de altura (a linha da fonte tem 12) e saem em tamanho de arte
   (1×); o jogo amplia na mesma escala da fonte.

   Famílias de controle (o Godot numera os botões pela POSIÇÃO, não pela letra: o 0 é sempre o de
   baixo, o 1 o da direita, o 2 o da esquerda e o 3 o de cima):
     xbox        A (verde) embaixo, B (vermelho) à direita, X (azul) à esquerda, Y (amarelo) em cima;
     playstation ✕ embaixo, ○ à direita, □ à esquerda, △ em cima;
     nintendo    B embaixo, A à direita, Y à esquerda, X em cima (Switch e 3DS);
     generico    os quatro botões em losango, com o da posição certa aceso (qualquer outro controle).
   Teclado: uma tecla com o nome escrito (todas as que a tela de controles deixa escolher: letras,
   números, F1..F12, teclado numérico, pontuação, Ç do ABNT2 e as de função). Direcional: a cruz com
   o lado certo aceso. Controle: além do rosto, ombros, gatilhos e Start, também Select, Home, o
   clique dos analógicos, captura, touchpad e as pás de trás (P1..P4).

   Saída: game/assets/pixel/ui/botoes/<nome>.png */

const BOTAO_H = 13;
const PB = {
  contorno: '#1E0E16',
  tecla: '#EDE4CE', teclaL: '#FFF8E6', teclaS: '#B4A68A', teclaD: '#8A7C64', letraTecla: '#2A1C14',
  escuro: '#3E3E4A', escuroL: '#5A5A68', escuroS: '#2A2A33', aceso: '#FFE7A0', acesoS: '#E0B850',
  letra: '#FFFFFF',
  xbA: '#58B83A', xbB: '#D8463A', xbX: '#3A7ED8', xbY: '#E8B820',
  psX: '#8CB4F0', psO: '#F07070', psQ: '#F0A0D0', psT: '#60D8B0'
};

// fonte miudinha de 5 linhas para escrever dentro dos botões e das teclas
const MINI = {
  A: ['.#.', '#.#', '###', '#.#', '#.#'], B: ['##.', '#.#', '##.', '#.#', '##.'], C: ['.##', '#..', '#..', '#..', '.##'],
  D: ['##.', '#.#', '#.#', '#.#', '##.'], E: ['###', '#..', '##.', '#..', '###'], F: ['###', '#..', '##.', '#..', '#..'],
  G: ['.##', '#..', '#.#', '#.#', '.##'], H: ['#.#', '#.#', '###', '#.#', '#.#'], I: ['###', '.#.', '.#.', '.#.', '###'],
  J: ['..#', '..#', '..#', '#.#', '.#.'], K: ['#.#', '#.#', '##.', '#.#', '#.#'], L: ['#..', '#..', '#..', '#..', '###'],
  M: ['#...#', '##.##', '#.#.#', '#...#', '#...#'], N: ['#..#', '##.#', '#.##', '#..#', '#..#'], O: ['.#.', '#.#', '#.#', '#.#', '.#.'],
  P: ['##.', '#.#', '##.', '#..', '#..'], Q: ['.#.', '#.#', '#.#', '#.#', '.##'], R: ['##.', '#.#', '##.', '#.#', '#.#'],
  S: ['.##', '#..', '.#.', '..#', '##.'], T: ['###', '.#.', '.#.', '.#.', '.#.'], U: ['#.#', '#.#', '#.#', '#.#', '###'],
  V: ['#.#', '#.#', '#.#', '#.#', '.#.'], W: ['#...#', '#...#', '#.#.#', '#.#.#', '.#.#.'], X: ['#.#', '#.#', '.#.', '#.#', '#.#'],
  Y: ['#.#', '#.#', '.#.', '.#.', '.#.'], Z: ['###', '..#', '.#.', '#..', '###'],
  '0': ['###', '#.#', '#.#', '#.#', '###'], '1': ['.#.', '##.', '.#.', '.#.', '###'], '2': ['##.', '..#', '.#.', '#..', '###'],
  '3': ['##.', '..#', '.#.', '..#', '##.'], '4': ['#.#', '#.#', '###', '..#', '..#'], '5': ['###', '#..', '##.', '..#', '##.'],
  '6': ['.##', '#..', '###', '#.#', '###'], '7': ['###', '..#', '.#.', '.#.', '.#.'], '8': ['###', '#.#', '###', '#.#', '###'],
  '9': ['###', '#.#', '###', '..#', '##.'],
  '+': ['...', '.#.', '###', '.#.', '...'], '-': ['...', '...', '###', '...', '...'], '=': ['...', '###', '...', '###', '...'],
  '*': ['...', '#.#', '.#.', '#.#', '...'], ' ': ['.', '.', '.', '.', '.'],
  ',': ['..', '..', '..', '.#', '#.'], '.': ['.', '.', '.', '.', '#'], ';': ['..', '.#', '..', '.#', '#.'],
  '/': ['..#', '..#', '.#.', '#..', '#..'], '\\': ['#..', '#..', '.#.', '..#', '..#'], "'": ['#', '#', '.', '.', '.'],
  '[': ['##', '#.', '#.', '#.', '##'], ']': ['##', '.#', '.#', '.#', '##'], '<': ['..#', '.#.', '#..', '.#.', '..#'],
  '`': ['#.', '.#', '..', '..', '..'], '´': ['.#', '#.', '..', '..', '..'], '^': ['.#.', '#.#', '...', '...', '...'],
  '~': ['....', '.#.#', '#.#.', '....', '....'],
  // apagar (tecla Backspace): uma etiqueta apontando para a esquerda com um X vazado
  '⌫': ['..#####', '.##.#.#', '####.##', '.##.#.#', '..#####'],
  // Home (botão do meio do controle): uma casinha
  '⌂': ['..#..', '.###.', '#####', '.#.#.', '.#.#.'],
  // View do Xbox: dois quadradinhos um por cima do outro
  '⧉': ['###..', '#.###', '###.#', '..#.#', '..###'],
  '↑': ['.#.', '###', '.#.', '.#.', '.#.'], '↓': ['.#.', '.#.', '.#.', '###', '.#.'],
  '←': ['.#...', '#####', '.#...'], '→': ['...#.', '#####', '...#.'],
  '≡': ['###', '...', '###', '...', '###']
};
MINI['Ç'] = MINI.C;
function larguraMini(txt) { return [...txt].reduce((s, ch) => s + (MINI[ch] ? MINI[ch][0].length : 3) + 1, 0) - 1; }
// escreve com o topo em y; as setas de 3 linhas descem 1 para ficar no meio
function textoMini(cam, txt, x, y, cor) {
  for (const ch of txt) {
    const g = MINI[ch] || MINI.O, dy = g.length === 3 ? 1 : 0;
    g.forEach((l, j) => [...l].forEach((c, i) => { if (c === '#') cam.set(x + i, y + j + dy, cor); }));
    if (ch === 'Ç') { cam.set(x + 1, y + 5, cor); cam.set(x + 1, y + 6, cor); }
    x += g[0].length + 1;
  }
}

// tecla do teclado: tampa clara com o nome, e a lateral mais escura embaixo (dá o relevo)
function teclaPx(rotulo) {
  const W = Math.max(13, larguraMini(rotulo) + 8), c = new Camada(W, BOTAO_H);
  for (let y = 1; y <= 11; y++) for (let x = 1; x <= W - 2; x++) {
    const canto = (y === 1 || y === 11) && (x === 1 || x === W - 2);
    if (canto) continue;
    c.set(x, y, y >= 10 ? PB.teclaD : y === 9 ? PB.teclaS : y === 2 && x > 1 && x < W - 2 ? PB.teclaL : PB.tecla);
  }
  textoMini(c, rotulo, Math.floor((W - larguraMini(rotulo)) / 2), 3, PB.letraTecla);
  return c.contornar(PB.contorno);
}

// botão redondo do rosto do controle: preenchido com a cor e a marca no meio
function botaoRedondoPx(fundo, desenhar) {
  const c = new Camada(BOTAO_H, BOTAO_H);
  c.disco(6.5, 6.5, 5.3, fundo);
  // relevo: a borda de baixo escurece um pouco, um brilho em cima à esquerda
  const escura = sombraDe(fundo);
  for (const [x, y] of c.pixels()) if (c.get(x, y) && (x - 6) ** 2 + (y - 6) ** 2 > 16 && y > 7) c.set(x, y, escura);
  desenhar(c);
  return c.contornar(PB.contorno);
}
function sombraDe(cor) {
  const n = parseInt(cor.slice(1), 16), f = 0.72;
  const r = Math.round((n >> 16) * f), g = Math.round(((n >> 8) & 255) * f), b = Math.round((n & 255) * f);
  return '#' + ((1 << 24) + (r << 16) + (g << 8) + b).toString(16).slice(1).toUpperCase();
}
const letraNoBotao = (letra, cor) => c => textoMini(c, letra, 5, 4, cor);
function simboloPsPx(linhas, cor) {
  return c => linhas.forEach((l, j) => [...l].forEach((ch, i) => { if (ch === '#') c.set(4 + i, 4 + j, cor); }));
}
const PS_X = ['#...#', '.#.#.', '..#..', '.#.#.', '#...#'];
const PS_O = ['.###.', '#...#', '#...#', '#...#', '.###.'];
const PS_Q = ['#####', '#...#', '#...#', '#...#', '#####'];
const PS_T = ['..#..', '.#.#.', '.#.#.', '#...#', '#####'];

// os quatro botões em losango, com o da posição pedida aceso (controle sem nome conhecido)
function losangoPx(posicao) {
  const c = new Camada(BOTAO_H, BOTAO_H);
  const lugares = { 0: [6.5, 10.3], 1: [10.3, 6.5], 2: [2.7, 6.5], 3: [6.5, 2.7] };
  for (const [p, [x, y]] of Object.entries(lugares)) {
    const aceso = Number(p) === posicao;
    c.disco(x, y, aceso ? 2.3 : 1.8, aceso ? PB.aceso : PB.escuroL);
  }
  return c.contornar(PB.contorno);
}

// gatilho (L2) e ombro (L1): plaquinha escura com o nome; o gatilho é mais alto e arredondado em cima
function gatilhoPx(rotulo, ombro) {
  const W = Math.max(13, larguraMini(rotulo) + 6), c = new Camada(W, BOTAO_H), topo = ombro ? 4 : 1;
  for (let y = topo; y <= 11; y++) for (let x = 1; x <= W - 2; x++) {
    const d = Math.min(x - 1, W - 2 - x);
    if (!ombro && y - topo < 2 - d) continue;            // cantos de cima arredondados
    if (y === 11 && (x === 1 || x === W - 2)) continue;
    c.set(x, y, y === topo || (y === topo + 1 && d < 2) ? PB.escuroL : y >= 10 ? PB.escuroS : PB.escuro);
  }
  textoMini(c, rotulo, Math.floor((W - larguraMini(rotulo)) / 2), ombro ? 5 : 4, PB.letra);
  return c.contornar(PB.contorno);
}

// Start: Xbox e PlayStation têm o botão de "menu" (três risquinhos); Nintendo, o "+"; os outros, START
function startPx(familia) {
  if (familia === 'nintendo') return botaoRedondoPx(PB.escuro, letraNoBotao('+', PB.letra));
  if (familia === 'xbox') return botaoRedondoPx(PB.escuro, letraNoBotao('≡', PB.letra));
  return pilulaPx(familia === 'playstation' ? '≡' : 'START');
}
// Select / Back: View no Xbox (dois quadradinhos), Share no PlayStation, "−" no Nintendo, SELECT nos outros
function selectPx(familia) {
  if (familia === 'nintendo') return botaoRedondoPx(PB.escuro, letraNoBotao('-', PB.letra));
  if (familia === 'xbox') return botaoRedondoPx(PB.escuro, c => textoMini(c, '⧉', 4, 4, PB.letra));
  return pilulaPx(familia === 'playstation' ? 'SHARE' : 'SELECT');
}
// clique do analógico (L3 / R3): o pino do analógico visto de cima, com o nome dentro
function analogicoPx(rotulo) {
  const c = new Camada(BOTAO_H, BOTAO_H);
  c.disco(6.5, 6.5, 5.6, PB.escuroL);
  c.disco(6.5, 6.5, 4.4, PB.escuro);
  for (const [x, y] of c.pixels()) if (c.get(x, y) === PB.escuroL && y > 7) c.set(x, y, PB.escuroS);
  textoMini(c, rotulo, Math.floor((BOTAO_H - larguraMini(rotulo)) / 2), 4, PB.letra);
  return c.contornar(PB.contorno);
}
// botão de captura / compartilhar / microfone (o "misc" do Godot): quadradinho com um círculo
function capturaPx() {
  const c = new Camada(BOTAO_H, BOTAO_H);
  for (let y = 2; y <= 10; y++) for (let x = 2; x <= 10; x++) {
    if ((y === 2 || y === 10) && (x === 2 || x === 10)) continue;
    c.set(x, y, y === 2 ? PB.escuroL : y === 10 ? PB.escuroS : PB.escuro);
  }
  for (const [x, y] of [[5, 4], [6, 4], [7, 4], [4, 5], [8, 5], [4, 6], [8, 6], [4, 7], [8, 7], [5, 8], [6, 8], [7, 8]]) c.set(x, y, PB.letra);
  return c.contornar(PB.contorno);
}
// touchpad do PlayStation: uma placa larga e baixa
function touchpadPx() {
  const W = 19, c = new Camada(W, BOTAO_H);
  for (let y = 2; y <= 10; y++) for (let x = 1; x <= W - 2; x++) {
    if ((y === 2 || y === 10) && (x === 1 || x === W - 2)) continue;
    c.set(x, y, y === 2 ? PB.escuroL : y >= 9 ? PB.escuroS : PB.escuro);
  }
  for (let x = 5; x <= W - 6; x++) c.set(x, 6, PB.escuroL);
  return c.contornar(PB.contorno);
}
// plaquinha baixa e arredondada com o nome (Start dos outros controles, Share, Select)
function pilulaPx(rotulo) {
  const W = Math.max(13, larguraMini(rotulo) + 8), c = new Camada(W, BOTAO_H);
  for (let y = 3; y <= 10; y++) for (let x = 1; x <= W - 2; x++) {
    if ((y === 3 || y === 10) && (x === 1 || x === W - 2)) continue;
    c.set(x, y, y === 3 ? PB.escuroL : y === 10 ? PB.escuroS : PB.escuro);
  }
  textoMini(c, rotulo, Math.floor((W - larguraMini(rotulo)) / 2), 4, PB.letra);
  return c.contornar(PB.contorno);
}

// direcional: a cruz escura com os braços pedidos acesos
function direcionalPx(acesos) {
  const c = new Camada(BOTAO_H, BOTAO_H);
  const braco = { cima: [5, 1, 7, 4], baixo: [5, 8, 7, 11], esquerda: [1, 5, 4, 7], direita: [8, 5, 11, 7] };
  for (let y = 1; y <= 11; y++) for (let x = 1; x <= 11; x++) {
    if (!((x >= 5 && x <= 7) || (y >= 5 && y <= 7))) continue;
    let cor = x === 6 && y === 6 ? PB.escuroS : PB.escuro;
    for (const nome of acesos) {
      const [x0, y0, x1, y1] = braco[nome];
      if (x >= x0 && x <= x1 && y >= y0 && y <= y1) cor = (y === y1 && nome !== 'cima') || (x === x1 && nome === 'esquerda') ? PB.acesoS : PB.aceso;
    }
    c.set(x, y, cor);
  }
  return c.contornar(PB.contorno);
}

/* Todos os ícones, pelo nome do arquivo. Teclas pelo nome que o Godot dá à tecla
   (OS.get_keycode_string, em minúsculas). */
function iconesBotoes() {
  const ic = {};
  /* O nome do arquivo é o que o Godot dá à tecla (OS.get_keycode_string), em minúsculas e com "_" no
     lugar do espaço; letra fora do ASCII vira "u" + o código (Ç é u199). Ver controles.gd, nome_da_tecla. */
  const teclas = {
    space: 'ESPAÇO', shift: 'SHIFT', ctrl: 'CTRL', alt: 'ALT', meta: 'META', menu: 'MENU', tab: 'TAB',
    escape: 'ESC', enter: 'ENTER', backspace: '⌫', capslock: 'CAPS', insert: 'INS', delete: 'DEL',
    home: 'HOME', end: 'END', pageup: 'PGUP', pagedown: 'PGDN', numlock: 'NUM',
    up: '↑', down: '↓', left: '←', right: '→',
    apostrophe: "'", comma: ',', period: '.', slash: '/', semicolon: ';', equal: '=', minus: '-',
    bracketleft: '[', bracketright: ']', backslash: '\\', quoteleft: '`', asciitilde: '~', asciicircum: '^',
    less: '<', u199: 'Ç', u180: '´',
    kp_enter: 'NUM ENTER', kp_add: 'NUM+', kp_subtract: 'NUM-', kp_multiply: 'NUM*', kp_divide: 'NUM/', kp_period: 'NUM.'
  };
  for (const l of 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') teclas[l.toLowerCase()] = l;
  for (let n = 0; n <= 9; n++) { teclas[String(n)] = String(n); teclas['kp_' + n] = 'NUM' + n; }
  for (let n = 1; n <= 12; n++) teclas['f' + n] = 'F' + n;
  for (const [id, rotulo] of Object.entries(teclas)) ic['tecla_' + id] = teclaPx(rotulo);
  // rosto do controle, pela posição (0 baixo, 1 direita, 2 esquerda, 3 cima)
  ic.xbox_0 = botaoRedondoPx(PB.xbA, letraNoBotao('A', PB.letra));
  ic.xbox_1 = botaoRedondoPx(PB.xbB, letraNoBotao('B', PB.letra));
  ic.xbox_2 = botaoRedondoPx(PB.xbX, letraNoBotao('X', PB.letra));
  ic.xbox_3 = botaoRedondoPx(PB.xbY, letraNoBotao('Y', PB.letraTecla));
  ic.playstation_0 = botaoRedondoPx(PB.escuro, simboloPsPx(PS_X, PB.psX));
  ic.playstation_1 = botaoRedondoPx(PB.escuro, simboloPsPx(PS_O, PB.psO));
  ic.playstation_2 = botaoRedondoPx(PB.escuro, simboloPsPx(PS_Q, PB.psQ));
  ic.playstation_3 = botaoRedondoPx(PB.escuro, simboloPsPx(PS_T, PB.psT));
  ic.nintendo_0 = botaoRedondoPx(PB.escuro, letraNoBotao('B', PB.letra));
  ic.nintendo_1 = botaoRedondoPx(PB.escuro, letraNoBotao('A', PB.letra));
  ic.nintendo_2 = botaoRedondoPx(PB.escuro, letraNoBotao('Y', PB.letra));
  ic.nintendo_3 = botaoRedondoPx(PB.escuro, letraNoBotao('X', PB.letra));
  for (let p = 0; p < 4; p++) ic['generico_' + p] = losangoPx(p);
  const ombros = { xbox: ['LT', 'RT', 'LB', 'RB'], playstation: ['L2', 'R2', 'L1', 'R1'], nintendo: ['ZL', 'ZR', 'L', 'R'], generico: ['L2', 'R2', 'L1', 'R1'] };
  for (const [f, [l2, r2, l1, r1]] of Object.entries(ombros)) {
    ic[f + '_l2'] = gatilhoPx(l2, false); ic[f + '_r2'] = gatilhoPx(r2, false);
    ic[f + '_l1'] = gatilhoPx(l1, true); ic[f + '_r1'] = gatilhoPx(r1, true);
    ic[f + '_start'] = startPx(f);
    ic[f + '_back'] = selectPx(f);
    ic[f + '_guide'] = botaoRedondoPx(PB.escuro, c => textoMini(c, '⌂', 4, 4, PB.letra));
    const [l3, r3] = f === 'xbox' || f === 'nintendo' ? ['LS', 'RS'] : ['L3', 'R3'];
    ic[f + '_l3'] = analogicoPx(l3); ic[f + '_r3'] = analogicoPx(r3);
    ic[f + '_misc'] = capturaPx();
    ic[f + '_touchpad'] = touchpadPx();
    for (let n = 1; n <= 4; n++) ic[f + '_p' + n] = gatilhoPx('P' + n, true);
  }
  const dirs = { cima: ['cima'], baixo: ['baixo'], esquerda: ['esquerda'], direita: ['direita'], lados: ['esquerda', 'direita'], cima_direita: ['cima', 'direita'], baixo_direita: ['baixo', 'direita'], todos: ['cima', 'baixo', 'esquerda', 'direita'] };
  for (const [nome, acesos] of Object.entries(dirs)) ic['dpad_' + nome] = direcionalPx(acesos);
  return ic;
}

function exportarBotoes() {
  for (const [nome, cam] of Object.entries(iconesBotoes())) {
    // a Camada tem o tamanho exato do ícone; recorta só para não levar coluna vazia
    saida.ui['botoes/' + nome] = { png: png(ampliarCamada(cam, 1)), tamanho: [cam.W, cam.H] };
  }
}
