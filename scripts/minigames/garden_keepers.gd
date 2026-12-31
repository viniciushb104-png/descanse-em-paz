extends "res://scripts/minigames/night_patrol.gd"
## Reutiliza apenas a infraestrutura de campo (mapa, movimento, toque,
## controles, foco e áudio); objetivos, regras, salvamento e arte são próprios.
const GARDEN=preload("res://scripts/systems/garden_maps.gd")
const MOTION=preload("res://scripts/systems/pumpkin_motion.gd")
const FLOWERS=preload("res://assets/props/municipal/flowerbed.png")
const FOUNTAIN=preload("res://assets/props/municipal/fountain.png")
const TOOL_NAMES := ["Vassoura","Regador","Chamado mágico"]
const GARDEN_LESSONS=["Caminhos limpos ajudam na circulação das famílias.","O cuidado com as flores valoriza os espaços de homenagem.","Manter áreas acolhedoras demonstra respeito à memória das pessoas."]
var tool_buttons: Array[Button]=[]
const RANGE := 67.0
var leaves: Array[Vector2]=[]
var beds: Array[Vector2]=[]
var swept: Array[int]=[]
var watered: Array[int]=[]
var creatures: Array[Dictionary]=[]
var fountain:=Vector2.ZERO
var patch:=Vector2.ZERO
var water:=2
var tool:=0
var fx:=0.0
var fx_center:=Vector2.ZERO
var fx_tool:=0
var notice: String=""
var notice_time:=0.0

func setup(saved: Dictionary = {}) -> void:
    level=clampi(int(saved.get("level",0)),0,GARDEN.LEVELS.size()-1)
    _load_level()
    swept=_valid_indices(saved.get("swept",[]),leaves.size())
    watered=_valid_indices(saved.get("watered",[]),beds.size())
    water=clampi(int(saved.get("water",2)),0,2)
    tool=clampi(int(saved.get("tool",0)),0,2)
    for i in _valid_indices(saved.get("returned",[]),creatures.size()):
        creatures[i]["state"]="home"
        creatures[i]["pos"]=_home_pos(i)
    var return_positions: Variant=saved.get("return_positions",{})
    for i in _valid_indices(saved.get("returning",[]),creatures.size()):
        if creatures[i]["state"]=="home": continue
        creatures[i]["state"]="return"
        if return_positions is Dictionary:
            var raw: Variant=return_positions.get(str(i),[])
            if raw is Array and raw.size()==2 and (raw[0] is float or raw[0] is int) and (raw[1] is float or raw[1] is int):
                var p:=Vector2(float(raw[0]),float(raw[1]))
                if p.is_finite() and can_stand(p,9.0): creatures[i]["pos"]=p
    var pos: Variant=saved.get("pos",[])
    if pos is Array and pos.size()==2 and (pos[0] is float or pos[0] is int) and (pos[1] is float or pos[1] is int):
        var p:=Vector2(float(pos[0]),float(pos[1]))
        if p.is_finite() and can_stand(p): position_in_map=p

func _valid_indices(value: Variant,count: int) -> Array[int]:
    var result: Array[int]=[]
    if value is Array:
        for item in value:
            if (item is int or item is float) and int(item)>=0 and int(item)<count and not int(item) in result:
                result.append(int(item))
    return result

func snapshot() -> Dictionary:
    var returned: Array[int]=[]
    var returning: Array[int]=[]
    var return_positions: Dictionary={}
    for i in range(creatures.size()):
        if creatures[i]["state"]=="home": returned.append(i)
        elif creatures[i]["state"]=="return":
            returning.append(i)
            var p: Vector2=creatures[i]["pos"]
            return_positions[str(i)]=[p.x,p.y]
    return {"returning":returning,"return_positions":return_positions,"level":level,"swept":swept.duplicate(),"watered":watered.duplicate(),"returned":returned,"water":water,"tool":tool,"pos":[position_in_map.x,position_in_map.y]}

