# Direcao artistica — Jardim do Ultimo Suspiro

Referencia: concept pixel art do cemiterio Santa Mortalha e sprites criados em novembro de 2026. Esta entrega adapta a composicao para **componentes SVG independentes**, posicionados no mapa em `scripts/map_art.gd`.

## Posicoes e mapa
- Terreno modular de 64 x 64; caminhos em lajes roxas.
- Capela administrativa: (204,120), tamanho 485x344; acesso na frente, interacao (430,490).
- Quadra B: seis jazigos por fileira em tres fileiras; o B-13 usa sprite realcado e interacao proxima a (1110,365).
- Oficina: (1116,628) tamanho 324x225; interacao na porta (1255,870).
- Portao principal: (650,792), tamanho 250x171.
- Seu Osvaldo: (725,670); Baltazar: (365,560).
- Fonte, estatua de anjo, dois jazigos familiares, arvores lilases, postes e aboboras.

## Resolucao e performance
Godot 4.7.2, viewport 1152x648, mundo 1536x960, arte 2D sem iluminacao fisica. SVGs separados para substituicao futura por PNGs pixel art de alta fidelidade; renderizacao GL Compatibility para navegador.

## Animacao
Protagonista com 4 direcoes x 2 frames de caminhada; Seu Osvaldo e Baltazar com 4 direcoes x 2 frames estruturados em assets. O mapa usa poses frontais dos NPCs nesta versao; as animacoes completas ficarao para as proximas etapas.

## Regras narrativas
Comedia com burocracia e personagens, nunca com a dor das familias. Valores do jogo sao ficticios e regras profissionais requerem validacao especifica.

## Acabamento municipal — Entrega 27
A prioridade passa a ser melhorar a leitura e a unidade do que já existe.
Objetos repetidos compartilham a biblioteca de PNGs em `assets/props/municipal`.
O atlas antigo continua a fornecer fachadas e NPCs e as lápides mantêm
seus sprites individuais. Os novos objetos são dimensionados sem deformação
e ancorados nos pés; utilizam o mesmo mapa lógico e oclusão do personagem.
Na interface, seis ícones próprios em `assets/hud/expediente` acompanham
texto nativo legível e contraste âmbar/lilás. Mantém-se a marca de abóbora,
sem tornar cada objeto uma abóbora. A aceitação final requer revisão
visual em PC e Android de todos os interiores, atividades e transições.

## Entrega 29 — aventuras e leitura visual
Seis panoramas exclusivos (cemitério, bosque, catacumbas, arquivo, torre,
jardim ao amanhecer) emolduram a plataforma com parallax horizontal.
Vigilante arredondada, perseguidora alongada e investidora pontiaguda
têm silhuetas diferentes, independentemente da cor. Cristal, lanterna,
canteiro seco, vassoura, regador e pingente mágico reforçam a leitura.
PNGs transparentes e WEBPs recortados individualmente, sem textos
embutidos. Os sprites de personagens e as abóboras Asas do Medo já
aprovados são preservados.

## Entrega 30 — Capela do Último Adeus
O conjunto vinho, dourado e violeta dos vitrais e mobiliário foi preservado.
Quatro novos vasos baixos e quatro luminárias mais baixas ladeiam o caixão,
diferenciando as estações altas laterais. Sombras suaves se ancoram nos pés
dos móveis; a luminosidade radial e a oscilação sutil não obscurecem o
jogador. As vistas laterais de Anselmo substituem o uso da frente quando
ele olha para os lados; os visitantes anônimos voltam-se ao altar na
cerimônia. Arte original em 12 PNGs transparentes. As texturas aprovadas
de instrumentos, personagens frontais, caixões e retratos permanecem.

## Entrega 31 — Empório e Crematório
A paleta vinho, púrpura, dourado antigo e papel quente acompanha os
catálogos existentes. O balcão e o armário substituem móveis genéricos,
sem mover suas bases sólidas. Cinério e Violeta têm perfis laterais e de
costas mantendo as poses frontais anteriores. As urnas são recortadas pela
área alfa para assentar nas prateleiras; estoque indisponível tem cor
atenuada e legenda textual. Na reserva real, o console recebe a urna
exata e uma lanterna de papel, tanto na sala como no livro ilustrado.
PNG com transparência: 8 peças de sala, 6 peças de interface.

## Entrega 32 — Ofícios nos interiores técnicos
Seis perfis de Arquimedes, Penélope e Clotilde preservam os desenhos
frontais aprovados, com lado direito espelhado. Cadeiras, armário de fichas,
caixa de ferramentas, estante de tecidos, armário fechado e bandejas de
encaminhamento reutilizam os pontos de colisão anteriores. Seis ícones
ilustram as duas maquetes. Paleta vinho/ouro na garagem; verde sálvia,
teal e ouro envelhecido no hospital e na conservação. A oficina usa
a mesma arquitetura da garagem, em vez de um fundo geométrico simples.

### Entrega 33 — sinalização e atlas
Os medalhões distinguem atividades via forma e cor, não apenas texto. Placas
de madeira em ameixa, verde e turquesa usam a mesma base física aprovada.
Mosaicos e estandartes repetem a linguagem de pedra, dourado envelhecido,
a abóbora laranja e asas. A luz é radial e compartilhada; o efeito e as três
abóboras animadas são limitados à vizinhança visível. Preservar fachadas,
dimensões, rotas e NPCs já finalizados. Não confundir a marca opcional com
a missão nem tratar o desenho esquemático como percurso de navegação.

### Entrega 34 — reconhecimento de ofícios
As seis medalhas de arte gótica (ouro envelhecido, ameixa, âmbar,
verde-petróleo e violeta) compartilham a moldura municipal. A abóbora alada
identifica apenas o núcleo de fantasia. Medalhões incompletos ficam
atenuados e apresentam contagem textual; os conquistados exibem a arte
integral. O reconhecimento utiliza uma faixa fora das escolhas de diálogo
e sem capturar cliques. Confirmacões de ações usam um contorno breve com
texto existente, sem piscar a tela nem exigir percepção de cor.
