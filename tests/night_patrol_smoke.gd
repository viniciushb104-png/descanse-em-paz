extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const PATROL=preload("res://scripts/minigames/night_patrol.gd")
const DATA=preload("res://scripts/systems/patrol_maps.gd")
const SAVE=preload("res://scripts/systems/save_store.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error(reason)
    quit(219)

func _layout(node: Node) -> bool:
    for child in node.get_children():
        if child is Button and child.visible:
            var rect: Rect2=child.get_global_rect()
            if not Rect2(0,0,1152,648).grow(1).encloses(rect) or rect.size.y<40.0:
                push_error("Controle fora dos limites: "+str(child.text)+" "+str(rect))
                return false
        if not _layout(child):
            return false
    return true

func _path(game: Control,goal: Vector2i) -> Array[Vector2i]:
    var start: Vector2i=game.tile_at(game.position_in_map)
    var queue: Array[Vector2i]=[start]
    var seen: Dictionary={start:start}
    var head:=0
    while head<queue.size():
        var p: Vector2i=queue[head]
        head+=1
        if p==goal:
            var path: Array[Vector2i]=[goal]
            while path[0]!=start:
                path.push_front(seen[path[0]])
            return path
        for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
            var n: Vector2i=p+d
            if game.tile_free(n) and not seen.has(n):
                seen[n]=p
                queue.append(n)
    return []

func _advance_to(game: Control,destination: Vector2) -> bool:
    var path:=_path(game,game.tile_at(destination))
    if path.is_empty():
        return false
    for tile in path:
        var target: Vector2=game.center(tile)
        for step in range(35):
            if game.state=="won":
                return true
            if game.state!="playing":
                print("Lost at ",game.position_in_map," level ",game.level)
                return false
            var difference: Vector2=target-game.position_in_map
            if difference.length()<8.8:
                break
            # Reação quando a sombra se aproxima; simulação mantém IA,
            # cooldown e colisões, sem teleporte ou alteração das lanternas.
            if game.pulse_cd<=0.0:
                var danger:=false
                for shadow in game.shadows:
                    if shadow["stun"]<=0.0 and game.position_in_map.distance_to(shadow["pos"])<100.0 and game.has_line(game.position_in_map,shadow["pos"]):
                        danger=true
                if danger:
                    game.pulse()
            game.tick(0.05,difference)
        if game.position_in_map.distance_to(target)>12.0 and game.state!="won":
            return false
    return true

func _solve(game: Control) -> bool:
    game.action()
    while game.lit.size()<game.lanterns.size():
        var pending: Array[int]=[]
        for i in range(game.lanterns.size()):
            if not i in game.lit:
                pending.append(i)
        pending.sort_custom(func(a:int,b:int):return game.position_in_map.distance_to(game.lanterns[a])<game.position_in_map.distance_to(game.lanterns[b]))
        var target: Vector2=game.lanterns[pending[0]]
        if not _advance_to(game,target):
            return false
        # Aguarde o clarão, se houve uma esquiva defensiva a caminho.
        for i in range(32):
            if game.pulse_cd<=0.0:
                break
            game.tick(0.05,Vector2.ZERO)
        if game.state!="playing":
            return false
        game.pulse()
        if not game.lit.has(pending[0]):
            return false
    return _advance_to(game,game.gate) and game.state=="won"

func _release_world(world: Node2D) -> void:
    if is_instance_valid(world.lobby_music):
        world.lobby_music.stop()
        world.lobby_music.audio_ready=false
    world.queue_free()

func _run() -> void:
    SAVE.clear()
    var standalone: Control=PATROL.new()
    standalone.setup()
    root.add_child(standalone)
    standalone.set_physics_process(false)
    await process_frame
    if not _layout(standalone) or standalone.lanterns.size()!=3 or standalone.shadows.size()!=2:
        _fail("Controles ou mapas da primeira ronda incorretos.")
        return
    # As três arenas têm rotas pelas células e quantidades crescentes.
    for index in range(DATA.LEVELS.size()):
        standalone.level=index
        standalone._load_level()
        if standalone.lanterns.size()!=index+3:
            _fail("Quantidade de luzes não progride.")
            return
        for dest in standalone.lanterns+[standalone.gate]:
            if _path(standalone,standalone.tile_at(dest)).is_empty():
                _fail("Lanterna ou saída inacessível.")
                return
    standalone.level=0
    standalone._load_level()
    standalone.action()
    var touch:=InputEventScreenTouch.new()
    touch.index=7
    touch.position=standalone.board.global_position+standalone.map_rect().get_center()
    touch.pressed=true
    standalone._input(touch)
    if standalone.board_touch!=7 or standalone.input_direction()==Vector2.ZERO:
        _fail("Controle direto por toque não iniciou.")
        return
    touch.pressed=false
    standalone._input(touch)
    if standalone.board_touch!=-1 or standalone.input_direction()!=Vector2.ZERO:
        _fail("Toque liberado deixou movimento preso.")
        return
    standalone.sound_button.pressed.emit()
    if standalone.sound_enabled:
        _fail("Botão de silenciar não funciona.")
        return
    var p: Vector2=standalone.position_in_map
    standalone.tick(0.05,Vector2.UP)
    if standalone.position_in_map.distance_to(p)<8.0:
        _fail("Movimento contínuo não funciona.")
        return
    standalone.action()
    p=standalone.position_in_map
    standalone.tick(0.05,Vector2.UP)
    if standalone.position_in_map!=p or standalone.state!="paused":
        _fail("Pausa não interrompeu a simulação.")
        return
    standalone.action()
    var before: Vector2=standalone.position_in_map
    standalone.last_direction=Vector2.UP
    standalone.dash()
    standalone.tick(0.05,Vector2.ZERO)
    if standalone.position_in_map.distance_to(before)<18.0 or standalone.dash_cd<=0.0:
        _fail("Esquiva não acelerou ou não iniciou cooldown.")
        return
    standalone._hit()
    if standalone.hp!=3:
        _fail("Esquiva não protege de sustos.")
        return
    var wall: Vector2=standalone.center(Vector2i(5,2))
    var edge: Vector2=standalone.center(Vector2i(4,2))
    if standalone.can_stand(wall) or standalone.move_body(edge,Vector2(130,0)).x>=wall.x-12.0:
        _fail("Movimento atravessou lápide.")
        return
    standalone.position_in_map=standalone.center(Vector2i(4,2))
    standalone.lanterns.clear()
    standalone.lanterns.append(standalone.center(Vector2i(6,2)))
    standalone.pulse()
    if not standalone.lit.is_empty() or standalone.has_line(standalone.position_in_map,standalone.lanterns[0]):
        _fail("Clarão atravessou obstáculo.")
        return
    standalone._load_level()
    standalone.action()
    # O inimigo investidor avisa antes de lançar-se. Clarão interrompe.
    var enemy: Dictionary={"kind":"r","pos":standalone.position_in_map+Vector2(0,-70),"home":standalone.position_in_map+Vector2(0,-70),"axis":Vector2.RIGHT,"sign":1.0,"stun":0.0,"wind":0.0,"charge":0.0,"recover":0.0,"aim":Vector2.ZERO,"route_cd":0.0,"target":standalone.position_in_map}
    standalone.shadows.clear()
    standalone.shadows.append(enemy)
    standalone._enemy_tick(enemy,0.05)
    if enemy["wind"]<=0.0:
        _fail("Investida não foi anunciada.")
        return
    standalone.pulse()
    if enemy["stun"]<=0.0 or enemy["wind"]!=0.0:
        _fail("Clarão não interrompeu a investida.")
        return
    standalone._hit()
    standalone._hit()
    if standalone.hp!=2:
        _fail("Invulnerabilidade temporária após susto incorreta.")
        return
    standalone.invulnerable=0.0
    standalone._hit()
    standalone.invulnerable=0.0
    standalone._hit()
    if standalone.state!="lost":
        _fail("Perder coragem não iniciou tentativa nova.")
        return
    standalone.action()
    if standalone.state!="playing" or standalone.hp!=3 or not standalone.lit.is_empty():
        _fail("Repetição da ronda não restaurou as condições.")
        return
    standalone.queue_free()
    await process_frame
    # Entrada real pelo fantasma contador e retorno ao mundo.
    var world: Node2D=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    world._close()
    var cash: int=world.money
    var reputation: int=world.reputation
    var stage: int=world.stage
    var day: int=world.day
    var stock: Dictionary=world.rooms.inventory.duplicate(true)
    var campaign: int=world.rooms.case_index
    var open_day: int=world.rooms.open_day_step
    var ticket: int=world.rooms.ticket_step
    world._interact("ghost")
    if not world.dialogue_open or not world.dialog_body.text.contains("contador fantasma") and not world.dialog_body.text.contains("fantasma"):
        _fail("Baltazar não abriu sua conversa.")
        return
    var entry_button: Button
    for button in world.options_box.get_children():
        if button is Button and button.text.contains("Plantão da Meia-Noite"):
            entry_button=button
    if not is_instance_valid(entry_button):
        _fail("A aventura não está acessível por conversa com Baltazar.")
        return
    entry_button.pressed.emit()
    await process_frame
    var patrol: Control=world.activity_layer.get_node("NightPatrol")
    patrol.set_physics_process(false)
    if not _layout(patrol) or world.player.is_physics_processing() or not _solve(patrol):
        _fail("Primeira ronda não jogável a partir de Baltazar.")
        return
    patrol.action()
    await process_frame
    if patrol.level!=1 or not _layout(patrol) or world.money!=cash:
        _fail("Fase seguinte ou recompensa prematura.")
        return
    patrol.save_and_exit()
    if world.practice_checkpoints.get("patrol",{}).get("level",-1)!=1 or world.money!=cash or not world.player.is_physics_processing():
        _fail("Checkpoint/retorno incompatível.")
        return
    _release_world(world)
    await process_frame
    await process_frame
    world=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    world._close()
    world._on_choice("activity_start_patrol")
    await process_frame
    patrol=world.activity_layer.get_node("NightPatrol")
    patrol.set_physics_process(false)
    if patrol.level!=1 or not _solve(patrol):
        _fail("Retomada ou segunda ronda não jogável.")
        return
    patrol.action()
    await process_frame
    if patrol.level!=2 or not _layout(patrol) or not _solve(patrol):
        _fail("Última ronda não jogável.")
        return
    var quality:int=maxi(40,100-patrol.total_hits*7)
    patrol.action()
    var expected:int=cash+int(round(50.0*quality/100.0))
    if world.money!=expected or not world.practice_mastery.has("patrol") or world.practice_checkpoints.has("patrol") or world.reputation!=mini(100,reputation+1):
        _fail("Conclusão não atualizou qualidade ou prêmio.")
        return
    if world.stage!=stage or world.day!=day or world.rooms.case_index!=campaign or world.rooms.inventory!=stock or world.rooms.open_day_step!=open_day or world.rooms.ticket_step!=ticket:
        _fail("Ação alterou os serviços/estoque/campanha.")
        return
    world._close()
    world._open_journal()
    if not world.dialog_body.text.contains("Plantão da Meia-Noite") or not world.dialog_body.text.contains("Guardião das Lanternas"):
        _fail("Treino de ronda ausente do diário.")
        return
    _release_world(world)
    await process_frame
    await process_frame
    world=MAIN.instantiate()
    root.add_child(world)
    await process_frame
    if world.money!=expected or int(world.practice_mastery["patrol"]["best"])!=quality:
        _fail("Resultado não persistiu no save.")
        return
    # A lógica de recompensa diária existente não paga uma repetição.
    world._close()
    world._on_choice("activity_start_patrol")
    await process_frame
    world._activity_finished(true,100,"patrol")
    if world.money!=expected or world.reputation!=mini(100,reputation+1):
        _fail("Treino repetido pagou novamente no mesmo dia.")
        return
    _release_world(world)
    await process_frame
    await process_frame
    SAVE.clear()
    print("PLANTÃO OK: três mapas resolvidos em movimento contínuo, sombras, investida, clarão, esquiva, pausa, coragem, checkpoint, NPC, diário e recompensa.")
    quit(0)
