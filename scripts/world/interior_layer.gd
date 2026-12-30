extends Node2D
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const COFFIN_ART = preload("res://scripts/world/chapel_coffin_art.gd")
const CHAPEL_DECOR = preload("res://scripts/world/chapel_decor.gd")
const CATALOG = preload("res://scripts/world/interior_catalog.gd")
const OFFICE = preload("res://scenes/interiors/office.tscn")
const MAP_ART = preload("res://scripts/map_art.gd")
var office_baltazar: Sprite2D
var baltazar_elapsed := 0.0
const BALTAZAR_FEET := Vector2(294,373)
const MAINTENANCE = preload("res://scenes/interiors/maintenance.tscn")
const INK := Color("#241a2b")
const GOLD := Color("#d8b882")
const PAPER := Color("#eadfd0")
var room: String = ""
var room_art: Node2D = null
const MAGAZINE_TABLE = preload("res://scripts/world/magazine_table.gd")
var reading_table: Node2D
var customer_name: String = "VISITANTE"
var customer_profile: String = "calmo"

func set_customer(name: String, profile: String) -> void:
    customer_name = name
    customer_profile = profile
    queue_redraw()

func set_room(key: String) -> void:
    room = key
    visible = not key.is_empty()
    if is_instance_valid(reading_table):
        remove_child(reading_table)
        reading_table.queue_free()
        reading_table = null
    if is_instance_valid(office_baltazar):
        remove_child(office_baltazar)
        office_baltazar.queue_free()
        office_baltazar = null
    if is_instance_valid(room_art):
        remove_child(room_art)
        room_art.queue_free()
        room_art = null
    match key:
        "office":
            room_art = OFFICE.instantiate() as Node2D
        "maintenance":
            room_art = MAINTENANCE.instantiate() as Node2D
    if room_art != null:
        room_art.name = "RoomArtwork"
        add_child(room_art)
    if key == "office":
        _create_office_baltazar()
    var table := CATALOG.magazine_table(key)
    if table.has_area():
        reading_table = MAGAZINE_TABLE.new()
        reading_table.name = "MesaDeRevistas"
        reading_table.position = table.position
        add_child(reading_table)
    queue_redraw()

func _draw() -> void:
    if not CATALOG.ROOMS.has(room):
        return
    if room=="chapel":
        _paint_chapel()
        return
    var info: Dictionary = CATALOG.ROOMS[room]
    var style: String = str(info["theme"])
    var wall := Color("#6d5972")
    var floor_col := Color("#55475e")
    match style:
        "hospital": wall=Color("#7a8f95"); floor_col=Color("#667a80")
        "lab": wall=Color("#627b85"); floor_col=Color("#4f5e69")
        "garage": wall=Color("#625867"); floor_col=Color("#4e4a56")
        "crematory": wall=Color("#816774"); floor_col=Color("#58444c")
        "parlor": wall=Color("#75536d"); floor_col=Color("#553c50")
        "supply": wall=Color("#85715e"); floor_col=Color("#645246")
        "archive": wall=Color("#575274"); floor_col=Color("#45415a")
        "maintenance": wall=Color("#756073"); floor_col=Color("#625052")
        "inspection": wall=Color("#666476"); floor_col=Color("#4c465b")
    draw_rect(Rect2(0,0,1152,648),INK)
    draw_rect(Rect2(24,22,1104,570),wall)
    draw_rect(Rect2(43,161,1066,425),floor_col)
    for cx in range(43,1108,42):
        for cy in range(161,582,42):
            if (int(cx/42)+int(cy/42))%2 == 0:
                draw_rect(Rect2(cx,cy,41,41),floor_col.lightened(0.048))
    draw_rect(Rect2(44,153,1065,12),INK)
    draw_rect(Rect2(44,578,1065,9),INK)
    draw_rect(Rect2(522,570,112,78),Color("#322936"))
    draw_line(Vector2(522,570),Vector2(522,648),GOLD,3)
    draw_line(Vector2(634,570),Vector2(634,648),GOLD,3)
    _text(Vector2(70,78),str(info["title"]),26,PAPER)
    _text(Vector2(70,113),str(info["description"]),16,PAPER)
    if room not in ["office","maintenance"]:
        for n in range(5):
            var x: float = 764.0+float(n)*59.0
            draw_rect(Rect2(x,184,47,111),Color("#302935"))
            for k in range(4):
                var col := Color("#b69a7d")
                if style in ["hospital","lab","inspection"]: col=Color("#acbfcd")
                draw_rect(Rect2(x+6,190+float(k)*25.0,35,19),col.darkened(float((k+n)%3)*0.09))
    for lamp_x in [447.0,680.0]:
        draw_line(Vector2(lamp_x,73),Vector2(lamp_x,125),INK,4)
        draw_circle(Vector2(lamp_x,144),15,GOLD)
    if room not in ["office","maintenance"]:
        _decor(style)
        draw_rect(Rect2(215,270,184,35),Color("#654656"))
        draw_rect(Rect2(871,298,190,39),Color("#674b52"))
    if room == "funeraria":
        _madame_amalia(Vector2(294,373))
    elif room == "crematorio":
        if not _staff_npc("cinerio",Vector2(294,373),"SEU CINÉRIO"):
            _npc(Vector2(294,326),Color("#d9b5a0"),Color("#403245"),"SEU CINÉRIO")
    elif room != "office":
        _npc(Vector2(294,326),Color("#d9b5a0"),Color("#403245"),"ATENDENTE")
    var coat := Color("#584051")
    match customer_profile:
        "sofredor": coat=Color("#5d647a")
        "suspeito": coat=Color("#383948")
        "estranho": coat=Color("#956481")
        "apressado": coat=Color("#916552")
        "economico": coat=Color("#6c725c")
        "confuso": coat=Color("#5d7a7a")
    _npc(Vector2(818,325),Color("#b9a5b8"),coat,customer_name)
    if room=="fornecedor":
        var runtime: Node = get_parent().get_node("RoomsRuntime")
        if int(runtime.case_index)>=3:
            _npc(Vector2(570,283),Color("#d9b5b8"),Color("#76508b"),"VIOLETA")
        else:
            _text(Vector2(505,310),"URNAS",17,GOLD)
    draw_rect(Rect2(180,182,72,44),Color("#322635"))
    draw_rect(Rect2(188,187,56,31),Color("#baa27e"))
    _text(Vector2(176,174),"CASOS",15,PAPER)
    _text(Vector2(524,614),"SAIDA [E]",19,GOLD)

