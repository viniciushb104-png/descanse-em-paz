extends SceneTree
const DECOR=preload("res://scripts/world/chapel_decor.gd")
const WAKE=preload("res://scripts/systems/wake_ceremony.gd")
const PL=preload("res://scripts/minigames/ceremony_planner.gd")
const DATA=preload("res://scripts/systems/ceremony_plans.gd")

func _initialize() -> void:
    call_deferred("_run")

func fail(reason: String) -> void:
    push_error(reason)
    quit(230)

func layout_ok(node: Node) -> bool:
    for child in node.get_children():
        if child is Control and child.is_visible_in_tree():
            if not Rect2(0,0,1152,648).grow(1).encloses(child.get_global_rect()) or (child is Button and (child.size.x<40 or child.size.y<40)):
                print("Controle fora: ",child.name," ",child.get_global_rect())
                return false
        if not layout_ok(child): return false
    return true

func _run() -> void:
    root.size=Vector2i(1152,648)
    var art: Array=[]
    art.append_array(DECOR.ALTAR_LIGHTS)
    art.append_array(DECOR.ALTAR_FLOWERS)
    art.append_array(DECOR.ANSELMO_PROFILES.values())
    art.append_array(DECOR.GUEST_BACKS.values())
    var seen: Dictionary={}
    for tex in art:
        var img: Image=tex.get_image()
        if img.get_pixel(0,0).a!=0.0 or img.get_pixel(img.get_width()-1,img.get_height()-1).a!=0.0 or img.get_used_rect().size.y<30 or seen.has(tex.resource_path):
            fail("Sprite recortado inválido: "+tex.resource_path); return
        seen[tex.resource_path]=true
    if seen.size()!=12: fail("Lote artístico incompleto."); return
    for i in range(4):
        if DECOR.fixture_texture(i,0)!=DECOR.LIGHT_ART[i] or DECOR.fixture_texture(i,1)!=DECOR.ALTAR_LIGHTS[i] or DECOR.arrangement_texture(i,0)!=DECOR.FLOWER_ART[i] or DECOR.arrangement_texture(i,2)!=DECOR.ALTAR_FLOWERS[i]:
            fail("Composição não preserva as peças originais."); return
    if DECOR.fixture_texture(-1,1)!=DECOR.ALTAR_LIGHTS[3] or DECOR.arrangement_texture(-1,1)!=DECOR.FLOWER_NEUTRAL:
        fail("Escolha neutra não respeitada."); return
    if DECOR.anselmo_direction(Vector2(-40,0))!="left" or DECOR.anselmo_direction(Vector2(40,0))!="right" or DECOR.anselmo_direction(Vector2(0,-40))!="back" or DECOR.anselmo_direction(Vector2(0,40))!="front" or DECOR.anselmo_direction(Vector2(300,0))!="front":
        fail("Anselmo não se orienta corretamente."); return
    if DECOR.seating_icon(0)==DECOR.seating_icon(2) or DECOR.seating_icon(1)==DECOR.seating_icon(0) or DECOR.seating_icon(0)!=DECOR.seating_icon(0):
        fail("Layout dos assentos não tem ícones próprios/cache."); return
    if DECOR.flicker(3,0.0)!=DECOR.flicker(3,1.0) or is_equal_approx(DECOR.flicker(0,0.0),DECOR.flicker(0,0.3)):
        fail("Iluminação natural oscilante ou vela estática."); return
    if WAKE.stage_label({})!="Aguardando família":
        fail("Capela vazia."); return
    var order: Dictionary=DATA.fixture(0)
    var state: Dictionary=order["progress"]["wake"]
    if WAKE.stage_label(order)!="Preparativos: 0/5":
        fail("Status de preparação."); return
    for i in range(WAKE.KEYS.size()): state["choices"][WAKE.KEYS[i]]=WAKE.profile(order["id"])["values"][i]
    if WAKE.stage_label(order)!="Sala preparada":
        fail("Status de sala pronta."); return
    state["received"]=true
    if WAKE.stage_label(order)!="Família recebida" or DECOR.people(order).size()!=4:
        fail("Recepção visual."); return
    state["farewell"]=true
    if WAKE.stage_label(order)!="Despedida respeitada":
        fail("Despedida visual."); return
    state["done"]=true
    if WAKE.stage_label(order)!="Cerimônia concluída" or DECOR.people(order).size()!=2:
        fail("Encerramento visual."); return
    var g: Control=PL.new()
    g.setup()
    root.add_child(g)
    await process_frame
    for level in range(DATA.REHEARSALS.size()):
        for practice in [true,false]:
            if practice: g.setup({"level":level})
            else: g.setup_order(DATA.fixture(level))
            for category in range(5):
                g.select_category(category)
                await process_frame
                if not layout_ok(g):
                    fail("Planejador ultrapassou viewport."); return
                var old: Dictionary=g.choices.duplicate(true)
                var original: Dictionary=g.order.duplicate(true)
                var normal: Vector2=g.preview.scale
                g.toggle_zoom()
                await process_frame
                if g.preview.scale.x<=normal.x or not layout_ok(g) or old!=g.choices or original!=g.order:
                    fail("Ampliação interfere na ordem/layout."); return
                g.toggle_zoom()
                if not g.preview.scale.is_equal_approx(normal):
                    fail("Visão geral não retorna à escala original."); return
    g.queue_free()
    await process_frame
    print("CAPELA OK: 12 sprites novos, composição, 3 assentos, luz, etapas e zoom nas 40 combinações.")
    quit()
