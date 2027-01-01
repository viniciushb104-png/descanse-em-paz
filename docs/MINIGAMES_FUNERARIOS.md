# Caderno de ofícios — plano de minigames de Santa Mortalha

A atividade pratica uma habilidade, pertence a um lugar e ajuda a contar
uma história. O humor gótico recai sobre a burocracia e os personagens, não
sobre o sofrimento das famílias. O treinamento é opcional, com valores e
registros fictícios; não é formação profissional nem liberação de serviços.

## Planejamento original recuperado e estado da implementação

| Atividade | Mecânica e estado atual | Papel narrativo e aprendizagem |
| --- | --- | --- |
| Translado | Tela própria de corrida arcade, integrada à frota; continuar aprimorando percursos, variedade e feedback. | Garagem, entregas e responsabilidade pelo transporte; planejamento e atenção. |
| Ofício de Osvaldo | Minigame próprio de escavação, ordem de sepultamento e gate do velório. | Osvaldo ensina o trabalho do coveiro; respeito à identificação e ao local. |
| Último Adeus | Entrega 25: maquete visual com cinco categorias, quatro ensaios e edição da ordem ativa. | Famílias, despedida, preferências culturais e orçamento. |
| Estoque dos Mortais | Entrega 18: três tabuleiros originais para empurrar e posicionar caixas; checkpoint e desfazer. | Gervásio, Empório; organizar estoques e manter circulação livre. |
| Baltazar e os Boletos Malditos | Entrega 23: quatro turnos com extrato, conciliação de comprovantes, duplicatas e fechamento com compromissos e reserva. | Distinguir entradas, saídas, previsão, saldo, autorização e pendências. |
| Guardiões do Jardim | Entrega 21: três quadras, movimento contínuo, ferramentas, fonte e criaturas com caminhos próprios. | Manutenção e Osvaldo; conservação e acesso seguro. |
| Fantasma Fora do Lugar | Aventura própria de plataforma, seis fases. | Osvaldo e o fantasma; sinalização dos setores através da fantasia. |
| Flores para a Eternidade | Entrega 22: bancada visual de composição com cinco encomendas, hastes arrastáveis, recipientes e revisão de orçamento. | Umbra, Anselmo e famílias; preferências, preços e respeito à recusa. |
| Plantão da Meia-Noite | Entrega 19: três arenas de ação no sonho de Baltazar; inimigos, esquiva, clarão, refúgios e checkpoints. | Sonho de Baltazar; observar luzes, riscos e caminhos. |
| Oficina da Última Viagem | Entrega 24: quatro veículos, 24 pontos, ferramentas, medidor lúdico, registro e decisão de encaminhar. | Arquimedes e Osvaldo; observação preventiva, registro e revisão sem improvisação. |
| O Arquivo dos Esquecidos | Entrega 18: seis dossiês de treinamento, comparação de campos, dois carimbos e retomada. | Baltazar/Marcela; detectar inconsistências sem inventar dados nem autorizações. |
| Memórias de Osvaldo | Jogo de pares inicial; ampliar memória visual e história de cada jazigo. | Osvaldo; rastreabilidade e memória respeitosa. |

Outras atividades: O Memorial sem Nome (oficina de placas especiais), O Segredo da
Cripta (três labirintos táticos), As Violetas de Santa Mortalha (coleta), O Livro dos
Ausentes (triagem). A missão Lanternas de Celeste tem minigame próprio de
registros de encaminhamento de cremação. Não confundir esse serviço com
treino de arquivo. Preservar todas estas atividades e sua progressão.

## Entrega 18 — Primeiro Caderno de Ofícios

- Gervásio oferece três mapas novos no Empório: A primeira reposição,
  Duas coleções e Mostruário da Umbra. Mova-se pela grade com setas/WASD,
  observando o espaço livre atrás de cada caixa. As caixas dos caixões,
  urnas e adornos têm os respectivos destinos. Não se pode puxar caixas
  nem bloquear os corredores marcados. Há desfazer (Z), reiniciar (R),
  sair com checkpoint (Esc), controles de toque e nenhum cronômetro.
