extends Node2D
## Campo de trabalho: interacao contextual, sem CanvasLayer de minigame.
const EXPANSION = preload("res://scripts/world/expansion_layout.gd")
const BOUNDARIES = preload("res://scripts/world/boundary_art.gd")
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const CHAPEL = preload("res://assets/roadside/mausoleum.webp")
const CHAPEL_ART_PATH := "res://assets/sprites/capela_do_ultimo_adeus.png"
const CHAPEL_BASE := Vector2(780,-200)
const CHAPEL_SCALE := 1.45
# Limita o corpo solido para conservar a passagem entre os jazigos.
const CHAPEL_MAX_BODY_WIDTH := 262.5
const CHAPEL_MAX_SIZE := Vector2(230,160) * CHAPEL_SCALE
var chapel_art: Texture2D
const GRAVES = [preload("res://assets/props/covas/Cova_01.png"),preload("res://assets/props/covas/Cova_02.png"),preload("res://assets/props/covas/Cova_03.png"),preload("res://assets/props/covas/Cova_04.png")]
const TOMB = preload("res://assets/props/tumulos/Tumulo_01.png")
const OLD_TOMBS = [preload("res://assets/props/tumulos/Tumulo_01.png"),preload("res://assets/props/tumulos/Tumulo_02.png"),preload("res://assets/props/tumulos/Tumulo_03.png"),preload("res://assets/props/tumulos/Tumulo_04.png"),preload("res://assets/props/tumulos/Tumulo_05.png"),preload("res://assets/props/tumulos/Tumulo_06.png")]
const PROPS=preload("res://scripts/world/municipal_props.gd")
const NORTH_ART := "res://assets/cemetery/north/"
const NORTH_GATE = preload("res://assets/sprites/gate.svg")
const NORTH_FENCE = preload("res://assets/sprites/fence.svg")
const NORTH_BENCH = preload("res://assets/props/municipal/bench.png")
const NORTH_STATUE = preload("res://assets/props/municipal/statue.png")
const NORTH_MAUSOLEUM = preload("res://assets/roadside/mausoleum.webp")
var north_art: Dictionary = {}
static func north_plots() -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    for sector in range(4):
        for row in range(3):
            for col in range(4):
                var x := 182.0+float(sector%2)*795.0+float(col)*135.0
                var y := -365.0-float(floori(float(sector)/2.0))*690.0-float(row)*184.0
                result.append({"id":"N-%02d" % (sector*12+row*4+col+1),"p":Vector2(x,y)})
    return result

static func old_positions() -> Array[Vector2]:
    var result: Array[Vector2] = []
    for row in range(3):
        for col in range(5):
            result.append(Vector2(362+col*185,1560+row*228))
    return result
const TREE = preload("res://assets/trees/Arvore_01.png")
const LAMP = preload("res://assets/props/municipal/lantern.png")
const FLOWERS = preload("res://assets/props/municipal/flowerbed.png")
const PUMPKINS = preload("res://scripts/systems/halloween_pumpkins.gd")
const NPC = preload("res://assets/sprites/osvaldo_right_0.svg")
const NPC_MOVE = preload("res://assets/sprites/osvaldo_right_1.svg")
const NAMES := ["idle","raise","strike","effort","throw"]
var frames: Array[Texture2D] = []
var elapsed := -1.0
var target := ""
var order_id := ""
var landed := false
var origin := Vector2.ZERO
var worker := Vector2.ZERO
var active := false
var game: Node
var hd_count := 0
var collision_rects: Array[Rect2] = []

static func plots() -> Array[Dictionary]:
    var result: Array[Dictionary] = [{"id":"B-13","p":Vector2(1141,704)}]
    for row in range(3):
        for col in range(6):
            result.append({"id":"%s-%02d" % [["C","D","E"][row],col+1],"p":Vector2(270+col*185,1560+row*228)})
    result.append_array(north_plots())
    result.append_array(EXPANSION.plots())
    return result

static func position_for(id: String) -> Vector2:
    for plot in plots():
        if plot["id"]==id:
            return plot["p"]
    return Vector2.ZERO

