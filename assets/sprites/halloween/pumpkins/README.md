# Asas do Medo — Abóboras de Halloween, lote 01

Coleção de 12 sprites originais gerados com IA para o universo de Vinicius
Diniz / Asas do Medo Games, inspirada na arte pixel gótica já usada em Santa
Mortalha. Cada PNG tem transparência RGBA, dimensões próprias (veja
`manifest.json`), uma borda transparente e a silhueta inteira.

Para usar em Godot, Unity ou outro motor, importe os PNGs individualmente,
use filtro nearest/pixelado e pivô no centro inferior (0,5; 1,0) quando o
objeto estiver no chão. Ajuste a altura no jogo de destino mantendo a
proporção do sprite. Não é necessário recortar a prancha novamente.
Os sprites não possuem animação ou colisão por conta própria.

O arquivo `manifest.json` contém IDs, nomes, dimensões, pivô e ideias de uso.
Inimigo, item, energia e personagem são possibilidades de utilização, não
mecânicas implementadas neste pacote. O emblema alado é uma nova
interpretação de arte do motivo Asas do Medo, não substitui o logotipo.

No Descanse em Paz, os sprites são carregados por
`scripts/systems/halloween_pumpkins.gd` e usados como ornamentos no lobby,
nos memoriais e no limite sul; aparecem também no translado e como
emblema do portão no Plantão da Meia-Noite. As posições e colisões dos
ornamentos anteriores foram preservadas; nenhuma fase ou regra de
serviço mudou.
