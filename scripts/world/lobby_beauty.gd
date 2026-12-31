extends Node2D
## Ornamentacao do lobby do Jardim do Ultimo Suspiro.
## Sem colisoes, sem botoes e sem alterar fachadas / sprites aprovados.
## Desenha acima do piso e abaixo dos personagens e dos edificios.

const MAP=preload("res://scripts/map_art.gd")
const PROPS=preload("res://scripts/world/municipal_props.gd")
const MOTION=preload("res://scripts/systems/pumpkin_motion.gd")
const LANDMARKS=preload("res://scripts/world/city_landmarks.gd")
const EXPANSION=preload("res://scripts/world/expansion_layout.gd")
const DISTRICT=preload("res://scripts/world/district_layout.gd")
const WAYFINDING := {
    "plum":preload("res://assets/props/municipal/wayfinding/sign_plum.png"),
    "teal":preload("res://assets/props/municipal/wayfinding/sign_teal.png"),
    "green":preload("res://assets/props/municipal/wayfinding/sign_green.png"),
    "compass":preload("res://assets/props/municipal/wayfinding/compass.png"),
    "mosaic":preload("res://assets/props/municipal/wayfinding/mosaic.png"),
    "banner":preload("res://assets/props/municipal/wayfinding/banner.png")
}
const INK := Color("#241d2e")
const WOOD := Color("#4b3445")
const GOLD := Color("#d7b47a")
const CREAM := Color("#f2dfb7")
const STONE := Color("#69586b")
const STONE_LIGHT := Color("#827085")
const MOSS := Color("#3b5443")
const LILAC := Color("#b9a1cc")
const PLAZA := Vector2(769.0, 747.0)

# As chamas acompanham lanternas que JA existem em map_art.gd.
# Posições no gramado; placas nao interceptam entradas nem capturam toque.
const SIGNS := [
    {"at": Vector2(490, 535), "name":"ESCRITÓRIO", "side":-1},
    {"at": Vector2(860, 385), "name":"CAPELA", "side":0},
    {"at": Vector2(1355, 535), "name":"OFICINA", "side":1},
    {"at": Vector2(1410, 690), "name":"DISTRITO", "side":1}
]
const FLOWER_SPOTS := [
    Vector2(632, 691), Vector2(935, 672), Vector2(604, 828),
    Vector2(985, 839), Vector2(446, 603), Vector2(1040, 764)
]
var halo: GradientTexture2D
var seconds: float = 0.0
var redraw_accumulator: float = 0.0

func _ready() -> void:
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    var fade:=Gradient.new()
    fade.offsets=PackedFloat32Array([0.0,0.38,1.0])
    fade.colors=PackedColorArray([Color(1,0.76,0.38,0.50),Color(1,0.62,0.27,0.16),Color(1,0.55,0.20,0.0)])
    halo=GradientTexture2D.new()
    halo.gradient=fade
    halo.fill=GradientTexture2D.FILL_RADIAL
    halo.fill_from=Vector2(0.5,0.5)
    halo.fill_to=Vector2(1,0.5)
    halo.width=96
    halo.height=96
    queue_redraw()

func _process(delta: float) -> void:
    if not visible:
        return
    seconds += delta
    redraw_accumulator += delta
    # 7 FPS apenas nesta camada. Piso, edificios e NPCs nao sao redesenhados.
    if redraw_accumulator >= 0.14:
        redraw_accumulator = 0.0
        queue_redraw()

func current_darkness() -> float:
    var minutes := float(get_parent().get("clock_minutes"))
    return clampf((minutes - 875.0) / 205.0, 0.0, 1.0)

func _draw() -> void:
    _ground_emblems()
    _entry_markings()
    paint_signs(self)
    _lantern_glow()
    _floating_pumpkins()
    if current_darkness() > 0.15:
        _fireflies()

