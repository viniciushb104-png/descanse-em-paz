extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const STOCK=preload("res://scripts/minigames/stock_workshop.gd")
const ARCHIVE=preload("res://scripts/minigames/archive_desk.gd")
const ARCHIVE_DATA=preload("res://scripts/systems/archive_practice_data.gd")
const STORE=preload("res://scripts/systems/save_store.gd")
const SOLUTIONS := ["RRRDRU","UURRDRUULLDLLLDLUU","UUULULDLDDRRRRRDRUUUULDLLLLDLUUDDDRRR"]
const DIRS := {"R":Vector2i.RIGHT,"L":Vector2i.LEFT,"U":Vector2i.UP,"D":Vector2i.DOWN}

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error(reason)
    quit(206)

func _visit(game: Node2D,key: String) -> void:
    game._close()
    if game.rooms.inside():
        game.rooms.leave()
    game.rooms.enter(key)
    game._close()

func _layout_ok(node: Node) -> bool:
    # Resolução lógica real do projeto; nenhum botão jogável fora da tela.
    for child in node.get_children():
        if child is Button and child.visible:
            var rect: Rect2=child.get_global_rect()
            if not Rect2(0,0,1152,648).grow(1).encloses(rect) or rect.size.y<40.0:
                push_error("Controle fora da tela ou pequeno: "+str(child.text)+" "+str(rect))
                return false
        if not _layout_ok(child):
            return false
    return true

func _navigate(view: Control, path: String) -> bool:
    for letter in path:
        if not view.move(DIRS[letter]):
            push_error("Percurso inválido na fase "+str(view.level)+": "+path)
            return false
    return view.solved()