- Baltazar oferece seis pastas fictícias no Arquivo Legal; Marcela também
  oferece o treinamento. Compare uma ficha de referência com duas cópias
  e marque apenas os campos divergentes (1–8 ou clique/toque). Use
  Conferido (C) ou Pendência (P), revise e prossiga; o resultado explica
  o que foi aprendido. Não há documentos reais ou liberação de serviço.
- O estoque rende até R$ 45 e o arquivo até R$ 50 fictícios por dia,
  preservando a economia existente e a regra de recompensa diária única.
  O diário guarda a melhor qualidade e permite retomar os treinos.
- Conclua ambos e volte ao Arquivo Legal do escritório. Baltazar
  reconhece o Primeiro Caderno de Ofícios, concede +2 de reputação uma
  única vez e registra no diário. Não é certificado profissional.
- O checkpoint guarda o tabuleiro atual, etapa e contador (o histórico
  de desfazer não é salvo entre sessões); no arquivo, pasta, marcas e
  revisões. O treino não altera estoque efetivo, campanha, registro de
  cremação, O Último Bilhete ou O Dia das Portas Abertas.
- Oito novos sprites originais em `assets/minigames/stock` e
  `assets/minigames/archive`, com transparência. Composição em 1152×648.
  Teste automatizado verifica geometria dos botões, soluções, marcas,
  carimbos, persistência, economia, reconhecimento e integração com NPCs.
  Inspeção visual interativa no Web/Android ainda deve ser feita.

## Próximos lotes (prioridade sugerida)

1. Oficina: sintomas fictícios, pistas e diagnóstico por inspeção visual,
   bancada de peças, seleção do encaminhamento adequado, níveis e feedback
   de Osvaldo. Não ensinar reparos técnicos de veículos reais.
2. Flores: sprites independentes e bandeja de composição, encomendas de
   personagens, orçamento e preferências sem associar uma religião/cultura
   a uma regra universal; aprovação com feedback das famílias.
3. Jardim: caminhada e ferramentas, folhas, caminhos e obstáculos,
   projetos narrativos de restauração conectados ao viveiro e ao memorial.
4. Baltazar: conciliação simples, comprovantes e revisão de orçamento;
   simulações fictícias e sem aconselhamento contábil.
5. Ronda, memória, expansão da necrópole: fases próprias e histórias
   interligadas. Revisitar os jogos já especializados e ampliar variedade.

Todos os lotes devem manter IDs, saves antigos, progresso de missões e
economia; introduzir as mecânicas com tutorial diegético; exigir decisões
atentas em vez de pressionar com tempo nas atividades sensíveis; e testar
controles móveis, persistência e conclusão. Objetivo: transformar o
caderno em um eixo de progressão opcional pelos diferentes ofícios, sem
substituir a campanha principal.

## Entrega 19 — ação, fantasia e ritmo

O pedido de mais movimento levou a uma mudança deliberada no plano do
Plantão da Meia-Noite: em vez de uma segunda plataforma semelhante ao
Fantasminha, ele se torna uma aventura top-down de ação. A ronda acontece
no sonho de Baltazar, e as criaturas são sombras mágicas, não pessoas
falecidas nem clientes do cemitério. O tema funerário aparece na iluminação,
conservação de acessos, identificação dos setores e no humor dos NPCs.

| Ronda | Lanternas | Sombras | Mecânica nova |
| --- | ---: | ---: | --- |
| A Quadra dos Sussurros | 3 | 2 | Deslocamento, clarão e esquiva |
| O Jardim que Cochila | 4 | 4 | Perseguição e navegação por corredores |
| A Última Luz de Santa Mortalha | 5 | 5 | Investida anunciada e escolha de refúgios |

- Movimentação contínua, colisão em subpassos (também durante esquiva),
  direção de caminhada com atlas do protagonista e profundidade de objetos.
