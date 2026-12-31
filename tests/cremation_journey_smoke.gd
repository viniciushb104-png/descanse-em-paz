extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const STORY=preload("res://scripts/systems/cremation_story.gd")
const STORE=preload("res://scripts/systems/save_store.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error(reason)
    quit(202)

func _visit(game: Node, room: String) -> void:
    game._close()
    if game.rooms.inside():
        game.rooms.leave()
    game.rooms.enter(room)
    game._close()

func _run() -> void:
    STORE.clear()
    var game: Node2D=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game.stage=12
    game.rooms.case_index=3
    var money: int=game.money
    var initial_stock: int=int(game.rooms.inventory["urna"])
    var other_case: int=game.rooms.case_index
    _visit(game,"funeraria")
    game.rooms.referral_menu()
    game._on_choice("cremation_refer")
    if game.rooms.cremation_referral.get("status")!="referred":
        _fail("Amália não iniciou jornada.")
        return
    _visit(game,"fornecedor")
    game.rooms.violet_menu()
    game._on_choice("urn_offer")
    if not is_instance_valid(game.magazine_view) or game.magazine_view.mode!="offer":
        _fail("Violeta não apresentou catálogo.")
        return
    game._on_choice("urn_select_essencia")
    game._on_choice("urn_confirm_essencia")
    if game.rooms.cremation_referral.get("status")!="quoted" or game.money!=money or int(game.rooms.inventory["urna"])!=initial_stock:
        _fail("Proposta alterou estoque ou saldo.")
        return
    _visit(game,"office")
    game.rooms.cremation_office()
    game._on_choice("cremation_review")
    _visit(game,"crematorio")
    game.rooms.cremation_triage()
    var portrait: Texture2D=game.dialog_portrait.portrait_texture
    if portrait==null or portrait.get_width()!=512:
        _fail("Retrato definitivo de Cinério não carregou.")
        return
    game._on_choice("cremation_reserve")
    if is_instance_valid(game.activity_layer) or int(game.rooms.inventory["urna"])!=initial_stock:
        _fail("Triagem liberou atividade sem autorização.")
        return
    game._on_choice("cremation_wait")
    if game.rooms.cremation_referral.get("status")!="waiting":
        _fail("Pedido não ficou em espera.")
        return
    _visit(game,"funeraria")
    game.rooms.referral_menu()
    game._on_choice("cremation_packet")
    _visit(game,"office")
    game.rooms.cremation_office()
    game._on_choice("cremation_authorize")
    if game.rooms.cremation_referral.get("status")!="packet_ready":
        _fail("Autorização sem três registros.")
        return
    game._on_choice("cremation_pick_1") # incorreto no passo 0
    if int(game.rooms.cremation_referral.get("packet_step",0))!=0:
        _fail("Registro errado liberou o passo.")
        return
    game._on_choice("cremation_packet_resume")
    for item in STORY.PACKET:
        game._on_choice("cremation_pick_"+str(item["correct"]))
    game._on_choice("cremation_authorize")
    if game.rooms.cremation_referral.get("status")!="authorized" or game.money!=money:
        _fail("Conferência documental não autorizou ou já cobrou.")
        return
    _visit(game,"crematorio")
    game.rooms.cremation_triage()
    game._on_choice("cremation_reserve")
    if not is_instance_valid(game.activity_layer) or game.rooms.cremation_referral.get("status")!="reserved" or int(game.rooms.inventory["urna"])!=initial_stock-1:
        _fail("Unidade reservada/atividade ausente.")
        return
    var activity: Control=game.activity_layer.get_node("CremationRecords")
    var celeste := activity.find_child("CelesteMemorial",true,false) as TextureRect
    var cinerio := activity.find_child("CinerioPortrait",true,false) as TextureRect
    if celeste==null or cinerio==null or celeste.texture==null or cinerio.texture==null or not celeste.texture.resource_path.ends_with("/celeste_luzia.png") or celeste.texture==cinerio.texture:
        _fail("Retrato de Celeste ou Cinério ausente do livro de registros.")
        return
    var selected_urn := activity.find_child("ReservedUrn",true,false) as TextureRect
    if selected_urn==null or selected_urn.texture==null or not selected_urn.texture.resource_path.ends_with("/essencia/produto.png"):
        _fail("Sprite da urna reservada não corresponde à ordem.")
        return
    game._on_choice("cremation_reserve")
    if int(game.rooms.inventory["urna"])!=initial_stock-1:
        _fail("Reserva repetida da mesma unidade.")
        return
    activity.pick(0) # erro no primeiro registro
    if activity.step!=0 or activity.mistakes!=1:
        _fail("Registro incorreto não foi bloqueado.")
        return
    activity.pick(int(STORY.RECORDS[0]["correct"]))
    activity._finish(false)
    game.queue_free()
    await process_frame
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    if game.rooms.room!="crematorio" or game.rooms.cremation_referral.get("status")!="reserved" or int(game.rooms.cremation_referral.get("record_step",0))!=1 or int(game.rooms.inventory["urna"])!=initial_stock-1:
        _fail("Retomada da atividade perdeu registro/estoque.")
        return
    game.rooms.cremation_triage()
    game._on_choice("cremation_records")
    activity=game.activity_layer.get_node("CremationRecords")
    selected_urn=activity.find_child("ReservedUrn",true,false) as TextureRect
    if selected_urn==null or selected_urn.texture==null or not selected_urn.texture.resource_path.ends_with("/essencia/produto.png"):
        _fail("O sprite da urna escolhida não persistiu após retomada.")
        return
    if activity.step!=1 or activity.mistakes!=1:
        _fail("Minigame perdeu progresso ou erros.")
        return
    activity.pick(int(STORY.RECORDS[1]["correct"]))
    activity.pick(int(STORY.RECORDS[2]["correct"]))
    activity._finish(true)
    if game.rooms.cremation_referral.get("status")!="ready_delivery" or game.money!=money:
        _fail("Conferência finalizou sem ir à entrega ou cobrou antes.")
        return
    _visit(game,"funeraria")
    game.rooms.referral_menu()
    game._on_choice("cremation_deliver")
    var expected: int=money+STORY.SERVICE_PRICE-STORY.DIRECT_COST+180
    if game.rooms.cremation_referral.get("status")!="completed" or game.money!=expected or game.rooms.case_index!=other_case:
        _fail("Entrega não registrou valor único ou alterou campanha.")
        return
    game._on_choice("cremation_deliver")
    if game.money!=expected or int(game.rooms.inventory["urna"])!=initial_stock-1:
        _fail("Dupla cobrança/baixa no encerramento.")
        return
    game._save_game()
    game.queue_free()
    await process_frame
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    if game.rooms.cremation_referral.get("status")!="completed" or game.money!=expected or game.rooms.case_index!=other_case:
        _fail("Atendimento concluído não persistiu.")
        return
    game.queue_free()
    await process_frame
    STORE.clear()
    print("LANTERNAS DE CELESTE OK: catálogo, triagem bloqueada, documentos, autorização, reserva, minigame, retomada e entrega única.")
    quit(0)
