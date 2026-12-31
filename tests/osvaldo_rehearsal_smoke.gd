extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const OFICIO=preload("res://scripts/minigames/oficio_osvaldo.gd")
const WAKE=preload("res://scripts/systems/wake_ceremony.gd")
func _initialize() -> void:
    call_deferred("_run")
func _fail(reason: String) -> void:
    push_error(reason)
    quit(242)
func _option(world: Node2D,caption: String) -> Button:
    for item in world.options_box.get_children():
        if item is Button and item.text.contains(caption): return item
    return null
func _run() -> void:
    var unique: Dictionary={}
    for key in OFICIO.TRAINING_ART:
        var tex: Texture2D=OFICIO.TRAINING_ART[key]
        var img:=tex.get_image()
        if img.get_width()<60 or img.get_height()<60 or img.get_pixel(0,0).a>0.01 or unique.has(tex.resource_path):
            _fail("Arte inválida: "+str(key))
            return
        unique[tex.resource_path]=true
    if unique.size()!=7 or OFICIO.LESSONS.size()!=5:
        _fail("Arte ou aprendizado incompleto")
        return
    var world:=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    world._close()
    world.stage=4
    world.reserved_plot=true
    world.burial_queue.ensure_initial_order(world.stage,true,world.day)
    var state: Array=world.burial_queue.orders.duplicate(true)
    var money: int=world.money
    var reputation: int=world.reputation
    var compliance: int=world.compliance
    var campaign: int=world.rooms.case_index
    var inventory: Dictionary=world.rooms.inventory.duplicate(true)
    world._interact("osvaldo")
    var access:=_option(world,"ensaiar na maquete")
    if not is_instance_valid(access) or _option(world,"trabalhar")!=null:
        _fail("NPC não oferece maquete separada do velório pendente")
        return
    access.pressed.emit()
    var rehearsal: Control=world.osvaldo_rehearsal
    if not is_instance_valid(rehearsal) or not bool(rehearsal.order["rehearsal"]) or world.burial_queue.orders!=state:
        _fail("Ensaio abriu uma ordem real")
        return
    await process_frame
    rehearsal.set_process(false)
    if world.mobile_hud.visible or world.shift_hud.mission_card.visible or not Rect2(0,0,1152,648).grow(1).encloses(rehearsal.leave_button.get_global_rect()):
        _fail("Controles do mapa sobrepostos ou saída fora da tela")
        return
    rehearsal._press(Vector2(40,430))
    if rehearsal.mistakes!=0:
        _fail("Toque no fundo penalizou o jogador")
        return
    rehearsal.activate_target(0)
    rehearsal.activate_target(1)
    rehearsal._leave()
    if world.osvaldo_rehearsal_progress.get("completed",[])[0].size()!=2 or world.burial_queue.orders!=state:
        _fail("Checkpoint incompleto ou serviço alterado")
        return
    await process_frame
    world.osvaldo_rehearsal_progress={}
    world._load_game()
    world._close()
    world._interact("osvaldo")
    var resume:=_option(world,"retomar ensaio")
    if not is_instance_valid(resume):
        _fail("Ensaio não voltou após carregamento")
        return
    resume.pressed.emit()
    rehearsal=world.osvaldo_rehearsal
    rehearsal.set_process(false)
    if rehearsal.phase!=0 or rehearsal.completed[0].size()!=2:
        _fail("Retomada incorreta")
        return
    rehearsal.activate_target(2)
    for i in range(5): rehearsal.activate_target(i)
    if rehearsal.phase!=2:
        _fail("Limpeza não encerrou")
        return
    for i in range(6):
        rehearsal._request_target(i)
        rehearsal._process(OFICIO.DIG_IMPACT_SECONDS-0.01)
        if rehearsal.completed[2].size()!=i:
            _fail("Golpe antes da animação")
            return
        rehearsal._process(0.02)
        rehearsal._process(OFICIO.DIG_COMPLETE_SECONDS)
    if rehearsal.phase!=3:
        _fail("Maquete de despedida não abriu")
        return
    rehearsal._press(Vector2(724,351))
    rehearsal._release()
    if rehearsal.phase!=4:
        _fail("Controle simbólico não concluiu")
        return
    rehearsal.activate_target(2)
    if rehearsal.completed[4].size()!=0 or rehearsal.mistakes!=1:
        _fail("Escolha fora da ordem não recebeu retorno")
        return
    for i in range(3): rehearsal.activate_target(i)
    if world.osvaldo_rehearsal_best!=96 or not world.osvaldo_rehearsal_progress.is_empty() or not world.osvaldo_rehearsal_note().contains("96%"):
        _fail("Avaliação ou diário incorreto")
        return
    if world.money!=money or world.reputation!=reputation or world.compliance!=compliance or world.stage!=4 or world.rooms.case_index!=campaign or world.rooms.inventory!=inventory or world.burial_queue.orders!=state or WAKE.done(world.burial_queue.pending()):
        _fail("Ensaio mudou um atendimento, saldo ou autorização")
        return
    world._on_choice("field_begin")
    if world.burial_field.active:
        _fail("Treinamento contornou o velório")
        return
    world._close()
    world._open_journal()
    if not world.dialog_body.text.contains("Ofício de Osvaldo: melhor ensaio 96%"):
        _fail("Registro de aprendizado ausente")
        return
    print("OSVALDO REHEARSAL OK: 6 novos sprites, 5 etapas, interação com NPC, retomada, diário e isolamento da fila.")
    world.queue_free()
    await process_frame
    quit(0)
