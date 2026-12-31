extends Control
## Labirinto tático: mover ou esperar avança as sombras. Sem cronômetro,
## os reflexos não são exigência. A abóbora alada concede um clarão.
signal finished(success: bool, score: int)
signal checkpointed(data: Dictionary)
const UI=preload("res://scripts/minigames/practice_ui.gd")
const DATA=preload("res://scripts/systems/crypt_routes.gd")
const ART=preload("res://scripts/minigames/necropole_art.gd")
const PLAYER=preload("res://scripts/player.gd")
const PUMPKINS=preload("res://scripts/systems/halloween_pumpkins.gd")
const SOUNDS := {
    "lantern":preload("res://assets/audio/sfx/patrol/lantern.wav"),
    "shock":preload("res://assets/audio/sfx/patrol/fright.wav"),
    "gate":preload("res://assets/audio/sfx/patrol/gate.wav")
}
const DIRECTIONS := {"up":Vector2i.UP,"left":Vector2i.LEFT,"down":Vector2i.DOWN,"right":Vector2i.RIGHT}
var level:=0
var pos:=Vector2i.ZERO
var display_pos:=Vector2.ZERO
var checkpoint:=Vector2i.ZERO
var lamps: Array[Vector2i]=[]
var lit: Array[int]=[]
var has_key:=false
var has_pumpkin:=false
var charge:=0
var frozen:=0
var shadow_tick:=0
var scares:=0
var accepted:=false
var ended:=false
var facing:=0
var notice:=""
var held:=""
var repeat_clock:=0.0
var anim_clock:=0.0
var sfx_on:=true
var area: HBoxContainer
var status: Label
var title_label: Label
var mission_label: Label
var count_label: Label
var board: Control
var pad: Dictionary={}
var power_button: Button
var wait_button: Button
var next_button: Button
var exit_button: Button
var audio: AudioStreamPlayer

func setup(saved: Dictionary={}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.LEVELS.size()-1)
    scares=clampi(int(saved.get("scares",0)),0,200)
    _reset_level()
    var raw: Variant=saved.get("lit",[])
    if raw is Array:
        for i in raw:
            if i is int and i>=0 and i<lamps.size() and not i in lit: lit.append(i)
    has_key=bool(saved.get("has_key",false))
    has_pumpkin=bool(saved.get("has_pumpkin",false))
    charge=clampi(int(saved.get("charge",0)),0,1) if has_pumpkin else 0
    frozen=clampi(int(saved.get("frozen",0)),0,4) if has_pumpkin and charge==0 else 0
    shadow_tick=clampi(int(saved.get("shadow_tick",0)),0,1000000)
    var saved_checkpoint:=_read_pos(saved.get("checkpoint",[]),checkpoint)
    if _safe(saved_checkpoint): checkpoint=saved_checkpoint
    var saved_position:=_read_pos(saved.get("pos",[]),checkpoint)
    if DATA.tile(level,saved_position)!="#" and (DATA.tile(level,saved_position)!="E" or gate_ready()): pos=saved_position
    else: pos=checkpoint
    accepted=gate_ready() and DATA.tile(level,pos)=="E"
    display_pos=Vector2(pos)
    if is_instance_valid(status): _refresh()

func _read_pos(value: Variant,fallback: Vector2i) -> Vector2i:
    if value is Array and value.size()==2 and value[0] is int and value[1] is int:
        return Vector2i(value[0],value[1])
    return fallback

func _reset_level() -> void:
    pos=DATA.positions(level,"S")[0]
    display_pos=Vector2(pos)
    checkpoint=pos
    lamps=DATA.positions(level,"L")
    lit.clear()
    has_key=false
    has_pumpkin=false
    charge=0
    frozen=0
    shadow_tick=0
    accepted=false
    held=""
    repeat_clock=0
    notice=""
    facing=0

func snapshot() -> Dictionary:
    return {"level":level,"pos":[pos.x,pos.y],"checkpoint":[checkpoint.x,checkpoint.y],"lit":lit.duplicate(),"has_key":has_key,"has_pumpkin":has_pumpkin,"charge":charge,"frozen":frozen,"shadow_tick":shadow_tick,"scares":scares}

