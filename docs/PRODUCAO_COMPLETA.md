# Santa Mortalha — produção da versão completa

Objetivo autoral: entregar **Descanse em Paz & Pague em Dia** como jogo completo de comédia gótica, exploração, gestão e narrativa funerária ficcional. Preservar a campanha atual, os 20 atendimentos, os minigames, os sprites aprovados, o progresso de jogadores e a identidade Asas do Medo Games. Não substituir o projeto por um protótipo menor.

## Protocolo de evolução
- Cada alteração deve integrar-se ao jogo real, não somente a um arquivo de arte ou a um teste isolado.
- Manter as regras: dignidade das famílias, humor sobre burocracia e personagens, preços fictícios, sem procedimentos reais gráficos, sem recompensar luxo ou pressionar compras.
- Salvar em etapas, preferir mudanças pequenas, preservar compatibilidade, rodar toda a suíte antes de atualizar main e conferir o Pages após o CI.
- Conteúdo artístico só é considerado concluído depois de instalado, conectado ao jogo e inspecionado em escala real. A presença de uma prévia/fallback não equivale a arte final.
- Exportação Web e Android são entregas diferentes; não afirmar publicação comercial sem testes, assinatura apropriada e verificação.

## Etapas e critério final
1. Integridade da produção: ordens, reserva de jazigos, saves, estoque, testes de fluxo atual e documentação.
2. Casa Funerária Umbra: revista de 20 páginas + contracapa, coleção de 12 caixões, identidade de Amália, leitura independente e escolhas reais dentro de orçamento.
3. Capela e campo: homenageados, bordas/fechados de caixões, despedida, composição visual e animações, cinco pedidos da família, escavação e registro financeiro; primeiras quatro jornadas plenamente jogáveis.
4. Famílias, lore e economia: novas histórias opcionais e missões alternativas usando toda a coleção sem reescrever os 20 casos; Livro-caixa, agenda, ordem única, busca de pistas e desfechos variados.
5. Empório: segunda revista de 16 páginas, 12 urnas e Violeta/Gervásio, arte definitiva, compra/reserva/baixa, orçamento e liberdade de escolha.
6. Cinzas & Cia: transformar a solicitação de Celeste e novas histórias em um ciclo operacional **abstrato** de autorização fictícia, identificação, registro, entrega e fechamento financeiro; casos insuficientemente documentados continuam bloqueados.
7. Santa Mortalha viva: 13 atividades, translado, seis fases de fantasma, mapa/sinalização, missões principais e alternativas realmente integradas ao progresso, recompensas e economia.
8. Polimento: consistência dos sprites por ficha oficial, efeitos sonoros e música, opções de áudio, controles, acessibilidade, interface, desempenho, saves legados e revisão de texto; validação Web e mobile.
9. Release: começo/meio/fim narrativos claros, sem placeholders obrigatórios, todos os sistemas citados jogáveis, testes de ponta a ponta, CI aprovado, documentação atualizada, versão Web efetivamente jogável. Preparação Android após validação em dispositivos reais.

## Entrega 01 — 27/12/2026: sustentação do jogo
Base: 4cda3d4 (CI Web anterior aprovado). Novas regras:
- Uma ordem autorizada reserva um jazigo para sempre no estado atual da simulação. Ordem de campo e atendimento narrativo compartilham o mesmo alocador; não oferecer jazigo ocupado/reservado. Nenhum histórico apagado.
- O jogador confirma uma nova ordem de campo antes de aceitá-la.
- Pá equipada e impactos do campo atual ficam no save; se fechar o jogo no meio das seis pazadas, retomar o trabalho sem repetir o velório.
- Diário informa o próximo passo correto: capela, Osvaldo ou jazigo ativo, e número de pazadas.
- Arquivo de salvamento temporário validado, cópia do último save válido e recuperação de arquivo incompleto/corrompido. Novo jogo remove as cópias após confirmação; erro de escrita tem feedback.
- Compra legada de duas urnas identifica Essência; consumo genérico dos casos antigos passa a baixar SKU explícito. Futuras ordens usarão o modelo efetivamente selecionado.
- Novo teste production_integrity_smoke.gd passa pela cerimônia, campo de seis impactos, fechamento/retomada, pagamento único, colisão de reserva e recuperação de save. O teste do minigame antigo continua preservado.

Pontos restantes: não resolver duplicatas preexistentes automaticamente sem auditoria de saves; fluxo antigo ainda preservado para compatibilidade. O saldo econômico deve evoluir numa entrega posterior, sem alterar os custos atuais.

## Próxima entrega
Fechar primeiro um ciclo completo de cremação fictícia da família de Celeste (hoje espera triagem), com autorização, identificação e conferência, saída de estoque e lançamento único, integrando missão à lore e deixando arte final para lotes consistentes. Em seguida concluir revista e aprimorar a capela, incluindo sprites de homenageados. Manter arquivos aprovados e seguir esta lista.

