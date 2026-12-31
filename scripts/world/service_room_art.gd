extends Node2D
## Interiores com arte modular: o mesmo mapa de bases sólidas alimenta
## circulação, desenho e profundidade. Os pontos de interação originais
## permanecem no InteriorCatalog e ficam à frente dos objetos.
const OCCLUSION = preload("res://scripts/world/chapel_occlusion.gd")
const COFFIN_ART = preload("res://scripts/world/chapel_coffin_art.gd")
const URNS = preload("res://scripts/systems/urn_catalog.gd")
const AMALIA := "res://assets/sprites/madame_amalia/"
const CREMATION=preload("res://scripts/systems/cremation_story.gd")
const REFINED := "res://assets/interiors/crematory/refined/"
const EMPORIO_COUNTER=preload("res://assets/interiors/crematory/refined/emporio_counter.png")
const MEMORY_CONSOLE=preload("res://assets/interiors/crematory/refined/memory_console.png")
const RECORD_CABINET=preload("res://assets/interiors/crematory/refined/record_cabinet.png")
const PAPER_LANTERN=preload("res://assets/interiors/crematory/refined/paper_lantern.png")
const SERVICE_REFINED := "res://assets/interiors/service_refined/"
const STAFF_PROFILES={
    "arquimedes":{"side":preload("res://assets/interiors/service_refined/arquimedes_side.png"),"back":preload("res://assets/interiors/service_refined/arquimedes_back.png")},
    "penelope":{"side":preload("res://assets/interiors/service_refined/penelope_side.png"),"back":preload("res://assets/interiors/service_refined/penelope_back.png")},
    "clotilde":{"side":preload("res://assets/interiors/service_refined/clotilde_side.png"),"back":preload("res://assets/interiors/service_refined/clotilde_back.png")},
    "cinerio":{"side":preload("res://assets/interiors/crematory/refined/cinerio_side.png"),"back":preload("res://assets/interiors/crematory/refined/cinerio_back.png")},
    "violeta":{"side":preload("res://assets/interiors/crematory/refined/violeta_side.png"),"back":preload("res://assets/interiors/crematory/refined/violeta_back.png")}
}
const OPEN_DAY = preload("res://scripts/systems/open_day.gd")
const CONFIG := {
    "funeraria":{"folder":"umbra","station":"reception.png","agent":"amalia","agent_path":AMALIA+"front.png","label":"MADAME AMÁLIA","catalog":"office/bookshelf.png","wall_top":0.34},
    "preparo":{"folder":"preparo","station":"lab_counter.png","agent":"clotilde","label":"DONA CLOTILDE","catalog":"office/cabinet.png","wall_top":0.335},
    "fiscalizacao":{"folder":"fiscalizacao","station":"inspection_desk.png","agent":"marcela","label":"MARCELA MEIA-NOITE","catalog":"office/bookshelf.png","wall_top":0.335},
    "fornecedor":{"folder":"emporio","agent":"gervasio","label":"GERVÁSIO","catalog":"office/bookshelf.png","wall_top":0.30},
    "hospital":{"folder":"hospital","station":"reception.png","agent":"penelope","label":"DRA. PENÉLOPE","catalog":"office/bookshelf.png","wall_top":0.34},
    "garagem":{"folder":"garage","station":"workbench.png","agent":"arquimedes","label":"ARQUIMEDES","catalog":"maintenance/toolrack.png","wall_top":0.40},
    "crematorio":{"folder":"crematory","station":"control_desk.png","agent":"cinerio","label":"SEU CINÉRIO","catalog":"office/bookshelf.png","wall_top":0.295},
}
const DIR := "res://assets/interiors/"
const STAFF := "res://assets/sprites/staff/"
const VISITORS := "res://assets/sprites/chapel_npcs/"
const AGENT_FEET := Vector2(294,343)
const CLIENT_FEET := Vector2(818,344)
var room_key: String = ""
var visuals: Array[Dictionary] = []
var textures: Dictionary = {}
var customer_label: Label
var customer_sprite: Sprite2D
var customer_area: Rect2
var violeta_holder: Node2D
var agent_visual: Dictionary = {}
var violeta_visual: Dictionary={}
var urn_visuals: Dictionary={}
var shelf_areas: Dictionary={}
var memory_visual: Dictionary={}
var memory_urn: Sprite2D
var memory_lantern: Sprite2D
var last_urn_stock: Dictionary={}
var last_urn_total: int=-1
var last_memory_key: String="unset"
var agent_pose := "front"
var elapsed := 0.0
var last_foot := Vector2(INF,INF)

static func supports(key: String) -> bool:
    return CONFIG.has(key)

