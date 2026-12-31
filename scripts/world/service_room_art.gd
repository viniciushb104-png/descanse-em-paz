extends Node2D
## Interiores com arte modular: o mesmo mapa de bases sólidas alimenta
## circulação, desenho e profundidade. Os pontos de interação originais
## permanecem no InteriorCatalog e ficam à frente dos objetos.
const OCCLUSION = preload("res://scripts/world/chapel_occlusion.gd")
const COFFIN_ART = preload("res://scripts/world/chapel_coffin_art.gd")
const URNS = preload("res://scripts/systems/urn_catalog.gd")
const AMALIA := "res://assets/sprites/madame_amalia/"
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
    result.append(prop("board",DIR+"office/cabinet.png",Rect2(194,177,40,25),Vector2(56,76),"CASOS"))
    result.append(prop("catalog",DIR+str(cfg["catalog"]),Rect2(927,213,87,25),Vector2(114,96),"ORIENTAÇÃO"))
    if key=="fornecedor":
        result.append(prop("station",DIR+"office/desk.png",Rect2(190,275,180,35),Vector2(190,108),"ESTOQUE"))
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
            result.append(prop("supplies",DIR+"office/cabinet.png",Rect2(101,437,46,26),Vector2(65,88),"MATERIAIS"))
            result.append(prop("storage",DIR+"maintenance/shelves.png",Rect2(910,434,120,38),Vector2(145,110),"ACERVO"))
        "fiscalizacao":
            result.append(prop("archive",DIR+"office/cabinet.png",Rect2(105,430,63,27),Vector2(80,96),"REGISTROS"))
            result.append(prop("waiting",DIR+"umbra/sofa.png",Rect2(820,442,195,46),Vector2(206,150)))
        "hospital":
            for x in [112.0,173.0]:
                result.append(prop("chair_"+str(int(x)),DIR+"chapel/chair.png",Rect2(x-18,442,36,17),Vector2(50,63)))
        "garagem":
            result.append(prop("tools",DIR+"maintenance/toolrack.png",Rect2(96,430,105,30),Vector2(128,94)))
            result.append(prop("vehicle",DIR+"garage/parked_hearse.png",Rect2(805,427,218,60),Vector2(245,164),"FROTA"))
        "crematorio":
            result.append(prop("records",DIR+"office/cabinet.png",Rect2(101,437,46,26),Vector2(65,88)))
            result.append(showcase("urn_display",Rect2(830,444,180,44),Vector2(202,178),"MOSTRUÁRIO",0))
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
            label.size=Vector2(220,20)
            label.position=Vector2(area.get_center().x-110,area.position.y-21)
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
    _update_depth(Vector2(INF,INF))

# Três modelos por prateleira, usando a mesma textura dos produtos da revista.
# As posições normalizadas acompanham o encaixe do gabinete.
func _fill_showcase(holder: Node2D, area: Rect2, first: int) -> void:
    for i in range(6):
        var id: String = str(URNS.URNS[first+i]["id"])
        var tex := _texture(URNS.product_art(id))
        if tex==null:
            continue
        var urn := Sprite2D.new()
        urn.name="Urn_"+id
        urn.texture=tex
        var x := 0.26+0.24*float(i%3)
        var y := 0.37 if i<3 else 0.70
        var side := minf(area.size.x*0.24,area.size.y*0.28)
        urn.scale=Vector2.ONE*side/tex.get_size().x
        urn.position=area.position+area.size*Vector2(x,y)
        holder.add_child(urn)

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
