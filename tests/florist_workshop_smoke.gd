extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const FLOWER=preload("res://scripts/minigames/florist_workshop.gd")
const DATA=preload("res://scripts/systems/florist_orders.gd")
const SAVE=preload("res://scripts/systems/save_store.gd")
const LORE=preload("res://scripts/systems/funeral_lore.gd")
const ANSWERS := [
    {"base":"vase","stems":["","greenery","lily","lily",""],"bow":false},
    {"base":"bowl","stems":["greenery","daisy","daisy","daisy","greenery"],"bow":false},
    {"base":"vase","stems":["rose","greenery","rose","greenery","rose"],"bow":true},
    {"base":"wreath","stems":["lily","violet","violet","greenery","daisy"],"bow":true},
    {"base":"none","stems":["","","","",""],"bow":false}
]

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error(reason)
    quit(222)

func _layout(node: Node) -> bool:
    for child in node.get_children():
        if child is Button and child.visible:
            var r: Rect2=child.get_global_rect()
            if not Rect2(0,0,1152,648).grow(1).encloses(r) or r.size.y<40.0 or r.size.x<40.0:
                print("Controle fora: ",child.text," ",r)
                return false
        if not _layout(child): return false
    return true

func _solve(g: Control,answer: Dictionary) -> bool:
    for i in range(4):
        if g.base==answer["base"]: break
        g.base_button.pressed.emit()
    if g.base!=answer["base"]: return false
    for i in range(5):
        if str(answer["stems"][i]).is_empty(): continue
        g.slot_buttons[i].pressed.emit()
        var index: int=g.STEM_IDS.find(answer["stems"][i])
        g.palette[index].pressed.emit()
    if g.bow!=answer["bow"]: g.bow_button.pressed.emit()
    if not g.checks().is_empty():
        print("Encomenda inválida: ",g.level," ",g.checks()," ",g.snapshot())
        return false
    g.review_button.pressed.emit()
    return g.accepted and g.stems==answer["stems"]