- Clarão de luz (Espaço ou botão) reacende lanternas próximas, interrompe
  investidas e atordoa sombras temporariamente. Não atravessa obstáculos.
  Esquiva (Shift ou botão) dá velocidade e proteção breve. Ambos recarregam.
- Três pontos de coragem, proteção breve contra sustos repetidos,
  pausa e tentativa ilimitada sem perda de dinheiro. Áreas de luz acesa
  são refúgios. Sem cronômetro compulsório.
- Três comportamentos: rondante, perseguidor que contorna obstáculos,
  e investidor com aviso visual antes da arrancada. Sem violência gráfica.
- Controles WASD/setas, direção por toque no mapa ou botões; ações
  simultâneas por multitouch. P pausa/retoma, Enter avança, Esc guarda
  e sai, M silencia os novos efeitos. Botão de som na interface.
- Cinco efeitos sonoros sintéticos originais e breves (não música):
  clarão, lanterna, esquiva, susto e portão. Arte reaproveita os
  sprites aprovados do cemitério, com sombras desenhadas e partículas/luz.
- Entrada pela conversa de Baltazar no cemitério, por Seu Osvaldo quando
  disponível e pelo diário. Ao concluir, conquista narrativa **Guardião
  das Lanternas**, melhor qualidade no Caderno de Ofícios, e até R$ 50
  fictícios/ +1 reputação conforme a regra diária já existente.
- Salvar guarda a próxima ronda concluída, não a posição dentro de uma
  ronda em andamento: regressa ao início da ronda sem perder as fases
  anteriores. Sem alteração na missão, estoque, horário, famílias ou
  autorização de serviço. Desafios repetíveis, prêmio apenas uma vez/dia.

### Direção para próximos lotes

Alternar a cadência da campanha entre conversas necessárias e atividades
que exigem habilidade: translado (arcade), ronda (ação), fantasminha
(plataforma), depósito (puzzle), jardim (ferramentas e deslocamento),
flores (criatividade e montagem), oficina (diagnóstico e montagem),
arquivo (investigação). Oferecer treinos independentes do serviço real e
conectar conquistas à história. A próxima atividade de jardim pode usar
coleta, limpeza, obstáculos e metas opcionais de desempenho, preservando
o respeito ao cemitério. Não transformar procedimentos profissionais em
instruções de ação arriscada.

## Entrega 21 — Guardiões do Jardim

| Quadra | Folhas | Canteiros | Abóboras |
| --- | ---: | ---: | ---: |
| Alameda das Saudades | 5 | 2 | 1 |
| Canteiros da Névoa | 6 | 3 | 2 |
| Festival das Lanternas | 7 | 4 | 3 |

Sem cronômetro nem combate: o desafio vem do percurso, uso correto da
ferramenta, água limitada e abóboras móveis. As criaturas retornam pelo
caminho navegável, sem atravessar túmulos. A fonte reabastece duas doses;
o portão abre após todos os objetivos. A magia é explicitamente ficcional.
A atividade não autoriza serviços reais nem substitui a campanha.

Varrer, regar e convidar as abóboras são ações por proximidade, com
feedback visual e sonoro. Salvamento guarda folhas, flores, criaturas
já devolvidas, água, ferramenta, posição e quadra. Uma criatura a caminho
volta a passear se a partida for interrompida antes de chegar ao canteiro.
Concluir rende até R$ 35 fictícios e +1 reputação uma vez por dia.

## Entrega 22 — Flores para a Eternidade

| Encomenda | Mecânica | Aprendizado |
| --- | --- | --- |
| Lírios de Artur | Três hastes, vaso e destaque central | Simplicidade e memória de Artur |
| As cartas de Rosa | Cinco hastes, taça, equilíbrio, limite R$ 35 | Honrar a lembrança sem ostentação |
| A melodia de Augusto | Simetria, rosas, laço autorizado | Acabamento e consentimento, orçamento R$ 55 |
| Vigília das Violetas | Coroa, quatro tipos de hastes, laço opcional | Homenagem comunitária, respeito cultural |
| A escolha de não encomendar | Sem composição nem adornos | Respeitar uma recusa, sem venda ou cobrança |