## Entrega 02 — Lanternas de Celeste (27/12/2026)
- Retrato original de Seu Cinério Brasa instalado em assets/portraits/cinerio.png (512×512, RGBA; arte gerada para o universo, com lapela de chama, gravata vinho, cabelos cinza/cobre, bigode e cavanhaque). Sem moldura desenhada: usa a interface de diálogo já existente. Não substitui sprite de caminhada; esse ainda deverá ser produzido.
- Lore: Celeste Luzia fabricava lanternas de papel; Isadora, sua filha, deseja preservar essa memória com a urna escolhida sem ostentação. A missão alternativa se inicia após o caso 03.
- Jornada real no jogo: Amália (pedido) → Violeta (escolha e proposta) → Baltazar (encaminhamento) → Cinério (triagem bloqueada) → Umbra (família confirma serviço e apresenta pasta fictícia) → Baltazar (três registros verificáveis) → Cinério (autorização já conferida e reserva única) → atividade "Livro de Rastreabilidade" (três cartões e progressão persistida; sem técnica real) → Umbra (entrega à Isadora e registro da receita).
- Valores fictícios escolhidos para a nova missão: serviço R$ 620, custo direto R$ 280, urna conforme catálogo; nenhum valor é registrado antes da entrega confirmada. A unidade de urna é retirada do estoque uma única vez na reserva e continua vinculada à ordem se houver pausa.
- Diário acompanha a missão alternativa etapa por etapa. Saves antigos em espera continuam jogáveis; 20 casos e os antigos bloqueios permanecem.
- Teste cremation_journey_smoke.gd valida o retrato, escolha via revista, triagem bloqueada, seleção errada reparável, reserva, minigame, retomada por save, pagamento e estoque únicos e preservação da campanha.
- Ainda falta: arte definitiva das 12 urnas, Violeta, sprite ambulante de Cinério, cerimônia opcional, acabamento do interior e revisão visual no browser/aparelho. Não considerar todas as frentes concluídas.
- Próxima prioridade: concluir A Eternidade em Detalhes, páginas 15–20, mantendo a ficha oficial de Amália, depois finalizar a capela e homenageados.

## Entrega 03 — arte editorial e NPCs, primeiro lote (27/12/2026)
- Duas novas ilustrações originais em WebP 1672×941, integradas às páginas 15 (Sepultamento) e 16 (Cremação). A página 15 não existia no repositório; a substituição de arte faltante não alterou nenhuma página já aprovada. Madame Amália mantém os cachos escuros, a mecha branca, as rosas e o vestido vinho. A página 16 apresenta Cinério conforme o retrato criado na entrega 02.
- Todas as seis páginas de serviço têm carregamento automático da futura arte e leitura ampliada, sem ação de compra, preço ou alteração de progresso. As páginas 17–20 continuam com fallback até a entrega artística.
- Sprite frontal próprio de Cinério instalado em assets/sprites/staff/cinerio/front.png, PNG RGBA 118×183, renderizado a 104 px de altura. O atendente genérico permanece somente como fallback, e o ponto (294,373) não mudou. A estrutura suporta a instalação futura de outros atendentes. Pose frontal estática; faltam as demais poses e animações.
- Testes ampliados: seis serviços em consulta, compra e oferta; assets definitivos 15/16 obrigatórios; sprite de Cinério e ponto de interação preservados.
- Próximos lotes: páginas 17–20 e contracapa; substituir atendentes provisórios e homenageados; urnas; cenários de interiores ainda compostos de formas simples. Não confundir arte editorial com cenário navegável.

## Entrega 04 — revista Umbra completa em arte (27/12/2026)
- Página 17: Cerimônias, com Anselmo e a capela; 18: Flores e ornamentação; 19: Serviços opcionais; 20: Orçamento personalizado, com Baltazar; e contracapa própria. Cinco WebP originais em 1672×941. Não foram substituídos os encartes aprovados. Após reinício do ambiente de edição, os arquivos não publicados foram recuperados/recriados a partir das composições exibidas.
- A revista Umbra tem agora as 20 páginas ilustradas + contracapa. As seis páginas de serviços possuem texto acessível no leitor ampliado e não geram transação. A contracapa também não permite compra. A revista do Empório conserva o fallback neutro e passa a buscar contracapa_urnas.webp separadamente.
- As imagens de serviços são ilustrações editoriais: não representam, por si só, novos produtos compráveis ou cenários navegáveis.
- Testes exigem as seis artes, abrem o leitor de cada página de serviço nas três mesas de consulta, alternam as contracapas das duas revistas, retornam à página anterior e confirmam que os recursos do jogo, estoque e casos não mudam.
- CI #256 (entrega 03) concluído com sucesso, inclusive exportação e publicação Pages. A versão atual deve passar novamente pela compilação e publicação Web.
- Próximo lote: sprites dos homenageados e melhorias na capela, preservando os cinco pedidos de cada família.

## Entrega 05 — homenageados e despedida visual (27/12/2026)
- Quatro PNGs independentes originais em assets/sprites/funeral_people, associados à lore existente: Ernesto Vale, Artur, Rosa e Augusto. Sem novo cliente, alteração de orçamento ou alteração dos 20 casos. Identidades visuais criadas a partir da descrição de cada memória (trajes, lírio, broche e relógio).
- Encaixes internos normalizados por modelo para os 12 caixões, incluindo transparência e margens dos sprites. A placa de memória identifica o homenageado, não o cliente vivo. Ordens genéricas não recebem um personagem inventado.
- O caixão aberto mostra o homenageado enquanto a despedida não estiver concluída. Após a confirmação já existente de despedida, usa o sprite fechado se disponível, senão a tampa autorizada; a tampa não fica duplicada ao fundo e a pessoa não aparece. Estado derivado da ordem persistida, sem mudanças no formato de save. A capela vazia conserva a demonstração do caixão.
- Testes cobrem quatro sprites, transparência, encaixe nos 12 modelos, inexistência de pessoa em ordens genéricas e a transição para fechado. Pendências: arte separada de corpo completo fechado/borda dos 12 modelos, mobiliário e cenário navegável da capela; revisão de escala no navegador.
- Revisão local de composição: Godot gerou uma prancha de inspeção com os 12 caixões e os quatro homenageados alternados; sem sobreposição das bordas nos exemplos. Serenidade permanece com a resolução original inferior às demais artes aprovadas. Suíte local: 26/26. CI #257 (entrega 04) concluído com sucesso.

