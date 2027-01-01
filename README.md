# 💀 Descanse em Paz & Pague em Dia

**“A morte é inevitável. A burocracia também.”**

Jogo de comédia gótica e administração funerária, criado por **Vinicius Diniz — Asas do Medo Games**, em Godot 4.7.2.

## Protótipo 0.4 — mapa reorganizado e jogabilidade restaurada
- Explore o cemitério de Santa Mortalha em perspectiva superior;
- converse com Seu Osvaldo e com Baltazar, o contador fantasma;
- confira documentação, reserve um jazigo, registre o atendimento e faça manutenção;
- gerencie caixa, reputação, conformidade, horário e salvamento automático.

## Jogar online
Quando o GitHub Pages estiver ativado em **Settings → Pages → Build and deployment → Source: GitHub Actions**, cada atualização em `main` gera um novo jogo para Web. Endereço esperado, **apenas depois da primeira implantação bem-sucedida**:
https://viniciushb104-png.github.io/descanse-em-paz/

## Controles
**Computador:** WASD/setas = mover, **E** = interagir, **R** = resgatar o personagem para o caminho central, **Esc** = fechar. **Toque:** botões direcionais e Interagir na tela.

## Rodar na Godot
Abra `project.godot` na Godot **4.7.2** e pressione F5.

## Importante
Valores monetários fictícios; documentação e processos simplificados. Legislação, tarifas, prazos e normas específicas mudam por local e tipo de serviço. Não use o jogo como manual jurídico, contábil, sanitário ou profissional. Referências em `docs/REFERENCIAS.md`.

Código e arte originais reservados ao autor até definição de licença.

## Atualizacao V0.4 (23/11/2026)
O mapa foi redesenhado para preservar a leitura visual e o enquadramento dos predios; personagem agora usa um Sprite2D independente, com anel de localizacao. Salvamentos anteriores mantem a missao, mas reposicionam o jogador em local seguro. A camera inicial mostra o cemiterio completo. A CI testa presenca da textura e capacidade de deslocamento do jogador.

## Versao 0.5 — piso reorganizado
- Terreno em grid de **32 x 32 px**, com grama, terra e pedra.
- A grama nao repete quadriculados de imagens recortadas; caminho com pedras de juntas irregulares.
- **GroundLayer** desenha apenas o chao; **PropsLayer** conserva construcoes, objetos e NPCs.
- Rotas entre portao, administracao, oficina, jazigo B-13 e jardins sao validadas automaticamente.
- Personagem, camera, salvamento, controle e missao preservados.

## Versao 0.6 — Lote 1: 10 covas/tumulos reais
- 10 PNGs individuais, 4 covas e 6 tumulos, em `assets/props/` com transparencia.
- `GravesLayer` exibe os objetos sem cortes de atlas; `graves_layout.gd` define posicoes, escala e colisao por ID.
- O B-13 recebeu a imagem `Cova_01` com marcador dinamico, preservando a interacao e o progresso.
- Os tumulos genericos do atlas antigo nao sao mais desenhados; demais predios, personagens, logica e UI foram preservados.
- Novo smoke test confere as 10 texturas e verifica acesso e colisao da cova B-13.

## Versão 0.7 — Primeiras árvores góticas
- O cenário agora inclui 4 árvores novas retiradas das nossas artes originais, em `assets/trees/`.
- `TreeLayer` carrega PNGs independentes e evita os cortes do atlas anterior.
- A colisão corresponde apenas ao tronco/raízes; caminhos e missões permanecem acessíveis.
- As demais árvores criadas ficam para uma próxima rodada de posicionamento e testes.

## Versão 0.8 — Menu inicial gótico
- Tela inicial própria com lua, capela, árvores góticas e tipografia dramática.
- **Continuar expediente** verifica o salvamento local; **Novo jogo** exige confirmação se houver progresso.
- Painéis interativos **Como Jogar** e **Créditos**.
- No cemitério, **Esc** sem diálogo ou botão **MENU** permite salvar e voltar à abertura.
- Testes da Godot agora validam o menu e a preservação do jogo. Detalhes em `docs/MENU_V08.md`.