func _run() -> void:
    root.size=Vector2i(1152,648)
    if FLOWER.ART.size()!=9 or DATA.ORDERS.size()!=5:
        _fail("Catálogo ou encomendas incompletas."); return
    var hashes: Dictionary={}
    for id in FLOWER.ART:
        var tex: Texture2D=FLOWER.ART[id]
        var img:=tex.get_image()
        if img.get_pixel(0,0).a>0 or img.get_pixel(img.get_width()-1,img.get_height()-1).a>0 or img.get_used_rect().size.x<75 or hashes.has(tex.resource_path):
            _fail("Arte inválida ou repetida: "+id); return
        hashes[tex.resource_path]=true
    for i in range(DATA.ORDERS.size()):
        var a: Dictionary=ANSWERS[i]
        if not DATA.errors(i,a["base"],a["stems"],a["bow"]).is_empty():
            _fail("Encomenda impossível: "+str(i)); return
        var id: String=DATA.ORDERS[i]["case"]
        if not id.is_empty() and LORE.story(id).is_empty():
            _fail("Referência narrativa inválida."); return
    if DATA.total("wreath",ANSWERS[3]["stems"],true)!=50 or DATA.total("vase",ANSWERS[2]["stems"],true)!=55:
        _fail("Orçamentos de referência incorretos."); return
    if DATA.errors(2,"vase",["rose","rose","rose","greenery","greenery"],true).is_empty() or DATA.errors(4,"none",["","","lily","",""],false).is_empty():
        _fail("Simetria e recusa não estão sendo respeitadas."); return
    var g: Control=FLOWER.new()
    g.setup({"level":0,"base":"estranho","stems":["rose","invalid","lily","greenery","daisy"],"selected":99,"accepted":true})
    root.add_child(g)
    await process_frame
    if g.base!="none" or g.stems!=["","","lily","greenery",""] or g.accepted or not _layout(g):
        _fail("Checkpoint inválido ou layout."); return
    g.setup()
    if g.approve():
        _fail("Encomenda vazia aprovada."); return
    var key:=InputEventKey.new()
    key.pressed=true
    key.physical_keycode=KEY_2
    g._input(key)
    key.physical_keycode=KEY_Q
    g._input(key)
    if g.stems[1]!="lily":
        _fail("Controle por teclado não colocou flor."); return
    g.select_slot(1)
    g.remove_stem()
    g.undo()
    if g.stems[1]!="lily":
        _fail("Retirar/desfazer inválidos."); return
    # Arraste e troca de posição compartilham as mesmas regras e desfazer.
    var drop: Dictionary={"kind":"palette","flower":"greenery"}
    if not g.slot_buttons[3]._can_drop_data(Vector2.ZERO,drop) or g.slot_buttons[0]._can_drop_data(Vector2.ZERO,drop):
        _fail("Drop em espaço indisponível."); return
    g.slot_buttons[3]._drop_data(Vector2.ZERO,drop)
    g.drop_on_slot(3,{"kind":"slot","slot":1})
    if g.stems[3]!="lily" or g.stems[1]!="greenery":
        _fail("Troca por arraste falhou."); return
    g.undo()
    if g.stems[3]!="greenery" or g.stems[1]!="lily":
        _fail("Desfazer arraste falhou."); return
    g.set_base("wreath")
    g.toggle_bow()
    for i in [1,2,3]:
        g.select_slot(i)
        g.place("rose")
    if g.total()<=int(g.order()["budget"]) or g.approve():
        _fail("Orçamento ultrapassado aprovado."); return
    g.queue_free()
    await process_frame
    var world: Node2D=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    world._close()
    # Uma ordem real do jogo permanece intocada enquanto treinamos na capela.
    if not world.burial_queue.enqueue("case_1","Sr. Afonso","N-01",world.day,true,true):
        _fail("Não foi possível preparar ordem de teste."); return
    world.burial_queue.update_progress("case_1",{"phase":0,"wake":{"choices":{"flowers":0},"received":false,"farewell":false,"done":false}})
    var pending: Dictionary=world.burial_queue.pending()
    var cash: int=world.money
    var rep: int=world.reputation
    var stage: int=world.stage
    var campaign: int=world.rooms.case_index
    var stock: Dictionary=world.rooms.inventory.duplicate(true)
    # Entrada por Anselmo, com uma cerimônia pendente.
    world.rooms.room="chapel"
    world.rooms.apply_room()
    world.rooms.chapel_attendant()
    var entry: Button
    for b in world.options_box.get_children():
        if b is Button and b.text.contains("Treinar montagem floral"): entry=b
    if not is_instance_valid(entry):
        _fail("Ofício ausente da capela."); return
    entry.pressed.emit()
    await process_frame
    g=world.activity_layer.get_node("FloristWorkshop")
    if world.player.is_physics_processing() or not _layout(g):
        _fail("Layout da bancada ou bloqueio do protagonista falhou."); return
    # Salva montagem incompleta, volta ao expediente e carrega do arquivo.
    g.set_base("vase")
    g.select_slot(2)
    g.place("lily")
    g.save_and_exit()
    await process_frame
    if world.burial_queue.pending()!=pending or world.money!=cash or not world.player.is_physics_processing():
        _fail("Saída alterou uma ordem ativa."); return
    var cfg: ConfigFile=SAVE.read()["config"]
    var checkpoints: Dictionary=cfg.get_value("save","practice_checkpoints",{})
    if str(checkpoints["flowers"]["base"])!="vase" or checkpoints["flowers"]["stems"][2]!="lily":
        _fail("Montagem incompleta não persistiu."); return
    world._close()
    world._start_activity("flowers")
    await process_frame
    g=world.activity_layer.get_node("FloristWorkshop")
    if g.level!=0 or g.stems[2]!="lily" or not _solve(g,ANSWERS[0]):
        _fail("Retomada não jogável."); return
    # Salva encomenda aprovada e evita perder a próxima fase.
    g.save_and_exit()
    await process_frame
    world._close()
    world._start_activity("flowers")
    await process_frame
    g=world.activity_layer.get_node("FloristWorkshop")
    if not g.accepted:
        _fail("Aprovação não persistiu."); return
    g.next_button.pressed.emit()
    for i in range(1,DATA.ORDERS.size()):
        await process_frame
        if g.level!=i or not _layout(g):
            _fail("Bancada fora dos limites na fase "+str(i)); return
        if i==4:
            g.set_base("vase")
            if g.approve():
                _fail("Recusa virou venda."); return
            g.set_base("none")
        if not _solve(g,ANSWERS[i]):
            _fail("Encomenda não jogável: "+str(i)); return
        g.next_button.pressed.emit()
    await process_frame
    if world.money!=cash+40 or world.reputation!=mini(100,rep+1) or world.practice_checkpoints.has("flowers") or not world.practice_note("flowers").contains("Florista das Memórias") or world.burial_queue.pending()!=pending or world.rooms.inventory!=stock or world.stage!=stage or world.rooms.case_index!=campaign:
        _fail("Reconhecimento, pagamento ou ordem real alterados."); return
    world._close()
    world._start_activity("flowers")
    await process_frame
    world._activity_finished(true,100,"flowers")
    if world.money!=cash+40 or world.reputation!=mini(100,rep+1):
        _fail("Prêmio repetido no mesmo dia."); return
    world.set_process(false)
    world.lobby_music.stop()
    world.lobby_music.stream=null
    await create_timer(0.15).timeout
    world.queue_free()
    await process_frame
    await process_frame
    print("Floricultura OK: cinco pedidos, nove sprites, orçamento, quantidade, simetria, recusa, montagem, teclado, retomada, pagamento único e velório preservado.")
    quit(0)
