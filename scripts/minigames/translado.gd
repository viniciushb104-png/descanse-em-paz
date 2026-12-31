extends Control
## Arcade pseudo-3D: a pista avanca, o jogador controla velocidade e faixa.
signal finished(success: bool, bumps: int)
const ROUTE=preload("res://scripts/systems/translado_route.gd")
const LENGTH := ROUTE.LENGTH
const MAX_SPEED := 180.0
const VIEW := Vector2(960,480)
const HORIZON := 196.0
const PLAYER_WIDTH := 130.0
const PLAYER_Y := 430.0
const DEPTH := 650.0
var distance := 0.0
var speed := 0.0
var lateral := 0.0
var steering := 0.0
var bumps := 0
var ended := false
var held := {}
var touch_keys := {}
var control_buttons := {}
var brake_active := false
var service_mode:=false
var paused:=false
var arriving:=false
var arrival_entry_speed:=0.0
var arrival_aligned:=false
var safe_distance:=0.0
var elapsed_drive:=0.0
var edge_contact:=false
var impact_kind:=""
var pause_panel: Panel
var resume_button: Button
var abort_button: Button
var pause_button: Button
var feedback_label: Label
const CONTROL_ICONS={
    "left":preload("res://assets/hud/translado/refined/left.png"),
    "right":preload("res://assets/hud/translado/refined/right.png"),
    "up":preload("res://assets/hud/translado/refined/accelerator.png"),
    "down":preload("res://assets/hud/translado/refined/brake.png"),
    "caution":preload("res://assets/hud/translado/refined/caution.png"),
    "arrival":preload("res://assets/hud/translado/refined/arrival.png")
}
const HEARSE = preload("res://assets/sprites/hearse_arcade/rear.png")
const TRAFFIC = [preload("res://assets/sprites/traffic/red.png"),preload("res://assets/sprites/traffic/blue.png"),preload("res://assets/sprites/traffic/wagon.png"),preload("res://assets/sprites/traffic/pickup.png"),preload("res://assets/sprites/traffic/van.png"),preload("res://assets/sprites/traffic/taxi.png")]
const ROAD_ASPHALT = preload("res://assets/road/asphalt.webp")
const ROAD_COBBLES = preload("res://assets/road/cobbles.webp")
const ROAD_SHOULDER = preload("res://assets/road/shoulder.webp")
const ROAD_CURB = preload("res://assets/road/curb.webp")
const ROAD_MARKINGS = preload("res://assets/road/markings.webp")
const ROAD_FINISH = preload("res://assets/road/finish.webp")
const ROAD_CURVE = preload("res://assets/road/curve.webp")
const ROAD_CEMETERY = preload("res://assets/road/cemetery.webp")
const PANORAMAS = [
    preload("res://assets/panoramas/translado/bg_bairro.webp"),
    preload("res://assets/panoramas/translado/bg_cidade.webp"),
    preload("res://assets/panoramas/translado/bg_montanhas.webp"),
    preload("res://assets/panoramas/translado/bg_castelo.webp"),
    preload("res://assets/panoramas/translado/bg_floresta.webp"),
    preload("res://assets/panoramas/translado/bg_cemiterio.webp")
]
const REGION_NAMES := ["Bairro gótico","Centro de Santa Mortalha","Montanhas da Névoa","Castelo das Almas","Floresta dos Esquecidos","Jardim do Último Suspiro"]
const REGION_SPAN := LENGTH / 6.0
const PROPS=preload("res://scripts/world/municipal_props.gd")
const PUMPKINS = preload("res://scripts/systems/halloween_pumpkins.gd")
const ROADSIDE_DIR := "res://assets/roadside/"
const ROADSIDE_NAMES := ["lamp","tree","pumpkins","fence","mausoleum","house","vegetation","ghost"]
const ROADSIDE_HD = [
    preload("res://assets/roadside/lamp.webp"),
    preload("res://assets/roadside/tree.webp"),
    preload("res://assets/roadside/pumpkins.webp"),
    preload("res://assets/roadside/fence.webp"),
    preload("res://assets/roadside/mausoleum.webp"),
    preload("res://assets/roadside/house.webp"),
    preload("res://assets/roadside/vegetation.webp"),
    preload("res://assets/roadside/ghost.webp")
]
# Heights measured relative to a hearse at the same distance.
const ROADSIDE_HEIGHTS := [105.0,230.0,45.0,85.0,170.0,240.0,35.0,70.0]
const REGION_DECOR := [[5,0,2,3,6],[0,5,3,2,6],[1,6,0,2],[1,3,0,6],[1,6,7,2],[4,3,2,0,6,7]]
var roadside: Array[Texture2D] = []
var roadside_hd_count := 0
var info: Label
var board: Control
var hit_timer := 0.0
var countdown := 3.0
var obstacles: Array[Dictionary] = []
var flash := 0.0
var fuel := 100.0
const ROUTE_CAR = preload("res://assets/hud/translado/route_car.webp")
const HUD_SPEED = preload("res://assets/hud/translado/speed_base.webp")
const HUD_ROUTE = preload("res://assets/hud/translado/route_base.webp")
const HUD_FUEL = preload("res://assets/hud/translado/fuel_base.webp")
var hud_art: Dictionary = {}

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _load_roadside()
    hud_art = {"route_base":HUD_ROUTE,"speed_base":_clean_speed_dial(),"fuel_base":HUD_FUEL,"route_car":ROUTE_CAR}
    for i in range(1,14):
        obstacles.append({"z":float(i)*205.0+120.0,"lane": [-0.63,0.63,0.0,0.63,-0.63][i%5],"hit":false,"model":(i-1)%TRAFFIC.size()})
    var frame := VBoxContainer.new()
    frame.add_theme_constant_override("separation",5)
    add_child(frame)
    frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    frame.offset_left=12
    frame.offset_right=-12
    frame.offset_top=8
    frame.offset_bottom=-8
    info = Label.new()
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info.add_theme_font_size_override("font_size",19)
    info.add_theme_color_override("font_color",Color("#f5dbaf"))
    frame.add_child(info)
    feedback_label=Label.new()
    feedback_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    feedback_label.add_theme_font_size_override("font_size",17)
    feedback_label.add_theme_color_override("font_color",Color("#dfcce8"))
    frame.add_child(feedback_label)
    board = Control.new()
    board.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    board.clip_contents = true
    board.size_flags_vertical = Control.SIZE_EXPAND_FILL
    board.custom_minimum_size = Vector2(0,200)
    board.mouse_filter = Control.MOUSE_FILTER_IGNORE
    frame.add_child(board)
    board.draw.connect(_paint)
    board.resized.connect(board.queue_redraw)
    var controls := HBoxContainer.new()
    controls.alignment = BoxContainer.ALIGNMENT_CENTER
    controls.add_theme_constant_override("separation",10)
    frame.add_child(controls)
    for pair in [["left","Esquerda"],["right","Direita"],["down","Freio"],["up","Acelerar"]]:
        var b:=_control_button(str(pair[1]),Vector2(148,70),CONTROL_ICONS[str(pair[0])])
        controls.add_child(b)
        var key: String=pair[0]
        control_buttons[key]=b
        b.button_down.connect(_set_held.bind(key,true))
        b.button_up.connect(_set_held.bind(key,false))
    pause_button=_control_button("Pausa",Vector2(112,70))
    controls.add_child(pause_button)
    pause_button.pressed.connect(func(): set_paused(true))
    _build_pause()
    _update_hud()