## Versão 0.9 — Distrito dos Eternos
- Mapa ampliado para 2432 x 1408 pixels; camera acompanha o protagonista com limites do terreno.
- Novos setores: hospital, sala de conservacao, crematório, garagem, carros funerarios, posto de fiscalizacao e Arquivo Legal.
- Nova campanha de sete etapas depois da primeira missao; cartorio, translado, biosseguranca, cremacao, ambiente e orcamento.
- Fontes oficiais e ressalvas em `docs/DISTRITO_V09.md` e `scripts/systems/legal_lessons.gd`.
- Primeiras construcoes do distrito sao **arte provisoria modular**, para substituir depois por sprites independentes.
- Antigos salvamentos ate a etapa 5 continuam validos; o proximo objetivo passa a ser o hospital.

## Versao 1.0 — Interiores, Emporio e clientes
- Distrito expandido para 3072 x 1408, Casa Funeraria Umbra e Emporio das Ultimas Coisas.
- Nove ambientes internos acessiveis por portas: escritorio, hospital, garagem, conservacao, crematorio, arquivo, fiscalizacao, funeraria e fornecedora.
- Protagonista pode caminhar nos interiores, conversar com atendentes e clientes, examinar catalogo e consultar mural.
- Campanha paralela de 20 atendimentos humanos com perfis variados (calmo, enlutado, estranho, desconfiado etc.).
- Estoque real no jogo: compra de caixoes e urnas cinerarias, custos ficticios e consumo por caso.
- Pausa e salvamento persistem entre exterior e interior. Testes automatizados evitam quebrar as versoes anteriores.
- Conteudo educacional refere-se ao CDC, ao registro civil, ao ambiente e a regras sanitarias, sempre com ressalvas locais.

## Sprint 1.1: interiores próprios e transição
- A oficina/manutencao agora e uma sala visitavel; sua fachada continua idêntica.
- Escritorio e oficina tem cenas individuais de arte em `scenes/interiors/`.
- Entradas e saidas usam cortinas goticas animadas de CanvasLayer, com troca no momento de fechamento.
- O progresso e o fluxo dos 20 casos foram preservados. Mais detalhes em `docs/SPRINT_V11.md`.

## Sprint 1.1 mobile
- Tela planejada para smartphone Android em modo paisagem, conservando o jogo no computador/Web.
- Joystick multitouch a esquerda, Interagir/Diario/Menu a direita, posicionados com ancoras.
- Caixas de dialogo centralizadas e rolaveis; botoes grandes com quebra de linha para casos longos.
- Controles touch somem nos dialogos e nas transicoes de porta.
- Android APK/AAB e publicacao na Google Play **ainda nao foram realizados**; `docs/MOBILE_V11.md` explica os proximos requisitos.

## Versao 1.1.1 — Sprites do escritorio e da manutencao
- 12 PNGs individuais extraidos do kit gótico do autor, com transparência.
- Escritório com mesa, tapete, vitral, estante, armário e porta.
- Oficina com bancada, painel de ferramentas, prateleiras, vitral, carrinho e porta.
- Transição com 8 quadros de animação gótica de porta ao entrar/sair.
- Fachadas e missões mantidas. Documentação: `docs/SPRITES_INTERIORES_V111.md`.

## Versão 1.2 — Diálogos e escolhas
- Vinte casos com textos próprios, pistas e quatro patamares de complexidade (2, 3, 4 ou 5 etapas).
- Humor acolhedor e abordagem séria são caminhos igualmente válidos quando responsáveis.
- Respostas parciais permitem revisão; atalhos inseguros bloqueiam a conclusão até serem corrigidos.
- Retratos provisórios modulares podem ser substituídos por character sheets em PNG sem mudar o motor.
- Decisões e reações persistem no save local. Narrativas em `scripts/systems/dialogue_scenes.gd`.