func gate_ready() -> bool:
    return has_key and lit.size()==lamps.size()

func _safe(p: Vector2i) -> bool:
    return DATA.tile(level,p)=="S" or lamps.find(p) in lit

func shadow_positions() -> Array[Vector2i]:
    var result: Array[Vector2i]=[]
    for i in range(DATA.LEVELS[level]["patrols"].size()):
        result.append(DATA.patrol_position(level,i,shadow_tick))
    return result

func step(direction: Vector2i) -> bool:
    if ended or accepted or (absi(direction.x)+absi(direction.y)>1): return false
    var target:=pos+direction
    var symbol:=DATA.tile(level,target)
    if symbol=="#": return false
    if symbol=="E" and not gate_ready():
        notice="O portal precisa da chave e de todos os lampiões."
        _refresh()
        return false
    if direction!=Vector2i.ZERO:
        facing=2 if direction.x>0 else (1 if direction.x<0 else (0 if direction.y>0 else 3))
    var previous_shadows:=shadow_positions()
    pos=target
    var changed:=false
    if symbol=="L" and not lamps.find(pos) in lit:
        lit.append(lamps.find(pos))
        checkpoint=pos
        changed=true
        notice="Lampião aceso. Aqui você está protegido."
        _sound("lantern")
    elif symbol=="L":
        checkpoint=pos
    elif symbol=="K" and not has_key:
        has_key=true
        changed=true
        notice="Chave recuperada! Acenda todos os lampiões."
        _sound("lantern")
    elif symbol=="P" and not has_pumpkin:
        has_pumpkin=true
        charge=1
        changed=true
        notice="Abóbora alada encontrada! Clarão disponível."
        _sound("lantern")
    var protected:=frozen>0
    if protected: frozen-=1
    else: shadow_tick=posmod(shadow_tick+1,1000000)
    if not protected and not _safe(pos) and (pos in previous_shadows or pos in shadow_positions()):
        scares+=1
        pos=checkpoint
        display_pos=Vector2(pos)
        held=""
        changed=true
        notice="Uma sombra assustou você. Voltou ao lampião; nada foi perdido."
        _sound("shock")
    if DATA.tile(level,pos)=="E" and gate_ready():
        accepted=true
        held=""
        changed=true
        notice="Passagem iluminada! "+("A marca de violeta indica o viveiro." if level==DATA.LEVELS.size()-1 else "A próxima ala aguarda.")
        _sound("gate")
    _refresh()
    if changed: checkpointed.emit(snapshot())
    return true

func use_pumpkin() -> bool:
    if ended or accepted or charge<=0: return false
    charge=0
    frozen=4
    notice="Clarão de Halloween: sombras imóveis e inofensivas por quatro passos."
    _sound("lantern")
    _refresh()
    checkpointed.emit(snapshot())
    return true

func advance() -> bool:
    if ended or not accepted: return false
    if level==DATA.LEVELS.size()-1:
        ended=true
        finished.emit(true,clampi(100-scares*3,60,100))
    else:
        level+=1
        _reset_level()
        _refresh()
        checkpointed.emit(snapshot())
    return true

func save_and_exit() -> void:
    if ended: return
    ended=true
    held=""
    if is_instance_valid(audio): audio.stop()
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func _sound(id: String) -> void:
    if not sfx_on or not is_instance_valid(audio) or DisplayServer.get_name()=="headless": return
    audio.stream=SOUNDS[id]
    audio.play()

func _notification(what: int) -> void:
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
        held=""
        if is_instance_valid(audio): audio.stop()

