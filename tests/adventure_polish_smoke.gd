extends SceneTree
const GHOST=preload("res://scripts/minigames/ghost_adventure.gd")
const PATROL=preload("res://scripts/minigames/night_patrol.gd")
const GARDEN=preload("res://scripts/minigames/garden_keepers.gd")
const ART=preload("res://scripts/minigames/adventure_art.gd")

func _initialize() -> void:
    call_deferred("_run")

func fail(reason: String) -> void:
    push_error(reason)
    quit(229)

func layout_ok(node: Node) -> bool:
    for child in node.get_children():
        if child is Button and child.is_visible_in_tree():
            if not Rect2(0,0,1152,648).grow(1).encloses(child.get_global_rect()) or child.size.y<40:
                print(child.text," fora: ",child.get_global_rect())
                return false
        if not layout_ok(child): return false
    return true

func touch_at(p: Vector2,index: int,pressed: bool=true) -> InputEventScreenTouch:
    var touch:=InputEventScreenTouch.new()
    touch.index=index
    touch.position=p
    touch.pressed=pressed
    return touch

func drag_at(p: Vector2,index: int) -> InputEventScreenDrag:
    var drag:=InputEventScreenDrag.new()
    drag.index=index
    drag.position=p
    return drag

func _run() -> void:
    root.size=Vector2i(1152,648)
    var textures: Array=[ART.WATCHER,ART.PURSUER,ART.CHARGER,ART.MEMORY,ART.LANTERN,ART.DRY_BED]
    textures.append_array(ART.TOOLS)
    for texture in textures:
        var im: Image=texture.get_image()
        if im.get_pixel(0,0).a>0.0 or im.get_pixel(im.get_width()-1,im.get_height()-1).a>0.0 or im.get_used_rect().size.x<30:
            fail("Sprite não recortado corretamente."); return
    var paths: Dictionary={}
    for tex in ART.PANORAMAS:
        paths[tex.resource_path]=true
        if tex.get_width()<700 or tex.get_height()<300:
            fail("Panorama inválido."); return
    if paths.size()!=6:
        fail("Cenários repetidos."); return
    var hero: Control=GHOST.new()
    hero.setup()
    root.add_child(hero)
    hero.set_physics_process(false)
    await process_frame
    if not layout_ok(hero):
        fail("Layout fantasma."); return
    hero._input(touch_at(hero.controls["right"].get_global_rect().get_center(),1))
    if not hero.right:
        fail("Toque não iniciou movimento."); return
    hero._input(drag_at(Vector2(-5,-5),1))
    if hero.right:
        fail("Arrasto deixou direção travada."); return
    hero._input(drag_at(hero.controls["left"].get_global_rect().get_center(),1))
    if not hero.left:
        fail("Arrasto não retomou direção."); return
    hero._input(touch_at(Vector2(-5,-5),1,false))
    hero._toggle_pause()
    hero._advance()
    if hero.phase!=0 or not hero.paused or hero.left:
        fail("Pausa avançou fase ou manteve entrada."); return
    hero._toggle_pause()
    # Salto de teste usando movimento normal; atravessa o primeiro vão.
    hero._hold("right",true)
    for i in range(50):
        hero._physics_process(1.0/60.0)
        if hero.pos.x>155: break
    hero._hold("jump",true)
    for i in range(100):
        hero._physics_process(1.0/60.0)
        if hero.pos.x>290 and hero.grounded: break
    if hero.pos.x<260 or hero.deaths!=0:
        fail("Primeiro salto jogável falhou."); return
    hero._clear_input()
    hero._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
    if not hero.paused: fail("Fantasma não pausa ao perder foco."); return
    hero.queue_free()
    await process_frame
    var patrol: Control=PATROL.new()
    patrol.setup()
    root.add_child(patrol)
    patrol.set_physics_process(false)
    await process_frame
    patrol.action()
    if not layout_ok(patrol):
        fail("Layout ronda."); return
    # Roteamento real com obstáculos, sem mover por teletransporte.
    var goal: Vector2=patrol.gate
    patrol.board_touch=5
    patrol._set_touch_target(goal)
    for i in range(1200):
        var d: Vector2=patrol.input_direction()
        patrol.position_in_map=patrol.move_body(patrol.position_in_map,d*2.0)
        if patrol.position_in_map.distance_to(goal)<8: break
    if patrol.position_in_map.distance_to(goal)>9:
        fail("Toque roteado não alcançou saída."); return
    patrol._input(touch_at(Vector2.ZERO,5,false))
    if patrol.input_direction()!=Vector2.ZERO:
        fail("Toque liberado manteve movimento."); return
    patrol.queue_free()
    await process_frame
    var garden: Control=GARDEN.new()
    garden.setup()
    root.add_child(garden)
    garden.set_physics_process(false)
    await process_frame
    garden.action()
    if not layout_ok(garden) or garden.tool_buttons.size()!=3:
        fail("Seletores de ferramenta fora do layout."); return
    garden._input(touch_at(garden.tool_buttons[2].get_global_rect().get_center(),8))
    if garden.tool!=2:
        fail("Seleção direta por toque falhou."); return
    garden.position_in_map=garden.creatures[0]["pos"]
    var target: Dictionary=garden.current_target()
    if target.get("kind")!="creature":
        fail("Indicação não corresponde ao chamado."); return
    garden.pulse()
    var snap: Dictionary=garden.snapshot()
    if snap["returning"].size()!=1:
        fail("Retorno não foi salvo."); return
    garden.setup(snap)
    if garden.creatures[0]["state"]!="return":
        fail("Retorno restaurado como selvagem."); return
    garden.action()
    for i in range(1200):
        garden.tick(0.05,Vector2.ZERO)
        if garden.home_count()==1: break
    if garden.home_count()!=1:
        fail("Abóbora retomada não chegou em casa."); return
    garden.queue_free()
    await process_frame
    print("AVENTURAS OK: 15 artes, salto, pausa, toque roteado, ferramentas e retorno salvo.")
    quit()