func _text(p: Vector2,value: String,font_px: int,tone: Color) -> void:
    draw_string(ThemeDB.fallback_font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_px,tone)

func _npc(p: Vector2,skin: Color,coat: Color,label: String) -> void:
    draw_circle(p,18,skin)
    draw_rect(Rect2(p.x-21,p.y+16,42,41),coat)
    draw_circle(p+Vector2(-6,-2),2,INK)
    draw_circle(p+Vector2(6,-2),2,INK)
    _text(p+Vector2(-37,-34),label,15,PAPER)

## Sprites de atendentes, com o ponto dos pés igual ao ponto de interação.
## Assets separados por personagem e pose, preservando o fallback de salas antigas.
const STAFF_DIR := "res://assets/sprites/staff/"
var staff_textures: Dictionary = {}

func _staff_texture(id: String, pose: String = "front") -> Texture2D:
    var path := STAFF_DIR+id+"/"+pose+".png"
    if not staff_textures.has(path):
        staff_textures[path] = load(path) if ResourceLoader.exists(path,"Texture2D") else null
    return staff_textures[path] as Texture2D

func _staff_npc(id: String, feet: Vector2, label: String) -> bool:
    var tex := _staff_texture(id)
    if tex == null:
        return false
    var height := 104.0
    var width := height*float(tex.get_width())/maxf(1.0,float(tex.get_height()))
    draw_texture_rect(tex,Rect2(feet.x-width*0.5,feet.y-height,width,height),false)
    var font := ThemeDB.fallback_font
    var label_width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
    _text(Vector2(feet.x-label_width*0.5,feet.y-height-12),label,15,GOLD)
    return true

## Sprite independente da Madame Amalia: mesmo ponto de interacao do catalogo.
## Os PNGs sao opcionais para preservar a abertura do jogo durante a instalacao.
const AMALIA_DIR := "res://assets/sprites/madame_amalia/"
var amalia_textures: Dictionary = {}
var amalia_elapsed: float = 0.0