func _ready() -> void:
    if lamps.is_empty(): setup()
    texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    var root:=UI.layout(self)
    title_label=UI.label("",25,UI.GOLD)
    root.add_child(title_label)
    mission_label=UI.label("",15)
    root.add_child(mission_label)
    area=HBoxContainer.new()
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    area.add_theme_constant_override("separation",10)
    root.add_child(area)
    board=Control.new()
    board.custom_minimum_size=Vector2(0,390)
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    board.clip_contents=true
    board.draw.connect(_paint)
    board.gui_input.connect(_board_input)
    area.add_child(board)
    var side:=VBoxContainer.new()
    side.custom_minimum_size=Vector2(239,0)
    side.add_theme_constant_override("separation",5)
    area.add_child(side)
    count_label=UI.label("",17,UI.GOLD)
    side.add_child(count_label)
    status=UI.label("",15)
    status.size_flags_vertical=Control.SIZE_EXPAND_FILL
    side.add_child(status)
    var controls:=GridContainer.new()
    controls.columns=3
    controls.add_theme_constant_override("h_separation",4)
    controls.add_theme_constant_override("v_separation",4)
    side.add_child(controls)
    for id in ["","up","","left","down","right"]:
        if id.is_empty():
            var blank:=Control.new()
            blank.custom_minimum_size=Vector2(0,44)
            blank.size_flags_horizontal=Control.SIZE_EXPAND_FILL
            controls.add_child(blank)
            continue
        var b:=UI.button({"up":"▲","left":"◀","down":"▼","right":"▶"}[id],20,44)
        b.focus_mode=Control.FOCUS_NONE
        controls.add_child(b)
        pad[id]=b
        b.button_down.connect(_hold.bind(id,true))
        b.button_up.connect(_hold.bind(id,false))
    wait_button=UI.button("Esperar um passo",16)
    wait_button.pressed.connect(step.bind(Vector2i.ZERO))
    side.add_child(wait_button)
    power_button=UI.button("Clarão de Halloween",16)
    power_button.icon=PUMPKINS.texture("asas_do_medo")
    power_button.expand_icon=true
    power_button.add_theme_constant_override("icon_max_width",35)
    power_button.pressed.connect(use_pumpkin)
    side.add_child(power_button)
    next_button=UI.button("Próxima ala",17)
    next_button.pressed.connect(advance)
    side.add_child(next_button)
    var mute:=UI.button("Efeitos: ligados",15)
    mute.pressed.connect(func():
        sfx_on=not sfx_on
        mute.text="Efeitos: ligados" if sfx_on else "Efeitos: desligados"
        if not sfx_on: audio.stop()
    )
    side.add_child(mute)
    exit_button=UI.button("Guardar e sair",16)
    exit_button.pressed.connect(save_and_exit)
    side.add_child(exit_button)
    root.add_child(UI.label("Setas/WASD ou toque nas células vizinhas • Espaço: esperar • F: clarão • Enter: próxima ala • Esc: guardar",15,UI.MUTED))
    audio=AudioStreamPlayer.new()
    audio.volume_db=-14.0
    add_child(audio)
    _refresh()

func _hold(id: String,active: bool) -> void:
    if active and not ended and not accepted:
        held=id
        repeat_clock=0.28
        step(DIRECTIONS[id])
    elif held==id: held=""

func _input(event: InputEvent) -> void:
    if ended or not event is InputEventKey: return
    var key: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
    var direction: String={KEY_UP:"up",KEY_W:"up",KEY_LEFT:"left",KEY_A:"left",KEY_DOWN:"down",KEY_S:"down",KEY_RIGHT:"right",KEY_D:"right"}.get(key,"")
    if not direction.is_empty():
        if not event.echo: _hold(direction,event.pressed)
    elif event.pressed and not event.echo:
        if key==KEY_SPACE: step(Vector2i.ZERO)
        elif key==KEY_F: use_pumpkin()
        elif key in [KEY_ENTER,KEY_KP_ENTER]: advance()
        elif key==KEY_ESCAPE: save_and_exit()
        else: return
    else: return
    get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
    if ended: return
    if not held.is_empty() and not accepted:
        repeat_clock-=delta
        if repeat_clock<=0:
            repeat_clock=0.18
            step(DIRECTIONS[held])
    display_pos=display_pos.lerp(Vector2(pos),minf(delta*13.0,1.0))
    anim_clock+=delta
    if is_instance_valid(board): board.queue_redraw()

