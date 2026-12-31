extends RefCounted
## Vocabulário visual compartilhado: silhuetas distintas, objetos sem fundo.
const PROPS=preload("res://scripts/world/municipal_props.gd")
const WATCHER=preload("res://assets/minigames/adventure/watcher.png")
const PURSUER=preload("res://assets/minigames/adventure/pursuer.png")
const CHARGER=preload("res://assets/minigames/adventure/charger.png")
const MEMORY=preload("res://assets/minigames/adventure/memory.png")
const LANTERN=preload("res://assets/minigames/adventure/lantern.png")
const DRY_BED=preload("res://assets/minigames/adventure/dry_bed.png")
const TOOLS=[preload("res://assets/minigames/adventure/broom.png"),preload("res://assets/minigames/adventure/watering_can.png"),preload("res://assets/minigames/adventure/charm.png")]
const LEAVES=preload("res://assets/minigames/osvaldo/leaves.png")
const GATES=[preload("res://assets/minigames/necropole/gate_closed.png"),preload("res://assets/minigames/necropole/gate_open.png")]
const PANORAMAS=[
    preload("res://assets/minigames/ghost/panoramas/cemetery.webp"),
    preload("res://assets/minigames/ghost/panoramas/woodland.webp"),
    preload("res://assets/minigames/ghost/panoramas/catacombs.webp"),
    preload("res://assets/minigames/ghost/panoramas/archive.webp"),
    preload("res://assets/minigames/ghost/panoramas/tower.webp"),
    preload("res://assets/minigames/ghost/panoramas/dawn.webp")
]

static func sprite(board: Control, texture: Texture2D, rect: Rect2, tint: Color=Color.WHITE) -> void:
    board.draw_texture_rect(texture,PROPS.fit(texture,rect),false,tint)

static func gate(board: Control, p: Vector2, opened: bool) -> void:
    board.draw_arc(p,22,0,TAU,32,Color("#ffd97e") if opened else Color("#9299b3"),2,true)
    sprite(board,GATES[int(opened)],Rect2(p-Vector2(20,27),Vector2(40,45)))

static func target(board: Control, p: Vector2, clock: float, color: Color) -> void:
    var radius:=20.0+sin(clock*5.0)*2.0
    for i in range(4):
        var a:=float(i)*PI/2
        board.draw_arc(p,radius,a-0.40,a+0.40,12,color,2.5,true)