func _button_style(bg: Color,stroke: Color) -> StyleBoxFlat:
    var box:=StyleBoxFlat.new()
    box.bg_color=bg
    box.border_color=stroke
    box.set_border_width_all(2)
    box.set_corner_radius_all(12)
    box.content_margin_left=10
    box.content_margin_right=10
    box.content_margin_top=6
    box.content_margin_bottom=6
    return box

func _control_button(caption: String,minimum: Vector2,art: Texture2D=null) -> Button:
    var button:=Button.new()
    button.text=caption
    button.focus_mode=Control.FOCUS_NONE
    button.custom_minimum_size=minimum
    button.add_theme_font_size_override("font_size",18)
    button.add_theme_color_override("font_color",Color("#f1e6d4"))
    button.add_theme_stylebox_override("normal",_button_style(Color("#34233e"),Color("#a3825c")))
    button.add_theme_stylebox_override("hover",_button_style(Color("#583b54"),Color("#e2b975")))
    button.add_theme_stylebox_override("pressed",_button_style(Color("#795042"),Color("#ffe0a0")))
    if art!=null:
        button.icon=art
        button.add_theme_constant_override("icon_max_width",38)
    return button

func _build_pause() -> void:
    pause_panel=Panel.new()
    pause_panel.name="PausePanel"
    add_child(pause_panel)
    pause_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    pause_panel.offset_left=-244
    pause_panel.offset_top=-135
    pause_panel.offset_right=244
    pause_panel.offset_bottom=135
    pause_panel.add_theme_stylebox_override("panel",_button_style(Color("#211628"),Color("#d3aa71")))
    var stack:=VBoxContainer.new()
    pause_panel.add_child(stack)
    stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    stack.offset_left=22
    stack.offset_right=-22
    stack.offset_top=17
    stack.offset_bottom=-17
    stack.add_theme_constant_override("separation",12)
    var title:=Label.new()
    title.text="Translado em pausa"
    title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size",24)
    title.add_theme_color_override("font_color",Color("#e8bd81"))
    stack.add_child(title)
    var detail:=Label.new()
    detail.text="A viagem fica paralisada. Retome com calma." + ("\nEncerrar um serviço antes do destino tem o custo já previsto." if service_mode else "\nO treino não altera seu caixa.")
    detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    detail.add_theme_font_size_override("font_size",17)
    detail.size_flags_vertical=Control.SIZE_EXPAND_FILL
    stack.add_child(detail)
    resume_button=_control_button("Retomar viagem",Vector2(240,50))
    abort_button=_control_button("Encerrar viagem",Vector2(240,50))
    stack.add_child(resume_button)
    stack.add_child(abort_button)
    resume_button.pressed.connect(func(): set_paused(false))
    abort_button.pressed.connect(func(): _finish(false))
    pause_panel.hide()

