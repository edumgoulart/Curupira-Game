/* tutorial_px.js — o percurso de treino do Saci (tutorial), visto de lado e rolando para a direita,
   como o tutorial do Cuphead. Uma faixa de mata de 3180×270 (6,6 telas) com os obstáculos de cada
   lição desenhados no fundo; o que tem colisão sai também em TUT (dados.json), para o Godot montar
   o chão, os perigos e os alvos nos mesmos lugares do desenho.

   As lições, da esquerda para a direita (x em pixels da arte; o chão fica em y = 220):
     andar · pular (tronco baixo e cupinzeiro alto) · atirar (garrafa no toco) · mirar para cima
     (garrafa pendurada no cipó) · travar a mira (garrafa no galho, em cima dos espinhos baixos) ·
     agachar (garrafa deitada no chão) · dash (cortina de espinhos da copa até o chão) · pulo + dash
     no ar (barranco) · mirar para baixo (garrafa no fundo da vala) · especial (garrafão) · luta com
     o Saci na clareira do fim (uma tela, câmera parada) · saída para o mapa.
   No folclore o Saci odeia garrafa (é nela que prendem ele): o treino é quebrar as garrafas, e ele
   não deixa passar quem deixa uma inteira ("barreira": passou dali com a garrafa inteira, um
   redemoinho leva o Curupira de volta).

   Números do Curupira usados para medir (MovimentoData): pulo cheio sobe 54 px e anda ~118 px;
   o dash anda 75 px; a mão fica a 19 px do chão no tiro reto, 6 px agachado e 8 px na diagonal
   para baixo. */

const TUT_W = 3180, TUT_H = 270, TUT_CHAO = 220;
const TUT = {
  inicio: 70,
  // chão, paredes e obstáculos que seguram o Curupira: [x0, y0, x1, y1]
  solidos: [
    [0, 220, 2060, 290],          // chão até o barranco
    [2200, 220, 2330, 290],       // do barranco até a vala
    [2330, 256, 2410, 290],       // fundo da vala
    [2410, 220, 3180, 290],       // depois da vala até o fim (com a clareira da luta)
    [470, 206, 500, 220],         // tronco caído (14 px: pulinho)
    [641, 180, 667, 220],         // cupinzeiro (40 px: pulo cheio)
    [891, 207, 909, 220]          // toco da primeira garrafa: baixo, para a garrafa ficar na altura do tiro de pé (mão a 19 px do chão)
  ],
  // perigos: encostar tira um golpe e o Curupira volta para o começo da lição
  // o espinheiro do dash vai da copa até o chão (não dá para pular) e a caixa é fina (14 px; o dash
  // anda 75): só passa de dash
  perigos: [
    { id: 'espinhos', ret: [1362, 211, 1438, 220] },
    { id: 'espinheiro', ret: [1899, 0, 1913, 220] }
  ],
  // abaixo desta linha (caiu no barranco) volta para o começo da lição
  queda_y: 285,
  // alvos: tipo do desenho e a base (onde ele encosta); "especial" = só quebra com o especial
  alvos: [
    { id: 'garrafa_toco', tipo: 'garrafa', pos: [900, 207] },
    { id: 'garrafa_cipo', tipo: 'garrafa', pos: [1110, 140] },
    { id: 'garrafa_galho', tipo: 'garrafa', pos: [1402, 121] },
    { id: 'garrafa_chao', tipo: 'garrafa_deitada', pos: [1700, 220] },
    { id: 'garrafa_vala', tipo: 'garrafa', pos: [2372, 256] },
    { id: 'garrafao', tipo: 'garrafao', pos: [2584, 220], especial: true }
  ],
  // lições: começa quando o Curupira passa do gatilho; o Saci aparece em "saci" e o Curupira
  // volta para "volta" se cair ou se espetar. Objetivo: passar de um x ou quebrar um alvo.
  // barreira: com o alvo da lição ainda inteiro, passar daqui faz o redemoinho do Saci levar o
  // Curupira de volta. luta: a lição é a luta com o Saci (só termina vencendo); "fim" começa depois.
  estacoes: [
    { id: 'andar', gatilho: 0, saci: 236, volta: 70, passar: 380 },
    { id: 'pular', gatilho: 380, saci: 418, volta: 400, passar: 700 },
    { id: 'atirar', gatilho: 700, saci: 760, volta: 720, quebrar: 'garrafa_toco', barreira: 960 },
    { id: 'mirar_cima', gatilho: 960, saci: 1010, volta: 980, quebrar: 'garrafa_cipo', barreira: 1190 },
    { id: 'travar_mira', gatilho: 1190, saci: 1236, volta: 1300, quebrar: 'garrafa_galho', barreira: 1480 },
    { id: 'agachar', gatilho: 1480, saci: 1530, volta: 1500, quebrar: 'garrafa_chao', barreira: 1760 },
    { id: 'dash', gatilho: 1760, saci: 1800, volta: 1836, passar: 1950 },
    { id: 'pulo_dash', gatilho: 1950, saci: 1996, volta: 2016, passar: 2214 },
    { id: 'mirar_baixo', gatilho: 2214, saci: 2252, volta: 2240, quebrar: 'garrafa_vala', barreira: 2430 },
    { id: 'especial', gatilho: 2430, saci: 2470, volta: 2450, quebrar: 'garrafao', barreira: 2700 },
    { id: 'luta', gatilho: 2716, saci: 3080, volta: 2740, luta: true },
    { id: 'fim', gatilho: 2716, saci: 3080, volta: 2740 }
  ],
  // a clareira da luta com o Saci: uma tela (480 px), da parede de trás (x0) até o fim da fase
  luta: { x0: 2700, x1: 3180 },
  // passando daqui o Curupira volta para o mapa
  saida: 3156
};

/* ---------- paleta ---------- */
const PTU = {
  contorno: '#1E1A12',
  ceu: ['#9CCFDF', '#B4DCDA', '#CDE7CF', '#E6EDC0', '#F4E6AE'],
  mataLonge: '#7EA88C', mataLongeS: '#6A957A', mataMeio: '#4F8456', mataMeioS: '#3E6E46', mataMeioL: '#66A060',
  troncoLonge: '#5E7660',
  tronco: '#6E4A30', troncoS: '#4E3220', troncoL: '#946A44', troncoD: '#3A2416',
  copa: '#3C6E30', copaS: '#2A5226', copaL: '#5E9A3A', copaLL: '#8EC250',
  cipo: '#4A7A2A', cipoS: '#2E5418',
  grama: '#5EA03A', gramaL: '#8CC24C', gramaS: '#3E7A2A',
  terra: '#6E4628', terraS: '#553420', terraD: '#3E2416', terraL: '#8A5C36', pedra: '#8A8478', pedraS: '#625E56',
  buraco: '#1A120C', raiz: '#5A3A22',
  cupim: '#B47C48', cupimS: '#8E5C34', cupimL: '#D49C62', cupimD: '#6E4428',
  espinho: '#2E4A26', espinhoS: '#1E3418', espinhoL: '#4A6E34', ponta: '#D8C890', fruta: '#7A2A5A',
  // mata fechada, em quatro distâncias: quanto mais longe, mais clara e azulada (a névoa da mata)
  longe: ['#A9C6B2', '#97B8A2', '#86AA93', '#B9D2BE'],          // folhagem do fundo: base, sombra, mais sombra, luz
  longeTronco: ['#BCD0C0', '#A2BAA8'],
  meioLonge: ['#6E9C7C', '#5D8B6C', '#4F7C5F', '#82B08C'],
  meioLongeTronco: ['#93A592', '#7C8E7C', '#AEBDA8'],
  perto: ['#3F7448', '#325F3C', '#264C30', '#56904E'],
  pertoTronco: ['#6E6A50', '#57533E', '#8A8566'],
  dossel: ['#24482A', '#1A3820', '#30603A', '#3F7A40'],         // as copas que fecham o alto da tela
  // palmeira espinhenta (murumuru, jacitara): estipe de fibra marrom e espinhos pretos compridos
  estipe: '#5C4432', estipeS: '#3C2A1E', estipeL: '#7E6248', estipeD: '#2A1C14',
  agulha: '#15110C', agulhaL: '#7A6A54', agulhaP: '#E2D6A4',
  fronde: '#5A9A3E', frondeS: '#2E5E28', frondeL: '#8CC456',
  placa: '#9C6A3C', placaS: '#6E4626', placaL: '#C08A52',
  // vidro âmbar (garrafa de cachaça): verde sumia na mata; o rótulo claro ajuda a ler de longe
  vidro: '#C46A1A', vidroS: '#7E3A0E', vidroL: '#F0A040', vidroLL: '#FFE8B4', rolha: '#B88A54', rolhaS: '#8A6236',
  rotulo: '#F2E6C4', rotuloS: '#C9B88C', rotuloM: '#B8282A',
  palha: '#C8A060', palhaS: '#9A7440', palhaL: '#E4C484', liquido: '#F0B050'
};

