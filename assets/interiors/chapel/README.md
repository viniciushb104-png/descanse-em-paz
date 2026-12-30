# Capela do Último Adeus

- architecture.webp — arquitetura original de Santa Mortalha, com vitrais, piso e tapete central. A sala lógica permanece 1152×648; três faixas verticais alinham a arte aos antigos limites de colisão.
- chair.png — cadeira de veludo vinho, sprite frontal original preservado.
- chair_back.png — vista traseira nas fileiras e no modo intimista.
- chair_back_angle.png — mesmo modelo em 3/4 de costas, espelhado nos arcos, voltado ao altar.
- light_candles.png, light_amber.png, light_soft.png, light_natural.png — quatro luminárias próprias, PNGs individuais com transparência. A luz natural e o estado neutro usam a lanterna apagada; raios de vitral só aparecem quando a luz natural é selecionada. As luminárias de parede são parte da arquitetura.

- music_neutral.png, music_piano.png, music_organ.png, music_violin.png e music_silence.png — cinco estados do móvel musical, com arte independente. A estação neutra tem livro aberto e lira; silêncio tem partitura fechada. Fundo transparente e perspectiva frontal elevada.

- flowers_vase.png, flowers_lily.png, flowers_rose.png, flowers_daisy.png e flowers_violet.png — vaso vazio e quatro arranjos botânicos independentes. Cada um é repetido nos três pontos de ornamentação.

- portraits/ — fotos emolduradas de Ernesto Vale, Artur, Rosa e Augusto, mais cartão neutro sem rosto. A associação é pelo ID da ordem e pelo campo sprite da lore, não pelo cliente. O retrato é exibido quando a opção Retrato é selecionada, inclusive depois da despedida; as demais homenagens não mostram uma foto.

- tribute_table.png, tribute_letter.png e tribute_watch.png — mesa com tampo de veludo, carta e relógio de bolso. A mesa permanece quando se escolhe sem homenagem, os demais objetos se apoiam sobre o tampo.
- portraits/celeste_luzia.png — retrato emoldurado exclusivo da missão de cremação de Celeste, exibido no Livro de Rastreabilidade ao lado de Cinério, não vinculado a uma ordem de sepultamento.

A geometria de desenho e bases sólidas vem de scripts/world/chapel_decor.gd. As preferências já guardadas na ordem (flores, luz, música, cadeiras, homenagem) não mudam de formato. A visitante Eudóxia possui sprite frontal independente em assets/sprites/chapel_npcs/eudoxia_front.png. O representante da família e dois convidados têm sprites próprios. A mesma lista de pessoas rege as colisões e a presença durante as fases da cerimônia. Os móveis e personagens podem passar visualmente à frente do jogador quando seus pés estão atrás da base sólida, sem desenhar o mesmo sprite duas vezes.