func _refresh() -> void:
    if not is_instance_valid(status): return
    title_label.text="O Segredo da Cripta  •  %d/%d — %s" % [level+1,DATA.LEVELS.size(),DATA.LEVELS[level]["name"]]
    mission_label.text=DATA.LEVELS[level]["story"]
    count_label.text="Lampiões %d/%d  •  %s\nClarão: %s" % [lit.size(),lamps.size(),"Chave ✓" if has_key else "Sem chave",("%d passos" % frozen) if frozen>0 else ("Pronto" if charge>0 else "Indisponível")]
    status.text=notice if not notice.is_empty() else "Cada passo seu move as sombras. Lampiões acesos são refúgios. Encontre a chave."
    power_button.disabled=charge<=0 or accepted
    wait_button.disabled=accepted
    next_button.visible=accepted
    next_button.text="Concluir cripta" if level==DATA.LEVELS.size()-1 else "Próxima ala"
    for id in pad: pad[id].disabled=accepted
    board.queue_redraw()

func _cell() -> float:
    return minf(board.size.x/11.0,board.size.y/7.0)

func _origin() -> Vector2:
    return (board.size-Vector2(11,7)*_cell())*0.5

func _center(p: Vector2) -> Vector2:
    return _origin()+(p+Vector2(0.5,0.5))*_cell()

func _board_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
        var target:=Vector2i(((event.position-_origin())/_cell()).floor())
        var direction:=target-pos
        if absi(direction.x)+absi(direction.y)==1:
            step(direction)
            board.accept_event()

func _paint() -> void:
    var cell:=_cell()
    if cell<=0: return
    var origin:=_origin()
    board.draw_rect(Rect2(Vector2.ZERO,board.size),Color("#100e19"))
    for y in range(7):
        for x in range(11):
            var tile:=Vector2i(x,y)
            var symbol:=DATA.tile(level,tile)
            var rect:=Rect2(origin+Vector2(tile)*cell,Vector2.ONE*cell)
            var distance: float=Vector2(tile).distance_to(display_pos)
            for i in lit: distance=minf(distance,Vector2(tile).distance_to(Vector2(lamps[i]))*0.85)
            var brightness:=clampf(1.1-distance*0.16,0.45,1.0)
            var tint:=Color(brightness,brightness,brightness+0.03)
            var floor_color:=Color("#42354c") if (x+y)%2==0 else Color("#3a3045")
            board.draw_rect(rect,floor_color*tint)
            board.draw_rect(rect.grow(-1),Color("#201b2d"),false,1)
            if symbol=="#":
                ART.place(board,"wall",rect.grow(-1),tint)
            elif symbol=="S":
                board.draw_circle(rect.get_center(),cell*0.25,Color("#8da37b"),false,2)
            elif symbol=="L":
                var is_lit:=lamps.find(tile) in lit
                if is_lit:
                    for i in range(4):
                        board.draw_circle(rect.get_center(),cell*(0.63-0.10*i),Color(0.98,0.63,0.22,0.08))
                ART.place(board,"lantern",rect.grow(-cell*0.09),Color.WHITE if is_lit else Color("#82788d"))
            elif symbol=="K" and not has_key:
                ART.place(board,"key",rect.grow(-cell*0.15))
            elif symbol=="P" and not has_pumpkin:
                PUMPKINS.draw_in(board,"asas_do_medo",rect.grow(-cell*0.10))
            elif symbol=="E":
                ART.place(board,"gate_open" if gate_ready() else "gate_closed",rect.grow(-1))
    for p in shadow_positions():
        var center:=_center(Vector2(p))+Vector2(0,sin(anim_clock*5.0+float(p.x))*cell*0.05)
        var rect:=Rect2(center-Vector2.ONE*cell*0.40,Vector2.ONE*cell*0.80)
        ART.place(board,"shadow",rect,Color("#abcaff") if frozen>0 else Color.WHITE)
    var center:=_center(display_pos)
    board.draw_circle(center+Vector2(0,cell*0.28),cell*0.21,Color(0.0,0.0,0.0,0.45))
    if frozen>0:
        board.draw_arc(center,cell*0.42,0,TAU,24,Color("#f7c87a"),2.5)
    var walking:=display_pos.distance_to(Vector2(pos))>0.05
    var src: Rect2=PLAYER.FRAMES[facing][1+int(anim_clock*8.0)%2 if walking else 0]
    var h:=cell*0.87
    var w:=h*src.size.x/src.size.y
    board.draw_texture_rect_region(PLAYER.ATLAS,Rect2(center-Vector2(w*0.5,h*0.56),Vector2(w,h)),src)