## Versao 1.2.1 — Ritmo mais agil
- E na porta entra direto na sala, sem pergunta. E na saida retorna ao mapa.
- Animacao de porta mais rapida com os oito quadros originais preservados.
- Resposta responsavel leva imediatamente a proxima fala; erros de risco exigem reparo, sem pular requisitos legais.
- Conclusao responsavel registra automaticamente o caso, com fonte legal opcional.
- Escolhas 1-4 e Enter para dialogos de uma opcao no PC; botoes touch mantidos.
- Ver docs/RITMO_V121.md.

## Versao 1.2.2 — Logo oficial no menu
- Logotipo gótico original como PNG transparente otimizado no canto superior esquerdo da tela inicial.
- Animacao discreta de balanço (~1,5°) como placa pendurada; sem queda ou interacao involuntaria.
- Titulo textual duplicado removido; botoes e fundo cinematografico preservados.
- Testes do menu ampliados. Ver `docs/MENU_LOGO_V122.md`.

## Correção do logo do menu (1.2.3)
- Corrigido PNG paletizado de baixa compatibilidade para **RGBA padrão** com transparência real.
- Prioridade de renderização explícita: fundo abaixo do logotipo e modais acima.
- Posição superior esquerda com 536x285 no viewport de 1152x648; balanço suave preservado.
- Teste de visibilidade agora verifica canal alfa, centro opaco, tamanho e prioridade de camada.

## Versão 1.2.6 — Diálogos com molduras individuais
- Interface inspirada nas caixas de Jack: janela de retrato, placa do nome, painel da fala e escolhas em área separada.
- 46 identidades de personagens/participantes registradas, com cores e adornos individuais.
- Retratos provisórios diferenciados, prontos para troca por PNG transparente de cada personagem em `assets/portraits/<id>.png`.
- Compatível com diálogos antigos, textos longos, teclado e celular horizontal.
- Detalhes: `docs/CAIXAS_DIALOGOS_V126.md`.

## Versão 1.2.7 — Molduras ilustradas
- Integração dos oito PNGs transparentes aprovados: base, três molduras de retrato, três placas vazias e botão ornamental.
- Baltazar, Seu Osvaldo e Madame Amália trocam imagens automaticamente. Para os demais, mantemos as molduras anteriores.
- Rostos dinâmicos permanecem visíveis atrás das molduras vazias; textos não são pintados nos PNGs.
- Testes de leitura e alternativas no PC/mobile, `tests/dialogue_lote1_smoke.gd`. Documentação: `docs/DIALOGUE_LOTE_01_V127.md`.

## Versão 1.2.8 — Retratos expressivos de Baltazar, Osvaldo e Amália
- 12 PNGs transparentes em `assets/portraits/expressions/`, quatro emoções por personagem, otimizados a 352×352.
- Sem molduras duplicadas: Osvaldo e Baltazar já usam ornamentos integrados, e Amália conserva a moldura externa do lote 1.
- Galeria interativa pelo Diário (tecla J no PC, botão Diário no celular), sem interferir no progresso.
- Expressões contextuais nos diálogos e fallback para os demais personagens. Teste dedicado em `tests/portraits_expressions_smoke.gd`.


