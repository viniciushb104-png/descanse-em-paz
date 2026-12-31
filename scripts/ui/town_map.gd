extends Control
## Atlas consultivo; a posição dos pontos é idêntica à do mundo.
## Não calcula rota, não move o personagem e não concede acesso.
signal close_requested
signal pin_requested(id: String)
const UI=preload("res://scripts/minigames/practice_ui.gd")
const DATA=preload("res://scripts/world/city_landmarks.gd")
const GROUND=preload("res://scripts/world/ground_tiles.gd")
const WALLS=preload("res://scripts/world/boundary_art.gd")
const DISTRICT=preload("res://scripts/world/district_layout.gd")
const EXPANSION=preload("res://scripts/world/expansion_layout.gd")
const GUIDANCE=preload("res://scripts/systems/shift_guidance.gd")
const BOUNDS:=Rect2(0,-1728,3072,4032)
const MATERIALS:=[Color("#4d6251"),Color("#a2999e"),Color("#7d5b50"),Color("#55465f"),Color("#b39e8e"),Color("#917063")]
var chapel_footprint:=Rect2(665,-335,230,135)
var stations: Array[Dictionary]=[]
var position_world:=Vector2.ZERO
var mission_id:=""
var selected_id:=""
var current_room:=""
var region:=0
var map_texture: ImageTexture
var board: Control
var tabs: Array[Button]=[]
var station_grid: GridContainer
var selection_label: Label
var selection_icon: TextureRect
var detail_label: Label
var pin_button: Button
var clear_button: Button
var active_pin: String=""

func setup(entries: Array[Dictionary],player_world: Vector2,objective: String,room: String,pin: String,chapel: Rect2=Rect2(665,-335,230,135))->void:
    active_pin=pin
    chapel_footprint=chapel
    stations=entries.duplicate(true)
    position_world=player_world
    mission_id=objective
    current_room=room
    var preferred:=pin if not DATA.by_id(stations,pin).is_empty() else objective
    var marker:=DATA.by_id(stations,preferred)
    if not marker.is_empty():
        region=int(marker["region"])
        selected_id=str(marker["id"])
    else:
        region=DATA.region_for(position_world)

static func terrain_image(chapel: Rect2=Rect2(665,-335,230,135))->Image:
    var img:=Image.create_empty(GROUND.WIDTH,GROUND.NORTH_ROWS+GROUND.HEIGHT,false,Image.FORMAT_RGBA8)
    for y in range(-GROUND.NORTH_ROWS,GROUND.HEIGHT):
        for x in range(GROUND.WIDTH):
            var material:=GROUND.material_at(Vector2i(x,y))
            img.set_pixel(x,y+GROUND.NORTH_ROWS,MATERIALS[clampi(material,0,MATERIALS.size()-1)])
    for footprint in DISTRICT.BUILDINGS+EXPANSION.BUILDINGS+[Rect2(196,150,418,280),Rect2(1138,168,286,203),chapel]:
        var rect:=Rect2i(Vector2i((footprint.position-BOUNDS.position)/32.0),Vector2i((footprint.size/32.0).ceil()))
        img.fill_rect(rect,Color("#3c2a46"))
    for block in WALLS.BLOCKS:
        var rect:=Rect2i(Vector2i((block.position-BOUNDS.position)/32.0),Vector2i((block.size/32.0).ceil()).max(Vector2i.ONE))
        img.fill_rect(rect,Color("#302a36"))
    return img

func _ready()->void:
    var root:=UI.layout(self)
    root.add_child(UI.label("ATLAS DE SANTA MORTALHA",26,UI.GOLD))
    var body:=HBoxContainer.new()
    body.size_flags_vertical=Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation",16)
    root.add_child(body)
    var left:=VBoxContainer.new()
    left.custom_minimum_size.x=425
    body.add_child(left)
    map_texture=ImageTexture.create_from_image(terrain_image(chapel_footprint))
    board=Control.new()
    board.name="MunicipalMap"
    board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    board.custom_minimum_size=Vector2(420,470)
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.mouse_filter=Control.MOUSE_FILTER_STOP
    left.add_child(board)
    board.draw.connect(_paint)
    board.resized.connect(board.queue_redraw)
    board.gui_input.connect(_map_input)
    left.add_child(UI.label("● Você    ◇ Expediente    ○ Seleção / marca\nMapa esquemático • não indica rota livre.",13,UI.MUTED))
    var right:=VBoxContainer.new()
    right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    right.add_theme_constant_override("separation",6)
    body.add_child(right)
    var tab_row:=HBoxContainer.new()
    right.add_child(tab_row)
    for i in range(DATA.REGIONS.size()):
        var b:=UI.button(DATA.REGIONS[i],16,48)
        tab_row.add_child(b)
        tabs.append(b)
        b.pressed.connect(set_region.bind(i))
    station_grid=GridContainer.new()
    station_grid.columns=2
    station_grid.size_flags_vertical=Control.SIZE_EXPAND_FILL
    station_grid.add_theme_constant_override("h_separation",6)
    station_grid.add_theme_constant_override("v_separation",6)
    right.add_child(station_grid)
    var info:=HBoxContainer.new()
    right.add_child(info)
    selection_icon=UI.picture(DATA.ICONS["lantern"],Vector2(64,64))
    info.add_child(selection_icon)
    var words:=VBoxContainer.new()
    words.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    info.add_child(words)
    selection_label=UI.label("",20,UI.GOLD)
    words.add_child(selection_label)
    detail_label=UI.label("",16,UI.PAPER)
    detail_label.custom_minimum_size.y=62
    words.add_child(detail_label)
    var action:=HBoxContainer.new()
    right.add_child(action)
    pin_button=UI.button("Marcar destino",18,48)
    action.add_child(pin_button)
    pin_button.pressed.connect(_pin)
    clear_button=UI.button("Limpar marca",16,48)
    action.add_child(clear_button)
    clear_button.disabled=active_pin.is_empty()
    clear_button.pressed.connect(func(): pin_requested.emit(""))
    var exit:=UI.button("Fechar atlas · M",16,48)
    action.add_child(exit)
    exit.pressed.connect(func(): close_requested.emit())
    _rebuild()