## Entrega 06 — capela navegável e circulação (30/12/2026)
- Cenário arquitetônico gerado de vitrais e tapete de Santa Mortalha em assets/interiors/chapel/architecture.webp (1672×941), cadeira individual de madeira e veludo vinho e sprite frontal próprio de Dona Eudóxia Crisantemo. A arquitetura já gerada em 27/12 foi recuperada pelo SHA Git, sem nova geração. Eudóxia conserva todas as falas existentes e aparece quando não há cerimônia em andamento.
- A imagem é remapeada nas três faixas verticais de parede/piso/rodapé, mantendo dimensões e pontos lógicos anteriores. O texto do título e progresso permanece nativo.
- ChapelDecor concentra posições de mobiliário e bases sólidas: três configurações de cadeiras (12 em fileiras, 12 em dois arcos, 6 intimista), bases de flores, luzes, visitantes, atendente, homenagem e móvel de música. A tampa deixa de bloquear quando não está mais apoiada. Preserva corredores e os nove pontos da capela.
- Mudar o arranjo não prende o jogador: atualiza a geometria, reposiciona apenas se necessário, salva a posição segura. Saves existentes são preservados.
- Representações nativas distintas das escolhas de luz, música e homenagem, e cores das flores; não reproduzem áudio musical. Ainda faltam sprites finais das flores, luminárias, instrumentos, objetos e familiares, retrato de Eudóxia e revisão visual efetiva no navegador.
- production_integrity_smoke verifica os recursos, colisões e percurso da entrada a cada ponto para as três configurações e depois do velório, deslocamento seguro e o ciclo anterior de sepultamento. Nenhuma mudança nos 20 casos, no caixa ou nos critérios da cerimônia.


## Entrega 07 — cadeira traseira e quatro iluminações (30/12/2026)
- Seis PNGs transparentes independentes em assets/interiors/chapel: cadeira traseira, cadeira 3/4 traseira (espelhada em um arco), candelabro com três velas, luminária âmbar, luminária suave lilás, lanterna natural apagada. Mantém a cadeira frontal original.
- Fileiras e intimista orientados para o altar; arcos orientados para o centro. As bases de colisão, quantidade de cadeiras e nove interações continuam iguais.
- Cada escolha de luz altera as três luminárias imediatamente. O estado não escolhido conserva a lanterna apagada; luz natural selecionada desenha raios suaves dos vitrais, enquanto velas, âmbar e suave geram iluminação diferente no piso. As lanternas de parede incorporadas ao cenário continuam estáticas.
- Teste de produção verifica caminhos distintos, transparência, orientação por arranjo e ausência de regressão no percurso e no ciclo de velório.
- Próximos lotes pedidos: estação musical neutra, piano, órgão, violino e silêncio; quatro arranjos florais; retratos de todos os homenageados definidos na lore (Ernesto, Artur, Rosa, Augusto); demais familiares e homenagem. Não há áudio de música adicionado por esta entrega.


## Entrega 08 — estação musical e instrumentos (30/12/2026)
- Cinco PNGs independentes (máximo 260 px com margem) em assets/interiors/chapel: estação neutra com lira e livro aberto, piano vertical com banco, órgão de tubos, violino com arco no suporte, silêncio com livro fechado. Arte consistente com o mobiliário gótico.
- A estação permanece mesmo sem ordem de velório; as quatro preferências da família trocam imediatamente o sprite. Silêncio escolhido é diferente de ainda não ter escolhido. Não há reprodução musical adicionada nesta etapa de arte.
- Móvel ampliado de 64×31 para 88×37 de base sólida, com sprite ancorado pelo pé, ao lado do corredor. Preserva o ponto de interação e as três disposições.
- Teste de produção seleciona cada opção de música no fluxo real, lê a ordem salva e confirma o sprite correto e cinco caminhos de recursos distintos com transparência.
- Pendentes do pedido: flores de lírios, rosas, margaridas e violetas, recipiente neutro e retratos individuais dos quatro homenageados existentes; arte de outros objetos e visitantes.


## Entrega 09 — arranjos florais (30/12/2026)
- Cinco PNGs transparentes: vaso neutro, lírios brancos, rosas vinho, margaridas brancas/amarelas e violetas roxas. Cada desenho preserva o motivo dourado da capela e diferencia a forma das flores, não somente a cor.
- Os três pontos de decoração trocam a arte simultaneamente conforme a escolha já persistida. Vaso vazio menor, arranjos encaixados pelo pé, sem mudar os pontos ou bases de circulação.
- Teste de produção faz as seleções reais de todas as flores e iluminações, confirma cinco recursos florais independentes e a leitura de escolhas de ambas as categorias após salvamento.
- Próximo lote: retratos dos homenageados, carta e objetos de memória, visitantes.


## Entrega 10 — retratos de memória (30/12/2026)
- Cinco PNGs transparentes na pasta assets/interiors/chapel/portraits, feitos a partir dos quatro sprites originais: Ernesto Vale (relojoeiro), Artur (jardineiro), Rosa (costureira), Augusto (músico) e porta-retrato neutro. Os personagens são retratados em vida, com olhos abertos e sorriso discreto, preservando cabelos, trajes e detalhes da lore.
- A escolha Retrato exibe a fotografia individual do homenageado associado ao ID da ordem; antes de escolher, ordens genéricas ou sem pessoa definida mostram cartão sem rosto. Carta, objeto pessoal e sem homenagem não exibem um retrato. A placa de memória e o estado depois da despedida são preservados.
- Teste de produção confirma que todos os velórios atualmente definidos em FuneralLore têm retratos exclusivos e transparentes; verifica as demais escolhas e gravação/recuperação da seleção real. Não inventa rostos para ordens genéricas.
- Total desta rodada da capela: 21 sprites originais independentes (2 cadeiras, 4 luzes, 5 estados de música, 5 vasos/arranjos, 5 retratos/cartão). As preferências dos 20 casos, custos, estoque e formato de save são mantidos.
- Ainda a produzir: retrato de Celeste Luzia para sua missão de cremação (fora do fluxo de velório da capela), familiares/visitantes, carta, objetos de memória, outros cenários e revisão visual em execução Web. A estação de música não toca novas faixas; esta rodada se limita ao visual.