## Minigame 02 — O Ofício de Osvaldo (primeira versão jogável)
- Sepultamentos são tarefas **práticas e interativas**, iniciadas pelo NPC Seu Osvaldo quando existe ordem autorizada; não são meros diálogos.
- O primeiro serviço do jazigo **B-13** é liberado depois da conferência documental, reserva e registro do atendimento inicial.
- Cinco ações em perspectiva 2D: selecionar ferramentas, limpar folhas, preparar o terreno, controlar a descida ilustrada do caixão e finalizar a sepultura.
- Funciona com mouse e toque; atalhos numéricos, setas e botão **Guardar e voltar** permitem controle e retomada do serviço.
- Fila de ordens e progresso são persistidos em `user://save.cfg`; a finalização aumenta os indicadores sem cobrar novamente a receita já registrada.
- Após a conclusão, a cova B-13 passa a apresentar uma sepultura finalizada no mapa.
- Casos sem sepultamento explícito (por exemplo cremação, orientações e simples compras) **não geram enterro** automaticamente.
- Teste de regressão: `tests/oficio_osvaldo_smoke.gd`. Detalhes e plano de expansão: `docs/MINIGAME_OSVALDO_V1.md`.

## Produção da versão completa — 27/12/2026
- Integridade de reserva e ocupação dos jazigos, escavação contextual retomável, recuperação de salvamento e Diário atualizado.
- **Missão alternativa Lanternas de Celeste:** após o caso 03, Madame Amália recebe a família. A jornada passa pela revista de urnas, Violeta, Baltazar e Seu Cinério, confere registros fictícios, reserva o modelo e conclui a entrega. A atividade de rastreabilidade é abstrata e não representa técnicas de cremação.
- Novo retrato ilustrado de Seu Cinério Brasa e testes de ponta a ponta do sepultamento atual e da jornada de Celeste.
- A produção completa continua em [docs/PRODUCAO_COMPLETA.md](docs/PRODUCAO_COMPLETA.md).

## Produção 15 — Revista Memórias que Permanecem (30/12/2026)
- 12 urnas cinerárias com sprites independentes de alta resolução e transparência, integradas às 16 páginas da revista.
- Consulta livre, compra de estoque e oferta familiar exibem o mesmo modelo, com valores nativos e regras de orçamento mantidas. Após comprar, o catálogo permanece na página adquirida.
- Identidade editorial própria do Empório e imagem da urna efetivamente reservada no Livro de Rastreabilidade da missão de Celeste.
- Produção da capa/contracapa e páginas editoriais continua; detalhes e próximos passos em [docs/PRODUCAO_COMPLETA.md](docs/PRODUCAO_COMPLETA.md).

## Produção completa 16 — Empório e revista de urnas
- Interior próprio do Empório das Últimas Coisas, dois gabinetes com os
  12 modelos de urnas do catálogo, circulação e profundidade compartilhadas.
- Retratos e sprites de Gervásio e Sra. Violeta, com entrada de Violeta
  no balcão respeitando a campanha.
- Cinério oferece consulta livre da revista no crematório; sem compras,
  cobranças, reservas ou alterações de estoque.
- Apresentação, entrega, orçamento e contracapa de *Memórias que Permanecem*
  ilustradas sem valores impressos; a capa original continua aguardando
  instalação. Veja os detalhes e ressalvas em `docs/PRODUCAO_COMPLETA.md`.

## Produção completa 17 — Santa Mortalha de portas abertas
- Novos interiores da Casa Funerária Umbra, Sala de Conservação e Posto de
  Fiscalização: arquitetura exclusiva, móveis, retratos e colisões.
- Madame Amália mantém suas seis poses originais; Dona Clotilde e Marcela
  Meia-Noite recebem sprites e retratos próprios.
- Missão opcional **O Dia das Portas Abertas**: planeje a exposição cultural
  em três ambientes, acompanhe o diário e receba a recompensa única de
  R$ 150 fictícios e +3 reputação. Progresso preservado pelo salvamento.
- 29 scripts de teste na CI, incluindo proteção do estoque, campanha,
  revista, circulação e das outras missões. Detalhes em
  `docs/PRODUCAO_COMPLETA.md`.

## Produção completa 18 — Primeiro Caderno de Ofícios
- **Estoque dos Mortais:** três tabuleiros próprios, caixa de caixões,
  urnas e adornos, corredores livres, desfazer e retomar progresso.
