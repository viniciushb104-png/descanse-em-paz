extends RefCounted
## A orientação é derivada do estado real, sem conceder autorização,
## modificar fila ou revelar a resposta dos desafios. Destino não é rota.
const WAKE=preload("res://scripts/systems/wake_ceremony.gd")
const FIELD=preload("res://scripts/world/burial_field.gd")
const CATALOG=preload("res://scripts/world/interior_catalog.gd")
const DISTRICT=preload("res://scripts/world/district_layout.gd")
const CASES=preload("res://scripts/systems/customer_cases.gd")
const DIALOGUES=preload("res://scripts/systems/dialogue_scenes.gd")
const SHORT_ROOMS := {"office":"Escritório","maintenance":"Oficina","hospital":"Hospital","garagem":"Garagem","preparo":"Conservação","crematorio":"Crematório","fiscalizacao":"Fiscalização","funeraria":"Funerária Umbra","chapel":"Capela do Último Adeus","fornecedor":"Empório"}
const INTRO := [
    ["osvaldo","Seu Osvaldo","Converse com Seu Osvaldo.","Conheça as responsabilidades da equipe antes de iniciar os serviços."],
    ["office","Escritório","Converse com Baltazar sobre os documentos.","Acolher a família inclui conferir informações e encaminhamentos."],
    ["plot","Jazigo B-13","Confira a disponibilidade do jazigo B-13.","A identificação e a reserva evitam confusões no registro."],
    ["office","Escritório","Registre o atendimento com Baltazar.","Registre receitas e custos separadamente; margem não é lucro líquido."],
    ["maintenance","Oficina","Planeje a manutenção da quadra leste.","Caminhos, vegetação e drenagem fazem parte do cuidado diário."],
    ["hospital","Hospital","Converse com a Dra. Penélope.","Compreenda o papel dos profissionais de saúde na documentação."],
    ["office","Escritório","Confira a orientação sobre o Registro Civil.","A documentação tem funções distintas; consulte as fontes do jogo."],
    ["garagem","Garagem","Inspecione a frota com Arquimedes.","Atenção à revisão, aos registros e à segurança antes de um serviço."],
    ["preparo","Conservação","Converse com Dona Clotilde.","Reconheça a importância da equipe habilitada e da biossegurança."],
    ["crematorio","Crematório","Confira os requisitos com Seu Cinério.","A escolha da família e os registros devem ser respeitados."],
    ["fiscalizacao","Fiscalização","Converse com Marcela sobre o ambiente.","O cuidado também envolve resíduos, espaço e conformidade."],
    ["office","Escritório","Prepare o orçamento com Baltazar.","Informe valores e opções com clareza, sem cobrar extras ocultos."]
]
const CARDINALS := ["Leste","Sudeste","Sul","Sudoeste","Oeste","Noroeste","Norte","Nordeste"]

static func region(room: String,p: Vector2) -> String:
    if not room.is_empty(): return SHORT_ROOMS.get(room,"Interior")
    if p.x>=1536.0:
        if p.y<0.0: return "Necrópole"
        if p.y>=1415.0: return "Jardim da Memória"
        return "Distrito dos Eternos"
    if p.y<92.0: return "Jardim Norte"
    if p.y>=960.0: return "Jardim Sul"
    return "Jardim do Último Suspiro"

static func direction(delta: Vector2) -> String:
    if delta.length()<95.0: return "Próximo"
    return CARDINALS[posmod(roundi(delta.angle()/(PI/4.0)),8)]

static func _station(game: Node, id: String) -> Dictionary:
    for st in game.STATIONS+DISTRICT.STATIONS:
        if str(st["id"])==id: return st
    return {}

static func _point(room: String,id: String) -> Dictionary:
    for p in CATALOG.points(room):
        if p["id"]==id: return p
    return {}

static func _task(title: String,action: String,reason: String,destination: String,world_id: String,room: String="",inner_id: String="agent") -> Dictionary:
    return {"title":title,"action":action,"learning":reason,"destination":destination,"world_id":world_id,"room":room,"inner_id":inner_id}