A bancada usa cinco espaços selecionáveis, nove sprites modulares,
recipiente, laço, total simulado e feedback sobre a primeira divergência.
Arraste da paleta ou entre espaços, toque/clique, teclado, retirar e desfazer.
O jogador pode revisar quantas vezes quiser; a atividade não cobra
flores, não altera o arranjo real de um velório e não libera sepultamentos.
A aprovação só é possível quando o pedido e o orçamento conferem.
O progresso (encomenda, hastes, base, laço, seleção, aprovação) é salvo
pelo Caderno de Ofícios; conclusão rende R$ 40 fictícios e +1 reputação
uma vez ao dia, com título Florista das Memórias.

## Entrega 23 — Baltazar e os Boletos Malditos

| Turno | Papéis | Linhas de extrato | Desafio |
| --- | ---: | ---: | --- |
| O primeiro expediente | 5 | 3 | Identificar via repetida, previsão e lançamento confirmado |
| A fatura que mudou de valor | 6 | 4 | Referência igual, valor diferente; comprovante corrigido |
| O crédito da névoa | 5 | 4 | Crédito desconhecido permanece no banco, não no limite do treino |
| O festival dos boletos malditos | 7 | 5 | Débito desconhecido reduz saldo; duplicatas e referências distintas |

Primeiro o jogador compara referência, valor com sinal e prova
apresentada. Só pode vincular uma linha ainda aberta; papéis sem par
ficam em revisão. Depois de tratar todos os papéis, marca movimentos do
extrato sem comprovação. O saldo do extrato permanece o mesmo: o valor
conferido é a soma do saldo inicial com as linhas vinculadas.

O planejamento tem compromissos obrigatórios, opções autorizadas,
itens não autorizados e uma reserva fictícia acordada. O limite
conservador **deste exercício** é saldo do extrato menos créditos
positivos ainda não conciliados, com mínimo zero. Débitos já reduzem
esse saldo. Não se calcula lucro nem se executam pagamentos.
Sem cronômetro, punição por revisar ou gasto de estoque do jogo.
Teclado, botões, dicas, carimbos, retratos expressivos e retomada.
Concluir quatro turnos registra Mestre do Caixa Sombrio e rende até
R$ 50 fictícios, +1 reputação uma vez por dia, pelo caderno de ofícios.

## Entrega 24 — Oficina da Última Viagem

| Veículo de treino | Pontos | Pendências do cenário |
| --- | ---: | ---: |
| Limousine da Última Viagem | 6 | 0 |
| Vigia Verde | 6 | 2 |
| Noite Azul | 6 | 3 |
| Aurora Vinho | 6 | 0 |

Inspecione os quatro pontos no carro e dois na bancada, com lanterna,
medidor, scanner de fantasia e prancheta. Os pontos de rodas e painel
têm uma janela de precisão no medidor lúdico, que diminui por fase;
o modo assistido torna a captura imediata. Não existe dano, perda de
dinheiro, cronômetro de missão nem instrução de reparo real. Perda de
foco interrompe uma leitura manual sem perder as pistas registradas.

O jogador registra cada observação como conferida ou encaminhada à
revisão, de acordo com a ficha simulada, e só fecha após os seis pontos.
A existência de uma pendência exige retenção no exercício; o resultado
nunca autoriza um veículo real ou muda uma ordem do jogo. O progresso
guarda veículo, ferramenta, pontos observados, registro, assistência
e fechamento. A recompensa diária permanece R$ 45 fictícios e +1
reputação, com título Guardião da Frota. Após a conclusão há um botão
explícito para iniciar o treino gratuito de Translado já existente.

## Entrega 25 — O Último Adeus

Anselmo oferece quatro ensaios em que a escuta se transforma em decoração:
Ernesto (tranquilidade), Artur (simplicidade e lírios), Rosa (carta e
luz natural), Augusto (violino e objeto de família). Não existe certo ou
errado estético universal: a conferência compara o pedido explícito de
cada família, não o preço ou a ostentação.