const ruidoTut = (x, y, e, sem = 0) => {
  const gx = x / e, gy = y / e, x0 = Math.floor(gx), y0 = Math.floor(gy), fx = suave(gx - x0), fy = suave(gy - y0);
  const h = (i, j) => hash(i * 127.1 + j * 311.7 + sem * 74.7);
  return mix(mix(h(x0, y0), h(x0 + 1, y0), fx), mix(h(x0, y0 + 1), h(x0 + 1, y0 + 1), fx), fy);
};
const ditTut = (x, y, u) => { const m = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5][(y % 4) * 4 + (x % 4)]; return u * 16 > m + 0.5; };

// x dentro de um buraco do chão (o barranco) ou da vala
const tutBarranco = x => x >= 2060 && x < 2200;
const tutVala = x => x >= 2330 && x < 2410;

/* ---------- fundo ---------- */
function tutCeu(cam) {
  for (let y = 0; y < TUT_CHAO; y++) {
    const u = clamp(y / 160, 0, 0.999) * (PTU.ceu.length - 1), i = Math.floor(u), f = u - i;
    for (let x = 0; x < TUT_W; x++) cam.set(x, y, ditTut(x, y, f) ? PTU.ceu[Math.min(i + 1, PTU.ceu.length - 1)] : PTU.ceu[i]);
  }
}
// Mata fechada atrás do percurso. Nas fotos de dentro da floresta amazônica quase não se vê céu: é
// uma parede de troncos finos e retos, uns atrás dos outros, cada fileira mais clara e azulada que a
// da frente (a umidade no ar), com as copas emendadas lá em cima, palmeiras no meio e o sub-bosque
// fechado no pé. Aqui são três fileiras (longe, meio, perto), cada uma com tronco, copa e moita.
function tutMataFundo(cam) {
  tutFileira(cam, { folha: PTU.longe, tronco: PTU.longeTronco, copa: 14, sub: 112, passo: 9, larg: [2, 3], parede: true, sem: 1 });
  for (let k = 0; k < 34; k++) tutAcai(cam, 40 + k * 80 + hash(k * 2.9) * 50, 70 + hash(k * 4.1) * 30, PTU.longe, PTU.longeTronco, k * 1.7);
  tutFileira(cam, { folha: PTU.meioLonge, tronco: PTU.meioLongeTronco, copa: 26, sub: 146, passo: 17, larg: [3, 5], sem: 2 });
  for (let k = 0; k < 24; k++) tutAcai(cam, 70 + k * 115 + hash(k * 3.3) * 60, 96 + hash(k * 5.7) * 30, PTU.meioLonge, PTU.meioLongeTronco, k * 2.3 + 9);
  // cipós lá no meio, descendo das copas
  for (let k = 0; k < 60; k++) {
    const x = hash(k * 6.1 + 2) * TUT_W, L = 40 + hash(k * 2.2) * 150;
    for (let y = 20; y < L; y++) cam.set(x + Math.sin(y * 0.06 + k) * 2.5, y, PTU.meioLonge[2]);
  }
  tutFileira(cam, { folha: PTU.perto, tronco: PTU.pertoTronco, copa: 38, sub: 178, passo: 31, larg: [5, 8], sem: 3, clareira: true });
  for (let k = 0; k < 16; k++) tutAcai(cam, 130 + k * 170 + hash(k * 7.7) * 70, 112 + hash(k * 1.9) * 26, PTU.perto, PTU.pertoTronco, k * 3.1 + 20);
  tutDossel(cam);
}
// uma fileira da mata: troncos retos com luz da esquerda, copa emendada no alto (com a beira de baixo
// recortada) e o sub-bosque no pé; "parede" enche de folha atrás dos troncos (a fileira do fundo)
function tutFileira(cam, o) {
  const [base, sombra, sombra2, luz] = o.folha, [tc, ts, tl] = [o.tronco[0], o.tronco[1], o.tronco[2] || o.tronco[0]];
  const folhagem = (x, y, borda) => {
    const n = ruidoTut(x, y, 3, o.sem * 5), m = ruidoTut(x, y, 9, o.sem * 5 + 1);
    return borda ? luz : n > 0.74 ? luz : n < 0.2 ? sombra2 : m < 0.4 ? sombra : base;
  };
  const topo = x => o.copa - 10 + ruidoTut(x, 0, 22, o.sem * 7) * 26 + ruidoTut(x, 0, 6, o.sem * 7 + 1) * 6;
  const fundoCopa = x => topo(x) + 30 + ruidoTut(x, 0, 14, o.sem * 9) * 30 + (ruidoTut(x, 0, 3, o.sem * 9 + 1) > 0.7 ? 6 : 0);
  const sub = x => o.sub + ruidoTut(x, 0, 10, o.sem * 11) * 16 - (ruidoTut(x, 0, 4, o.sem * 11 + 1) > 0.66 ? 6 : 0);
  if (o.parede) for (let x = 0; x < TUT_W; x++) for (let y = Math.max(0, Math.floor(topo(x))); y < TUT_CHAO; y++) cam.set(x, y, folhagem(x, y, y - topo(x) < 1.5));
  // troncos
  for (let x0 = 0, k = 0; x0 < TUT_W; k++) {
    const w = Math.round(mix(o.larg[0], o.larg[1], hash(k * 3.1 + o.sem))), x = Math.round(x0 + hash(k * 7.3 + o.sem) * o.passo * 0.6);
    const torto = (hash(k * 1.3 + o.sem) - 0.5) * 0.06;
    for (let y = Math.floor(topo(x) + 8); y < TUT_CHAO; y++) {
      const dx = Math.round((TUT_CHAO - y) * torto);
      for (let i = 0; i < w; i++) cam.set(x + i + dx, y, i === 0 ? tl : i >= w - 1 - (w > 4 ? 1 : 0) ? ts : (w > 4 && (y + k * 5) % 23 === 0) ? ts : tc);
    }
    x0 += o.passo * (0.6 + hash(k * 5.9 + o.sem) * 0.8);
  }
  // copa e sub-bosque por cima dos troncos
  for (let x = 0; x < TUT_W; x++) {
    const t0 = topo(x), t1 = fundoCopa(x), s0 = sub(x);
    for (let y = Math.max(0, Math.floor(t0)); y < t1; y++) cam.set(x, y, folhagem(x, y, y - t0 < 1.5));
    // folhas penduradas na beira de baixo da copa
    if (hash(x * 0.37 + o.sem) > 0.8) for (let y = Math.floor(t1); y < t1 + 2 + hash(x + o.sem) * 6; y++) cam.set(x, y, sombra);
    // atrás dos espinheiros a moita da frente abaixa, para as agulhas pretas não sumirem nela
    const vao = o.clareira ? Math.max(0, ...TUT.perigos.map(pg => 1 - Math.max(0, Math.max(pg.ret[0] - x, x - pg.ret[2]) - 6) / 30)) : 0;
    const s1 = mix(s0, TUT_CHAO - 4, suave(vao));
    for (let y = Math.floor(s1); y < TUT_CHAO; y++) cam.set(x, y, folhagem(x, y + 40, y - s1 < 1.5));
  }
}
// açaí: estipe fino e reto e a coroa de folhas que caem como franja
function tutAcai(cam, x, topo, folha, tronco, sem) {
  x = Math.round(x);
  for (let y = Math.floor(topo); y < TUT_CHAO; y++) { cam.set(x, y, tronco[0]); cam.set(x + 1, y, (y % 7) ? tronco[1] : tronco[0]); }
  for (let k = 0; k < 7; k++) {
    const a = rad(-170 + k * 26.6 + (hash(sem + k) - 0.5) * 12), L = 14 + hash(sem * 3 + k) * 8, cai = 0.9;
    for (let i = 0; i <= L; i++) {
      const u = i / L, px = x + 0.5 + Math.cos(a) * i, py = topo + Math.sin(a) * i + cai * L * u * u;
      cam.set(px, py, folha[1]);
      // folíolos pendurados (a franja do açaí)
      if (i > 2 && i % 2 === 0) for (let j = 1; j <= 2 + Math.round((1 - u) * 3); j++) cam.set(px + (j > 2 ? Math.sign(Math.cos(a)) : 0), py + j, j === 1 ? folha[0] : folha[k % 2 ? 1 : 3]);
    }
  }
}
// o alto da tela fechado pelas copas, com uns buracos de céu e luz
function tutDossel(cam) {
  const [base, sombra, luz, luz2] = PTU.dossel;
  for (let x = 0; x < TUT_W; x++) {
    const fundo = 4 + ruidoTut(x, 0, 30, 41) * 26 + ruidoTut(x, 0, 7, 42) * 8;
    for (let y = 0; y < fundo; y++) {
      if (ruidoTut(x, y, 6, 43) > 0.78 && y < fundo - 4) continue;   // buraco de céu
      const n = ruidoTut(x, y, 3, 44);
      cam.set(x, y, fundo - y < 2 ? sombra : n > 0.8 ? luz2 : n > 0.62 ? luz : n < 0.25 ? sombra : base);
    }
    // folhas soltas penduradas
    if (hash(x * 0.53 + 7) > 0.84) for (let y = Math.floor(fundo); y < fundo + 3 + hash(x) * 8; y++) cam.set(x, y, y % 3 ? sombra : base);
  }
}
// A samaúma do começo do treino: a árvore mais alta da mata (emergente), passando do alto da tela.
// Pelas fotos: tronco cinza-claro, liso e quase reto, que se abre embaixo nas sapopemas, tábuas finas e
// altas que descem em curva até o chão. Os galhos grossos saem lá em cima, acima das outras copas.
function tutSamauma(cam, cx) {
  const C = CASCA_SAM, chao = TUT_CHAO;
  const meia = y => 23 + Math.max(0, (y - 100) / 120) ** 2 * 12;
  const centro = y => cx + Math.sin(y * 0.018 + 1) * 2;
  // sapopemas de lado: tábuas que saem do tronco no alto e descem em curva côncava até longe
  // em degrau: a mais alta é a mais curta e a mais baixa vai mais longe, então cada tábua aparece
  // inteira com a beira dela, em vez de virar uma saia lisa
  const LADO = [
    { s: -1, H: 168, L: 50, tras: true }, { s: 1, H: 158, L: 58, tras: true },
    { s: -1, H: 122, L: 100 }, { s: 1, H: 132, L: 112 }, { s: -1, H: 72, L: 150 }, { s: 1, H: 64, L: 160 }
  ];
  const tabua = (t, f) => {
    const y0 = chao - f.H, alto = {};
    for (let y = Math.floor(y0); y < chao; y++) {
      const v = (y - y0) / f.H, o = f.L * Math.pow(v, 2.3) + Math.sin(v * 7 + f.H) * 2 * v, borda = centro(y) + f.s * meia(y);
      const a = Math.min(borda, borda + f.s * o), b = Math.max(borda, borda + f.s * o);
      for (let x = Math.floor(a); x <= b; x++) {
        const fora = Math.abs(x - borda) / Math.max(1, o);   // 0 junto do tronco, 1 na beira da tábua
        let i = f.tras ? 3 : 5;
        if (fora > 0.9 || y - y0 < 2) i = f.tras ? 4 : 6;                    // a beira de cima pega luz
        else if (fora < 0.12) i = f.tras ? 1 : 2;                            // a dobra no tronco fica funda
        else if (ruidoTut(x, y * 0.5, 3, 51) > 0.8) i -= 1;
        if (alto[x] !== undefined && (y - alto[x]) > 4 && (y - alto[x] + Math.round(fora * 3)) % 9 === 0) i -= 1;   // veios da tábua
        if (f.s > 0 && !f.tras && fora < 0.9 && fora > 0.12) i -= 1;        // o lado direito fica na sombra
        if (alto[x] === undefined) { alto[x] = y; if (t.get(x, y - 1)) { t.set(x, y - 1, C[1]); t.set(x, y - 2, C[2]); } }   // sombra da beira na tábua de trás
        if (chao - y < 10 && ditTut(x, y, (10 - (chao - y)) / 14)) { t.set(x, y, MUSGO_SAM[(x + y) % 2]); continue; }
        t.set(x, y, C[clamp(i, 0, 7)]);
      }
    }
  };
  const t = new Camada(TUT_W, TUT_H);
  for (const f of LADO.filter(f => f.tras)) tabua(t, f);
  // galhos grossos saindo da tela, lá no alto
  for (const [x1, y1, w0, s, yb] of [[cx - 175, -8, 14, -1, 52], [cx + 185, -14, 15, 1, 40], [cx - 36, -24, 11, -1, 24], [cx + 60, -24, 9, 1, 18]]) {
    const a = pt(centro(yb) + s * 6, yb), b = pt(x1, y1), m = pt(mix(a.x, b.x, 0.45), mix(a.y, b.y, 0.25));
    for (let i = 0; i <= 40; i++) {
      const u = i / 40, p = lerp(lerp(a, m, u), lerp(m, b, u), u), w = mix(w0, w0 * 0.6, u);
      t.traco([p, pt(p.x + 0.1, p.y)], w, C[3]);
      t.traco([pt(p.x, p.y - w * 0.22), pt(p.x + 0.1, p.y - w * 0.22)], w * 0.5, C[5]);
    }
  }
  // tronco
  for (let y = 0; y < chao; y++) {
    const w = meia(y), c0 = centro(y);
    for (let x = Math.floor(c0 - w); x <= c0 + w; x++) {
      const u = (x - (c0 - w)) / (2 * w);
      let i = u < 0.07 ? 4 : u < 0.3 ? 6 : u < 0.55 ? 5 : u < 0.8 ? 4 : u < 0.93 ? 3 : 2;
      const n = ruidoTut(x * 4, y * 0.35, 5, 31);
      if (n > 0.82) i -= 1; else if (n < 0.1 && u < 0.55) i += 1;
      // cicatrizes da casca, na horizontal
      if ((y + Math.round(hash(Math.floor(x / 4) + 3) * 40)) % 41 === 0 && u > 0.12 && u < 0.88) i -= 1;
      if (chao - y < 8 && ditTut(x, y, (8 - (chao - y)) / 10)) { t.set(x, y, MUSGO_SAM[1]); continue; }
      t.set(x, y, C[clamp(i, 0, 7)]);
    }
  }
  for (const f of LADO.filter(f => !f.tras)) tabua(t, f);
  // sapopemas que vêm para a frente: cunhas que se abrem até o chão, com a quina clara e a fresta escura
  for (const [dx0, dx1, H, wb] of [[-8, -30, 112, 11], [10, 38, 102, 12], [1, 5, 72, 8]]) {
    for (let y = chao - H; y < chao; y++) {
      const v = (y - (chao - H)) / H, xc = centro(y) + mix(dx0, dx1, v * v), ww = mix(1, wb, Math.pow(v, 1.6));
      for (let x = Math.floor(xc - ww); x <= xc + ww; x++) {
        const lado = (x - xc) / ww;
        let i = lado < -0.75 ? 7 : lado < 0 ? 6 : lado < 0.7 ? 4 : 2;
        if (chao - y < 8 && ditTut(x, y, (8 - (chao - y)) / 10)) { t.set(x, y, MUSGO_SAM[2]); continue; }
        t.set(x, y, C[i]);
      }
      t.set(Math.round(xc + ww + 1), y, C[1]);   // a fresta entre a tábua e o tronco
    }
  }
  t.contornar(PTU.contorno);
  cam.colar(t);
  // copa da samaúma por cima de tudo, no alto, em volta da ponta dos galhos
  const c = new Camada(TUT_W, TUT_H);
  for (let k = 0; k < 18; k++) c.disco(cx + (hash(k * 3.3 + 70) - 0.5) * 420, -12 + hash(k * 5.1 + 70) * 16, 10 + hash(k * 7.9 + 70) * 12, PTU.perto[0]);
  const muda = [];
  for (const [px, py] of c.pixels()) {
    if (!c.get(px, py)) continue;
    const n = ruidoTut(px, py, 4, 77);
    if (!c.get(px, py + 2) || n < 0.22) muda.push([px, py, PTU.perto[1]]);
    else if (n > 0.78) muda.push([px, py, PTU.perto[3]]);
  }
  for (const [px, py, cor] of muda) c.set(px, py, cor);
  c.contornar(PTU.dossel[1]);
  cam.colar(c);
  // cipós caindo da copa da samaúma (alguns até o chão) e bromélias nos galhos
  for (const [dx, L, s] of [[-120, 150, 1], [-84, 96, 2], [-46, 214, 3], [52, 186, 4], [96, 120, 5], [134, 200, 6], [-150, 70, 7]]) tutCipo(cam, cx + dx, 10, Math.min(L, chao), s * 2.1);
  for (const [dx, y] of [[-70, 18], [64, 8], [104, -2]]) cam.carimbo(['r.g.r', '.rgr.', 'gGgGg', '.GGG.'], cx + dx, y, { r: '#C83A3A', g: PTU.copaL, G: PTU.copaS });
}
// árvore grande do primeiro plano de fundo: tronco do alto da tela até o chão, copa cortada em cima
function tutArvore(cam, x, w, sem) {
  const t = new Camada(TUT_W, TUT_H);
  for (let y = 0; y < TUT_CHAO + 1; y++) {
    const raiz = y > TUT_CHAO - 14 ? (y - (TUT_CHAO - 14)) * 0.7 : 0, ww = w + raiz * 2;
    const ondula = Math.sin(y * 0.03 + sem) * 1.5;
    for (let i = -ww / 2; i < ww / 2; i++) {
      const u = (i + ww / 2) / ww, px = Math.round(x + i + ondula);
      const risco = (Math.round(px * 0.7 + Math.sin(y * 0.2 + px) * 1.3) % 5 === 0) && ruidoTut(px, y, 3, sem) > 0.4;
      t.set(px, y, u < 0.22 ? PTU.troncoS : u > 0.78 ? PTU.troncoL : risco ? PTU.troncoD : PTU.tronco);
    }
  }
  // sapopemas pequenas no pé, como quase toda árvore grande da mata
  for (const s of [-1, 1]) {
    const H = 22 + hash(sem + s) * 12, L = 12 + hash(sem * 2 + s) * 8, y0 = TUT_CHAO - H;
    for (let y = Math.floor(y0); y < TUT_CHAO; y++) {
      const v = (y - y0) / H, borda = x + s * (w / 2 - 1), o = L * Math.pow(v, 2.2);
      for (let k = 0; k <= o; k++) t.set(borda + s * k, y, k > o - 1.2 ? (s < 0 ? PTU.troncoS : PTU.troncoL) : (s < 0 ? PTU.troncoS : PTU.tronco));
    }
  }
  t.contornar(PTU.contorno);
  cam.colar(t);
  // copa por cima, saindo da tela
  const c = new Camada(TUT_W, TUT_H);
  for (let k = 0; k < 9; k++) {
    const cx = x + (hash(sem * 3 + k) - 0.5) * 120, cy = 6 + hash(sem * 5 + k) * 34, r = 16 + hash(sem + k * 7) * 14;
    c.disco(cx, cy, r, PTU.perto[0]);
  }
  // copa no tom da mata (folha miúda, sem o brilho de desenho animado), emendando no dossel
  const muda = [];
  for (const [px, py] of c.pixels()) {
    if (!c.get(px, py)) continue;
    const n = ruidoTut(px, py, 3, sem + 9);
    if (!c.get(px, py + 2) || n < 0.25) muda.push([px, py, PTU.perto[1]]);
    else if (!c.get(px, py - 2) || n > 0.74) muda.push([px, py, PTU.perto[3]]);
  }
  for (const [px, py, cor] of muda) c.set(px, py, cor);
  // beira de baixo recortada, com folhas penduradas
  for (const [px, py] of [...c.pixels()]) if (c.get(px, py) && !c.get(px, py + 1) && hash(px * 0.7 + sem) > 0.6) for (let k = 1; k < 2 + hash(px + sem) * 5; k++) c.set(px, py + k, PTU.perto[1]);
  c.contornar(PTU.dossel[1]);
  cam.colar(c);
}
function tutCipo(cam, x, y0, y1, sem) {
  for (let y = y0; y < y1; y++) {
    const px = x + Math.sin(y * 0.08 + sem) * 2;
    cam.set(px, y, PTU.cipo); cam.set(px + 1, y, PTU.cipoS);
    if (y % 9 === 0) cam.carimbo(['gG', 'Gg'], Math.round(px) + (y % 18 ? 1 : -2), y, { g: PTU.copaL, G: PTU.copa });
  }
}
// chão: grama por cima, terra com pedras e raízes; o barranco é um buraco fundo e a vala desce 36 px
function tutChao(cam) {
  for (let x = 0; x < TUT_W; x++) {
    if (tutBarranco(x)) continue;
    const topo = tutVala(x) ? 256 : TUT_CHAO;
    for (let y = topo; y < TUT_H; y++) {
      const d = y - topo, n = ruidoTut(x, y, 6, 11);
      let cor = d < 2 ? (d === 0 && ditTut(x, y, 0.5) ? PTU.gramaL : PTU.grama) : d < 3 ? PTU.gramaS : n > 0.78 ? PTU.terraL : n < 0.22 ? PTU.terraS : PTU.terra;
      if (d > 30 && ditTut(x, y, (d - 30) / 20)) cor = PTU.terraD;
      cam.set(x, y, cor);
    }
    // tufos de grama por cima do chão (só enfeite)
    if (hash(x * 0.71) > 0.55) for (let k = 1; k <= 1 + Math.floor(hash(x * 1.3) * 3); k++) cam.set(x, topo - k, k > 2 ? PTU.gramaL : PTU.grama);
  }
  // fundo da vala: parede de terra escura atrás
  for (let x = 2330; x < 2410; x++) for (let y = TUT_CHAO; y < 256; y++) cam.set(x, y, ditTut(x, y, (y - TUT_CHAO) / 40) ? PTU.terraD : PTU.terraS);
  // paredes da vala, em terra
  for (const xa of [2330, 2409]) for (let y = TUT_CHAO; y < 256; y++) for (let k = 0; k < 3; k++) {
    const x = xa === 2330 ? xa + k : xa - k;
    cam.set(x, y, k === 0 ? PTU.terraD : PTU.terraS);
  }
  // pedrinhas e raízes na terra
  for (let k = 0; k < 140; k++) {
    const x = Math.floor(hash(k * 3.7) * TUT_W), y = 228 + Math.floor(hash(k * 5.3) * 36);
    if (tutBarranco(x) || (tutVala(x) && y < 262)) continue;
    if (k % 3) cam.carimbo(['.pp.', 'pPPp', '.PP.'], x, y, { p: PTU.pedra, P: PTU.pedraS });
    else for (let i = 0; i < 8; i++) cam.set(x + i, y + Math.round(Math.sin(i * 0.9) * 1.5), PTU.raiz);
  }
  // o barranco: paredes de terra com raízes penduradas e o escuro lá embaixo
  for (let x = 2060; x < 2200; x++) for (let y = TUT_CHAO; y < TUT_H; y++) {
    const dw = Math.min(x - 2060, 2199 - x), fundo = (y - TUT_CHAO) / 50;
    const cor = dw < 4 - fundo * 3 ? PTU.terraS : ditTut(x, y, clamp(fundo * 1.4, 0, 1)) ? PTU.buraco : PTU.terraD;
    cam.set(x, y, cor);
  }
  for (const [xa, dir] of [[2060, 1], [2199, -1]]) for (let k = 0; k < 5; k++) {
    const x0 = xa + dir * (1 + k * 3), L = 8 + hash(k * 7 + xa) * 22;
    for (let y = 0; y < L; y++) cam.set(x0 + Math.round(Math.sin(y * 0.4 + k) * 1), TUT_CHAO + y, PTU.raiz);
  }
}