func _load_level() -> void:
    rows=GARDEN.LEVELS[level]["rows"]
    leaves.clear(); beds.clear(); swept.clear(); watered.clear(); creatures.clear()
    for y in range(rows.size()):
        for x in range(str(rows[y]).length()):
            var symbol:=tile_symbol(Vector2i(x,y))
            var p:=center(Vector2i(x,y))
            match symbol:
                "S": spawn=p
                "E": gate=p
                "W": fountain=p
                "P": patch=p
                "L": leaves.append(p)
                "F": beds.append(p)
                "j","v","m":
                    creatures.append({"kind":symbol,"pos":p,"origin":p,"axis":Vector2.RIGHT if creatures.size()%2==0 else Vector2.DOWN,"sign":1.0,"state":"wild"})
    position_in_map=spawn
    water=2; tool=0; fx=0.0; notice=""; notice_time=0.0
    facing=3; walking=false; walk_time=0.0
    state="ready"
    _clear_input()
    _refresh()

func _ready() -> void:
    var box:=UI.layout(self)
    title_label=UI.label("",24,UI.GOLD)
    box.add_child(title_label)
    mission_label=UI.label("",15)
    box.add_child(mission_label)
    area=HBoxContainer.new()
    area.add_theme_constant_override("separation",10)
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    box.add_child(area)
    board=Control.new()
    board.custom_minimum_size=Vector2(0,405)
    board.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.clip_contents=true
    board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    board.mouse_filter=Control.MOUSE_FILTER_IGNORE
    area.add_child(board)
    board.draw.connect(_paint)
    var side:=VBoxContainer.new()
    side.custom_minimum_size=Vector2(232,0)
    side.add_theme_constant_override("separation",4)
    area.add_child(side)
    phase_label=UI.label("",16,UI.GOLD)
    side.add_child(phase_label)
    powers_label=UI.label("",15,UI.PAPER)
    side.add_child(powers_label)
    var pad:=GridContainer.new()
    pad.columns=3
    pad.add_theme_constant_override("h_separation",4)
    pad.add_theme_constant_override("v_separation",4)
    side.add_child(pad)
    for id in ["","up","","left","down","right"]:
        if id.is_empty():
            var blank:=Control.new()
            blank.custom_minimum_size=Vector2(0,44)
            blank.size_flags_horizontal=Control.SIZE_EXPAND_FILL
            pad.add_child(blank)
            continue
        var b:=UI.button({"up":"▲","left":"◀","down":"▼","right":"▶"}[id],20,44)
        b.focus_mode=Control.FOCUS_NONE
        direction_buttons[id]=b
        pad.add_child(b)
        b.button_down.connect(_hold.bind(id,true))
        b.button_up.connect(_hold.bind(id,false))
    dash_button=UI.button("Trocar ferramenta · Shift",15,44)
    pulse_button=UI.button("Usar · Espaço",16,44)
    action_button=UI.button("Começar",16,44)
    for b in [dash_button,pulse_button,action_button]:
        b.focus_mode=Control.FOCUS_NONE
        side.add_child(b)
    dash_button.hide()
    var tool_row:=HBoxContainer.new()
    tool_row.add_theme_constant_override("separation",4)
    side.add_child(tool_row)
    side.move_child(tool_row,pulse_button.get_index())
    for i in range(3):
        var b:=UI.button(str(i+1),14,44)
        b.icon=ART.TOOLS[i]
        b.expand_icon=true
        b.add_theme_constant_override("icon_max_width",26)
        b.tooltip_text=TOOL_NAMES[i]
        b.focus_mode=Control.FOCUS_NONE
        tool_row.add_child(b)
        tool_buttons.append(b)
        b.pressed.connect(select_tool.bind(i))
    dash_button.pressed.connect(dash)
    pulse_button.pressed.connect(pulse)
    action_button.pressed.connect(action)
    var bottom:=HBoxContainer.new()
    side.add_child(bottom)
    exit_button=UI.button("Guardar e sair",14,44)
    sound_button=UI.button("Som ✓",14,44)
    sound_button.custom_minimum_size.x=76
    for b in [exit_button,sound_button]:
        b.focus_mode=Control.FOCUS_NONE
        bottom.add_child(b)
    exit_button.pressed.connect(save_and_exit)
    sound_button.pressed.connect(toggle_sound)
    side.add_child(UI.label("WASD/setas ou toque no mapa. 1–3: ferramenta.",13,UI.MUTED))
    status=UI.label("",15,UI.GREEN)
    box.add_child(status)
    audio=AudioStreamPlayer.new()
    audio.volume_db=-11.0
    add_child(audio)
    _refresh()

