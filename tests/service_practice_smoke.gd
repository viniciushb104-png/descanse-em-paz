extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const STORE=preload("res://scripts/systems/save_store.gd")
const HOSPITAL=preload("res://scripts/minigames/hospital_handoff.gd")
const PREP=preload("res://scripts/minigames/prep_bench.gd")
const ART=preload("res://scripts/world/service_room_art.gd")
const CATALOG=preload("res://scripts/world/interior_catalog.gd")

func _initialize()->void: call_deferred("_run")
func _fail(words: String)->void:
    push_error(words)
    quit(232)

func _layout(node: Node)->bool:
    for child in node.get_children():
        if child is Button and child.is_visible_in_tree():
            var r: Rect2=child.get_global_rect()
            if r.size.x<40 or r.size.y<40 or not Rect2(0,0,1152,648).grow(1).encloses(r):
                print("Controle fora: ",child.text," ",r)
                return false
        if not _layout(child): return false
    return true

func _visit(game: Node2D,key: String)->void:
    game._close()
    if game.rooms.inside(): game.rooms.leave()
    game.rooms.enter(key)
    game._close()

func _route(g: Control,dirs: String)->bool:
    var map: Dictionary={"D":Vector2i.DOWN,"U":Vector2i.UP,"L":Vector2i.LEFT,"R":Vector2i.RIGHT}
    for letter in dirs:
        if not g.move_to(g.cell+map[letter]): return false
    return true

func _run()->void:
    STORE.clear()
    root.size=Vector2i(1152,648)
    var seen: Dictionary={}
    for folder in ["res://assets/interiors/service_refined/","res://assets/minigames/service_practice/"]:
        for f in DirAccess.get_files_at(folder):
            if not f.ends_with(".png"): continue
            var tex: Texture2D=load(folder+f)
            var img:=tex.get_image()
            if img.get_pixel(0,0).a!=0 or img.get_used_rect().size.x<30:
                _fail("Recorte inválido "+f); return
            seen[hash(img.get_data())]=true
    if seen.size()!=18:
        _fail("Arte incompleta ou duplicada."); return
    var game: Node2D=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    for key in ["hospital","preparo","garagem"]:
        _visit(game,key)
        var room: Node2D=game.get_node("InteriorLayer/RoomArtwork")
        var id: String=ART.CONFIG[key]["agent"]
        room._animate_agent(0,ART.AGENT_FEET+Vector2(-65,0))
        if not room.agent_visual["sprite"].texture.resource_path.ends_with(id+"_side.png"):
            _fail("Perfil faltando "+key); return
        room._animate_agent(0,ART.AGENT_FEET+Vector2(0,-65))
        if not room.agent_visual["sprite"].texture.resource_path.ends_with(id+"_back.png"):
            _fail("Costas faltando "+key); return
        for point in CATALOG.points(key):
            if not game.can_player_stand(point["p"]) or game.rooms.nearest(point["p"]).get("id")!=point["id"]:
                _fail("Ponto inacessível "+str(point)); return
    game.stage=5
    _visit(game,"hospital")
    var cash: int=game.money
    var reputation: int=game.reputation
    var compliance: int=game.compliance
    var cases: int=game.rooms.case_index
    var stock: Dictionary=game.rooms.inventory.duplicate(true)
    var ticket: int=game.rooms.ticket_step
    var cultural: int=game.rooms.open_day_step
    game.rooms.interact("catalog")
    if not game.dialogue_open:
        _fail("Balcão da ficha inacessível."); return
    game._on_choice("activity_start_handoff")
    await process_frame
    await process_frame
    var hospital: Control=game.activity_layer.get_node("HospitalHandoff")
    if not _layout(hospital) or hospital.advance_button.disabled!=true or hospital.move_to(Vector2i(5,1)) or hospital.move_to(Vector2i(1,0)):
        _fail("Percurso inicial ou layout inválido."); return
    if not _route(hospital,"DD") or not hospital.held or hospital.delivered:
        _fail("Ficha não foi recolhida."); return
    hospital.save_exit()
    game.queue_free()
    await process_frame
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game._on_choice("activity_start_handoff")
    await process_frame
    hospital=game.activity_layer.get_node("HospitalHandoff")
    if hospital.cell!=Vector2i(1,3) or not hospital.held or hospital.delivered:
        _fail("Checkpoint hospitalar não restaurado."); return
    if not _route(hospital,"UURRDRRU") or not hospital.delivered:
        _fail("Primeiro percurso não chegou ao destino."); return
    hospital.advance()
    await process_frame
    if hospital.level!=1 or hospital.held or not _route(hospital,"DDLLULLU") or not hospital.delivered:
        _fail("Segundo percurso sem solução."); return
    hospital.advance()
    if not game.practice_mastery.has("handoff") or game.practice_checkpoints.has("handoff") or game.stage!=5 or game.money!=cash or game.reputation!=reputation or game.compliance!=compliance:
        _fail("Treino hospitalar alterou campanha/economia."); return
    game._on_choice("service_hospital_return")
    if not game.dialog_title.text.contains("Penelope"):
        _fail("Retorno à campanha hospitalar não abriu Penélope."); return
    _visit(game,"preparo")
    game.stage=8
    game.rooms.interact("prep_inventory")
    game._on_choice("activity_start_prep_bench")
    await process_frame
    await process_frame
    var prep: Control=game.activity_layer.get_node("PrepBench")
    if not _layout(prep) or not prep.select_card(0) or prep.place((int(prep.items()[0]["bin"])+1)%3) or not prep.placed.is_empty():
        _fail("Layout da bancada ou rejeição incorreta."); return
    var data: Dictionary={"owner":prep.get_instance_id(),"level":0,"item":0}
    var target: Button=prep.bins[int(prep.items()[0]["bin"])]
    if not target._can_drop_data(Vector2.ZERO,data):
        _fail("Arraste inválido."); return
    target._drop_data(Vector2.ZERO,data)
    if prep.placed.size()!=1 or prep.valid_drag(data):
        _fail("Objeto duplicado."); return
    prep.save_exit()
    game._close()
    game._on_choice("activity_start_prep_bench")
    await process_frame
    prep=game.activity_layer.get_node("PrepBench")
    if prep.placed.size()!=1:
        _fail("Bancada não restaurada."); return
    for level in range(2):
        for i in range(6):
            if prep.placed.has(i): continue
            prep.select_card(i)
            if not prep.place(int(prep.items()[i]["bin"])):
                _fail("Objetos não encaixam."); return
        prep.advance()
        await process_frame
    if not game.practice_mastery.has("prep_bench") or game.practice_checkpoints.has("prep_bench") or game.stage!=8 or game.money!=cash or game.reputation!=reputation or game.compliance!=compliance or game.rooms.case_index!=cases or game.rooms.inventory!=stock or game.rooms.ticket_step!=ticket or game.rooms.open_day_step!=cultural:
        _fail("Maquete alterou o expediente."); return
    game.queue_free()
    await process_frame
    STORE.clear()
    print("SERVIÇOS REFINADOS OK: 18 PNGs, poses, acesso, dois percursos, duas bancadas, arraste, retomada, diário e campanha preservada.")
    quit(0)