static func architecture_path(key: String) -> String:
    return DIR+str(CONFIG[key]["folder"])+"/architecture.webp" if supports(key) else ""

static func npc_base(feet: Vector2) -> Rect2:
    return Rect2(feet-Vector2(15,8),Vector2(30,13))

static func prop(id: String, path: String, base: Rect2, size: Vector2, caption: String = "") -> Dictionary:
    return {"id":id,"path":path,"base":base,"size":size,"caption":caption,"bottom":base.end.y}

static func props(key: String) -> Array[Dictionary]:
    var result: Array[Dictionary] = []
    if not supports(key):
        return result
    var cfg: Dictionary = CONFIG[key]
    result.append(prop("board",SERVICE_REFINED+"hospital_files.png" if key=="hospital" else DIR+"office/cabinet.png",Rect2(194,177,40,25),Vector2(56,76),"CASOS"))
    result.append(prop("catalog",SERVICE_REFINED+"handoff_tray.png" if key=="hospital" else DIR+str(cfg["catalog"]),Rect2(927,213,87,25),Vector2(114,96),"ORIENTAÇÃO"))
    if key=="fornecedor":
        result.append(prop("station",REFINED+"emporio_counter.png",Rect2(190,275,180,35),Vector2(190,108),"ESTOQUE"))
    else:
        var project_room := OPEN_DAY.PEOPLE.has(key)
        var caption := "PROJETO CULTURAL" if project_room else "RECADOS"
        var station_size := Vector2(200,135) if project_room else Vector2(200,112)
        result.append(prop("station",DIR+str(cfg["folder"])+"/"+str(cfg["station"]),Rect2(390,270,180,48),station_size,caption))
    # Acervo aprovado: bancos na recepção, caixa de ferramentas na garagem,
    # armário de registros no crematório. Só as bases impedem a circulação.
    match key:
        "funeraria":
            result.append(prop("sofa",DIR+"umbra/sofa.png",Rect2(100,440,195,46),Vector2(206,150)))
            result.append(prop("roses",DIR+"chapel/flowers_vase.png",Rect2(923,446,45,24),Vector2(68,91)))
        "preparo":
            result.append(prop("supplies",SERVICE_REFINED+"prep_cupboard.png",Rect2(101,437,46,26),Vector2(65,88),"MATERIAIS"))
            result.append(prop("storage",SERVICE_REFINED+"prep_storage.png",Rect2(910,434,120,38),Vector2(145,110),"ACERVO"))
        "fiscalizacao":
            result.append(prop("archive",DIR+"office/cabinet.png",Rect2(105,430,63,27),Vector2(80,96),"REGISTROS"))
            result.append(prop("waiting",DIR+"umbra/sofa.png",Rect2(820,442,195,46),Vector2(206,150)))
        "hospital":
            for x in [112.0,173.0]:
                result.append(prop("chair_"+str(int(x)),SERVICE_REFINED+"hospital_chair.png",Rect2(x-18,442,36,17),Vector2(50,63)))
        "garagem":
            result.append(prop("tools",SERVICE_REFINED+"garage_toolbox.png",Rect2(96,430,105,30),Vector2(128,94),"FERRAMENTAS"))
            result.append(prop("vehicle",DIR+"garage/parked_hearse.png",Rect2(805,427,218,60),Vector2(245,164),"FROTA"))
        "crematorio":
            result.append(prop("records",REFINED+"record_cabinet.png",Rect2(101,437,46,26),Vector2(65,88),"REGISTROS"))
            result.append(prop("urn_display",DIR+"crematory/urn_display.png",Rect2(830,444,180,44),Vector2(202,178),"MOSTRUÁRIO"))
        "fornecedor":
            result.append(showcase("urn_display",Rect2(380,262,150,34),Vector2(155,163),"COLEÇÃO I",0))
            result.append(showcase("urn_display_2",Rect2(615,262,150,34),Vector2(155,163),"COLEÇÃO II",6))
            var violet := prop("violeta",STAFF+"violeta/front.png",npc_base(Vector2(570,305)),Vector2(79,108),"SRA. VIOLETA")
            violet["bottom"]=305.0
            result.append(violet)
    var agent := prop("agent",str(cfg.get("agent_path",STAFF+str(cfg["agent"])+"/front.png")),npc_base(AGENT_FEET),Vector2(89,104),str(cfg["label"]))
    agent["bottom"]=AGENT_FEET.y
    result.append(agent)
    var visitor := prop("client",VISITORS+"family_front.png",npc_base(CLIENT_FEET),Vector2(74,91),"VISITANTE")
    visitor["bottom"]=CLIENT_FEET.y
    result.append(visitor)
    result.sort_custom(func(a:Dictionary,b:Dictionary) -> bool: return float(a["bottom"])<float(b["bottom"]))
    return result

