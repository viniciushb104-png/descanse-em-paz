extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const GARDEN=preload("res://scripts/minigames/garden_keepers.gd")
const DATA=preload("res://scripts/systems/garden_maps.gd")
const MOTION=preload("res://scripts/systems/pumpkin_motion.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error(reason)
    quit(221)

func _layout(node: Node) -> bool:
    for child in node.get_children():
        if child is Button and child.visible:
            var r: Rect2=child.get_global_rect()
            if not Rect2(0,0,1152,648).grow(1).encloses(r) or r.size.y<40:
                print(child.text," fora: ",r)
                return false
        if not _layout(child): return false
    return true

func _path(g: Control,goal: Vector2i) -> Array[Vector2i]:
    var start: Vector2i=g.tile_at(g.position_in_map)
    var queue: Array[Vector2i]=[start]
    var seen: Dictionary={start:start}
    var head:=0
    while head<queue.size():
        var p: Vector2i=queue[head]
        head+=1
        if p==goal:
            var path: Array[Vector2i]=[goal]
            while path[0]!=start: path.push_front(seen[path[0]])
            return path
        for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
            var n: Vector2i=p+d
            if g.tile_free(n) and not seen.has(n):
                seen[n]=p
                queue.append(n)
    return []

func _advance(g: Control,destination: Vector2) -> bool:
    var path:=_path(g,g.tile_at(destination))
    if path.is_empty(): return false
    for tile in path:
        var target: Vector2=g.center(tile)
        for i in range(40):
            if g.state=="won": return true
            var d: Vector2=target-g.position_in_map
            if d.length()<9.0: break
            g.tick(0.05,d)
        if g.position_in_map.distance_to(target)>12.0: return false
    for i in range(12):
        if g.state=="won": return true
        var d: Vector2=destination-g.position_in_map
        if d.length()<9.0: break
        g.tick(0.05,d)
    return g.position_in_map.distance_to(destination)<14.0 or g.state=="won"

func _wait_fx(g: Control) -> void:
    for i in range(9): g.tick(0.05,Vector2.ZERO)

func _solve(g: Control) -> bool:
    if g.state!="playing": g.action()
    g.tool=0
    for i in range(g.leaves.size()):
        if i in g.swept: continue
        if not _advance(g,g.leaves[i]): return false
        _wait_fx(g)
        g.pulse()
        if not i in g.swept: print("Falha folhas ",g.level," ",i); return false
    g.tool=1
    for i in range(g.beds.size()):
        if i in g.watered: continue
        if g.water==0:
            if not _advance(g,g.fountain): return false
            _wait_fx(g)
            g.pulse()
            if g.water!=2: print("Falha fonte"); return false
        if not _advance(g,g.beds[i]): return false
        _wait_fx(g)
        g.pulse()
        if not i in g.watered: print("Falha flores ",g.level," ",i); return false
    g.tool=2
    for i in range(g.creatures.size()):
        var c: Dictionary=g.creatures[i]
        for attempt in range(30):
            if c["state"]!="wild": break
            _wait_fx(g)
            var target: Vector2=c["pos"]
            _advance(g,target)
            if g.position_in_map.distance_to(c["pos"])<=g.RANGE and g.has_line(g.position_in_map,c["pos"]): g.pulse()
        if c["state"]=="wild": print("Falha convite ",g.level," ",i); return false
    for i in range(1200):
        if g.all_done(): break
        g.tick(0.05,Vector2.ZERO)
    if not g.all_done(): print("Falha retorno ",g.level," ",g.creatures); return false
    return _advance(g,g.gate) and g.state=="won"

func _run() -> void:
    root.size=Vector2i(1152,648)
    if MOTION.POSES.size()!=9 or MOTION.frame_name("voo",0)==MOTION.frame_name("voo",0.26):
        _fail("Atlas de animação incompleto."); return
    for key in MOTION.POSES:
        var tex: Texture2D=MOTION.POSES[key]
        var img:=tex.get_image()
        if img.get_size()!=Vector2i(256,256) or img.get_pixel(0,0).a>0 or img.get_pixel(255,255).a>0 or img.get_used_rect().size.x<100:
            _fail("Sprite com formato/transparência incorretos: "+key); return
    for data in DATA.LEVELS:
        if data["rows"].size()!=10:
            _fail("Mapa não tem dez linhas."); return
        for line in data["rows"]:
            if str(line).length()!=18:
                _fail("Mapa não tem dezoito colunas: "+str(line)); return
    var g: Control=GARDEN.new()
    g.setup({"level":99,"swept":[-1,99,0,0],"watered":"inválido","pos":[-100,100],"water":99})
    root.add_child(g)
    await process_frame
    g.set_physics_process(false)
    if g.level!=2 or g.swept!=[0] or g.water!=2 or g.position_in_map!=g.spawn or not _layout(g):
        _fail("Validação do checkpoint/layout falhou."); return
    g.setup()
    g.action()
    if g.can_stand(g.center(Vector2i(0,0))) or g.all_done():
        _fail("Colisão/portão inicial inválidos."); return
    var old: Vector2=g.position_in_map
    g.pulse()
    if not g.swept.is_empty():
        _fail("Usou ferramenta longe do objetivo."); return
    var touch:=InputEventScreenTouch.new()
    touch.pressed=true
    touch.index=0
    touch.position=g.direction_buttons["right"].get_global_rect().get_center()
    g._input(touch)
    g.tick(0.05,g.input_direction())
    if g.position_in_map.x<=old.x:
        _fail("Direcional falhou."); return
    g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
    if g.state!="paused" or g.input_direction()!=Vector2.ZERO:
        _fail("Pausa não limpa controles."); return
    g.action()
    if not _advance(g,g.leaves[0]):
        _fail("Primeiras folhas inacessíveis."); return
    g.pulse()
    var snap: Dictionary=g.snapshot()
    g.setup(snap)
    if g.swept!=[0] or g.position_in_map.distance_to(Vector2(snap["pos"][0],snap["pos"][1]))>0.1:
        _fail("Retomada parcial falhou."); return
    g.queue_free()
    await process_frame
    var world: Node2D=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    world._close()
    var cash: int=world.money
    var rep: int=world.reputation
    var stage: int=world.stage
    var campaign: int=world.rooms.case_index
    var stock: Dictionary=world.rooms.inventory.duplicate(true)
    world._activity_menu()
    var entry: Button
    for b in world.options_box.get_children():
        if b is Button and b.text.contains("Guardiões do Jardim"): entry=b
    if not is_instance_valid(entry):
        _fail("Jardim ausente do Diário."); return
    entry.pressed.emit()
    await process_frame
    g=world.activity_layer.get_node("GardenKeepers")
    g.set_physics_process(false)
    if world.player.is_physics_processing() or not _layout(g) or not _solve(g):
        _fail("Quadra 1 não jogável."); return
    g.save_and_exit()
    await process_frame
    if world.practice_checkpoints.get("garden",{}).get("level",-1)!=1 or world.money!=cash or not world.player.is_physics_processing():
        _fail("Checkpoint de saída ou retorno inválido."); return
    world._close()
    world._start_activity("garden")
    await process_frame
    g=world.activity_layer.get_node("GardenKeepers")
    g.set_physics_process(false)
    if g.level!=1 or not _solve(g):
        _fail("Quadra 2 não jogável após retomada."); return
    g.action()
    await process_frame
    if not _layout(g) or not _solve(g):
        _fail("Quadra 3 não jogável."); return
    g.action()
    await process_frame
    if world.money!=cash+35 or world.reputation!=mini(100,rep+1) or world.practice_checkpoints.has("garden") or world.practice_mastery.get("garden",{}).get("best")!=100 or not world.practice_note("garden").contains("Guardião dos Jardins"):
        _fail("Reconhecimento ou prêmio incorreto."); return
    world._close()
    world._start_activity("garden")
    await process_frame
    world._activity_finished(true,100,"garden")
    if world.money!=cash+35 or world.reputation!=mini(100,rep+1) or world.stage!=stage or world.rooms.case_index!=campaign or world.rooms.inventory!=stock:
        _fail("Pagamento repetido ou mudança da campanha."); return
    world.set_process(false)
    world.lobby_music.stop()
    world.lobby_music.stream=null
    await create_timer(0.15).timeout
    world.queue_free()
    await process_frame
    await process_frame
    print("Jardim: 3 quadras jogadas com colisões, ferramentas, retorno de criaturas, 9 poses, toque/direcional, pausa, retomada e prêmio único.")
    quit(0)
