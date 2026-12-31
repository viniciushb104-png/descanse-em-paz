extends Control
signal finished(success: bool, score: int)
signal phase_saved(next_phase: int)
const TITLES = ["O Despertar dos Esquecidos","O Bosque das Lápides Perdidas","As Catacumbas do Silêncio","O Arquivo Assombrado","A Torre das Últimas Horas","Enfim, Descanse em Paz"]
const LESSONS = ["Identifique a quadra e o jazigo antes de qualquer serviço.","Mantenha acessos livres e caminhos conservados.","Confira a identificação de cada espaço funerário.","Registros permitem localizar e conferir informações.","Planeje a manutenção e a segurança da equipe.","Identificação e respeito à memória orientam o atendimento."]
const UI=preload("res://scripts/minigames/practice_ui.gd")
const ART=preload("res://scripts/minigames/adventure_art.gd")
const JUMP_BUFFER=0.14
const COYOTE=0.11
const VIEW = Vector2(800,300)
const TILES_ATLAS = preload("res://assets/minigames/ghost/tiles/tiles_atlas.png")
const TILE_NAMES = ["ground","brick","moss","ledge","floating","grave","cross","tree","flowers","gate"]
var terrain_art: Array[Texture2D] = []
const GHOST_HD = {
    "idle": [preload("res://assets/minigames/ghost/idle_00.png")],
    "walk": [preload("res://assets/minigames/ghost/walk_00.png"),preload("res://assets/minigames/ghost/walk_01.png"),preload("res://assets/minigames/ghost/walk_02.png"),preload("res://assets/minigames/ghost/walk_03.png"),preload("res://assets/minigames/ghost/walk_04.png"),preload("res://assets/minigames/ghost/walk_05.png")],
    "run": [preload("res://assets/minigames/ghost/run_00.png"),preload("res://assets/minigames/ghost/run_01.png"),preload("res://assets/minigames/ghost/run_02.png"),preload("res://assets/minigames/ghost/run_03.png"),preload("res://assets/minigames/ghost/run_04.png"),preload("res://assets/minigames/ghost/run_05.png")],
    "jump": [preload("res://assets/minigames/ghost/jump_00.png"),preload("res://assets/minigames/ghost/jump_01.png"),preload("res://assets/minigames/ghost/jump_02.png"),preload("res://assets/minigames/ghost/jump_03.png"),preload("res://assets/minigames/ghost/jump_04.png")],
    "float": [preload("res://assets/minigames/ghost/float_00.png"),preload("res://assets/minigames/ghost/float_01.png"),preload("res://assets/minigames/ghost/float_02.png"),preload("res://assets/minigames/ghost/float_03.png"),preload("res://assets/minigames/ghost/float_04.png"),preload("res://assets/minigames/ghost/float_05.png")],
    "hurt": [preload("res://assets/minigames/ghost/hurt_00.png"),preload("res://assets/minigames/ghost/hurt_01.png"),preload("res://assets/minigames/ghost/hurt_02.png"),preload("res://assets/minigames/ghost/hurt_03.png"),preload("res://assets/minigames/ghost/hurt_04.png")],
    "defeat": [preload("res://assets/minigames/ghost/defeat_00.png"),preload("res://assets/minigames/ghost/defeat_01.png"),preload("res://assets/minigames/ghost/defeat_02.png"),preload("res://assets/minigames/ghost/defeat_03.png"),preload("res://assets/minigames/ghost/defeat_04.png"),preload("res://assets/minigames/ghost/defeat_05.png")],
    "fall": [preload("res://assets/minigames/ghost/fall_00.png")],
    "portrait": [preload("res://assets/minigames/ghost/portrait_00.png"),preload("res://assets/minigames/ghost/portrait_01.png"),preload("res://assets/minigames/ghost/portrait_02.png"),preload("res://assets/minigames/ghost/portrait_03.png"),preload("res://assets/minigames/ghost/portrait_04.png"),preload("res://assets/minigames/ghost/portrait_05.png"),preload("res://assets/minigames/ghost/portrait_06.png"),preload("res://assets/minigames/ghost/portrait_07.png")],
    "turnaround": [preload("res://assets/minigames/ghost/turnaround_00.png"),preload("res://assets/minigames/ghost/turnaround_01.png"),preload("res://assets/minigames/ghost/turnaround_02.png"),preload("res://assets/minigames/ghost/turnaround_03.png"),preload("res://assets/minigames/ghost/turnaround_04.png")]
}
var ghost_frames: Dictionary = {}
var facing_left := false
var defeat_timer := 0.0
var phase := 0
var hp := 3
var deaths := 0
var pos := Vector2(35,240)
var checkpoint := Vector2(35,240)
var vel := Vector2.ZERO
var grounded := false
var float_left := 0.0
var jump_request := false
var jump_buffer := 0.0
var coyote := 0.0
var left := false
var right := false
var jump_held := false
var run_held := false
var touches: Dictionary = {}
var controls: Dictionary = {}
var platforms: Array[Rect2] = []
var fragments: Array[Vector2] = []
var collected: Array[int] = []
var enemies: Array[Vector2] = []
var camera_x := 0.0
var elapsed := 0.0
var invulnerable := 0.0
var board: Control
var hud: Label
var message: Label
var next_button: Button
var pause_button: Button
var phase_complete := false
var paused := false
var ended := false
var goal_x := 1800.0
func setup(saved_phase: int = 0) -> void:
    phase = clampi(saved_phase,0,5)
