extends Control
## Fantasia de ação: ninguém é ferido. O susto faz perder coragem.
signal finished(success: bool, score: int)
signal checkpointed(data: Dictionary)

const DATA = preload("res://scripts/systems/patrol_maps.gd")
const ART=preload("res://scripts/minigames/adventure_art.gd")
const PATROL_LESSONS=["Iluminação e acessos conservados ajudam na circulação de visitantes.","A rotina de inspeção permite registrar necessidades de manutenção.","Planejar percursos e comunicar riscos ajuda a proteger a equipe."]
const UI = preload("res://scripts/minigames/practice_ui.gd")
const PLAYER = preload("res://assets/art/characters.png")
const GRASS = preload("res://assets/ground/grass.png")
const STONE = preload("res://assets/ground/stone.png")
const PATH = preload("res://assets/ground/paving.png")
const TREE = preload("res://assets/trees/Arvore_01.png")
const GRAVE = preload("res://assets/props/tumulos/Tumulo_01.png")
const PROPS=preload("res://scripts/world/municipal_props.gd")
const LAMP = preload("res://assets/props/municipal/lantern.png")
const SOUNDS := {
    "dash":preload("res://assets/audio/sfx/patrol/dash.wav"),
    "pulse":preload("res://assets/audio/sfx/patrol/pulse.wav"),
    "lantern":preload("res://assets/audio/sfx/patrol/lantern.wav"),
    "fright":preload("res://assets/audio/sfx/patrol/fright.wav"),
    "gate":preload("res://assets/audio/sfx/patrol/gate.wav")
}
const PUMPKINS = preload("res://scripts/systems/halloween_pumpkins.gd")
const CELL := 48.0
const MAP_SIZE := Vector2(864,480)
const PULSE_RANGE := 110.0
const LIGHT_RANGE := 75.0
const SAFE_RANGE := 35.0
const MOVE_SPEED := 174.0
const DASH_SPEED := 445.0
const DIRS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const FRAMES := [
    [Rect2(3,3,52,85),Rect2(115,3,52,85),Rect2(171,3,52,85)],
    [Rect2(227,3,52,85),Rect2(339,3,52,85),Rect2(395,3,52,85)],
    [Rect2(451,3,52,85),Rect2(563,3,52,85),Rect2(619,3,52,85)],
    [Rect2(675,3,52,85),Rect2(787,3,52,85),Rect2(843,3,52,85)]
]
var level := 0
var total_hits := 0
var phase_hits := 0
var hp := 3
var rows: Array = []
var lanterns: Array[Vector2] = []
var lit: Array[int] = []
var shadows: Array[Dictionary] = []
var position_in_map := Vector2.ZERO
var spawn := Vector2.ZERO
var gate := Vector2.ZERO
var state := "ready"
var ended := false
var facing := 3
var walk_time := 0.0
var walking := false
var clock := 0.0
var pulse_cd := 0.0
var pulse_fx := 0.0
var pulse_origin := Vector2.ZERO
var dash_cd := 0.0
var dash_time := 0.0
var invulnerable := 0.0
var dash_direction := Vector2.UP
var last_direction := Vector2.UP
var trail: Array[Vector2] = []
var keys: Dictionary = {}
var held: Dictionary = {}
var touches: Dictionary = {}
var board_touch := -1
var touch_target := Vector2.ZERO
var touch_route_cell:=Vector2i(-1,-1)
var touch_route_goal:=Vector2i(-1,-1)
var touch_waypoint:=Vector2.ZERO
var board: Control
var area: HBoxContainer
var status: Label
var title_label: Label
var mission_label: Label
var phase_label: Label
var powers_label: Label
var action_button: Button
var dash_button: Button
var pulse_button: Button
var exit_button: Button
var sound_button: Button
var audio: AudioStreamPlayer
var sound_enabled := true
var hud_cd := 0.0
var direction_buttons: Dictionary = {}

func setup(saved: Dictionary = {}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.LEVELS.size()-1)
    total_hits=clampi(int(saved.get("hits",0)),0,100)
    _load_level()

func snapshot() -> Dictionary:
    # Checkpoint no início da ronda: recomeçar a fase é intencional.
    return {"level":level,"hits":total_hits}

