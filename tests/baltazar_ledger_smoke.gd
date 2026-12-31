extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const LEDGER=preload("res://scripts/minigames/baltazar_ledger.gd")
const DATA=preload("res://scripts/systems/baltazar_shifts.gd")
const SAVE=preload("res://scripts/systems/save_store.gd")
const LINKS := [[1,0,-1,2,-1],[-1,1,0,2,3,-1],[-1,0,1,2,-1],[1,0,2,-1,3,-1,-1]]
const FLAGS := [[],[],[3],[4]]
const BANK := [200,290,275,345]
const VERIFIED := [200,290,185,380]
const LIMITS := [200,290,185,345]
const PLANS := [[0,1],[0,1,2],[0,1],[0,1,2]]

func _initialize() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    push_error(message)
    quit(223)

func _layout(node: Node) -> bool:
    for child in node.get_children():
        if child is Button and child.visible:
            var r: Rect2=child.get_global_rect()
            if not Rect2(0,0,1152,648).grow(1).encloses(r) or r.size.x<40 or r.size.y<40:
                print("Controle fora: ",child.text," ",r)
                return false
        if not _layout(child): return false
    return true

func _reconcile(g: Control) -> bool:
    var sequence: Array=LINKS[g.level]
    for i in range(g.doc_cursor,sequence.size()):
        var k: int=sequence[i]
        if k<0:
            g.review_button.pressed.emit()
        else:
            g.row_buttons[k].pressed.emit()
            g.match_button.pressed.emit()
        if g.doc_cursor!=i+1:
            print("Falha comprovante ",g.level," ",i,". ",g.status.text)
            return false
    for i in FLAGS[g.level]:
        if i in g.pending: continue
        g.row_buttons[i].pressed.emit()
        g.pending_button.pressed.emit()
    return g.reconciled() and g.bank_balance()==BANK[g.level] and g.verified_balance()==VERIFIED[g.level] and g.usable_limit()==LIMITS[g.level]

func _plan(g: Control) -> bool:
    if g.phase!="plan": return false
    for i in PLANS[g.level]:
        if not i in g.allocations: g.allocation_buttons[i].pressed.emit()
    while g.reserve<int(g.shift()["reserve"]): g.reserve_plus.pressed.emit()
    if g.level==1 or g.level==3:
        # Ambas as melhorias são autorizadas, mas não cabem juntas.
        g.allocation_buttons[3].pressed.emit()
        if g.planned_cost()<=g.usable_limit() or g.approve_plan():
            print("Acima do limite aprovado."); return false
        g.allocation_buttons[3].pressed.emit()
    if g.level==2:
        # O crédito desconhecido não pode financiar a melhoria.
        g.allocation_buttons[2].pressed.emit()
        if g.planned_cost()<=g.usable_limit() or g.approve_plan():
            print("Crédito não identificado comprometido."); return false
        g.allocation_buttons[2].pressed.emit()
    var forbidden: int=g.shift()["allocations"].size()-1
    g.allocation_buttons[forbidden].pressed.emit()
    if g.approve_plan():
        print("Pagamento não autorizado aprovado."); return false
    g.allocation_buttons[forbidden].pressed.emit()
    g.close_button.pressed.emit()
    return g.phase=="accepted" and g.plan_errors().is_empty()