- **O Arquivo dos Esquecidos:** seis pastas fictícias de conferência,
  marcação de divergências, carimbos e feedback didático.
- Oito novos sprites, controles por teclado e toque, melhor qualidade
  no diário e reconhecimento narrativo de Baltazar após os dois treinos.
- O planejamento dos demais minigames, o estado atual e os próximos
  lotes estão em [docs/MINIGAMES_FUNERARIOS.md](docs/MINIGAMES_FUNERARIOS.md).

## Produção completa 19 — Plantão da Meia-Noite
- Nova aventura sobrenatural de ação: três arenas, 12 lanternas,
  sombras rondantes, perseguidoras e investidoras, esquiva e clarão.
- Encontre Baltazar no cemitério ou entre pela lista de atividades.
  Use WASD/setas, Shift para esquiva, Espaço para clarão; no celular
  use toque no mapa e os botões. P pausa, Esc guarda e sai.
- Cinco efeitos sonoros próprios, pausa, refúgios e checkpoints por
  ronda. Conquiste Guardião das Lanternas no diário.
- [Plano de minigames e próximos lotes](docs/MINIGAMES_FUNERARIOS.md).

## Produção completa 20 — Coleção Asas do Medo, Halloween
- 12 sprites originais de abóboras PNG transparentes, independentes,
  integrados às decorações, ao Translado e ao Plantão da Meia-Noite.
- Catálogo e manifesto em [assets/sprites/halloween/pumpkins](assets/sprites/halloween/pumpkins).
- Pacote de sprites para outros jogos (após publicação): [ZIP do lote 01](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Aboboras_Halloween_Lote01.zip).

## Produção completa 21 — Guardiões do Jardim

- Três quadras de manutenção com movimento contínuo, vassoura, regador,
  fonte de reabastecimento e resgate mágico de abóboras.
- Acesso pela Manutenção, Osvaldo quando disponível e Diário. Retomada
  dos objetivos da quadra; reconhecimento Guardião dos Jardins.
- Nove poses PNG transparentes do mascote alado, com voo, salto,
  expressões e magia no lobby e no jardim.
- [Pacote de animações](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Abobora_Animada_Lote01.zip) (disponível após publicação).
- [Critérios para a versão completa](docs/ROADMAP_RELEASE.md).

## Produção completa 22 — Flores para a Eternidade

- Bancada floral visual, cinco encomendas fictícias ligadas às histórias
  da cidade e ao aprendizado sobre respeito à recusa de adornos.
- Monte em cinco espaços, toque/clique ou arraste hastes, troque
  recipiente, confira orçamento, remova e desfaça. Sem cronômetro ou
  multas por tentar, sem cobrar itens reais.
- Acesso por Madame Amália, catálogo da Funerária, Anselmo na Capela
  e Diário. Checkpoint, melhor qualidade e título Florista das Memórias.
- [Pacote de 9 sprites modulares da floricultura](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Flores_para_a_Eternidade.zip) (após publicação).

## Produção completa 23 — Baltazar e os Boletos Malditos

- Quatro turnos originais de conciliação de papéis com extratos
  simulados (23 comprovantes, 16 movimentos, duplicidades, divergências,
  previsões e movimentos bancários sem comprovação).
- Fechamento interativo: compromissos, autorizações, reserva acordada
  e limite do exercício. O jogador pode revisar sem multa.
- Livro e mesa próprios, nove sprites modulares, boleto encantado,
  carimbos, efeitos e expressões de Baltazar.
- Checkpoints, Caderno de Ofícios e título Mestre do Caixa Sombrio.
  O exercício não efetua pagamentos nem altera contratos da campanha.
- [Pacote de sprites do escritório](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Baltazar_Boletos_Malditos.zip) (após publicação).

## Produção completa 24 — Oficina da Última Viagem

- Quatro carros de fantasia; 24 pontos interativos, quatro ferramentas,
  pistas, captura de medidor com janela que diminui entre fases,
  assistência sem precisão de tempo e decisão fictícia de revisão.