func _load_level() -> void:
    rows=DATA.LEVELS[level]["rows"]
    lanterns.clear()
    lit.clear()
    shadows.clear()
    for y in range(rows.size()):
        var row: String=rows[y]
        for x in range(row.length()):
            var tile:=Vector2i(x,y)
            var p:=center(tile)
            var symbol:=row.substr(x,1)
            match symbol:
                "S": spawn=p
                "E": gate=p
                "L": lanterns.append(p)
                "w","c","r":
                    shadows.append({"kind":symbol,"pos":p,"home":p,"axis":Vector2.RIGHT if shadows.size()%2==0 else Vector2.DOWN,
                        "sign":1.0,"stun":0.0,"wind":0.0,"charge":0.0,"recover":0.0,"aim":Vector2.ZERO,"route_cd":0.0,"target":p})
    position_in_map=spawn
    hp=3
    phase_hits=0
    pulse_cd=0.0
    pulse_fx=0.0
    dash_cd=0.0
    dash_time=0.0
    invulnerable=0.0
    facing=3
    walking=false
    walk_time=0.0
    last_direction=Vector2.UP
    trail.clear()
    _clear_input()
    state="ready"
    _refresh()

func center(tile: Vector2i) -> Vector2:
    return Vector2(tile)*CELL+Vector2.ONE*CELL/2.0

func tile_at(p: Vector2) -> Vector2i:
    return Vector2i(floori(p.x/CELL),floori(p.y/CELL))

func tile_symbol(tile: Vector2i) -> String:
    if tile.y<0 or tile.y>=rows.size() or tile.x<0 or tile.x>=str(rows[0]).length():
        return "#"
    return str(rows[tile.y]).substr(tile.x,1)

func tile_free(tile: Vector2i) -> bool:
    return not tile_symbol(tile) in ["#","T"]

func can_stand(p: Vector2, radius: float = 11.0) -> bool:
    for v in [Vector2(-radius,-radius),Vector2(radius,-radius),Vector2(-radius,radius),Vector2(radius,radius)]:
        if not tile_free(tile_at(p+v)):
            return false
    return true

func move_body(p: Vector2, motion: Vector2, radius: float = 11.0) -> Vector2:
    var steps:=maxi(1,ceili(motion.length()/6.0))
    var step:=motion/float(steps)
    for i in range(steps):
        if can_stand(p+step,radius):
            p+=step
        else:
            if can_stand(p+Vector2(step.x,0),radius):
                p.x+=step.x
            if can_stand(p+Vector2(0,step.y),radius):
                p.y+=step.y
    return p

func has_line(a: Vector2,b: Vector2) -> bool:
    var count:=maxi(1,ceili(a.distance_to(b)/12.0))
    for i in range(count+1):
        if not tile_free(tile_at(a.lerp(b,float(i)/float(count)))):
            return false
    return true

## Percurso curto entre os ladrilhos, recalculado apenas algumas vezes por
## segundo para que o perseguidor não atravesse muros nem fique preso.
func route_step(from: Vector2, to: Vector2, allow_shortcut: bool=true) -> Vector2:
    var start:=tile_at(from)
    var goal:=tile_at(to)
    if start==goal or (allow_shortcut and has_line(from,to)):
        return to
    var queue: Array[Vector2i]=[start]
    var seen: Dictionary={start:start}
    var head:=0
    while head<queue.size():
        var p: Vector2i=queue[head]
        head+=1
        if p==goal:
            var next:=goal
            while seen[next]!=start and next!=start:
                next=seen[next]
            return center(next)
        for dir in DIRS:
            var n: Vector2i=p+dir
            if tile_free(n) and not seen.has(n):
                seen[n]=p
                queue.append(n)
    return from

