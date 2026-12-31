extends RefCounted
## Arte modular original para a cadeia da Necrópole. Mesmos sprites nas
## atividades e nas pistas narrativas.
const ART := {
    "wall":preload("res://assets/minigames/necropole/wall.png"),
    "gate_closed":preload("res://assets/minigames/necropole/gate_closed.png"),
    "gate_open":preload("res://assets/minigames/necropole/gate_open.png"),
    "key":preload("res://assets/minigames/necropole/key.png"),
    "lantern":preload("res://assets/minigames/necropole/lantern.png"),
    "shadow":preload("res://assets/minigames/necropole/shadow.png"),
    "plaque":preload("res://assets/minigames/necropole/plaque.png"),
    "violet":preload("res://assets/minigames/necropole/violet.png"),
    "folio":preload("res://assets/minigames/necropole/folio.png")
}
static func place(ctx: CanvasItem,id: String,area: Rect2,tint: Color=Color.WHITE) -> void:
    var tex: Texture2D=ART[id]
    var factor:=minf(area.size.x/tex.get_width(),area.size.y/tex.get_height())
    var extent:=tex.get_size()*factor
    ctx.draw_texture_rect(tex,Rect2(area.get_center()-extent*0.5,extent),false,tint)