## Entrega 11 — memória, carta e relógio de bolso (30/12/2026)
- Cinco sprites independentes originais: mesa de homenagem com tampo de veludo, carta lacrada, relógio de bolso em almofada (o objeto da história de Augusto), retrato de diálogo de Dona Eudóxia Crisantemo e fotografia emoldurada de Celeste Luzia. Os 21 sprites da entrega anterior permanecem.
- Todos os modos de homenagem usam a mesma mesa: neutro com cartão vazio, Retrato com pessoa identificada, Carta e Objeto pessoal com sprites próprios, Sem homenagem com mesa vazia. Os objetos se apoiam no tampo, e a base sólida e o ponto de acesso foram mantidos.
- Eudóxia tem identidade de diálogo e retrato próprio, com as mesmas falas. O Livro de Rastreabilidade da missão Celeste apresenta Cinério e a fotografia em vida de Celeste em duas colunas compactas. Nenhuma mudança nos registros, acesso, valores ou autorização.
- Testes cobrem os quatro modos de homenagem pela seleção real, retrato de Eudóxia no diálogo, as duas identidades no livro de registros e o ciclo existente. O relógio é o objeto pessoal padrão de demonstração; objetos específicos adicionais ainda precisam ser produzidos.
- Próximos lotes: familiares, atualização de Anselmo, profundidade e acabamento sonoro da capela, restantes interiores.


## Entrega 12 — trilhas instrumentais da capela (30/12/2026)
- Três faixas originais instrumentais geradas para o jogo: piano, órgão e violino. Exportadas em Ogg Vorbis, aproximadamente 0,8 MB ao todo. Os três originais de 28 s tinham cauda silenciosa; as cópias do jogo reduziram essa cauda, aplicaram fades curtos e ajustaram o ganho do violino para nivelar as faixas. Decodificação, duração e níveis verificados; a revisão auditiva direta não estava disponível neste ambiente.
- ChapelMusic é uma única voz de áudio: lê a escolha musical da ordem existente, troca a faixa com fade, reduz o volume durante falas, não toca no estado neutro nem Silêncio, não continua após sair, entrar em minigame ou concluir a despedida. O áudio do lobby segue seu próprio controle anterior. Nenhum novo campo de save.
- Teste de produção ativa pelo fluxo real cada escolha, confirma stream correspondente, duração e repetição, redução de volume, e ausência da trilha em Silêncio, outras salas, estado neutro e cerimônia concluída.
- Ainda necessários testes de audição no navegador/aparelho, familiares e NPCs finais, profundidade de móveis e acabamento de outros interiores.


## Entrega 13 — visitantes da capela e profundidade (30/12/2026)
- Três sprites originais de corpo inteiro e com transparência: representante anônimo da família, convidada de vestido vinho e convidado idoso de terno azul-escuro. Novo retrato de Anselmo em diálogo, baseado no antigo sprite aprovado; não modifica sua identidade, falas ou atribuições. A arte frontal e traseira de Anselmo permanece a original.
- ChapelDecor.people é a fonte comum para desenho e colisão: Anselmo permanece; Eudóxia visita quando não há cerimônia ativa; a família chega na ordem pendente e os dois convidados entram após o acolhimento; os convidados deixam a capela ao concluir a despedida. As identidades anônimas não substituem o nome do cliente.
- Camada ChapelDepth exclusiva da sala: o sprite do jogador permanece acima do cenário, mas cadeiras, caixão, tampa, flores, luminárias, estação musical, mesa e NPCs passam à frente quando o corpo do jogador se sobrepõe ao objeto e seus pés estão atrás do ponto sólido. Cada objeto é desenhado numa única passagem, mantendo transparência e sombras de piso. A camada é removida ao sair da capela.
- As escolhas, os nove pontos de interação, a circulação e o formato do save não foram alterados. Testes verificam as duas passagens de desenho, camada acima do jogador e descarte na saída, sprites transparentes, retrato, presença e colisões dos convidados em cada etapa.
- A profundidade foi verificada por teste geométrico/integração headless; a revisão visual interativa e as poses laterais de Anselmo e visitantes permanecem pendentes.


## Entrega 14 — hospital, garagem, crematório e O Último Bilhete de Teodoro (30/12/2026)
- Doze imagens originais novas: três arquiteturas WebP (1152×648), três móveis de atendimento, carro funerário estacionado, mostruário de urnas, dois sprites de atendentes (Penélope e Arquimedes) e seus dois retratos. Cinério e os móveis dos acervos aprovados são preservados, visitantes genéricos agora usam os sprites da capela de acordo com o perfil; futuros retratos individuais de clientes continuam pendentes.
- ServiceRoomArt é um renderizador modular que carrega a arte apenas ao entrar na sala. Usa bases sólidas comuns para desenho e circulação e alterna a profundidade entre atrás/acima do jogador quando necessário. As proporções das paredes são remapeadas separadamente para conservar as coordenadas antigas. Os sete demais interiores e a progressão exterior e os pontos originais de atendimento não são deslocados; somente três interiores recebem novas bases e pontos de recados. Os sprites de NPCs são estáticos.
- A garagem tem acesso ao treino de direção pelo carro estacionado; o mostruário do crematório permite consultar a triagem, sem antecipar autorização, compra ou reserva.
- Uma nova missão alternativa, O Último Bilhete de Teodoro, tem quatro etapas (hospital → garagem → crematório → hospital), duas pistas com alternativas e reabertura sem custo após erro. O mural de memórias resgata uma história original do antigo bonde de Santa Mortalha. O diário mostra a etapa atual. Recompensa única: R$ 120 fictícios e +2 de reputação, sem interferir nos 20 casos, estoque, sepultamentos ou no serviço de Celeste.
- Novo campo de save last_ticket_step, com valor inicial 0 nos saves antigos. A confirmação do mural grava a conclusão e o pagamento juntos; ações em locais errados, repetidas ou fora da sequência não avançam nem pagam. O teste service_rooms_smoke verifica os recursos e a transparência, acessibilidade real, profundidade, interações, erros e retomada através do save, recompensa única e independência da campanha. Incluído na CI.
- Ainda pendente: revisão visual em execução interativa (Web/Android), animações dos atendentes novos, interiores restantes e novos episódios da cidade.

