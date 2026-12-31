extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const FLEET=preload("res://scripts/minigames/fleet_workshop.gd")
const DATA=preload("res://scripts/systems/workshop_cases.gd")
const SAVE=preload("res://scripts/systems/save_store.gd")
const EXPECTED := [0,2,3,0]

func _initialize() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    push_error(message)
    quit(224)

func _layout(node: Node) -> bool:
    for child in node.get_children():
        if child is Button and child.is_visible_in_tree():
            var r: Rect2=child.get_global_rect()
            if not Rect2(0,0,1152,648).grow(1).encloses(r) or r.size.x<40 or r.size.y<40:
                print("Controle fora: ",child.text," ",r)
                return false
        if not _layout(child): return false
    return true

func _markers(g: Control) -> bool:
    var board: Rect2=g.board.get_global_rect()
    for b in g.marker_buttons:
        if not board.grow(1).encloses(b.get_global_rect()): return false
    return true

func _solve(g: Control) -> bool:
    for i in range(DATA.ZONES.size()):
        if i in g.reports: continue
        g.marker_buttons[i].pressed.emit()
        var id: String=DATA.ZONES[i]["tool"]
        g.tool_buttons[id].pressed.emit()
        if not i in g.observed:
            g.scan_button.pressed.emit()
            if DATA.ZONES[i]["timed"] and not g.assisted:
                if not g.scanning: print("Medidor não iniciou: ",i); return false
                for tick in range(150):
                    if g.meter_in_zone(): break
                    g.advance_meter(0.02)
                if not g.meter_in_zone():
                    print("Medidor sem janela: ",g.level," ",i); return false
                g.scan_button.pressed.emit()
            if not i in g.observed: print("Pista ausente: ",i); return false
        var hold: bool=g.item()["clues"][i][1]
        if hold: g.hold_button.pressed.emit()
        else: g.ok_button.pressed.emit()
        if not i in g.reports or g.reports[i]!=hold:
            print("Relatório inválido: ",g.level," ",i); return false
    return g.complete() and g.reports.values().count(true)==EXPECTED[g.level]

