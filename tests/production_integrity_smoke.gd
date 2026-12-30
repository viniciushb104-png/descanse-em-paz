extends SceneTree
## Fluxo atual: capela -> Osvaldo -> escavação no mapa -> pagamento único.
const QUEUE = preload("res://scripts/systems/burial_service_queue.gd")
const STORE = preload("res://scripts/systems/save_store.gd")
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const FIELD = preload("res://scripts/world/burial_field.gd")
const MAIN = preload("res://scenes/main.tscn")
const CATALOG = preload("res://scripts/world/interior_catalog.gd")
const OCCLUSION = preload("res://scripts/world/chapel_occlusion.gd")
const DECOR = preload("res://scripts/world/chapel_decor.gd")
const CHAPEL_MUSIC = preload("res://scripts/systems/chapel_music.gd")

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
    # Profundidade real acima do sprite do jogador, exclusiva da capela.
    var depth: Node2D = game.get_node_or_null("InteriorLayer/ChapelDepth")
    if depth==null or depth.z_index<=game.player.z_index+game.player.character_sprite.z_index:
        _fail("Camada de profundidade da capela ausente.")
        return
    var chair_point: Vector2 = DECOR.chairs(0)[0]
    var chair_area := Rect2(chair_point-Vector2(23,52),Vector2(46,62))
    var ground_y := DECOR.chair_base(chair_point).end.y
    var behind := chair_point-Vector2(0,27)
    var ahead := chair_point+Vector2(0,26)
    var far_away := chair_point+Vector2(250,-28)
    if not OCCLUSION.in_front(chair_area,ground_y,behind) or OCCLUSION.in_front(chair_area,ground_y,ahead) or OCCLUSION.in_front(chair_area,ground_y,far_away):
        _fail("Profundidade de cadeira não respeita a posição dos pés.")
        return
    for foot in [behind,ahead,far_away,Vector2(INF,INF)]:
        if OCCLUSION.draws_in_pass(chair_area,ground_y,foot,false)==OCCLUSION.draws_in_pass(chair_area,ground_y,foot,true):
            _fail("Objeto duplicado ou invisível nas passagens.")
            return
    for id in ["family","guest_woman","guest_man"]:
        var path: String = "res://assets/sprites/chapel_npcs/"+str(id)+"_front.png"
        var tex: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
        if tex==null or tex.get_image().get_pixel(0,0).a!=0.0:
            _fail("Sprite de visitante ausente ou sem transparência: "+id)
            return
    var pending_people: Array[Dictionary] = DECOR.people(game.burial_queue.pending())
    if pending_people.size()!=2 or pending_people[1]["id"]!="family" or DECOR.people({})[1]["id"]!="eudoxia":
        _fail("Visitantes presentes fora de sua etapa.")
        return
    game.rooms.chapel_attendant()
    if game.dialog_portrait.portrait_texture==null or not game.dialog_portrait.portrait_texture.resource_path.ends_with("/anselmo.png") or game.dialog_portrait.identity.get("id")!="anselmo":
        _fail("Retrato de Anselmo não carregou no diálogo.")
        return
    game._close()
    # Todos os leiautes devem manter os nove pontos acessíveis.
    if DECOR.ARCHITECTURE==null or DECOR.CHAIR==null or DECOR.CHAIR.get_image().get_pixel(0,0).a!=0.0 or not ResourceLoader.exists("res://assets/sprites/chapel_npcs/eudoxia_front.png","Texture2D"):
        _fail("Arte navegável da capela ausente.")
        return
    # Todas as variantes são texturas independentes, com transparência.
    var textures: Array[Texture2D] = [DECOR.CHAIR,DECOR.CHAIR_BACK,DECOR.CHAIR_BACK_ANGLE]
    for i in range(WAKE.OPTIONS["light"].size()):
        textures.append(DECOR.light_texture(i))
    for tex in textures:
        if tex==null or tex.get_image().get_pixel(0,0).a!=0.0:
            _fail("Variante de cadeira/luminária sem textura transparente.")
            return
    var unique_paths := {}
    for tex in textures:
        unique_paths[tex.resource_path] = true
    if unique_paths.size()!=textures.size() or DECOR.light_texture(-1)!=DECOR.light_texture(3):
        _fail("Variantes de iluminação não são independentes.")
        return
    for arrangement in [0,1,2]:
        for p in DECOR.chairs(arrangement):
            var expected := 0 if arrangement!=1 else (1 if p.x<575.0 else -1)
            if DECOR.chair_orientation(p,arrangement)!=expected:
                _fail("Cadeira não está voltada para o altar.")
                return
    if DECOR.chair_texture(0)!=DECOR.CHAIR_BACK or DECOR.chair_texture(1)!=DECOR.CHAIR_BACK_ANGLE or DECOR.chair_texture(2)!=DECOR.CHAIR_BACK:
        _fail("Arte traseira não aplicada aos arranjos.")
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
    # Cada opção musical tem sprite distinto, e a escolha é persistida na ordem.
    var music_paths := {}
    var neutral_music := DECOR.music_texture(-1)
    if neutral_music==null or neutral_music.get_image().get_pixel(0,0).a!=0.0:
        _fail("Estação musical neutra ausente.")
        return
    music_paths[neutral_music.resource_path] = true
    for i in range(WAKE.OPTIONS["music"].size()):
        game.rooms.wake_interact("wake_music")
        game._on_choice("wake_set_music_"+str(i))
        var selected := int(WAKE.state(game.burial_queue.pending())["choices"].get("music",-1))
        var tex := DECOR.music_texture(selected)
        if selected!=i or tex==null or tex.get_image().get_pixel(0,0).a!=0.0:
            _fail("Escolha musical ou sua arte inválida.")
            return
        music_paths[tex.resource_path] = true
        # A ação de configuração real também aciona a trilha correspondente.
        var audio_choice: int = game._chapel_music_choice(false)
        game.chapel_music.update_context(audio_choice,false,1.0)
        if i<3:
            if audio_choice!=i or game.chapel_music.active_choice!=i or game.chapel_music.stream!=CHAPEL_MUSIC.TRACKS[i] or not CHAPEL_MUSIC.TRACKS[i].loop or CHAPEL_MUSIC.TRACKS[i].get_length()<20.0:
                _fail("Faixa de música incorreta ou ausente.")
                return
            game.chapel_music.update_context(audio_choice,true,1.0)
            if not is_equal_approx(game.chapel_music.volume_db,CHAPEL_MUSIC.DIALOGUE_VOLUME_DB):
                _fail("Música não diminuiu durante o diálogo.")
                return
        elif audio_choice!=-1 or game.chapel_music.active_choice!=-1 or game.chapel_music.playing or game.chapel_music.stream!=null:
            _fail("A opção Silêncio ainda reproduz música.")
            return
        var restored_queue := QUEUE.new()
        restored_queue.load_state(STORE.read()["config"])
        var restored_choice := int(WAKE.state(restored_queue.pending())["choices"].get("music",-1))
        if restored_choice!=i or DECOR.music_texture(restored_choice)!=tex:
            _fail("A arte da estação musical não é recuperada pelo save.")
            return
    if game._chapel_music_choice(true)!=-1 or CHAPEL_MUSIC.desired_choice("chapel",{},false)!=-1 or CHAPEL_MUSIC.desired_choice("office",game.burial_queue.pending(),false)!=-1:
        _fail("Trilha da capela vazou para outra atividade, sala ou estado neutro.")
        return
    # Troca de sala e término da cerimônia suprimem a faixa mesmo se
    # a preferência persistida continua sendo Piano.
    var piano_fixture := {"progress":{"wake":{"choices":{"music":0},"done":true}}}
    if CHAPEL_MUSIC.desired_choice("chapel",piano_fixture,false)!=-1:
        _fail("Trilha continuou após finalizar a cerimônia.")
        return
    if music_paths.size()!=5:
        _fail("Piano, órgão, violino, silêncio ou neutro compartilham a mesma arte.")
        return
    var flower_paths := {}
    for i in range(-1,WAKE.OPTIONS["flowers"].size()):
        if i>=0:
            game.rooms.wake_interact("wake_flowers")
            game._on_choice("wake_set_flowers_"+str(i))
            if int(WAKE.state(game.burial_queue.pending())["choices"].get("flowers",-1))!=i:
                _fail("Arranjo floral não registrado na ordem.")
                return
        var tex := DECOR.flower_texture(i)
        if tex==null or tex.get_image().get_pixel(0,0).a!=0.0:
            _fail("Arranjo ou vaso sem textura transparente.")
            return
        flower_paths[tex.resource_path] = true
    if flower_paths.size()!=5:
        _fail("Arranjos florais não são individuais.")
        return
    for i in range(WAKE.OPTIONS["light"].size()):
        game.rooms.wake_interact("wake_light")
        game._on_choice("wake_set_light_"+str(i))
        if int(WAKE.state(game.burial_queue.pending())["choices"].get("light",-1))!=i:
            _fail("Iluminação não registrada na ordem.")
            return
    var restored_decor := QUEUE.new()
    restored_decor.load_state(STORE.read()["config"])
    var restored_choices: Dictionary = WAKE.state(restored_decor.pending())["choices"]
    if DECOR.flower_texture(int(restored_choices.get("flowers",-1)))!=DECOR.flower_texture(3) or DECOR.light_texture(int(restored_choices.get("light",-1)))!=DECOR.light_texture(3):
        _fail("Decoração não recuperada pelo save.")
        return
    # Retratos de todos os homenageados de velórios com lore própria.
    var portraits := {}
    for order_id in DECOR.COFFIN.LORE.STORIES:
        var memory: Dictionary = DECOR.COFFIN.LORE.story(order_id)
        var order_fixture := {"id":order_id,"customer":"Pessoa contratante"}
        var tex := DECOR.portrait_texture(order_fixture)
        if tex==null or tex.get_image().get_pixel(0,0).a!=0.0 or not tex.resource_path.ends_with("/"+str(memory["sprite"])+".png"):
            _fail("Retrato errado ou ausente: "+str(order_id))
            return
        portraits[tex.resource_path] = true
        if DECOR.memorial_portrait(order_fixture,-1)!=DECOR.PORTRAIT_NEUTRAL or DECOR.memorial_portrait(order_fixture,0)!=tex or DECOR.memorial_portrait(order_fixture,1)!=null or DECOR.memorial_portrait(order_fixture,2)!=null or DECOR.memorial_portrait(order_fixture,3)!=null:
            _fail("A escolha de homenagem não corresponde ao objeto exibido.")
            return
    if portraits.size()!=DECOR.COFFIN.LORE.STORIES.size() or DECOR.portrait_texture({"id":"field_N-01","customer":"Ernesto Vale"})!=DECOR.PORTRAIT_NEUTRAL or DECOR.portrait_texture({})!=DECOR.PORTRAIT_NEUTRAL:
        _fail("Retrato duplicado ou identidade inventada para ordem genérica.")
        return
    game.rooms.wake_interact("wake_tribute")
    game._on_choice("wake_set_tribute_0")
    var tribute_order: Dictionary = game.burial_queue.pending()
    var tribute_choice := int(WAKE.state(tribute_order)["choices"].get("tribute",-1))
    if tribute_choice!=0 or DECOR.memorial_portrait(tribute_order,tribute_choice)!=DECOR.portrait_texture({"id":QUEUE.INITIAL_ORDER}):
        _fail("A escolha real do retrato não corresponde ao homenageado.")
        return
    var portrait_saved_queue := QUEUE.new()
    portrait_saved_queue.load_state(STORE.read()["config"])
    var saved_order: Dictionary = portrait_saved_queue.pending()
    if DECOR.memorial_portrait(saved_order,int(WAKE.state(saved_order)["choices"].get("tribute",-1)))!=DECOR.portrait_texture(tribute_order):
        _fail("Retrato não recuperado pelo save.")
        return
    # Carta, objeto e mesa são assets reais; sem homenagem deixa a mesa vazia.
    for tex in [DECOR.TRIBUTE_TABLE,DECOR.TRIBUTE_LETTER,DECOR.TRIBUTE_WATCH]:
        if tex==null or tex.get_image().get_pixel(0,0).a!=0.0:
            _fail("Mesa de homenagem ou objeto sem sprite transparente.")
            return
    for i in range(WAKE.OPTIONS["tribute"].size()):
        game.rooms.wake_interact("wake_tribute")
        game._on_choice("wake_set_tribute_"+str(i))
        var active_order: Dictionary = game.burial_queue.pending()
        var active_choice := int(WAKE.state(active_order)["choices"].get("tribute",-1))
        var item := DECOR.memorial_item_texture(active_order,active_choice)
        var expected_item: Texture2D = [DECOR.portrait_texture(active_order),DECOR.TRIBUTE_LETTER,DECOR.TRIBUTE_WATCH,null][i]
        if active_choice!=i or item!=expected_item:
            _fail("Sprite de homenagem não corresponde à preferência.")
            return
    game.rooms.chapel_visitor()
    if game.dialog_portrait.portrait_texture==null or not game.dialog_portrait.portrait_texture.resource_path.ends_with("/eudoxia.png") or game.dialog_portrait.identity.get("id")!="eudoxia":
        _fail("Retrato próprio de Eudóxia não carregou no diálogo.")
        return
    game._close()
    game.player.global_position = CATALOG.ENTRY
    var values: Array = WAKE.profile(QUEUE.INITIAL_ORDER)["values"]
    for i in WAKE.KEYS.size():
        var key: String = WAKE.KEYS[i]
        game.rooms.wake_interact("wake_"+key)
        game._on_choice("wake_set_"+key+"_"+str(values[i]))
    game.rooms.wake_interact("wake_family")
    game._on_choice("wake_receive")
    var received_order: Dictionary = game.burial_queue.pending()
    var received_people: Array[Dictionary] = DECOR.people(received_order)
    if received_people.size()!=4 or received_people[2]["id"]!="guest_woman" or received_people[3]["id"]!="guest_man":
        _fail("Convidados não chegaram após acolhimento.")
        return
    # Permite duas atualizações reais do CanvasItem com a família presente.
    await process_frame
    await process_frame
    for person in received_people:
        if not DECOR.solid_rects(received_order).has(DECOR.npc_base(person["feet"])):
            _fail("Visitante desenhado sem colisão dos pés.")
            return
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
    var departed_people := DECOR.people(game.burial_queue.pending())
    if departed_people.size()!=2 or departed_people[1]["id"]!="eudoxia":
        _fail("Convidados permaneceram após despedida.")
        return
    game.rooms.leave()
    if game.get_node_or_null("InteriorLayer/ChapelDepth")!=null:
        _fail("Camada de capela permaneceu no lobby.")
        return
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
