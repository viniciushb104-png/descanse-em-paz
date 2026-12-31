extends RefCounted
## O atlas e as placas compartilham as posições de interação existentes.
const DISTRICT=preload("res://scripts/world/district_layout.gd")
const EXPANSION=preload("res://scripts/world/expansion_layout.gd")
const REGIONS := ["Jardim","Distrito","Necrópole","Memória"]
# Nome curto, ícone e descrição de jogo. Não são novas entradas.
const INFO := {
    "chapel":["Capela do Último Adeus","chapel","Anselmo • cerimônias, flores, homenagem e despedida."],
    "osvaldo":["Seu Osvaldo","lantern","Coveiro • ordens, ofício e cuidado dos jardins."],
    "office":["Escritório","book","Baltazar • contratos, contas e Arquivo Legal."],
    "plot":["Jazigo B-13","chapel","Sepultura da primeira ordem do expediente."],
    "maintenance":["Oficina","coach","Manutenção, jardins e inspeção de frota."],
    "ghost":["Baltazar no jardim","book","Encontre o contador fantasma e seus desafios."],
    "hospital":["Hospital","medical","Penélope • acolhimento e Caminho da Ficha."],
    "garagem":["Garagem","coach","Arquimedes • oficina de frota e direção."],
    "preparo":["Sala de Conservação","medical","Clotilde • orientação e maquete cultural."],
    "crematorio":["Cinzas & Cia","urn","Cinério • orientação e Lanternas de Celeste."],
    "fiscalizacao":["Fiscalização","book","Marcela • licenças e Arquivo dos Esquecidos."],
    "carro":["Carro funerário","coach","Treino ou serviço de translado."],
    "funeraria":["Funerária Umbra","chapel","Amália • atendimentos e homenagens."],
    "fornecedor":["Empório","urn","Gervásio e Violeta • estoque e catálogos."],
    "exp_memorial":["Memorial dos Esquecidos","chapel","Restauração das inscrições e das lembranças."],
    "exp_crypt":["Cripta de Dona Eudóxia","lantern","Aventura na necrópole."],
    "exp_nursery":["Viveiro das Violetas","lantern","Cultivo e conservação dos memoriais."],
    "exp_registry":["Casa da Memória","book","Registros de lembranças recuperadas."],
    "field_dig":["Jazigo da ordem","chapel","Ponto de trabalho da ordem atual."]
}
const ICONS := {
    "chapel":preload("res://assets/ui/town_map/chapel.png"),
    "book":preload("res://assets/ui/town_map/book.png"),
    "medical":preload("res://assets/ui/town_map/medical.png"),
    "coach":preload("res://assets/ui/town_map/coach.png"),
    "urn":preload("res://assets/ui/town_map/urn.png"),
    "lantern":preload("res://assets/ui/town_map/lantern.png")
}
static func region_for(p: Vector2)->int:
    if p.x<1536.0: return 0
    if p.y<0.0: return 2
    if p.y>=1415.0: return 3
    return 1

static func describe(station: Dictionary)->Dictionary:
    var id:=str(station["id"])
    var info: Array=INFO.get(id,[str(station["name"]),"book","Ponto de interação."])
    return {"id":id,"name":info[0],"icon":info[1],"description":info[2],"p":station["p"],"region":region_for(station["p"])}

static func all(game: Node,guide: Dictionary)->Array[Dictionary]:
    var result: Array[Dictionary]=[]
    for station in game.STATIONS+DISTRICT.STATIONS+EXPANSION.STATIONS:
        result.append(describe(station))
    if guide.get("world_id")=="field_dig" and guide.has("world_point") and guide["world_point"]!=Vector2.ZERO:
        result.append(describe({"id":"field_dig","name":"Jazigo da ordem","p":guide["world_point"]}))
    return result

static func by_id(stations: Array,id: String)->Dictionary:
    for item in stations:
        if item["id"]==id: return item
    return {}