func _plaza_paving() -> void:
    # Rotunda octogonal acessivel, ornamento SOB o protagonista e Osvaldo.
    # A geometria e apenas visual; o movimento continua livre.
    var outer := PackedVector2Array([
        PLAZA+Vector2(-78,-116), PLAZA+Vector2(78,-116),
        PLAZA+Vector2(122,-72), PLAZA+Vector2(122,72),
        PLAZA+Vector2(78,116), PLAZA+Vector2(-78,116),
        PLAZA+Vector2(-122,72), PLAZA+Vector2(-122,-72)
    ])
    draw_colored_polygon(outer, INK)
    var mid := PackedVector2Array([
        PLAZA+Vector2(-70,-108), PLAZA+Vector2(70,-108),
        PLAZA+Vector2(114,-64), PLAZA+Vector2(114,64),
        PLAZA+Vector2(70,108), PLAZA+Vector2(-70,108),
        PLAZA+Vector2(-114,64), PLAZA+Vector2(-114,-64)
    ])
    draw_colored_polygon(mid, STONE)
    var inner := PackedVector2Array([
        PLAZA+Vector2(-57,-92), PLAZA+Vector2(57,-92),
        PLAZA+Vector2(98,-54), PLAZA+Vector2(98,54),
        PLAZA+Vector2(57,92), PLAZA+Vector2(-57,92),
        PLAZA+Vector2(-98,54), PLAZA+Vector2(-98,-54),
        PLAZA+Vector2(-57,-92)
    ])
    draw_polyline(inner, Color("#9d8494"), 3.0)
    # Pedras desencontradas: o visual de 16-bit nao fica liso ou generico.
    for i in range(14):
        var y := -86.0 + float(i)*13.0
        var span := 91.0 if absf(y)<56.0 else 61.0
        var x := -span + float((i*17)%23)
        while x < span:
            var width := minf(24.0+float((i*13+int(x)+115)%15), span-x)
            draw_rect(Rect2(PLAZA+Vector2(x,y), Vector2(width,2)), Color("#372b3e",0.30))
            x += width + 7.0
    # Rosa dos ventos e ampulheta: tempo, escolhas e ultima viagem.
    var diamond := PackedVector2Array([
        PLAZA+Vector2(0,-53),PLAZA+Vector2(48,0),
        PLAZA+Vector2(0,53),PLAZA+Vector2(-48,0),PLAZA+Vector2(0,-53)
    ])
    draw_polyline(diamond, Color("#c5a67c",0.75), 3.0)
    draw_line(PLAZA+Vector2(-27,-28),PLAZA+Vector2(27,-28),GOLD,4.0)
    draw_line(PLAZA+Vector2(-27,28),PLAZA+Vector2(27,28),GOLD,4.0)
    draw_line(PLAZA+Vector2(-22,-26),PLAZA+Vector2(22,26),CREAM,3.0)
    draw_line(PLAZA+Vector2(22,-26),PLAZA+Vector2(-22,26),CREAM,3.0)
    draw_colored_polygon(PackedVector2Array([
        PLAZA+Vector2(-15,-20),PLAZA+Vector2(15,-20),
        PLAZA+Vector2(0,-3)
    ]), Color("#c7a56f",0.65))
    draw_colored_polygon(PackedVector2Array([
        PLAZA+Vector2(0,5),PLAZA+Vector2(16,22),
        PLAZA+Vector2(-16,22)
    ]), Color("#c7a56f",0.65))
    for offset in [Vector2(0,-98),Vector2(0,98),Vector2(-102,0),Vector2(102,0)]:
        draw_circle(PLAZA+offset,4.0,GOLD)
        draw_circle(PLAZA+offset,2.0,CREAM)

func _border_mosaics() -> void:
    # Frisos pequenos no caminho, preservando o desenho do piso original.
    for y in range(558, 898, 38):
        for x in [699.0, 837.0]:
            if Vector2(x,float(y)).distance_to(PLAZA) < 128.0:
                continue
            draw_rect(Rect2(x,float(y),6,10),Color("#bf9f77",0.55))
            draw_rect(Rect2(x+2,float(y)+2,2,6),Color("#f0d39a",0.55))
    for x in range(192, 1392, 57):
        if x > 660 and x < 894:
            continue
        for y in [557.0, 603.0]:
            draw_rect(Rect2(float(x),y,9,3),Color("#b09274",0.40))

func _flowerbeds() -> void:
    for spot_value in FLOWER_SPOTS:
        var spot: Vector2 = spot_value
        draw_rect(Rect2(spot.x-33,spot.y-4,67,13),Color("#242833",0.24))
        for i in range(9):
            var theta := float(i)*TAU/9.0
            var offset := Vector2(cos(theta)*21.0,sin(theta)*8.0)
            var p: Vector2 = spot+offset
            draw_rect(Rect2(p.x-4,p.y-9,8,13),MOSS)
            draw_rect(Rect2(p.x-2,p.y-16,5,6),LILAC if i%3==0 else Color("#d4a4ae"))
            draw_rect(Rect2(p.x-1,p.y-14,2,2),Color("#f3dbc0"))
        draw_rect(Rect2(spot.x-31,spot.y+8,63,3),Color("#6c5c61"))

func paint_signs(ctx: Node2D) -> void:
    for i in range(SIGNS.size()):
        var item: Dictionary=SIGNS[i]
        var p: Vector2=item["at"]
        var tex: Texture2D=WAYFINDING[["plum","teal","green","plum"][i]]
        var r:=PROPS.fit(tex,Rect2(p.x-69,p.y-103,138,103))
        if ctx.has_method("accept_stamp") and not bool(ctx.call("accept_stamp",r)): continue
        ctx.draw_texture_rect(tex,r,false)
        var name_value:=str(item["name"])
        var label:=("← "+name_value if int(item["side"])<0 else name_value+(" ↑" if int(item["side"])==0 else " →"))
        ctx.draw_string(ThemeDB.fallback_font,r.position+Vector2(4,r.size.y*0.43),label,HORIZONTAL_ALIGNMENT_CENTER,r.size.x-8,12,CREAM)