/* ---------- obstáculos ---------- */
function tutTronco(cam) {
  const t = new Camada(TUT_W, TUT_H), x0 = 470, x1 = 500, y0 = 206, h = TUT_CHAO - y0;
  for (let x = x0; x < x1; x++) for (let y = y0; y < TUT_CHAO; y++) {
    const u = (y - y0) / h, canto = Math.min(x - x0, x1 - 1 - x);
    if (canto < 2 && (u < 0.15 || u > 0.9) && canto + Math.min(u, 1 - u) * 10 < 2) continue;
    const casca = (Math.round(x * 0.5 + Math.sin(y) * 0.8) % 4 === 0);
    t.set(x, y, u < 0.22 ? PTU.troncoL : u > 0.72 ? PTU.troncoS : casca ? PTU.troncoD : PTU.tronco);
  }
  // ponta cortada com os anéis (o tronco foi serrado: a mata está sendo derrubada)
  for (let y = y0 + 1; y < TUT_CHAO - 1; y++) { t.set(x1 - 1, y, PTU.cupimL); t.set(x1 - 2, y, (y - y0) % 4 ? PTU.cupimL : PTU.cupim); t.set(x1 - 3, y, (y - y0) % 3 ? PTU.cupim : PTU.cupimS); }
  // musgo em cima
  for (let x = x0 + 2; x < x1 - 4; x++) if (hash(x * 1.3) > 0.35) { t.set(x, y0, PTU.grama); if (hash(x * 2.1) > 0.6) t.set(x, y0 - 1, PTU.gramaL); }
  t.contornar(PTU.contorno);
  cam.colar(t);
}
function tutCupinzeiro(cam) {
  const t = new Camada(TUT_W, TUT_H), cx = 654, base = TUT_CHAO, topo = 180;
  for (let y = topo; y < base; y++) {
    const u = (y - topo) / (base - topo), w = mix(7, 14, Math.sqrt(u)) + Math.sin(y * 0.7) * 0.6;
    for (let x = Math.floor(cx - w); x <= cx + w; x++) {
      const n = ruidoTut(x, y, 3, 21), lado = (x - cx) / w;
      t.set(x, y, lado < -0.6 ? PTU.cupimS : lado > 0.55 ? PTU.cupimL : n > 0.8 ? PTU.cupimD : PTU.cupim);
    }
  }
  // torrinhas no alto
  for (const [dx, h] of [[-4, 6], [2, 9], [6, 4]]) for (let y = topo - h; y < topo + 2; y++) for (let i = -1; i <= 1; i++) t.set(cx + dx + i, y, i < 0 ? PTU.cupimS : i > 0 ? PTU.cupimL : PTU.cupim);
  // furinhos
  for (let k = 0; k < 6; k++) t.set(cx - 6 + hash(k * 2.3) * 12, topo + 6 + hash(k * 4.1) * 28, PTU.cupimD);
  t.contornar(PTU.contorno);
  cam.colar(t);
}
function tutToco(cam, cx, topo, w) {
  const t = new Camada(TUT_W, TUT_H);
  for (let y = topo; y < TUT_CHAO; y++) for (let x = cx - w; x <= cx + w; x++) {
    const raiz = y > TUT_CHAO - 4 ? 2 : 0;
    if (Math.abs(x - cx) > w - (raiz ? 0 : 1) + raiz) continue;
    const u = (x - cx + w) / (2 * w);
    t.set(x, y, y === topo ? PTU.cupimL : u < 0.25 ? PTU.troncoS : u > 0.75 ? PTU.troncoL : PTU.tronco);
  }
  for (let x = cx - w + 2; x < cx + w - 1; x++) t.set(x, topo + 1, (x - cx) % 3 ? PTU.cupimL : PTU.cupim);
  t.contornar(PTU.contorno);
  cam.colar(t);
}
// galho horizontal saindo de um tronco (xt) até a ponta (xp), na altura y
function tutGalho(cam, xt, xp, y, w = 4) {
  const t = new Camada(TUT_W, TUT_H), n = Math.abs(xp - xt);
  for (let i = 0; i <= n; i++) {
    const x = xt + Math.sign(xp - xt) * i, u = i / n, ww = mix(w, 1.6, u), yy = y + Math.round(Math.sin(u * 3) * 2);
    for (let k = -ww / 2; k < ww / 2; k++) t.set(x, Math.round(yy + k), k < -ww / 2 + 1 ? PTU.troncoL : k > ww / 2 - 1.2 ? PTU.troncoS : PTU.tronco);
  }
  t.contornar(PTU.contorno);
  cam.colar(t);
  // folhinhas na ponta
  const f = new Camada(TUT_W, TUT_H);
  for (let k = 0; k < 5; k++) f.disco(xp + (hash(xp + k) - 0.5) * 12, y - 3 + (hash(xp * 2 + k) - 0.5) * 6, 3 + hash(k) * 2, k % 2 ? PTU.copaL : PTU.copa);
  f.contornar(PTU.contorno);
  cam.colar(f);
}
// Espinheiro: touceira de palmeira espinhenta (murumuru, tucumã, jacitara), como nas fotos. O estipe é
// de fibra marrom e os espinhos são agulhas pretas, finas e retas, espetadas para todo lado, mais
// compridas que o estipe é grosso. Aqui as agulhas são exageradas (até 13 px) e têm a ponta clara, para
// ler de longe que machuca. ret = caixa do perigo: o alto (h > 30) vira uma touceira de estipes com as
// folhas em cima; o baixo, um estipe caído no chão com brotos, todo espetado para cima.
function tutEspinheiro(cam, ret, sem) {
  const [x0, y0, x1] = ret, h = TUT_CHAO - y0, w = x1 - x0, alto = h > 30;
  const tras = new Camada(TUT_W, TUT_H), corpo = new Camada(TUT_W, TUT_H), frente = new Camada(TUT_W, TUT_H);
  let r = 0;
  const rnd = () => hash(sem * 17.3 + (r++) * 3.71);
  // agulha de 2 px: o corpo preto e um fio de luz do lado de cima (sem ele, preto em cima da moita
  // escura some); a ponta afina para 1 px e clareia
  const agulha = (c, x, y, a, L, fina = false) => {
    const deitada = Math.abs(Math.cos(a)) > 0.5, lx = deitada ? 0 : -1, ly = deitada ? -1 : 0;   // a luz vem de cima e da esquerda
    for (let i = 1; i <= L; i++) {
      const px = Math.round(x + Math.cos(a) * i), py = Math.round(y + Math.sin(a) * i);
      if (py >= TUT_CHAO) break;
      if (!fina && i < L * 0.45) c.set(px + lx, py + ly, PTU.agulhaL);   // grossa no pé, fina na ponta
      c.set(px, py, i >= L - 1 ? PTU.agulhaP : PTU.agulha);
    }
  };
  // estipe de a até b, com a largura w: luz à esquerda, sombra à direita e os anéis das folhas que caíram
  const estipe = (a, b, larg) => {
    const n = Math.ceil(Math.hypot(b.x - a.x, b.y - a.y));
    for (let i = 0; i <= n; i++) {
      const p = lerp(a, b, i / n);
      for (let k = -larg / 2; k < larg / 2; k++) {
        const u = (k + larg / 2) / larg;
        const fibra = ruidoTut(p.x + k, p.y, 2, sem + 3) > 0.7;
        corpo.set(p.x + k, p.y, u < 0.25 ? PTU.estipeL : u > 0.72 ? PTU.estipeS : fibra ? PTU.estipeS : PTU.estipe);
      }
    }
    return n;
  };
  // Espinhos em anéis, como na foto da macaúba: a cada 5 px do estipe sai um leque de agulhas. Para o
  // lado de fora vão as compridas (é o que dá a silhueta espetada); para a frente, só as curtas, para não
  // embolar por cima do estipe. lados: -1 esquerda, 1 direita (só os que ficam de fora da touceira).
  const aneis = (a, b, larg, lados, Lmin, Lmax, cima = false) => {
    const n = Math.hypot(b.x - a.x, b.y - a.y);
    for (let i = 3, anel = 0; i < n - 1; i += 5, anel++) {
      const p = lerp(a, b, i / n), meio = Math.sin(Math.PI * i / n);   // no meio do estipe são mais compridas
      corpo.traco([pt(p.x - larg / 2, p.y), pt(p.x + larg / 2, p.y)], 1, PTU.estipeD);
      if (cima) {
        for (const g of [-125, -95, -62]) {
          const ang = rad(g + (rnd() - 0.5) * 18);
          agulha(rnd() < 0.4 ? tras : frente, p.x + Math.cos(ang) * 2, p.y - 2, ang, Math.round(mix(Lmin, Lmax, rnd())));
        }
      }
      // as que apontam para quem olha: curtinhas, saindo do meio do estipe
      if (rnd() < 0.45) { const ang = rad(rnd() < 0.5 ? 150 : 30) + (rnd() - 0.5) * 0.6; agulha(frente, p.x + (rnd() - 0.5) * larg * 0.6, p.y + 1, ang, 4, true); }
    }
  };
  // agulhas dos lados: soltas, em lugares, ângulos e tamanhos sorteados (em anel certinho viravam um
  // pente). Abrem como um ouriço: no alto do estipe tendem para cima, embaixo para baixo.
  const lados_ = (a, b, larg, lados, Lmin, Lmax) => {
    const n = Math.hypot(b.x - a.x, b.y - a.y);
    for (const lado of lados) for (let i = 2 + rnd() * 2; i < n - 1; i += 1.6 + rnd() * 2) {
      const p = lerp(a, b, i / n), g = mix(-50, 35, i / n) + (rnd() - 0.5) * 70;
      const ang = lado > 0 ? rad(g) : Math.PI - rad(g);
      agulha(tras, p.x + lado * larg / 2, p.y, ang, Math.round(mix(Lmin, Lmax, Math.pow(rnd(), 0.7))));
    }
  };
  // folha de palmeira: talo em arco, com espinhos curtos perto da base, e os folíolos caindo dos dois lados
  const folhas = new Camada(TUT_W, TUT_H);
  const fronde = (p, ang, L) => {
    let prev = p;
    for (let i = 1; i <= L; i++) {
      const u = i / L, q = pt(p.x + Math.cos(ang) * i, p.y + Math.sin(ang) * i + 0.8 * L * u * u);
      folhas.traco([prev, q], 1, PTU.frondeS);
      if (i > 2 && i % 2 === 0) for (const s of [-1, 1]) {
        const lf = Math.round(mix(7, 3, u)), ta = Math.atan2(q.y - prev.y, q.x - prev.x) + s * 1.25;
        for (let j = 1; j <= lf; j++) folhas.set(q.x + Math.cos(ta) * j * 0.8, q.y + Math.sin(ta) * j * 0.8 + j * 0.45, j === 1 ? PTU.frondeS : s < 0 ? PTU.frondeL : PTU.fronde);
      }
      if (u < 0.4 && i % 3 === 0) agulha(frente, q.x, q.y, ang - Math.PI / 2, 4, true);
      prev = q;
    }
  };
  if (y0 <= 0) {
    // Cortina: jacitara, a palmeira que sobe nas árvores como cipó, toda espinhenta. Três cipós
    // grossos descem da copa até o chão, trançando, com agulhas compridas para os dois lados e as
    // folhas com gancho; no pé, um bolo de cipó e folha seca. A caixa de dano (14 px) é só o miolo:
    // as agulhas passam dela (justo para quem dá o dash rente).
    const cx = (x0 + x1) / 2;
    const FIOS = [[-4, 1, 0], [1, 1.35, 2.1], [5, 0.75, 4.3]];
    for (const [dx, f, fase] of FIOS) {
      const xs = y => cx + dx + Math.sin(y * 0.045 * f + fase) * 2.6;
      let prev = pt(xs(-3), -3);
      for (let y = 0; y <= TUT_CHAO; y += 3) {
        const q = pt(xs(y), Math.min(y, TUT_CHAO - 1));
        estipe(prev, q, 3);
        prev = q;
      }
      // anéis escuros do cipó
      for (let y = 2 + Math.round(fase); y < TUT_CHAO; y += 6) corpo.traco([pt(xs(y) - 1.5, y), pt(xs(y) + 1.5, y)], 1, PTU.estipeD);
      // agulhas soltas para os lados, mais compridas no meio da altura (onde o pulo passaria)
      for (let y = 3 + rnd() * 3; y < TUT_CHAO - 2; y += 2 + rnd() * 2.2) {
        const lado = rnd() < 0.5 ? -1 : 1, g = (rnd() - 0.5) * 90 + (y / TUT_CHAO - 0.5) * 40;
        const ang = lado > 0 ? rad(g) : Math.PI - rad(g);
        const meio = Math.sin(Math.PI * y / TUT_CHAO);
        agulha(rnd() < 0.5 ? tras : frente, xs(y) + lado * 1.5, y, ang, Math.round(mix(4, 9 + meio * 5, Math.pow(rnd(), 0.7))));
      }
      // folhas com gancho, de vez em quando, caindo para os lados
      for (let y = 40 + rnd() * 20; y < TUT_CHAO - 40; y += 36 + rnd() * 30) fronde(pt(xs(y), y), rad(rnd() < 0.5 ? -35 : -145), 11 + rnd() * 4);
    }
    // o bolo de cipó e folha seca no pé
    for (let k = 0; k < 9; k++) { const x = cx - 14 + rnd() * 28; for (let i = 0; i < 7; i++) corpo.set(x + i, TUT_CHAO - 1 - (i % 3 === 1 ? 1 : 0), i % 2 ? '#8A6A3A' : '#6E522C'); }
    for (const s of [-1, 1]) for (let i = 0; i < 4; i++) agulha(frente, cx + s * (4 + i * 3), TUT_CHAO - 2, rad(s > 0 ? -40 - i * 10 : -140 + i * 10), 5 + i);
  } else if (alto) {
    const cx = (x0 + x1) / 2;
    // três estipes juntos, o do meio mais alto, os de fora inclinados para fora
    const EST = [[-10, 0.32, -1], [0, 0.04, 0], [10, 0.2, 1]];
    for (const [dx, falta, lado] of EST) {
      const base = pt(cx + dx, TUT_CHAO), topo = pt(cx + dx * 1.35, y0 + 8 + h * falta), larg = 5;
      estipe(base, topo, larg);
      aneis(base, topo, larg, [], 0, 0);
      if (lado) lados_(base, topo, larg, [lado], 8, 22); else lados_(base, topo, larg, [-1, 1], 4, 8);
      const angs = lado ? [-90 + lado * 40, -90 + lado * 85] : [-150, -112, -68, -30];
      for (const g of angs) fronde(topo, rad(g + (rnd() - 0.5) * 10), lado ? 16 + rnd() * 3 : 22 + rnd() * 4);
    }
    // folhas secas caídas no pé
    for (let k = 0; k < 6; k++) { const x = x0 - 6 + rnd() * (w + 12); for (let i = 0; i < 7; i++) corpo.set(x + i, TUT_CHAO - 1 - (i % 3 === 1 ? 1 : 0), i % 2 ? '#8A6A3A' : '#6E522C'); }
  } else {
    // estipe caído atravessado no chão, espetado para cima, com dois brotos espinhentos
    const a = pt(x0 + 2, TUT_CHAO - 3), b = pt(x1 - 2, TUT_CHAO - 4);
    estipe(a, b, 5);
    aneis(a, b, 5, [], 7, 13, true);
    for (const u of [0.3, 0.72]) {
      const p0 = pt(mix(x0, x1, u), TUT_CHAO), p1 = pt(p0.x + (rnd() - 0.5) * 3, TUT_CHAO - 10);
      estipe(p0, p1, 3);
      aneis(p0, p1, 3, [], 0, 0);
      lados_(p0, p1, 3, [-1, 1], 3, 7);
      for (const g of [-140, -90, -40]) fronde(p1, rad(g + (rnd() - 0.5) * 14), 8 + rnd() * 3);
    }
  }
  corpo.contornar(PTU.contorno);
  cam.colar(tras);
  cam.colar(folhas);
  cam.colar(corpo);
  cam.colar(frente);
}
// moitas e samambaias no pé das árvores e na beira do chão (só enfeite, sem colisão)
function tutMoitas(cam) {
  for (let k = 0; k < 70; k++) {
    const x = Math.round(hash(k * 7.7 + 3) * TUT_W);
    if (tutBarranco(x) || tutVala(x) || TUT.perigos.some(p => x > p.ret[0] - 20 && x < p.ret[2] + 20)) continue;
    if (TUT.solidos.slice(4).some(([a, , b]) => x > a - 16 && x < b + 16)) continue;
    const t = new Camada(TUT_W, TUT_H), r = 5 + hash(k) * 7, sem = k * 3.3;
    for (let i = 0; i < 5; i++) {
      const a = -Math.PI * (0.15 + 0.7 * i / 4), L = r * (0.8 + hash(sem + i) * 0.5);
      const ponta = pt(x + Math.cos(a) * L * 1.4, TUT_CHAO + Math.sin(a) * L);
      t.traco([pt(x, TUT_CHAO), lerp(pt(x, TUT_CHAO), ponta, 0.5), ponta], 2.6, i % 2 ? PTU.mataMeio : PTU.mataMeioL);
    }
    t.contornar(PTU.mataMeioS);
    cam.colar(t);
  }
}
// placa do fim: seta de madeira apontando para a direita, com a samaúma desenhada
function tutPlaca(cam, x) {
  const t = new Camada(TUT_W, TUT_H);
  for (let y = TUT_CHAO - 30; y < TUT_CHAO; y++) for (let i = 0; i < 3; i++) t.set(x + i, y, i ? PTU.placaS : PTU.placa);
  const y0 = TUT_CHAO - 42;
  for (let y = 0; y < 14; y++) for (let i = -14; i < 14 + Math.min(y, 13 - y); i++) {
    t.set(x + 1 + i, y0 + y, y === 0 ? PTU.placaL : y === 13 ? PTU.placaS : (y + i) % 9 === 0 ? PTU.placaS : PTU.placa);
  }
  t.contornar(PTU.contorno);
  // samaúma pequenininha na placa
  const sx = x - 3, sy = y0 + 11;
  for (let y = 0; y < 5; y++) t.set(sx, sy - y, PTU.troncoD);
  t.carimbo(['.ggg.', 'ggggg', '.g.g.'], sx - 2, sy - 8, { g: PTU.copaS });
  cam.colar(t);
}

