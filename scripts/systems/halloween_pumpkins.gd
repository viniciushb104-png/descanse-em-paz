extends RefCounted
## Coleção compartilhada entre ambientes e minigames. IDs estáveis,
## sprites PNG independentes e ancoragem pelo centro inferior.
const TEXTURES := {
    "classica":preload("res://assets/sprites/halloween/pumpkins/classica.png"),
    "sorridente":preload("res://assets/sprites/halloween/pumpkins/sorridente.png"),
    "travessa":preload("res://assets/sprites/halloween/pumpkins/travessa.png"),
    "carrancuda":preload("res://assets/sprites/halloween/pumpkins/carrancuda.png"),
    "arcana_roxa":preload("res://assets/sprites/halloween/pumpkins/arcana_roxa.png"),
    "verde_fantasma":preload("res://assets/sprites/halloween/pumpkins/verde_fantasma.png"),
    "espectral":preload("res://assets/sprites/halloween/pumpkins/espectral.png"),
    "obsidiana":preload("res://assets/sprites/halloween/pumpkins/obsidiana.png"),
    "trio":preload("res://assets/sprites/halloween/pumpkins/trio.png"),
    "asas_do_medo":preload("res://assets/sprites/halloween/pumpkins/asas_do_medo.png"),
    "chama_roxa":preload("res://assets/sprites/halloween/pumpkins/chama_roxa.png"),
    "chapeu_de_bruxa":preload("res://assets/sprites/halloween/pumpkins/chapeu_de_bruxa.png")
}
const LOBBY := [
    {"id":"classica","bounds":Rect2(173,839,40,46)},
    {"id":"arcana_roxa","bounds":Rect2(1040,859,40,46)},
    {"id":"asas_do_medo","bounds":Rect2(1320,834,40,46)}
]
const SOUTH_MEMORIALS := ["sorridente","travessa","espectral","carrancuda"]
const SOUTH_BORDER := ["verde_fantasma","obsidiana","trio","chama_roxa","chapeu_de_bruxa","classica"]
const ROADSIDE := ["trio","travessa","asas_do_medo"]

static func texture(id: String) -> Texture2D:
    return TEXTURES.get(id,TEXTURES["classica"])

static func fit(id: String,bounds: Rect2) -> Rect2:
    var tex:=texture(id)
    var original:=tex.get_size()
    var factor:=minf(bounds.size.x/original.x,bounds.size.y/original.y)
    var extent:=original*factor
    # Respeita o envelope do objeto anterior e o ponto de apoio no chão.
    return Rect2(bounds.position+Vector2((bounds.size.x-extent.x)/2.0,bounds.size.y-extent.y),extent)

static func draw_in(ctx: CanvasItem,id: String,bounds: Rect2) -> void:
    var rect:=fit(id,bounds)
    if ctx.has_method("accept_stamp") and not bool(ctx.call("accept_stamp",rect)):
        return
    ctx.draw_texture_rect(texture(id),rect,false)

static func memorial_id(index: int) -> String:
    return SOUTH_MEMORIALS[posmod(index,SOUTH_MEMORIALS.size())]

static func border_id(index: int) -> String:
    return SOUTH_BORDER[posmod(index,SOUTH_BORDER.size())]

static func roadside_id(slot: int, side: int) -> String:
    return ROADSIDE[posmod(slot+side,ROADSIDE.size())]
