extends Node2D
const PROPS=preload("res://scripts/world/municipal_props.gd")
const LAYOUT = preload("res://scripts/world/expansion_layout.gd")
const WALLS = preload("res://scripts/world/boundary_art.gd")
const TREE = preload("res://assets/trees/Arvore_01.png")
const LAMP = preload("res://assets/props/municipal/lantern.png")
const FACADES := [
    preload("res://assets/expansion/memorial.png"),
    preload("res://assets/expansion/crypt.png"),
    preload("res://assets/expansion/nursery.png"),
    preload("res://assets/expansion/registry.png")
]
const PUMPKINS=preload("res://scripts/systems/halloween_pumpkins.gd")
const FLOWERS = preload("res://assets/props/municipal/flowerbed.png")
const BENCH = preload("res://assets/props/municipal/bench.png")
func _ready() -> void:
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    queue_redraw()
func stamp(tex: Texture2D, p: Vector2, h: float) -> void:
    var w := h*float(tex.get_width())/maxf(1.0,float(tex.get_height()))
    draw_texture_rect(tex,Rect2(p.x-w/2,p.y-h,w,h),false)
func _draw() -> void:
    WALLS.horizontal(self,1536,3072,-1650,["wall","wall_lamp","wall_skull"],58)
    WALLS.side(self,3040,-1650,0)
    WALLS.side(self,1510,-1650,-910)
    WALLS.side(self,1510,-710,-100)
    _paint_objects(self,true)

func paint_depth(ctx: Node2D) -> void:
    _paint_objects(ctx,false)

func _paint_objects(ctx: Node2D,labels: bool) -> void:
    for i in range(LAYOUT.STATIONS.size()):
        var st: Dictionary = LAYOUT.STATIONS[i]
        var rect: Rect2 = LAYOUT.BUILDINGS[i]
        var p: Vector2 = st["p"]
        var tex: Texture2D=FACADES[i]
        var height:=rect.size.x*float(tex.get_height())/float(tex.get_width())
        var art_rect:=Rect2(rect.position.x,rect.end.y-height,rect.size.x,height)
        PROPS.draw_texture_in(ctx,tex,art_rect)
        if labels: draw_string(ThemeDB.fallback_font,Vector2(rect.position.x,art_rect.position.y-10),str(st["name"]),HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("#f1d6a5"))
        if LAYOUT.ENTRY_PUMPKINS.has(i):
            var pumpkin: Dictionary=LAYOUT.ENTRY_PUMPKINS[i]
            var bounds: Rect2=pumpkin["area"]
            bounds.position+=p
            PUMPKINS.draw_in(ctx,pumpkin["id"],bounds)
        for offset in LAYOUT.ENTRY_LAMP_OFFSETS:
            PROPS.draw_at(ctx,LAMP,p+offset,66,34)
        for offset in LAYOUT.ENTRY_FLOWER_OFFSETS:
            PROPS.draw_at(ctx,FLOWERS,p+offset,25,56)
    for y in [-1550.0,-950.0,-200.0,2120.0]:
        for x in [1610.0,2990.0]:
            PROPS.draw_at(ctx,TREE,Vector2(x,y),144,180)
    for y in [-1450.0,-1250.0,-1030.0,-750.0,-120.0,1510.0,2070.0]:
        PROPS.draw_at(ctx,LAMP,Vector2(2190,y),70,38)
        PROPS.draw_at(ctx,LAMP,Vector2(2440,y),70,38)
    for x in [1740.0,1940.0,2600.0,2860.0]:
        PROPS.draw_at(ctx,BENCH,Vector2(x,-910),45,90)
        PROPS.draw_at(ctx,FLOWERS,Vector2(x,2160),46,100)
    if labels: draw_string(ThemeDB.fallback_font,Vector2(2030,-1600),"NECROPOLE DOS ESQUECIDOS",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#e4b875"))
    if labels: draw_string(ThemeDB.fallback_font,Vector2(2180,2220),"JARDIM DA MEMORIA",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#e4b875"))
