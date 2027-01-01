# Santa Mortalha — critérios para a versão completa

A versão completa deve ser divertida e coerente, não apenas reunir
mais atividades. Cada entrega mantém o jogo existente e os saves,
tem propósito narrativo e termina com testes. Atingir estes critérios
não é o mesmo que possuir uma demo funcional.

| Frente | Estado na entrega 28 | Critério de conclusão |
| --- | --- | --- |
| Campanha principal | 20 atendimentos, serviços e sistemas já integrados | Playthrough integral, clareza de progressão, finais e revisão de todos os diálogos |
| Santa Mortalha | Lobby, quatro quadrantes, interiores, moradores e alternativas | Roteiros de exploração, colisões, legibilidade e ligação das histórias |
| Ação | Translado refinado com parada e avaliação, escavação, maquete de Osvaldo, Fantasma, Plantão, Jardim e Cripta | Variedade real, dificuldade graduada, controles e feedback em sessões humanas |
| Ofícios | Depósito, arquivo, floricultura, caixa, oficina e velório visual próprios | Refinar os desafios existentes, feedback, curva de aprendizagem e conexão com atendimentos |
| Arte | Cenários, fachadas, retratos, revistas, sprites originais; mascote animado; 15 PNGs de acabamento/HUD; 12 PNGs de controles e ofício | Inventário de assets, consistência de escala/paleta e acabamento de todos os ambientes |
| Som | Música e efeitos em diferentes sistemas | Mixagem, volume, continuidade e revisão de direitos dos assets |
| Acessibilidade | Teclado, controles móveis, pausas em atividades recentes | Ajustes de volume, contraste, leitura, facilidade de uso e navegação no telefone |
| Qualidade | CI, testes headless e exportação Web | Testes automatizados + playtest humano em PC e Android, correção de bugs e desempenho |
| Play Store | Projeto Godot existente; não é uma versão comercial certificada | Exportação AAB, assinatura, política de privacidade se aplicável, ficha e testes de publicação |

## Próximos lotes — consolidar antes de ampliar

1. Jornada completa: revisão de cada atendimento e cerimônia; clareza das
   ações, protagonismo dos NPCs, diálogos, consequências e pausas.
2. Atividades existentes: avaliar diversão, controle, duração, feedback,
   fidelidade didática e dificuldades. Dar preferência a refinar as que
   já existem (translado, escavação, plantão, jardim, fantasma, ofícios,
   memorial, cripta). Nenhum novo distrito até a consolidação.
3. Arte e som: substituir elementos provisórios por sprites coesos,
   revisar poses/encaixes, paleta, sombras/iluminação e mixagem, preservar
   criações aprovadas e validar no jogo em resolução de celular.
4. Preparação de distribuição: playtest humano em PC/Android, correção
   de regressões, desempenho, exportação AAB e documentação. Publicação
   comercial somente após validação; a demonstração Web não é versão final.

### Entrega 29 — refinamento de Fantasma, Plantão e Guardiões
Acabamento dos 12 estágios existentes (6 + 3 + 3), 15 artes originais,
entrada por toque mais tolerante, pausa segura, alvos contextuais e
checkpoint do retorno das abóboras. Teste adventure_polish_smoke cobre
as novas artes, salto, pausa, roteamento, seletores e retomada;
os testes anteriores continuam verificando campanha e recompensas.
A validação visual em dispositivo físico e a exportação Android permanecem
etapas de lançamento, não concluídas por este lote.

### Entrega 30 — refinamento da capela
12 novos sprites; iluminação difusa, composições dos arranjos, orientação
dos NPCs e ampliação da maquete. Novo teste chapel_refined_smoke verifica
as 40 combinações de categoria, ensaio/ordem e perfil, além de arte,
estado, transparência e comportamento. Teste visual no aparelho físico,
áudio perceptual e exportação Android continuam pendentes.

### Entrega 31 — refinamento da jornada de Celeste
- [x] Sprites, poses e mobiliário integrados nas salas existentes.
- [x] Coleções com disponibilidade e atalhos para o catálogo real.
- [x] Mostruário contextual da reserva, sem alterar economia.
- [x] Conferência jogável por arraste, toque e teclado.
- [x] Teste de regressão integrado à publicação Web.
- [ ] Revisão visual interativa e teste de toque em aparelho Android real.

### Entrega 32 — Hospital, conservação e garagem
- [x] 18 sprites e poses originais, arte integrada.
- [x] Atalhos físicos para oficina e treinos.
- [x] Dois percursos de ficha e duas bancadas de organização opcionais.
- [x] Checkpoints, acessos e isolamento da economia/campanha testados.
- [ ] Inspeção visual interativa e multitoque em aparelho Android real.

### Entrega 33 — Santa Mortalha conectada
- [x] Atlas integrado ao expediente e aos controles de teclado e toque.
- [x] 12 sprites individuais, placas com profundidade, mosaicos e estandartes.
- [x] Luz ambiente, três abóboras fantásticas e identificação de interiores.
- [x] Verificação dos destinos, layout, pausa, marca e preservação de estado.
- [ ] Playtest visual interativo e multitoque em Android físico; ajustar
  legibilidade e sinalização conforme a experiência real do jogador.

### Entrega 34 — reconhecimento visual e progressão dos ofícios
- [x] Seis medalhões, 19 registros e leitura compatível com o save legado.
- [x] Caderno ilustrado, integração com atlas, diário e resultados.
- [x] Feedback visual breve em três minigames sem alterar regras.
- [x] Testes de modelo, layout e integração incluídos na CI.
- [ ] Teste visual e multitoque em Android físico.