func _input(event: InputEvent) -> void:
    if not ended and event is InputEventKey and event.pressed and not event.echo:
        var k: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
        if k in [KEY_1,KEY_2,KEY_3]:
            select_tool(k-KEY_1)
            get_viewport().set_input_as_handled()
            return
    if not ended and state=="playing" and event is InputEventScreenTouch and event.pressed:
        for i in range(tool_buttons.size()):
            if tool_buttons[i].get_global_rect().has_point(event.position):
                select_tool(i)
                get_viewport().set_input_as_handled()
                return
    super._input(event)

func select_tool(index: int) -> void:
    if state=="playing" and index>=0 and index<TOOL_NAMES.size():
        tool=index
        _refresh()

func dash() -> void:
    if state=="playing":
        select_tool((tool+1)%3)

func _nearest(points: Array[Vector2],done: Array[int]) -> int:
    var best:=-1
    var distance:=RANGE
    for i in range(points.size()):
        var d:=position_in_map.distance_to(points[i])
        if not i in done and d<=distance and has_line(position_in_map,points[i]):
            best=i
            distance=d
    return best

func _home_pos(i: int) -> Vector2:
    return patch+Vector2((i-1)*12.0,0)

func home_count() -> int:
    var n:=0
    for c in creatures:
        if c["state"]=="home": n+=1
    return n

func all_done() -> bool:
    return swept.size()==leaves.size() and watered.size()==beds.size() and home_count()==creatures.size()

func _message(value: String) -> void:
    notice=value
    notice_time=2.5
    _refresh()

## A indicação visual usa a mesma decisão que a interação real.
func current_target() -> Dictionary:
    match tool:
        0:
            var i:=_nearest(leaves,swept)
            if i>=0: return {"kind":"leaf","index":i,"pos":leaves[i],"action":"Varrer"}
        1:
            var i:=_nearest(beds,watered)
            var d:=position_in_map.distance_to(fountain)
            if d<=RANGE and has_line(position_in_map,fountain) and (i<0 or d<position_in_map.distance_to(beds[i])):
                return {"kind":"fountain","pos":fountain,"action":"Encher"}
            if i>=0 and water>0: return {"kind":"bed","index":i,"pos":beds[i],"action":"Regar"}
        2:
            var nearest:=RANGE
            var index:=-1
            for i in range(creatures.size()):
                var c:=creatures[i]
                var p: Vector2=c["pos"]
                var distance:=position_in_map.distance_to(p)
                if c["state"]=="wild" and distance<=nearest and has_line(position_in_map,p):
                    index=i
                    nearest=distance
            if index>=0: return {"kind":"creature","index":index,"pos":creatures[index]["pos"],"action":"Convidar"}
    return {}

func pulse() -> void:
    if state!="playing" or fx>0.0: return
    var target:=current_target()
    if target.is_empty():
        _message(["Aproxime-se de um monte de folhas.","Regador vazio. Volte à fonte azul." if water==0 else "Aproxime-se de flores secas ou da fonte.","Chegue perto de uma abóbora que ainda está passeando."][tool])
        return
    fx_center=target["pos"]
    match target["kind"]:
        "leaf":
            swept.append(target["index"])
            _message("Caminho livre! +1 área varrida.")
        "fountain":
            water=2
            _message("Regador cheio!")
        "bed":
            watered.append(target["index"])
            water-=1
            _message("As flores recuperaram a cor!")
        "creature":
            creatures[target["index"]]["state"]="return"
            _message("Ela aceitou o convite! Voltando pelo jardim.")
    fx=0.38
    fx_tool=tool
    _sfx("pulse" if tool==2 else "lantern")
    checkpointed.emit(snapshot())
    _refresh()

func _creature_tick(c: Dictionary,i: int,dt: float) -> void:
    var p: Vector2=c["pos"]
    if c["state"]=="home": return
    if c["state"]=="return":
        # O mesmo roteamento respeita os túmulos e árvores.
        var dest:=_home_pos(i)
        if p.distance_to(dest)<5.0:
            c["pos"]=dest
            c["state"]="home"
            _sfx("gate")
            checkpointed.emit(snapshot())
            return
        var step:=route_step(p,dest)
        c["pos"]=move_body(p,(step-p).limit_length(155.0*dt),9.0)
        return
    var origin: Vector2=c["origin"]
    var axis: Vector2=c["axis"]
    var speed:=66.0 if c["kind"]=="v" else (56.0 if c["kind"]=="j" else 45.0)
    var motion:=axis*float(c["sign"])*speed*dt
    if p.distance_to(origin)>80.0 and (p-origin).dot(motion)>0.0:
        c["sign"]=-float(c["sign"])
        motion=-motion
    var next:=move_body(p,motion,10.0)
    if next.distance_to(p)<0.1: c["sign"]=-float(c["sign"])
    c["pos"]=next