func _madame_amalia(feet: Vector2) -> void:
    var direction := "front"
    var player: Node2D = get_parent().get_node_or_null("Player") as Node2D
    if player != null:
        var offset: Vector2 = player.global_position - feet
        if offset.length() < 165.0:
            if absf(offset.x) > absf(offset.y) * 1.2:
                direction = "right" if offset.x > 0.0 else "left"
            elif offset.y < -18.0:
                direction = "back"
            else:
                direction = "talk" if offset.length() < 95.0 else "front"
    elif fmod(amalia_elapsed, 5.0) > 4.65:
        direction = "front_blink"
    if direction == "front" and fmod(amalia_elapsed, 5.0) > 4.65:
        direction = "front_blink"
    var texture: Texture2D = _amalia_texture(direction)
    if texture == null:
        texture = _amalia_texture("front")
    if texture != null:
        # Origem nos pes da personagem; preserva a area de interacao (294,373).
        var height := 104.0
        var width := height * float(texture.get_width()) / maxf(1.0, float(texture.get_height()))
        draw_texture_rect(texture, Rect2(feet.x-width*0.5,feet.y-height, width,height), false)
        _text(Vector2(feet.x-82.0,feet.y-height-12.0),"MADAME AMALIA",15,GOLD)
    else:
        _npc(feet-Vector2(0,47),Color("#e4b1aa"),Color("#74364f"),"MADAME AMALIA")

func _amalia_texture(pose: String) -> Texture2D:
    if not amalia_textures.has(pose):
        var path := AMALIA_DIR + pose + ".png"
        amalia_textures[pose] = load(path) if ResourceLoader.exists(path) else null
    return amalia_textures[pose] as Texture2D

func _decor(style: String) -> void:
    match style:
        "supply":
            for x in [77.0,941.0]:
                draw_rect(Rect2(x,415,140,76),Color("#916c52"))
                draw_rect(Rect2(x+13,427,111,12),GOLD)
        "parlor":
            for x in [86.0,1031.0]:
                draw_circle(Vector2(x,451),30,Color("#974f79"))
                draw_circle(Vector2(x-12,441),8,Color("#d1a8c3"))
        "garage":
            for x in [71.0,928.0]:
                draw_rect(Rect2(x,449,135,43),Color("#292833"))
                draw_circle(Vector2(x+28,498),15,INK)
                draw_circle(Vector2(x+103,498),15,INK)
        "hospital","lab":
            for x in [63.0,981.0]:
                draw_rect(Rect2(x,443,116,49),Color("#b5cbd1"))
                draw_rect(Rect2(x+8,437,97,13),PAPER)
        "crematory":
            draw_rect(Rect2(82,418,175,77),Color("#30303a"))
            for n in range(3):
                draw_circle(Vector2(112+float(n)*51,443),10,GOLD)
        _:
            draw_rect(Rect2(75,438,136,50),Color("#42384e"))

