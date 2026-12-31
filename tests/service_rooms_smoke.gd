extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const ART=preload("res://scripts/world/service_room_art.gd")
const CATALOG=preload("res://scripts/world/interior_catalog.gd")
const STORY=preload("res://scripts/systems/last_ticket.gd")
const URNS=preload("res://scripts/systems/urn_catalog.gd")
const STORE=preload("res://scripts/systems/save_store.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error(reason)
    quit(203)

func _visit(game: Node2D, key: String) -> void:
    game._close()
    if game.rooms.inside():
        game.rooms.leave()
    game.rooms.enter(key)
    game._close()

func _click_point(game: Node2D, id: String) -> void:
    game._close()
    for point in CATALOG.points(game.rooms.room):
        if str(point["id"])==id:
            game.player.global_position=point["p"]
            game._try_interact()
            return

func _accessible(game: Node2D, key: String) -> bool:
    var points: Array=CATALOG.points(key)
    for point in points:
        var pos: Vector2=point["p"]
        if not game.can_player_stand(pos) or str(game.rooms.nearest(pos).get("id",""))!=str(point["id"]):
            push_error("Ponto bloqueado ou ambíguo: "+key+" "+str(point))
            return false
    var frontier: Array[Vector2]=[CATALOG.ENTRY]
    var visited: Dictionary={CATALOG.ENTRY:true}
    var cursor:=0
    while cursor<frontier.size():
        var p: Vector2=frontier[cursor]
        cursor+=1
        for d in [Vector2(16,0),Vector2(-16,0),Vector2(0,16),Vector2(0,-16)]:
            var n: Vector2=p+d
            if visited.has(n) or not game.can_player_stand(n) or not game.can_player_stand(p+d*0.5):
                continue
            visited[n]=true
            frontier.append(n)
    for point in points:
        var reached:=false
        for p in frontier:
            if p.distance_to(point["p"])<22.0:
                reached=true
                break
        if not reached:
            push_error("Ponto sem caminho: "+str(point))
            return false
    return true

func _run() -> void:
    STORE.clear()
    var game: Node2D=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    var cash: int=game.money
    var reputation: int=game.reputation
    var campaign: int=game.rooms.case_index
    var stock: Dictionary=game.rooms.inventory.duplicate(true)
    var cremation: Dictionary=game.rooms.cremation_referral.duplicate(true)
    # Todos os ambientes: arte, geometria compartilhada, caminho, profundidade.
    for key_value in ["hospital","garagem","crematorio","funeraria","preparo","fiscalizacao"]:
        var key: String=str(key_value)
        _visit(game,key)
        await process_frame
        var layer: Node2D=game.get_node_or_null("InteriorLayer/RoomArtwork")
        if layer==null or layer.room_key!=key or layer.architecture()==null or layer.architecture().get_size()!=Vector2(1152,648):
            _fail("Arquitetura própria ausente: "+key)
            return
        if game.rooms.service_solids!=ART.solid_rects(key) or not _accessible(game,key):
            _fail("Circulação inconsistente: "+key)
            return
        for spec in ART.props(key):
            var sprite: Sprite2D=layer.get_node_or_null(str(spec["id"])+"/Sprite") as Sprite2D
            var base: Rect2=spec["base"]
            if sprite==null or sprite.texture==null or game.is_walkable(base.get_center()):
                _fail("Sprite ou base sólida ausente: "+key+" "+str(spec["id"]))
                return
            var image: Image=sprite.texture.get_image()
            if image==null or image.detect_alpha()==Image.ALPHA_NONE:
                _fail("Sprite sem transparência: "+str(spec["id"]))
                return
        var station: Node2D=layer.get_node("station")
        layer._update_depth(Vector2(480,252))
        if station.z_index<=game.player.z_index+game.player.character_sprite.z_index:
            _fail("Mesa não encobre jogador atrás.")
            return
        layer._update_depth(Vector2(480,348))
        if station.z_index>=game.player.z_index:
            _fail("Mesa encobre jogador pela frente.")
            return
        layer.set_customer("VISITA DE TESTE","sofredor")
        if layer.customer_label.text!="VISITA DE TESTE" or layer.customer_sprite.texture.resource_path!=ART.visitor_path("sofredor"):
            _fail("Sprite de visitante não acompanhou perfil.")
            return
        _click_point(game,"agent")
        if not game.dialogue_open:
            _fail("Atendimento do agente deixou de funcionar: "+key)
            return
        if key in ["funeraria","preparo","fiscalizacao"]:
            var ids: Dictionary={"funeraria":"amalia","preparo":"clotilde","fiscalizacao":"marcela"}
            if game.dialog_portrait.identity.get("id","")!=ids[key] or game.dialog_portrait.portrait_texture==null:
                _fail("Atendente do novo interior sem retrato: "+key)
                return
            if key=="funeraria":
                layer._animate_agent(0.0,Vector2(230,343))
                if layer.agent_visual["sprite"].texture.resource_path!="res://assets/sprites/madame_amalia/left.png":
                    _fail("Pose original da Madame não foi mantida.")
                    return
                layer._animate_agent(0.0,Vector2(360,343))
                if layer.agent_visual["sprite"].texture.resource_path!="res://assets/sprites/madame_amalia/right.png":
                    _fail("Madame não olha para a direita.")
                    return
                _click_point(game,"magazine_table")
                if not game.dialogue_open:
                    _fail("Mesa de revistas da Umbra inacessível.")
                    return
            _click_point(game,"open_day_station")
            if not game.dialogue_open or not game.dialog_body.text.contains("O Dia das Portas Abertas"):
                _fail("Mesa cultural não abriu: "+key)
                return
        if key=="garagem":
            _click_point(game,"service_vehicle")
            if not game.dialogue_open or game.dialog_portrait.identity.get("id","")!="arquimedes":
                _fail("Acesso à frota ausente.")
                return
        if key=="crematorio":
            _click_point(game,"service_urn_display")
            if not game.dialogue_open or game.dialog_portrait.identity.get("id","")!="cinerio":
                _fail("Acesso ao mostruário ausente.")
                return
        game._close()
        game.rooms.leave()
        if not game.rooms.service_solids.is_empty() or game.has_node("InteriorLayer/RoomArtwork"):
            _fail("Arte ou colisões permaneceram fora da sala.")
            return
    # Empório: dois gabinetes contendo os 12 modelos reais, sem duplicatas.
    _visit(game,"fornecedor")
    await process_frame
    var emporio: Node2D=game.get_node("InteriorLayer/RoomArtwork")
    if emporio.architecture()==null or emporio.architecture().get_size()!=Vector2(1152,648) or not _accessible(game,"fornecedor"):
        _fail("Arquitetura ou circulação do Empório inválida.")
        return
    var displayed: Dictionary={}
    for cabinet in ["urn_display","urn_display_2"]:
        for child in emporio.get_node(cabinet).get_children():
            if not str(child.name).begins_with("Urn_"):
                continue
            var id: String=str(child.name).trim_prefix("Urn_")
            if displayed.has(id) or child.texture==null or child.texture.resource_path!=URNS.product_art(id):
                _fail("Urna duplicada ou incorreta no mostruário: "+id)
                return
            displayed[id]=true
    if displayed.size()!=12 or emporio.violeta_holder.visible or game.rooms.service_solids!=ART.solid_rects("fornecedor",false):
        _fail("Exposição incompleta ou Violeta antecipada na campanha.")
        return
    _click_point(game,"violeta")
    if game.dialog_portrait.identity.get("id","")!="gervasio" or game.dialog_portrait.portrait_texture==null:
        _fail("Balcão inicial não usa retrato de Gervásio.")
        return
    game.rooms.case_index=3
    game.rooms.update_client()
    if not emporio.violeta_holder.visible or game.rooms.service_solids!=ART.solid_rects("fornecedor",true) or not _accessible(game,"fornecedor"):
        _fail("Promoção ou circulação de Violeta inconsistente.")
        return
    _click_point(game,"violeta")
    if game.dialog_portrait.identity.get("id","")!="client_03" or game.dialog_portrait.portrait_texture==null:
        _fail("Retrato da Violeta ausente.")
        return
    _click_point(game,"magazine_table")
    if not game.dialogue_open:
        _fail("Mesa de revistas inacessível.")
        return
    game.rooms.case_index=campaign
    game._close()
    game.rooms.leave()
    _visit(game,"crematorio")
    var urns_before: Dictionary=game.rooms.urn_stock.duplicate(true)
    _click_point(game,"service_urn_display")
    game._on_choice("urn_showcase_browse")
    if game.magazine_view==null or not game.magazine_view.urn_book or game.magazine_view.mode!="browse" or game.magazine_view.index!=2 or game.magazine_view.select_button.visible:
        _fail("Consulta do crematório deixou de ser somente leitura.")
        return
    game.magazine_view.go(13)
    if game.magazine_view.select_button.visible or game.rooms.urn_stock!=urns_before or game.rooms.inventory!=stock or game.money!=cash or game.rooms.cremation_referral!=cremation:
        _fail("Consulta do crematório alterou estoque, caixa ou missão.")
        return
    game._close()
    game.rooms.leave()
    # A missão é opcional e tem ordem de locais, escolhas e recompensa única.
    _visit(game,"garagem")
    _click_point(game,"service_note")
    game._on_choice("ticket_accept")
    if game.rooms.ticket_step!=0:
        _fail("Missão iniciou fora do hospital.")
        return
    _visit(game,"hospital")
    _click_point(game,"service_note")
    if not game.dialogue_open or game.dialog_portrait.identity.get("id","")!="penelope" or game.dialog_portrait.portrait_texture==null:
        _fail("Recados ou retrato de Penélope ausentes.")
        return
    game._on_choice("ticket_accept")
    if game.rooms.ticket_step!=1 or int(STORE.read()["config"].get_value("save","last_ticket_step",0))!=1:
        _fail("Aceite não persistiu.")
        return
    game._on_choice("ticket_pick_1_1")
    if game.rooms.ticket_step!=1:
        _fail("Resposta fora da garagem avançou.")
        return
    _visit(game,"garagem")
    _click_point(game,"service_note")
    if game.dialog_portrait.identity.get("id","")!="arquimedes" or game.dialog_portrait.portrait_texture==null:
        _fail("Retrato de Arquimedes ausente.")
        return
    game._on_choice("ticket_pick_1_0")
    if game.rooms.ticket_step!=1 or game.money!=cash:
        _fail("Escolha errada alterou estado ou cobrou.")
        return
    game._on_choice("ticket_reopen")
    game._on_choice("ticket_pick_1_1")
    if game.rooms.ticket_step!=2:
        _fail("Pista da garagem não avançou.")
        return
    # Reinicia a cena a partir do save real sem perder campanha, sala ou missão.
    game.queue_free()
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    if game.rooms.ticket_step!=2 or game.rooms.room!="garagem" or game.money!=cash or game.rooms.case_index!=campaign:
        _fail("Retomada da missão alterou estado salvo.")
        return
    _visit(game,"crematorio")
    _click_point(game,"service_note")
    game._on_choice("ticket_pick_2_2")
    if game.rooms.ticket_step!=3:
        _fail("Pista do crematório não avançou.")
        return
    game._on_choice("ticket_finish")
    if game.rooms.ticket_step!=3 or game.money!=cash:
        _fail("Conclusão fora do hospital.")
        return
    _visit(game,"hospital")
    _click_point(game,"service_note")
    game._on_choice("ticket_finish")
    game._on_choice("ticket_finish")
    if game.rooms.ticket_step!=STORY.COMPLETE or game.money!=cash+STORY.REWARD or game.reputation!=mini(100,reputation+STORY.REPUTATION) or game.rooms.inventory!=stock or game.rooms.cremation_referral!=cremation or game.rooms.case_index!=campaign:
        _fail("Pagamento duplicado ou interferência na campanha.")
        return
    var cfg: ConfigFile=STORE.read()["config"]
    if int(cfg.get_value("save","last_ticket_step",0))!=STORY.COMPLETE or int(cfg.get_value("save","money",0))!=cash+STORY.REWARD:
        _fail("Conclusão e pagamento não persistiram juntos.")
        return
    game.queue_free()
    await process_frame
    STORE.clear()
    print("SERVICE ROOMS OK: sete cenários, 12 urnas, colisões, acessos e missão opcional com persistência e recompensa única.")
    quit(0)
