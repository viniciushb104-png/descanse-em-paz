extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const PLANNER=preload("res://scripts/minigames/ceremony_planner.gd")
const DATA=preload("res://scripts/systems/ceremony_plans.gd")
const WAKE=preload("res://scripts/systems/wake_ceremony.gd")
const SAVE=preload("res://scripts/systems/save_store.gd")
const COFFINS=preload("res://scripts/systems/coffin_catalog.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    push_error(message)
    quit(225)

func _layout(node: Node) -> bool:
    for child in node.get_children():
        if child is Control and child.is_visible_in_tree():
            var r: Rect2=child.get_global_rect()
            if not Rect2(0,0,1152,648).grow(1).encloses(r) or (child is Button and (r.size.x<40 or r.size.y<40)):
                print("Controle fora: ",child.name," ",r)
                return false
        if not _layout(child): return false
    return true

func _solve(g: Control) -> bool:
    var expected: Array=WAKE.profile(str(g.order["id"]))["values"]
    for i in range(5):
        g.tabs[i].pressed.emit()
        if g.category!=i or not g.option_buttons[expected[i]].visible: return false
        g.option_buttons[expected[i]].pressed.emit()
        if g.choices.get(WAKE.KEYS[i],-1)!=expected[i] or g.preview.choices!=g.choices: return false
    return g.checks().is_empty()

func _entry(world: Node2D, label: String) -> Button:
    for b in world.options_box.get_children():
        if b is Button and b.text.contains(label): return b
    return null

func _run() -> void:
    root.size=Vector2i(1152,648)
    if DATA.REHEARSALS.size()!=4 or DATA.sanitize({"chairs":3,"music":2,"flowers":-1,"light":"1","unknown":0})!={"music":2}:
        _fail("Ensaio ou validação inválida."); return
    var g: Control=PLANNER.new()
    g.setup({"level":99,"choices":{"music":2,"chairs":99},"category":99,"accepted":true})
    root.add_child(g)
    await process_frame
    if g.level!=3 or g.category!=4 or g.choices!={"music":2} or g.accepted or not _layout(g):
        _fail("Checkpoint inválido ou layout inicial."); return
    g.setup()
    if g.review() or g.accepted:
        _fail("Ensaio aprovado sem pedidos."); return
    var key:=InputEventKey.new()
    key.pressed=true
    key.physical_keycode=KEY_3
    g._input(key)
    key.physical_keycode=KEY_E
    g._input(key)
    if g.category!=2 or g.choices.get("music",-1)!=2 or g.listen_button.disabled:
        _fail("Teclado ou audição indisponível."); return
    g.toggle_audition()
    if not g.audition_on:
        _fail("Audição não ativada."); return
    g.select_option(3)
    if g.audition_on or g.audio.playing or not g.listen_button.disabled:
        _fail("Silêncio não interrompeu audição."); return
    g.select_option(2)
    g.toggle_audition()
    g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
    if g.audition_on or g.audio.playing:
        _fail("Audição não interrompida."); return
    g.clear_selection()
    if g.choices.has("music") or not g.listen_button.disabled:
        _fail("Deseleção ou audição inválida."); return
    g.queue_free()
    await process_frame
    var world: Node2D=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    world._close()
    if not world.burial_queue.enqueue("case_5","Sr. Gil","N-01",world.day,true,true,COFFINS.snapshot("serenidade")):
        _fail("Ordem de teste ausente."); return
    var prior: Dictionary=world.burial_queue.pending()["progress"]
    prior["wake"]=WAKE.new_state()
    prior["wake"]["choices"]={"flowers":2}
    prior["mistakes"]=3
    world.burial_queue.update_progress("case_5",prior)
    var pending: Dictionary=world.burial_queue.pending()
    var cash: int=world.money
    var rep: int=world.reputation
    var stage: int=world.stage
    var case_index: int=world.rooms.case_index
    var inventory: Dictionary=world.rooms.inventory.duplicate(true)
    var compliance: int=world.compliance
    world.rooms.room="chapel"
    world.rooms.apply_room()
    world.rooms.chapel_attendant()
    var entry:=_entry(world,"Planejar visualmente")
    if entry==null:
        _fail("Planejador ausente de Anselmo."); return
    entry.pressed.emit()
    await process_frame
    g=world.activity_layer.get_node("CeremonyPlanner")
    if g.practice or g.choices!={"flowers":2} or world.player.is_physics_processing() or not _layout(g):
        _fail("Ordem, interface ou controle do mundo inválidos."); return
    g.select_category(1)
    g.select_option(3)
    if world.burial_queue.pending()!=pending or g.review():
        _fail("Mudança prematura ou conferência incompleta."); return
    g.exit_button.pressed.emit()
    await process_frame
    if world.burial_queue.pending()!=pending or not world.player.is_physics_processing():
        _fail("Cancelamento alterou ordem."); return
    world.rooms.wake_interact("wake_family")
    entry=_entry(world,"Planejar visualmente")
    if entry==null:
        _fail("Planejador ausente da família."); return
    entry.pressed.emit()
    await process_frame
    g=world.activity_layer.get_node("CeremonyPlanner")
    g.select_category(1)
    g.select_option(3)
    g.save_button.pressed.emit()
    await process_frame
    pending["progress"]["wake"]["choices"]["light"]=3
    if world.burial_queue.pending()!=pending or world.money!=cash or world.reputation!=rep or not world.player.is_physics_processing():
        _fail("Rascunho alterou outros campos."); return
    var cfg: ConfigFile=SAVE.read()["config"]
    var saved_orders: Array=cfg.get_value("save","burial_orders",[])
    if saved_orders[0]!=pending or world.rooms.apply_ceremony_plan("case_5",{"music":3},{"flowers":2}) or world.rooms.apply_ceremony_plan("case_1",{},pending["progress"]["wake"]["choices"]) or world.rooms.apply_ceremony_plan("case_5",{"chairs":9},pending["progress"]["wake"]["choices"]):
        _fail("Persistência ou proteção de versão falhou."); return
    world._close()
    world._start_ceremony_plan()
    await process_frame
    g=world.activity_layer.get_node("CeremonyPlanner")
    if not _solve(g) or not g.review():
        _fail("Planejador real não completável."); return
    await process_frame
    pending=world.burial_queue.pending()
    if not WAKE.ready(pending) or WAKE.done(pending) or WAKE.state(pending)["received"] or WAKE.state(pending)["farewell"] or pending["progress"]["mistakes"]!=3:
        _fail("Planejador avançou etapas indevidas."); return
    world._close()
    world.rooms.wake_choice("wake_receive")
    pending=world.burial_queue.pending()
    world._start_ceremony_plan()
    if is_instance_valid(world.activity_layer) or not WAKE.state(pending)["received"] or world.rooms.apply_ceremony_plan("case_5",{},WAKE.state(pending)["choices"]):
        _fail("Cerimônia recebida aceitou alterações."); return
    world.rooms.chapel_attendant()
    entry=_entry(world,"O Último Adeus — ensaio")
    if entry==null:
        _fail("Ensaio ausente de Anselmo."); return
    entry.pressed.emit()
    await process_frame
    g=world.activity_layer.get_node("CeremonyPlanner")
    g.select_option(0)
    g.save_and_exit()
    await process_frame
    cfg=SAVE.read()["config"]
    var saved: Dictionary=cfg.get_value("save","practice_checkpoints",{})
    if saved["ceremony"]["choices"]!={"flowers":0} or world.burial_queue.pending()!=pending or world.money!=cash:
        _fail("Checkpoint parcial ou independência da ordem falhou."); return
    world._close()
    world._start_activity("ceremony")
    await process_frame
    g=world.activity_layer.get_node("CeremonyPlanner")
    if g.choices!={"flowers":0} or not _solve(g) or not g.review():
        _fail("Retomada não jogável."); return
    await process_frame
    if not _layout(g) or not g.accepted:
        _fail("Aprovação ou layout inválido."); return
    g.save_and_exit()
    await process_frame
    world._close()
    world._start_activity("ceremony")
    await process_frame
    g=world.activity_layer.get_node("CeremonyPlanner")
    if not g.accepted:
        _fail("Aprovação não persistiu."); return
    g.review()
    for i in range(1,DATA.REHEARSALS.size()):
        await process_frame
        if g.level!=i or not _layout(g) or not _solve(g) or not g.review():
            _fail("Ensaio não jogável "+str(i)); return
        await process_frame
        if not _layout(g) or not g.review():
            _fail("Interface ou avanço do ensaio "+str(i)); return
    await process_frame
    if world.money!=cash+45 or world.reputation!=mini(100,rep+1) or world.practice_checkpoints.has("ceremony") or not world.practice_note("ceremony").contains("Guardião das Memórias") or world.burial_queue.pending()!=pending or world.rooms.inventory!=inventory or world.stage!=stage or world.rooms.case_index!=case_index or world.compliance!=compliance:
        _fail("Reconhecimento, prêmio ou campanha inválidos."); return
    world._close()
    world._start_activity("ceremony")
    await process_frame
    world._activity_finished(true,100,"ceremony")
    if world.money!=cash+45 or world.reputation!=mini(100,rep+1):
        _fail("Recompensa repetida."); return
    world.set_process(false)
    world.lobby_music.stop()
    world.lobby_music.stream=null
    world.chapel_music.stop()
    world.chapel_music.stream=null
    await create_timer(0.2).timeout
    world.queue_free()
    await process_frame
    print("O Último Adeus: quatro ensaios, maquete, teclado, rascunho, cancelamento, autorização independente, checkpoint e prêmio diário OK.")
    quit()