func tick(dt: float,direction: Vector2) -> void:
    if state!="playing" or ended: return
    dt=clampf(dt,0,0.05)
    fx=maxf(0,fx-dt)
    notice_time=maxf(0,notice_time-dt)
    var d:=direction.normalized()
    if d!=Vector2.ZERO:
        facing=(2 if d.x>0 else 1) if absf(d.x)>absf(d.y) else (0 if d.y>0 else 3)
    var old:=position_in_map
    position_in_map=move_body(position_in_map,d*180.0*dt)
    walking=old.distance_to(position_in_map)>0.1
    walk_time=walk_time+dt if walking else 0.0
    for i in range(creatures.size()): _creature_tick(creatures[i],i,dt)
    if all_done() and position_in_map.distance_to(gate)<23.0:
        state="won"
        _clear_input()
        _sfx("gate")
        checkpointed.emit(snapshot())
    hud_cd=maxf(0,hud_cd-dt)
    if hud_cd<=0 or state=="won":
        hud_cd=0.12
        _refresh()

func action() -> void:
    if ended: return
    match state:
        "ready","paused": state="playing"
        "playing": state="paused"; _clear_input()
        "won":
            if level==GARDEN.LEVELS.size()-1:
                ended=true
                finished.emit(true,100)
                return
            level+=1
            _load_level()
            checkpointed.emit(snapshot())
    _refresh()

func save_and_exit() -> void:
    if ended: return
    if state=="won" and level==GARDEN.LEVELS.size()-1:
        action()
        return
    if state=="won":
        level+=1
        _load_level()
    ended=true
    _clear_input()
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func _refresh() -> void:
    if not is_instance_valid(status): return
    title_label.text="GUARDIÕES DO JARDIM — "+str(GARDEN.LEVELS[level]["title"])
    mission_label.text=GARDEN.LEVELS[level]["intro"]
    phase_label.text="QUADRA %d/%d   •   Folhas %d/%d\nFlores %d/%d   •   Abóboras %d/%d" % [level+1,GARDEN.LEVELS.size(),swept.size(),leaves.size(),watered.size(),beds.size(),home_count(),creatures.size()]
    powers_label.text="Ferramenta: "+TOOL_NAMES[tool]+"\nÁgua: "+("● ".repeat(water)+"○ ".repeat(2-water))
    dash_button.disabled=state!="playing"
    var target:=current_target()
    pulse_button.disabled=state!="playing" or fx>0.0
    pulse_button.text=str(target.get("action","Usar"))+" · Espaço"
    for i in range(tool_buttons.size()):
        tool_buttons[i].disabled=state!="playing"
        tool_buttons[i].add_theme_stylebox_override("normal",UI.style(Color("#514057") if i==tool else UI.PANEL,UI.GOLD if i==tool else UI.MUTED,5))
        tool_buttons[i].modulate=Color.WHITE if i==tool else Color("#a99eaf")
    match state:
        "ready":
            action_button.text="Começar quadra"
            status.text="Sem cronômetro. Cuide dos caminhos e dos canteiros; magia é só fantasia."
        "paused":
            action_button.text="Retomar"
            status.text="Pausado. Seu jardim está esperando."
        "playing":
            action_button.text="Pausar · P"
            status.text="Portão aberto: alcance a saída dourada!" if all_done() else (notice if notice_time>0 else "Vassoura: folhas. Regador: flores/fonte. Chamado mágico: abóboras.")
        "won":
            action_button.text="Concluir jornada" if level==GARDEN.LEVELS.size()-1 else "Próxima quadra"
            status.text="Quadra pronta! "+GARDEN_LESSONS[level]
    board.queue_redraw()