func _ready() -> void:
    var layout:=UI.layout(self)
    hud=UI.label("",20,UI.GOLD)
    hud.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(hud)
    message=UI.label("",16,UI.PAPER)
    message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    message.custom_minimum_size.y=42
    layout.add_child(message)
    board=Control.new()
    board.clip_contents=true
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.custom_minimum_size=Vector2(0,150)
    board.mouse_filter=Control.MOUSE_FILTER_IGNORE
    layout.add_child(board)
    board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    _load_ghost_art()
    _load_terrain_art()
    board.draw.connect(_paint)
    var bar := HBoxContainer.new()
    layout.add_child(bar)
    for item in [["left","Esquerda"],["right","Direita"],["run","Correr"],["jump","Pular / flutuar"]]:
        var b := UI.button(str(item[1]),16,52)
        b.focus_mode=Control.FOCUS_NONE
        b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        b.custom_minimum_size=Vector2(0,52)
        bar.add_child(b)
        controls[item[0]]=b
        b.button_down.connect(_hold.bind(str(item[0]),true))
        b.button_up.connect(_hold.bind(str(item[0]),false))
    pause_button=UI.button("Pausar · P",16,52)
    pause_button.focus_mode=Control.FOCUS_NONE
    bar.add_child(pause_button)
    pause_button.pressed.connect(_toggle_pause)
    next_button=UI.button("Continuar aventura",16,52)
    next_button.focus_mode=Control.FOCUS_NONE
    bar.add_child(next_button)
    next_button.pressed.connect(_advance)
    var exit:=UI.button("Sair",16,52)
    exit.focus_mode=Control.FOCUS_NONE
    bar.add_child(exit)
    exit.pressed.connect(func(): _finish(false))
    _load_phase()
func _hold(key: String, pressed: bool) -> void:
    match key:
        "left": left=pressed
        "right": right=pressed
        "run": run_held=pressed
        "jump":
            jump_held=pressed
            if pressed:
                jump_request=true
func _clear_input() -> void:
    touches.clear()
    left=false
    right=false
    run_held=false
    jump_held=false
    jump_request=false
    jump_buffer=0.0
    coyote=0.0

func _control_at(point: Vector2) -> String:
    for key in controls:
        if controls[key].get_global_rect().has_point(point):
            return str(key)
    return ""

func _toggle_pause() -> void:
    if phase_complete or ended: return
    paused=not paused
    _clear_input()
    pause_button.text="Retomar · P" if paused else "Pausar · P"
    message.text="Aventura pausada." if paused else "Recupere as memórias e alcance o portão. "+LESSONS[phase]
    _refresh()