func _run() -> void:
    root.size=Vector2i(1152,648)
    if DATA.SHIFTS.size()!=4 or LEDGER.ART.size()!=9:
        _fail("Turnos ou artes incompletos."); return
    var paths: Dictionary={}
    for id in LEDGER.ART:
        var t: Texture2D=LEDGER.ART[id]
        var img:=t.get_image()
        if img.get_size().x<75 or img.get_pixel(0,0).a>0 or img.get_pixel(img.get_width()-1,img.get_height()-1).a>0 or paths.has(t.resource_path):
            _fail("Arte inválida: "+id); return
        paths[t.resource_path]=true
    var g: Control=LEDGER.new()
    g.setup({"level":0,"phase":"accepted","actions":[{"kind":"match","row":0},{"kind":"review"}],"reserve":999,"allocations":[100,0]})
    root.add_child(g)
    await process_frame
    if g.doc_cursor!=0 or g.phase!="reconcile" or not _layout(g):
        _fail("Save inválido aceito ou layout incorreto."); return
    if g.review_document() or g.flag_statement() or g.link_selected():
        _fail("Documento válido rejeitado ou linha errada vinculada."); return
    # Controles: números selecionam linha, A vincula, Z desfaz.
    var key:=InputEventKey.new()
    key.pressed=true
    key.physical_keycode=KEY_2
    g._input(key)
    key.physical_keycode=KEY_A
    g._input(key)
    if g.matched!=[1] or g.doc_cursor!=1 or g.verified_balance()!=60:
        _fail("Vinculação via teclado falhou."); return
    key.physical_keycode=KEY_Z
    g._input(key)
    if g.doc_cursor!=0 or not g.matched.is_empty():
        _fail("Desfazer não removeu lançamento e progresso."); return
    g.select_row(1)
    g.link_selected()
    g.select_row(0)
    g.link_selected()
    g.select_row(1)
    if g.link_selected() or g.doc_cursor!=2:
        _fail("Duplicata contou duas vezes."); return
    g.review_document()
    if g.held_docs!=[2] or g.verified_balance()!=240:
        _fail("Cópia excluída indevidamente do controle ou saldo."); return
    g.setup(g.snapshot())
    if g.doc_cursor!=3 or g.held_docs!=[2]:
        _fail("Reprodução do checkpoint falhou."); return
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
    var referral: Dictionary=world.rooms.cremation_referral.duplicate(true)
    world._interact("ghost")
    var entry: Button
    for b in world.options_box.get_children():
        if b is Button and b.text.contains("Organizar as contas"): entry=b
    if not is_instance_valid(entry):
        _fail("Entrada por Baltazar ausente."); return
    entry.pressed.emit()
    await process_frame
    g=world.activity_layer.get_node("BaltazarLedger")
    if world.player.is_physics_processing() or not _layout(g):
        _fail("Mesa não acessível ou mundo não pausado."); return
    g.select_row(1)
    g.link_selected()
    g.save_and_exit()
    await process_frame
    var cfg: ConfigFile=SAVE.read()["config"]
    var saved: Dictionary=cfg.get_value("save","practice_checkpoints",{})
    if saved["finance"]["actions"].size()!=1 or world.money!=cash or not world.player.is_physics_processing():
        _fail("Parcial não persistiu ou houve alteração do caixa."); return
    world._close()
    world._start_activity("finance")
    await process_frame
    g=world.activity_layer.get_node("BaltazarLedger")
    if g.doc_cursor!=1 or not _reconcile(g):
        _fail("Turno 1 não conciliou após retomada."); return
    g.close_button.pressed.emit()
    await process_frame
    if not _layout(g) or g.approve_plan():
        _fail("Plano vazio aprovado ou controles fora da janela."); return
    g.toggle_allocation(0)
    g.change_reserve(20)
    g.save_and_exit()
    await process_frame
    world._close()
    world._start_activity("finance")
    await process_frame
    g=world.activity_layer.get_node("BaltazarLedger")
    if g.phase!="plan" or g.reserve!=20 or g.allocations!=[0] or not _plan(g):
        _fail("Planejamento não retomou corretamente."); return
    g.save_and_exit()
    await process_frame
    world._close()
    world._start_activity("finance")
    await process_frame
    g=world.activity_layer.get_node("BaltazarLedger")
    if g.phase!="accepted":
        _fail("Fechamento aceito não persistiu."); return
    g.close_button.pressed.emit()
    for level in range(1,4):
        await process_frame
        if g.level!=level or not _layout(g) or not _reconcile(g):
            _fail("Conciliação impossível: "+str(level)); return
        g.close_button.pressed.emit()
        await process_frame
        if not _layout(g) or not _plan(g):
            _fail("Planejamento impossível: "+str(level)); return
        g.close_button.pressed.emit()
    await process_frame
    if world.money!=cash+50 or world.reputation!=mini(100,rep+1) or world.practice_checkpoints.has("finance") or not world.practice_note("finance").contains("Mestre do Caixa Sombrio") or world.stage!=stage or world.rooms.case_index!=campaign or world.rooms.inventory!=inventory or world.burial_queue.orders!=orders or world.rooms.cremation_referral!=referral:
        _fail("Prêmio ou integridade do mundo incorretos."); return
    world._close()
    world._start_activity("finance")
    await process_frame
    world._activity_finished(true,100,"finance")
    if world.money!=cash+50 or world.reputation!=mini(100,rep+1):
        _fail("Prêmio em duplicidade."); return
    world.set_process(false)
    world.lobby_music.stop()
    world.lobby_music.stream=null
    await create_timer(0.15).timeout
    world.queue_free()
    await process_frame
    await process_frame
    print("Baltazar OK: quatro turnos, 23 comprovantes, 16 linhas de extrato, duplicatas, divergências, crédito/débito pendente, planos, checkpoint, teclado e prêmio único.")
    quit(0)