func set_paused(value: bool) -> void:
    if ended or paused==value: return
    paused=value
    held.clear()
    touch_keys.clear()
    brake_active=false
    steering=0.0
    if is_instance_valid(pause_panel): pause_panel.visible=value
    if is_instance_valid(pause_button): pause_button.disabled=value
    for key in control_buttons: control_buttons[key].disabled=value
    _update_hud()
    if is_instance_valid(board): board.queue_redraw()

func _update_hud() -> void:
    if not is_instance_valid(info): return
    info.text="TRANSLADO DO ALÉM  ·  "+("Serviço funerário" if service_mode else "Treino de direção")
    var cue: String
    if paused:
        cue="Viagem pausada"
    elif countdown>0.0:
        cue="Prepare-se: faça uma viagem tranquila, não uma corrida."
    elif arriving:
        cue="Chegada ao jardim: solte o acelerador ou use o freio até parar."
    elif flash>0.0:
        cue="Impacto com "+("veículo" if impact_kind=="traffic" else "a margem")+"! Reduza e retome a faixa."
    elif distance>=ROUTE.ARRIVAL_START:
        cue=ROUTE.instruction(distance)
    elif _traffic_warning():
        cue="Atenção ao veículo adiante — observe a faixa e antecipe a manobra."
    else:
        cue="%s  ·  Ritmo sugerido: %d km/h (jogo)" % [ROUTE.ZONES[ROUTE.zone_index(distance)]["label"],ROUTE.advisable_kmh(distance)]
    feedback_label.text=cue
    feedback_label.modulate=Color("#ffc07a") if not paused and (flash>0.0 or _traffic_warning() or speed*ROUTE.KM_FACTOR>ROUTE.advisable_kmh(distance)+2) else Color.WHITE

func _contact_offset() -> float:
    return (1.0-(PLAYER_Y-HORIZON)/(VIEW.y-HORIZON))*DEPTH

func _traffic_warning() -> bool:
    if arriving: return false
    for obstacle in obstacles:
        var ahead: float=float(obstacle["z"])-distance-_contact_offset()
        if not obstacle["hit"] and ahead>=0.0 and ahead<=205.0 and absf(lateral-float(obstacle["lane"]))<0.35:
            return true
    return false

func report(success: bool) -> Dictionary:
    return {"arrived":success and arriving,"controlled_arrival":success and arriving and arrival_aligned and ROUTE.controlled_entry(arrival_entry_speed,lateral),
        "pace_percent":roundi(clampf(safe_distance/maxf(distance,1.0),0.0,1.0)*100.0),"distance_percent":roundi(clampf(distance/LENGTH,0.0,1.0)*100.0),
        "impacts":bumps,"seconds":roundi(elapsed_drive),"fuel":roundi(fuel)}

func _set_held(key: String, value: bool) -> void:
    if not paused: held[key] = value

func _input(event: InputEvent) -> void:
    if ended: return
    if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
        set_paused(not paused)
        get_viewport().set_input_as_handled()
        return
    if paused: return
    if event is InputEventScreenTouch:
        if not event.pressed:
            if touch_keys.has(event.index):
                touch_keys.erase(event.index)
                get_viewport().set_input_as_handled()
            return
        for key in control_buttons:
            var button: Button=control_buttons[key]
            if button.get_global_rect().has_point(event.position):
                touch_keys[event.index]=key
                get_viewport().set_input_as_handled()
                return
    elif event is InputEventScreenDrag and touch_keys.has(event.index):
        # Levantar o dedo fora do botão, ou deslizá-lo, não prende o pedal.
        var previous_key: String=touch_keys[event.index]
        touch_keys[event.index]=""
        for key in control_buttons:
            if control_buttons[key].get_global_rect().has_point(event.position):
                touch_keys[event.index]=key
                break
        if previous_key!=touch_keys[event.index]: held.erase(previous_key)
        get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
        touch_keys.clear()
        held.clear()
        if is_instance_valid(pause_panel) and not ended: set_paused(true)

func _held(key: String, a: int, b: int) -> bool:
    return touch_keys.values().has(key) or bool(held.get(key,false)) or Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)

func _curve(z: float) -> float:
    return sin(z/290.0)*0.65 + sin(z/610.0)*0.35