static func showcase(id: String, base: Rect2, size: Vector2, caption: String, first: int) -> Dictionary:
    var spec := prop(id,DIR+"emporio/urn_cabinet.png",base,size,caption)
    spec["urn_first"]=first
    return spec

static func solid_rects(key: String, violeta_available: bool = false) -> Array[Rect2]:
    var result: Array[Rect2] = []
    for spec in props(key):
        if spec["id"]=="violeta" and not violeta_available:
            continue
        result.append(spec["base"])
    return result

static func visitor_path(profile: String) -> String:
    # A representação física é genérica, não um retrato individual do cliente.
    match profile:
        "sofredor","reservado","estranho": return VISITORS+"guest_woman_front.png"
        "economico","confuso": return VISITORS+"guest_man_front.png"
    return VISITORS+"family_front.png"

func configure(key: String) -> void:
    room_key=key

func _ready() -> void:
    texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    for spec in props(room_key):
        var holder := Node2D.new()
        holder.name=str(spec["id"])
        add_child(holder)
        var image := Sprite2D.new()
        image.name="Sprite"
        holder.add_child(image)
        var area := _fit_sprite(image,spec,str(spec["path"]))
        if spec.has("urn_first"):
            shelf_areas[spec["id"]]=area
            _fill_showcase(holder,area,int(spec["urn_first"]))
        if spec["id"]=="violeta":
            violeta_holder=holder
            holder.visible=false
        var caption := str(spec["caption"])
        if not caption.is_empty():
            var label := Label.new()
            label.name="Caption"
            label.text=caption
            label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
            label.mouse_filter=Control.MOUSE_FILTER_IGNORE
            label.add_theme_font_size_override("font_size",15)
            label.add_theme_color_override("font_color",Color("#eadfd0"))
            label.add_theme_color_override("font_shadow_color",Color("#201624"))
            label.add_theme_constant_override("shadow_offset_x",1)
            label.add_theme_constant_override("shadow_offset_y",2)
            var label_width:=270.0 if spec["id"]=="urn_display" or spec["id"]=="urn_display_2" else 220.0
            label.size=Vector2(label_width,20)
            label.position=Vector2(area.get_center().x-label_width*0.5,area.position.y-21)
            holder.add_child(label)
            if spec["id"]=="client":
                customer_label=label
        if spec["id"]=="client":
            customer_sprite=image
            customer_area=area
        var visual: Dictionary={"holder":holder,"sprite":image,"spec":spec,"area":area}
        visuals.append(visual)
        if spec["id"]=="agent":
            agent_visual=visual
        elif spec["id"]=="violeta":
            violeta_visual=visual
        elif room_key=="crematorio" and spec["id"]=="urn_display":
            memory_visual=visual
            memory_urn=Sprite2D.new()
            memory_urn.name="ReservedUrn"
            holder.add_child(memory_urn)
            memory_urn.hide()
            memory_lantern=Sprite2D.new()
            memory_lantern.name="CelesteLantern"
            memory_lantern.texture=PAPER_LANTERN
            holder.add_child(memory_lantern)
            memory_lantern.hide()
    _update_depth(Vector2(INF,INF))

# Encaixe pela silhueta opaca, sem perder o caminho original da textura.
# As urnas têm margens diferentes dentro da prancha quadrada.
static func place_product(sprite: Sprite2D, texture: Texture2D, slot: Rect2) -> Rect2:
    sprite.texture=texture
    var pixels:=texture.get_image()
    var used:=Rect2(pixels.get_used_rect()) if pixels!=null else Rect2(Vector2.ZERO,texture.get_size())
    if not used.has_area(): used=Rect2(Vector2.ZERO,texture.get_size())
    var factor:=minf(slot.size.x/used.size.x,slot.size.y/used.size.y)
    var extent:=used.size*factor
    var visible_rect:=Rect2(Vector2(slot.get_center().x-extent.x*0.5,slot.end.y-extent.y),extent)
    sprite.scale=Vector2.ONE*factor
    sprite.position=visible_rect.get_center()+(texture.get_size()*0.5-used.get_center())*factor
    return visible_rect

static func shelf_slot(area: Rect2,i: int) -> Rect2:
    var x:=0.26+0.24*float(i%3)
    var bottom:=0.475 if i<3 else 0.815
    var extent:=area.size*Vector2(0.21,0.245)
    return Rect2(area.position+area.size*Vector2(x,bottom)-Vector2(extent.x*0.5,extent.y),extent)