## Entrega 15 — Memórias que Permanecem: coleção de urnas (30/12/2026)

Retomada em `694928b`, com build Web anterior bem-sucedido (Actions 267).
Auditoria do estado de partida: 543 arquivos versionados, 407 arquivos em
assets, 371 imagens, 68 scripts, 27 scripts de teste, 5 cenas e 29 documentos.
O histórico do projeto e os recursos atuais confirmam as entregas 01–14,
inclusive o material da capela, a missão de Celeste, os novos interiores e
o último bilhete de Teodoro. Não reiniciar a produção já integrada.

- 12 sprites originais PNG RGBA 512×512, cada um independente, com margens
  e transparência verificadas, nas respectivas pastas de `assets/sprites/urns`.
  Os 12 modelos e preços preexistentes permanecem idênticos; os IDs não mudaram.
- As 16 páginas usam a arte real dos produtos, com descrição e comentários
  novos de Violeta em texto nativo. Preços e estoque vêm do catálogo em tempo
  real, sem impressão de valores na arte. As compras voltam à página do modelo
  adquirido. A capa, apresentação e serviços não executam transações.
- Paleta própria da segunda revista: violeta, verde-petróleo, ouro envelhecido
  e pergaminho, com aba Violeta e contracapa nativa quando a dupla não está
  instalada. A revista de Amália conserva suas placas e artes aprovadas.
- O livro de rastreabilidade exibe o sprite do SKU efetivamente reservado,
  inclusive ao retomar o save; não acrescenta campos de save, nem muda
  autorização, estoque, cobrança, orçamento ou a narrativa de Celeste.
- Preparados caminhos opcionais para instalar as artes editoriais de capa,
  Violeta, serviços, orçamento, contracapa e livro fechado sobre a mesa.
  A capa elaborada em conversa anterior não estava no repositório nem foi
  localizada entre os arquivos pesquisados; não se substituiu a arte aprovada.
  As quatro páginas não comerciais ainda precisam de arte editorial definitiva.
- Novo teste `urn_magazine_smoke.gd` integrado à CI, verificando as 12 texturas,
  os três modos, etiquetas de preço, bloqueios, paginação, compra e proposta.
  Os testes de interiores e Celeste verificam contracapa independente e sprite
  reservado antes/depois da retomada.
- Verificação estética dos 12 recortes em uma prancha sobre pergaminho: sem
  cortes, sem sobreposição e sem duplicação de modelos. Importação Godot 4.8
  local e referências literais aprovadas; Web/Android interativos e exportação
  com templates oficiais da CI ainda dependem de validação.
- Próximo lote: instalar a capa já aprovada, produzir a arte editorial da
  Senhora Violeta respeitando sua identidade, as duas páginas de serviço e a
  contracapa. Depois polir o Empório/fornecedor, integrar os recursos ao
  mostruário, animar NPCs e completar os interiores restantes, sem abandonar
  os testes de regressão e a preparação Android.

Validação final local: **28/28** scripts de teste aprovados (incluindo
`urn_magazine_smoke.gd`), sem falhas, com XDG_DATA_HOME isolado por teste.
A importação e `tools/check_resources.py` também passaram.

## Entrega 16 — Empório das Últimas Coisas e identidade editorial

- Nove imagens novas: arquitetura 1152×648 (WebP), gabinete vazio,
  dois sprites de atendentes, dois retratos e três ilustrações editoriais.
  São recursos originais, com transparência nos elementos móveis; os
  quatro recortes dos personagens correspondem à mesma prancha de arte.
- O Empório recebe um interior próprio de madeira, ouro, violeta e
  verde-petróleo. Dois gabinetes expõem as 12 urnas a partir dos sprites
  do catálogo (sem cópias de produtos e sem consumo de estoque).
  O crematório mostra seis amostras e permite consultar todos os modelos
  em modo somente leitura, diretamente com Cinério.
- Os pontos antigos, a mesa de revistas, as missões, os preços e os saves
  não foram substituídos. A base de Violeta só ocupa espaço quando ela passa
  a trabalhar no Empório (case_index >= 3); caso o jogador esteja ali,
  ele é recolocado em posição caminhável. Antes disso Gervásio atende.
- Violeta e Gervásio têm retratos nos diálogos. Violeta usa os traços
  documentados (óculos, vestido violeta e motivo de abóbora), em nova
  interpretação visual a validar pelo autor. A referência gráfica e a
  capa aprovadas anteriormente não estavam disponíveis; a capa provisória
  e o caminho para instalar sua dupla original permanecem intactos.
- Apresentação de Violeta, entrega, orçamento e contracapa ganham arte
  própria. Textos continuam nativos, inclusive na ampliação editorial;
  apenas os produtos possuem operações de compra e oferta.
- Testes existentes ampliados: inspeção dos 12 sprites no Empório,
  acessibilidade, promoção de Violeta e seu retrato, consulta livre
  sem alteração de estado e editoriais da revista. Não há alteração de
  preços, contabilidade, estados de Celeste, arquitetura de saves ou
  regras da revista de caixões.
- A validação automatizada não substitui a inspeção visual do Web/Android.
  Próximo lote: instalar a capa de origem quando disponível, completar
  a animação dos atendentes e polir Casa Funerária Umbra, Sala de
  Conservação e Posto de Fiscalização antes de avançar outros interiores.

