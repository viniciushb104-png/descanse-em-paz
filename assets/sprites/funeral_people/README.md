# Homenageados da Capela do Último Adeus

Cada PNG é um sprite independente, original, com fundo RGBA transparente, roupa completa e pose simbólica de repouso, sem ferimentos. Os registros são associados por ID de ordem em scripts/systems/funeral_lore.gd, não pelo nome do cliente.

| Arquivo | Ordem | Memória |
| --- | --- | --- |
| ernesto_vale.png | tutorial_b13 | Relojoeiro, traje cinza discreto |
| artur_jardineiro.png | case_1 | Jardineiro, colete oliva e lírio |
| rosa_costureira.png | case_5 | Costureira, vestido azul e broche |
| augusto_musico.png | case_16 | Músico, traje vinho e relógio de bolso |

O encaixe é ajustado para as margens transparentes dos 12 caixões em chapel_coffin_art.gd. Após a despedida, a tampa do modelo autorizado substitui a visão aberta. Para ordens sem história específica, a capela não inventa uma pessoa. As tampas existentes são reutilizadas como representação fechada; arquivos fechado.png e borda_frontal.png continuam opcionais.