Selecione categoria (1–5), opção (Q/W/E/R), confira (Enter), revise ou
limpe a escolha. Os mesmos controles estão disponíveis por toque.
Ouvir música é voluntário; silêncio é escolha válida. Na ordem ativa,
Esc descarta a edição, e Guardar rascunho aplica apenas a decoração.
Nos ensaios, Esc guarda o progresso e retorna ao mundo. O jogador pode
retomar o Caderno sem repetir toda a sequência. A maquete é demonstrativa,
sem pessoas, e utiliza os objetos originais, não uma fachada estática.

## Entrega 26 — Os Mistérios da Necrópole, parte I

O memorial ganha três casos de identificação por fontes. O jogador
escolhe código da placa (M, não os jazigos L da fila de sepultamentos),
nome e ano; a inscrição visual acompanha as escolhas. O último registro
fica com data pendente. Eudóxia encaminha o símbolo de violeta à Cripta.

Na cripta, três tabuleiros com rotas e patrulhas originais, sem cronômetro
obrigatório. Setas/WASD, toque em células vizinhas ou botões; segurar a
direção permite caminhada. Cada passo ou Esperar (Espaço) avança a sombra.
Os lampiões acesos viram refúgios; susto retorna ao último lampião, com
chaves e luzes preservadas. O portal exige todas as luzes e a chave;
a abóbora alada permite quatro passos seguros (F/Clarão). A última ala
indica o Viveiro. São regras de fantasia, não instruções de acesso a
locais funerários reais.

As duas atividades têm retomada, prêmios originais de até R$65/R$80
fictícios por dia (qualidade da cripta reduz com sustos, sem perder o
progresso) e reconhecimento no Caderno. A progressão existente não é
apagada em saves anteriores. A especialização do Viveiro, Casa da
Memória e Memórias de Osvaldo continua como próximo lote.

## Entrega 28 — lapidar as atividades existentes
A rota do Translado passa por seis regiões com ritmos sugeridos fictícios,
avisos de tráfego e redução para a chegada. O jogador precisa soltar o
acelerador ou frear e parar; a passagem na linha sem parar não encerra.
A avaliação mede a distância em ritmo cuidadoso (não o tempo parado),
impactos e a aproximação final. O treino não cobra nem premia dinheiro;
o serviço remunerado mantém a economia anterior. Pausa e perda de foco
limpam comandos mantidos, e deslizamento de toque não prende o pedal.

O Ofício de Osvaldo, implementado anteriormente mas sem entrada jogável,
retorna como ensaio opcional na maquete: ferramentas, cuidado do entorno,
terra animada, despedida simbólica e organização da memória. Cada etapa
tem um motivo pedagógico. O progresso e a melhor avaliação persistem
separadamente da fila. A escavação no mapa, com autorização e velório,
continua sendo a execução do serviço, jamais substituída pelo ensaio.
Não se adicionam regiões ou novas missões à campanha.

## Entrega 29 — acabamento das aventuras
O Fantasma Fora do Lugar mantém seis fases e as lições de identificação,
acessibilidade, registro, manutenção e memória. Seis ambientes
ilustrados diferenciam os capítulos. A margem de 140 ms para o comando
de pulo e 110 ms após a borda torna a plataforma mais responsiva;
a pausa manual é separada da conclusão e não grava avanço.

O Plantão da Meia-Noite mantém suas três rondas, lanternas, clarão,
esquiva e inimigos com três silhuetas. O toque mantido procura uma
rota pelas células livres, enquanto o direcional continua manual.
O destaque da lanterna só ocorre quando ela pode ser acesa. Ao fim
de cada ronda, uma reflexão sobre manutenção, circulação ou segurança.

Os Guardiões do Jardim preservam as três quadras. A ferramenta selecionada
é visível, os botões 1–3 permitem troca direta e o alvo usa a mesma
função que executa a interação. As folhas, canteiros, fonte e abóboras
representam cuidado do espaço; a magia permanece simbólica. Saves
anteriores continuam válidos; novos saves preservam abóboras a caminho
do abrigo. Não há alteração econômica ou de progressão da campanha.