function tutFundo() {
  const cam = new Camada(TUT_W, TUT_H);
  tutCeu(cam);
  tutMataFundo(cam);
  // árvores grandes do fundo (fora dos lugares das lições que usam tronco próprio)
  tutSamauma(cam, 210);
  for (const [x, w, s] of [[560, 14, 3], [800, 18, 4], [1060, 22, 5], [1300, 14, 6], [1470, 20, 7],
    [1650, 16, 8], [1840, 18, 9], [2120, 24, 10], [2300, 16, 11], [2520, 20, 12], [2690, 18, 13], [3172, 22, 14]]) tutArvore(cam, x, w, s * 7.3);
  for (const [x, y1, s] of [[620, 110, 3], [940, 80, 4], [1180, 70, 5], [1560, 100, 6], [1990, 90, 7], [2440, 110, 8], [2620, 70, 9], [2850, 60, 10], [3050, 90, 11]]) tutCipo(cam, x, 0, y1, s);
  tutChao(cam);
  tutMoitas(cam);
  tutTronco(cam);
  tutCupinzeiro(cam);
  tutToco(cam, 900, 207, 10);
  // garrafa no cipó: galho da árvore de 1060 até 1124 e o cipó até a boca da garrafa
  tutGalho(cam, 1068, 1130, 56);
  for (let y = 58; y < 125; y++) cam.set(1110 + Math.round(Math.sin(y * 0.15) * 0.6), y, y % 4 ? PTU.cipo : PTU.cipoS);
  // garrafa no galho: galho da árvore de 1470 até 1388, um pouco abaixo da garrafa
  tutGalho(cam, 1462, 1388, 123, 5);
  for (const p of TUT.perigos) tutEspinheiro(cam, p.ret, p.id.length * 3.1);
  tutPlaca(cam, TUT.saida - 6);
  return cam;
}

