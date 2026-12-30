extends SceneTree
## Fluxo atual: capela -> Osvaldo -> escavação no mapa -> pagamento único.
const QUEUE = preload("res://scripts/systems/burial_service_queue.gd")
const STORE = preload("res://scripts/systems/save_store.gd")
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const FIELD = preload("res://scripts/world/burial_field.gd")
const MAIN = preload("res://scenes/main.tscn")
const CATALOG = preload("res://scripts/world/interior_catalog.gd")
const DECOR = preload("res://scripts/world/chapel_decor.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    push_error(message)
    quit(201)

## Percurso por passos discretos, usando a mesma margem de pés do jogo.
func _chapel_accessible(game: Node2D) -> bool:
    var targets: Array = CATALOG.points("chapel")
    for target in targets:
        var p: Vector2 = target["p"]
        if not game.can_player_stand(p) or str(game.rooms.nearest(p).get("id",""))!=str(target["id"]):
            push_error("Ponto bloqueado ou ambíguo: "+str(target["id"]))
            return false
    var frontier: Array[Vector2] = [CATALOG.ENTRY]
    var visited: Dictionary = {CATALOG.ENTRY:true}
    var cursor := 0
    while cursor<frontier.size():
        var p: Vector2 = frontier[cursor]
        cursor += 1
        for d in [Vector2(16,0),Vector2(-16,0),Vector2(0,16),Vector2(0,-16)]:
            var next: Vector2 = p+d
            if visited.has(next) or not game.can_player_stand(next):
                continue
            # Também verifica os 8 pixels intermediários, evitando saltar
            # uma base fina na simulação da caminhada.
            if not game.can_player_stand(p+d*0.5):
                continue
            visited[next]=true
            frontier.append(next)
    for target in targets:
        var reachable := false
        for p in frontier:
            if p.distance_to(target["p"])<=24.0:
                reachable=true
                break
        if not reachable:
            push_error("Sem percurso da entrada até "+str(target["id"]))
            return false
    for rect in game.rooms.chapel_solids:
        if game.rooms.walkable(rect.get_center()):
            push_error("Móvel atravessável: "+str(rect))
            return false
    return true

func _run() -> void:
    if STORE.clear()!=OK:
        _fail("Não foi possível preparar a pasta de teste.")
        return
    var queue := QUEUE.new()
    if not queue.enqueue("case_1","Família A","N-01",1,true,true) or queue.enqueue("field_N-01","Família B","N-01",1,true,true):
        _fail("Duas ordens reservaram o mesmo jazigo.")
        return
    queue.complete("case_1")
    if not queue.plot_used("N-01") or queue.enqueue("field_N-01","Família B","N-01",1,true,true) or queue.next_available_plot([{"id":"N-01"},{"id":"N-02"}])!="N-02":
        _fail("Jazigo ocupado voltou a ser oferecido.")
        return
    var config := ConfigFile.new()
    config.set_value("save","stage",7)
    config.set_value("save","money",4200)
    if STORE.write(config)!=OK:
        _fail("Falha na primeira gravação.")
        return
    config.set_value("save","money",4300)
    if STORE.write(config)!=OK or not FileAccess.file_exists(STORE.BACKUP):
        _fail("Backup do save válido não criado.")
        return
    var file := FileAccess.open(STORE.PRIMARY,FileAccess.WRITE)
    file.store_string("arquivo inválido\n")
    file.close()
    var recovered: Dictionary = STORE.read()
    if recovered.is_empty() or not bool(recovered["recovered"]) or int(recovered["config"].get_value("save","money"))!=4200:
        _fail("Não recuperou o último salvamento válido.")
        return
    if STORE.clear()!=OK or STORE.has_saved_game():
        _fail("Novo jogo restauraria backup antigo.")
        return
    var game: Node2D = MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game.stage=3
    game.reserved_plot=true
    game._on_choice("register")
    game._close()
    var before: int = game.money
    game._interact("osvaldo")
    game._on_choice("field_begin")
    if game.burial_field.active:
        _fail("Escavação antes do velório.")
        return
    game._close()
    game._interact("chapel")
    if game.rooms.room!="chapel":
        _fail("Não entrou na capela.")
        return
    # Todos os leiautes devem manter os nove pontos acessíveis.
    if DECOR.ARCHITECTURE==null or DECOR.CHAIR==null or DECOR.CHAIR.get_image().get_pixel(0,0).a!=0.0 or not ResourceLoader.exists("res://assets/sprites/chapel_npcs/eudoxia_front.png","Texture2D"):
        _fail("Arte navegável da capela ausente.")
        return
    if not _chapel_accessible(game):
        _fail("Configuração inicial da capela inacessível.")
        return
    # A troca para semicírculo coloca uma cadeira no antigo ponto livre.
    var old_position := Vector2(325,355)
    game.player.global_position = old_position
    if not game.can_player_stand(old_position):
        _fail("Ponto anterior à troca deve estar livre.")
        return
    game.rooms.wake_interact("wake_chairs")
    game._on_choice("wake_set_chairs_1")
    if game.player.global_position==old_position or not game.can_player_stand(game.player.global_position) or DECOR.chairs(1).size()!=12 or not _chapel_accessible(game):
        _fail("Semicírculo bloqueou a circulação ou prendeu o jogador.")
        return
    game.rooms.wake_interact("wake_chairs")
    game._on_choice("wake_set_chairs_2")
    if DECOR.chairs(2).size()!=6 or not _chapel_accessible(game):
        _fail("Configuração intimista bloqueou a circulação.")
        return
    game.player.global_position = CATALOG.ENTRY
    var values: Array = WAKE.profile(QUEUE.INITIAL_ORDER)["values"]
    for i in WAKE.KEYS.size():
        var key: String = WAKE.KEYS[i]
        game.rooms.wake_interact("wake_"+key)
        game._on_choice("wake_set_"+key+"_"+str(values[i]))
    game.rooms.wake_interact("wake_family")
    game._on_choice("wake_receive")
    game.rooms.wake_interact("wake_coffin")
    game._on_choice("wake_farewell")
    game.rooms.wake_interact("wake_coffin")
    game._on_choice("wake_finish")
    if not WAKE.done(game.burial_queue.pending()):
        _fail("Velório não concluiu pelo fluxo atual.")
        return
    if not _chapel_accessible(game) or not game.rooms.walkable(DECOR.COFFIN.LID_BASE.get_center()):
        _fail("Após a despedida, a tampa invisível ainda bloqueia a circulação.")
        return
    game.rooms.leave()
    game._interact("osvaldo")
    game._on_choice("field_begin")
    if not game.burial_field.active:
        _fail("Ordem não liberou pá.")
        return
    var pos: Vector2 = FIELD.position_for("B-13")
    var spot := Vector2.ZERO
    for radius in [80.0,95.0,105.0]:
        for i in range(24):
            var candidate: Vector2 = pos+Vector2.from_angle(TAU*float(i)/24.0)*radius
            if game.can_player_stand(candidate):
                spot=candidate
                break
        if spot!=Vector2.ZERO:
            break
    if spot==Vector2.ZERO:
        _fail("B-13 sem acesso caminhável.")
        return
    game.player.global_position=spot
    for i in range(3):
        game._try_interact()
        game.burial_field._process(0.44)
        if game.burial_field.count_for("B-13")!=i:
            _fail("Pazada contabilizada antes do impacto.")
            return
        game.burial_field._process(0.55)
        if game.burial_field.count_for("B-13")!=i+1:
            _fail("Pazada não contabilizada no campo atual.")
            return
    game.queue_free()
    await process_frame
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    if not game.burial_field.active or game.burial_field.count_for("B-13")!=3 or not WAKE.done(game.burial_queue.pending()):
        _fail("Retomada perdeu pá, pazadas ou cerimônia.")
        return
    game.player.global_position=spot
    for i in range(3,6):
        game._try_interact()
        game.burial_field._process(1.0)
        if game.burial_field.count_for("B-13")!=i+1:
            _fail("Escavação retomada não avançou.")
            return
    game._try_interact()
    if not game.is_b13_buried() or game.burial_field.active or game.money!=before:
        _fail("Finalização inicial não ocorreu ou cobrou receita duplicada.")
        return
    game._on_choice("field_finish")
    if game.money!=before or game.burial_queue.has_pending():
        _fail("Registro duplicado pelo campo.")
        return
    # As unidades genéricas antigas agora baixam explicitamente um SKU.
    game.rooms.urn_stock={"essencia":0,"lirio_eterno":1,"nocturne":1}
    game.rooms.inventory["urna"]=2
    if not game.rooms.take_urn("nocturne") or game.rooms.inventory["urna"]!=1 or int(game.rooms.urn_stock["lirio_eterno"])!=1 or int(game.rooms.urn_stock["nocturne"])!=0:
        _fail("Consumo de urna baixou modelo errado.")
        return
    if game.rooms.take_urn("nocturne") or not game.rooms.take_legacy_urn() or game.rooms.inventory["urna"]!=0:
        _fail("Estoque de urna negativo ou consumo legado incorreto.")
        return
    game.queue_free()
    await process_frame
    STORE.clear()
    print("PRODUCTION INTEGRITY OK: jazigos únicos, backup, cerimônia, seis impactos reais, retomada, pagamento único e estoque por modelo.")
    quit(0)
