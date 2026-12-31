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
| Último Adeus | Sistema de cerimônia e escolhas de catálogo na capela; ampliar montagem visual e diferentes encomendas. | Famílias, despedida, preferências culturais e orçamento. |
| Estoque dos Mortais | Entrega 18: três tabuleiros originais para empurrar e posicionar caixas; checkpoint e desfazer. | Gervásio, Empório; organizar estoques e manter circulação livre. |
| Baltazar e os Boletos Malditos | Triagem inicial de documentos via atividade genérica; reformular em mesa de caixa. | Distinguir entradas, saídas, reservas e pendências. |
| Jardim do Último Suspiro | Percurso inicial em grade; reformular como manutenção de jardins com ferramentas. | Manutenção e Osvaldo; conservação e acesso seguro. |
| Fantasma Fora do Lugar | Aventura própria de plataforma, seis fases. | Osvaldo e o fantasma; sinalização dos setores através da fantasia. |
| Flores para a Eternidade | Escolhas iniciais de arranjos no modo genérico; desenvolver composição visual interativa. | Umbra e famílias; preferências, cores, orçamento e escuta. |
| Plantão da Meia-Noite | Plataforma inicial genérica; criar níveis, iluminação e elementos de ronda próprios. | Sonho de Baltazar; observar luzes, riscos e caminhos. |
| Oficina do Osvaldo | Triagem simples da frota; criar bancada de diagnóstico com pistas e peças próprias. | Garagem; reconhecer sintomas fictícios e encaminhar manutenção sem improvisos. |
| O Arquivo dos Esquecidos | Entrega 18: seis dossiês de treinamento, comparação de campos, dois carimbos e retomada. | Baltazar/Marcela; detectar inconsistências sem inventar dados nem autorizações. |
| Memórias de Osvaldo | Jogo de pares inicial; ampliar memória visual e história de cada jazigo. | Osvaldo; rastreabilidade e memória respeitosa. |

Outras atividades existentes: O Memorial sem Nome (sequência), O Segredo da
Cripta (labirinto), As Violetas de Santa Mortalha (coleta), O Livro dos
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
