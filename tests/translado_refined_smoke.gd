extends SceneTree
const GAME=preload("res://scripts/minigames/translado.gd")
const ROUTE=preload("res://scripts/systems/translado_route.gd")
const MAIN=preload("res://scenes/main.tscn")
const WINDOW:=Rect2(0,0,1152,648)
func _initialize() -> void:
    call_deferred("_run")
func _fail(reason: String) -> void:
    push_error(reason)
    quit(241)
func _tap(game: Control,index: int,key: String,pressed: bool=true) -> void:
    var ev:=InputEventScreenTouch.new()
    ev.index=index
    ev.pressed=pressed
    ev.position=game.control_buttons[key].get_global_rect().get_center()
    game._input(ev)
func _run() -> void:
    var g:=GAME.new()
    root.add_child(g)
    g.set_physics_process(false)
    await process_frame
    var distinct: Dictionary={}
    for tex in GAME.CONTROL_ICONS.values():
        var img: Image=tex.get_image()
        if img.get_width()<80 or img.get_height()<80 or img.get_pixel(0,0).a>0.01 or distinct.has(tex.resource_path):
            _fail("Sprite ausente, repetido ou sem transparência")
            return
        distinct[tex.resource_path]=true
    if distinct.size()!=6 or ROUTE.ZONES.size()!=6 or ROUTE.advisable_kmh(2700.0)>=ROUTE.advisable_kmh(2600.0):
        _fail("Lote ou aproximação do destino inválido")
        return
    for button in g.control_buttons.values()+[g.pause_button]:
        if not WINDOW.grow(1).encloses(button.get_global_rect()) or button.size.y<44 or button.size.x<44:
            _fail("Botão fora da área jogável: "+str(button.text))
            return
    g.countdown=1.0
    g.set_paused(true)
    g._physics_process(0.5)
    if g.countdown!=1.0 or not g.pause_panel.visible or not WINDOW.grow(1).encloses(g.pause_panel.get_global_rect()):
        _fail("Contagem ou painel não pausa")
        return
    g.set_paused(false)
    g.countdown=0.0
    _tap(g,3,"up")
    _tap(g,4,"left")
    if not g.touch_keys.values().has("up") or not g.touch_keys.values().has("left"):
        _fail("Multitoque não combina direção e aceleração")
        return
    var drag:=InputEventScreenDrag.new()
    drag.index=3
    drag.position=Vector2(0,0)
    g._input(drag)
    if g.touch_keys.values().has("up"):
        _fail("Pedal ficou preso quando dedo saiu")
        return
    _tap(g,4,"left",false)
    g.set_paused(true)
    if not g.touch_keys.is_empty() or not g.held.is_empty():
        _fail("Pausa deixou comando preso")
        return
    g.set_paused(false)
    g.distance=0
    g.speed=0
    g.safe_distance=0
    g._physics_process(0.5)
    if g.safe_distance!=0:
        _fail("Pontuação aumentou com carro parado")
        return
    # Margem: uma colisão por saída, não colisões repetidas a cada quadro.
    g.lateral=1.11
    g.speed=65
    g._physics_process(0.016)
    var first: int=g.bumps
    if first!=1 or not g.edge_contact:
        _fail("Margem não registrou impacto")
        return
    for tick in range(100): g._physics_process(0.016)
    if g.bumps!=first:
        _fail("Mesma saída da pista acumulou impactos")
        return
    # Contato real com um veículo, interpolado na distância de colisão.
    g.lateral=float(g.obstacles[0]["lane"])
    g.distance=float(g.obstacles[0]["z"])-g._contact_offset()-1.0
    g.speed=90
    g._physics_process(0.03)
    if not g.obstacles[0]["hit"] or g.bumps!=first+1 or g.impact_kind!="traffic":
        _fail("Contato com veículo não foi detectado")
        return
    var frozen: float=g.distance
    var fuel: float=g.fuel
    g.set_paused(true)
    g._physics_process(0.8)
    if g.distance!=frozen or g.fuel!=fuel:
        _fail("Pausa consumiu combustível ou percurso")
        return
    g.queue_free()
    await process_frame
    # Uma rota inteira jogada pela física, por comandos de direção/pedais.
    g=GAME.new()
    root.add_child(g)
    g.set_physics_process(false)
    g.countdown=0
    await process_frame
    var outcome: Array=[]
    g.finished.connect(func(ok: bool,bumps: int): outcome.append([ok,bumps,g.report(ok)]))
    for tick in range(6500):
        if g.ended: break
        var lane:=0.0
        for obstacle in g.obstacles:
            var ahead: float=float(obstacle["z"])-g.distance-g._contact_offset()
            if not bool(obstacle["hit"]) and ahead>=0 and ahead<315:
                lane=-0.63 if float(obstacle["lane"])>=0.0 else 0.63
                break
        var target_speed:=float(ROUTE.advisable_kmh(g.distance)-4)/ROUTE.KM_FACTOR
        g._set_held("up",not g.arriving and g.speed<target_speed)
        g._set_held("down",g.arriving or g.speed>target_speed+4.0)
        g._set_held("left",not g.arriving and g.lateral>lane+0.045)
        g._set_held("right",not g.arriving and g.lateral<lane-0.045)
        g._physics_process(1.0/60.0)
    if outcome.size()!=1 or not bool(outcome[0][0]) or int(outcome[0][1])!=0:
        _fail("Rota cuidadosa não pôde chegar sem impactos: "+str(outcome)+" / "+str(g.distance))
        return
    var report: Dictionary=outcome[0][2]
    if not bool(report["controlled_arrival"]) or int(report["pace_percent"])<90 or int(report["distance_percent"])!=100 or int(report["fuel"])<=0:
        _fail("Avaliação não refletiu a viagem cuidadosa: "+str(report))
        return
    await process_frame
    # Chegar à meta em alta velocidade não encerra, parar confirma.
    g=GAME.new()
    root.add_child(g)
    g.set_physics_process(false)
    g.countdown=0
    g.distance=2999.5
    g.speed=GAME.MAX_SPEED
    g._set_held("up",true)
    g._physics_process(0.1)
    if not g.arriving or g.ended:
        _fail("Chegada sem parada terminou serviço")
        return
    g._physics_process(0.1)
    if g.ended:
        _fail("Acelerador permitiu confirmar a parada")
        return
    g._set_held("up",false)
    g._set_held("down",true)
    for tick in range(15):
        if not g.ended: g._physics_process(0.1)
    if not g.ended or bool(g.report(true)["controlled_arrival"]):
        _fail("Chegada rápida não foi distinguida")
        return
    await process_frame
    # Integração com save e economia: conclusão do treino é só prática.
    var world:=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    world._close()
    var cash: int=world.money
    var rep: int=world.reputation
    var stage: int=world.stage
    var orders: Array=world.burial_queue.orders.duplicate(true)
    world._on_choice("drive_training")
    var drive: Control=world.driving_activity
    drive.set_physics_process(false)
    drive.distance=3000.0
    drive.safe_distance=2910.0
    drive.arriving=true
    drive.arrival_entry_speed=35.0
    drive.arrival_aligned=true
    drive.speed=0
    drive._finish(true)
    if world.money!=cash or world.reputation!=rep or world.stage!=stage or world.burial_queue.orders!=orders or world.driving_best_pace!=97 or not world.driving_controlled_arrival:
        _fail("Treino alterou campanha ou não registrou avaliação")
        return
    if not world.dialog_body.text.contains("97%") or not world.driving_note().contains("97%"):
        _fail("Resultado não foi comunicado ao jogador")
        return
    world.driving_best_pace=-1
    world.driving_controlled_arrival=false
    world._load_game()
    if world.driving_best_pace!=97 or not world.driving_controlled_arrival:
        _fail("Registro de aprendizado perdido ao recarregar")
        return
    world._close()
    world._on_choice("drive_job")
    drive=world.driving_activity
    drive.set_physics_process(false)
    drive.distance=3000.0
    drive.safe_distance=2700.0
    drive.arriving=true
    drive.arrival_entry_speed=35.0
    drive.arrival_aligned=true
    drive.bumps=1
    drive._finish(true)
    if world.money!=cash+125 or world.reputation!=mini(100,rep+2) or world.driving_best_pace!=97:
        _fail("O resultado alterou recompensa histórica ou piorou recorde")
        return
    print("TRANSLADO REFINED OK: sprites, 6 regiões, controle touch, pausa, impactos, percurso integral, parada, avaliação e save.")
    world.queue_free()
    await process_frame
    quit(0)
