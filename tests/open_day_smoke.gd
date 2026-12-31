extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const STORY=preload("res://scripts/systems/open_day.gd")
const CATALOG=preload("res://scripts/world/interior_catalog.gd")
const ROOMS=preload("res://scripts/systems/interior_runtime.gd")
const STORE=preload("res://scripts/systems/save_store.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error(reason)
    quit(205)

func _visit(game: Node2D,key: String) -> void:
    game._close()
    if game.rooms.inside():
        game.rooms.leave()
    game.rooms.enter(key)
    game._close()

func _click(game: Node2D,id: String) -> void:
    game._close()
    for p in CATALOG.points(game.rooms.room):
        if p["id"]==id:
            game.player.global_position=p["p"]
            game._try_interact()
            return

func _run() -> void:
    STORE.clear()
    var game: Node2D=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    # Compare a forma canônica do estoque, tal como salva no ConfigFile.
    game.rooms.sync_coffin_stock()
    game.rooms.sync_urn_stock()
    var cash: int=game.money
    var reputation: int=game.reputation
    var campaign: int=game.rooms.case_index
    var stage: int=game.stage
    var stock: Dictionary=game.rooms.inventory.duplicate(true)
    var cremation: Dictionary=game.rooms.cremation_referral.duplicate(true)
    var coffins: Dictionary=game.rooms.coffin_stock.duplicate(true)
    var urns: Dictionary=game.rooms.urn_stock.duplicate(true)
    var ticket: int=game.rooms.ticket_step
    # Sem a chave nos saves antigos, começa no primeiro passo.
    var legacy := ConfigFile.new()
    var legacy_runtime: Node=ROOMS.new()
    legacy_runtime.open_day_step=STORY.COMPLETE
    legacy_runtime.load_state(legacy)
    var legacy_ok: bool=legacy_runtime.open_day_step==0
    legacy_runtime.free()
    if not legacy_ok:
        _fail("Save antigo não inicia o projeto corretamente.")
        return
    _visit(game,"preparo")
    _click(game,"open_day_station")
    game._on_choice("open_day_accept")
    game._on_choice("ticket_accept")
    if game.rooms.open_day_step!=0 or game.rooms.ticket_step!=ticket:
        _fail("Aceite fora da Umbra ou interferência do bilhete.")
        return
    _visit(game,"funeraria")
    _click(game,"open_day_station")
    if game.dialog_portrait.identity.get("id","")!="amalia" or not game.dialog_body.text.contains(STORY.TITLE):
        _fail("Convite da Madame ausente.")
        return
    game._on_choice("open_day_accept")
    if game.rooms.open_day_step!=1 or int(STORE.read()["config"].get_value("save","open_day_step",0))!=1:
        _fail("Aceite não persistiu.")
        return
    _visit(game,"fiscalizacao")
    _click(game,"open_day_station")
    game._on_choice("open_day_pick_1_1")
    if game.rooms.open_day_step!=1:
        _fail("Pista aceita fora da sala correta.")
        return
    _visit(game,"preparo")
    _click(game,"open_day_station")
    if game.dialog_portrait.identity.get("id","")!="clotilde":
        _fail("Clotilde não apresenta o projeto.")
        return
    game._on_choice("open_day_pick_1_0")
    if game.rooms.open_day_step!=1 or game.money!=cash:
        _fail("Resposta errada alterou progresso ou caixa.")
        return
    game._on_choice("open_day_reopen")
    game._on_choice("open_day_pick_1_1")
    if game.rooms.open_day_step!=2:
        _fail("Plano cultural não avançou.")
        return
    # Retomar a partir de save real na Sala de Conservação.
    game.queue_free()
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    if game.rooms.open_day_step!=2 or game.rooms.room!="preparo" or game.money!=cash or game.stage!=stage:
        _fail("Retomada do projeto perdeu progresso ou sala.")
        return
    game._open_journal()
    if not game.dialog_body.text.contains(STORY.TITLE) or not game.dialog_body.text.contains(STORY.hint(2)):
        _fail("Diário não acompanha a missão.")
        return
    _visit(game,"fiscalizacao")
    _click(game,"open_day_station")
    if game.dialog_portrait.identity.get("id","")!="marcela":
        _fail("Marcela não apresenta o plano.")
        return
    game._on_choice("open_day_pick_2_2")
    if game.rooms.open_day_step!=3:
        _fail("Percurso da exposição não avançou.")
        return
    game._on_choice("open_day_finish")
    if game.rooms.open_day_step!=3 or game.money!=cash:
        _fail("Conclusão indevida no Posto de Fiscalização.")
        return
    _visit(game,"funeraria")
    _click(game,"open_day_station")
    game._on_choice("open_day_finish")
    game._on_choice("open_day_finish")
    var cfg: ConfigFile=STORE.read()["config"]
    var station: Label=game.get_node("InteriorLayer/RoomArtwork/station/Caption")
    if game.rooms.open_day_step!=STORY.COMPLETE or game.money!=cash+STORY.REWARD or game.reputation!=mini(100,reputation+STORY.REPUTATION) or station.text!="PROGRAMA PRONTO":
        _fail("Recompensa, conclusão ou indicação visual incorreta.")
        return
    if int(cfg.get_value("save","open_day_step",0))!=STORY.COMPLETE or int(cfg.get_value("save","money",0))!=cash+STORY.REWARD:
        _fail("Recompensa e conclusão não persistiram juntas.")
        return
    if game.rooms.inventory!=stock or game.rooms.coffin_stock!=coffins or game.rooms.urn_stock!=urns or game.rooms.cremation_referral!=cremation or game.rooms.case_index!=campaign or game.stage!=stage or game.rooms.ticket_step!=ticket:
        _fail("Projeto cultural alterou outra missão, estoque ou estágio.")
        return
    game.queue_free()
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game._on_choice("open_day_finish")
    if game.money!=cash+STORY.REWARD or game.rooms.open_day_step!=STORY.COMPLETE or game.get_node("InteriorLayer/RoomArtwork/station/Caption").text!="PROGRAMA PRONTO":
        _fail("Recompensa duplicada ou sinalização perdida após retomada.")
        return
    game.queue_free()
    await process_frame
    STORE.clear()
    print("PORTAS ABERTAS OK: percurso, retratos, diário, save antigo, retorno, recompensa única e isolamento das demais missões.")
    quit(0)