Validação local: **28/28** testes aprovados em Godot 4.8, com dados isolados,
incluindo recursos do gato extraídos tal como na CI. Importação sem erros
de script, verificador de referências aprovado e `git diff --check` limpo.

## Entrega 17 — Três interiores e O Dia das Portas Abertas

- O lote 16 foi confirmado como publicado com sucesso no GitHub Pages.
- Onze artes originais novas: três arquiteturas WebP de 1152×648, quatro
  móveis PNG transparentes (recepção Umbra, sofá, bancada de conservação
  e balcão fiscal), sprites frontais e retratos individuais de Clotilde
  e Marcela. As duas personagens seguem os motivos, cores e profissões
  documentados; são novas interpretações visuais a validar com o autor.
- O sistema modular de interiores agora abrange sete salas. Umbra, Sala
  de Conservação e Posto passam a usar cenários próprios, móveis com
  bases sólidas e profundidade dinâmica, retratos e visitantes. Os pontos
  de acesso aos casos, catálogo, atendente, saída e mesa de revistas
  permanecem no mesmo lugar. A estação cultural tem seu próprio ponto.
- Madame Amália conserva as seis poses originais (frente, costas,
  esquerda, direita, conversa e piscar), com atualização de textura no
  nó de profundidade. Atendentes dos ambientes modulares têm um pequeno
  movimento de repouso sem deslocar os pés. Não são ciclos de caminhada.
- O novo projeto cultural opcional **O Dia das Portas Abertas** conecta
  Umbra, Sala de Conservação e Posto de Fiscalização. Amália planeja a
  exposição, Clotilde propõe material fictício não sensível e Marcela
  organiza o percurso público. Retorno à Umbra entrega o programa.
  Recompensa fictícia única: R$ 150 e +3 de reputação; sem alteração de
  estoque, campanhas, autorização de cremação ou bilhete de Teodoro.
- Progresso consultável no diário, save retrocompatível com
  `open_day_step` padrão 0, conclusão e prêmio persistidos juntos.
  A mesa muda para "PROGRAMA PRONTO" quando concluído. A exposição é um
  projeto narrativo planejado, não um evento populado por visitantes.
- O Último Bilhete valida explicitamente seus três locais, sem confundir
  outros interiores agora suportados; ações fora de lugar são rejeitadas.
- O acesso de Amália a ambas as revistas e a função original da
  fiscalização/conservação foram preservados. A capa anterior da revista
  de urnas ainda não foi localizada e não foi substituída.
- Testes: os **29/29** scripts de teste passaram em Godot 4.8 local,
  com XDG_DATA_HOME isolado, incluindo novo `open_day_smoke.gd`
  na CI e teste ampliado dos sete ambientes. Importação, referências e
  diff sem erros. Composições técnicas das três cenas foram verificadas
  com as posições e encaixes definidos; não são capturas do jogo Web/Android.
- Próximo lote: ampliar as animações com frames próprios dos atendentes;
  aprimorar Arquivo Legal, escritório, oficina e integração dos clientes;
  transformar projetos culturais em atividades jogáveis e continuar
  amadurecendo a versão Android.

## Entrega 18 — Primeiro Caderno de Ofícios

- Planejamento original recuperado em [MINIGAMES_FUNERARIOS.md](MINIGAMES_FUNERARIOS.md),
  com distinção entre minigames dedicados, atividades iniciais e próximos lotes.
- Estoque dos Mortais e O Arquivo dos Esquecidos substituem as antigas
  atividades genéricas mantendo os IDs e recompensas existentes.
- Três mapas de movimentação de caixas, seis dossiês fictícios de comparação
  documental, oito sprites originais, controles touch/teclado, feedback,
  checkpoints retomáveis e melhor qualidade no diário.
- Depois dos dois treinos, Baltazar registra o Primeiro Caderno de Ofícios
  no Arquivo Legal do escritório e concede +2 de reputação uma única vez.
- A integração não altera estoque real do jogo, campanha, encaminhamento
  de Celeste, O Último Bilhete ou O Dia das Portas Abertas. Simulações
  não constituem manual profissional nem autorização de serviço.
- Novo teste `practice_minigames_smoke.gd` na CI verifica as soluções e
  controles, a interação pelos NPCs, a retomada, as marcas e carimbos,
  o reconhecimento e as recompensas. Ainda falta testar visualmente
  a versão publicada e a interação em Android.
- Próximo lote sugerido: bancada da oficina, composição de flores e
  manutenção física dos jardins.

## Entrega 19 — Plantão da Meia-Noite, ação sobrenatural

- Versão anterior (Entrega 18) publicada com sucesso no GitHub Pages.
- O Plantão substitui o protótipo genérico de plataforma por três arenas
  top-down originais. 12 lanternas, 11 sombras de três comportamentos,
  movimentação contínua, colisões, esquiva, clarão, telegráficos de
  investida, refúgios, coragem, pausa e tentativas sem prejuízo.
- Sprites do protagonista, chão, árvores, lápides e postes reaproveitados
  da arte existente; sombras e efeitos de luz originais desenhados na
  Godot. Cinco efeitos sonoros sintéticos novos em WAV, com botão mudo.
- Baltazar apresenta o sonho no cemitério; o acesso anterior com Osvaldo
  e pelo diário continua. Reconhecimento Guardião das Lanternas após
  concluir; +1 reputação e até R$ 50 fictícios conforme a regra diária.
  Checkpoints por ronda e melhor qualidade persistidos no save existente.
- Novo teste `night_patrol_smoke.gd`: resolve as três fases através da
  simulação de movimento, com inimigos ativos e clarão; valida colisão,
  esquiva, pausa, investida, toque, som mudo, retomada, diário, prêmio
  e preservação da campanha. A inspeção visual e auditiva Web/Android
  ainda precisa ocorrer; os testes são headless.