- Três novos modelos: Vigia Verde, Noite Azul e Aurora Vinho; preserva
  a limousine original. Nove PNGs novos, efeitos e mascote alado.
- Acesso por Arquimedes, veículo estacionado, manutenção e Diário.
  Título Guardião da Frota e opção de seguir para o treino de Translado,
  sem pagar, comprar, liberar serviços ou alterar o sprite de corrida.
- [Pacote de nove sprites da oficina](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Oficina_Ultima_Viagem.zip) (após publicação).
## Produção completa 25 — O Último Adeus

- Maquete interativa da capela com os mesmos sprites, arquitetura e
  disposição do salão: quatro flores, quatro luzes, quatro escolhas de
  música, três arranjos de cadeiras e quatro homenagens.
- Quatro ensaios narrativos com Ernesto, Artur, Rosa e Augusto, vinculados
  às memórias já escritas. Acesso por Anselmo e Diário; checkpoint e
  reconhecimento Guardião das Memórias.
- Na cerimônia agendada, os preparativos são editáveis na maquete:
  registrar, guardar rascunho ou descartar. A maquete não altera o salão
  até o registro, não mostra o homenageado no caixão e não recebe a família.
- A recepção, despedida e encerramento continuam ações separadas.
  Preserva modelo de caixão autorizado, estoque, finanças e documentos.
- Toque, teclado e audição opcional das três faixas instrumentais
  existentes. Sem cronômetro ou penalidade por revisão.

## Produção completa 26 — Os Mistérios da Necrópole, parte I

- Quatro fachadas novas e independentes: Memorial dos Esquecidos, Cripta,
  Viveiro das Violetas e Casa da Memória. Mantêm portas, estações,
  coordenadas e acessos. Nove sprites modulares complementares.
- O Memorial sem Nome: três inscrições fictícias com fontes, placa visual,
  identificação e campo sem prova. Os códigos M de placas históricas
  não correspondem a jazigos L reserváveis.
- O Segredo da Cripta: três labirintos táticos; caminhar e esperar
  movimentam as sombras, lampiões são refúgios, as chaves abrem o portal
  junto às luzes. A abóbora Asas do Medo concede quatro passos de clarão.
- Toque (botões ou células adjacentes), teclado, efeitos voluntários,
  checkpoints, reconhecimento e prêmios diários originais. Mantém a
  cadeia Memorial → Cripta → Viveiro → Casa da Memória.
- [Pacote de 13 sprites](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Necropole_Santa_Mortalha.zip) (após publicação).

## Produção completa 27 — Acabamento do expediente
- Nove sprites de mobiliário municipal: estátua, fonte, banco, lampião,
  sebe, canteiro, dois jazigos familiares e carro funerário estacionado.
  Usados nos jardins, Necrópole, distrito, Plantão da Meia-Noite e Jardim
  das Memórias; preservam proporções e âncoras. Fachadas e lápides
  individuais aprovadas continuam intactas.
- Seis ícones originais do expediente: relógio, caixa, reputação,
  conformidade, mapa e diário. HUD mais legível, atalhos e mensagens
  adaptados ao teclado e toque, sem sobreposição às caixas de diálogo.
- A orientação é derivada de cada caso e ordem: doze etapas iniciais,
  vinte atendimentos, velório (preparação, recepção, despedida e
  encerramento), Osvaldo e jazigo. Indicador de proximidade e direção
  aproximada; não é GPS ou rota livre de obstáculos. O diário explica
  a finalidade pedagógica sem alterar a avaliação nem antecipar respostas.
- [Pacote de 15 sprites](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Santa_Mortalha_Acabamento_27.zip) (após publicação).