func _input(event: InputEvent) -> void:
    if ended or not is_instance_valid(board): return
    if event is InputEventScreenTouch:
        if event.pressed and not paused:
            var key:=_control_at(event.position)
            if not key.is_empty():
                touches[event.index]=key
                _hold(key,true)
                get_viewport().set_input_as_handled()
        elif not event.pressed and touches.has(event.index):
            var key: String=touches[event.index]
            touches.erase(event.index)
            if not touches.values().has(key): _hold(key,false)
            get_viewport().set_input_as_handled()
    elif event is InputEventScreenDrag and touches.has(event.index):
        var old: String=touches[event.index]
        var key:=_control_at(event.position)
        if key!=old:
            touches[event.index]=key
            if not touches.values().has(old): _hold(old,false)
            if not key.is_empty(): _hold(key,true)
        get_viewport().set_input_as_handled()
    elif event is InputEventKey and event.pressed and not event.echo:
        var key: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
        if key in [KEY_P,KEY_ESCAPE]:
            _toggle_pause()
            get_viewport().set_input_as_handled()
        elif not paused and key in [KEY_SPACE,KEY_W,KEY_UP]:
            jump_request=true
            get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
        _clear_input()
        if is_instance_valid(pause_button) and not paused and not ended: _toggle_pause()

func _load_phase() -> void:
    hp=3
    defeat_timer=0.0
    facing_left=false
    pos=Vector2(35,240)
    checkpoint=pos
    vel=Vector2.ZERO
    grounded=false
    float_left=0.0
    invulnerable=0.0
    collected.clear()
    platforms.clear()
    fragments.clear()
    enemies.clear()
    camera_x=0.0
    elapsed=0.0
    paused=false
    phase_complete=false
    _clear_input()
    pause_button.visible=true
    pause_button.text="Pausar · P"
    next_button.visible=false
    goal_x=1760.0+phase*120.0
    platforms.append(Rect2(0,240,210,60))
    var x:=255.0
    var n:=8+phase
    for i in range(n):
        var y:=240.0-float((i+phase)%3)*28.0
        var width:=145.0 if i%2==0 else 125.0
        platforms.append(Rect2(x,y,width,300.0-y))
        if i%2==0:
            fragments.append(Vector2(x+width*0.5,y-26))
        elif phase>0:
            enemies.append(Vector2(x+width*0.5,y-10))
        x+=width+45.0+float(phase)*3.0
    platforms.append(Rect2(x,240,230,60))
    goal_x=x+165.0
    message.text="Baltazar: Recupere todos os fragmentos e siga até o portão. "+LESSONS[phase]
    _refresh()
func _refresh() -> void:
    hud.text="Fase %d/6 — %s | Coragem %d/3 | Memórias %d/%d" % [phase+1,TITLES[phase],hp,collected.size(),fragments.size()]
    board.queue_redraw()
func _damage() -> void:
    if invulnerable>0.0:
        return
    jump_buffer=0.0
    coyote=0.0
    hp-=1
    deaths+=1
    invulnerable=1.2
    pos=checkpoint
    grounded=true
    float_left=0.0
    vel=Vector2.ZERO
    message.text="Volte pela lanterna. Use o pulo e a flutuação para atravessar os vãos."
    if hp<=0:
        defeat_timer=0.72
        message.text="Baltazar: Até os fantasmas merecem outra chance!"
