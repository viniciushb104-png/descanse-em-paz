# Asas do Medo — mascote alado, lote animado 01

Personagem original do universo Descanse em Paz & Pague em Dia, de
Vinicius Diniz Rosa / Asas do Medo. Ilustrações geradas com IA a partir
do sprite original. Arquivos PNG RGBA 256 × 256, pivô centro-inferior.
As imagens têm o mesmo canvas, com escala proporcional e sem fundo;
o movimento vertical, o squash e o stretch são aplicados em runtime.

| Estado | Frames (ordem) |
| --- | --- |
| Repouso | repouso, repouso, feliz, repouso |
| Voo | asas_altas, repouso, asas_baixas, repouso |
| Salto | pouso, salto, repouso, pouso |
| Alegria | feliz, feliz, repouso |
| Surpresa | surpresa, surpresa, repouso |
| Determinação | determinado |
| Magia | magia, feliz, magia |

Velocidade nominal: 8 frames/s. A camada do lobby tem atualização
reduzida para preservar o desempenho. O código reutilizável está em
`scripts/systems/pumpkin_motion.gd`. Os frames também podem ser
importados no SpriteFrames de um AnimatedSprite2D.
