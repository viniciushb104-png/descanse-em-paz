extends SceneTree
const CASES = preload("res://scripts/systems/customer_cases.gd")
const ROOM_CATALOG = preload("res://scripts/world/interior_catalog.gd")
func _initialize() -> void:
    call_deferred("_run")
func _finish_field_case(game: Node, runtime: Node, idx: int) -> bool:
    if not int(idx+1) in runtime.BURIAL_CASES:
        return true
    if runtime.case_index!=idx:
        return false
    runtime.authorize_burial()
    if not runtime.pending_burial_id.is_empty():
        return false
    runtime.select_coffin("serenidade")
    var stock_before: int = int(runtime.inventory["caixao"])
    runtime.authorize_burial()
    if int(runtime.inventory["caixao"])!=stock_before-1:
        return false
    var key: String = runtime.pending_burial_id
    if key.is_empty() or runtime.case_index!=idx:
        return false
    var previous_money: int = game.money
    runtime.authorize_burial()
    if game.money!=previous_money:
        return false
    # Simulate completed field work, then assert single credit.
    if not game.burial_queue.complete(key) or not runtime.complete_burial(key):
        return false
    if game.money!=previous_money+int(CASES.active(idx)["reward"])+300:
        return false
    game._save_game()
    return runtime.case_index==idx+1 and not runtime.complete_burial(key)