func map_rect()->Rect2:
    var available:=board.size-Vector2(16,12)
    var factor:=minf(available.x/BOUNDS.size.x,available.y/BOUNDS.size.y)
    var extent:=BOUNDS.size*factor
    return Rect2((board.size-extent)*0.5,extent)

func to_map(p: Vector2)->Vector2:
    var rect:=map_rect()
    return rect.position+(p-BOUNDS.position)/BOUNDS.size*rect.size

func _paint()->void:
    if board.size.x<20 or board.size.y<20: return
    var rect:=map_rect()
    board.draw_rect(Rect2(Vector2.ZERO,board.size),Color("#17121e"))
    board.draw_texture_rect(map_texture,rect,false,Color("#e1ceb0"))
    board.draw_rect(rect.grow(2),UI.GOLD,false,2.0)
    # Apresentação: pontos de entrada no mapa, sem auto-roteamento.
    for item in stations:
        var p:=to_map(item["p"])
        var is_selected: bool=item["id"]==selected_id
        var is_pin: bool=item["id"]==active_pin
        var is_mission: bool=item["id"]==mission_id
        var alpha: float=1.0 if item["region"]==region or is_selected or is_mission else 0.60
        if is_mission:
            board.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-17),p+Vector2(17,0),p+Vector2(0,17),p+Vector2(-17,0)]),Color("#f0ce79"))
        var extent:=26.0 if is_selected else 19.0
        board.draw_texture_rect(DATA.ICONS[item["icon"]],Rect2(p-Vector2.ONE*extent*0.5,Vector2.ONE*extent),false,Color(1,1,1,alpha))
        if is_pin and not is_selected: board.draw_arc(p,14,0,TAU,32,Color("#b3dccc"),2.0,true)
        if is_selected: board.draw_arc(p,17,0,TAU,32,Color("#c3edda"),2.5,true)
    var me:=to_map(position_world.clamp(BOUNDS.position,BOUNDS.end))
    board.draw_circle(me,7,Color("#24303a"))
    board.draw_circle(me,4,Color("#bcffed"))
    board.draw_string(ThemeDB.fallback_font,rect.position+Vector2(8,17),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#fff0d2"))

func _map_input(event: InputEvent)->void:
    var point:=Vector2.INF
    if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: point=event.position
    elif event is InputEventScreenTouch and event.pressed: point=event.position
    if point==Vector2.INF: return
    var best:=24.0
    var found:=""
    for item in stations:
        var distance:=point.distance_to(to_map(item["p"]))
        if distance<best:
            best=distance
            found=str(item["id"])
    if not found.is_empty(): select_station(found)

func set_region(index: int)->void:
    if index<0 or index>=DATA.REGIONS.size(): return
    region=index
    if int(DATA.by_id(stations,selected_id).get("region",-1))!=index:
        selected_id=""
    _rebuild()

func select_station(id: String)->void:
    var item:=DATA.by_id(stations,id)
    if item.is_empty(): return
    region=int(item["region"])
    selected_id=id
    _rebuild()

func _rebuild()->void:
    if not is_instance_valid(board): return
    for i in range(tabs.size()):
        tabs[i].add_theme_stylebox_override("normal",UI.style(Color("#63465a") if i==region else UI.PANEL,UI.GOLD,5))
    for child in station_grid.get_children():
        station_grid.remove_child(child)
        child.queue_free()
    for item in stations:
        if int(item["region"])!=region: continue
        var id:=str(item["id"])
        var b:=UI.button(str(item["name"])+(" ◇" if id==mission_id else ""),16,54)
        b.icon=DATA.ICONS[item["icon"]]
        b.expand_icon=true
        b.add_theme_constant_override("icon_max_width",33)
        b.add_theme_stylebox_override("normal",UI.style(Color("#435d55") if id==selected_id else UI.PANEL,UI.GREEN if id==selected_id else UI.GOLD,5))
        station_grid.add_child(b)
        b.pressed.connect(select_station.bind(id))
    var chosen:=DATA.by_id(stations,selected_id)
    pin_button.disabled=chosen.is_empty()
    if chosen.is_empty():
        selection_icon.texture=DATA.ICONS["lantern"]
        selection_label.text="Escolha um destino"
        detail_label.text="Selecione uma entrada no atlas ou na lista. A marca não substitui a orientação do expediente."
    else:
        selection_icon.texture=DATA.ICONS[chosen["icon"]]
        selection_label.text=str(chosen["name"])
        var cue:=GUIDANCE.direction(Vector2(chosen["p"])-position_world)
        detail_label.text=str(chosen["description"])+"\n"+("Saia do interior para seguir a marca." if not current_room.is_empty() else "Direção aproximada: "+cue+".")
    board.queue_redraw()

func _pin()->void:
    if not DATA.by_id(stations,selected_id).is_empty():
        pin_requested.emit(selected_id)

func _input(event: InputEvent)->void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_M,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        close_requested.emit()