## Produção completa 28 — Translado e Ofício de Osvaldo refinados
- Translado preserva os seis panoramas, 13 veículos/obstáculos e o HUD
  artístico. Novo ritmo recomendado por região (parâmetros do arcade,
  não normas de trânsito), aviso de veículo adiante, registro de saída
  da pista uma vez por incursão, e chegada que exige parar na linha.
  Botões com seis sprites, multitoque e pausa/encerramento explícitos.
- Relatório do percurso, ritmo cuidadoso medido por distância, chegada
  controlada, impactos e combustível. Treino sem custos; regras de
  recompensa/cancelamento do serviço remunerado preservadas. Melhor
  resultado no Diário, compatível com saves anteriores.
- Recuperado o Ofício de Osvaldo de cinco etapas como ensaio opcional
  com o próprio NPC. Seis sprites originais de ferramentas, folhas e
  placa, reaproveitamento das covas e dos cinco frames animados. Maquete
  simbólica, sem procedimentos técnicos. Checkpoint próprio; não altera
  ordem, velório, jazigo, inventário, campanha ou caixa. O trabalho de
  campo no mapa continua exatamente condicionado à ordem e ao velório.
- [Pacote de 12 sprites](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Oficios_Refinados_28.zip) (após publicação).

## Produção completa 29 — Aventuras de Santa Mortalha refinadas
- Fantasma Fora do Lugar: seis panoramas originais para as seis fases já
  existentes, cristal, sombra e lanterna de checkpoint ilustrados. Pulo
  tolera comandos ligeiramente antecipados e logo após uma borda; pausa
  não avança a fase e toque deslizante não mantém botões presos.
- Plantão da Meia-Noite: três silhuetas de sombra, destaque de lanternas
  ao alcance, portão ilustrado e rota por quadrícula no toque mantido,
  respeitando os obstáculos. As três rondas mantêm suas regras.
- Guardiões do Jardim: canteiro seco, ferramentas e alvos representados
  visualmente; seleção direta por toque/teclas 1–3, ação contextual,
  indicação de alcance fiel à regra e retomada de abóboras em retorno.
- Lições ao concluir as rondas e quadras; preservadas economia, campanha,
  recompensas, personagens e os mapas existentes.
- [Pacote das 15 artes](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Aventuras_29.zip) (após publicação).

## Produção completa 30 — Capela do Último Adeus
- Quatro novos arranjos florais baixos e quatro luminárias complementares,
  preservando os vasos, luminárias de estação, móveis, vitrais e retratos
  aprovados. Luz difusa e oscilação discreta em vez de círculos rígidos;
  iluminação natural sem oscilação.
- Dois perfis laterais verdadeiros de Anselmo e dois convidados voltados
  para o altar. Os pés, colisões, personagens e ordem continuam os mesmos.
- O Último Adeus: três diagramas dos assentos derivados das posições
  reais; ampliação contextual da maquete por toque ou tecla Z, sem alterar
  o rascunho. Pedidos conferidos, orientação por categoria e estado real
  da recepção, despedida e encerramento.
- Áudio do menu, ambiente e capela liberam o stream ao sair da árvore; testes
  headless não iniciam reprodução física, mas conferem escolha e volume.
- [Pacote de 12 sprites](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Capela_30.zip) (após publicação).

## Produção completa 31 — Cinzas & Cia e Empório das Últimas Coisas
- 14 sprites originais: quatro poses de Cinério/Violeta, balcão, armário,
  console memorial, lanterna e seis peças do livro de rastreabilidade.
- As 12 urnas existentes estão alinhadas pelo recorte visível. As duas
  coleções informam quantos modelos estão disponíveis e abrem diretamente
  suas páginas, em consulta, compra ou proposta quando autorizada.
- O crematório troca o mostruário por uma lembrança individual somente
  após a reserva, com a urna exata do caso, a lanterna de Celeste e o
  estado de entrega. A exposição não efetua operações comerciais.
- Conferência simbólica de três registros por arraste ou toque/teclado,
  com seleção antes da validação, instrução por etapa, retomada e
  encerramento explícito. Nenhuma operação técnica de cremação é simulada.