/* ---------- garrafas (quadros soltos; a base fica no centro de baixo) ---------- */
// garrafa de vidro em pé, 8×18, com rolha; racha = 0, 1 ou 2
function garrafaPx(cam, x, y, racha = 0, deitada = false) {
  const g = nova();
  const linhas = [
    '..rr..', '..RR..', '..vv..', '..vv..', '.vvvv.', 'vvvvvv', 'vlvvvv', 'bbbbbB', 'bmmmmB', 'bbbbbB', 'vlvvvs', 'vlvvvs', 'vvvvvs', 'vvvvvs', 'vvvvss', '.ssss.'
  ];
  const mapa = { r: PTU.rolha, R: PTU.rolhaS, v: PTU.vidro, l: PTU.vidroL, s: PTU.vidroS, b: PTU.rotulo, B: PTU.rotuloS, m: PTU.rotuloM };
  linhas.forEach((l, j) => [...l].forEach((ch, i) => {
    if (!mapa[ch]) return;
    if (deitada) g.set(x - 8 + (15 - j), y - 6 + i, mapa[ch]);
    else g.set(x - 3 + i, y - 16 + j, mapa[ch]);
  }));
  // brilho e rachaduras
  if (!deitada) { g.set(x - 2, y - 10, PTU.vidroLL); g.set(x - 2, y - 9, PTU.vidroLL); }
  else { g.set(x - 3, y - 5, PTU.vidroLL); g.set(x - 2, y - 5, PTU.vidroLL); }
  const rachas = [[[0, -8], [1, -7], [1, -6], [2, -5]], [[-1, -4], [0, -3], [-1, -2], [1, -11], [0, -12]]];
  for (let k = 0; k < racha; k++) for (const [dx, dy] of rachas[k]) {
    if (deitada) g.set(x - dy - 8, y + dx - 3, PTU.vidroLL); else g.set(x + dx, y + dy, PTU.vidroLL);
  }
  g.contornar(PTU.contorno);
  cam.colar(g);
}
// garrafão de vidro com a barriga redonda e a palha trançada embaixo, ~26×34
function garrafaoPx(cam, x, y) {
  const g = nova(), cy = y - 13, r = 13;
  g.disco(x, cy, r, PTU.vidro);
  for (let yy = cy - r - 9; yy < cy - r + 2; yy++) for (let i = -3; i <= 3; i++) g.set(x + i, yy, i < -1 ? PTU.vidroL : i > 1 ? PTU.vidroS : PTU.vidro);
  for (let i = -3; i <= 3; i++) { g.set(x + i, cy - r - 10, PTU.rolha); g.set(x + i, cy - r - 11, PTU.rolha); }
  for (const [px, py] of g.pixels()) {
    if (g.get(px, py) !== PTU.vidro) continue;
    const dx = px - x, dy = py - cy;
    if (dy > -2) g.set(px, py, (Math.floor(px / 2) + Math.floor(py / 2)) % 2 ? PTU.palha : (dy > 8 || dx < -9 ? PTU.palhaS : PTU.palhaL));
    else if (dx < -6 || dy < -10) g.set(px, py, PTU.vidroL);
    else if (dx > 6) g.set(px, py, PTU.vidroS);
  }
  for (let i = -r; i <= r; i++) g.set(x + i, cy - 2, PTU.palhaS);
  // rótulo claro no peito do garrafão
  for (let yy = cy - 9; yy <= cy - 5; yy++) for (let i = -5; i <= 5; i++) if (g.get(x + i, yy)) g.set(x + i, yy, yy === cy - 7 && Math.abs(i) < 4 ? PTU.rotuloM : i > 3 ? PTU.rotuloS : PTU.rotulo);
  for (const [dx, dy] of [[-8, -11], [-7, -12], [-6, -10]]) g.set(x + dx, cy + dy, PTU.vidroLL);
  g.contornar(PTU.contorno);
  cam.colar(g);
}
// quebrando: cacos voando e caindo, respingos verdes (u de 0 a 1); n cacos conforme o tamanho
function quebraGarrafaPx(cam, x, y, u, tam = 1, deitada = false) {
  const n = Math.round(9 * tam), cy = deitada ? y - 4 : y - 8 * tam;
  for (let k = 0; k < n; k++) {
    const a = -Math.PI * (0.1 + 0.8 * hash(k * 3.7)), v = (14 + hash(k * 1.9) * 22) * Math.sqrt(tam);
    const px = x + Math.cos(a) * v * u * (hash(k) > 0.5 ? 1 : -1), py = cy + Math.sin(a) * v * u + 40 * u * u;
    if (py > y + 2) continue;
    const cor = k % 4 === 0 ? PTU.vidroLL : k % 3 === 0 ? PTU.vidroS : k % 5 === 0 ? PTU.palha : PTU.vidro;
    cam.carimbo(k % 2 ? ['cC'] : ['c', 'C'], Math.round(px), Math.round(py), { c: cor, C: PTU.vidroS });
  }
  // nuvenzinha de respingo no começo
  if (u < 0.5) for (let k = 0; k < 8 * tam; k++) {
    const a = k / (8 * tam) * TAU, r = (3 + u * 14) * tam;
    if (hash(k + u * 10) < 0.7) cam.set(x + Math.cos(a) * r, cy + Math.sin(a) * r * 0.7, u < 0.25 ? PTU.vidroLL : PTU.liquido);
  }
  // estrelinha branca do estouro
  if (u < 0.2) cam.carimbo(['..w..', '..w..', 'wwWww', '..w..', '..w..'], x - 2, Math.round(cy) - 2, { w: PTU.vidroLL, W: '#FFFFFF' });
}