func _physics_process(delta: float) -> void:
    if ended or paused: return
    if countdown>0.0:
        countdown=maxf(0.0,countdown-delta)
        _update_hud()
        board.queue_redraw()
        return
    elapsed_drive+=delta
    var turn:=float(_held("right",KEY_D,KEY_RIGHT))-float(_held("left",KEY_A,KEY_LEFT))
    var accel:=_held("up",KEY_W,KEY_UP)
    var brake:=_held("down",KEY_S,KEY_DOWN) or Input.is_physical_key_pressed(KEY_SPACE)
    brake_active=brake
    for key in control_buttons:
        var on: bool=bool(held.get(key,false)) or touch_keys.values().has(key)
        if key=="up": on=accel
        elif key=="down": on=brake
        elif key=="left": on=turn<0.0
        elif key=="right": on=turn>0.0
        control_buttons[key].self_modulate=Color("#ffd798") if on else Color.WHITE
    hit_timer=maxf(0.0,hit_timer-delta)
    flash=maxf(0.0,flash-delta)
    if arriving:
        # Congela posição na meta, mas a parada exige soltar o pedal ou frear.
        steering=move_toward(steering,0.0,delta*9.0)
        speed=move_toward(speed,0.0,delta*(260.0 if brake else (0.0 if accel else 38.0)))
        if speed<=ROUTE.PARK_SPEED:
            speed=0.0
            _finish(true)
            return
        _update_hud()
        board.queue_redraw()
        return
    steering=move_toward(steering,turn,delta*9.0)
    speed=move_toward(speed,0.0 if brake else (MAX_SPEED if accel else 0.0),delta*(260.0 if brake else (115.0 if accel else 38.0)))
    var ratio:=speed/MAX_SPEED
    var previous_lane:=lateral
    lateral+=(steering*1.65-_curve(distance)*ratio*0.29)*delta*ratio
    if absf(lateral)>1.0:
        speed=minf(speed,70.0)
        lateral=clampf(lateral,-1.12,1.12)
        if not edge_contact and absf(lateral)>1.07:
            edge_contact=true
            _impact("edge")
    elif absf(lateral)<0.88:
        edge_contact=false
    var previous:=distance
    distance=minf(LENGTH,distance+speed*delta)
    var traveled:=distance-previous
    fuel=maxf(0.0,fuel-traveled/LENGTH*65.0*(1.0+0.25*ratio))
    var contact_offset:=_contact_offset()
    for obstacle in obstacles:
        var z: float=obstacle["z"]
        if not obstacle["hit"] and previous+contact_offset<=z and distance+contact_offset>=z:
            obstacle["hit"]=true
            var fraction:=clampf((z-contact_offset-previous)/maxf(traveled,0.0001),0.0,1.0)
            if absf(lerpf(previous_lane,lateral,fraction)-float(obstacle["lane"]))<0.32:
                _impact("traffic")
    # Mede distância em ritmo adequado. Parar não aumenta a nota.
    if hit_timer<=0.0 and ROUTE.safe_pace(speed,lateral,(distance+previous)*0.5): safe_distance+=traveled
    if distance>=LENGTH:
        arriving=true
        arrival_entry_speed=speed
        arrival_aligned=absf(lateral)<=0.82
    _update_hud()
    board.queue_redraw()

func _impact(kind: String="traffic") -> void:
    bumps+=1
    speed*=0.5
    hit_timer=1.15
    flash=0.48
    impact_kind=kind

func _road_point(t: float, lane: float) -> Vector2:
    var half_width := lerpf(28.0,445.0,t)
    var z := distance+(1.0-t)*DEPTH
    var bend := (_curve(z)-_curve(distance))*145.0*(1.0-t)
    return Vector2(480.0+bend+lane*half_width,HORIZON+t*(480.0-HORIZON))

func _quad(a: Vector2,b: Vector2,c: Vector2,d: Vector2,color: Color) -> void:
    board.draw_colored_polygon(PackedVector2Array([a,b,c,d]),color)