func _ready() -> void:
    var box:=UI.layout(self)
    title_label=UI.label("PLANTÃO DA MEIA-NOITE",25,UI.GOLD)
    box.add_child(title_label)
    mission_label=UI.label("",16)
    box.add_child(mission_label)
    area=HBoxContainer.new()
    area.add_theme_constant_override("separation",10)
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    box.add_child(area)
    board=Control.new()
    board.custom_minimum_size=Vector2(0,420)
    board.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.clip_contents=true
    board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    board.mouse_filter=Control.MOUSE_FILTER_IGNORE
    area.add_child(board)
    board.draw.connect(_paint)
    var sidebar:=VBoxContainer.new()
    sidebar.custom_minimum_size=Vector2(230,0)
    sidebar.add_theme_constant_override("separation",5)
    area.add_child(sidebar)
    phase_label=UI.label("",17,UI.GOLD)
    sidebar.add_child(phase_label)
    powers_label=UI.label("",15,UI.PAPER)
    sidebar.add_child(powers_label)
    var pad:=GridContainer.new()
    pad.columns=3
    pad.add_theme_constant_override("h_separation",4)
    pad.add_theme_constant_override("v_separation",4)
    sidebar.add_child(pad)
    for id in ["","up","","left","down","right"]:
        if id.is_empty():
            var blank:=Control.new()
            blank.custom_minimum_size=Vector2(0,44)
            blank.size_flags_horizontal=Control.SIZE_EXPAND_FILL
            pad.add_child(blank)
            continue
        var label: String={"up":"▲","left":"◀","down":"▼","right":"▶"}[id]
        var b:=UI.button(label,20,44)
        b.focus_mode=Control.FOCUS_NONE
        direction_buttons[id]=b
        pad.add_child(b)
        b.button_down.connect(_hold.bind(id,true))
        b.button_up.connect(_hold.bind(id,false))
    dash_button=UI.button("ESQUIVA  ·  Shift",16,44)
    pulse_button=UI.button("CLARÃO  ·  Espaço",16,44)
    for b in [dash_button,pulse_button]:
        b.focus_mode=Control.FOCUS_NONE
        sidebar.add_child(b)
    dash_button.pressed.connect(dash)
    pulse_button.pressed.connect(pulse)
    action_button=UI.button("Começar ronda",16,44)
    action_button.focus_mode=Control.FOCUS_NONE
    action_button.pressed.connect(action)
    sidebar.add_child(action_button)
    var bottom:=HBoxContainer.new()
    bottom.add_theme_constant_override("separation",4)
    sidebar.add_child(bottom)
    exit_button=UI.button("Guardar e sair",15,44)
    exit_button.focus_mode=Control.FOCUS_NONE
    exit_button.pressed.connect(save_and_exit)
    bottom.add_child(exit_button)
    sound_button=UI.button("Som ✓",15,44)
    sound_button.custom_minimum_size.x=82
    sound_button.size_flags_horizontal=Control.SIZE_SHRINK_END
    sound_button.focus_mode=Control.FOCUS_NONE
    sound_button.tooltip_text="Ativar ou silenciar efeitos (M)"
    sound_button.pressed.connect(toggle_sound)
    bottom.add_child(sound_button)
    audio=AudioStreamPlayer.new()
    audio.volume_db=-11.0
    add_child(audio)
    var help:=UI.label("WASD/setas ou toque no mapa. Luz violeta: acenda. Sombras laranja avisam antes da investida.",14,UI.MUTED)
    sidebar.add_child(help)
    status=UI.label("",16,UI.GREEN)
    box.add_child(status)
    _refresh()

func _hold(id: String,pressed: bool) -> void:
    held[id]=pressed and state=="playing"

func _clear_input() -> void:
    keys.clear()
    held.clear()
    touches.clear()
    board_touch=-1
    touch_route_cell=Vector2i(-1,-1)
    touch_route_goal=Vector2i(-1,-1)

func _notification(what: int) -> void:
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
        _clear_input()
        if state=="playing":
            state="paused"
            _refresh()

