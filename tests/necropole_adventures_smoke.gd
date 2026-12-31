extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const MEM=preload("res://scripts/minigames/memorial_restoration.gd")
const CRYPT=preload("res://scripts/minigames/crypt_adventure.gd")
const DATA=preload("res://scripts/systems/crypt_routes.gd")
const EXP=preload("res://scripts/world/expansion_layout.gd")
const FACADE=preload("res://scripts/world/expansion_layer.gd")
const SAVE=preload("res://scripts/systems/save_store.gd")
const ROUTES:=["DDDDFRRRRRLUUUURRRR","RRRDDLDDLLRRRRUFURRRRUU","DDDDRRRRUFULUDRRRLUURRR"]
const DIRS:={"D":Vector2i.DOWN,"U":Vector2i.UP,"L":Vector2i.LEFT,"R":Vector2i.RIGHT,".":Vector2i.ZERO}
func _initialize() -> void: call_deferred("_run")
func _fail(message: String) -> void:
    push_error(message)
    quit(226)
func _layout(node: Node) -> bool:
    for child in node.get_children():
        if child is Control and child.is_visible_in_tree():
            var r: Rect2=child.get_global_rect()
            if not Rect2(0,0,1152,648).grow(1).encloses(r) or (child is Button and (r.size.x<40 or r.size.y<40)):
                print("Controle fora: ",child.name," ",r)
                return false
        if not _layout(child): return false
    return true
func _solve_mem(g: Control) -> bool:
    for i in range(3):
        g.tabs[i].pressed.emit()
        g.options[g.item()["answer"][i]].pressed.emit()
    return g.review() and g.accepted
func _route(g: Control,from: int=0,to: int=-1) -> bool:
    var seq: String=ROUTES[g.level]
    for i in range(from,seq.length() if to<0 else to):
        var c: String=seq[i]
        var result: bool=g.use_pumpkin() if c=="F" else g.step(DIRS[c])
        if not result:
            print("Passo falhou ",g.level," ",i," ",c," ",g.pos)
            return false
    return true