func _run() -> void:
    STORE.clear()
    # Um corredor não pode receber caixa, nem mesmo num estado restaurado.
    var sample: Control=STOCK.new()
    sample.setup({"level":0,"player":Vector2i(4,3),"boxes":{"C":Vector2i(4,4)},"moves":0,"pushes":0})
    var before: Dictionary=sample.snapshot()
    if sample.move(Vector2i.DOWN) or sample.snapshot()!=before:
        _fail("Caixa invadiu corredor reservado.")
        sample.free()
        return
    sample.setup({"level":0,"player":Vector2i(4,3),"boxes":{"C":Vector2i(4,5)}})
    if sample.boxes["C"]!=Vector2i(3,3):
        _fail("Checkpoint inválido não foi descartado.")
        sample.free()
        return
    sample.free()
    var game: Node2D=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game.rooms.sync_coffin_stock()
    game.rooms.sync_urn_stock()
    var cash: int=game.money
    var reputation: int=game.reputation
    var stage: int=game.stage
    var campaign: int=game.rooms.case_index
    var stock: Dictionary=game.rooms.inventory.duplicate(true)
    var coffins: Dictionary=game.rooms.coffin_stock.duplicate(true)
    var urns: Dictionary=game.rooms.urn_stock.duplicate(true)
    var crema: Dictionary=game.rooms.cremation_referral.duplicate(true)
    var open_day: int=game.rooms.open_day_step
    var ticket: int=game.rooms.ticket_step
    _visit(game,"office")
    game._on_choice("practice_commendation")
    if game.practice_commendation or game.reputation!=reputation:
        _fail("Reconhecimento concedido antes do treinamento.")
        return
    _visit(game,"fornecedor")
    game.player.global_position=Vector2(294,373)
    game._try_interact()
    if not game.dialogue_open or not game.dialog_body.text.contains("Estoque dos Mortais"):
        _fail("Atividade não está no diálogo real de Gervásio.")
        return
    game._on_choice("activity_start_stock")
    await process_frame
    var warehouse: Control=game.activity_layer.get_node("StockWorkshop")
    if warehouse==null or not _layout_ok(warehouse) or not game.dialogue_open or game.player.is_physics_processing():
        _fail("Tabuleiro, controles ou bloqueio do jogador ausentes.")
        return
    if warehouse.next_button.disabled!=true:
        _fail("Entrega liberada antes de organizar.")
        return
    var starting: Dictionary=warehouse.snapshot()
    warehouse.move(Vector2i.RIGHT)
    if warehouse.boxes["C"]!=Vector2i(4,3) or warehouse.player_cell!=Vector2i(3,3):
        _fail("Caixa não foi empurrada com o personagem.")
        return
    warehouse.undo()
    if warehouse.snapshot()!=starting:
        _fail("Desfazer alterou configuração inicial.")
        return
    warehouse.move(Vector2i.RIGHT)
    warehouse.save_and_exit()
    var cfg: ConfigFile=STORE.read()["config"]
    var saved: Dictionary=cfg.get_value("save","practice_checkpoints",{}).get("stock",{})
    if saved.get("player")!=Vector2i(3,3) or game.money!=cash or game.practice_mastery.has("stock") or not game.player.is_physics_processing():
        _fail("Checkpoint ou retorno ao expediente inconsistente.")
        return
    game.queue_free()
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game._on_choice("activity_start_stock")
    await process_frame
    warehouse=game.activity_layer.get_node("StockWorkshop")
    if warehouse.player_cell!=Vector2i(3,3) or warehouse.boxes["C"]!=Vector2i(4,3):
        _fail("Retomada não recuperou a posição da caixa.")
        return
    if not _navigate(warehouse,SOLUTIONS[0].substr(1)):
        _fail("Primeira fase sem solução.")
        return
    warehouse.next_button.pressed.emit()
    await process_frame
    if warehouse.level!=1 or not _layout_ok(warehouse) or not _navigate(warehouse,SOLUTIONS[1]):
        _fail("Segunda fase sem solução.")
        return
    warehouse.next_button.pressed.emit()
    await process_frame
    if warehouse.level!=2 or not _layout_ok(warehouse) or not _navigate(warehouse,SOLUTIONS[2]):
        _fail("Terceira fase sem solução.")
        return
    warehouse.next_button.pressed.emit()
    if game.money!=cash+45 or not game.practice_mastery.has("stock") or game.practice_checkpoints.has("stock"):
        _fail("Recompensa ou domínio do depósito incorreto.")
        return
    # Repetição voluntária no mesmo dia: sem recompensa duplicada.
    await process_frame
    game._close()
    game._on_choice("activity_start_stock")
    warehouse=game.activity_layer.get_node("StockWorkshop")
    for path in SOLUTIONS:
        if not _navigate(warehouse,path):
            _fail("Repetição do depósito não funciona.")
            return
        warehouse.next_stage()
    if game.money!=cash+45:
        _fail("Recompensa diária duplicada.")
        return
    await process_frame
    _visit(game,"office")
    game.player.global_position=Vector2(970,450)
    game._try_interact()
    if not game.dialog_body.text.contains("Arquivo Legal"):
        _fail("Arquivo Legal não abriu na interação.")
        return
    game._on_choice("activity_start_archive")
    await process_frame
    var desk: Control=game.activity_layer.get_node("ArchiveDesk")
    if desk==null or not _layout_ok(desk) or desk.field_buttons.size()!=8:
        _fail("Mesa de comparação não montada.")
        return
    # Primeira pasta sem divergência: marca indevida e carimbo errado.
    desk.mark(0,0)
    if desk.stamp(false) or desk.resolved or desk.dossier!=0:
        _fail("Carimbo aceitou marca indevida.")
        return
    desk.mark(0,0)
    if not desk.stamp(false):
        _fail("Cópias idênticas não foram conferidas.")
        return
    desk.next_dossier()
    await process_frame
    desk.mark(1,0)
    desk.save_and_exit()
    if game.money!=cash+45 or not game.practice_checkpoints.has("archive"):
        _fail("Arquivo recompensou antes da conclusão.")
        return
    game.queue_free()
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game._on_choice("activity_start_archive")
    await process_frame
    desk=game.activity_layer.get_node("ArchiveDesk")
    if desk.dossier!=1 or desk.mistakes!=1 or not Vector2i(1,0) in desk.marked:
        _fail("Arquivo perdeu marca, pasta ou revisão no save.")
        return
    if not desk.stamp(true):
        _fail("Pendência correta recusada.")
        return
    desk.next_dossier()
    for index in range(2,ARCHIVE_DATA.CASES.size()):
        await process_frame
        if not _layout_ok(desk):
            _fail("Controles fora da tela na pasta "+str(index))
            return
        var differences:=ARCHIVE_DATA.differences(index)
        for field in differences:
            desk.field_buttons[field.x*4+field.y].pressed.emit()
        if not desk.stamp(not differences.is_empty()):
            _fail("Carimbo válido recusado na pasta "+str(index))
            return
        await process_frame
        if not _layout_ok(desk):
            _fail("Controles fora da tela após conferir a pasta "+str(index))
            return
        desk.next_dossier()
    var expected:int=cash+45+int(round(50.0*0.95))
    if game.money!=expected or game.reputation!=mini(100,reputation+2) or int(game.practice_mastery.get("archive",{}).get("best",0))!=95 or not game.practice_checkpoints.is_empty():
        _fail("Recompensas ou caderno de ofícios incorretos.")
        return
    if game.rooms.inventory!=stock or game.rooms.coffin_stock!=coffins or game.rooms.urn_stock!=urns or game.rooms.cremation_referral!=crema or game.rooms.case_index!=campaign or game.stage!=stage or game.rooms.open_day_step!=open_day or game.rooms.ticket_step!=ticket:
        _fail("Treinamento alterou campanha, estoque ou autorização.")
        return
    game._close()
    game._open_journal()
    if not game.dialog_body.text.contains("CADERNO DE OFÍCIOS") or not game.dialog_body.text.contains("melhor qualidade 95%"):
        _fail("Diário não mostra aprendizagem.")
        return
    _visit(game,"fornecedor")
    game._on_choice("practice_commendation")
    if game.practice_commendation:
        _fail("Reconhecimento fora do escritório.")
        return
    _visit(game,"office")
    game._interact("biblioteca")
    if not game.dialog_body.text.contains("receber o reconhecimento"):
        _fail("Arquivo não sinaliza reconhecimento disponível.")
        return
    game._on_choice("practice_commendation")
    game._on_choice("practice_commendation")
    if not game.practice_commendation or game.reputation!=mini(100,reputation+4) or game.money!=expected:
        _fail("Reconhecimento não registrado uma única vez.")
        return
    game._close()
    game._open_journal()
    if not game.dialog_body.text.contains("reconhecido por Baltazar"):
        _fail("Reconhecimento não aparece no diário.")
        return
    game.queue_free()
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    if not game.practice_commendation or game.money!=expected or int(game.practice_mastery["stock"]["best"])!=100 or int(game.practice_mastery["archive"]["best"])!=95:
        _fail("Aprendizagem ou recompensa não persistiu.")
        return
    game.queue_free()
    await process_frame
    STORE.clear()
    print("OFÍCIOS OK: três mapas, seis dossiês, corredores, undo, carimbos, controles, save, diário e recompensa diária única.")
    quit(0)