func _ready() -> void:
    game = get_parent()
    for p in north_old_positions():
        collision_rects.append(Rect2(p-Vector2(24,20),Vector2(48,40)))
    for p in old_positions():
        collision_rects.append(Rect2(p-Vector2(28,25),Vector2(56,50)))
    for plot in plots():
        if plot["id"]!="B-13":
            collision_rects.append(Rect2(plot["p"]-Vector2(40,34),Vector2(80,68)))
    z_index = 10
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    for key in NAMES:
        var path := "res://assets/sprites/osvaldo_dig/"+str(key)+".webp"
        var tex: Texture2D = NPC if key=="idle" else NPC_MOVE
        if ResourceLoader.exists(path):
            var art := load(path) as Texture2D
            if art != null:
                tex = art
                hd_count += 1
        frames.append(tex)
    for key in ["gate","fence","path","tomb","cross","mausoleum","grave","tree","flower_tree","lamp","flowers","hedge","pumpkins","bench","statue"]:
        var path := NORTH_ART+str(key)+".webp"
        if ResourceLoader.exists(path):
            var tex := load(path) as Texture2D
            if tex != null:
                north_art[key] = tex
    if ResourceLoader.exists(CHAPEL_ART_PATH, "Texture2D"):
        chapel_art = load(CHAPEL_ART_PATH) as Texture2D
    queue_redraw()

func _north_tex(key: String, fallback: Texture2D) -> Texture2D:
    return north_art.get(key,fallback) as Texture2D

func current() -> Dictionary:
    return game.burial_queue.pending()

func near(pos: Vector2) -> Dictionary:
    if not active:
        return {}
    var order := current()
    if order.is_empty() or not WAKE.done(order):
        return {}
    var p := position_for(str(order["plot"]))
    if p != Vector2.ZERO and p.distance_to(pos)<112.0:
        return {"id":"field_dig","name":"Trabalhar jazigo "+str(order["plot"]),"p":p}
    return {}

func blocked(pos: Vector2) -> bool:
    if pos.y<0.0 and pos.x<65.0:
        return true
    if chapel_body_rect().has_point(pos):
        return true
    for rect in collision_rects:
        if rect.has_point(pos):
            return true
    return false

func _depth_stamp(ctx: Node2D, tex: Texture2D, p: Vector2, h: float) -> void:
    var w := h*float(tex.get_width())/maxf(1.0,float(tex.get_height()))
    var rect := Rect2(p.x-w/2,p.y-h,w,h)
    if bool(ctx.call("accept_stamp",rect)):
        ctx.draw_texture_rect(tex,rect,false)

func _municipal_north(ctx: Node2D) -> void:
    for y in [-220.0,-820.0,-1510.0]:
        for x in [90.0,780.0,1460.0]:
            if chapel_art != null and x==780.0 and y==-220.0: continue
            PROPS.draw_at(ctx,_north_tex("lamp",LAMP),Vector2(x,y),92.0,42)
    for y in [-650.0,-1340.0]:
        PROPS.draw_at(ctx,_north_tex("bench",NORTH_BENCH),Vector2(705,y),45.0,90)
        PROPS.draw_at(ctx,_north_tex("statue",NORTH_STATUE),Vector2(855,y),85.0,90)
    for x in [690.0,870.0]:
        PROPS.draw_at(ctx,_north_tex("lamp",LAMP),Vector2(x,-80),100.0,42)

func paint_depth(ctx: Node2D) -> void:
    _municipal_north(ctx)
    for row in range(3):
        for x in [150.0,1370.0]:
            PROPS.draw_at(ctx,LAMP,Vector2(x,1630.0+row*228.0),95,42)
    if chapel_art != null:
        _depth_stamp(ctx,chapel_art,CHAPEL_BASE,_chapel_height())
    var north := north_old_positions()
    for i in range(north.size()):
        _depth_stamp(ctx,_north_tex("cross" if i%3==0 else "tomb",OLD_TOMBS[i%OLD_TOMBS.size()]),north[i]+Vector2(0,22),72)
    var south := old_positions()
    for i in range(south.size()):
        _depth_stamp(ctx,OLD_TOMBS[i%OLD_TOMBS.size()],south[i]+Vector2(0,25),85)
        if i%4==0:
            _memorial_pumpkin(ctx,i,south[i])
    _border_pumpkins(ctx)
    for plot in plots():
        var id: String = plot["id"]
        if id=="B-13":
            continue
        var p: Vector2 = plot["p"]
        if p.distance_to(ctx.get("foot"))>200.0:
            continue
        var hits := count_for(id)
        if hits==7:
            _depth_stamp(ctx,TOMB,p+Vector2(0,34),94)
        else:
            _depth_stamp(ctx,GRAVES[0] if hits==0 else GRAVES[mini(3,floori(float(hits-1)*4.0/6.0))],p+Vector2(0,34),72)

func count_for(id: String) -> int:
    for order in game.burial_queue.orders:
        if str(order["plot"])==id:
            if bool(order["finished"]):
                return 7
            var progress: Dictionary = order["progress"]
            return clampi(int(progress.get("field_hits",0)),0,6)
    return 0