- Ver [MINIGAMES_FUNERARIOS.md](MINIGAMES_FUNERARIOS.md) para a direção
  de variedade lúdica. A aventura é fantasia, não treinamento técnico.

## Entrega 20 — Asas do Medo: abóboras de Halloween

- Prancha autoral de 12 variantes gerada com IA usando a referência
  visual do trio de abóboras já aprovado. Doze PNGs RGBA individuais
  em `assets/sprites/halloween/pumpkins/`, sem cortes no contorno,
  com borda transparente, manifesto de tamanhos, IDs e pivô.
- Clássica, Sorridente, Travessa, Carrancuda, Arcana Roxa, Verde
  Fantasma, Espectral, Obsidiana, Trio, Asas do Medo, Chama Roxa e
  Bruxinha. São sprites estáticos; uso como itens, inimigos ou
  poderes é ideia futura, não uma nova regra de jogo.
- Catálogo reutilizável preserva a proporção e o apoio dos sprites.
  Três variantes no lobby, quatro nos memoriais antigos e seis na
  borda sul substituem somente ornamentação existente. Profundidade
  preservada, sem alterar colisões, missões, saves ou economia.
- Variações de beira de estrada no Translado preservando o trio
  anterior em parte das passagens; marca alada no portão do Plantão.
  A urna Abóbora Eterna e o logotipo original não foram alterados.
- Novo teste `pumpkin_assets_smoke.gd`: 12 arquivos RGBA, contornos
  inteiros, dimensões do manifesto, proporção/pivô, cobertura dos
  ornamentos e variações de estrada. Visualizações Web/Android ainda
  precisam de inspeção com o jogo publicado.
- O script `tools/build_pumpkin_pack.py` cria um ZIP dos 12 PNGs
  e manifesto, publicado com o jogo na pasta `downloads/`, sem
  armazenar o ZIP redundante no histórico Git.

## Entrega 21 — Guardiões do Jardim e mascote vivo

- Substituição do modo de coleta genérico apenas para o ID `garden`.
  O viveiro (`nursery`) permanece independente. Três mapas com
  obstáculos, caminhos, flores, fonte, folhas e criaturas mágicas.
- Movimento em tempo real, toque no mapa, direcional, seleção de
  ferramentas, ação por proximidade, partículas e efeitos sonoros.
  Sem cronômetro, dano, perda de dinheiro ou pressão sobre famílias.
- Nove poses de arte original: repouso, asas altas/baixas, alegria,
  surpresa, determinação, preparação do salto, salto e magia. PNGs
  RGBA de 256 × 256, usados no lobby e em criaturas do minigame.
  Variações Travessa e Arcana Roxa usam movimento procedural.
- Retomada parcial, reconhecimento do caderno de ofícios, regra
  diária de pagamento e preservação de campanha e estoque. As ordens
  pendentes de sepultamento continuam prioritárias em Osvaldo.
- Teste `garden_keepers_smoke.gd`: resolve as três quadras com movimento
  e IA ativos, verifica toque, foco, colisões, checkpoints, prêmio e
  frames. A publicação Web empacota também os nove frames para reuso.
- A inspeção visual em navegador e Android, áudio e playtest humano
  continuam requisitos de release; ver `ROADMAP_RELEASE.md`.

## Entrega 22 — Flores para a Eternidade

- Substitui o roteamento genérico apenas para `flowers`, mantendo o ID
  e a recompensa diária anterior. Cinco pedidos de treinamento:
  Artur, Rosa, Augusto, memorial comunitário e recusa de flores.
- Nove PNGs modulares próprios (quatro flores, folhagem, laço, vaso,
  taça e coroa). Pivô das hastes por encaixe; composição em tempo real,
  camada do recipiente, espaços selecionáveis e coroa radial.
- Posicionamento por toque/clique, teclado e arraste; troca de hastes,
  remoção e desfazer. Conferência de variedade/quantidade pedidas,
  posição central, simetria quando solicitada, autorização de laço e
  orçamento. Não há punição por revisar ou tempo limite.
- Acesso por Madame Amália, catálogo, Anselmo e Diário. Checkpoint
  parcial e de encomenda aprovada. Reconhecimento Florista das Memórias.
  As histórias foram adaptadas como simulações sem sobrescrever
  nenhuma ordem real. A Capela mantém suas escolhas florais existentes.
- Teste `florist_workshop_smoke.gd` resolve as cinco encomendas,
  verifica paleta, layout, teclado, arraste, recusa, orçamento,
  persistência, ordem real intacta, recompensa única e artes.
- O ZIP modular será disponibilizado na publicação Web. Ainda requer
  inspeção visual e manual em navegador e Android; sem alegar release
  comercial concluído.

## Entrega 23 — Baltazar e os Boletos Malditos

- Substituição do modo genérico do ID `finance` por mesa própria,
  com quatro turnos, 23 comprovantes e 16 movimentos bancários fictícios.
  Acesso continua por Baltazar no escritório/lobby e pelo Diário.
- Conferência por referência, valor e prova; proteção contra dupla
  contagem, tratamento de divergências, previsão de receita e movimento
  sem par. Extrato, saldo conferido e limite simulado ficam separados.
- Planejamento de compromissos obrigatórios, opções autorizadas e
  reserva acordada; validação de orçamento antes do fechamento. Não
  altera dinheiro da campanha além da recompensa diária existente,
  ordens de serviço, estoque ou contratos; revisão sem penalidade.
- Nove PNGs modulares de arte original (envelope, livro, recibo, fatura,
  boleto encantado, pena/tinteiro, moedas, dois carimbos); animação de
  boleto, carimbos e retratos expressivos de Baltazar.