func _run() -> void:
    var game: Node2D = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    var r: Node = game.get_node("RoomsRuntime")
    if CASES.total()!=20 or ROOM_CATALOG.ROOMS.size()!=10:
        push_error("20 casos ou 10 interiores ausentes")
        quit(91)
        return
    game._close()
    if not game.has_node("DoorTransition"):
        push_error("Transicao de portas ausente")
        quit(90)
        return
    # Cinério tem sprite próprio, preservando a interação do agente já existente.
    r.enter("crematorio")
    game._close()
    await process_frame
    var interior := game.get_node("InteriorLayer")
    var cinerio: Texture2D = interior._staff_texture("cinerio")
    var agent_point: Vector2 = Vector2(294,373)
    if not interior.visible or cinerio==null or cinerio.resource_path!="res://assets/sprites/staff/cinerio/front.png" or str(r.nearest(agent_point).get("id",""))!="agent":
        push_error("Sprite de Cinério ou ponto de interação ausente")
        quit(118)
        return
    r.leave()
    # Leitura livre nas tres salas antes de qualquer atendimento.
    for key in ["office","fornecedor","funeraria"]:
        r.enter(key)
        game._close()
        # A entrada salva o jogo e normaliza estoque legado; medir a leitura isoladamente.
        var cash: int = game.money
        var old_stock: Dictionary = r.inventory.duplicate(true)
        var old_coffins: Dictionary = r.coffin_stock.duplicate(true)
        var old_urns: Dictionary = r.urn_stock.duplicate(true)
        var old_case: int = r.case_index
        var point := ROOM_CATALOG.magazine_point(key)
        if not game.get_node("InteriorLayer").has_node("MesaDeRevistas") or not game.can_player_stand(point) or game.is_walkable(ROOM_CATALOG.magazine_table(key).get_center()) or str(r.nearest(point).get("id",""))!="magazine_table":
            push_error("Mesa de leitura inacessivel: "+key)
            quit(112)
            return
        game.player.global_position = point
        game._try_interact()
        if not game.dialogue_open or game.dialog_title.text!="Mesa de revistas":
            push_error("Interacao da mesa indisponivel: "+key)
            quit(113)
            return
        for action in ["magazine_read_coffins","magazine_read_urns"]:
            game._on_choice(action)
            if not is_instance_valid(game.magazine_view) or game.magazine_view.mode!="browse" or game.magazine_view.pages.size()!=(20 if action=="magazine_read_coffins" else 16):
                push_error("Revista de consulta invalida: "+key)
                quit(114)
                return
            # Conferir a pagina editorial e todos os produtos, nao apenas a capa.
            for page_index in range(game.magazine_view.pages.size()):
                game.magazine_view.go(page_index)
                if not is_instance_valid(game.magazine_view.spread) or not is_instance_valid(game.magazine_view.paper) or game.magazine_view.spread.visible==game.magazine_view.paper.visible:
                    push_error("Camadas da revista sobrepostas: "+key)
                    quit(117)
                    return
                if game.magazine_view.select_button.visible:
                    push_error("Consulta livre permite compra: "+key+" pagina "+str(page_index+1))
                    quit(115)
                    return
                if action=="magazine_read_coffins" and page_index>=14:
                    if not game.magazine_view.spread.visible or not game.magazine_view.editorial_button.visible:
                        push_error("Página de serviço sem imagem ou leitor: "+str(page_index+1))
                        quit(119)
                        return
                    game.magazine_view._open_editorial()
                    if not is_instance_valid(game.magazine_view.editorial_overlay):
                        push_error("Leitor ampliado indisponível")
                        quit(120)
                        return
                    game.magazine_view._close_editorial()
            # A contracapa da Umbra não deve vazar para a revista do Empório.
            var previous_page: int = game.magazine_view.index
            game.magazine_view._toggle_back()
            var back_texture: Texture2D = game.magazine_view.spread.texture
            var expected_back: String = "res://assets/ui/funeral_magazine/duplas/contracapa.webp" if action=="magazine_read_coffins" else "res://assets/ui/funeral_magazine/duplas/contracapa_urnas.webp"
            var back_ok: bool = game.magazine_view.spread.visible and back_texture!=null and back_texture.resource_path==expected_back
            if action=="magazine_read_urns" and not ResourceLoader.exists(expected_back,"Texture2D"):
                # Sem a arte dupla final, o Empório tem contracapa nativa
                # própria, e nunca reutiliza a contracapa da Umbra.
                back_ok = not game.magazine_view.spread.visible and game.magazine_view.paper.visible and game.magazine_view.body.visible and game.magazine_view.heading.text=="Empório das Últimas Coisas" and game.magazine_view.art.texture!=null and game.magazine_view.art.texture.resource_path.ends_with("/urn_editorial/contracapa.png")
            if not game.magazine_view.back_visible or not back_ok or game.magazine_view.select_button.visible or game.magazine_view.transaction.visible:
                push_error("Contracapa incorreta ou transacional: "+action)
                quit(121)
                return
            game.magazine_view._select()
            game.magazine_view._toggle_back()
            if game.magazine_view.back_visible or game.magazine_view.index!=previous_page:
                push_error("Retorno da contracapa perdeu página")
                quit(122)
                return
            game._close()
        if game.money!=cash or r.case_index!=old_case or r.inventory!=old_stock or r.coffin_stock!=old_coffins or r.urn_stock!=old_urns:
            push_error("Leitura livre alterou economia ou campanha: "+key+" | caixa="+str(game.money!=cash)+" | caso="+str(r.case_index!=old_case)+" | estoque="+str(r.inventory!=old_stock)+" | caixoes="+str(r.coffin_stock!=old_coffins)+" | urnas="+str(r.urn_stock!=old_urns))
            quit(116)
            return
        r.leave()
    r.enter("funeraria")
    game._close()
    if not r.inside() or game.get_node("GroundLayer").visible or not game.get_node("InteriorLayer").visible:
        push_error("Transicao de entrada falhou")
        quit(92)
        return
    if not game.is_walkable(ROOM_CATALOG.ENTRY):
        push_error("Personagem preso no interior")
        quit(93)
        return
    r.show_case()
    var partial: int = -1
    var first_scene: Dictionary = r.DIALOGUES.scene(0,0,"Sr. Afonso")
    for n in range(3):
        if int(first_scene["choices"][n]["grade"]) == 1:
            partial = n
    game._on_choice("case_pick_"+str(partial))
    var unsafe_option: int = -1
    var second_scene: Dictionary = r.DIALOGUES.scene(0,1,"Sr. Afonso")
    for n in range(3):
        if int(second_scene["choices"][n]["grade"]) == 0:
            unsafe_option = n
    game._on_choice("case_pick_"+str(unsafe_option))
    if r.case_index != 0 or r.dialogue_step != 1:
        push_error("Atalho nao pode concluir caso")
        quit(94)
        return
    game._on_choice("case_retry")
    var safe_option: int = 0
    for n in range(3):
        if int(second_scene["choices"][n]["grade"]) == 2:
            safe_option = n
    game._on_choice("case_pick_"+str(safe_option))
    # Uma escolha inicial parcial nao invalida todo o caso; o conjunto
    # das duas decisoes ainda pode atingir o criterio responsavel.
    if not _finish_field_case(game,r,0) or r.case_index != 1:
        push_error("Caso nao avancou apos dialogo completo")
        quit(95)
        return
    r.leave()
    if r.inside() or not game.get_node("GroundLayer").visible:
        push_error("Saida nao restaurou o exterior")
        quit(96)
        return
    r.enter("fornecedor")
    game._close()
    var before: int = int(r.inventory["urna"])
    game._on_choice("stock_urna")
    if int(r.inventory["urna"]) != before+2:
        push_error("Compra nao alterou estoque")
        quit(97)
        return
    for idx in range(1,CASES.total()):
        var item: Dictionary = CASES.active(idx)
        if r.inside():
            r.leave()
        r.enter(str(item["room"]))
        game._close()
        if not str(item["stock"]).is_empty():
            r.inventory[str(item["stock"])] = 6
        r.show_case()
        while r.case_index == idx and r.dialogue_step < r.DIALOGUES.beat_keys(idx).size():
            var beat: Dictionary = r.DIALOGUES.scene(idx,r.dialogue_step,str(item["client"]))
            var best: int = 0
            for n in range(3):
                if int(beat["choices"][n]["grade"]) == 2:
                    best = n
            game._on_choice("case_pick_"+str(best))
        if not _finish_field_case(game,r,idx) or r.case_index != idx+1:
            push_error("Caso nao concluido: "+str(idx+1))
            quit(98)
            return
    if r.inside():
        r.leave()
    r.enter("maintenance")
    game._close()
    if not r.inside() or r.room != "maintenance" or not game.get_node("InteriorLayer").has_node("RoomArtwork"):
        push_error("Oficina sem interior proprio")
        quit(101)
        return
    var maintenance_art: Node2D = game.get_node("InteriorLayer/RoomArtwork")
    if maintenance_art.get_child_count() != 6 or not maintenance_art.has_node("Bancada"):
        push_error("Sprites reais da oficina incompletos")
        quit(103)
        return
    r.leave()
    r.enter("office")
    game._close()
    if not game.get_node("InteriorLayer").has_node("RoomArtwork"):
        push_error("Escritorio sem interior proprio")
        quit(102)
        return
    var office_art: Node2D = game.get_node("InteriorLayer/RoomArtwork")
    if office_art.get_child_count() != 6 or not office_art.has_node("Mesa"):
        push_error("Sprites reais do escritorio incompletos")
        quit(104)
        return
    for prop in office_art.get_children():
        var sprite := prop as Sprite2D
        if sprite == null or sprite.texture == null:
            push_error("Sprite com textura ausente")
            quit(105)
            return
    var baltazar := game.get_node_or_null("InteriorLayer/BaltazarAtendente") as Sprite2D
    if baltazar == null or baltazar.texture == null or not baltazar.region_enabled:
        push_error("Baltazar ausente no escritorio")
        quit(109)
        return
    game.player.global_position = Vector2(294,373)
    game._try_interact()
    if not game.dialogue_open or not game.dialog_title.text.begins_with("Baltazar"):
        push_error("Atendimento do Baltazar inacessivel")
        quit(110)
        return
    game._close()
    if ROOM_CATALOG.ROOMS.has("biblioteca") or CASES.active(10)["room"] != "office" or not office_art.has_node("Arquivo"):
        push_error("Arquivo Legal nao transferido ao escritorio")
        quit(107)
        return
    game.player.global_position = Vector2(970,450)
    game._try_interact()
    if not game.dialogue_open or game.dialog_title.text != "Arquivo Legal de Santa Mortalha":
        push_error("Arquivo Legal inacessivel no escritorio")
        quit(108)
        return
    game._close()
    var transition: Node = game.get_node("DoorTransition")
    var door: TextureRect = transition.get_node_or_null("GothicCurtain/AnimatedGothicDoor")
    if door == null or door.texture == null:
        push_error("Animacao gotica de porta ausente")
        quit(106)
        return
    var cfg := ConfigFile.new()
    if cfg.load("user://save.cfg")!=OK:
        push_error("Salvamento de casos inexistente")
        quit(99)
        return
    if int(cfg.get_value("save","case_index",-1))!=CASES.total():
        push_error("Progresso de casos nao persistiu")
        quit(100)
        return
    print("INTERIORS OK: 10 salas, 20 casos, estoque, salvamento e transicoes.")
    quit(0)