func _run() -> void:
    root.size=Vector2i(1152,648)
    if DATA.CASES.size()!=4 or DATA.ZONES.size()!=6 or DATA.TOOLS.size()!=4 or FLEET.ART.size()!=10:
        _fail("Casos, ferramentas ou arte incompletos."); return
    var paths: Dictionary={}
    for id in FLEET.ART:
        var tex: Texture2D=FLEET.ART[id]
        var img:=tex.get_image()
        if img.get_width()<65 or img.get_pixel(0,0).a>0 or img.get_pixel(img.get_width()-1,img.get_height()-1).a>0 or paths.has(tex.resource_path):
            _fail("Sprite inválido: "+id); return
        paths[tex.resource_path]=true
    for i in range(DATA.CASES.size()):
        if DATA.CASES[i]["clues"].size()!=6 or DATA.needs_review(i)!=(EXPECTED[i]>0):
            _fail("Cenário inconsistente."); return
    var g: Control=FLEET.new()
    g.setup({"level":2,"zone":99,"tool":"inventado","observed":[0,1,99,1],"reports":{0:true,1:true,99:true},"accepted":true})
    root.add_child(g)
    await process_frame
    g.set_process(false)
    if g.zone!=0 or g.tool!="lamp" or g.observed!=[0,1] or g.reports!={1:true} or g.accepted or not _layout(g) or not _markers(g):
        _fail("Validação do checkpoint ou layout inicial."); return
    g.setup()
    if g.classify(false) or g.close_inspection(false):
        _fail("Veículo liberado sem conferir."); return
    g.select_tool("scanner")
    if g.inspect() or not g.observed.is_empty():
        _fail("Ferramenta errada revelou pista."); return
    var key:=InputEventKey.new()
    key.pressed=true
    key.physical_keycode=KEY_2
    g._input(key)
    key.physical_keycode=KEY_W
    g._input(key)
    key.physical_keycode=KEY_SPACE
    g._input(key)
    await process_frame
    if not g.scanning or not _layout(g) or not _markers(g):
        _fail("Captura manual (teclado) ou layout do medidor falhou."); return
    if g.inspect():
        _fail("Capturou marcador fora da faixa."); return
    g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
    if g.scanning or 1 in g.observed:
        _fail("Perda de foco não interrompeu leitura."); return
    g.inspect()
    for tick in range(150):
        if g.meter_in_zone(): break
        g.advance_meter(0.02)
    if not g.inspect() or not 1 in g.observed or g.classify(true) or not g.classify(false):
        _fail("Captura/diagnóstico da roda inválido."); return
    g.select_zone(2)
    g.select_tool("scanner")
    g.toggle_assist()
    if not g.inspect() or g.scanning or not 2 in g.observed or not g.classify(false):
        _fail("Modo assistido não funcionou."); return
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
    var inventory: Dictionary=world.rooms.inventory.duplicate(true)
    var orders: Array=world.burial_queue.orders.duplicate(true)
    var driving_done: bool=world.driving_completed
    var compliance: int=world.compliance
    world.rooms.room="garagem"
    world.rooms.apply_room()
    world.rooms.interact("service_vehicle")
    var entry: Button
    for b in world.options_box.get_children():
        if b is Button and b.text.contains("Oficina da Última Viagem"): entry=b
    if not is_instance_valid(entry):
        _fail("Oficina ausente do carro de Arquimedes."); return
    entry.pressed.emit()
    await process_frame
    g=world.activity_layer.get_node("FleetWorkshop")
    g.set_process(false)
    if world.player.is_physics_processing() or not _layout(g) or not _markers(g):
        _fail("Interface da garagem ou pausa de mundo falhou."); return
    g.inspect()
    g.classify(false)
    g.save_and_exit()
    await process_frame
    var cfg: ConfigFile=SAVE.read()["config"]
    var saved: Dictionary=cfg.get_value("save","practice_checkpoints",{})
    if saved["workshop"]["reports"]!={0:false} or world.money!=cash or not world.player.is_physics_processing():
        _fail("Checkpoint parcial ou retorno inválido."); return
    world._close()
    world._start_activity("workshop")
    await process_frame
    g=world.activity_layer.get_node("FleetWorkshop")
    g.set_process(false)
    if g.reports!={0:false} or not _solve(g):
        _fail("Primeira inspeção não jogável após retomada."); return
    await process_frame
    if not _layout(g) or g.close_inspection(true) or not g.close_inspection(false):
        _fail("Liberação simulada incorreta."); return
    g.save_and_exit()
    await process_frame
    world._close()
    world._start_activity("workshop")
    await process_frame
    g=world.activity_layer.get_node("FleetWorkshop")
    g.set_process(false)
    if not g.accepted:
        _fail("Decisão aprovada não persistiu."); return
    g.next_button.pressed.emit()
    for level in range(1,4):
        await process_frame
        if g.level!=level or not _layout(g) or not _markers(g) or not _solve(g):
            _fail("Veículo não jogável: "+str(level)); return
        await process_frame
        var retain:=DATA.needs_review(level)
        if not _layout(g) or g.close_inspection(not retain):
            _fail("Decisão incorreta aceita ou layout final."); return
        if retain: g.retain_button.pressed.emit()
        else: g.release_button.pressed.emit()
        if not g.accepted:
            _fail("Decisão correta não registrada."); return
        await process_frame
        if not _layout(g):
            _fail("Próxima atividade fora do layout."); return
        g.next_button.pressed.emit()
    await process_frame
    if world.money!=cash+45 or world.reputation!=mini(100,rep+1) or world.practice_checkpoints.has("workshop") or not world.practice_note("workshop").contains("Guardião da Frota") or world.stage!=stage or world.rooms.case_index!=campaign or world.rooms.inventory!=inventory or world.burial_queue.orders!=orders or world.driving_completed!=driving_done or world.compliance!=compliance:
        _fail("Prêmio ou campanha modificada fora do treino."); return
    var drive: Button
    for b in world.options_box.get_children():
        if b is Button and b.text.contains("Treinar translado (opcional)"): drive=b
    if not is_instance_valid(drive):
        _fail("Ligação opcional ao translado ausente."); return
    drive.pressed.emit()
    await process_frame
    if not is_instance_valid(world.driving_layer) or world.driving_job:
        _fail("Oficina abriu uma viagem remunerada em vez de treino."); return
    world._driving_finished(false,0)
    await process_frame
    if world.money!=cash+45 or world.driving_completed!=driving_done:
        _fail("Treino cancelado alterou campanha."); return
    world._close()
    world._start_activity("workshop")
    await process_frame
    world._activity_finished(true,100,"workshop")
    if world.money!=cash+45 or world.reputation!=mini(100,rep+1):
        _fail("Prêmio repetido no mesmo dia."); return
    world.set_process(false)
    world.lobby_music.stop()
    world.lobby_music.stream=null
    await create_timer(0.15).timeout
    world.queue_free()
    await process_frame
    await process_frame
    print("Oficina OK: quatro veículos, 24 pontos, ferramentas, medidor manual, assistência, foco, inspeção, revisão, salva/retoma, prêmio único, translado opcional e nove sprites.")
    quit(0)
