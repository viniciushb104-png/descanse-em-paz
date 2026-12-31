extends RefCounted
## Mapas originais do sonho de Baltazar. L = lanterna; # = lápide; T = árvore.
## w = rondante, c = perseguidor, r = investida. Nenhuma criatura é um cliente falecido.
const LEVELS := [
    {"title":"A quadra dos sussurros","intro":"Osvaldo: Até a escuridão tem hora extra! Acenda as três lanternas e volte pelo portão.","rows":[
        "##################",
        "#.L..#......L...E#",
        "#....#.L.......T.#",
        "#....#...........#",
        "#.T....w.###...#.#",
        "#............w...#",
        "#...##......#....#",
        "#.......T...#....#",
        "#S...............#",
        "##################",
    ]},
    {"title":"O jardim que cochila","intro":"Baltazar: Uma sombra acaba de roubar a luz do jardim. Não tente negociar — ela nem tem CPF!","rows":[
        "##################",
        "#...#............#",
        "#.L.#.T..wL..#.T.#",
        "#...#........#...#",
        "#.......####.#.c.#",
        "#...#.c........T.#",
        "#.L.#......T.....#",
        "#......###..w.L..#",
        "#S..............E#",
        "##################",
    ]},
    {"title":"A última luz de Santa Mortalha","intro":"Baltazar: Se o portão não abrir antes do nascer do sol imaginário, vou pedir adicional noturno ao além!","rows":[
        "##################",
        "#.L...T...#...r.E#",
        "#...#..#r.#.L..T.#",
        "#...#.....#......#",
        "#.T.#...L....###.#",
        "#....c.....w.....#",
        "#...#.####..T#.c.#",
        "#.L............L.#",
        "#S........T......#",
        "##################",
    ]},
]