static func describe(game: Node) -> Dictionary:
    var current: String=game.rooms.room
    var order: Dictionary=game.burial_queue.pending()
    var task: Dictionary={}
    if not order.is_empty():
        var state: Dictionary=WAKE.state(order)
        var title: String="O Último Adeus"
        if not WAKE.done(order):
            if not WAKE.ready(order):
                task=_task(title,"Prepare os pedidos da família (%d/5)." % WAKE.matches(order),"Escute as preferências individuais antes de montar o salão.","Capela • Anselmo","chapel","chapel","chapel_attendant")
            elif not bool(state.get("received",false)):
                task=_task(title,"Receba a família na capela.","Confirme os preparativos com a família, sem antecipar a despedida.","Capela • família","chapel","chapel","wake_family")
            elif not bool(state.get("farewell",false)):
                task=_task(title,"Respeite o momento de despedida.","A família precisa de acolhimento e de tempo.","Capela • caixão","chapel","chapel","wake_coffin")
            else:
                task=_task(title,"Encerre a cerimônia com a família.","Registre a etapa de despedida antes de seguir ao sepultamento.","Capela • caixão","chapel","chapel","wake_coffin")
        else:
            var plot: String=str(order.get("plot","B-13"))
            var active: bool=is_instance_valid(game.burial_field) and game.burial_field.active
            if active and WAKE.done(order):
                var hits: int=game.burial_field.count_for(plot)
                task=_task("Ofício de Osvaldo",("Conclua o sepultamento no jazigo %s." % plot) if hits>=6 else ("Trabalhe no jazigo %s (%d/6)." % [plot,hits]),"Identificação e registro preservam a memória e a rastreabilidade.","Jazigo "+plot,"field_dig")
                task["world_point"]=FIELD.position_for(plot)
            else:
                task=_task("Ofício de Osvaldo","Procure Osvaldo e pegue a pá.","A ordem deve estar registrada antes do trabalho de campo.","Seu Osvaldo","osvaldo")
        task["order"]=str(order.get("customer","Família"))
    elif game.stage<INTRO.size():
        var i:=clampi(int(game.stage),0,INTRO.size()-1)
        var row: Array=INTRO[i]
        var id: String=row[0]
        task=_task("Expediente • %02d/12" % (i+1),row[2],row[3],row[1],id,id if CATALOG.ROOMS.has(id) else "")
    else:
        var item: Dictionary=CASES.active(game.rooms.case_index)
        if item.is_empty():
            task=_task("Expediente livre","Todos os 20 atendimentos concluídos.","Revise o Caderno de Ofícios e explore as histórias sem pressionar as famílias.","Santa Mortalha","")
        else:
            var room: String=str(item["room"])
            task=_task("Atendimento %02d/20" % (game.rooms.case_index+1),"Converse com "+str(item["client"])+".","Escute a situação, confira as informações e oriente sem pressionar.",SHORT_ROOMS.get(room,room),room,room,"client")
            if game.rooms.awaiting_reaction:
                task["action"]="Retome o atendimento de "+str(item["client"])+"."
            task["case_context"]=str(item["context"])
    task["location"]=region(current,game.player.global_position)
    var next: Dictionary={}
    var world_id: String=task["world_id"]
    if not world_id.is_empty():
        if not current.is_empty():
            if current==str(task["room"]):
                next=_point(current,str(task["inner_id"]))
            else:
                next=_point(current,"exit")
        elif task.has("world_point") and task["world_point"]!=Vector2.ZERO:
            next={"id":"field_dig","p":task["world_point"]}
        else:
            next=_station(game,world_id)
    task["has_target"]=not next.is_empty()
    if task["has_target"]:
        task["point"]=next["p"]
        task["next_id"]=next["id"]
        var bearing:=direction(Vector2(next["p"])-game.player.global_position)
        var destination: String=task["destination"]
        if next["id"]=="exit":
            task["cue"]="Saída · "+bearing+" → "+destination
        else:
            task["cue"]=destination+" · "+bearing
    else:
        task["cue"]=task["destination"]
    return task