func _paint() -> void:
    if rows.is_empty(): return
    var rect:=map_rect()
    if rect.size.x<=0: return
    board.draw_rect(Rect2(Vector2.ZERO,board.size),Color("#140f20"))
    board.draw_set_transform(rect.position,0,rect.size/MAP_SIZE)
    var objects: Array[Dictionary]=[]
    for y in range(rows.size()):
        for x in range(str(rows[y]).length()):
            var tile:=Vector2i(x,y)
            var p:=center(tile)
            var symbol:=tile_symbol(tile)
            var bounds:=Rect2(Vector2(tile)*CELL,Vector2.ONE*CELL)
            var outer:=x==0 or x==17 or y==0 or y==9
            var tint:=Color("#a7ad90") if (x+y)%3==0 else Color("#97a28d")
            board.draw_texture_rect(STONE if outer else (PATH if symbol in [".","S","E","L"] else GRASS),bounds,false,tint)
            if not outer and symbol in ["#","T"]: objects.append({"kind":symbol,"pos":p})
    for i in range(leaves.size()):
        var p:=leaves[i]
        if i in swept:
            board.draw_circle(p,4.0,Color("#bed99e"))
        else:
            ART.sprite(board,ART.LEAVES,Rect2(p-Vector2(18,16),Vector2(36,30)))
    for i in range(beds.size()):
        var p:=beds[i]
        board.draw_circle(p,20.0,Color("#4b3e3b"))
        board.draw_arc(p,20.0,0,TAU,32,Color("#ded0a8") if i in watered else Color("#b78b66"),2.0,true)
        objects.append({"kind":"flower","pos":p,"wet":i in watered})
    board.draw_circle(patch,22.0,Color("#6e4d38"))
    board.draw_arc(patch,22.0,0,TAU,32,Color("#e6bc83"),2.0,true)
    for i in range(3):
        PUMPKINS.draw_in(board,["classica","sorridente","trio"][i],Rect2(patch+Vector2(-23+i*15,3),Vector2(18,20)))
    objects.append({"kind":"water","pos":fountain})
    ART.gate(board,gate,all_done())
    if all_done(): _glow(gate,46,Color(1,0.78,0.35,0.08))
    for c in creatures: objects.append({"kind":"creature","pos":c["pos"],"data":c})
    objects.append({"kind":"player","pos":position_in_map})
    objects.sort_custom(func(a: Dictionary,b: Dictionary): return Vector2(a["pos"]).y<Vector2(b["pos"]).y)
    for item in objects:
        var p: Vector2=item["pos"]
        match item["kind"]:
            "#": board.draw_texture_rect(GRAVE,Rect2(p-Vector2(21,38),Vector2(42,49)),false,Color("#c1b7c1"))
            "T": board.draw_texture_rect(TREE,Rect2(p-Vector2(32,58),Vector2(64,70)),false,Color("#a8b49c"))
            "water": board.draw_texture_rect(FOUNTAIN,PROPS.fit(FOUNTAIN,Rect2(p-Vector2(22,29),Vector2(44,42))),false)
            "flower":
                ART.sprite(board,FLOWERS if item["wet"] else ART.DRY_BED,Rect2(p-Vector2(21,25),Vector2(42,36)))
            "creature":
                var c: Dictionary=item["data"]
                var id: String={"j":"travessa","v":"asas_do_medo","m":"arcana_roxa"}[c["kind"]]
                var pose: String="feliz" if c["state"]=="home" else ({"j":"salto","v":"voo","m":"magia"}[c["kind"]])
                board.draw_circle(p,12,Color(0.1,0.06,0.1,0.45))
                if c["state"]=="return":
                    board.draw_arc(p,16,0,TAU,28,Color("#d7b3ff"),2,true)
                    if c["kind"]=="v": pose="magia"
                MOTION.draw_at(board,id,p+Vector2(0,4),40,pose,clock+p.x*0.01)
            "player": _paint_player(p)
    var hand:=position_in_map+Vector2(19,-16+sin(clock*8.0)*2.0)
    ART.sprite(board,ART.TOOLS[tool],Rect2(hand-Vector2(10,12),Vector2(24,27)))
    var target:=current_target()
    if state=="playing" and not target.is_empty() and fx<=0.0:
        ART.target(board,target["pos"],clock,Color("#ffe5a0"))
    _paint_touch_target()
    if fx>0:
        var color: Color=[Color("#e7b878"),Color("#9de9f1"),Color("#dab5ff")][fx_tool]
        var r:=lerpf(12,48,1-fx/0.38)
        for i in range(9):
            board.draw_circle(fx_center+Vector2.from_angle(float(i)*TAU/9.0)*r,3.0,Color(color,fx/0.38))
    board.draw_set_transform(Vector2.ZERO)