func _input(event: InputEvent) -> void:
    if ended or not is_instance_valid(board):
        return
    if event is InputEventKey:
        var k: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
        if k in [KEY_A,KEY_D,KEY_W,KEY_S,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
            keys[k]=event.pressed and state=="playing"
            get_viewport().set_input_as_handled()
        elif event.pressed and not event.echo:
            match k:
                KEY_SPACE: pulse()
                KEY_SHIFT: dash()
                KEY_P,KEY_ENTER,KEY_KP_ENTER: action()
                KEY_ESCAPE: save_and_exit()
                KEY_M: toggle_sound()
                _: return
            get_viewport().set_input_as_handled()
    elif event is InputEventScreenTouch:
        if event.pressed and state=="playing":
            for id in direction_buttons:
                if direction_buttons[id].get_global_rect().has_point(event.position):
                    touches[event.index]=id
                    _hold(id,true)
                    get_viewport().set_input_as_handled()
                    return
            var dash_pressed:=dash_button.visible and dash_button.get_global_rect().has_point(event.position)
            if dash_pressed or pulse_button.get_global_rect().has_point(event.position):
                if dash_pressed: dash()
                else: pulse()
                get_viewport().set_input_as_handled()
                return
            if board_touch==-1 and map_rect().has_point(event.position-board.global_position):
                board_touch=event.index
                _set_touch_target(_board_point(event.position))
                get_viewport().set_input_as_handled()
        elif not event.pressed:
            if touches.has(event.index):
                var id: String=touches[event.index]
                touches.erase(event.index)
                _hold(id,touches.values().has(id))
                get_viewport().set_input_as_handled()
            if board_touch==event.index:
                board_touch=-1
                get_viewport().set_input_as_handled()
    elif event is InputEventScreenDrag:
        if event.index==board_touch:
            _set_touch_target(_board_point(event.position))
            get_viewport().set_input_as_handled()
        elif touches.has(event.index):
            var old: String=touches[event.index]
            var id: String=""
            for key in direction_buttons:
                if direction_buttons[key].get_global_rect().has_point(event.position):
                    id=key
                    break
            if id!=old:
                touches[event.index]=id
                _hold(old,touches.values().has(old))
                if not id.is_empty(): _hold(id,true)
            get_viewport().set_input_as_handled()

func _set_touch_target(raw: Vector2) -> void:
    # Snap blocked/outside destinations to the nearest walkable tile.
    var best:=INF
    for y in range(1,rows.size()-1):
        for x in range(1,str(rows[y]).length()-1):
            var tile:=Vector2i(x,y)
            if not tile_free(tile): continue
            var p:=center(tile)
            var distance:=p.distance_squared_to(raw)
            if distance<best:
                best=distance
                touch_target=p

func _touch_direction() -> Vector2:
    if touch_target.distance_to(position_in_map)<=7.0: return Vector2.ZERO
    var cell:=tile_at(position_in_map)
    var goal:=tile_at(touch_target)
    if cell!=touch_route_cell or goal!=touch_route_goal:
        touch_route_cell=cell
        touch_route_goal=goal
        touch_waypoint=route_step(position_in_map,touch_target,false)
    var waypoint_cell:=tile_at(touch_waypoint)
    var local_center:=center(cell)
    # Align with the center of the current corridor before turning a corner.
    if waypoint_cell.x!=cell.x and absf(position_in_map.y-local_center.y)>4.0:
        return Vector2(0,local_center.y-position_in_map.y).normalized()
    if waypoint_cell.y!=cell.y and absf(position_in_map.x-local_center.x)>4.0:
        return Vector2(local_center.x-position_in_map.x,0).normalized()
    return (touch_waypoint-position_in_map).normalized()

func _paint_touch_target() -> void:
    if board_touch!=-1:
        ART.target(board,touch_target,clock,Color("#b5e4e7"))


func map_rect() -> Rect2:
    if not is_instance_valid(board):
        return Rect2(Vector2.ZERO,MAP_SIZE)
    var scale_factor:=minf(board.size.x/MAP_SIZE.x,board.size.y/MAP_SIZE.y)
    var extent:=MAP_SIZE*scale_factor
    return Rect2((board.size-extent)/2.0,extent)

func _board_point(global_p: Vector2) -> Vector2:
    var rect:=map_rect()
    if rect.size.x<=0.0:
        return position_in_map
    return (global_p-board.global_position-rect.position)*MAP_SIZE/rect.size

func input_direction() -> Vector2:
    var direction:=Vector2(
        int(bool(keys.get(KEY_D,false)) or bool(keys.get(KEY_RIGHT,false)) or bool(held.get("right",false)))-
        int(bool(keys.get(KEY_A,false)) or bool(keys.get(KEY_LEFT,false)) or bool(held.get("left",false))),
        int(bool(keys.get(KEY_S,false)) or bool(keys.get(KEY_DOWN,false)) or bool(held.get("down",false)))-
        int(bool(keys.get(KEY_W,false)) or bool(keys.get(KEY_UP,false)) or bool(held.get("up",false))))
    if direction==Vector2.ZERO and board_touch!=-1:
        direction=_touch_direction()
    return direction.normalized()

func action() -> void:
    if ended:
        return
    match state:
        "ready","paused": state="playing"
        "playing":
            state="paused"
            _clear_input()
        "lost":
            _load_level()
            state="playing"
        "won":
            if level==DATA.LEVELS.size()-1:
                ended=true
                finished.emit(true,maxi(40,100-total_hits*7))
                return
            level+=1
            _load_level()
            checkpointed.emit(snapshot())
    _refresh()

func save_and_exit() -> void:
    if ended:
        return
    # Uma ronda concluída não se perde se o jogador sair antes de continuar.
    # Na última, registra a conclusão através do fluxo de recompensa normal.
    if state=="won":
        if level==DATA.LEVELS.size()-1:
            action()
            return
        level+=1
    ended=true
    _clear_input()
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func toggle_sound() -> void:
    sound_enabled=not sound_enabled
    if is_instance_valid(sound_button):
        sound_button.text="Som ✓" if sound_enabled else "Som ✕"
    if not sound_enabled and is_instance_valid(audio):
        audio.stop()

func _sfx(key: String) -> void:
    if sound_enabled and is_instance_valid(audio) and DisplayServer.get_name()!="headless":
        audio.stream=SOUNDS[key]
        audio.play()

func lantern_reachable(i: int) -> bool:
    return not i in lit and position_in_map.distance_to(lanterns[i])<=LIGHT_RANGE and has_line(position_in_map,lanterns[i])

func pulse() -> void:
    if state!="playing" or pulse_cd>0.0:
        return
    pulse_cd=1.35
    pulse_fx=0.34
    pulse_origin=position_in_map
    var previous_count:=lit.size()
    for i in range(lanterns.size()):
        if lantern_reachable(i):
            lit.append(i)
    for enemy in shadows:
        if position_in_map.distance_to(enemy["pos"])<=PULSE_RANGE and has_line(position_in_map,enemy["pos"]):
            enemy["stun"]=2.8
            enemy["wind"]=0.0
            enemy["charge"]=0.0
            enemy["recover"]=1.0
    _sfx("lantern" if lit.size()>previous_count else "pulse")
    _refresh()

func dash() -> void:
    if state!="playing" or dash_cd>0.0:
        return
    var direction:=input_direction()
    dash_direction=direction if direction!=Vector2.ZERO else last_direction
    dash_time=0.24
    dash_cd=1.20
    _sfx("dash")
    trail.clear()
    _refresh()

func in_safe_light(p: Vector2) -> bool:
    for i in lit:
        if p.distance_to(lanterns[i])<=SAFE_RANGE and has_line(p,lanterns[i]):
            return true
    return false

func _hit() -> void:
    if state!="playing" or invulnerable>0.0 or dash_time>0.0 or in_safe_light(position_in_map):
        return
    phase_hits+=1
    hp-=1
    _sfx("fright")
    invulnerable=1.3
    if hp<=0:
        state="lost"
        _clear_input()
    _refresh()

func _enemy_tick(enemy: Dictionary,dt: float) -> void:
    if enemy["stun"]>0.0:
        enemy["stun"]=maxf(0.0,float(enemy["stun"])-dt)
        return
    var p: Vector2=enemy["pos"]
    var home: Vector2=enemy["home"]
    var kind: String=enemy["kind"]
    var distance:=p.distance_to(position_in_map)
    var motion:=Vector2.ZERO
    if enemy["wind"]>0.0:
        enemy["wind"]=maxf(0.0,float(enemy["wind"])-dt)
        if enemy["wind"]<=0.0:
            enemy["charge"]=0.50
        return
    if enemy["charge"]>0.0:
        enemy["charge"]=maxf(0.0,float(enemy["charge"])-dt)
        motion=Vector2(enemy["aim"])*315.0*dt
        if enemy["charge"]<=0.0:
            enemy["recover"]=1.3
    elif kind=="r" and enemy["recover"]<=0.0 and distance<207.0 and has_line(p,position_in_map):
        enemy["wind"]=0.64
        enemy["aim"]=(position_in_map-p).normalized()
        return
    elif kind=="c" and distance<240.0 and not in_safe_light(position_in_map):
        enemy["route_cd"]=float(enemy["route_cd"])-dt
        if enemy["route_cd"]<=0.0:
            enemy["target"]=route_step(p,position_in_map)
            enemy["route_cd"]=0.24
        var target: Vector2=enemy["target"]
        motion=(target-p).limit_length(106.0*dt)
    else:
        enemy["recover"]=maxf(0.0,float(enemy["recover"])-dt)
        var axis: Vector2=enemy["axis"]
        var speed:=68.0 if kind=="w" else 49.0
        motion=axis*float(enemy["sign"])*speed*dt
        if p.distance_to(home)>104.0 and (p-home).dot(motion)>0.0:
            enemy["sign"]=-float(enemy["sign"])
            motion=-motion
    var next:=move_body(p,motion,10.0)
    if next.distance_to(p)<0.15 and motion.length()>0.3:
        enemy["sign"]=-float(enemy["sign"])
        enemy["charge"]=0.0
        enemy["route_cd"]=0.0
    enemy["pos"]=next
    if next.distance_to(position_in_map)<25.0:
        _hit()

func _physics_process(delta: float) -> void:
    if ended or not is_instance_valid(board):
        return
    var dt:=minf(delta,0.05)
    clock+=dt
    if state=="playing":
        tick(dt,input_direction())
    board.queue_redraw()

## Um passo da simulação também pode ser exercitado no teste sem renderizar.
func tick(dt: float,direction: Vector2) -> void:
    if state!="playing" or ended:
        return
    dt=clampf(dt,0.0,0.05)
    pulse_cd=maxf(0.0,pulse_cd-dt)
    pulse_fx=maxf(0.0,pulse_fx-dt)
    dash_cd=maxf(0.0,dash_cd-dt)
    invulnerable=maxf(0.0,invulnerable-dt)
    var direction_now:=direction.normalized()
    if direction_now!=Vector2.ZERO:
        last_direction=direction_now
        facing=(2 if direction_now.x>0 else 1) if absf(direction_now.x)>absf(direction_now.y) else (0 if direction_now.y>0 else 3)
    var speed:=MOVE_SPEED
    var motion:=direction_now
    if dash_time>0.0:
        speed=DASH_SPEED
        motion=dash_direction
        trail.append(position_in_map)
        if trail.size()>5: trail.pop_front()
    else:
        trail.clear()
    var previous:=position_in_map
    position_in_map=move_body(position_in_map,motion*speed*dt)
    walking=previous.distance_to(position_in_map)>0.1
    walk_time=walk_time+dt if walking else 0.0
    for enemy in shadows:
        _enemy_tick(enemy,dt)
        if state!="playing":
            break
    dash_time=maxf(0.0,dash_time-dt)
    if state=="playing" and lit.size()==lanterns.size() and position_in_map.distance_to(gate)<23.0:
        state="won"
        _sfx("gate")
        total_hits+=phase_hits
        _clear_input()
        checkpointed.emit({"level":mini(level+1,DATA.LEVELS.size()-1),"hits":total_hits-phase_hits if level==DATA.LEVELS.size()-1 else total_hits})
    hud_cd=maxf(0.0,hud_cd-dt)
    if hud_cd<=0.0 or state!="playing":
        hud_cd=0.10
        _refresh()

func _refresh() -> void:
    if not is_instance_valid(status):
        return
    title_label.text="PLANTÃO DA MEIA-NOITE — "+str(DATA.LEVELS[level]["title"])
    mission_label.text=DATA.LEVELS[level]["intro"]
    phase_label.text="RONDA %d / %d\nLuzes  %d / %d\nCoragem  %s" % [level+1,DATA.LEVELS.size(),lit.size(),lanterns.size(),"◆ ".repeat(hp)+"◇ ".repeat(3-hp)]
    powers_label.text="Clarão: "+("pronto" if pulse_cd<=0.0 else "%.1fs"%pulse_cd)+"\nEsquiva: "+("pronta" if dash_cd<=0.0 else "%.1fs"%dash_cd)
    dash_button.disabled=state!="playing" or dash_cd>0.0
    pulse_button.disabled=state!="playing" or pulse_cd>0.0
    match state:
        "playing":
            action_button.text="Pausar  ·  P"
            var nearby:=0
            for i in range(lanterns.size()):
                if lantern_reachable(i): nearby+=1
            status.text="Portão aberto! Alcance a saída dourada." if lit.size()==lanterns.size() else ("Lanternas ao alcance: %d. Use o clarão!"%nearby if nearby>0 and pulse_cd<=0.0 else "Aproxime-se das lanternas violetas. Aguarde o clarão se estiver recarregando.")
        "ready":
            action_button.text="Começar ronda"
            status.text="Ronda de fantasia: não há cronômetro. As luzes acesas oferecem abrigo."
        "paused":
            action_button.text="Retomar ronda"
            status.text="Pausado. As sombras também estão esperando."
        "lost":
            action_button.text="Tentar novamente"
            status.text="Que susto! Tente a ronda novamente. Nenhum prejuízo ao caixa."
        "won":
            action_button.text="Concluir plantão" if level==DATA.LEVELS.size()-1 else "Próxima ronda"
            status.text="Todas as luzes acesas! "+PATROL_LESSONS[level]
    board.queue_redraw()

func _paint() -> void:
    if rows.is_empty():
        return
    var rect:=map_rect()
    if rect.size.x<=0.0:
        return
    board.draw_rect(Rect2(Vector2.ZERO,board.size),Color("#100d1d"))
    board.draw_set_transform(rect.position,0.0,rect.size/MAP_SIZE)
    for y in range(rows.size()):
        for x in range(str(rows[y]).length()):
            var t:=Vector2i(x,y)
            var symbol:=tile_symbol(t)
            var bounds:=Rect2(Vector2(t)*CELL,Vector2.ONE*CELL)
            var outer:=x==0 or y==0 or x==17 or y==9
            var color:=Color("#737d95")
            if (x+y+level)%3==0: color=Color("#8593a2")
            board.draw_texture_rect(STONE if outer else (GRASS if symbol in ["#","T"] else PATH),bounds,false,color)
            if outer:
                board.draw_rect(bounds,Color("#19172b"),false,2)
    # Áreas de luz e portão são desenhados no solo, antes dos objetos.
    for i in range(lanterns.size()):
        var p:=lanterns[i]
        if i in lit:
            _glow(p,90.0,Color(1.0,0.72,0.28,0.09))
            board.draw_arc(p,SAFE_RANGE,0,TAU,40,Color("#e7c67c"),1.5,true)
        else:
            board.draw_arc(p,24.0+sin(clock*3.0)*2.0,0,TAU,28,Color("#c39aff"),2.0,true)
            if state=="playing" and lantern_reachable(i) and pulse_cd<=0.0: ART.target(board,p,clock,Color("#ffd97e"))
    var open:=lit.size()==lanterns.size()
    ART.gate(board,gate,open)
    if open: _glow(gate,48.0,Color(1.0,0.72,0.28,0.09))
    # Emblema de fantasia acima do portão, sem colisão nem regra nova.
    PUMPKINS.draw_in(board,"asas_do_medo",Rect2(gate-Vector2(19,47),Vector2(38,27)))
    # Profundidade por pé do sprite; obstáculos correspondem ao quadriculado.
    var objects: Array[Dictionary]=[]
    for y in range(1,rows.size()-1):
        for x in range(1,str(rows[y]).length()-1):
            var t:=Vector2i(x,y)
            var symbol:=tile_symbol(t)
            if symbol in ["#","T"]:
                objects.append({"kind":symbol,"pos":center(t)})
    for i in range(lanterns.size()):
        objects.append({"kind":"L","pos":lanterns[i],"lit":i in lit})
    for enemy in shadows:
        objects.append({"kind":"enemy","pos":enemy["pos"],"enemy":enemy})
    for i in range(trail.size()):
        var p:=trail[i]
        board.draw_circle(p,12.0,Color(0.55,0.83,0.95,0.06+0.03*i))
    objects.append({"kind":"player","pos":position_in_map})
    objects.sort_custom(func(a: Dictionary,b: Dictionary): return Vector2(a["pos"]).y<Vector2(b["pos"]).y)
    for item in objects:
        var p: Vector2=item["pos"]
        match item["kind"]:
            "#":
                board.draw_texture_rect(GRAVE,Rect2(p-Vector2(21,38),Vector2(42,49)),false,Color("#b5adc5"))
            "T":
                board.draw_texture_rect(TREE,Rect2(p-Vector2(32,58),Vector2(64,70)),false,Color("#929ab3"))
            "L":
                board.draw_texture_rect(LAMP,PROPS.fit(LAMP,Rect2(p-Vector2(12,43),Vector2(24,60))),false,Color.WHITE if item["lit"] else Color("#695e9d"))
                board.draw_circle(p-Vector2(0,26),5.5,Color("#fff0a0") if item["lit"] else Color("#ac8cf5"))
            "enemy": _paint_enemy(item["enemy"])
            "player": _paint_player(p)
    _paint_touch_target()
    if pulse_fx>0.0:
        var radius:=lerpf(24.0,PULSE_RANGE,1.0-pulse_fx/0.34)
        board.draw_arc(pulse_origin,radius,0,TAU,60,Color(1.0,0.85,0.50,pulse_fx/0.34),4.0,true)
        for i in range(12):
            var a:=float(i)*TAU/12.0
            board.draw_circle(pulse_origin+Vector2.from_angle(a)*radius,2.5,Color("#fff2ab"))
    board.draw_set_transform(Vector2.ZERO)

func _glow(p: Vector2,r: float,c: Color) -> void:
    for i in range(5,0,-1):
        board.draw_circle(p,r*float(i)/5.0,c)

func _paint_player(p: Vector2) -> void:
    board.draw_circle(p,12.0,Color(0.05,0.02,0.1,0.65))
    board.draw_arc(p,13.0,0,TAU,28,Color("#ffe29b"),2.0,true)
    var frame: Rect2=FRAMES[facing][1+int(walk_time*9.0)%2 if walking else 0]
    var color:=Color.WHITE
    if invulnerable>0.0 and int(clock*12)%2==0:
        color=Color(1,0.65,0.74,0.55)
    board.draw_texture_rect_region(PLAYER,Rect2(p-Vector2(18,54),Vector2(36,59)),frame,color)
    board.draw_circle(p+Vector2(13,-9),3.5,Color("#ffd47f"))

func _paint_enemy(enemy: Dictionary) -> void:
    var p: Vector2=enemy["pos"]
    var kind: String=enemy["kind"]
    var stunned: bool=enemy["stun"]>0.0
    var warning: bool=enemy["wind"]>0.0
    var aura:=Color("#b588e6") if kind=="w" else (Color("#7fd2da") if kind=="c" else Color("#f29d70"))
    if warning:
        board.draw_line(p,p+Vector2(enemy["aim"])*115.0,Color(1,0.64,0.28,0.65),5.0,true)
        board.draw_arc(p,26.0,0,TAU,32,Color("#ffcb6a"),3.0,true)
    var bob:=sin(clock*4.0+p.x*0.015)*3.0
    var q:=p+Vector2(0,bob-13)
    board.draw_circle(p,12.0,Color(0.04,0.02,0.08,0.55))
    board.draw_circle(q,19.0,Color(aura,0.20))
    var texture: Texture2D=ART.WATCHER if kind=="w" else (ART.PURSUER if kind=="c" else ART.CHARGER)
    ART.sprite(board,texture,Rect2(q-Vector2(23,24),Vector2(46,44)),Color("#b8d9e8") if stunned else Color.WHITE)
    if stunned:
        board.draw_arc(q,21.0,clock,clock+PI*1.4,30,Color("#f7d979"),2.5,true)