func _ground_emblems()->void:
    for item in [[PLAZA,"compass",Vector2(144,94)],[Vector2(2353,-175),"mosaic",Vector2(115,82)],[Vector2(2535,595),"mosaic",Vector2(124,88)]]:
        var p: Vector2=item[0]
        var extent: Vector2=item[2]
        draw_texture_rect(WAYFINDING[item[1]],Rect2(p-extent*0.5,extent),false)

func _entry_markings()->void:
    for station in DISTRICT.STATIONS+EXPANSION.STATIONS:
        var marker:=LANDMARKS.describe(station)
        var at: Vector2=marker["p"]+Vector2(0,27)
        var label:=str(marker["name"])
        var width:=maxf(126.0,ThemeDB.fallback_font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+36.0)
        var plaque:=Rect2(at-Vector2(width*0.5,12),Vector2(width,24))
        draw_rect(plaque,Color("#2c2436",0.90))
        draw_rect(plaque,Color("#c4a47a"),false,1.0)
        draw_texture_rect(LANDMARKS.ICONS[marker["icon"]],Rect2(plaque.position+Vector2(3,2),Vector2(20,20)),false)
        draw_string(ThemeDB.fallback_font,plaque.position+Vector2(25,17),label,HORIZONTAL_ALIGNMENT_CENTER,width-28,13,CREAM)

func lantern_points()->Array[Vector2]:
    var points: Array[Vector2]=[]
    for area in MAP.LAMP_AREAS:
        var rect:=PROPS.fit(PROPS.TEXTURES["lantern"],area)
        points.append(rect.position+rect.size*Vector2(0.5,0.25))
    for entry in EXPANSION.STATIONS:
        for offset in EXPANSION.ENTRY_LAMP_OFFSETS:
            points.append(Vector2(entry["p"])+offset-Vector2(0,47))
    for y in [-1450.0,-1250.0,-1030.0,-750.0,-120.0,1510.0,2070.0]:
        for x in [2190.0,2440.0]:
            points.append(Vector2(x,y-49))
    for y in [-220.0,-820.0,-1510.0]:
        for x in [90.0,780.0,1460.0]:
            if x==780.0 and y==-220.0: continue
            points.append(Vector2(x,y-63))
    for x in [690.0,870.0]:
        points.append(Vector2(x,-149.0))
    return points

func _lantern_glow() -> void:
    var darkness:=current_darkness()
    var player: Vector2=get_parent().get_node("Player").global_position
    var points:=lantern_points()
    for i in range(points.size()):
        var p:=points[i]
        if p.distance_squared_to(player)>1150.0*1150.0: continue
        var shimmer:=0.87+sin(seconds*4.0+float(i)*2.1)*0.13
        draw_texture_rect(halo,Rect2(p-Vector2(50,50),Vector2(100,100)),false,Color(1,1,1,(0.50+darkness*0.50)*shimmer))
        draw_circle(p,3.0,Color(1.0,0.89,0.57,0.7*shimmer))

func ambient_pose(distance: float,time: float)->String:
    if distance<110.0: return "feliz"
    return "magia" if posmod(floori(time/3.0),4)==3 else "voo"

func _floating_pumpkins()->void:
    var player: Vector2=get_parent().get_node("Player").global_position
    for i in range(3):
        var anchor: Vector2=[Vector2(1340,880),Vector2(2500,650),Vector2(2350,-180)][i]
        var distance:=player.distance_to(anchor)
        if distance>1100.0: continue
        var t:=seconds+float(i)*2.3
        var foot:=anchor+Vector2(sin(t*0.8)*39,cos(t*0.6)*12)
        MOTION.draw_at(self,["asas_do_medo","arcana_roxa","verde_fantasma"][i],foot,48,ambient_pose(distance,t),t)

func _fireflies() -> void:
    var brightness := 0.20 + current_darkness()*0.68
    for i in range(22):
        var x := 192.0+float((i*131+35)%1187)
        var y := 415.0+float((i*73+11)%468)
        var phase := seconds*(0.33+float(i%4)*0.08)+float(i)*2.41
        var p := Vector2(x+sin(phase)*8.0,y+cos(phase*1.2)*6.0)
        var pulse := 0.25+0.75*absf(sin(seconds*1.4+float(i)*1.8))
        var alpha := brightness*pulse
        draw_rect(Rect2(p-Vector2(1.5,1.5),Vector2(3,3)),Color(0.98,0.82,0.53,alpha))
        if i%4==0:
            draw_rect(Rect2(p-Vector2(3.5,0.5),Vector2(7,1)),Color(0.98,0.83,0.55,alpha*0.45))