func restore_job() -> void:
    var order := current()
    if order.is_empty() or not WAKE.done(order):
        active = false
        return
    var progress: Dictionary = order.get("progress", {})
    active = bool(progress.get("field_started", false)) or int(progress.get("field_hits", 0)) > 0
    queue_redraw()

func begin() -> void:
    var order := current()
    if order.is_empty() or not WAKE.done(order):
        return
    var progress: Dictionary = order["progress"]
    progress["field_started"] = true
    game.burial_queue.update_progress(str(order["id"]), progress)
    active = true
    game._save_game()
    queue_redraw()

func strike() -> void:
    if elapsed>=0.0 or not active:
        return
    var order := current()
    if order.is_empty() or not WAKE.done(order):
        return
    var id := str(order["plot"])
    var p := position_for(id)
    if p==Vector2.ZERO or game.player.global_position.distance_to(p)>=112.0:
        return
    if count_for(id)>=6:
        game._on_choice("field_finish")
        return
    target = id
    order_id = str(order["id"])
    origin = game.player.global_position
    worker = p+Vector2(-49,23)
    elapsed = 0.0
    landed = false
    game.player.velocity = Vector2.ZERO
    game.player.virtual_direction = Vector2.ZERO
    game.player.set_physics_process(false)
    queue_redraw()

func _process(delta: float) -> void:
    visible = not game.rooms.inside()
    if elapsed<0.0:
        return
    elapsed += delta
    if elapsed>=0.46 and not landed:
        landed = true
        var order := current()
        if not order.is_empty() and str(order["id"])==order_id:
            var progress: Dictionary = order["progress"]
            progress["field_hits"] = mini(6,int(progress.get("field_hits",0))+1)
            game.burial_queue.update_progress(order_id,progress)
            game._save_game()
    if elapsed>=0.95:
        elapsed = -1.0
        game.player.set_physics_process(true)
        var hits := count_for(target)
        game._notify("Seu Osvaldo: "+("Pronto! Interaja para concluir." if hits==6 else "Mais uma pazada! %d/6" % hits),1.8)
    queue_redraw()

func _sprite(tex: Texture2D,p: Vector2,h: float) -> void:
    var w := h*float(tex.get_width())/maxf(1.0,float(tex.get_height()))
    draw_texture_rect(tex,Rect2(p.x-w/2,p.y-h,w,h),false)

static func north_old_positions() -> Array[Vector2]:
    var result: Array[Vector2] = []
    for sector in range(4):
        for row in range(3):
            for col in range(3):
                result.append(Vector2(249+sector%2*795+col*135,-365-floori(float(sector)/2.0)*690-row*184))
    return result

func _chapel_height() -> float:
    if chapel_art == null:
        return 160.0
    return minf(CHAPEL_MAX_SIZE.y,CHAPEL_MAX_SIZE.x * float(chapel_art.get_height()) / maxf(1.0,float(chapel_art.get_width())))

func chapel_body_rect() -> Rect2:
    if chapel_art == null:
        return Rect2(665,-335,230,135)
    var height := _chapel_height()
    var width := height * float(chapel_art.get_width()) / maxf(1.0,float(chapel_art.get_height()))
    # Ornamentos laterais e telhado nao ocupam todo o retangulo da textura.
    # Margem lateral conserva corredores entre a capela e os jazigos N-04/N-13.
    var inset := minf(24.0,width*0.10)
    var roof_margin := minf(25.0,height*0.16)
    var body_width := minf(width-2.0*inset,CHAPEL_MAX_BODY_WIDTH)
    return Rect2(CHAPEL_BASE.x-body_width/2.0,CHAPEL_BASE.y-height+roof_margin,body_width,height-roof_margin)