func _fill_showcase(holder: Node2D, area: Rect2, first: int) -> void:
    for i in range(6):
        var id: String=str(URNS.URNS[first+i]["id"])
        var tex:=_texture(URNS.product_art(id))
        if tex==null: continue
        var urn:=Sprite2D.new()
        urn.name="Urn_"+id
        var visible_rect:=place_product(urn,tex,shelf_slot(area,i))
        holder.add_child(urn)
        urn_visuals[id]={"sprite":urn,"rect":visible_rect,"slot":shelf_slot(area,i)}

## Somente apresentação: recebe o estoque e a ordem, não altera o save.
func set_urn_context(raw: Dictionary,total: int,referral: Dictionary) -> void:
    if room_key=="fornecedor":
        if last_urn_total==total and raw==last_urn_stock: return
        last_urn_total=total
        last_urn_stock=raw.duplicate(true)
        var stock:=URNS.normalize(raw,total)
        for id in urn_visuals:
            var sprite: Sprite2D=urn_visuals[id]["sprite"]
            sprite.modulate=Color.WHITE if int(stock.get(id,0))>0 else Color("#8f869c")
        for first in [0,6]:
            var available:=0
            for i in range(first,first+6):
                if int(stock.get(URNS.URNS[i]["id"],0))>0: available+=1
            var path: String="urn_display/Caption" if first==0 else "urn_display_2/Caption"
            var label:=get_node_or_null(path) as Label
            if label!=null: label.text="COLEÇÃO %s · %d/6 EM ESTOQUE"%["I" if first==0 else "II",available]
    elif room_key=="crematorio" and not memory_visual.is_empty():
        var status:=str(referral.get("status",""))
        var id:=str(referral.get("urn",""))
        var reserved:=bool(referral.get("urn_reserved",false)) and status in ["reserved","ready_delivery"] and not URNS.item(id).is_empty()
        var key:=status+":"+id if reserved else "samples"
        if key==last_memory_key: return
        last_memory_key=key
        var spec: Dictionary=memory_visual["spec"]
        var sprite: Sprite2D=memory_visual["sprite"]
        var area:=_fit_sprite(sprite,spec,REFINED+"memory_console.png" if reserved else str(spec["path"]))
        var label: Label=memory_visual["holder"].get_node("Caption")
        label.text=("CE-027 · PRONTA PARA ENTREGA" if status=="ready_delivery" else "CE-027 · URNA RESERVADA") if reserved else "MOSTRUÁRIO · AMOSTRAS"
        label.position=Vector2(area.get_center().x-label.size.x*0.5,area.position.y-21.0)
        memory_visual["area"]=area
        if reserved:
            var tex:=_texture(URNS.product_art(id))
            if tex!=null:
                var urn_slot:=Rect2(area.get_center().x-42.0,area.position.y-61.0,84.0,70.0)
                var urn_rect:=place_product(memory_urn,tex,urn_slot)
                memory_urn.show()
                var lamp_rect:=place_product(memory_lantern,PAPER_LANTERN,Rect2(area.get_center().x+41.0,area.position.y-35.0,32.0,44.0))
                memory_lantern.show()
                memory_visual["area"]=area.merge(urn_rect).merge(lamp_rect)
                label.position.y=memory_visual["area"].position.y-21.0
        else:
            memory_urn.hide()
            memory_lantern.hide()
        last_foot=Vector2(INF,INF)

func set_violeta_available(available: bool) -> void:
    if is_instance_valid(violeta_holder):
        violeta_holder.visible=available

func _texture(path: String) -> Texture2D:
    if not textures.has(path):
        textures[path]=load(path) if ResourceLoader.exists(path,"Texture2D") else null
    return textures[path] as Texture2D

func _fit_sprite(sprite: Sprite2D, spec: Dictionary, path: String) -> Rect2:
    var tex := _texture(path)
    var base: Rect2 = spec["base"]
    var size: Vector2 = spec["size"]
    var bottom: float = float(spec["bottom"])
    var region := Rect2(Vector2(base.get_center().x-size.x*0.5,bottom-size.y),size)
    var fitted := region
    sprite.texture=tex
    if tex!=null:
        fitted=COFFIN_ART.fit(tex,region)
        fitted.position.y=bottom-fitted.size.y
        sprite.scale=fitted.size/tex.get_size()
        sprite.position=fitted.get_center()
    return fitted

