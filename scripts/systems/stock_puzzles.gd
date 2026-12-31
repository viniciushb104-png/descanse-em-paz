extends RefCounted
## Mapas originais de empurrar caixas: # parede, ! corredor livre, @ jogador.
## C/U/A mercadorias; c/u/a destinos correspondentes. O corredor é
## reservado à circulação e pode ser percorrido apenas pelo personagem.
const LEVELS := [
    {"title":"1 • A primeira reposição","note":"Gervásio recebeu uma caixa de caixões Serenidade. Leve-a ao local C, sem ocupar o corredor.","rows":["#########","#.......#","#..#..c.#","#.@C....#","#..#....#","#!!!!!!!#","#########"]},
    {"title":"2 • Duas coleções","note":"Chegaram caixões e urnas. Guarde cada caixa no seu setor. A coleção de urnas tem sua própria identificação.","rows":["#########","#c..#..u#","#...#...#","#..C.U..#","#.......#","#!!!@!!!#","#########"]},
    {"title":"3 • Mostruário da Umbra","note":"Há três encomendas para o mostruário: caixões, urnas e adornos. Organize o lote inteiro com o corredor livre.","rows":["#########","#u.....a#","#...#...#","#..C.U..#","#..#.#..#","#..A.c..#","#!!!@!!!#","#########"]}
]
const NAMES := {"C":"Caixões","U":"Urnas","A":"Adornos"}
const COLORS := {"C":Color("#d99085"),"U":Color("#9ed6ba"),"A":Color("#cba5e9")}