func _paint_chapel() -> void:
    var order: Dictionary = get_parent().burial_queue.pending()
    var state: Dictionary = WAKE.state(order)
    var choices: Dictionary = state["choices"]
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    CHAPEL_DECOR.paint_architecture(self)
    _chapel_plaque("CAPELA DO",Vector2(155,58),21,GOLD)
    _chapel_plaque("ÚLTIMO ADEUS",Vector2(155,84),21,GOLD)
    var status := "Aguardando família" if order.is_empty() else ("Despedida concluída" if WAKE.done(order) else "Preparativos: %d/5" % WAKE.matches(order))
    draw_rect(Rect2(892,32,218,40),Color("#2d1d36"))
    draw_rect(Rect2(892,32,218,40),Color("#a27a4d"),false,1.0)
    _chapel_plaque(status,Vector2(1001,58),17,PAPER)
    COFFIN_ART.paint(self,order)
    if not order.is_empty():
        var memory: Dictionary = COFFIN_ART.LORE.story(str(order.get("id","")))
        if not memory.is_empty():
            # Pequena placa de identificação: o homenageado não é o cliente.
            var label := "Em memória de "+str(memory["name"])
            var label_width := ThemeDB.fallback_font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
            var plaque := Rect2(575.0-label_width*0.5-9.0,420.0,label_width+18.0,25.0)
            draw_rect(plaque,Color("#302536"))
            draw_rect(plaque,Color("#97724b"),false,1.0)
            _text(Vector2(575.0-label_width*0.5,438),label,15,PAPER)
    var flower_colors := [Color("#eee4cd"),Color("#bb5368"),Color("#e9ca73"),Color("#a781cc")]
    var flower: int = int(choices.get("flowers",-1))
    for p in CHAPEL_DECOR.FLOWERS:
        draw_rect(Rect2(p-Vector2(11,0),Vector2(22,27)),Color("#674d42"))
        if flower>=0:
            for i in range(7):
                draw_circle(p+Vector2.from_angle(float(i)*2.4)*15,8,flower_colors[flower])
    _chapel_plaque("FLORES" if flower<0 else str(WAKE.OPTIONS["flowers"][flower]),Vector2(275,210),15,GOLD)
    var lighting := int(choices.get("light",-1))
    var light_colors := [Color("#ffe3a0"),Color("#f0a45f"),Color("#c5b3ed"),Color("#f5ede0")]
    var glow_sizes := [24.0,38.0,27.0,18.0]
    for p in CHAPEL_DECOR.LIGHTS:
        draw_rect(Rect2(p-Vector2(4,0),Vector2(8,28)),GOLD)
        if lighting>=0:
            var tone: Color = light_colors[lighting]
            var glow: Color = tone
            glow.a=0.13
            draw_circle(p,glow_sizes[lighting],glow)
            if lighting==0:
                draw_colored_polygon(PackedVector2Array([p+Vector2(-4,0),p+Vector2(0,-14),p+Vector2(4,0),p+Vector2(0,4)]),tone)
            else:
                draw_circle(p-Vector2(0,4),9,tone)
    _chapel_plaque("LUZ" if lighting<0 else str(WAKE.OPTIONS["light"][lighting]),Vector2(875,210),15,GOLD)
    CHAPEL_DECOR.paint_chairs(self,int(choices.get("chairs",0)))
    # O móvel permanece no mesmo lugar, e o objeto escolhido é legível.
    draw_rect(CHAPEL_DECOR.MUSIC_BASE,Color("#3b2638"))
    draw_rect(CHAPEL_DECOR.MUSIC_BASE,Color("#a57c5d"),false,2.0)
    var music := int(choices.get("music",-1))
    if music in [0,1]:
        for n in range(8):
            draw_rect(Rect2(945+n*6,388,5,20),PAPER)
            if n%3!=2:
                draw_rect(Rect2(948+n*6,388,3,11),INK)
        if music==1:
            for n in range(5):
                draw_rect(Rect2(949+n*9,366+abs(n-2)*4,6,22-abs(n-2)*4),GOLD)
    elif music==2:
        draw_circle(Vector2(969,397),8,Color("#b67b4e"))
        draw_circle(Vector2(969,404),10,Color("#b67b4e"))
        draw_line(Vector2(969,391),Vector2(969,384),GOLD,3.0)
    elif music==3:
        draw_line(Vector2(958,391),Vector2(984,407),PAPER,2.0)
        draw_line(Vector2(984,391),Vector2(958,407),PAPER,2.0)
    _chapel_plaque("MÚSICA" if music<0 else str(WAKE.OPTIONS["music"][music]),Vector2(970,448),15,GOLD)
    draw_rect(CHAPEL_DECOR.TRIBUTE_BASE,Color("#5b3945"))
    draw_rect(CHAPEL_DECOR.TRIBUTE_BASE,Color("#bb925e"),false,2.0)
    var tribute := int(choices.get("tribute",-1))
    match tribute:
        0:
            draw_rect(Rect2(564,174,22,26),GOLD)
            draw_rect(Rect2(567,177,16,20),Color("#4f3e54"))
            draw_circle(Vector2(575,184),4,PAPER)
            draw_rect(Rect2(571,190,8,6),PAPER)
        1:
            draw_rect(Rect2(561,185,28,16),PAPER)
            draw_line(Vector2(561,185),Vector2(575,194),Color("#a48568"),1.0)
            draw_line(Vector2(589,185),Vector2(575,194),Color("#a48568"),1.0)
            draw_circle(Vector2(575,194),3,Color("#a04d64"))
        2:
            draw_circle(Vector2(575,193),9,GOLD)
            draw_circle(Vector2(575,193),6,PAPER)
            draw_line(Vector2(575,193),Vector2(575,189),INK,1.0)
            draw_line(Vector2(575,193),Vector2(579,195),INK,1.0)
    _chapel_plaque("HOMENAGEM" if tribute<0 else str(WAKE.OPTIONS["tribute"][tribute]),Vector2(575,173),14,PAPER)
    _chapel_npc("anselmo",CHAPEL_DECOR.ATTENDANT_FEET-Vector2(0,46),"ANSELMO")
    if order.is_empty() or WAKE.done(order):
        _chapel_npc("eudoxia",CHAPEL_DECOR.VISITOR_FEET-Vector2(0,46),"EUDÓXIA")
    else:
        _npc(CHAPEL_DECOR.VISITOR_FEET-Vector2(0,57),Color("#d9b5a0"),Color("#50465d"),"FAMÍLIA")
    if bool(state["received"]) and not bool(state["done"]):
        for i in range(CHAPEL_DECOR.GUEST_FEET.size()):
            _npc(CHAPEL_DECOR.GUEST_FEET[i]-Vector2(0,57),Color("#c6a38e") if i==0 else Color("#d1baa8"),Color("#655468") if i==0 else Color("#534f67"),"")
    _chapel_plaque("SAÍDA [E]",Vector2(575,613),19,GOLD)