func _run() -> void:
    root.size=Vector2i(1152,648)
    if FACADE.FACADES.size()!=4 or CRYPT.ART.ART.size()!=9:
        _fail("Lote visual incompleto."); return
    var textures: Array=FACADE.FACADES.duplicate()
    textures.append_array(CRYPT.ART.ART.values())
    var seen: Dictionary={}
    for tex in textures:
        var img: Image=tex.get_image()
        if img.get_width()<100 or img.get_height()<100 or img.get_pixel(0,0).a!=0 or img.get_pixel(img.get_width()-1,img.get_height()-1).a!=0 or seen.has(tex.resource_path):
            _fail("Sprite sem margem/transparência ou repetido: "+tex.resource_path); return
        seen[tex.resource_path]=true
    for i in range(EXP.STATIONS.size()):
        var p: Vector2=EXP.STATIONS[i]["p"]
        if EXP.is_blocked(p) or not EXP.is_blocked(p+Vector2(-98,-5)) or not EXP.is_blocked(p+Vector2(75,15)):
            _fail("Acesso ou colisão dos ornamentos da fachada."); return
    for i in range(DATA.LEVELS.size()):
        for symbol in ["S","K","P","E"]:
            if DATA.positions(i,symbol).size()!=1:
                _fail("Mapa inválido: "+symbol); return
        for path in DATA.LEVELS[i]["patrols"]:
            for pair in path:
                if DATA.tile(i,Vector2i(pair[0],pair[1]))=="#":
                    _fail("Sombra atravessa parede."); return
    var m: Control=MEM.new()
    m.setup({"level":99,"field":99,"choices":[9,0,"2"],"accepted":true})
    root.add_child(m)
    await process_frame
    if m.level!=2 or m.field!=2 or m.choices!=[-1,0,-1] or m.accepted or not _layout(m):
        _fail("Memorial: checkpoint ou layout inválido."); return
    m.setup({"level":2})
    m.select_option(2)
    m.select_field(1)
    m.select_option(0)
    m.select_field(2)
    m.select_option(0)
    if m.review() or m.accepted:
        _fail("Ano não comprovado foi aprovado."); return
    m.select_option(2)
    if not m.review():
        _fail("Campo pendente válido foi rejeitado."); return
    m.queue_free()
    await process_frame
    var c: Control=CRYPT.new()
    c.setup({"level":0,"pos":[1,0],"checkpoint":[2,0],"lit":[-1,0,0,90],"charge":1,"frozen":4})
    root.add_child(c)
    await process_frame
    if c.pos!=Vector2i(1,1) or c.checkpoint!=Vector2i(1,1) or c.lit!=[0] or c.charge!=0 or c.frozen!=0 or not _layout(c):
        _fail("Cripta: checkpoint ou layout inválido."); return
    c.setup({"level":0,"pos":[8,1]})
    if c.step(Vector2i.RIGHT) or c.accepted:
        _fail("Portal abriu sem chave e lampiões."); return
    c.setup()
    var before: Vector2i=c.pos
    if c.step(Vector2i.UP) or c.pos!=before or c.step(Vector2i(1,1)):
        _fail("Colisão da cripta."); return
    var event:=InputEventKey.new()
    event.physical_keycode=KEY_DOWN
    event.pressed=true
    c._input(event)
    event.pressed=false
    c._input(event)
    if c.pos!=Vector2i(1,2) or not c.held.is_empty():
        _fail("Teclado da cripta."); return
    c._hold("down",true)
    c._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
    if not c.held.is_empty() or c.lit!=[1]:
        _fail("Toque ou perda de foco da cripta."); return
    # Prova contato e retorno, sem apagar a chave ou o lampião.
    c.setup({"level":0,"pos":[2,5],"checkpoint":[1,3],"lit":[1],"has_key":true,"shadow_tick":0})
    if not c.step(Vector2i.RIGHT) or c.pos!=Vector2i(1,3) or c.scares!=1 or not c.has_key or c.lit!=[1]:
        _fail("Retorno por sombra perdeu progresso."); return
    await process_frame
    if not _layout(c):
        _fail("Mensagem de contato fora da tela."); return
    c.queue_free()
    await process_frame
    var world: Node2D=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    world._close()
    var cash: int=world.money
    var rep: int=world.reputation
    var stage: int=world.stage
    var campaign: int=world.rooms.case_index
    var inventory: Dictionary=world.rooms.inventory.duplicate(true)
    var orders: Array=world.burial_queue.orders.duplicate(true)
    world._start_activity("crypt")
    if is_instance_valid(world.activity_layer):
        _fail("Cripta disponível antes do memorial."); return
    world._close()
    world.player.global_position=EXP.STATIONS[0]["p"]
    world._interact("exp_memorial")
    world._on_choice("activity_start_restore")
    await process_frame
    m=world.activity_layer.get_node("MemorialRestoration")
    if world.player.is_physics_processing() or not _layout(m):
        _fail("Entrada do memorial ou layout inválido."); return
    m.select_option(0)
    m.save_and_exit()
    await process_frame
    var cfg: ConfigFile=SAVE.read()["config"]
    var saved: Dictionary=cfg.get_value("save","practice_checkpoints",{})
    if saved["restore"]["choices"]!=[0,-1,-1] or world.expansion_done.get("restore",false) or world.money!=cash:
        _fail("Memorial parcial desbloqueou ou premiou."); return
    world._close()
    world._start_activity("restore")
    await process_frame
    m=world.activity_layer.get_node("MemorialRestoration")
    if m.choices!=[0,-1,-1] or not _solve_mem(m):
        _fail("Retomada do memorial."); return
    m.save_and_exit()
    await process_frame
    world._close()
    world._start_activity("restore")
    await process_frame
    m=world.activity_layer.get_node("MemorialRestoration")
    if not m.accepted or not m.review():
        _fail("Memorial aprovado não persistiu."); return
    for i in range(1,3):
        await process_frame
        if m.level!=i or not _layout(m) or not _solve_mem(m):
            _fail("Placa não jogável "+str(i)); return
        await process_frame
        if not _layout(m) or not m.review():
            _fail("Placa não avança."); return
    await process_frame
    if not world.expansion_done.get("restore",false) or world.expansion_done.get("crypt",false) or world.money!=cash+65 or not world.practice_note("restore").contains("Restaurador das Lembranças"):
        _fail("Progressão e reconhecimento do memorial."); return
    world._close()
    world.player.global_position=EXP.STATIONS[1]["p"]
    world._interact("exp_crypt")
    world._on_choice("activity_start_crypt")
    await process_frame
    c=world.activity_layer.get_node("CryptAdventure")
    if not _layout(c) or world.player.is_physics_processing() or not _route(c,0,5) or c.frozen!=4:
        _fail("Cripta, toque ou clarão não jogável."); return
    var snapshot: Dictionary=c.snapshot()
    c.save_and_exit()
    await process_frame
    if world.expansion_done.get("crypt",false) or world.money!=cash+65:
        _fail("Cripta incompleta premiada."); return
    world._close()
    world._start_activity("crypt")
    await process_frame
    c=world.activity_layer.get_node("CryptAdventure")
    if c.snapshot()!=snapshot or not _route(c,5) or not c.accepted or c.scares!=0:
        _fail("Retomada/solução da primeira ala."); return
    await process_frame
    if not _layout(c) or not c.advance():
        _fail("Portal fora da tela."); return
    for i in range(1,3):
        await process_frame
        if c.level!=i or not _layout(c) or not _route(c) or not c.accepted or c.scares!=0:
            _fail("Ala não jogável "+str(i)); return
        await process_frame
        if not _layout(c) or not c.advance():
            _fail("Ala não avança "+str(i)); return
    await process_frame
    if not world.expansion_done.get("crypt",false) or not EXP.available("nursery",world.expansion_done) or EXP.available("memorial_records",world.expansion_done) or world.money!=cash+65+80 or world.reputation!=mini(100,rep+2) or world.practice_checkpoints.has("restore") or world.practice_checkpoints.has("crypt") or world.stage!=stage or world.rooms.case_index!=campaign or world.rooms.inventory!=inventory or world.burial_queue.orders!=orders:
        _fail("Ordem, prêmio ou campanha indevidamente alterados."); return
    world._close()
    world._start_activity("crypt")
    await process_frame
    world._activity_finished(true,100,"crypt")
    if world.money!=cash+145:
        _fail("Prêmio da cripta duplicou."); return
    world.set_process(false)
    world.lobby_music.stop()
    world.lobby_music.stream=null
    await create_timer(0.2).timeout
    world.queue_free()
    await process_frame
    print("Necrópole: 13 sprites, três placas, três alas, portais, clarão, retorno, checkpoints, prêmios e cadeia preservada.")
    quit()