- Checkpoint por ação e planejamento, retomada validada por reprodução
  de lançamentos, melhor resultado e reconhecimento Mestre do Caixa
  Sombrio. Teste `baltazar_ledger_smoke.gd` joga os quatro turnos e
  verifica teclado, layout, divergências, saldo, orçamento, saves e
  preservação da campanha e prêmio único.
- Exportação Web empacota os nove PNGs para reuso. A avaliação visual
  e manual em dispositivos reais continua requisito da versão comercial.

## Entrega 24 — Oficina da Última Viagem

- Substituição do modo genérico do ID `workshop` por bancada de
  inspeção de quatro modelos de carro funerário em seis pontos cada.
  Observações, ferramenta correta, medidor lúdico, registro e decisão
  final condicionada às pendências simuladas. Não ensina reparo nem
  confere habilitação técnica.
- Nova arte: Vigia Verde, Noite Azul, Aurora Vinho, lanterna, medidor,
  scanner mágico, prancheta e duas etiquetas. Preserva a limousine
  aprovada e o sprite traseiro do Translado. Mascote alado reaparece
  como detalhe animado da bancada, sem interferir no jogo.
- Marcadores selecionáveis sobre a arte, botões com nomes, teclado,
  captura manual sem penalidade e modo assistido sem exigência de
  precisão temporal. Marcadores e controles validados dentro do
  viewport; foco perdido cancela somente a leitura em andamento.
- Retomada parcial e de fechamento, reconhecimento Guardião da Frota
  e recompensa diária existente. Ligação narrativa com Osvaldo e
  Arquimedes e botão de treino gratuito do Translado. Sem colocar
  veículo inadequado em circulação, alterar campanha, estoque,
  conformidade de ordens ou conclusão do treino de direção.
- Teste `fleet_workshop_smoke.gd` resolve os 24 pontos, medidor manual
  e assistido, opções incorretas, integridade dos saves, resultado,
  prêmio único e link ao translado. O ZIP dos nove sprites é publicado
  com a Web. Avaliação manual e auditiva em PC e Android permanece
  requisito de release.

## Entrega 25 — O Último Adeus

- Planejador visual em duas modalidades: ordem ativa (edição reversível)
  e quatro ensaios narrativos de preparação. A maquete usa a própria
  geometria e arte aprovada da capela, sem pessoas; apresenta o caixão
  autorizado e as cinco categorias de objetos em tempo real.
- Entrada por Anselmo, família e estações de decoração antes da recepção.
  Conferir, salvar rascunho ou descartar; nenhuma alteração até registrar.
  Proteção da ordem ativa e do rascunho anterior contra sobrescrita
  quando a fila ou escolhas mudaram. Nenhuma alteração posterior à
  recepção; despedida e encerramento continuam obrigatórios.
- Ensaios sobre Ernesto, Artur, Rosa e Augusto; preferências explícitas,
  comparação sem cronômetro ou punição, audição voluntária das músicas
  existentes (interrompida ao perder foco ou sair), teclado e toque.
- Caderno de Ofícios: persistência por escolha, retomada de ensaio
  conferido, Guardião das Memórias e até R$ 45 fictícios uma vez ao dia.
  A aprendizagem não modifica as ordens, contratos ou inventário.
- Teste de quatro ensaios, botões e viewport, proteção de ordem e
  rascunho, maquete, seleção, audição lógica, checkpoint e recompensa.
  Teste manual visual/sonoro em dispositivos permanece necessário.

## Entrega 26 — Os Mistérios da Necrópole, parte I

- Treze sprites PNG originais gerados por IA, recortados e verificados:
  quatro fachadas da expansão e nove objetos do memorial/cripta. Arte
  nova substitui os edifícios provisórios, mantém os pontos de entrada
  e acrescenta bases sólidas aos ornamentos da entrada. O pacote inclui
  apenas as novas artes, separado em fachadas e objetos.
- Memorial sem Nome: três placas fictícias (códigos M, não jazigos L),
  três campos, comparação de duas fontes e identificação de lacuna.
  Prévia de inscrição, caso sem ano comprovado, feedback sem penalidade.
- Segredo da Cripta: três alas táticas jogáveis, arte própria, sombras em
  trajetos de patrulha, lampiões/refúgios, chaves e portais. O clarão da
  abóbora alada protege por quatro passos. Susto retorna ao refúgio e
  mantém itens; sem cronômetro e sem combate. Mantém tecla, toque e
  movimento por botão pressionado; efeitos sonoros reutilizam o acervo.
- Novos checkpoints e reconhecimentos, sem alterar ordens de serviço,
  estoque, documentos ou campanha principal. Encadeamento do memorial
  à cripta e ao viveiro, usando a progressão já persistida.
- Teste de sprites, acessos, colisões, campos, três soluções sem sustos,
  susto com retorno, bloqueio de portais, teclado, foco, layout,
  retomada e recompensas. O ZIP de 13 PNGs acompanha a Web. Teste
  visual e auditivo em dispositivos reais continua necessário.

## Entrega 27 — polimento e aprendizado do expediente
A decisão de produção é consolidar antes de expandir. Reuso de nove
sprites de objetos municipais nos ambientes existentes e em duas
atividades; seis ícones e HUD contextual. O diário explicita a razão
de cada passo do expediente, sem modificar o estado do serviço, e a
orientação respeita a sequência velório → sepultamento. A direção é
somente aproximada. A visualização humana em todas as telas e o playtest
em Android permanecem critérios de release, não presumidos concluídos.

## Entrega 28 — refinamento das atividades de Translado e Osvaldo
Consolidação de dois sistemas prévios em vez de crescimento de escopo.
São doze PNGs originais em dois lotes; as artes aprovadas permanecem.
A entrega inclui avaliação e registro no diário, testes de percurso
integral e de preservação de filas/saves, acessibilidade touch e pausa.
Testes humanos visuais em Android/PC e revisão de dificuldade permanecem
critérios necessários de release.
