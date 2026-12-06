# Pendências da dupla

O que um deixou para o outro conferir ou decidir. Quem resolver um item apaga ele daqui
no mesmo commit. Quem deixar algo pendente para o outro, anota aqui.

## Para o Arthur conferir no editor

- **Pixel art ligada nas cenas pelo Claude**, a pedido do Eduardo ("não precisa esperar o
  Arthur"). Se o editor estiver aberto, clicar em "Recarregar" (não em "Salvar novamente").
  - Mudaram: `curupira`, os 4 chefes, `level1..4`, os projéteis e efeitos dos chefes,
    `projectile_base`, `projetil_bola_de_fogo` e `projetil_instinto_selvagem`. O guia está
    em `docs/tdd.md`, seções 9 e 10.
  - Na segunda rodada mudaram também os ataques ganhos (feitiço, bolhas, poção, canhão e os
    respingos), o menu e as outras telas (tema, fonte, fundo), as caixas de dano dos chefes e
    a hurtbox do Curupira.
  - Na terceira rodada, a pedido do Eduardo: os fundos de Mula, Cuca e Boto foram refeitos
    (16 quadros num laço de 2 s) e a areia do Boto ficou mais estreita, com paredes nas
    beiras (`LimiteAreia*` no `level3`, layer 6 `limite_arena`; o corpo do Curupira agora tem
    máscara 33).
  - Na quarta rodada, a Cuca foi redesenhada de novo. O Eduardo escolheu a versão 3 entre os
    rascunhos (`art/pixel/rascunhos/`): cabeça de jacaré menor com a boca inteiriça, sem
    batom, e um sobretudo ameixa de gola alta com forro vermelho. O chip vai cravado no peito
    e há uma luz vermelha na faixa de metal do chapéu, que se apaga quando o chip salta na
    derrota. A célula da folha agora é 134×120.
  - Os `*_frames.tres` são gerados por script (`art/pixel/gerar_spriteframes.gd`). É exceção
    à regra do `CLAUDE.md` (SpriteFrames é do Arthur): mudar o desenho no gerador e gerar
    de novo, em vez de editar à mão.
  - As cenas novas usam `ext_resource` só com caminho; o Godot completa os `uid` ao salvar.
- **Caixas de dano.** Ajustadas à arte nova pelo Claude. Conferir com
  `Debug > Visible Collision Shapes`:
  - **Chefes:** `Hurtbox` e `Contato` agora acompanham a pose (a `caixa` de cada animação no
    `.json`). O tamanho é uma fração do desenho, `fracao_hurtbox` e `fracao_contato` no
    `.tres` de cada chefe. A Máquina continua com as caixas fixas no `Nucleo`.
  - **Curupira:** a hurtbox ficou um pouco menor que o corpo (raio 24, altura 172).
  - **Ataques:** `onda_fogo_mula` mais larga (100×72) e `pocao_cuca` com raio 18.
- **Teste de cada luta (F6).** Nada da pixel art foi visto rodando; só passou no teste
  headless (`game/testes/teste_lutas.gd`), que não acusa erro de script. Rodar `level1..4`
  e observar:
  - a âncora: os pés no chão (y = 340) e o Boto na linha d'água;
  - no Boto: o Curupira para nas beiras da areia, os tiros passam até o Boto na água e o
    salto do Boto ainda cai na água do outro lado;
  - a Cuca nova: a garra erguida e apontando no feitiço do céu, a poção da mão, as notas da boca, o
    bote deitada e, na derrota, o chip saltando do peito e a luz do chapéu apagando;
  - os tiros saindo da mão do Curupira nas 8 direções, dos dois lados, agachado e no ar;
  - o HUD novo: a barra do chefe enchendo na entrada, o rastro claro a cada golpe, os
    entalhes das fases, o nome do chefe cabendo na tela (o do Boto é o mais longo); o
    coração tremendo ao levar golpe, o retrato mudando de cara e a onça acendendo com o
    especial cheio;
  - os tiros dos chefes saindo do lugar certo: bola da boca da Mula, bolas do céu da Cuca no alto, na diagonal do Curupira, jato do bico do Boto, laser da lente da Máquina;
  - a dificuldade: trocar Normal/Expert no painel do mapa (←/→) e conferir as fases. Mula, Cuca e
    Boto sem troca de fase nas duas (ver "Expert com uma fase só"). A Máquina não tem dificuldade
    (ver "Máquina com duas vidas");
  - a transição: o chefe termina o ataque, a tela treme e clareia, os tiros dele somem, ele faz
    a animação de 2 s (continua levando dano) e volta com um combo que tem o ataque novo;
  - a ordem dos ataques variando (não alterna mais A/B) e os combos (dois ataques emendados);
  - o golpe no chefe: pisca branco, faísca onde o tiro bateu, um tranquinho e, parado entre
    ataques, a pose de susto. No Curupira: pisca branco, tela treme e pose de dano;
  - Mula e Cuca: depois da investida e do bote, ficam do outro lado (não voltam de costas) e os
    ataques seguintes saem espelhados. Na transição, a Mula empina e a caixa dela cresce;
    conferir se encostar nela ali é justo;
  - Boto: o jato sempre baixo (pular; ver "Ajustes do Arthur" abaixo); o chapéu ora
    baixo→alto, ora alto→baixo;
  - **os avisos dos ataques** (pedido do Eduardo: "não dá pra saber onde vai cair", e depois
    "o quadradão deixa muito fácil"). Saíram as faixas listradas; o aviso é a pose do chefe.
    Conferir em cada luta:
    - Mula, investida: ela agacha e raspa a pata da frente na terra duas vezes, jogando terra
      para trás, e só então corre. Ver se dá para reconhecer a pose a tempo de pular ou dar dash;
    - Mula, meteoros: um brilho pequeno no alto da tela, em cima de onde cada pedra vai cair,
      que cresce e pisca mais rápido, e a pedra saindo dele. Ver se dá para enxergar o brilho
      no fundo de fogo e se ele não fica atrás da barra de vida do chefe;
    - Cuca, Canção de ninar: as notas vêm soltas, graves (laranja, pular) ou agudas (azul,
      abaixar). A antiga não dava para desviar. Agora são as 11 notas de "Nana neném, que a Cuca
      vem pegar" (pedido do Eduardo), uma por sílaba: sol mi fá sol | sol sol lá sol fá mi ré.
      Cada uma toca a nota dela (`cuca_nota_d5` a `cuca_nota_a5`, lote 8 do gerador de áudio).
      Sol e lá vêm agudas e ré, mi e fá graves (`nota_aguda_desde` = "G5"), então a sequência é
      sempre a mesma: aguda, grave, grave, aguda ×5, grave ×3. Antes eram 6 notas sorteadas. São
      ~7,7 s de notas (11 × 0,7 s, `intervalo_notas`). **Não foi combinado:** quais notas são
      agudas e o ritmo igual entre as notas (a canção tem ritmo próprio). A diferença de altura
      entre grave e aguda ficou pequena de ouvido (fá → sol), então quem avisa é a cor e a altura
      da nota. Ver se dá para reconhecer a canção, se a sequência fixa não ficou fácil (decorada)
      ou longa demais, e se as notas soam bem por cima da música;
    - Boto, jato (pedido do Eduardo: "o jato sai torto" e "não faz sair aquela linha"): sem
      linha. Ele afunda na água até o bico ficar na altura do jato (o baixo deixa só a cabeça
      de fora), a água sai do bico fina e vai crescendo, e o jato sai reto. Ver se dá para ler
      alto/baixo pela altura dele a tempo, e se ele volta para a linha d'água no fim;
    - Boto, chapéu (pedido do Eduardo: "tira o risquinho do chapéu"): sem linha. Ele tira o
      chapéu da cabeça com a nadadeira, puxa o braço para trás e segura, tremendo; ao mesmo
      tempo afunda (ida baixa, só a cabeça e o braço de fora) ou sobe (ida alta). Ver se dá para
      ler a altura pela pose a tempo, se o chapéu sai reto da nadadeira e se ele volta para a
      linha d'água depois de jogar;
    - Boto, rasante (novo): deita para a frente e bate a cauda espirrando água, e atravessa
      baixo e deitado. Ver se dá para diferenciar do mergulho do salto por cima (que afunda
      reto) a tempo de abaixar, e se abaixar no controle é confortável;
    - Máquina: a linha do laser seguindo e travando, e a da varredura;
    - os outros ataques sem marca nenhuma: se a pose de aviso de cada um basta;
    - se os avisos mais longos deixaram as lutas fáceis demais. Os valores antigos estão no
      TDD 8.3.
  - a água em volta do Boto (pedido do Eduardo: "não ficar uma água estática"): anéis abrindo,
    espuma no corpo e gotinhas, azul na margem esquerda e barrenta na direita; respingo quando
    ele afunda, sobe e na saída e chegada do salto. Ver se os anéis aparecem na faixa clara da
    linha d'água e se a espuma não fica estranha quando ele sai da água na transição;
  - **arena do Boto como o mapa novo** (pedido do Eduardo): a margem esquerda (rio Negro) está
    toda desmatada até o horizonte, com terra pelada, marcas de trator, tocos, troncos caídos,
    toras empilhadas e duas árvores mortas no lugar dos buritis (`margemDesmatadaPx` em
    `arenas_px.js`). A mata ficou só do lado do Solimões. Sem mata escondendo a curva, o rio
    agora vai largo até o horizonte, o Solimões longe reflete o céu (antes parecia areia), a mata
    do fundo é só copas (saiu o bloco liso com árvores em cima) e saiu a ponta de areia atrás da
    península. Ver se os tocos não confundem com alguma coisa da luta;
  - **a água que o Boto cospe tem a cor do rio do lado dele:** escura do Negro na margem
    esquerda e barrenta do Solimões na direita. Vale para o jato, a água crescendo no bico, a
    bola no bico do aviso (`aviso_jato_azul` na folha) e as bolhas do salto (cor da margem de
    onde ele saltou). Os desenhos são `*_azul` e `*_barro` em `boto/efeitos/`. Ver se o jato
    escuro se lê bem em cima do rio Negro;
  - **mais acertos do Boto** (pedido do Eduardo, passou no teste das lutas e no
    `verificar_desvio.gd`, mas ninguém jogou):
    - saiu o brilho azul de aviso do Boto (só dele): ele pintava de azul a água no bico, os
      respingos e o próprio Boto. O aviso é só a pose. Ver se ainda dá para ler os ataques;
    - toda água desenhada no corpo dele (espiráculo sem o chapéu, respingos da troca de fase e da
      derrota) agora tem a cor da margem: as animações com água saem duas vezes na folha, a normal
      (Solimões) e a `_azul` (Negro), e o `boto.gd` escolhe pelo lado (`animacao()`);
    - beijos: antes do bico, ele fica ~1 s olhando o Curupira com olho de coração, a nadadeira no
      peito e coraçõezinhos subindo (`BOTO_APAIXONADO` em `chefes_px.js`). O aviso dos beijos ficou
      mais longo (de 0,6 para ~1,4 s, quem manda é a animação);
    - salto por cima: ele toma ar e afunda inteiro; a água estufa, borbulha e solta um esguicho
      baixo em cima dele (`agua_borbulha_*`) e ele sai lá do fundo para o arco de sempre (em 10%
      do caminho, ainda em cima da água). Ver se dá para ler a borbulha a tempo;
    - rasante: deita na diagonal (45°, bico apontando para onde vai sair) e afunda até só a cabeça
      ficar de fora, com a cauda espirrando atrás. Ver se diferencia bem do mergulho inteiro;
  - Boto mais difícil (pedido do Eduardo):
    - salto por cima: cinco bolhas mais rápidas e balançando mais. Ver se ainda dá para passar
      entre elas;
    - corações: perseguem o Curupira com curva larga e ondulando. O que encosta encanta por
      1 s: o Curupira fica rosa, sobem coraçõezinhos e ele é puxado para o lado do Boto, sem
      andar, abaixar nem dar dash (pula e atira). Ver se é divertido e se dá para despistar;
    - o `verificar_desvio.gd` não acha desvio nos combos que começam com `beijos` quando o
      Curupira está colado na água (x = 480), mas o robô não atira. Se no F6 também for
      injusto, baixar `curva_beijo` ou `quantidade_beijos` (`boto.tres`) ou subir o atraso
      desses combos;
    - para forçar uma forma: `chance_rasante` e `chance_chapeu_invertido` em 0 ou 1 no
      `boto.tres`;
  - se pular por cima dos ataques rasteiros e correr por baixo do salto do Boto é confortável
    no controle. O `verificar_desvio.gd` achou desvio sem dash para todos os ataques sozinhos,
    mas ele joga como um robô;
  - os ataques ganhos: com o **modo de teste** ligado (Opções, só rodando pelo Godot) todos já
    aparecem no painel do mapa, e a Máquina também. Desligado, vale a progressão de verdade.

- **Mapa do mundo (F6 em `scenes/mapa.tscn`)**, pedido do Eduardo: escolher o chefe andando até
  ele, como no Cuphead. A entrada do Boto agora pega a ponta da praia inteira (raio 44, era 16;
  pedido do Eduardo: chegando na ponta não entrava). Ver se dá para entrar de qualquer lado da
  ponta e se, depois de vencer, ainda dá para conversar com o Boto ali perto. Novo Jogo e Continuar levam ao mapa; vitória, derrota e pausa da luta
  voltam para ele. Passou no `game/testes/teste_mapa.gd`, mas ninguém jogou. Observar:
  - se andar no controle e no teclado é gostoso (velocidade em `dados/mapa/mapa_ajustes.tres`) e se
    o Curupira vira certo nas 8 direções, sem a de lado ficar bugada;
  - se ele passa atrás das árvores quando está acima do tronco e na frente quando está abaixo, e se
    não fica preso nas beiras (água, mata, troncos, cerca);
  - as quatro entradas: na beira da mata em chamas (Mula), na beira da mata da Cuca, com o
    caldeirão e a luz verde ao lado, na ponta da praia do encontro das águas (Boto) e na porta do
    prédio (Máquina). Aparece o nome e "A / Espaço: entrar". Os becos para dentro da mata da Mula e
    da Cuca saíram (pedido do Eduardo: "tira essas covas"; neles dava para sair do raio e não
    conseguir mais entrar na luta);
  - o painel: ataques, dificuldade, "Lutar!" e "Voltar ao mapa" (B também fecha). Depois da luta, o
    Curupira volta para a frente da área, e a bandeira aparece na área vencida;
  - o portão da empresa: com o modo de teste ligado ele já vem aberto, sem barreiras. Desligado, o
    portão vem com cadeado, as barreiras e o aviso "Portão selado" (ver "Barreiras" abaixo).
  - **Mapa refeito** (pedido do Eduardo: "o Curupira tá grande perto das árvores", "o píer do Boto
    não faz sentido"). Agora tem 1440×810, três telas de 480×270, e a câmera segue o Curupira com
    a mesma escala de antes. Conferir:
    - se as árvores maiores e da Amazônia (castanheira, embaúba, açaí, buriti, samaúma no centro)
      ficaram na proporção certa com o Curupira, e se a copa fica meio transparente quando ele
      passa atrás;
    - a velocidade, que subiu de 64 para 84 (`mapa_ajustes.tres`);
    - o encontro das águas: o Rio Negro escuro e o Solimões barrento correndo lado a lado sem se
      misturar, e a praia de areia branca onde fica a entrada do Boto;
    - a camada `frente` saiu: o que passa na frente do Curupira agora é objeto com `z` no
      `dados.json`. Ver se nada ficou atrás dele que devia ficar na frente (fumaça, névoa);
    - o fundo tem 16 quadros de 1440×810. Se pesar na memória, dá para baixar para 8 no gerador.
  - **Mapa todo com árvore** (pedido do Eduardo). Saíram os blocos de mata de árvores pequenas;
    agora o mapa inteiro tem árvores do tamanho normal, e arbustos só na beira. Conferir:
    - a samaúma maior, numa clareira pequena de terra onde as trilhas se juntam, e as quatro placas
      em volta com a seta e o desenho da área (caldeirão, fábrica, fogo e boto). Ver se a seta aponta
      para o lado certo;
    - **as sapopemas refeitas** (pedido do Eduardo: "as raízes é uma continuação da árvore", "não
      tem que ser reta"). Tronco e raízes agora são um relevo só (`baseSamaumaPx` em `mapa_px.js`):
      tábuas finas e altas que saem do tronco e descem em curva, serpenteando, algumas com um galho
      de tábua. A cor vem da inclinação de cada ponto, então a luz, a sombra funda entre as tábuas e
      os riscos da casca seguem a forma de cada raiz. A casca ficou cinza-amarronzada (como a da
      samaúma de verdade), com musgo no pé. O pé que bloqueia cresceu (`pe: [30, 9]`) para o
      Curupira não pisar nas tábuas. Ver se as tábuas da frente não escondem o Curupira de um jeito
      estranho quando ele passa do lado delas;
    - se dá para andar entre as árvores sem ficar preso e se a copa fica translúcida quando o
      Curupira passa atrás. O espaço entre os troncos é `ESPACO_ARV` (e `ESPACO_ARV_CUCA`) em
      `mapa_px.js`;
    - **a Cuca mudou de lugar:** a trilha termina na beira da floresta dela, e o caldeirão fica lá
      no fundo, sem trilha, com a mata fechada em volta (o feixe de luz saiu, a pedido do Eduardo).
      Só uma janelinha nas copas deixa ver o caldeirão e o brilho verde no chão. A floresta da Cuca
      dá para andar (com névoa por cima). Ver se é gostoso de procurar ou se fica perdido demais;
    - a mata mudando: para a Cuca, árvores tortas e escuras com barba-de-velho; para a Mula,
      cinzas de fumaça (ficam verdes depois de vencer a Mula), árvores peladas com brasa no chão
      queimado e castanheiras pegando fogo na mata em chamas; em volta da empresa, tudo derrubado
      (só tocos e troncos no chão); perto dos rios, buritis, açaís e embaúbas;
    - as árvores repetem 10 desenhos de cada tipo (para o atlas não crescer). Ver se a repetição
      chama atenção;
    - são uns 1520 objetos no mapa. Ver se o mapa roda liso;
    - **a beira de baixo** (pedido do Eduardo: "embaixo fica um bagulho vazio"): a mata continua
      para fora do mapa, com fileiras de árvores com o pé até 78 px abaixo da beira
      (`ALEM_DE_BAIXO` em `mapa_px.js`). A última coisa que se vê embaixo são as copas. Os arbustos
      da beira de baixo saíram (pedido do Eduardo: "o limite do mundo é as próprias árvores"); os
      lados e o topo continuam com eles. Ver se dá para entender onde acaba o mapa embaixo;
    - **Curupira atrás das árvores** (pedidos do Eduardo: atrás de várias ele sumia; depois as
      árvores ficaram transparentes demais; o tronco não pode ficar transparente; e os troncos
      redesenhados por cima ficaram "flutuando"). Agora é um **furo na copa** em volta dele, como
      em muitos jogos vistos de cima: só a parte da copa perto do Curupira fica transparente e vai
      voltando aos poucos até ficar inteira. No meio do furo ainda se veem as folhas: somando todas
      as copas por cima dele, aparece 55% do que está atrás (`FURO_VISIVEL`; cada copa fica com a
      transparência que dá esse total, contando quantas têm folha em cima do corpo); o resto da árvore não muda. Só as árvores da
      frente dele abrem o furo, e o tronco nunca (o gerador mede onde a copa começa em cada árvore:
      `linhaDoTronco` em `exportar.js`, "tronco" no `dados.json`). Atrás de várias copas todas abrem
      o furo no mesmo lugar, então ele continua aparecendo, e pelo furo se veem os troncos das
      árvores logo atrás dele. Saíram a cópia do Curupira por cima das copas e os troncos
      redesenhados. Tamanho, força e velocidade: `FURO_*` em `cenario_mapa.gd`; o shader é o
      `copa_mapa.gdshader`. Ver andando pela mata fechada se o furo é grande o bastante, se a borda
      suave fica bonita e se em alguma árvore a linha do tronco caiu errada.
    - **a terra perto da ponte** (pedido do Eduardo: "a terra bugada"): a terra arrasada em volta
      da fábrica não tem mais o canto reto. O contorno sai do ruído, com a grama rareando num
      pontilhado, e na margem de cá da ponte há tocos e um tronco caído, fora da trilha;
    - **mais acertos do Eduardo:** a mata da beira de baixo perto do fogo virou árvores peladas, como
      na queimada (antes eram copas cinza). Na beira do mapa em volta da fábrica saíram os arbustos e
      entraram pilhas de toras cortadas. As praias não cortam mais reto onde começam: vão afinando
      até sumir coladas no rio, e a areia entra aos poucos na grama num pontilhado;
    - a queimada agora fica cheia de árvores peladas (mais juntas que as outras, `ESPACO_ARV_QUEIM`),
      até perto da entrada da Mula. Ver se a Mula libertada não fica escondida atrás delas.
  - **Trilhas no jeito de cada área** (pedido do Eduardo). A troca vem em manchas, da metade da
    trilha em diante (`TRILHA_TEMA` em `mapa_px.js`). Conferir:
    - Mula: a terra vai virando cinza de cinzas, com uma brasa ou outra perto do fogo;
    - Boto: vai virando areia branca até a praia;
    - Cuca: chão de musgo escuro e uma névoa verde rente ao chão que engrossa perto da floresta e some
      depois de vencer a Cuca. Ver se a névoa aparece bem no jogo (é pontilhada);
    - Máquina: um tronco grande caído atravessado na trilha antes da ponte. Ele **bloqueia**: dá para
      contornar pelas pontas (o `teste_saci.gd` confere). Some quando o gorro volta para o Saci (ver
      "Gorro (segredo)"). Ver se contornar é óbvio e não irrita;
    - depois da ponte, uma calçada de pedra com meio-fio e postes de luz até o portão (sem poste na
      frente do portão nem colado na cerca).
  - **OGIREP grandona** (pedido do Eduardo: "o prédio, as grades e os postes são minúsculos perto
    das árvores", "a árvore central é maior que o prédio"). Passou no `teste_mapa.gd` e foi visto em
    print do jogo, mas ninguém andou por lá. Tudo no `mapa_px.js`:
    - a área toda cresceu: a cerca vai de x 1046 a 1414 com a frente em y 332 (era 1072–1380, y 285)
      e a calçada corre junto dela até o portão. A entrada, o aviso do portão e o fim da trilha da
      Máquina mudaram junto (`CERCA`, `PORTAO`, `ENTRADAS.maquina`, `TRILHAS.maquina`);
    - **cerca** com 52 px (era 20; o Curupira do mapa tem 39), postes grossos a cada 16 px, rolos de
      arame farpado maiores, placas de alta tensão e de proibido e câmeras no alto de alguns postes.
      O portão (64 px de largura, 50 de altura, com cadeado) fica entre dois pilares de concreto com
      luz vermelha. A placa dos selos subiu para cima dos pilares, com os símbolos em dobro;
    - **postes** com 58 px (eram 26), de aço com a faixa vermelha e luminária dos dois lados, e duas
      torres de holofote nos cantos do pátio;
    - **sede em três blocos**: o salão dos servidores atrás (telhado com resfriadores, ventoinhas e
      caixa d'água; a fachada com as luzinhas), as duas alas de data center (grelhas, docas de carga,
      porta de emergência, chaminés listradas) e a torre no meio, com o olho vermelho da IA, a parede
      de vidro, o letreiro OGIREP, a marquise e o saguão. O olho pulsa, as ventoinhas giram e as
      luzinhas piscam (no `mapaQuadro`, junto com a luz da antena);
    - **a câmera sobe 96 px perto da cerca** (`CAMERA_OGIREP`, exportado como `camera` no
      `dados.json`; `desvio_camera` no `cenario_mapa.gd`). Sem isso o olho e o letreiro ficam fora da
      tela: com a câmera no Curupira, ela mostra só 135 px acima dele. Por isso a torre não pode
      passar de y ≈ 110. Ver se a câmera subindo e descendo ao chegar na calçada não incomoda e se o
      Curupira não fica baixo demais na tela;
    - o arco de fumaça da Cuca ficou mais largo e mais raso (`FRENTE_FUMACA` = 20), para a calçada
      passar na frente dele;
    - ver se o tamanho convence perto da samaúma, se dá para ler as placas do portão e se as
      chaminés e o telhado de trás aparecem bem andando pelos lados da cerca.
  - **Barreiras no caminho da Máquina** (pedido do Eduardo: mostrar que precisa derrotar os chefes).
    Cada ser preso fecha o caminho de um jeito, e a barreira some quando ele é libertado:
    - Boto: o rio Negro alagou a ponte (só sobram os postes do corrimão, com espuma). **Bloqueia** o
      meio da ponte, que é a única passagem para a fábrica (`barreiras` no `dados.json`). Chegando
      perto: "A ponte está alagada / Liberte o Boto para o rio baixar";
    - Mula: uma fileira de fogo na frente do portão;
    - Cuca: uma névoa verde alta e densa num arco deitado no chão, em volta do portão e do fogo (sai
      da cerca de um lado, passa na frente das chamas e volta), com cipó com espinho nas grades e
      faíscas verdes. Antes ela subia do portão e parecia a fumaça do fogo (pedido do Eduardo). O
      tamanho do arco é `FRENTE_FUMACA` e `RX` em `magiaPortaoMapa`;
    - em cima do portão, uma placa com o fogo, o caldeirão e o boto. O símbolo fica aceso enquanto
      falta libertar e apaga (cinza, com um risco verde) depois. O aviso do portão diz quem falta
      ("Portão selado / Falta libertar a Mula e a Cuca").
    Fogo e magia ficam no portão, que já bloqueia até os três serem libertados. Para testar, pôr
    fases em `concluidas` no `game_state.gd`. Ver se dá para entender o que cada barreira quer dizer,
    e se o fogo e a fumaça juntos no portão não ficam confusos.
  - **Áreas que mudam e criaturas que conversam** (pedido do Eduardo). Para testar sem lutar, pôr
    as fases em `concluidas` no `game_state.gd` (ou vencer as lutas):
    - antes de vencer: mata da Mula pegando fogo, com brasas e fumaça; névoa e a luz verde no
      caldeirão da Cuca; o Boto de olho vermelho no encontro das águas;
    - depois de vencer: a mata da Mula apagada com brotos e as árvores rebrotando; a névoa some; e
      a criatura aparece livre, sem o chip, perto da sua área. As criaturas estão na mesma
      proporção do combate (reduzidas para 39/52, a razão entre o Curupira do mapa e o da luta);
    - chegar perto dela, por qualquer lado, mostra "A / Espaço: conversar" (o raio agora conta da
      criatura, e não de um ponto na frente dela). A conversa trava o Curupira, escreve letra
      por letra (A completa e depois avança, B fecha) e solta ele no fim;
    - as falas estão em `dados/mapa/conversa_mula.tres`, `conversa_cuca.tres` e
      `conversa_boto.tres` (uma fala por linha, "Quem: texto"), para trocar pelo inspetor.
- **Máquina com duas vidas e sem dificuldade (F6 em `level4`)**, pedido do Eduardo. Passou no
  `game/testes/teste_maquina.gd` e no teste das lutas, mas ninguém jogou:
  - no painel do mapa, a dificuldade dela é "Calculada / Ajustada para a sua derrota. Alterar é desnecessário." e A ou
    ←/→ não trocam (textos em `texto_dificuldade` e `detalhe_dificuldade` no `maquina.tres`). Os
    outros chefes continuam com Normal/Expert. Vencer a Máquina nunca marca "Expert";
  - a barra mostra só a primeira vida, sem entalhe: 800 (`vida` no `maquina.tres`; pedido do
    Eduardo, era 1000 para testar);
  - **a falsa derrota** (pedido do Eduardo). Quando a primeira barra zera: o ataque para no meio,
    os tiros somem, a tela treme e clareia e ela quebra (animação `transicao`: o painel estoura e
    cai). Ao mesmo tempo as luzes da sala piscam forte, o fundo escurece e entram duas luzes de
    alarme vermelhas no teto, pulsando alternadas; até o fim da luta a sala fica escura e
    avermelhada, com uma piscada de vez em quando (`alarme_maquina.gd`, montado por código, sem
    arte). Os tiros continuam batendo nela (pisca, faísca, enchem o especial), mas ela não perde
    vida. Depois ela **desliga** por 1 s (`tempo_desligada`): para, escurece e afunda um pouco. O
    olho acende mais forte (um brilho vermelho pulsando em volta da lente), a barra enche de novo
    com 1200 (`vida_segunda_fase`; era 1500) e ela fala "Boa sorte, Curupira." num balão vermelho
    (`fala_maquina.gd`). Só então volta a atacar. São uns 6 s ao todo. Ver se a "morte" convence,
    se fica claro que ela voltou e se a sala escura não atrapalha enxergar os tiros;
  - **fala no começo da luta:** "Iniciando protocolo de limpeza da floresta." Essa frase foi ideia
    do Claude, não foi combinada: trocar ou deixar vazio em `fala_inicio` (e a da volta em
    `fala_segunda_vida`, no `maquina.tres`);
  - **segunda vida mais difícil** (números combinados com o Eduardo, no `maquina.tres`):
    - **trilho:** entre um ataque e outro, 50% de chance de ela atravessar a arena a 800 px/s e
      parar no espelho do lado onde estava (`chance_trocar_lado`, `velocidade_trilho`). Os ataques
      saem para o lado certo. Ver se encostar nela quando passa é justo (o contato vai junto);
    - **piso traiçoeiro:** 3 ondas (`ondas_pistoes_segunda_vida`; na primeira vida, 2). Cada onda
      sai de uma parede sorteada, uma por vez, nas duas vidas (pedido do Eduardo; antes, na segunda
      vida as duas paredes soltavam juntas e as ondas se cruzavam). Ver se dá para ler de que lado
      vem cada onda a tempo;
    - **drones (ataque novo):** 3 drones, um a cada 0,6 s, saem dos alçapões do teto, ficam 0,5 s
      parados piscando e voam a 550 px/s na direção do Curupira, corrigindo devagar (70°/s). Explodem
      no chão, na parede ou nele (raio 80, 1 golpe). O tiro não derruba; o dash passa direto. Desenho
      novo no gerador (`dronePx` em `chefes_px.js`, `drone_*` na folha de efeitos). Os sons são os
      das bombas (`maq_aviso_bombas`, `maq_bomba_cai`, `maq_explosao`); não há som próprio. As caixas
      (`drone_maquina.tscn`: sensor raio 22, explosão raio 80) são placeholder. Ver se dá para
      driblar com um passo ou um dash e se 3 é muito junto com o trilho;
  - **laser:** a linha para de seguir o Curupira 0,8 s antes do disparo (era 0,3; pedido do
    Eduardo, "meio segundo a mais"). Ela continua seguindo por 0,7 s, então o aviso inteiro passou
    de 1 para 1,5 s (`aviso_laser` e `travamento_laser`). Ver se o laser não ficou fácil demais;
  - a primeira vida usa a antiga fase 1 do Normal e a segunda, a fase 2 mais os drones. A fase do
    Expert saiu do `.tres`;
  - carta de derrota: na primeira vida a trilha conta só ela, sem entalhe (a segunda é surpresa),
    com o retrato e as frases de sempre. Na segunda, conta as duas, com o entalhe onde a segunda
    começou, o **retrato da Máquina quebrada** (painel aberto, fio pendurado, olho vermelho meio
    fechado e sorriso de LED; `frenteMaquina2Px` em `derrota_px.js`) e **frases mais pesadas**
    (`frases_derrota_segunda_vida`, ex.: "Você me fez cosquinha. Nem chegou perto.");
  - o GDD e o TDD (já entregues) ainda dizem 2400 de vida e Normal/Expert.
- **Máquina sem chip e em dois estágios (F6 em `level4`)**, pedido do Eduardo.
  A abertura (cena 3) também está sem o chip nela. Passou no teste das lutas, mas ninguém jogou:
  - fase 1: inteira e brilhando, sem fio para fora, com o reflexo correndo na carcaça e as luzes
    azuis embaixo;
  - na primeira troca de fase: um painel de baixo, à direita, estoura e cai; fica um buraco com
    fio pendurado soltando faísca azul, e o olho fica bem mais vermelho. Daí em diante todas as
    animações são as `_2` (`maquina.gd`, `animacao()`). Agora essa troca é a falsa derrota (ver
    acima); a `transicao_2` ficou sem uso;
  - o "mete o pau" da fase 2 agora tem trilho, mais ondas no piso e drones (ver acima);
  - o chip continua na moldura da barra do chefe e na ponta da trilha da carta de derrota (é o
    símbolo da IA, não está na Máquina). No letreiro da fábrica, no mapa, ele saiu e entrou o nome
    "OGIREP" em vermelho (pedido do Eduardo).
- **Correções na luta** (pedido do Eduardo):
  - o coração do HUD congelava no meio da piscada depois de um golpe (às vezes cheio, parecendo que
    voltou) e o retrato ficava preso na cara de dor. Levar golpes, com e sem dash, e ver se o
    coração apaga e o retrato volta ao normal;
  - laser e varredura da Máquina: o dano desliga na hora e o raio afina e some em 0,1 s (antes
    sumia de uma vez, no mesmo quadro do dano). No teste quadro a quadro a caixa de dano não durava
    mais que o raio; se no F6 ainda parecer que dura, dizer em que passada (reta ou no chão).
- **Mula rebalanceada (F6 em `level1`)**, pedido do Eduardo ("o Expert tem que dificultar").
  Passou no teste das lutas e no `verificar_desvio.gd` (agora ele testa cada dificuldade com o
  `GameState` certo), mas ninguém jogou. Os números estão no `mula.tres` / `mula_data.gd`:
  - **dano corrigido:** bola de fogo, fogo rastejante, bolha do Boto e nota e feitiço da Cuca às
    vezes encostavam primeiro no corpo do Curupira (maior que a hurtbox) e sumiam sem dar dano.
    Agora só somem no chão e na parede (`Hitbox.e_mundo`). O `game/testes/teste_dano_projeteis.gd`
    passou 8/8 em cada caso (antes: 0 a 5 de 8). Conferir no F6 pulando, caindo e agachando;
  - nos dois níveis: a onda de fogo do pisoteio mais rápida (650 → 800 px/s, `velocidade_onda`)
    e crescendo conforme se afasta da Mula (`distancia_onda_longe`, `escala_onda_longe`,
    `escala_onda_max`). Ia até 3,5×, alta demais para pular; agora para em 1,75× (ver "Ajustes do
    Arthur" abaixo);
  - nos dois níveis: as bolas com a mesma velocidade, mas o espaço entre elas sorteado de 0,35 s até o dobro,
    0,7 s (`intervalo_bolas` e `intervalo_bolas_max`). Ver se dá para ler quando cabe pular
    entre duas e quando é melhor pular por cima de todas ou dar dash;
  - no Expert, uma fase só, com os 4 ataques desde o começo e sem transição; 1600 de vida
    (`vida_extra_expert` = 400). Sem combos: um ataque de cada vez (pedido do Eduardo: com a bola
    alta o Curupira agacha e agachado não anda, então não dava para fugir dos meteoros). O
    painel do mapa diz "Uma fase · mais rápido · mais vida";
  - no Expert, a Mula 15% mais rápida (`ritmo` = 1,15 na fase: avisos, animações, pausas e
    corrida; os tiros não) e a pausa entre ataques em 0,45 (≈0,5 s). Ver se ficou rápido demais
    para ler as poses de aviso;
  - no Expert, 5 bolas por rajada, altas (abaixar) e baixas (pular) misturadas, com pelo menos
    uma de cada. Pose nova no gerador (`bolas_alto` em `chefes_px.js`; `aviso_bolas_alto`,
    `bolas_alto`, `fim_bolas_alto`, `bolas_sobe` e `bolas_desce` na folha): para a alta ela
    abaixa menos e estica o pescoço para a frente, e troca de pose antes de cada bola que muda
    de altura (o espaço nessa troca é no mínimo 0,55 s). A diferença entre as poses é pequena:
    ver se dá para ler, ou se é melhor ler pela bola;
  - no Expert, a chuva de meteoros: primeiro ela cospe uma rajada de pedras para o céu (~1,2 s,
    2 pedras a cada 0,05 s, em leque; `lancamento_meteoros_expert`). Depois a chuva cobre a arena
    toda, menos perto da Mula (`zona_livre_mula_expert` = 220 px), em duas ondas: a primeira a
    cada 300 px a partir do Curupira, com os brilhos acendendo do mais perto dele ao mais longe;
    a segunda, nos vãos, só começa a brilhar (fraco) quando a primeira começa a cair, e cai 1 s
    depois (`aviso_segunda_onda_expert`). Ver se dá para diferenciar as duas ondas e ler onde
    ficar;
- **Boto rebalanceado (F6 em `level3`, Normal e Expert)**, pedido do Eduardo, como foi feito com
  a Mula. Passou no teste das lutas e num teste do chapéu (o chapéu chega certinho na nadadeira
  nas duas ordens), mas ninguém jogou. Os números estão no `boto.tres` / `boto_data.gd`:
  - **chapéu refeito:** antes ele voltava para a linha d'água e o chapéu mergulhava no corpo dele.
    Agora ele tira o chapéu, afunda até a nadadeira ficar na altura da ida e joga; enquanto o
    chapéu vai, estica a nadadeira para a frente (abaixo do bico) e sobe ou afunda até ela ficar
    na altura da volta. O chapéu volta reto até a nadadeira, ele pega ali, põe na cabeça e só
    então volta para a linha d'água (`sem_chapeu` e `pega_chapeu` novas no gerador). Ver se a
    pega fica natural e se dá para ler a altura da volta pela nadadeira esticada;
  - **Normal:** o aviso do salto por cima e do rasante tem 0,3 s a mais (`aviso_extra_normal`);
  - **Normal sem o jato, com combos novos e chapéu invertendo** (pedidos do Eduardo). No Expert
    nada mudou. Passou no teste das lutas, mas ninguém jogou:
    - só beijos, chapéu e salto (o jato continua no Expert);
    - os combos do Normal (beijos+jato e salto+jato) saíram junto com o jato. No lugar,
      **salto+beijos** e **beijos+chapéu**, os mesmos do Expert, com os números de antes do
      Normal: 0,6 s entre os dois e 20% de chance (`Fase_normal1` no `boto.tres`). **A escolha dos
      dois combos não foi combinada;**
    - o chapéu agora pode inverter no Normal também (vai alto e volta baixo), com 50% como no
      Expert (`chance_chapeu_invertido_normal`; era 0);
    - o `verificar_desvio.gd` diz "FALHOU" nos dois combos novos, mas também nos beijos sozinhos
      e nos combos com beijos do Expert: o robô não atira e trata os corações como sólidos. Ver no
      F6 se salto+beijos e beijos+chapéu dão para escapar; se não, subir o `atraso` deles;
    - o GDD e o TDD (já entregues) ainda têm o jato e a ordem fixa do chapéu no Normal;
  - **vida:** 1200 no Normal e 1600 no Expert (`vida_extra_expert` = 400), como a Mula. O GDD e o
    TDD (já entregues) ainda dizem 2000. O painel do mapa agora mostra "mais vida" no Expert.
- **Expert com uma fase só (F6 em `level1..3`, no Expert)**, pedido do Eduardo. Cuca e Boto
  começam direto no que era a fase 2 (todos os ataques, combos com chance 0,5, pausa 0,8) e não
  têm mais transição nem entalhe na barra. A antiga fase 1 do Expert saiu dos `.tres`. Os três
  agora têm a mesma vida, 1200 no Normal e 1600 no Expert (pedido do Eduardo; a Cuca tinha 1600 /
  2000, `vida` e `vida_extra_expert` no `cuca.tres`). Passou no teste das lutas, mas ninguém jogou.
  Ver se a Cuca e o Boto não ficaram pesados demais logo de cara. O GDD e o TDD (já entregues) ainda
  dizem 2 fases no Expert e 1600 de vida para a Cuca.
- **Feitiço do céu e troncos que prendem (F6 em `level2`, Normal e Expert)**, pedido do Eduardo.
  Passou no `teste_troncos.gd` (refeito) e no teste das lutas, mas ninguém jogou. Números nos
  grupos "Feitiço do céu" e "Troncos com espinhos" do `cuca_data.gd`:
  - **feitiço do céu, no lugar do leque** (nos dois níveis). Ela ergue a garra verde com a bola
    crescendo (aviso de 0,8 s) e desce o braço apontando para o Curupira (pose nova `ceu` no
    gerador; animações `aviso_ceu`, `ceu`, `fim_ceu`). Aparecem 2 bolas no alto, uma a cada 0,8 s,
    **na diagonal dele**, 500 px para o lado (`distancia_lado_bola_ceu`): a primeira do lado da Cuca e
    a segunda do outro (o lado que cairia fora da arena troca). Cada uma pisca crescendo parada por
    0,6 s e vem na direção dele (`bola_ceu_cuca.gd`). Segundo pedido do Eduardo ("não dá para desviar,
    só atirando"), ficaram mais lentas: no Expert, 525 px/s descendo (era 700) e 375 de lado (era
    750); no Normal, ×0,8 (`fator_velocidade_ceu_normal`): 420 e 300. Longe dele, ela desce mais
    devagar para chegar em linha reta (no mínimo metade da queda, `fracao_queda_minima_ceu`). Agora
    aguenta 3 tiros de Folha (`vida_bola_ceu` = 12). Estourar não carrega o especial. Saiu a regra
    do dash fazer ela "perder" o Curupira (a `distancia_perder_ceu`): como de lado ela é mais lenta
    que ele, andando já dá para fugir. Ver:
    - **uma bola sozinha se desvia andando** (passar por baixo dela enquanto está alta, ou fugir). As
      duas juntas vêm uma de cada lado e prendem no meio: o robô do `teste_troncos.gd` só passa com
      um dash de vez em quando (sem dash, apanhou em 5 das 6 posições). Se a ideia é dar para
      escapar só andando, dá para fazer as duas saírem do mesmo lado (o da Cuca);
    - os 500 px de lado, os ×0,8 do Normal e a meia queda mínima **não foram combinados**;
    - se o brilho fica visível embaixo da barra do chefe (aparece 800 px acima do chão,
      `altura_bola_ceu`);
    - o som do estouro (`cuca_bola_estoura`) ainda não existe: fica mudo até gerar;
    - as caixas da bola (`bola_ceu_cuca.tscn`: dano raio 22, alvo raio 26) são as do feitiço antigo.
  - **bote com mergulho** (pedido do Eduardo: "tem uns frames a mais entre ela de pé e o
    mergulhão"). Entre o aviso agachado e o deslize de barriga entrou a animação `mergulho` (5
    quadros, 0,3 s): ela sai do chão com os braços para a frente e cai de barriga. Ela já vai andando
    durante o mergulho, então o tempo do ataque não mudou. Ver se fica natural;
  - **troncos que prendem** (nos dois níveis): um de cada lado do Curupira, a 180 px dele
    (`distancia_lado_troncos`). Andando ele fica preso; o dash (invencível) atravessa. Um lado que
    cairia fora da arena ou colado na Cuca fica sem tronco (a parede ou ela fecham). Agora 36 de vida
    (9 Folhas; era 24). Ficam até quebrarem a tiro, até ela repetir o ataque (afundam) ou até o
    **bote**, que quebra os troncos do caminho. Combos novos no Normal: troncos+céu e
    troncos+ninar. Ver se prender é justo e se o bote quebrando fica claro;
  - **aviso dos troncos mais claro** (pedido do Eduardo: "avisar melhor onde ele vai nascer"): o
    aviso passou de 1,0 para 1,4 s (`aviso_troncos`; **os 1,4 s não foram combinados**) e, além da
    racha, sobe do chão onde cada tronco vai nascer uma coluna de luz verde que cresce e pisca cada
    vez mais rápido até ele sair (`brilhoTroncoPx` no gerador, `tronco_brilho_1..12`, montada por
    código no `tronco_cuca.gd` com mistura aditiva). Ver se a luz se lê bem no fundo da Cuca, se
    não confunde com a magia verde dela e se o tempo a mais não deixou fácil demais;
  - **Expert, espinheiro:** depois que os troncos sobem, cresce de cada um um espinheiro (três cipós
    com espinhos, desenho `espinheiro` e `espinheiro_ponta` no gerador) até se encontrarem em cima do
    Curupira, em 1,5 s (`tempo_espinheiro`). Encostar tira um golpe e quem fica dentro perde de novo
    a cada fim da invencibilidade (1,5 s). Quebrar um tronco leva o espinheiro dele. A caixa (do chão
    até 212 px, montada por código no `tronco_cuca.gd`, `ALTURA_CAIXA_ESPINHEIRO`) é placeholder. Ver
    se dá para sair a tempo e se os cipós se leem como espinho;
  - o `verificar_desvio.gd` tinha um erro: a gravação parava 10 quadros depois do fim do ataque, e
    ele não via o que chega depois (o contador dos projéteis ficava num lambda, que copia o número).
    Corrigido. Com isso o `ceu` e os combos com ele aparecem como "FALHOU", porque a busca dele não
    acerta projétil que persegue (cada caminho novo muda a gravação). O desvio do `ceu` está no robô
    do `teste_troncos.gd` (passa nas 3 posições do verificador, Normal e Expert). Os outros ataques da
    Cuca continuam "ok". **Os outros chefes não foram rodados de novo com a correção**: rodar
    `verificar_desvio.gd` sem filtro para ver se algum projétil que fica depois do ataque muda o
    resultado.
- **Carta de derrota (F6 em `level1..4`, perder de propósito)**, pedido do Eduardo, no estilo do
  Cuphead. Passou no `game/testes/teste_derrota.gd`, mas ninguém jogou. Observar:
  - **refeita** (pedido do Eduardo: "letra muito ruim", "fotos zoadas", "o tamanho dos pixels não
    bate"; ele escolheu o protótipo A). Agora tudo tem o mesmo tamanho de pixel (4×): carta em pé
    mais larga, título desenhado (`derrota_titulo.png`) e a frase e os botões numa fonte sem
    contorno (`fonte_texto`, mesmo desenho da `fonte_pixel`) a 48 px. Todas as frases cabem em até
    3 linhas nesse tamanho, então saiu a letra menor das frases compridas. O Curupira da trilha
    está a 4×;
  - os retratos: a Mula e a Máquina sem chip (a Máquina sem as abas e sem os fios embaixo, só a
    esfera), o Boto sem o contorno do pescoço (a cabeça afina em funil e abre nos ombros) e a Cuca
    é o próprio desenho dela da luta, de perfil, sem o chip do peito (`frenteCucaPx`). Ela fica
    menor que os outros, para o pixel bater; `RETRATO_CUCA_ESCALA = 2` no `derrota_px.js` amplia,
    mas corta o focinho;
  - a carta descendo, a frase de deboche sorteada e o retrato do chefe certo. As frases estão em
    `frases_derrota` no `.tres` de cada chefe (`dados/chefes/`);
  - a trilha: o Curupira correndo até onde chegou na vida do chefe e o chip na ponta. Entalhe só
    onde a luta troca de fase: só a Máquina, e só depois de ver a segunda vida dela;
  - "Tentar de novo" e "Voltar para o mapa" no controle e no teclado, e o sublinhado vermelho no
    escolhido.
- **Cenas de abertura (F6 em `scenes/abertura.tscn`, ou Novo Jogo no menu)**, pedido do Eduardo.
  Quatro imagens paradas com uma frase embaixo, antes do mapa. Passou no
  `game/testes/teste_abertura.gd`, mas ninguém jogou. Observar:
  - se A / Espaço / Enter avança uma cena por vez e Start / Esc pula direto para o mapa, no
    controle e no teclado; o Continuar não passa por elas;
  - se a troca (escurece e clareia em 0,3 s) não fica lenta nem rápida demais;
  - os desenhos (gerador, `art/pixel/gerador/abertura_px.js`): o Curupira com o broto; o trator
    derrubando a mata e o olho vermelho da IA no data center; a Máquina ligando os chips da Mula,
    da Cuca e do Boto na câmara; o Curupira partindo ao amanhecer, com o incêndio, a mata da
    Cuca, o rio e a empresa no horizonte;
  - os textos estão em `dados/abertura.tres`, para trocar pelo inspetor.
- **Animações de tiro e dos especiais (F6 em `level1..4`)**, pedido do Eduardo. Passou no
  `game/testes/teste_especiais.gd`, mas ninguém jogou. Observar:
  - o tiro: a mão dá o coice só quando sai um tiro, no ritmo do ataque (Bola de Fogo e Bolha
    d'Água devagar, Folha rápido), e fica firme entre um tiro e outro. Com a mira travada (Shift /
    L2) sem atirar, a mão não mexe. Correndo, ver se o coice aparece sem a passada engasgar;
  - os quatro especiais têm gesto próprio: onça (puxa as mãos para trás e empurra rugindo), Canhão
    (pernas abertas, mãos juntas tremendo, fumaça no fim), Poção (arma o braço e arremessa) e Bolha
    (bolha entre as palmas e empurra). Cada um na frente, na diagonal para cima, para cima e
    agachado. A animação antiga `especial` saiu da folha;
  - mirando para cima ou na diagonal para cima, o especial sai nessa direção. Diagonal e cima no
    chão: cima + frente ou só cima; agachado sai rente ao chão; o resto vai para a frente;
  - **muda o jogo:** o golpe sai depois de um preparo de 0,2 s, e o Curupira fica parado durante
    o especial (antes só no Canhão). A volta (~0,3 s) é interrompida por andar, pular, dash ou
    tiro. O feixe do Canhão também espera esse preparo. Ver se ficou lento ou injusto; o tempo é o
    fps das animações `especial_*` (gerador, `ESPECIAIS_PX` em `poses_px.js`);
  - o feixe do Canhão na diagonal é a arte girada (como o laser da Máquina); ver se fica feio;
  - no ar o especial usa a mesma pose de pé (cai junto, como o Canhão já fazia);
  - a onça para cima e na diagonal tem desenho próprio (`onca_cima`, `onca_diag_cima`).
- **Opções: música, som e modo de teste (menu principal > Opções)**, pedido do Eduardo. Passou no
  `game/testes/teste_opcoes.gd`, mas ninguém mexeu. Observar:
  - Volume geral, Música e Efeitos, de 0 a 100 de 10 em 10 (↑/↓ escolhe, ←/→ muda). Ficam em
    `user://configuracoes.cfg`, separado do save: o "Novo Jogo" não apaga. Ainda não há som, então
    só dá para ver o número mudar;
  - preparado para o áudio: barramentos `Musica` e `Efeitos` (`game/default_bus_layout.tres`) e o
    autoload `Audio` (`scripts/audio.gd`). Para pôr música numa cena:
    `Audio.tocar_musica(preload("res://assets/audio/....ogg"))` no `_ready` (troca com fade). Para um
    som: `Audio.tocar_efeito(...)`, ou um `AudioStreamPlayer` com `bus = "Efeitos"`. A licença de cada
    arquivo vai no `CREDITS.md`;
  - **modo de teste**, que substitui o `LIBERAR_TUDO_PARA_TESTE`: ligado, a Máquina fica aberta
    (portão aberto, sem barreiras) e todos os ataques aparecem no painel; desligado, o jogo funciona
    normal, com o progresso do save. **Começa desligado.** Só aparece rodando pelo Godot (F5/F6); no
    jogo exportado não existe. Ver se o mapa e o painel mudam ao ligar e desligar (vale ao abrir o
    mapa de novo).
  - **Opções durante o jogo** (pedido do Eduardo): a pausa da luta e a do mapa (Esc / Start) têm o
    botão "Opções", que abre a mesma tela por cima da pausa, sem o fundo animado. B, Esc, Start ou
    "Voltar" fecham e voltam para a pausa. Ver se a navegação no controle fica certa (o foco volta no
    botão "Opções").
- **Port para o R36S (PortMaster)**, ninguém rodou no aparelho ainda. Gerar com
  `portmaster/gerar_port.sh` e copiar `game/build/r36s/curupira/*` para a pasta `ports/` do
  cartão. Usa o runtime Godot 4.7.1 do PortMaster, que é baixado sozinho. No aparelho, o jogo
  roda em Compatibility e com faixas pretas em cima e embaixo (feature tag `r36s` no
  `project.godot`), e o PC continua igual. Observar:
  - se abre (se não abrir, ler `ports/curupira/log.txt`);
  - se os botões batem: A pula, B dash, X tiro, Y especial, L2 trava a mira, Start pausa, e o
    direcional e o analógico andam e miram. Select + Start fecha o jogo. No console o
    `gptokeyb` troca cada botão por uma tecla (`portmaster/curupira/curupira.gptk`), e o
    `scripts/controles_r36s.gd` (autoload, só com a tag `r36s`) faz as setas andarem e o L
    voltar nos menus. A mira fica em 8 direções fixas, sem analógico fino;
  - se a luta fica lenta (o pior caso deve ser a Mula, com meteoros e o fundo de fogo);
  - se o save fica guardado depois de fechar (fica em `ports/curupira/conf/`).
  - O `export_presets.cfg` só tem o preset R36S. Os de Linux e Windows do TDD 15.2 ainda
    não existem.
  - Com o padrão novo do teclado (dash no Shift, trava da mira no L), o `curupira.gptk` passou
    a mandar B → Shift e L2 → L, e o `controles_r36s.gd` usa o Shift para voltar nos menus.
    Se alguém trocar as teclas em Opções > Controles no aparelho, os botões deixam de bater
    com o gptokeyb. Decidir se a tela de Controles some no R36S ou se fica assim.

- **Saci e o treino (tutorial)**, pedido do Eduardo: o Saci fica embaixo da samaúma, no mapa, e
  falar com ele leva a um treino no estilo do tutorial do Cuphead (uma fase que rola para o lado,
  sem luta). Passou no `game/testes/teste_tutorial.gd` e no `teste_saci.gd`, mas ninguém jogou.
  - **Mapa (F6 em `scenes/mapa.tscn`):** "A / Espaço: conversar" perto do Saci; a conversa termina
    em "Treinar com o Saci?" (direcional ou A/D escolhe, A confirma, B responde "Agora não").
    Ver se o Saci não fica escondido atrás das sapopemas e se o raio de conversa (42 px da arte,
    `SACI` em `mapa_px.js`) não é grande demais.
  - **Gorro (segredo):** o Saci começa sem o gorro. O gorro fica caído na mata verde de baixo, à
    direita da samaúma, longe da queimada (pedido do Eduardo: vermelho perto das brasas não dava
    para ver), com um brilhinho. Como a mata é fechada, ele cai numa clareirinha: as poucas árvores
    que tapariam ele saem (`lugarDoGorro` e `tiraArvoresDoGorro` em `mapa_px.js`). Ficou maior, mais
    vivo e com a boca do gorro aparecendo. **Sem dica nenhuma** (pedido do Eduardo): saiu a fala do
    Saci sobre o gorro; tem que se meter na mata para achar. Pegar e levar ao Saci faz ele aparecer
    com o gorro no mapa e no treino. Fica salvo no save. Ver se dá para achar andando pela mata.
  - **Saci tira o tronco da trilha** (pedido do Eduardo: o que o gorro faz). Na entrega, ele agradece
    e promete sumir com o tronco caído na trilha da fábrica; a conversa da entrega não chama mais
    para treinar (a seguinte chama). No fim dela, o Curupira fica parado, a câmera desliza até o
    meio do caminho entre ele e o tronco, um redemoinho de poeira desce em volta do tronco, ele
    treme, sobe girando e some, e o funil se desfaz (1,7 s). No chão ficam lascas e serragem. O
    tronco para de bloquear e não volta (o `devolveu_gorro` já fica no save). Passou no
    `teste_saci.gd` (refeito) e no `teste_mapa.gd`, e foi visto em print do jogo, mas ninguém jogou:
    - se dá para ver o redemoinho inteiro na tela vindo de qualquer lado do Saci, e se a câmera indo
      e voltando não incomoda;
    - **travava** (achado pelo Eduardo): a segunda pergunta no mesmo mapa (falar com o Saci, dizer
      "Agora não", entregar o gorro e falar de novo) dava "Out of bounds get index '2'" no
      `dialogo_mapa.gd`. Corrigido e coberto no `teste_saci.gd`; repetir essa sequência no F6;
    - o som é o do dash (não há som de redemoinho). Se precisar de um próprio, gerar no lote do
      áudio e trocar o `&"dash"` em `tirar_tronco()` (`cenario_mapa.gd`);
    - desenho no gerador: `troncoSomeObjeto` e `redemoinhoTroncoPx` em `mapa_px.js` (20 quadros a
      12 fps, `QUADROS_TRONCO_SOME`); as falas em `dados/mapa/conversa_saci_entrega.tres`. Antes de
      sumir, o tronco bloqueia um polígono (`TRONCO_TRILHA_POLI`), e não mais a máscara do chão.
  - **Treino refeito, com luta no fim (F6 em `scenes/tutorial.tscn`)**, pedidos do Eduardo. Passou
    no `teste_tutorial.gd` (refeito) e foi visto em print, mas ninguém jogou:
    - **ordem nova** (a trava de mira veio para antes): andar, pular, atirar, mirar para cima,
      **travar a mira** (garrafa no galho em cima dos espinhos, mira na diagonal), agachar, dash,
      pulo com dash, mirar para baixo com a trava (garrafa na vala), especial, luta e placa;
    - **menos texto:** uma fala curta por lição, o Saci fala "você", e a dica do alto é só o botão
      e a ação (`{aim_lock} travar · {diagonal} mirar`). O "cumpriu" quase não aparece mais;
    - **falas mais demoradas** (pedido do Eduardo: "ainda tão muito rápidas"): cada fala fica no
      mínimo 3,5 s (era 2,2) e mais 0,085 s por letra (era 0,055), e as letras aparecem a 30 por
      segundo (eram 40). `tempo_fala_min` e `tempo_por_letra` no `tutorial.tres`;
    - **o balão não some mais** (pedido do Eduardo: "se tu se afasta dele essas falas somem"): com o
      Saci fora da câmera, o balão fica preso na borda da tela do lado dele. E a fala que está no
      balão termina mesmo se o Curupira chegar na lição seguinte: o Saci viaja falando e só depois
      fala a nova. Ver se o balão na borda não confunde (não tem rabinho apontando para ele).
      Preso na borda, ele tremia com o Curupira andando (achado pelo Eduardo): lia a tela um quadro
      atrasado. Agora a borda vem da própria câmera; num print quadro a quadro andando, ficou parado
      a 24 px da borda;
    - **a dica volta com a lição:** voltando para uma lição já feita, a dica dela aparece de novo;
    - **garrafa inteira não passa:** passando da barreira da lição com a garrafa inteira, um
      redemoinho pega o Curupira e leva de volta (0,8 s, `tempo_puxar`), e o Saci fala bravo "Não se
      deixa nenhuma garrafa inteira, Curupira!" (animação `bravo` nova). A barreira é o começo da
      lição seguinte (`barreira` em `TUT.estacoes`). Ver se não pega quem só deu um passo a mais;
    - **garrafas âmbar** com rótulo creme (antes verdes no fundo verde), com um brilho pulsando até
      levar o primeiro tiro. Ver se aparecem bem na mata;
    - **espinheiro do dash:** agora vai do chão até as copas (não dá para pular) e a caixa ficou
      fina (14 px da arte, era larga). Levar dano nele manda de volta, não deixa passar;
    - **luta com o Saci** na clareira do fim (uma tela, a câmera trava e uma parede fecha atrás).
      600 de vida (`saci.tres`; pedido do Eduardo, era 800). Três ataques, um por vez, sem combo:
      redemoinho rasteiro (pular), redemoinho no ar (abaixar) e a **travessia**, em que ele vira um
      redemoinho grande e atravessa a clareira (só passa de dash). Na segunda rodada ficou mais
      lento (pedido do Eduardo: "rápidos até pro tutorial, principalmente o que atravessa"). **Os
      números não foram combinados** (`saci_data.gd`): aviso dos redemoinhos 1,1 s (era 0,75),
      redemoinho a 450 px/s (era 650), o do ar a 110 px do chão, travessia a 650 px/s (era 1300)
      com aviso de 1,4 s (era 0,9; o funil sobe e fica girando parado até sair), pausa de 1,8 s
      entre ataques (era 1,3). Ver se dá para ler cada aviso pela pose e se não ficou lento demais;
    - **o Saci ensina na luta:** quando um ataque pega, ele fala o desvio com o ícone do botão no
      balão ("Esse vem rasteiro: pula!", "Esse vem alto: abaixa!", "Usa o dash pra desviar!"). Se a
      travessia pegar, ele espera 1,6 s e faz a travessia de novo, até passar de dash
      (`pausa_repetir_travessia`). Quando a barra do especial enche, ele avisa. As falas estão no
      `tutorial.tres`;
    - **perder** não abre a carta de derrota: ele fala "Você não tá perdendo no tutorial, né?" e a
      luta recomeça, com o Curupira e o Saci de vida cheia. **Vencer:** ele fica tonto (estrelas,
      animação `tonto`) e fala "Até que você conseguiu me fazer uma cosquinha! Vai lá enfrentar
      esses bichos de olhos vermelhos." A placa só leva ao mapa depois de vencer;
    - na luta ele não tem música própria (continua a do mapa);
    - **sons dos ataques** (lote 9 do gerador de áudio, pedido do Eduardo): `saci_aviso_redemoinho`
      (vento juntando na mão), `saci_redemoinho` (o redemoinho saindo, com um assobio curto do
      Saci), `saci_aviso_travessia` (o funil subindo, ronco e assobio longo) e `saci_travessia`
      (rajada forte). **Fui eu que escolhi a opção B (natural) dos quatro, ninguém ouviu.** Para
      ouvir as três opções: `python3 art/audio/gerador/gerar.py 9 <pasta>` e abrir a página; para
      trocar: `gerar.py exportar <som> <A|B|C> game/assets/audio/efeitos/<som>.wav 9`;
    - as caixas de dano dos redemoinhos (`redemoinho_saci_baixo.tscn` 64×96 e `_alto.tscn`
      72×120) e as do Saci (acompanham a pose, `fracao_hurtbox` e `fracao_contato` no `saci.tres`)
      são placeholder. Na travessia o contato pega o redemoinho grande inteiro;
    - conferir em cada lição se a fala dá tempo de ler e se o balão não sai da tela, e na luta se o
      balão em cima do Saci não tapa os redemoinhos.
  - O chão, os obstáculos, os espinhos e as caixas de dano das garrafas são montados por código a
    partir do `assets/pixel/tutorial/dados.json` do gerador (como o mapa). Para mudar, mexer em
    `TUT` no `tutorial_px.js` e exportar de novo. Os textos e quantos tiros cada garrafa aguenta
    (`golpes_garrafa`) estão em `dados/tutorial.tres`.
  - Saiu o cachimbo do Saci (pedido do Eduardo); na fala ele gesticula com a mão aberta.
  - **Saci refeito como o Curupira** (pedido do Eduardo: "copiar as proporções", "olho bugadasso").
    No treino ele usa o mesmo corpo do Curupira (`curupiraPixel`, com ganchos para uma perna só, o
    calção, o cabelo crespo e o gorro), com a pele mais escura e a íris âmbar (a escura sumia junto
    com a pupila e virava um risco branco). No mapa ele é montado com as peças do Curupira do mapa
    (`saciMapaPx` em `saci_px.js`), virado na diagonal e com a mão na cintura. O gorro ficou maior e
    mais claro. Conferir no treino (falar, acenar, sumir no redemoinho) e no mapa, com e sem gorro.
    O aceno agora é com o braço esticado para a frente (para cima, a mão tapava o rosto).
  - A garrafa do toco desceu para a altura do tiro de pé (toco mais baixo), para acertar sem pular.
  - **Mata do treino refeita pelas fotos** (pedido do Eduardo: "mais parecido com a Amazônia", "mata
    mais fechada"). Três fileiras de troncos finos e retos, cada uma mais clara e azulada que a da
    frente, com copas emendadas no alto (quase sem céu), açaís, cipós e sub-bosque fechado. O treino
    começa na frente de uma samaúma enorme: tronco cinza que passa do alto da tela, galhos abrindo lá
    em cima e sapopemas em degrau até longe. As árvores da frente ganharam sapopemas pequenas e copa
    no tom da mata. Ver se o fundo não fica cheio demais atrás do Curupira e das garrafas.
  - **Espinheiros de palmeira espinhenta** (murumuru, tucumã, jacitara): estipes de fibra marrom com
    agulhas pretas compridas e exageradas (até 22 px da arte) de ponta clara. O alto é uma touceira
    de três estipes com folhas em cima (agora uma cortina de cipós de jacitara do chão até as copas,
    ver "Treino refeito"); o baixo, um estipe caído com brotos. A moita da frente abaixa
    atrás deles (clareira) para as agulhas não sumirem. A caixa do baixo não mudou: as agulhas
    passam um pouco da caixa (mais justo para quem pula rente). Ver se fica claro que machuca.
- **Ícone do botão nas dicas** (pedido do Eduardo). O autoload `Controles` vê se a pessoa está no
  teclado ou no controle (troca na hora, pela última coisa apertada) e qual controle: Xbox,
  PlayStation, Nintendo (Switch, 3DS) ou genérico (os quatro botões em losango com o certo aceso).
  As dicas usam `DicaBotoes` com chaves no texto (`{jump} pular`). Mudaram: o treino, o aviso do
  mapa, a caixa de conversa e a abertura. Os ícones são do gerador (`botoes_px.js`). Conferir:
  - no F6, apertar uma tecla e depois um botão do controle e ver as dicas trocarem;
  - se o controle de vocês aparece com a família certa (o nome vem do sistema). Se cair no
    genérico, dá para pôr um pedaço do nome em `NOMES_FAMILIA` no `controles.gd`;
  - o 3DS com Linux: se o sistema não mandar o nome nem o fabricante, ele cai no genérico. E se os
    botões dele não estiverem na base do SDL, o Godot pode trocar a ordem (aí o pulo não sai no
    botão de baixo, nem só nas dicas).
- **Trocar teclas e botões (Opções > Controles)**, pedido do Eduardo. Passou no
  `game/testes/teste_controles.gd`, mas ninguém mexeu com teclado e controle de verdade.
  - **Padrão novo no teclado:** dash no **Shift** e trava da mira no **L** (antes era o contrário).
    O GDD e o TDD (já entregues) ainda dizem L / Shift; a tabela do `CLAUDE.md` foi atualizada.
  - A tela mostra a tecla e o botão de cada ação com o ícone. Escolhe a ação e a coluna, aperta
    A / Enter e depois a tecla ou o botão novo. Se outra ação já usava, **as duas trocam** (a outra
    fica com a tecla antiga) e a tela diz o que mudou. Esc cancela (menos na Pausa, que pode ser o
    Esc); sem apertar nada em 5 s, cancela sozinho (é o jeito de cancelar no controle). "Restaurar
    padrão" volta tudo.
  - No controle, as direções ficam fixas no direcional e no analógico, e o direcional não pode
    ser escolhido para as outras ações. Os gatilhos (L2/R2) e os botões extras (Select, L3/R3,
    pás de trás...) valem.
  - Fica salvo no `user://configuracoes.cfg` (só o que mudou do padrão), separado do save. As
    dicas do jogo mostram a tecla nova na hora.
  - Os desenhos de todas as teclas (letras, números, F1..F12, teclado numérico, pontuação, Ç do
    ABNT2) e botões estão no gerador (`botoes_px.js`). Tecla sem desenho aparece com o nome escrito.
  - Ver: trocar, conferir no treino e na luta, fechar o jogo e abrir de novo; com o teclado ABNT2,
    se o Ç e o ´ aparecem certos; e com o controle, se a coluna mostra a família certa.
- **Pé do Curupira virado para trás** (pedido do Eduardo: "faz o pé pra trás mesmo", e depois
  "corta na metade", "uma bolinha mais pra trás"). Na luta, o pé é uma bolinha do tamanho do pé
  antigo, só que deslocada para trás do tornozelo (`PE_TRAS` e `PE_PONTA_TRAS` em `desenho.js`);
  antes a exportação desenhava o pé para a frente. Vale também para as cenas 1 e 4 da abertura. O
  Saci continua com o pé para a frente. No mapa, o pé sai da perna sem linha no meio (mesma camada,
  um contorno só): de lado, uma bolinha 4 px para trás (`PE_TRAS_MAPA`); de frente e na diagonal,
  uma bolinha mais larga que a perna, puxada para trás na diagonal (`PE_FRENTE_MAPA`); de costas, o
  pé redondo de antes. Ver correndo, pulando e agachado na luta, e andando nas 8 direções no mapa.
- **Mapa bugado depois de exportar a arte (placas viram bandeiras, Saci vira fumaça).** O
  `dados.json` era lido do disco e o `objetos.png` vinha da importação do editor. Quando o gerador
  exportava com o jogo aberto, ou antes de o editor reimportar (ele só reimporta quando a janela
  dele ganha o foco), os dois se desencontravam. Agora, rodando pelo editor, o mapa e o treino leem
  o PNG direto do arquivo (`ArteFresca` em `scripts/arte_fresca.gd`). No jogo exportado continua
  a importação normal. As folhas dos personagens (`*_frames.tres`) ainda dependem da
  reimportação: depois de exportar, clicar na janela do Godot antes de rodar.
- **Dica do treino nítida:** a caixa estava num `CanvasLayer`, que não herda o filtro `Nearest` da
  cena e usava o `Linear` do projeto. Se outra tela num `CanvasLayer` parecer borrada, é a mesma
  coisa: `texture_filter = Nearest` no primeiro Control dela.

- **Todo ataque de chefe tira 1 golpe** (pedido do Eduardo). Só dois tiravam 2: o meteoro da
  Mula (`golpes_meteoro`) e a explosão da bomba da Máquina (`golpes_bomba`); os dois agora tiram 1.
  O GDD e o TDD (já entregues) ainda dizem 2.
- **Decisões da v1.0 (GDD e TDD), para conferir no F6:**
  - a trava de mira no **L2** do controle (o Shift continua no teclado);
  - o jogo abrindo em **tela cheia**;
  - estourar um coração do Boto com tiro **não** enche mais a barra do especial (acertar o
    Boto continua enchendo);
  - a tela antiga `level_select` foi apagada: o menu leva ao mapa como antes.

- **Áudio (feito pelo Claude com o Arthur escolhendo de ouvido).** Música e efeitos são gerados por
  código em `art/audio/gerador/` (Python puro): os sons são do projeto, sem licença de terceiros.
  `gerar.py <lote> <pasta>` faz uma página para ouvir as opções; `gerar.py exportar <som> <opção>
  <arquivo>` grava a escolhida em `game/assets/audio/`. Ouvir no F6:
  - as 8 trilhas: tema (abertura, menu, créditos), mapa (também no treino do Saci), uma por luta
    (Boto em frevo malandro) e as vinhetas de vitória e derrota. Ver se o laço emenda sem "tic";
  - os sons da interface (mover, confirmar, voltar, portão selado), do Curupira (pulo, pouso,
    dash, golpe, derrota, onça acendendo) e de cada tiro e especial; volumes em
    `dados/audio/sons.tres`. A Poção Maldita toca o som inteiro (jogar, quebrar, borbulhar) ao
    jogar, não ao bater;
  - os chefes: acerto (baixo, para não cansar), transição de fase, derrota com o chip, e o aviso e o
    golpe de cada ataque (`Audio.tocar_som` nos scripts de cada chefe, em `meteoro.gd`,
    `bomba_maquina.gd` e `placa_maquina.gd`). Ver se cada aviso ajuda a ler o ataque a tempo;
  - **música da Cuca sem o baixo** (pedido do Eduardo: "tira o som de piano do fundo"). Saiu o
    baixo dedilhado (corda grave abafada, uma nota por compasso), que era o que soava como piano;
    ficaram o pad, o relógio, a caixinha e a flauta (`luta_cuca` em `trilhas.py`). Se o "piano"
    era outro instrumento, dizer qual parte da música;
  - **volume equilibrado:** todo efeito sai do gerador com a mesma altura percebida (-16 LUFS,
    medida da ITU BS.1770) e toda música a -23 LUFS, por baixo dos efeitos. O `sons.tres` fica em
    0 dB, menos os repetitivos (-4: Folha, Feitiço, placa, pouso, mover; -2: acerto no chefe).
    Os sliders das Opções agora seguem curva quadrática (50% = -12 dB). Ver se nada some nem
    estoura, e se a música fica atrás dos avisos dos ataques sem sumir.
  - **TDD 13 diverge:** não há autoload `Musica`; é o `Audio` com `tocar_trilha(&"nome")` e
    `tocar_som(&"nome")`, arquivos `.wav` (com QOA na importação) em vez de `.ogg`, e o som de
    cada ataque no campo `som`/`som_impacto` do `AtaqueData`/`EspecialData`. Atualizar o TDD.

- **Menu, Opções e Créditos (F6 em `main_menu`, `options_menu` e `creditos`)**, o que faltava do
  GDD. Passou no `teste_opcoes.gd` e foi visto em print, mas ninguém mexeu:
  - **guia dos controles na pausa:** a faixa com o botão de cada ação (andar, pular, atirar,
    especial, dash, travar mira) saiu do menu inicial e agora aparece embaixo das duas pausas
    (Esc / Start na luta e no mapa; `faixa_controles.tscn`). Some enquanto as Opções estão abertas.
    Ver se troca sozinha entre teclado e controle e se segue as teclas trocadas em Opções > Controles;
  - **Opções:** saiu o aviso "Ainda não há música..." e entrou "Tela cheia" (A liga e desliga).
    Desligada, o jogo vira uma janela com 3/4 da tela, no meio. Fica no `configuracoes.cfg` e vale
    ao abrir de novo. Não aparece no R36S. Ver se não briga com a janela embutida do editor;
  - **Créditos:** sobem sozinhos depois de 2 s (↑/↓ rolam na mão). Enxutos (pedido do Eduardo):
    só a equipe, os agradecimentos e a licença MIT do Godot. Saíram arte, áudio e ferramentas (o
    "como foi feito" continua no `CREDITS.md`). A licença ficou porque é obrigatória no jogo
    distribuído (vem do próprio motor). O texto está em `dados/creditos.tres` (`# título`,
    `> texto menor`). Conferir quem desenhou as folhas do dash (`assets/efeitos/folha.png`, marcada
    "confirmar" no `CREDITS.md`);
  - **TDD diverge:** a tela cheia fica no `configuracoes.cfg`, não no `save.cfg` (14.2), e o
    `CreditosData` tem um texto só em vez de uma lista de linhas (15.4).

- **Menu inicial novo (F6 em `main_menu`)**, pedido do Eduardo. Visto em print, mas ninguém mexeu:
  - **logo** em pixel art no estilo da antiga (`art/antiga/titulo.png`): "CURUPIRA" em tábuas de
    madeira pregadas, tortas, com espinhos de pau no C, musgo, cipó trançado no pé das letras,
    cogumelos verdes e laranja brilhando, e a tábua de baixo com "O PROTETOR DA FLORESTA"
    entalhado (`tituloPx` em `menu_px.js`). Ver se lê bem de longe;
  - **fundo de mata fechada** (`mataMenuPx` em `menu_px.js`): fileiras de troncos cada vez mais
    claras, açaís, cipós, feixes de luz, troncos grandes nas beiras, folhas caindo e vaga-lumes. Vale
    para o menu, as Opções e os Créditos. As brasas laranja do `fundo_menu.tscn` viraram vaga-lumes;
  - **menu no meio e maior:** logo em cima, botões de 760 × 96 com letra 48, o Curupira de lado.
  - **faixa cinza na direita** (achado pelo Eduardo, na janela do editor e depois de sair da tela
    cheia): com o `aspect = expand`, uma janela que não é 16:9 deixa a tela mais larga ou mais alta
    que 1920×1080, e o fundo tinha tamanho fixo. Agora o fundo cresce até cobrir a tela inteira
    (corta um pouco das beiras) e o Curupira acompanha o chão (`fundo_menu.gd`). Vale para o menu,
    as Opções e os Créditos. Visto em print com 1920×1016, 1920×1200 e 2560×1080. Ver no F6 em
    janela, redimensionando, e em tela cheia.
- **Placas nas entradas das arenas (F6 em `scenes/mapa.tscn`)**, pedido do Eduardo. Passou no
  `teste_mapa.gd` e foi visto em print, mas ninguém andou:
  - uma tábua em dois postes com o desenho do ser e duas tochas piscando, do lado de cada entrada:
    Mula (fim da trilha na queimada), Cuca (do lado do caldeirão; abre um pouco a copa em cima dela,
    então a janelinha do caldeirão ficou maior) e Boto (na praia). A Máquina não tem: a entrada é a
    porta do prédio (`PLACAS_ENTRADA` e `placaEntradaMapa` em `mapa_px.js`);
  - **raio de entrada maior:** Mula 44 (era 22), Boto 44 (era 38), Cuca 34 (era 22) e Máquina 28
    (era 20), em pixels da arte (`ENTRADAS`). A Cuca ficou menor porque a Cuca libertada fica do
    lado e precisa sobrar lugar para conversar com ela. Ver se, depois de vencer, ainda dá para
    conversar com a Cuca e com o Boto sem cair no "entrar".
- **Som de um lado só no fone (executável na faculdade).** Medido no motor (Godot 4.7.1, saída
  real pelo PulseAudio, gravando o barramento Master): música e efeitos saem **iguais nos dois
  lados**. Todos os `.wav` são mono, e o Godot põe som mono no meio. Então foi o fone ou a entrada
  do PC (plugue mal encaixado, fone de celular com 4 contatos numa entrada de 3, ou o balanço /
  "áudio mono" do Windows). Nada mudou no jogo. Se acontecer de novo, testar outro fone no mesmo
  PC e o mesmo fone com outro programa.

- **Ajustes do Arthur depois de jogar (F6 em `level4`, `level3` e `level1`).** Passou no teste
  das lutas e no `verificar_desvio.gd`, mas ninguém jogou:
  - **Máquina mais baixa:** lá em cima nem pulando o tiro alcançava. O Núcleo parado desceu 176 px
    (no gerador, `MAQ_CY` = 140 em `chefes_px.js`, era 96) e o braço ficou mais comprido, com o
    cotovelo dobrado. Medido no jogo: atirando reto parado no chão não acerta; pulando e atirando
    reto acerta na metade de cima do pulo. Na abertura (cena 3) ela continua na altura antiga.
    Ver se encostar nela pulando por baixo é justo (o contato dela também desceu);
  - **Máquina, piso traiçoeiro:** as placas saltam sempre de uma parede até a outra, a arena
    inteira, esteja o Curupira onde estiver (antes saíam de baixo dela para o lado dele e ficavam
    curtas). Cada onda sai de uma parede sorteada (ver "Máquina com duas vidas"). Ver se dá para
    pular cada onda e se a segunda, mais rápida, não fica injusta;
  - **Boto, jato:** sempre baixo, nas duas dificuldades (`chance_jato_baixo` e
    `chance_jato_baixo_normal` = 1 no `boto_data.gd`), e mais curto (`duracao_jato_baixo` 0,35 →
    0,3 s). Pula-se por cima. O jato alto continua no código; é só baixar a chance;
  - **Mula, onda de fogo:** cresce até 1,75× e para (126 px de altura; antes ia a 3,5×, 252 px).
    Pela conta, o pulo deixa os pés acima dela por ~0,5 s e ela leva ~0,28 s para passar, então dá
    para pular em qualquer ponto da arena. Ver se ainda dá vontade de chegar perto da Mula ou se
    ficou fácil demais (subir `escala_onda_max` para 2 deixa mais justo).
  - **Dash:** recarga de 0,8 para 0,55 s (`recarga_dash` no `movimento_data.gd`; pedido do Arthur,
    "fica evidente no Expert"; passou por 0,35 e voltou para 0,55 depois de jogar);
  - **Cuca mais difícil (F6 em `level2`, Normal e Expert).** Passou no `teste_troncos.gd`, no
    teste das lutas e no `verificar_desvio.gd`, mas ninguém jogou:
    - poção: 75% veneno, 25% lentidão (`chance_veneno`; era 50/50 nos dois níveis), e no Expert o
      veneno tira o golpe com 0,5 s dentro da poça (`tempo_veneno_expert`; no Normal, 1 s);
    - **ataque novo, troncos com espinhos.** Ela agacha e enfia as garras na terra (aviso de 1 s); a
      terra racha brilhando verde; ela arranca as garras gargalhando e sobem dois troncos de raízes
      torcidas, 320 px de altura (mais que o pulo e que o tiro no alto do pulo). Encostar tira um
      golpe e o tiro não passa. Como ficou depois, ver "Feitiço do céu e troncos que prendem".
      Conferir se a racha avisa a tempo, se o tronco quebrando é gostoso e se a parada de 0,8 s
      depois é justa. Números no grupo "Troncos com espinhos" do `cuca_data.gd`;
    - desenho no gerador (`troncoCucaPx`, `rachaduraPx`, `terraTroncoPx`, `quebraTroncoPx` e o estado
      `troncos` da Cuca em `chefes_px.js`). As caixas do tronco (`tronco_cuca.tscn`: espinhos
      64×300, alvo 80×320) são retângulos: ajustar no editor se precisar;
    - sons novos (lote 7 do gerador de áudio; o Arthur escolheu C, B, B, C): `cuca_aviso_troncos`, `cuca_troncos`,
      `tronco_acerto` (-4 dB) e `tronco_quebra`. Dá para trocar por A ou C com
      `gerar.py exportar <som> <A|B|C> game/assets/audio/efeitos/<som>.wav 7`;
  - O GDD e o TDD descrevem os valores antigos.

- **Ficha dos ataques no painel do mapa (F6 em `scenes/mapa.tscn`, entrar numa área)**, pedido do
  Eduardo: cada ataque mostra uma foto, uma descrição e os números. Passou no
  `game/testes/teste_painel.gd` (com prints), no `teste_mapa.gd` e no `teste_maquina.gd`, mas
  ninguém jogou. Ligar o modo de teste para ver os oito ataques. Observar:
  - **a foto** (`VitrineAtaque`) é animada: o Curupira na frente do tronco do treino do Saci,
    atirando na garrafa do toco com o ataque de verdade (a cadência e a velocidade são as do
    jogo). O perseguidor sai para cima e faz a curva, o canhão dá os 10 pulsos, a garrafa fica
    verde com o veneno (8 s) e azul com a lentidão (6 s), e o especial só sai de novo quando o
    efeito acaba. Não tem som nem caixa de dano. Ver se dá para entender cada ataque pela foto;
  - **a descrição** é o campo novo `descricao` de cada `.tres` em `dados/ataques/` (dá para
    trocar pelo inspetor). Os números saem sozinhos dos dados (`texto_ataque.gd`): básico com
    dano por tiro, cadência e recarga, dano por segundo e quantos acertos enchem o especial;
    especial com dano, veneno, lentidão ou disparo, e o custo. Conferir os textos;
  - o painel ficou mais largo (1640 px) e saiu o título "Ataques levados para a luta". Lutar! e
    Voltar ao mapa ficaram lado a lado. Ver se a navegação no controle continua certa: ↑/↓ entre
    Básico, Especial e Dificuldade, ←/→ troca o ataque, e de Lutar! ←/→ vai para Voltar;
  - o GDD e o TDD (já entregues) não falam da ficha.

- **Analógico no painel do mapa e na pergunta do Saci** (pedido do Eduardo: "com o joystick fica
  bugadaço"). O analógico manda dezenas de eventos por empurrão e cada um trocava o ataque (dois
  empurrões davam 26 trocas). Agora cada empurrão para o lado troca uma vez, e só conta de novo
  depois de o analógico voltar ao meio (`AnalogicoMenu`, em `scripts/analogico_menu.gd`). Vale
  para Básico, Especial e Dificuldade e para a escolha "Treinar com o Saci?". Empurrão mais para
  baixo ou para cima do que para o lado só muda de linha. Passou no
  `game/testes/teste_analogico_menu.gd` novo e no `teste_painel.gd`, mas ninguém jogou. No F6 em
  `scenes/mapa.tscn`, com o controle: entrar numa área, empurrar o analógico para os lados em cada
  linha (devagar, rápido, segurando) e ver se troca um por empurrão; descer e subir na diagonal sem
  trocar; e responder ao Saci com o analógico. O `teste_mapa.gd` falhou nas barreiras e no "antes
  de vencer" na cópia de teste, provavelmente pelo save com progresso; não foi conferido.

- **Ataques ganhos rebalanceados (F6 em `level1..4`)**, números do Eduardo, nos `.tres` de
  `dados/ataques/`. Passou no teste headless e no `teste_painel.gd`, mas ninguém jogou:
  - Bolha d'Água: 30 por tiro (era 26) e 1 tiro/s (era 0,8);
  - Bola de Fogo: 20 por tiro (era 12) e +4 de carga por acerto (era +3; enche com 25 acertos);
  - Bolha Abissal: 100 de dano (era 60), com a mesma lentidão (40% por 6 s);
  - Poção Maldita: o veneno continua 20/s por 8 s (40 no impacto, 200 no total); ver o item
    "Poção em arco" abaixo.
  - Com isso a Bolha d'Água e a Bola de Fogo dão o mesmo dano por segundo (30), contra 20 da
    Folha e 12 do Feitiço. Ver se o Tiro de Folha não ficou sem motivo para ser escolhido.
  - O GDD e o TDD (já entregues) descrevem os valores antigos.

- **Poção em arco (F6 em `level1..4` com a Poção Maldita)**, pedido do Eduardo: o Curupira joga
  a poção como poção, de perto. Passou no `game/testes/teste_pocao.gd` novo, no
  `teste_especiais.gd` e no `teste_painel.gd`, mas ninguém jogou:
  - ela sai sempre para a frente a 45°, sobe e cai, não importa para onde ele mira (só vira para
    o lado em que ele olha). De pé, no chão ou no ar, o gesto é sempre o da diagonal; agachado,
    continua o gesto de agachado, mas a poção sai em arco do mesmo jeito;
  - **alcance de 480 px (um quarto da arena) não foi combinado:** é onde ela volta à altura da
    mão. Sobe 120 px acima da mão e voa 0,85 s. Para mudar: `alcance_arremesso` no
    `pocao_maldita.tres` (a gravidade sai do alcance e da `velocidade_projetil`, que continua
    1000; o ângulo é `angulo_arremesso`);
  - se não pega no chefe, quebra no chão (o respingo de sempre) e não deixa poça nem dano;
  - o teste congela cada chefe depois da entrada e joga de vários lugares: dá para acertar todos.
    Do chão, a Mula e a Cuca de uns 200 a 620 px da caixa delas, o Boto do meio da areia (da beira
    da areia o arco passa por cima dele) e a Máquina de perto (do alto do pulo, de mais longe).
    Ver no F6 se chegar perto da Mula e da Cuca para jogar fica arriscado demais;
  - na foto do painel o Curupira fica mais longe da garrafa (onde o arco cai) e no alto do arco
    o frasco passa um pouco da borda de cima da foto. Ver se incomoda.

## Decisões em aberto

Nenhuma. As decisões fechadas estão no GDD (Questões em aberto → Resolvidas) e no TDD (seção 19).
Se um valor mudar no teste, atualizar o `.tres` e o GDD juntos e rodar
`game/testes/verificar_desvio.gd` (TDD 15.3) para ver se ainda dá para desviar.

## Arte

- **Animações novas** (gerador): `dano` (susto, 4 quadros) e `transicao` (24 quadros, 2 s) nos
  quatro chefes, `dano` novo do Curupira (5 quadros) e a faísca de acerto
  (`curupira/efeitos/acerto_1..6.png`).
- **Bola de Fogo do jogador.** Usa a bola da Mula, que só tem o desenho de lado: na
  diagonal e para cima ela voa de lado. Desenhar no gerador, com uma imagem por direção,
  como a folha.
- **Arte antiga.** Foi para `art/antiga/` e saiu do jogo. Só as folhas do dash
  (`game/assets/efeitos/folha.png`) continuam em uso, e por isso o filtro padrão do projeto
  ainda é `Linear`.

## Repositório

- **Teasers.** `*.mp4` agora vai pelo LFS (`.gitattributes`). Mesmo assim, o commit `4db5d5b`
  ainda guarda os três vídeos inteiros (~205 MB) no histórico, e todo clone baixa esse peso.
  - Tirar de lá exige reescrever o histórico (`git lfs migrate`) e dar force push, então só
    se a dupla decidir junta.
  - O LFS do GitHub tem cota de armazenamento e de banda, e cada versão nova de um teaser
    ocupa espaço lá.
- **Export.** Ao criar o `export_presets.cfg`, incluir `*.json` no filtro de arquivos
  não-recurso, senão os pontos e as âncoras da pixel art somem no build (TDD 10.3).