- [Pacote dos 14 sprites](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Crematorio_Emporio_31.zip) (após publicação).

## Produção completa 32 — Hospital, garagem e sala de conservação
- 18 PNGs originais: perfis e costas de Arquimedes, Penélope e Clotilde,
  seis móveis e seis objetos ilustrados. Bases sólidas preservadas.
- Garagem: cenário arquitetônico original na Oficina da Última Viagem,
  bancada ilustrada, caixa de ferramentas e ferramenta ativa junto ao
  ponto de inspeção. Mesmos quatro veículos, 24 pontos e avaliação.
- Caminho da Ficha: dois percursos de treinamento no Hospital Santa
  Última Hora. Movimente o personagem, reconheça a ficha fictícia certa,
  respeite as áreas inacessíveis e leve-a ao destino indicado.
- A Bancada de Clotilde: duas montagens da maquete do Dia das Portas
  Abertas, com seis objetos por montagem. Organize exposição pública,
  armário de amostras e mesa de conferência por arraste ou toque.
- Acesso pelos atendentes, mobiliário e diário. Treinos opcionais sem
  recompensa financeira, reputação ou alteração de campanha, ordem,
  estoque ou missões culturais. Progresso salvo no Caderno de Ofícios.
- [Pacote de 18 sprites](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Servicos_32.zip) (após publicação).

## Produção completa 33 — Atlas e ambientação de Santa Mortalha
- 12 novos PNGs: seis medalhões e seis objetos de sinalização municipal.
- Atlas consultável por M, botão MAPA (toque) ou menu do expediente. Quatro
  regiões e 18 destinos já existentes, mais o jazigo de uma ordem quando
  aplicável. Posição e terrenos derivados do mapa real; não é GPS nem
  desbloqueia áreas. Mostra objetivo principal e permite marcar outro
  destino, que aparece no HUD como orientação cardinal aproximada.
- Placas com oclusão pela profundidade do personagem, mosaicos de piso,
  estandartes Asas do Medo e 36 pontos de luz ambiente. Abóboras mágicas
  flutuam e reagem à aproximação sem criar novos obstáculos ou recompensas.
- Porta gótica indica destino da transição. A consulta pausa o relógio e
  o personagem, conserva posição, ordens e economia; marca só na sessão.
- [Pacote dos 12 sprites](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Atlas_Santa_Mortalha_33.zip) (após publicação).

## Produção completa 34 — O Caderno de Ofícios ilustrado
- Seis medalhões originais em PNG RGBA (256 × 256), distribuídos em seis
  núcleos: registros, jardim, frota, acolhimento, memória e fantasia.
- A coleção de 19 registros reúne as 16 atividades do catálogo, a maquete
  de Osvaldo, o translado e a conferência documental de Lanternas de Celeste.
  Cada medalhão exige a conclusão dos respectivos ofícios, sem nova moeda,
  recompensa, autorização ou certificação. Repetições podem melhorar
  o registro, mas não duplicam o reconhecimento.
- Caderno acessível por C, botão desktop, Diário, menu e resultados de treino.
  O botão Localizar abre o Atlas com a entrada já selecionada; não inicia
  nem desbloqueia atividades. O relógio e o personagem ficam pausados.
- Respeita saves existentes: quando só há prova de conclusão passada,
  exibe registro anterior sem inventar uma nota; permanece o reconhecimento
  do Primeiro Caderno atribuído por Baltazar no Escritório.
- Faixa de reconhecimento animada no resultado. Feedback verde ou âmbar,
  com instrução textual, para recolher/entregar ficha, organizar objetos e
  carimbar o dossiê; sem bloquear toque ou alterar as regras.
- [Pacote dos seis medalhões](https://viniciushb104-png.github.io/descanse-em-paz/downloads/Asas_do_Medo_Medalhoes_Santa_Mortalha_34.zip) (após publicação).