func _paint_north() -> void:
    if chapel_art != null:
        _sprite(chapel_art,CHAPEL_BASE,_chapel_height())
    else:
        _sprite(_north_tex("chapel",CHAPEL),CHAPEL_BASE,160.0)
        draw_string(ThemeDB.fallback_font,Vector2(664,-350),"CAPELA DO ULTIMO ADEUS",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#e4b875"))
    # Old memorials alternate with new plots; no painted UI rectangles.
    var old := north_old_positions()
    for i in range(old.size()):
        var p: Vector2 = old[i]
        _sprite(_north_tex("cross" if i%3==0 else "tomb",OLD_TOMBS[i%OLD_TOMBS.size()]),p+Vector2(0,22),72.0)
        if i%3==0:
            _sprite(_north_tex("flowers",FLOWERS),p+Vector2(20,25),22.0)
    _municipal_north(self)
    for y in [-220.0,-820.0,-1510.0]:
        for x in [105.0,1450.0]:
            _sprite(_north_tex("flower_tree" if y==-820.0 else "tree",TREE),Vector2(x,y-90),145.0)
    for x in [370.0,1170.0]:
        _sprite(_north_tex("mausoleum",NORTH_MAUSOLEUM),Vector2(x,-1535),120.0)
    BOUNDARIES.paint_north(self)
    for i in range(4):
        var x := 155.0+float(i%2)*795.0
        var y := -245.0-float(floori(float(i)/2.0))*690.0
        draw_string(ThemeDB.fallback_font,Vector2(x,y),["Jardim das Lanternas","Jardim das Saudades","Jardim da Eternidade","Jardim da Nevoa"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("#e4b875"))

func _memorial_pumpkin(ctx: CanvasItem,index: int,p: Vector2) -> void:
    var base:=p+Vector2(-30,24)
    PUMPKINS.draw_in(ctx,PUMPKINS.memorial_id(floori(float(index)/4.0)),Rect2(base-Vector2(14,27),Vector2(28,27)))

func _border_pumpkins(ctx: CanvasItem) -> void:
    var i:=0
    for x in range(180,1400,220):
        PUMPKINS.draw_in(ctx,PUMPKINS.border_id(i),Rect2(x-21,2220-38,42,38))
        i+=1

func _draw() -> void:
    if game==null:
        return
    _paint_north()
    var old := old_positions()
    for i in range(old.size()):
        var p: Vector2 = old[i]
        _sprite(OLD_TOMBS[i%OLD_TOMBS.size()],p+Vector2(0,25),85.0)
        if i%3==0:
            _sprite(FLOWERS,p+Vector2(21,27),25.0)
        if i%4==0:
            _memorial_pumpkin(self,i,p)
    for row in range(3):
        var y := 1560.0+row*228.0
        draw_string(ThemeDB.fallback_font,Vector2(125,y-80),"QUADRA "+["C - LANTERNAS","D - SAUDADES","E - ETERNIDADE"][row],HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#e4b875"))
        for x in [150.0,1370.0]:
            PROPS.draw_at(self,LAMP,Vector2(x,y+70),95,42)
        _sprite(TREE,Vector2(1480,y+60),150)
    for plot in plots():
        var id := str(plot["id"])
        var p: Vector2 = plot["p"]
        var hits := count_for(id)
        if id!="B-13" or (hits>0 and hits<7):
            if hits==0:
                _sprite(_north_tex("grave",GRAVES[0]) if id.begins_with("N-") else GRAVES[0],p+Vector2(0,34),72.0)
            elif hits==7:
                _sprite(_north_tex("tomb",TOMB) if id.begins_with("N-") else TOMB,p+Vector2(0,34),94)
                _sprite(FLOWERS,p+Vector2(32,35),23)
            else:
                draw_texture_rect(GRAVES[mini(3, floori(float(hits-1)*4.0/6.0))],Rect2(p-Vector2(46,42),Vector2(92,84)),false)
        if id!="B-13":
            draw_string(ThemeDB.fallback_font,p+Vector2(-25,-47),id,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#e4b875"))
        var order := current()
        if active and not order.is_empty() and str(order["plot"])==id:
            draw_circle(p+Vector2(0,-66),5.0,Color("#f5cb74"))
            draw_line(p+Vector2(0,-60),p+Vector2(0,-48),Color("#f5cb74"),2.0)
            draw_string(ThemeDB.fallback_font,p+Vector2(-40,65),"%d/6 PAZADAS" % mini(hits,6),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#f5cb74"))
    _border_pumpkins(self)
    if elapsed>=0.0 and frames.size()==5:
        var pose := 0 if elapsed<0.16 else (1 if elapsed<0.32 else (2 if elapsed<0.48 else (3 if elapsed<0.65 else (4 if elapsed<0.84 else 0))))
        var foot := origin.lerp(worker,clampf(elapsed/0.16,0.0,1.0))
        _sprite(frames[pose],foot,88.0 if pose!=1 else 108.0)
        if elapsed>=0.46 and elapsed<0.82:
            var t := (elapsed-0.46)/0.36
            for i in range(12):
                var p := position_for(target)+Vector2(float(i-5)*8*t,-sin(t*PI)*35-float(i%3)*5)
                draw_rect(Rect2(p,Vector2(5,5)),Color("#b37d4b"))