/* ---------- exportar ---------- */
function exportarTutorial() {
  const base = (fn) => { const cam = nova(); fn(cam, C0.x, C0.y); return cam; };
  // garrafa em pé e deitada: três estados (inteira, rachada, bem rachada) e a quebra, na mesma caixa
  const QUEBRA = [0, 0.1, 0.22, 0.36, 0.52, 0.7, 0.88];
  efeitosJuntos('tutorial', [
    ['garrafa', [0, 1, 2].map(r => base((c, x, y) => garrafaPx(c, x, y, r))), 1, false, 'estados: inteira, rachada, bem rachada (o jogo escolhe pelo golpe)'],
    ['garrafa_quebra', QUEBRA.map(u => base((c, x, y) => quebraGarrafaPx(c, x, y, u))), 16, false]
  ]);
  efeitosJuntos('tutorial', [
    ['garrafa_deitada', [0, 1, 2].map(r => base((c, x, y) => garrafaPx(c, x, y, r, true))), 1, false, 'estados: inteira, rachada, bem rachada'],
    ['garrafa_deitada_quebra', QUEBRA.map(u => base((c, x, y) => quebraGarrafaPx(c, x, y, u, 1, true))), 16, false]
  ]);
  efeitosJuntos('tutorial', [
    ['garrafao', [base((c, x, y) => garrafaoPx(c, x, y))], 1, false, 'só quebra com o especial'],
    ['garrafao_quebra', [0, 0.08, 0.16, 0.26, 0.38, 0.5, 0.64, 0.8, 0.94].map(u => base((c, x, y) => quebraGarrafaPx(c, x, y, u, 2.2))), 16, false]
  ]);
  // redemoinhos do Saci (saci_px.js): os dois da luta (rasteiro, para pular; no ar, para abaixar)
  // e o que pega o Curupira que deixou garrafa inteira. A base fica no centro de baixo.
  // os da luta mais cheios (perigo tem que se ler de longe); o que pega o Curupira deixa ele aparecer
  const giro = (forca, poeira, cheio) => Array.from({ length: 8 }, (_, k) => base((c, x, y) => redemoinhoInteiroPx(c, x, y, k / 12, forca, poeira, cheio)));
  efeito('tutorial', 'redemoinho_baixo', giro(0.42, true, 0.85), 12, true, [C0.x, C0.y], 'luta do Saci: rasteiro, o Curupira pula');
  efeito('tutorial', 'redemoinho_alto', giro(0.5, false, 0.85), 12, true, [C0.x, C0.y], 'luta do Saci: no ar, o Curupira abaixa');
  efeito('tutorial', 'redemoinho_puxa', giro(1.15, true, 0.55), 12, true, [C0.x, C0.y], 'pega o Curupira e leva de volta para a garrafa');
  saida.tutorial = { fundo: png(tutFundo().paraTela()), dados: { tamanho: [TUT_W, TUT_H], chao_y: TUT_CHAO, escala_no_jogo: 4, ...TUT } };
}