## Entrega 30 — O Último Adeus e a capela
O mesmo planejador visual mantém os quatro ensaios e a edição de ordens.
Visão geral e ampliação contextual (Z ou botão) são modos de apresentação:
não mudam o save, o rascunho, estoque ou avaliação. Os três diagramas
mostram os assentos reais; dicas relacionam cada escolha ao cuidado e à
preferência da família. A indicação de etapa é derivada da ordem:
preparação, sala pronta, recepção, despedida e encerramento. O fluxo
previsto de autorização, velório e sepultamento continua intacto.

## Entrega 31 — Lanternas de Celeste: livro de rastreabilidade
A atividade existente passa a representar fichas, etiquetas e envelopes em
cartões ilustrados. O jogador compara a identificação, o vínculo e o destino,
então arrasta a ficha para o livro ou seleciona e confirma. Teclas 1–3,
Enter e Escape equivalem ao toque. Selecionar não salva nem pontua;
somente conferir altera o checkpoint. O erro recebe uma pista contextual e
não abre a etapa. A conclusão ainda exige ação explícita e a entrega
continua na Umbra. Mantidos valores, condições, três registros e
fórmula de avaliação. A lanterna conecta o ofício à lembrança de Celeste,
sem tempo de pressão nem representação de técnicas crematórias.

## Entrega 32 — Ofícios do hospital e da conservação
- **Caminho da Ficha**: dois mapas 7×5, movimentação por setas/WASD
  ou toque na célula vizinha. A pasta com o código da ordem deve chegar
  ao balcão indicado. Envelope de outra ordem permanece no local;
  portões fechados impedem passagem. A entrega exige ficha conferida.
  Aprendizado: privacidade, identificação e encaminhamento, em maquete.
- **A Bancada de Clotilde**: duas montagens da exposição fictícia, seis
  objetos por montagem; arraste ou selecione e escolha um de três destinos.
  Os objetos têm contexto e destino conferido, e a tentativa incorreta
  recebe explicação sem penalizar a campanha. Não envolve técnicas
  clínicas, preparação corporal, manejo real de resíduos ou dados reais.
- **Oficina da Última Viagem**: arte do cenário, bancada, ferramentas e
  indicador de ferramenta ativa; sem mudar os quatro carros, as seis
  áreas de inspeção ou o sistema de captura e assistência.
- Treinos hospitalar e cultural registrados no Caderno de Ofícios,
  retomáveis. Nenhum deles permite concluir automaticamente as etapas
  principais; os diálogos e autorizações fictícias permanecem.

### Orientação municipal — Entrega 33
O Atlas de Santa Mortalha conecta os ofícios e aventuras existentes:
Hospital/Caminho da Ficha, garagem/frota, Clotilde/maquete cultural, capela,
crematório, fiscalização, Empório, Escritório e as aventuras dos memoriais.
Consultar e marcar não equivale a iniciar o serviço ou completar a missão.
A disponibilidade e os requisitos continuam nos NPCs e sistemas originais.

### Caderno ilustrado — Entrega 34
| Núcleo | Atividades registradas |
| --- | --- |
| Registros | Estoque, arquivo, finanças |
| Jardim | Memórias, Guardiões do Jardim, maquete de Osvaldo |
| Última viagem | Oficina da Última Viagem, translado |
| Último adeus | Caminho da Ficha, flores, ensaio da capela |
| Lembranças | Bancada de Clotilde, memorial, viveiro, livro dos ausentes e conferência da jornada de Celeste |
| Meia-noite | Fantasma Fora do Lugar, Plantão da Meia-Noite, cripta |

Completar um conjunto dá um medalhão simbólico. Nenhum medalhão altera a
economia, os casos ou as autorizações. O progresso real dos exercícios
continua a determinar os acessos. Os 19 registros observam resultados
existentes, inclusive as melhores notas já salvas, sem atribuir notas
retrospectivas aos registros legados quando não existe nota.
