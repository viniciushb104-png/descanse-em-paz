extends RefCounted
## Cada corredor é uma fantasia; os dados de sepultamento não são alterados.
## S entrada, L lampião/refúgio, K chave, P abóbora alada, E portal.
const LEVELS := [
    {"name":"O corredor dos sinos","story":"Eudóxia viu uma sombra fugir com a chave. Acenda os lampiões da ala antes de seguir.","rows":[
        "###########",
        "#S..#...LE#",
        "#.#.#.#.#.#",
        "#L#...#...#",
        "#.###.###.#",
        "#P....K...#",
        "###########"
    ],"patrols":[[[3,5],[4,5],[5,5],[6,5],[7,5],[8,5],[9,5]]]},
    {"name":"A ala das violetas","story":"Entre os lampiões, uma abóbora de asas ficou perdida. Seu clarão imobiliza as sombras por quatro passos.","rows":[
        "###########",
        "#S..L#...E#",
        "#.##.#.##.#",
        "#....K...L#",
        "###.#.###.#",
        "#P..L.....#",
        "###########"
    ],"patrols":[[[2,3],[3,3],[4,3],[5,3],[6,3],[7,3],[8,3]],[[6,5],[7,5],[8,5],[9,5],[9,4],[9,3],[8,3]]]},
    {"name":"O salão das lembranças","story":"Recupere a última chave. Os lampiões revelam um símbolo de violeta, pista para o viveiro de Santa Mortalha.","rows":[
        "###########",
        "#S...#...E#",
        "#.##L#.#..#",
        "#P...L.K#.#",
        "#.###.#.#.#",
        "#...L.....#",
        "###########"
    ],"patrols":[[[2,3],[3,3],[4,3],[5,3],[6,3],[7,3]],[[5,5],[6,5],[7,5],[8,5],[9,5],[9,4],[9,3],[9,2],[9,1],[8,1],[7,1]]]}
]
static func positions(level: int, symbol: String) -> Array[Vector2i]:
    var result: Array[Vector2i]=[]
    var rows: Array=LEVELS[level]["rows"]
    for y in range(rows.size()):
        for x in range(str(rows[y]).length()):
            if rows[y][x]==symbol: result.append(Vector2i(x,y))
    return result

static func tile(level: int,p: Vector2i) -> String:
    var rows: Array=LEVELS[level]["rows"]
    if p.y<0 or p.y>=rows.size() or p.x<0 or p.x>=str(rows[p.y]).length(): return "#"
    return rows[p.y][p.x]

static func patrol_position(level: int,index: int,steps: int) -> Vector2i:
    var path: Array=LEVELS[level]["patrols"][index]
    var span:=path.size()-1
    var i:=posmod(steps+index*3,span*2)
    var pair: Array=path[i if i<=span else span*2-i]
    return Vector2i(int(pair[0]),int(pair[1]))