func _physics_process(delta: float) -> void:
    if ended or paused or not is_instance_valid(board):
        return
    delta=clampf(delta,0.0,0.05)
    elapsed+=delta
    if defeat_timer>0.0:
        defeat_timer=maxf(0.0,defeat_timer-delta)
        if defeat_timer<=0.0:
            hp=3
            invulnerable=1.2
        _refresh()
        return
    invulnerable=maxf(0.0,invulnerable-delta)
    var direction:=int(right or Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-int(left or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
    if direction!=0:
        facing_left=direction<0
    var running:=run_held or Input.is_physical_key_pressed(KEY_SHIFT)
    vel.x=move_toward(vel.x,float(direction)*(250.0 if running else 170.0),950.0*delta)
    jump_buffer=JUMP_BUFFER if jump_request else maxf(0.0,jump_buffer-delta)
    coyote=COYOTE if grounded else maxf(0.0,coyote-delta)
    if jump_buffer>0.0 and (grounded or coyote>0.0):
        jump_buffer=0.0
        coyote=0.0
        vel.y=-365.0
        grounded=false
        float_left=0.65
    jump_request=false
    var floating:=not grounded and vel.y>0.0 and float_left>0.0 and (jump_held or Input.is_physical_key_pressed(KEY_SPACE))
    if floating:
        float_left-=delta
        vel.y=minf(vel.y+150.0*delta,65.0)
    else:
        vel.y+=850.0*delta
    var old:=pos
    pos.x=clampf(pos.x+vel.x*delta,12.0,goal_x+30.0)
    pos.y+=vel.y*delta
    grounded=false
    for p in platforms:
        if vel.y>=0.0 and old.y<=p.position.y+0.1 and pos.y>=p.position.y and pos.x>p.position.x+4 and pos.x<p.end.x-4:
            pos.y=p.position.y
            vel.y=0.0
            grounded=true
            if p.position.x>checkpoint.x+550.0:
                checkpoint=Vector2(p.position.x+20.0,p.position.y)
                message.text="Lanterna de checkpoint acesa!"
    if pos.y>340.0:
        invulnerable=0.0
        _damage()
    for i in range(fragments.size()):
        if not i in collected and (pos-Vector2(0,15)).distance_to(fragments[i])<25.0:
            collected.append(i)
            message.text="Memória recuperada! %d/%d. "%[collected.size(),fragments.size()]+LESSONS[phase]
    for i in range(enemies.size()):
        var enemy:=_enemy_position(i)
        if (pos-Vector2(0,12)).distance_to(enemy)<23.0:
            if vel.y>40.0 and old.y<enemy.y-8.0:
                enemies[i].y=-500.0
                vel.y=-230.0
            else:
                _damage()
    camera_x=clampf(pos.x-280.0,0.0,maxf(0.0,goal_x-700.0))
    if pos.x>=goal_x and grounded:
        if collected.size()==fragments.size():
            paused=true
            phase_complete=true
            _clear_input()
            pause_button.visible=false
            phase_saved.emit(mini(5,phase+1))
            message.text=LESSONS[phase]+" — Fase concluída!"
            next_button.visible=true
            next_button.text="Finalizar aventura" if phase==5 else "Próxima fase"
        else:
            message.text="Faltam %d memórias. Volte à esquerda até encontrar os cristais dourados."%(fragments.size()-collected.size())
    _refresh()
func _enemy_position(i: int) -> Vector2:
    return enemies[i]+Vector2(sin(elapsed*2.0+float(i))*22.0,0)
func _advance() -> void:
    if not phase_complete:
        return
    if phase==5:
        _finish(true)
    else:
        phase+=1
        _load_phase()
func _finish(success: bool) -> void:
    if ended:
        return
    ended=true
    _clear_input()
    finished.emit(success,clampi(100-deaths*5,0,100) if success else 0)
func _paint() -> void:
    var factor:=minf(board.size.x/VIEW.x,board.size.y/VIEW.y)
    board.draw_set_transform((board.size-VIEW*factor)*0.5,0.0,Vector2.ONE*factor)
    var panorama: Texture2D=ART.PANORAMAS[phase]
    var tex_size:=panorama.get_size()
    var scale_factor:=maxf((VIEW.x+100.0)/tex_size.x,VIEW.y/tex_size.y)
    var crop:=VIEW/scale_factor
    var scroll:=clampf(camera_x/maxf(1.0,goal_x-700.0),0.0,1.0)
    var source:=Rect2(Vector2((tex_size.x-crop.x)*scroll,(tex_size.y-crop.y)*0.5),crop)
    board.draw_texture_rect_region(panorama,Rect2(Vector2.ZERO,VIEW),source)
    for i in range(platforms.size()):
        var p: Rect2=platforms[i]
        var x := p.position.x-camera_x
        if x+p.size.x<0.0 or x>VIEW.x:
            continue
        var kind := (i+phase)%3
        if i%4==2:
            _tile(3,Rect2(x,p.position.y,p.size.x,minf(58.0,p.size.y)))
        elif i%4==3:
            _tile(4,Rect2(x,p.position.y,p.size.x,minf(64.0,p.size.y)))
        else:
            var count := maxi(1,ceili(p.size.x/48.0))
            var w := p.size.x/float(count)
            for j in range(count):
                _tile(kind,Rect2(x+j*w,p.position.y,w,p.size.y))
        if i%3==0:
            _tile(7,Rect2(x+10,p.position.y-89,85,89),Color(0.85,0.79,0.95,0.85))
        elif i%3==1:
            _tile(5+i%2,Rect2(x+14,p.position.y-44,40,44))
        _tile(8,Rect2(x+p.size.x-35,p.position.y-22,30,22))
    for i in range(fragments.size()):
        if not i in collected:
            var p:=fragments[i]-Vector2(camera_x,0)
            p.y+=sin(elapsed*3.0+i)*3.0
            board.draw_circle(p,15,Color(1.0,0.76,0.3,0.18))
            ART.sprite(board,ART.MEMORY,Rect2(p-Vector2(14,18),Vector2(28,30)))
    for i in range(enemies.size()):
        if enemies[i].y<0.0: continue
        var p:=_enemy_position(i)-Vector2(camera_x,0)
        ART.sprite(board,ART.WATCHER,Rect2(p-Vector2(19,26),Vector2(38,37)))
    var cp:=checkpoint-Vector2(camera_x,0)
    board.draw_circle(cp-Vector2(0,26),22,Color(1.0,0.72,0.25,0.15))
    ART.sprite(board,ART.LANTERN,Rect2(cp-Vector2(13,49),Vector2(26,49)))
    _tile(9,Rect2(goal_x-camera_x-48,150,96,90))
    var p:=pos-Vector2(camera_x,0)
    var texture: Texture2D = _current_ghost_texture()
    var rect := Rect2(p-Vector2(26,46),Vector2(52,52))
    if facing_left:
        board.draw_set_transform((board.size-VIEW*factor)*0.5+Vector2(p.x*2.0*factor,0),0.0,Vector2(-factor,factor))
    var tint := Color.WHITE
    if invulnerable>0.0 and int(elapsed*12.0)%2!=0:
        tint.a=0.65
    board.draw_texture_rect(texture,rect,false,tint)
    board.draw_set_transform((board.size-VIEW*factor)*0.5,0.0,Vector2.ONE*factor)

func _load_ghost_art() -> void:
    ghost_frames=GHOST_HD.duplicate()

func _current_ghost_texture() -> Texture2D:
    var key := "idle"
    var frame := 0
    if defeat_timer>0.0:
        key="defeat"
        frame=clampi(int((0.72-defeat_timer)*9.0),0,5)
    elif invulnerable>0.65:
        key="hurt"
        frame=clampi(int((1.2-invulnerable)*9.0),0,4)
    elif not grounded:
        if vel.y<0.0:
            key="jump"
            frame=clampi(int((vel.y+365.0)/90.0),0,3)
        elif float_left>0.0 and (jump_held or Input.is_physical_key_pressed(KEY_SPACE)):
            key="float"
            frame=int(elapsed*9.0)
        else:
            key="fall"
    elif absf(vel.x)>8.0:
        key="run" if absf(vel.x)>185.0 else "walk"
        frame=int(elapsed*(14.0 if key=="run" else 9.0))
    var frames: Array = ghost_frames[key]
    return frames[frame%frames.size()]

func _load_terrain_art() -> void:
    terrain_art.clear()
    for i in range(TILE_NAMES.size()):
        var path := "res://assets/minigames/ghost/tiles/"+str(TILE_NAMES[i])+".png"
        if ResourceLoader.exists(path):
            var tex := load(path) as Texture2D
            if tex!=null:
                terrain_art.append(tex)
                continue
        var tile := AtlasTexture.new()
        tile.atlas=TILES_ATLAS
        tile.region=Rect2(i*32,0,32,32)
        tile.filter_clip=true
        terrain_art.append(tile)

func _tile(index: int, rect: Rect2, tint: Color = Color.WHITE) -> void:
    if index>=terrain_art.size():
        return
    board.draw_texture_rect(terrain_art[index],rect,false,tint)