func _paint() -> void:
    var k := minf(board.size.x/VIEW.x,board.size.y/VIEW.y)
    if k<=0.0:
        return
    board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    board.draw_set_transform((board.size-VIEW*k)/2.0,0.0,Vector2.ONE*k)
    board.draw_rect(Rect2(Vector2.ZERO,VIEW),Color("#251d40"))
    _paint_panorama()
    _paint_road()
    _paint_finish()
    _paint_signs()
    _paint_roadside()
    var player_drawn := false
    for i in range(obstacles.size()-1,-1,-1):
        var obstacle: Dictionary = obstacles[i]
        var ahead := float(obstacle["z"])-distance
        if ahead<0.0 or ahead>DEPTH:
            continue
        var t := 1.0-ahead/DEPTH
        var p := _road_point(t,float(obstacle["lane"]))
        if not player_drawn and p.y > PLAYER_Y:
            _player_car(Vector2(480.0+lateral*365.0,PLAYER_Y))
            player_drawn = true
        _traffic(p, t,int(obstacle["model"]))
    if not player_drawn:
        _player_car(Vector2(480.0+lateral*365.0,PLAYER_Y))
    _paint_hud()
    if arriving and not paused:
        _hud_panel(Rect2(245,215,470,58))
        board.draw_texture_rect(CONTROL_ICONS["arrival"],PROPS.fit(CONTROL_ICONS["arrival"],Rect2(260,222,45,45)),false)
        _hud_text(Vector2(317,249),"PARE PARA CONCLUIR A VIAGEM",19,Color("#f5dca6"))
    elif countdown>0.0:
        board.draw_string(ThemeDB.fallback_font,Vector2(450,260),str(ceili(countdown)),HORIZONTAL_ALIGNMENT_LEFT,-1,70,Color("#f6cf84"))
    elif speed<1.0 and distance<1.0:
        board.draw_string(ThemeDB.fallback_font,Vector2(300,245),"Acelere para partir",HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("#ffffff"))
    if flash>0.0:
        board.draw_rect(Rect2(0,0,960,480),Color(0.9,0.4,0.17,flash*0.22))
    if paused: board.draw_rect(Rect2(Vector2.ZERO,VIEW),Color("#1b122d83"))
    board.draw_set_transform(Vector2.ZERO)

# Cada arte é um panorama completo. O deslocamento nas curvas é limitado
# à margem lateral da textura; não há repetição visível ou lua duplicada.
func _hud_panel(r: Rect2) -> void:
    board.draw_rect(r,Color("#bb9863"))
    board.draw_rect(r.grow(-2.0),Color("#594064"))
    board.draw_rect(r.grow(-5.0),Color("#21132e"))
    for x in [r.position.x+7.0,r.end.x-7.0]:
        board.draw_circle(Vector2(x,r.position.y+7.0),3.0,Color("#e7bd72"))
        board.draw_circle(Vector2(x,r.end.y-7.0),3.0,Color("#e7bd72"))

