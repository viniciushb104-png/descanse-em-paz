extends SceneTree
const DATA=preload("res://scripts/systems/practice_merits.gd")
const ART=preload("res://scripts/ui/merit_art.gd")
const BOOK=preload("res://scripts/ui/practice_caderno.gd")
const FEEDBACK=preload("res://scripts/ui/merit_feedback.gd")
const UI=preload("res://scripts/minigames/practice_ui.gd")
const CATALOG=preload("res://scripts/systems/activity_catalog.gd")
class Referral extends RefCounted:
    var cremation_referral: Dictionary={}
class Example extends RefCounted:
    var practice_mastery: Dictionary={}
    var practice_checkpoints: Dictionary={}
    var activity_paid: Dictionary={}
    var expansion_done: Dictionary={}
    var osvaldo_rehearsal_best: int=-1
    var osvaldo_rehearsal_progress: Dictionary={}
    var driving_best_pace: int=-1
    var driving_completed: bool=false
    var ghost_phase: int=0
    var rooms:=Referral.new()
var located: String=""
var closed: bool=false
func _initialize()->void: call_deferred("_run")
func fail(reason: String)->void:
    push_error(reason)
    quit(241)
func layout_ok(node: Node)->bool:
    if node is Control and node.visible:
        if not Rect2(0,0,1152,648).grow(1).encloses(node.get_global_rect()):
            push_error("Controle fora da tela: "+str(node.name)+" "+str(node.get_global_rect()))
            return false
        if node is Button and node.size.y<40: return false
        if node is Label and node.get_minimum_size().y>node.size.y+1: return false
    for child in node.get_children():
        if not layout_ok(child): return false
    return true
func _run()->void:
    var example:=Example.new()
    var fresh:=DATA.snapshot(example)
    if DATA.overview(fresh)!={"count":0,"total":19,"medals":0,"all":6}:
        fail("Caderno vazio ou total incorreto")
        return
    var seen: Dictionary={}
    for group in DATA.GROUPS:
        var tex: Texture2D=ART.ICONS[group["id"]]
        var img:=tex.get_image()
        if img.get_size()!=Vector2i(256,256) or img.get_pixel(0,0).a>0.01 or img.get_pixel(128,128).a<0.9 or seen.has(hash(img.get_data())):
            fail("Sprite inválido: "+tex.resource_path)
            return
        seen[hash(img.get_data())]=true
        for id in group["tasks"]:
            if DATA.task_info(id).is_empty() or DATA.DESTINATIONS.get(id,"").is_empty():
                fail("Ofício sem destino: "+id)
                return
    for id in CATALOG.ACTIVITIES:
        if not fresh.has(id):
            fail("Atividade não contemplada: "+id)
            return
    example.practice_checkpoints["stock"]={"level":1}
    example.ghost_phase=2
    example.activity_paid["memory"]=2
    example.expansion_done["nursery"]=true
    example.driving_completed=true
    example.osvaldo_rehearsal_best=84
    example.rooms.cremation_referral={"status":"reserved"}
    var prior:=DATA.snapshot(example)
    if not prior["stock"]["working"] or prior["stock"]["done"] or not prior["ghost"]["working"] or not prior["memory"]["done"] or prior["memory"]["best"]!=-1 or not prior["nursery"]["done"] or not prior["translado"]["done"] or not prior["osvaldo_rehearsal"]["done"] or not prior["cremation_records"]["working"]:
        fail("Leitura de save legado inconsistente")
        return
    example.practice_mastery["stock"]={"best":75}
    var one:=DATA.snapshot(example)
    if DATA.notice("stock",prior,one).get("title")!="Ofício registrado!" or not DATA.notice("stock",one,one).is_empty():
        fail("Conclusão ou repetição")
        return
    example.practice_mastery["archive"]={"best":100}
    var two:=DATA.snapshot(example)
    example.practice_mastery["finance"]={"best":90}
    var three:=DATA.snapshot(example)
    var award:=DATA.notice("finance",two,three)
    if award.get("earned")!=true or DATA.overview(three)["medals"]!=1:
        fail("Medalhão não concedido após os três")
        return
    example.practice_mastery["finance"]={"best":95}
    var improved:=DATA.snapshot(example)
    if DATA.notice("finance",three,improved).get("title")!="Novo melhor registro!" or DATA.overview(improved)["medals"]!=1 or not DATA.notice("stock",fresh,fresh).is_empty():
        fail("Melhoria não deveria duplicar medalhão")
        return
    var book: Control=BOOK.new()
    book.setup(improved,false,"finance")
    root.add_child(book)
    book.locate_requested.connect(func(station: String): located=station)
    book.close_requested.connect(func(): closed=true)
    await process_frame
    await process_frame
    for i in range(DATA.GROUPS.size()):
        book.select_group(i)
        await process_frame
        await process_frame
        if not layout_ok(book) or book.tasks.get_child_count()!=DATA.GROUPS[i]["tasks"].size():
            fail("Layout do Caderno: "+str(i))
            return
    book.select_group(2)
    await process_frame
    var locate: Button=book.tasks.get_child(0).get_child(0).get_child(1)
    locate.pressed.emit()
    if located!="garagem":
        fail("Atalho de destino incorreto: "+located)
        return
    var key:=InputEventKey.new()
    key.keycode=KEY_C
    key.pressed=true
    book._input(key)
    if not closed:
        fail("Atalho C não fecha")
        return
    book.queue_free()
    await process_frame
    var ribbon:=FEEDBACK.new()
    root.add_child(ribbon)
    ribbon.present(award)
    await process_frame
    if not ribbon.visible or not layout_ok(ribbon) or ribbon.current.get("group")!="admin":
        fail("Faixa de reconhecimento não apresentada")
        return
    UI.pulse(ribbon.detail,true)
    UI.pulse(ribbon.detail,false)
    var effect: Panel=ribbon.detail.get_node_or_null("PracticePulse")
    if effect==null or effect.mouse_filter!=Control.MOUSE_FILTER_IGNORE or ribbon.detail.get_child_count()!=1:
        fail("Feedback de ação capturou toque ou duplicou")
        return
    await create_timer(0.65).timeout
    if is_instance_valid(ribbon.detail.get_node_or_null("PracticePulse")):
        fail("Feedback não foi removido")
        return
    ribbon.reset()
    if ribbon.visible or not ribbon.current.is_empty():
        fail("Faixa residual")
        return
    ribbon.queue_free()
    await process_frame
    print("MERITS MODEL OK: 19 ofícios, 6 medalhões, 6 sprites, legado, repetição, navegação e layout.")
    quit(0)