func set_customer(name_value: String, profile: String) -> void:
    if not is_instance_valid(customer_sprite) or not is_instance_valid(customer_label):
        return
    customer_label.text=name_value
    for i in range(visuals.size()):
        if visuals[i]["spec"]["id"]!="client":
            continue
        var spec: Dictionary=visuals[i]["spec"]
        customer_area=_fit_sprite(customer_sprite,spec,visitor_path(profile))
        customer_label.position=Vector2(customer_area.get_center().x-110,customer_area.position.y-21)
        visuals[i]["area"]=customer_area
        break
    last_foot=Vector2(INF,INF)

# A Madame conserva todas as seis poses já aprovadas. Os demais agentes
# têm uma oscilação discreta de repouso, com os pés na mesma base sólida.
static func staff_pose(offset: Vector2) -> String:
    if offset.length()>=165.0: return "front"
    if absf(offset.x)>absf(offset.y)*1.2: return "right" if offset.x>0 else "left"
    return "back" if offset.y< -18.0 else "front"

func _orient_staff(visual: Dictionary,id: String,foot: Vector2,anchor: Vector2) -> void:
    if visual.is_empty(): return
    var pose:=staff_pose(foot-anchor)
    if pose==visual.get("pose","front"): return
    var sprite: Sprite2D=visual["sprite"]
    var path:=str(visual["spec"]["path"])
    if pose=="back": path=STAFF_PROFILES[id]["back"].resource_path
    elif pose in ["left","right"]: path=STAFF_PROFILES[id]["side"].resource_path
    sprite.flip_h=pose=="right"
    var area:=_fit_sprite(sprite,visual["spec"],path)
    visual["area"]=area
    visual["pose"]=pose
    var caption: Label=visual["holder"].get_node("Caption")
    caption.position=Vector2(area.get_center().x-caption.size.x*0.5,area.position.y-21)
    last_foot=Vector2(INF,INF)

func _animate_agent(delta: float, foot: Vector2) -> void:
    if agent_visual.is_empty():
        return
    elapsed+=delta
    var sprite: Sprite2D=agent_visual["sprite"]
    var area: Rect2=agent_visual["area"]
    if room_key=="funeraria":
        var pose := "front"
        var offset := foot-AGENT_FEET
        if offset.length()<165.0:
            if absf(offset.x)>absf(offset.y)*1.2:
                pose="right" if offset.x>0.0 else "left"
            elif offset.y< -18.0:
                pose="back"
            elif offset.length()<95.0:
                pose="talk" if fmod(elapsed,0.9)<0.45 else "front"
        if pose=="front" and fmod(elapsed,5.0)>4.65:
            pose="front_blink"
        if pose!=agent_pose:
            var path := AMALIA+pose+".png"
            if _texture(path)==null:
                path=AMALIA+"front.png"
            area=_fit_sprite(sprite,agent_visual["spec"],path)
            agent_visual["area"]=area
            agent_pose=pose
            var label: Label=agent_visual["holder"].get_node("Caption")
            label.position=Vector2(area.get_center().x-110,area.position.y-21)
            last_foot=Vector2(INF,INF)
    elif STAFF_PROFILES.has(str(CONFIG[room_key]["agent"])):
        _orient_staff(agent_visual,str(CONFIG[room_key]["agent"]),foot,AGENT_FEET)
    elif sprite.texture!=null:
        # Pequeno movimento de repouso, não altera a posição dos pés.
        var rise := 1.0 if fmod(elapsed,2.2)>1.1 else 0.0
        sprite.scale.y=(area.size.y+rise)/sprite.texture.get_height()
        sprite.position.y=area.get_center().y-rise*0.5

func set_open_day_step(step: int) -> void:
    if not OPEN_DAY.PEOPLE.has(room_key):
        return
    var label := get_node_or_null("station/Caption") as Label
    if label!=null:
        label.text="PROJETO CULTURAL" if step<OPEN_DAY.COMPLETE else "PROGRAMA PRONTO"

func _process(delta: float) -> void:
    var player := get_parent().get_parent().get_node_or_null("Player") as Node2D
    if player==null:
        return
    var foot := to_local(player.global_position)
    _animate_agent(delta,foot)
    if is_instance_valid(violeta_holder) and violeta_holder.visible:
        _orient_staff(violeta_visual,"violeta",foot,Vector2(570,305))
    if foot!=last_foot:
        _update_depth(foot)
        last_foot=foot

func _update_depth(foot: Vector2) -> void:
    for item in visuals:
        var base: Rect2=item["spec"]["base"]
        var area: Rect2=item["area"]
        var holder: Node2D=item["holder"]
        holder.z_index=18 if OCCLUSION.in_front(area,base.end.y,foot) else 2

func architecture() -> Texture2D:
    return _texture(architecture_path(room_key))