func _hud_text(pos: Vector2, value: String, size: int, tint: Color = Color("#f5d39b")) -> void:
    board.draw_string(ThemeDB.fallback_font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

func _paint_hud() -> void:
    var progress := clampf(distance/LENGTH,0.0,1.0)
    var kmh := speed*0.68
    if hud_art.has("route_base") and hud_art.has("speed_base") and hud_art.has("fuel_base"):
        _paint_art_hud(progress,kmh)
        return
    _hud_panel(Rect2(8,8,178,104))
    _hud_panel(Rect2(194,8,572,104))
    _hud_panel(Rect2(774,8,178,104))
    var center := Vector2(55,68)
    board.draw_arc(center,32.0,deg_to_rad(140),deg_to_rad(400),32,Color("#96729e"),5.0,true)
    for i in range(11):
        var angle := deg_to_rad(140.0+26.0*i)
        var direction := Vector2(cos(angle),sin(angle))
        board.draw_line(center+direction*25.0,center+direction*31.0,Color("#e6c18a"),2.0)
    var angle := deg_to_rad(140.0+260.0*clampf(kmh/200.0,0.0,1.0))
    board.draw_line(center,center+Vector2(cos(angle),sin(angle))*25.0,Color("#ff674b"),3.0,true)
    board.draw_circle(center,4.0,Color("#edc87d"))
    _hud_text(Vector2(96,42),"%03d" % int(kmh),28)
    _hud_text(Vector2(100,62),"km/h",15)
    _hud_text(Vector2(20,100),"Impactos: %d" % bumps,17,Color("#ff7565") if flash>0.0 else Color("#f5d39b"))
    _hud_text(Vector2(207,29),REGION_NAMES[_panorama_index(distance)],18)
    _hud_text(Vector2(674,29),"%d%%" % int(progress*100.0),21)
    var start := 236.0
    var span := 484.0
    board.draw_rect(Rect2(start,59,span,10),Color("#4e345e"))
    board.draw_rect(Rect2(start,59,span*progress,10),Color("#e1ab4e"))
    for i in range(7):
        var x := start+span*float(i)/6.0
        board.draw_line(Vector2(x,70),Vector2(x,76),Color("#ad8eaf"),2.0)
    var car_x := start+span*progress
    var bounce := sin(distance*0.3)*1.5 if speed>1.0 else 0.0
    board.draw_texture_rect(ROUTE_CAR,Rect2(car_x-20,37+bounce,40,20),false)
    if brake_active:
        board.draw_circle(Vector2(car_x-17,49+bounce),3,Color("#ff5745"))
    _hud_text(Vector2(205,94),"Hospital",14)
    var arrival := progress>=0.9
    _hud_text(Vector2(555,94),"Cemiterio" if not arrival else "CHEGANDO!",18,Color("#9fe5a9") if arrival else Color("#f5d39b"))
    _hud_text(Vector2(786,31),"COMBUSTIVEL",18)
    for i in range(8):
        var segment := Rect2(786+i*19,42,16,26)
        board.draw_rect(segment,Color("#4b3456"))
        var portion := clampf(fuel/100.0*8.0-float(i),0.0,1.0)
        board.draw_rect(Rect2(segment.position,Vector2(segment.size.x,segment.size.y*portion)),Color("#dc5145") if fuel<=20.0 else Color("#e8af45"))
    _hud_text(Vector2(786,93),"%d%%" % int(fuel),20)

# Remove the baked red needle from the approved dial using the opposite dial
# background only inside the narrow needle footprint. Keep the central jewel.
func _clean_speed_dial() -> Texture2D:
    var image := HUD_SPEED.get_image()
    if image.is_compressed():
        image.decompress()
    var original := image.duplicate() as Image
    var center := Vector2(246.0,322.0)
    var tip := Vector2(309.0,191.0)
    for y in range(187,309):
        for x in range(244,319):
            var point := Vector2(x,y)
            var nearest := Geometry2D.get_closest_point_to_segment(point,center,tip)
            if point.distance_to(nearest)<10.0 and point.distance_to(center)>20.0:
                var pixel := original.get_pixel(x,y)
                if pixel.r>pixel.b*1.20 or point.distance_to(nearest)<5.0:
                    image.set_pixel(x,y,original.get_pixel(492-x,y))
    return ImageTexture.create_from_image(image)

func _paint_art_hud(progress: float, kmh: float) -> void:
    var dial := Rect2(5,-2,120,120)
    board.draw_texture_rect(hud_art["speed_base"],dial,false)
    var pivot := dial.position+Vector2(0.492,0.644)*dial.size
    var angle := deg_to_rad(165.0+210.0*clampf(kmh/200.0,0.0,1.0))
    board.draw_line(pivot,pivot+Vector2(cos(angle),sin(angle))*39.0,Color("#ff734d"),2.5,true)
    board.draw_circle(pivot,3.0,Color("#d9a94c"))
    board.draw_rect(Rect2(125,24,130,55),Color("#24162e"))
    _hud_text(Vector2(131,48),"%03d km/h" % int(kmh),21)
    _hud_text(Vector2(131,70),"Impactos: %d" % bumps,15,Color("#ff7565") if flash>0.0 else Color("#f5d39b"))
    var route := Rect2(263,1,432,144.18)
    board.draw_texture_rect(hud_art["route_base"],route,false)
    var start := route.position.x+route.size.x*182.0/800.0
    var span := route.size.x*437.0/800.0
    var y := route.position.y+route.size.y*158.0/267.0
    board.draw_rect(Rect2(start,y,span*progress,route.size.y*17.0/267.0),Color("#e9aa43"))
    var car_x := start+span*progress
    var bounce := sin(distance*0.3)*1.4 if speed>1.0 else 0.0
    var car: Texture2D = ROUTE_CAR
    var car_h := 40.0*float(car.get_height())/float(car.get_width())
    board.draw_texture_rect(car,Rect2(car_x-20,y-car_h+5+bounce,40,car_h),false)
    if brake_active:
        board.draw_circle(Vector2(car_x-17,y-5+bounce),2.5,Color("#ff5745"))
    _hud_text(Vector2(278,158),REGION_NAMES[_panorama_index(distance)],15)
    _hud_text(Vector2(630,158),"%d%%" % int(progress*100.0),18)
    if progress>=0.9:
        var glow := 0.65+0.35*sin(Time.get_ticks_msec()*0.005)
        board.draw_circle(Vector2(631,83),22,Color(0.6,1.0,0.65,glow*0.18))
        _hud_text(Vector2(528,20),"CHEGANDO!",15,Color("#a0e5ad"))
    var tank := Rect2(711,5,244,146.4)
    board.draw_texture_rect(hud_art["fuel_base"],tank,false)
    for i in range(8):
        var portion := clampf(fuel/100.0*8.0-float(i),0.0,1.0)
        var x := tank.position.x+tank.size.x*(137.0+40.0*i)/500.0
        var fy := tank.position.y+tank.size.y*177.0/300.0
        var w := tank.size.x*36.0/500.0
        var height := tank.size.y*37.0/300.0
        board.draw_rect(Rect2(x,fy,w*portion,height),Color("#dc5145") if fuel<=20.0 else Color("#e8af45"))
    _hud_text(Vector2(822,160),"%d%%" % int(fuel),18)
    var cautious:=speed*ROUTE.KM_FACTOR>float(ROUTE.advisable_kmh(distance))+2.0 or _traffic_warning()
    var strip:=Rect2(260,168,440,25)
    board.draw_rect(strip,Color("#24162ee8"))
    var icon: Texture2D=CONTROL_ICONS["arrival" if distance>=ROUTE.ARRIVAL_START else "caution"]
    board.draw_texture_rect(icon,PROPS.fit(icon,Rect2(265,168,25,25)),false)
    _hud_text(Vector2(296,186),"Ritmo sugerido: %d km/h" % ROUTE.advisable_kmh(distance),16,Color("#ffb16a") if cautious else Color("#f1d9af"))
    _hud_text(Vector2(514,186),"Ritmo cuidadoso: %d%%" % roundi(clampf(safe_distance/maxf(distance,1.0),0.0,1.0)*100.0) if distance>=30.0 else "Ritmo cuidadoso: —",14,Color("#e1d4e8"))


func _panorama_index(z: float) -> int:
    return clampi(floori(z/REGION_SPAN),0,PANORAMAS.size()-1)

func _panorama_blend(z: float) -> float:
    var index := _panorama_index(z)
    if index >= PANORAMAS.size()-1:
        return 0.0
    return smoothstep(0.78,1.0,clampf(z/REGION_SPAN-float(index),0.0,1.0))

func _paint_panorama() -> void:
    var index := _panorama_index(distance)
    var blend := _panorama_blend(distance)
    var drift := clampf(-_curve(distance)*35.0-lateral*14.0,-55.0,55.0)
    var area := Rect2(0.0,0.0,VIEW.x,HORIZON)
    _draw_panorama_region(PANORAMAS[index],area,drift,1.0)
    if blend>0.0 and index+1<PANORAMAS.size():
        _draw_panorama_region(PANORAMAS[index+1],area,drift,blend)

func _draw_panorama_region(tex: Texture2D, area: Rect2, drift: float, alpha: float) -> void:
    # Preserve the aspect ratio; crop vertically rather than squash buildings.
    var scale_factor := (area.size.x+120.0)/float(tex.get_width())
    var source_size := area.size/scale_factor
    var source_x := (float(tex.get_width())-source_size.x)/2.0-drift/scale_factor
    var source_y := (float(tex.get_height())-source_size.y)*0.62
    board.draw_texture_rect_region(tex,area,Rect2(Vector2(source_x,source_y),source_size),Color(1.0,1.0,1.0,alpha))

# UVs advance in world coordinates, not in screen coordinates.
func _road_strip(a: float,b: float,left: float,right: float,tex: Texture2D,tiles: float,period: float,tint: Color = Color.WHITE) -> void:
    var va := (distance+(1.0-a)*DEPTH)/period
    var vb := (distance+(1.0-b)*DEPTH)/period
    var points := PackedVector2Array([_road_point(a,left),_road_point(a,right),_road_point(b,right),_road_point(b,left)])
    var uv := PackedVector2Array([Vector2(0,va),Vector2(tiles,va),Vector2(tiles,vb),Vector2(0,vb)])
    board.draw_polygon(points,PackedColorArray([tint,tint,tint,tint]),uv,tex)

func _surface_at(z: float) -> Texture2D:
    var region := _panorama_index(z)
    return ROAD_COBBLES if region in [1,5] else ROAD_ASPHALT

func _paint_road() -> void:
    for i in range(64):
        var a := float(i)/64.0
        var b := float(i+1)/64.0
        var z := distance+(1.0-(a+b)*0.5)*DEPTH
        var p := _road_point(a,0.0)
        var q := _road_point(b,0.0)
        var light := lerpf(0.58,1.0,a)
        var tint := Color(light,light,light,1.0)
        board.draw_rect(Rect2(0,p.y,VIEW.x,q.y-p.y+1),Color("#3a4237"))
        _road_strip(a,b,-5.0,5.0,ROAD_SHOULDER,22.0,72.0,tint)
        if _panorama_index(z) in [0,1,5]:
            _road_strip(a,b,-1.19,-1.0,ROAD_CURB,1.0,100.0,tint)
            _road_strip(a,b,1.0,1.19,ROAD_CURB,1.0,100.0,tint)
        _road_strip(a,b,-1.0,1.0,_surface_at(z),6.0,65.0,tint)
        if int(z/24.0)%2==0:
            for lane in [-0.33,0.33]:
                _quad(_road_point(a,lane-0.012),_road_point(a,lane+0.012),_road_point(b,lane+0.012),_road_point(b,lane-0.012),Color("#c5b692"))
                _road_strip(a,b,lane-0.012,lane+0.012,ROAD_MARKINGS,1.0,48.0)

func _paint_finish() -> void:
    var ahead := LENGTH+_contact_offset()-distance
    if ahead<0.0 or ahead>DEPTH:
        return
    var t := 1.0-ahead/DEPTH
    var p := _road_point(t,0.0)
    var w := (_road_point(t,1.0)-_road_point(t,-1.0)).length()
    var height := maxf(3.0,32.0*t)
    board.draw_texture_rect(ROAD_FINISH,Rect2(p.x-w/2,p.y-height/2,w,height),false)
    board.draw_string(ThemeDB.fallback_font,p+Vector2(-36,-height-5),"CHEGADA",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#e8ffdd"))

func _paint_signs() -> void:
    for z in [180.0,620.0,1100.0,1650.0,2200.0,2720.0]:
        var ahead := float(z)-distance
        if ahead<0.0 or ahead>DEPTH:
            continue
        var t := 1.0-ahead/DEPTH
        var p := _road_point(t,1.32)
        var tex: Texture2D = ROAD_CEMETERY if z==2720.0 else ROAD_CURVE
        var h := lerpf(5.0,132.0,t)
        var w := h*float(tex.get_width())/float(tex.get_height())
        board.draw_texture_rect(tex,Rect2(p.x-w/2,p.y-h,w,h),false,Color.WHITE,false)
        # Direction sign retains its original readable orientation.

func _load_roadside() -> void:
    roadside.clear()
    for tex in ROADSIDE_HD:
        roadside.append(tex)
    roadside_hd_count = roadside.size()

func _roadside_kind(z: float, slot: int, side: int) -> int:
    var options: Array = REGION_DECOR[_panorama_index(z)]
    return int(options[posmod(slot*3+side*7,options.size())])

func _roadside_texture(kind: int, slot: int, side: int) -> Texture2D:
    # Mantém o trio aprovado anterior em uma parte das passagens;
    # alterna com o pacote novo em posições estáveis no mundo.
    if kind==2 and posmod(slot+side,4)!=0:
        return PUMPKINS.texture(PUMPKINS.roadside_id(slot,side))
    return roadside[kind]

func _paint_roadside() -> void:
    if roadside.size()!=ROADSIDE_NAMES.size():
        return
    var base_slot := floori(distance/100.0)
    # Farthest first. Objects stay fixed in world coordinates.
    for i in range(7,0,-1):
        var slot := base_slot+i
        var z := float(slot)*100.0
        var ahead := z-distance
        if ahead<0.0 or ahead>DEPTH:
            continue
        var t := 1.0-ahead/DEPTH
        var perspective := lerpf(0.045,1.0,t)
        for side in [-1,1]:
            var kind := _roadside_kind(z,slot,side)
            var tex: Texture2D = _roadside_texture(kind,slot,side)
            var h: float = ROADSIDE_HEIGHTS[kind]*perspective
            var w := h*float(tex.get_width())/maxf(1.0,float(tex.get_height()))
            # Anchor the inner edge outside the roadway, including broad houses.
            var edge := _road_point(t,float(side)*(1.4 if kind in [4,5] else 1.24))
            var x := edge.x if side>0 else edge.x-w
            var y := edge.y
            if kind==7:
                y -= (20.0+sin(distance*0.035+float(slot))*7.0)*perspective
            if kind!=7:
                board.draw_rect(Rect2(x+w*0.1,y-2.0*perspective,w*0.8,5.0*perspective),Color(0,0,0,0.25))
            board.draw_texture_rect(tex,Rect2(x,y-h,w,h),false)

func _traffic_width(t: float, model: int) -> float:
    var player_depth := (PLAYER_Y-HORIZON)/(VIEW.y-HORIZON)
    var perspective := lerpf(28.0,445.0,clampf(t,0.0,1.0))/lerpf(28.0,445.0,player_depth)
    var relative_width: float = [0.88,0.98,1.04,1.10,1.13,0.98][model]
    return PLAYER_WIDTH*relative_width*perspective

func _traffic(p: Vector2,t: float,model: int) -> void:
    var tex: Texture2D = TRAFFIC[model]
    var w := _traffic_width(t,model)
    var h := w*float(tex.get_height())/float(tex.get_width())
    board.draw_rect(Rect2(p.x-w*0.4,p.y-2*t,w*0.8,5*t),Color(0,0,0,0.28))
    board.draw_texture_rect(tex,Rect2(p.x-w/2,p.y-h,w,h),false)

func _player_car(p: Vector2) -> void:
    var x := p.x+steering*5.0
    var bounce := 0.0 if arriving else sin(distance*0.18)*1.5*speed/MAX_SPEED
    var y := p.y+bounce
    var lean := steering*5.0
    board.draw_rect(Rect2(x-65,y-5,130,9),Color(0,0,0,0.35))
    board.draw_texture_rect(HEARSE,Rect2(x-65+lean,y-124,130,130),false)
    if brake_active:
        board.draw_circle(Vector2(x-49+lean,y-41),9,Color(1.0,0.12,0.05,0.28))
        board.draw_circle(Vector2(x+49+lean,y-41),9,Color(1.0,0.12,0.05,0.28))

func _finish(success: bool) -> void:
    if ended:
        return
    ended = true
    finished.emit(success,bumps)
    queue_free()
