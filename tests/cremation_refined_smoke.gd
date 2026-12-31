extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const ART=preload("res://scripts/world/service_room_art.gd")
const RECORD=preload("res://scripts/minigames/cremation_records.gd")
const CATALOG=preload("res://scripts/world/interior_catalog.gd")
const URNS=preload("res://scripts/systems/urn_catalog.gd")
const STORY=preload("res://scripts/systems/cremation_story.gd")
const STORE=preload("res://scripts/systems/save_store.gd")
var score := -1

func _initialize() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    push_error(message)
    quit(231)

func _visit(game: Node2D, key: String) -> void:
    game._close()
    if game.rooms.inside(): game.rooms.leave()
    game.rooms.enter(key)
    game._close()

func _run() -> void:
    STORE.clear()
    root.size=Vector2i(1152,648)
    var pngs: Array[String]=[]
    for dir in ["res://assets/interiors/crematory/refined/","res://assets/minigames/cremation/"]:
        for file in DirAccess.get_files_at(dir):
            if file.ends_with(".png"): pngs.append(dir+file)
    if pngs.size()!=14:
        _fail("14 sprites esperados."); return
    var sizes: Dictionary={}
    for path in pngs:
        var tex: Texture2D=load(path)
        var img:=tex.get_image()
        if img==null or img.get_pixel(0,0).a!=0.0 or img.get_used_rect().size.x<20:
            _fail("Sprite sem recorte válido "+path); return
        sizes[hash(img.get_data())]=true
    if sizes.size()!=14:
        _fail("Sprites duplicados."); return
    var game: Node2D=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    _visit(game,"fornecedor")
    await process_frame
    var art: Node2D=game.get_node("InteriorLayer/RoomArtwork")
    if art.urn_visuals.size()!=12:
        _fail("Coleções incompletas."); return
    for id in art.urn_visuals:
        var item: Dictionary=art.urn_visuals[id]
        var occupied: Rect2=item["rect"]
        var slot: Rect2=item["slot"]
        if not slot.grow(0.01).encloses(occupied) or absf(occupied.end.y-slot.end.y)>0.01:
            _fail("Urna sem encaixe "+id); return
    var stock: Dictionary=game.rooms.urn_stock.duplicate(true)
    var balance: int=game.money
    art.set_urn_context({"essencia":1},1,{})
    if art.urn_visuals["essencia"]["sprite"].modulate!=Color.WHITE or art.urn_visuals["abobora_eterna"]["sprite"].modulate==Color.WHITE or not art.get_node("urn_display/Caption").text.contains("1/6"):
        _fail("Estoque visual não distingue amostra."); return
    game.rooms.refresh_urn_display()
    for point in CATALOG.points("fornecedor"):
        var id:=str(point["id"])
        if not id.begins_with("urn_collection"): continue
        var pos: Vector2=point["p"]
        if not game.can_player_stand(pos) or game.rooms.nearest(pos).get("id")!=id:
            _fail("Coleção inacessível."); return
    game.rooms.urn_collection(6)
    if not game.dialog_body.text.contains("Legado"):
        _fail("Coleção II incorreta."); return
    game._on_choice("urn_collection_browse_6")
    if game.magazine_view==null or game.magazine_view.index!=8 or game.magazine_view.mode!="browse" or game.magazine_view.select_button.visible or game.money!=balance or game.rooms.urn_stock!=stock:
        _fail("Atalho de coleção não preservou leitura."); return
    game._close()
    game.rooms.case_index=3
    game.rooms.update_client()
    art._orient_staff(art.violeta_visual,"violeta",Vector2(470,305),Vector2(570,305))
    if not art.violeta_visual["sprite"].texture.resource_path.ends_with("violeta_side.png"):
        _fail("Pose da Violeta ausente."); return
    _visit(game,"crematorio")
    art=game.get_node("InteriorLayer/RoomArtwork")
    if art.memory_urn.visible:
        _fail("Urna fantasma sem reserva."); return
    var referral: Dictionary=game.rooms.cremation_referral.duplicate(true)
    for status in ["quoted","reserved","ready_delivery","completed"]:
        game.rooms.cremation_referral={"status":status,"urn":"abobora_eterna","urn_reserved":status!="quoted"}
        game.rooms.refresh_urn_display()
        var active: bool=status in ["reserved","ready_delivery"]
        if art.memory_urn.visible!=active or art.memory_lantern.visible!=active:
            _fail("Mostruário não reflete a ordem "+status); return
        if active and art.memory_urn.texture.resource_path!=URNS.product_art("abobora_eterna"):
            _fail("Urna de Halloween incorreta."); return
    game.rooms.cremation_referral=referral
    if game.rooms.urn_stock!=stock or game.money!=balance:
        _fail("Apresentação alterou economia."); return
    game.queue_free()
    await process_frame
    await process_frame
    var activity: Control=RECORD.new()
    activity.setup(0,0,"Abóbora Eterna","abobora_eterna")
    activity.finished.connect(func(success: bool,value: int): score=value if success else 0)
    root.add_child(activity)
    await process_frame
    await process_frame
    activity.select_option(0)
    if activity.step!=0 or activity.selected!=0:
        _fail("Selecionar avançou sem conferência."); return
    activity.confirm_selection()
    if activity.mistakes!=1 or activity.step!=0:
        _fail("Conferência aceitou erro."); return
    for i in range(3):
        await process_frame
        for button in activity.buttons:
            if button.size.y<44 or not Rect2(Vector2.ZERO,Vector2(root.size)).grow(1).encloses(button.get_global_rect()):
                _fail("Ficha fora da área de jogo: "+str(button.get_global_rect())); return
        var data={"kind":"cremation_record","owner":activity.get_instance_id(),"step":i,"index":STORY.RECORDS[i]["correct"]}
        var foreign: Dictionary=data.duplicate()
        foreign["owner"]=0
        if activity.can_drop_record(foreign) or not activity.target._can_drop_data(Vector2.ZERO,data):
            _fail("Arraste inválido."); return
        activity.target._drop_data(Vector2.ZERO,data)
        if activity.step!=i+1 or activity.can_drop_record(data) or score!=-1:
            _fail("Arraste permitiu repetição ou encerramento antecipado."); return
    activity._finish(true)
    if score!=92:
        _fail("Pontuação da atividade incorreta."); return
    activity.queue_free()
    await process_frame
    STORE.clear()
    print("CREMATORIO REFINADO OK: 14 sprites, duas coleções, estoque visual, reserva real, toque/arraste e validação em três etapas.")
    quit(0)