func _chapel_plaque(label: String, center: Vector2, font_size: int, color: Color) -> void:
    var w := ThemeDB.fallback_font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
    _text(center-Vector2(w*0.5,0),label,font_size,color)

const ANSELMO_ART = preload("res://scripts/world/anselmo_art.gd")
var anselmo_cache: Dictionary = {}
func _chapel_npc(id: String, p: Vector2, label: String) -> void:
    var direction := "front"
    if id=="anselmo":
        var delta: Vector2 = get_parent().player.global_position - (p+Vector2(0,36))
        if delta.length()<160.0:
            if absf(delta.x)>absf(delta.y):
                direction = "right" if delta.x>0.0 else "left"
            else:
                direction = "front" if delta.y>=0.0 else "back"
    var path := "res://assets/sprites/chapel_npcs/"+id+"_"+direction+".png"
    if id=="anselmo" or ResourceLoader.exists(path):
        var tex: Texture2D
        if id=="anselmo":
            # Front/back PNGs passed import; side poses use front until replacements arrive.
            var safe_direction := "back" if direction=="back" else "front"
            if not anselmo_cache.has(safe_direction):
                var safe_path := "res://assets/sprites/chapel_npcs/anselmo_"+safe_direction+".png"
                anselmo_cache[safe_direction] = load(safe_path) if ResourceLoader.exists(safe_path) else null
            tex = anselmo_cache[safe_direction] as Texture2D
        else:
            if not anselmo_cache.has(path):
                anselmo_cache[path] = load(path) as Texture2D
            tex = anselmo_cache[path] as Texture2D
        if tex != null:
            var h := 78.0
            var w := h*float(tex.get_width())/maxf(1.0,float(tex.get_height()))
            draw_texture_rect(tex,Rect2(p.x-w/2,p.y-32,w,h),false)
            _text(p+Vector2(-40,-38),label,15,PAPER)
            return
    # Distinct provisional costumes until the approved transparent PNGs arrive.
    draw_circle(p,18,Color("#d9b5a0"))
    if id=="anselmo":
        draw_rect(Rect2(p.x-14,p.y-18,28,8),Color("#c1bacb"))
        draw_rect(Rect2(p.x-16,p.y+16,32,43),Color("#593b70"))
        draw_line(p+Vector2(0,18),p+Vector2(0,48),GOLD,2.0)
        for dx in [-7.0,7.0]:
            draw_arc(p+Vector2(dx,0),5,0,TAU,12,GOLD,2.0)
    else:
        draw_rect(Rect2(p.x-21,p.y-22,42,10),Color("#422945"))
        draw_circle(p+Vector2(12,-22),7,Color("#af78ba"))
        draw_colored_polygon(PackedVector2Array([p+Vector2(-14,15),p+Vector2(14,15),p+Vector2(27,57),p+Vector2(-27,57)]),Color("#4b345c"))
        for i in range(5):
            draw_circle(p+Vector2(13,27)+Vector2.from_angle(float(i)*1.26)*7,5,Color("#c38fce"))
    _text(p+Vector2(-40,-38),label,15,PAPER)

func _create_office_baltazar() -> void:
    baltazar_elapsed = 0.0
    office_baltazar = Sprite2D.new()
    office_baltazar.name = "BaltazarAtendente"
    office_baltazar.texture = MAP_ART.CHARACTERS
    office_baltazar.region_enabled = true
    office_baltazar.region_filter_clip_enabled = true
    office_baltazar.region_rect = MAP_ART.NPC_RECTS["baltazar_down_0"]
    office_baltazar.scale = Vector2(70.0/53.0,93.0/70.0)
    office_baltazar.position = BALTAZAR_FEET - Vector2(0,46.5)
    office_baltazar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    office_baltazar.z_index = 3
    add_child(office_baltazar)

func _process(delta: float) -> void:
    if room == "office" and is_instance_valid(office_baltazar):
        baltazar_elapsed += delta
        var frame := "baltazar_down_0" if int(baltazar_elapsed*2.0)%2 == 0 else "baltazar_down_1"
        office_baltazar.region_rect = MAP_ART.NPC_RECTS[frame]
        office_baltazar.position.y = BALTAZAR_FEET.y-46.5+sin(baltazar_elapsed*2.0)*3.0
    elif room == "funeraria":
        amalia_elapsed += delta
        queue_redraw()
    elif room == "chapel":
        queue_redraw()
