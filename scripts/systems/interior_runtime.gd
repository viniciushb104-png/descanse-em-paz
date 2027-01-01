extends Node
## Gerenciador de transicoes, casos humanos e estoque: estado preservado no save principal.
const LANDMARKS=preload("res://scripts/world/city_landmarks.gd")
const CATALOG = preload("res://scripts/world/interior_catalog.gd")
const CASES = preload("res://scripts/systems/customer_cases.gd")
const LEGAL = preload("res://scripts/systems/legal_lessons.gd")
const DIALOGUES = preload("res://scripts/systems/dialogue_scenes.gd")
var room: String = ""
var return_point := Vector2(748,714)
var case_index: int = 0
var pending_burial_id := ""
const BURIAL_CASES := [1,5,16]
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const LAST_TICKET = preload("res://scripts/systems/last_ticket.gd")
var ticket_step: int = 0
const OPEN_DAY = preload("res://scripts/systems/open_day.gd")
var open_day_step: int = 0
const SERVICE_ART = preload("res://scripts/world/service_room_art.gd")
const CHAPEL_DECOR = preload("res://scripts/world/chapel_decor.gd")
var chapel_solids: Array[Rect2] = []
var service_solids: Array[Rect2] = []
const COFFINS = preload("res://scripts/systems/coffin_catalog.gd")
const MAGAZINE = preload("res://scripts/systems/funeral_magazine_data.gd")
const URNS = preload("res://scripts/systems/urn_catalog.gd")
const CREMATION = preload("res://scripts/systems/cremation_story.gd")
var urn_stock: Dictionary = {"essencia":1}
# Encaminhamento paralelo, independente dos 20 casos e da fila de sepultamento.
var cremation_referral: Dictionary = {}
const FUNERAL_LORE = preload("res://scripts/systems/funeral_lore.gd")
var coffin_stock: Dictionary = {"serenidade":2}
var coffin_selection: Dictionary = {}
const FIELD = preload("res://scripts/world/burial_field.gd")
var inventory: Dictionary = {"caixao":2,"urna":1}
var skip_entry: bool = false
var changing: bool = false
## Progress along one conversation, preserved in save.cfg.
var dialogue_step: int = 0
var dialogue_grades: Array = []
var awaiting_reaction: bool = false
var last_grade: int = -1
var last_reaction: String = ""
var humor_used: bool = false
var repairs: int = 0

func game() -> Node2D:
    return get_parent() as Node2D

func inside() -> bool:
    return not room.is_empty()

func save_state(cfg: ConfigFile) -> void:
    cfg.set_value("save","last_ticket_step",ticket_step)
    cfg.set_value("save","open_day_step",open_day_step)
    cfg.set_value("save","current_room",room)
    cfg.set_value("save","return_point",return_point)
    cfg.set_value("save","case_index",case_index)
    cfg.set_value("save","case_pending_burial",pending_burial_id)
    sync_coffin_stock()
    cfg.set_value("save","stock",inventory)
    cfg.set_value("save","coffin_stock",coffin_stock)
    sync_urn_stock()
    cfg.set_value("save","urn_stock",urn_stock)
    cfg.set_value("save","cremation_referral",cremation_referral)
    cfg.set_value("save","coffin_selection",coffin_selection)
    cfg.set_value("save","case_dialogue_step",dialogue_step)
    cfg.set_value("save","case_dialogue_grades",dialogue_grades)
    cfg.set_value("save","case_awaiting_reaction",awaiting_reaction)
    cfg.set_value("save","case_last_grade",last_grade)
    cfg.set_value("save","case_last_reaction",last_reaction)
    cfg.set_value("save","case_humor_used",humor_used)
    cfg.set_value("save","case_repairs",repairs)

func load_state(cfg: ConfigFile) -> void:
    ticket_step = clampi(int(cfg.get_value("save","last_ticket_step",0)),0,LAST_TICKET.COMPLETE)
    open_day_step=clampi(int(cfg.get_value("save","open_day_step",0)),0,OPEN_DAY.COMPLETE)
    room = str(cfg.get_value("save","current_room",""))
    var legacy_archive := room == "biblioteca"
    if legacy_archive:
        room = "office"
    if not CATALOG.ROOMS.has(room):
        room = ""
    return_point = cfg.get_value("save","return_point",Vector2(748,714))
    if legacy_archive:
        return_point = Vector2(425,476)
    if room=="fiscalizacao" and return_point.distance_to(Vector2(2208,1155))<120.0:
        return_point = Vector2(2840,1085)
    if room=="garagem" and return_point.distance_to(Vector2(1818,1116))<120.0:
        return_point = Vector2(1860,1408)
    case_index = clampi(int(cfg.get_value("save","case_index",0)),0,CASES.total())
    pending_burial_id = str(cfg.get_value("save","case_pending_burial",""))
    inventory = cfg.get_value("save","stock",{"caixao":2,"urna":1})
    for product in ["caixao","urna"]:
        inventory[product] = maxi(0,int(inventory.get(product,0)))
    var stored_models: Variant = cfg.get_value("save","coffin_stock",{})
    coffin_stock = stored_models if stored_models is Dictionary else {}
    sync_coffin_stock()
    var stored_urns: Variant = cfg.get_value("save","urn_stock",{})
    urn_stock = stored_urns if stored_urns is Dictionary else {}
    sync_urn_stock()
    var saved_referral: Variant = cfg.get_value("save","cremation_referral",{})
    cremation_referral = saved_referral if saved_referral is Dictionary else {}
    var stored_selection: Variant = cfg.get_value("save","coffin_selection",{})
    coffin_selection = stored_selection if stored_selection is Dictionary else {}
    var max_steps: int = DIALOGUES.beat_keys(case_index).size()
    dialogue_step = clampi(int(cfg.get_value("save","case_dialogue_step",0)),0,max_steps)
    dialogue_grades = cfg.get_value("save","case_dialogue_grades",[])
    if not dialogue_grades is Array:
        dialogue_grades = []
    while dialogue_grades.size() > max_steps:
        dialogue_grades.pop_back()
    # Old saves have no dialogue state; their completed cases remain completed.
    dialogue_step = mini(dialogue_step,dialogue_grades.size())
    awaiting_reaction = bool(cfg.get_value("save","case_awaiting_reaction",false))
    last_grade = int(cfg.get_value("save","case_last_grade",-1))
    last_reaction = str(cfg.get_value("save","case_last_reaction",""))
    humor_used = bool(cfg.get_value("save","case_humor_used",false))
    repairs = maxi(0,int(cfg.get_value("save","case_repairs",0)))
    # Compatibilidade com saves antigos pausados na reacao positiva.
    if awaiting_reaction and last_grade > 0:
        awaiting_reaction = false
        dialogue_step = mini(max_steps,dialogue_step + 1)

func apply_room() -> void:
    for item in ["GroundLayer","LobbyBeauty","TreeLayer","PropsLayer","GravesLayer","DistrictLayer","ExpansionLayer","DepthLayer","CloudLayer"]:
        game().get_node(item).visible = not inside()
    game().get_node("InteriorLayer").set_room(room)
    _refresh_chapel_layout()
    service_solids = SERVICE_ART.solid_rects(room)
    refresh_open_day_station()
    var camera := game().get_node("Player/Camera2D") as Camera2D
    if inside():
        camera.zoom = Vector2.ONE
        camera.limit_left = 0
        camera.limit_top = 0
        camera.limit_right = 1152
        camera.limit_bottom = 648
    else:
        camera.zoom = Vector2(0.75,0.75)
        camera.limit_top = -1728
        camera.limit_right = 3072
        camera.limit_bottom = 2304
    update_client()
    refresh_urn_display()

func update_client() -> void:
    if not inside():
        return
    if room=="fornecedor":
        var art: Node2D = game().get_node("InteriorLayer").room_art
        if is_instance_valid(art) and art.has_method("set_violeta_available"):
            art.set_violeta_available(case_index>=3)
        service_solids=SERVICE_ART.solid_rects(room,case_index>=3)
        if not game().can_player_stand(game().player.global_position):
            game().player.global_position=game().nearest_safe_position(game().player.global_position)
    var next: Dictionary = CASES.active(case_index)
    if next.is_empty() or str(next["room"]) != room:
        game().get_node("InteriorLayer").set_customer("VISITANTE","calmo")
    else:
        game().get_node("InteriorLayer").set_customer(str(next["client"]),str(next["profile"]))

func nearest(pos: Vector2) -> Dictionary:
    var found: Dictionary = {}
    var distance := 98.0
    for s in CATALOG.points(room):
        var d: float = pos.distance_to(s["p"])
        var reach: float = 62.0 if str(s["id"]) == "exit" else 98.0
        if d < distance and d < reach:
            distance=d
            found=s
    return found

func walkable(pos: Vector2) -> bool:
    if CATALOG.magazine_table(room).has_point(pos):
        return false
    # A arquitetura e o mobiliário compartilham o mapa lógico.
    if room=="chapel":
        for rect in chapel_solids:
            if rect.has_point(pos):
                return false
    for rect in service_solids:
        if rect.has_point(pos):
            return false
    return pos.x >= 65.0 and pos.x <= 1088.0 and pos.y >= 164.0 and pos.y <= 575.0

func _refresh_chapel_layout(relocate: bool = false) -> void:
    if room=="chapel":
        chapel_solids = CHAPEL_DECOR.solid_rects(game().burial_queue.pending())
    else:
        chapel_solids.clear()
    if room=="chapel" and relocate and not game().can_player_stand(game().player.global_position):
        game().player.global_position = game().nearest_safe_position(game().player.global_position)
        game().player.virtual_direction = Vector2.ZERO
        game().player.velocity = Vector2.ZERO

func safe_spawn() -> Vector2:
    return CATALOG.ENTRY if inside() else Vector2(748,714)

func offer_entry(id: String) -> bool:
    if inside() or skip_entry or changing or not CATALOG.ROOMS.has(id):
        return false
    # A entrada agora e direta e animada: sem pergunta nem popup.
    enter(id)
    return true

func enter(id: String) -> void:
    if not CATALOG.ROOMS.has(id) or inside() or changing:
        return
    changing = true
    game().get_node("DoorTransition").travel(_enter_now.bind(id), _end_transition,str(LANDMARKS.INFO.get(id,[CATALOG.ROOMS[id]["title"]])[0]))

func _enter_now(id: String) -> void:
    return_point = game().player.global_position
    room = id
    game().player.global_position = CATALOG.ENTRY
    game().player.virtual_direction = Vector2.ZERO
    game().player.velocity = Vector2.ZERO
    apply_room()
    game()._save_game()
    game()._close()
    game()._notify(str(CATALOG.ROOMS[id]["title"])+"  |  E: interagir",1.65)

func leave() -> void:
    if not inside() or changing:
        return
    changing = true
    game().get_node("DoorTransition").travel(_leave_now, _end_transition,"Santa Mortalha")

func _leave_now() -> void:
    room = ""
    game().player.global_position = return_point
    game().player.virtual_direction = Vector2.ZERO
    game().player.velocity = Vector2.ZERO
    apply_room()
    game()._save_game()
    game()._close()
    game()._notify("Santa Mortalha  |  Explore o distrito",1.35)
    game()._refresh_ui()

func _end_transition() -> void:
    changing = false
    game()._refresh_ui()

func refresh_urn_display() -> void:
    if room not in ["fornecedor","crematorio"]: return
    var art: Node2D=game().get_node("InteriorLayer").room_art
    if is_instance_valid(art) and art.has_method("set_urn_context"):
        art.set_urn_context(urn_stock,int(inventory.get("urna",0)),cremation_referral)

func interact(id: String) -> void:
    if room=="chapel" and id=="chapel_attendant":
        chapel_attendant()
        return
    if room=="chapel" and id.begins_with("wake_"):
        wake_interact(id)
        return
    match id:
        "exit":
            leave()
        "service_note":
            ticket_menu()
        "open_day_station":
            open_day_menu()
        "service_tools":
            if room=="garagem":
                game()._show_character("Arquimedes Ossário","As ferramentas estão prontas. Na maquete da oficina, confira a frota antes do treino; não fazemos reparos improvisados.","motorista",[{"text":"Oficina da Última Viagem","action":"activity_start_workshop"},{"text":"Voltar","action":"close"}])
        "prep_inventory":
            if room=="preparo":
                game()._show_character("Dona Clotilde Eternélia","O acervo da mostra precisa de atenção. Ensaiamos com peças de maquete, sem qualquer preparação corporal.","tecnica",[{"text":"Organizar bancada","action":"activity_start_prep_bench"},{"text":"Voltar","action":"close"}])
        "service_vehicle":
            if room=="garagem":
                game()._show_character("Arquimedes Ossário","O carro está descansando entre viagens. Podemos fazer um percurso de treino, sem cobrar nem alterar os serviços autorizados.", "motorista",[{"text":"Treinar direção","action":"drive_training"},{"text":"Oficina da Última Viagem","action":"activity_start_workshop"},{"text":"Voltar","action":"close"}])
        "service_urn_display":
            if room=="crematorio":
                var words:="O mostruário apresenta amostras. A família escolhe no Empório; a consulta não reserva nem autoriza."
                var status:=str(cremation_referral.get("status",""))
                if bool(cremation_referral.get("urn_reserved",false)) and status in ["reserved","ready_delivery"]:
                    words="Esta é a urna "+str(cremation_referral.get("name",""))+" vinculada à ordem CE-027 de Celeste. "+("A entrega à família ainda precisa ser confirmada na Umbra." if status=="ready_delivery" else "Ela permanece reservada enquanto conferimos os registros.")
                game()._show_character("Seu Cinério Brasa",words,"crematorio",[{"text":"Folhear os 12 modelos","action":"urn_showcase_browse"},{"text":"Consultar encaminhamentos","action":"cremation_triage"},{"text":"Voltar","action":"close"}])
        "urn_collection_0","urn_collection_6":
            urn_collection(0 if id=="urn_collection_0" else 6)
        "agent":
            if room == "fornecedor":
                stock_menu()
            elif room == "funeraria":
                game()._show_character("Madame Amália Umbra","O cliente decide, nós orientamos. O único empurrão permitido aqui é no carrinho de arquivos.","diretora",[{"text":"Ver fila de atendimentos","action":"case_board"},{"text":"Direitos do consumidor","action":"legal_valores"},{"text":"Flores para a Eternidade — bancada","action":"activity_start_flowers"},{"text":"Conheça Madame Amália na revista","action":"magazine_amalia"},{"text":"Como escolher um caixão?","action":"coffin_advice"},{"text":"Atendimento sobre cremação","action":"cremation_referral_menu"},{"text":"Fechar","action":"close"}],"ironico")
            else:
                game()._interact(room)
        "magazine_table":
            magazine_table_menu()
        "violeta":
            violet_menu()
        "client":
            show_case()
        "board":
            show_board()
        "catalog":
            if room == "office":
                game()._interact("biblioteca")
            elif room == "fornecedor":
                stock_menu()
            elif room=="hospital":
                game()._show_character("Dra. Penélope Alvorada","Aqui conferimos as fichas fictícias do nosso mapa de treino, sem expor dados de pessoas.","medica",[{"text":"Caminho da Ficha","action":"activity_start_handoff"},{"text":"Consultar referência","action":"legal_registro"},{"text":"Voltar","action":"close"}])
            elif room == "funeraria":
                game()._show("Catalogo Umbra","Caixoes: %d em estoque. Urnas cinerarias: %d. Escolhas opcionais devem ser explicadas e nunca impostas." % [int(inventory["caixao"]),int(inventory["urna"])],[{"text":"Consultar modelos de caixões","action":"coffin_view"},{"text":"Montar homenagem floral","action":"activity_start_flowers"},{"text":"Consultar normas de consumo","action":"legal_valores"},{"text":"Fechar","action":"close"}])
            else:
                var lesson: String = "registro"
                match room:
                    "preparo": lesson="preparo"
                    "crematorio": lesson="cremacao"
                    "garagem": lesson="transporte"
                    "fiscalizacao": lesson="ambiente"
                game()._show("Balcao de orientacao",str(CATALOG.ROOMS[room]["description"]),[{"text":"Consultar referencia","action":"legal_"+lesson},{"text":"Fechar","action":"close"}])

## A mesa é livre e usa exclusivamente os recados do álbum de memórias,
## sem alterar os casos principais, a fila de sepultamentos ou o estoque.
func ticket_menu() -> void:
    if not LAST_TICKET.PEOPLE.has(room):
        return
    var person: Array=LAST_TICKET.PEOPLE[room]
    var text: String=LAST_TICKET.hint(ticket_step)
    var options: Array=[{"text":"Voltar","action":"close"}]
    if ticket_step==LAST_TICKET.COMPLETE:
        text="O mural está completo: o último bilhete de Teodoro Lume, a rota da Ponte do Relógio e a lembrança azul da linha 7. Uma cidade também é feita das pequenas histórias que seus moradores guardam."
    elif room==LAST_TICKET.expected_room(ticket_step):
        match ticket_step:
            0:
                text="Encontrei um bilhete de bonde antigo numa caixa de recordações do bairro. Foi do Teodoro Lume, um velho cobrador que fazia todos rir. Quero montar um mural público de memórias, sem nenhum dado pessoal. Você pode descobrir de qual passeio era o bilhete? Arquimedes conhecia o bonde."
                options.push_front({"text":"Ajudar a montar o mural","action":"ticket_accept"})
            1,2:
                var clue: Dictionary=LAST_TICKET.CLUES[ticket_step]
                text=str(clue["body"])
                var answers: Array=clue["options"]
                for i in range(answers.size()-1,-1,-1):
                    options.push_front({"text":str(answers[i]),"action":"ticket_pick_%d_%d" % [ticket_step,i]})
            3:
                text="A Ponte do Relógio, a linha 7... agora faz sentido! Teodoro sempre dizia que o melhor passeio não era chegar ao destino, era descobrir quem se sentava ao nosso lado. Obrigada por devolver essa história à cidade."
                options.push_front({"text":"Completar o mural de memórias","action":"ticket_finish"})
    game()._show_character(str(person[0]),LAST_TICKET.TITLE+"\n\n"+text,str(person[1]),options)

func ticket_choice(action: String) -> bool:
    if not action.begins_with("ticket_"):
        return false
    if not LAST_TICKET.PEOPLE.has(room):
        return true
    # O estado e o lugar são conferidos mesmo se uma ação antiga reaparecer.
    if room!=LAST_TICKET.expected_room(ticket_step):
        ticket_menu()
        return true
    if action=="ticket_accept" and ticket_step==0:
        ticket_step=1
        game()._save_game()
        ticket_menu()
        return true
    if action.begins_with("ticket_pick_") and ticket_step in [1,2]:
        var args:=action.trim_prefix("ticket_pick_").split("_")
        if args.size()!=2 or not args[0].is_valid_int() or not args[1].is_valid_int() or int(args[0])!=ticket_step:
            return true
        if not LAST_TICKET.correct(ticket_step,int(args[1])):
            game()._show("Uma lembrança fora do lugar","Confira as pistas e tente novamente. Nada foi consumido ou perdido.",[{"text":"Rever a pista","action":"ticket_reopen"},{"text":"Voltar","action":"close"}])
            return true
        var clue: Dictionary=LAST_TICKET.CLUES[ticket_step]
        ticket_step+=1
        game()._save_game()
        var person: Array=LAST_TICKET.PEOPLE[room]
        game()._show_character(str(person[0]),str(clue["reply"]),str(person[1]),[{"text":"Continuar a viagem","action":"close"}])
        return true
    if action=="ticket_finish" and ticket_step==3:
        ticket_step=LAST_TICKET.COMPLETE
        game().money+=LAST_TICKET.REWARD
        game().reputation=mini(100,game().reputation+LAST_TICKET.REPUTATION)
        game()._save_game()
        game()._show("Mural de memórias concluído","Teodoro voltou às conversas da cidade. Recompensa única: R$ %d fictícios e +%d de reputação." % [LAST_TICKET.REWARD,LAST_TICKET.REPUTATION],[{"text":"Fechar","action":"close"}])
        return true
    ticket_menu()
    return true

## Projeto cultural de Santa Mortalha: uma rota opcional e recompensada uma
## só vez, com ações validadas pelo estado e pela sala, sem interferir em
## atendimentos, estoque, licenças ou no bilhete de Teodoro.
func refresh_open_day_station() -> void:
    if not OPEN_DAY.PEOPLE.has(room):
        return
    var art: Node2D=game().get_node("InteriorLayer").room_art
    if is_instance_valid(art) and art.has_method("set_open_day_step"):
        art.set_open_day_step(open_day_step)

func open_day_menu() -> void:
    if not OPEN_DAY.PEOPLE.has(room):
        return
    var person: Array=OPEN_DAY.PEOPLE[room]
    var words: String=OPEN_DAY.hint(open_day_step)
    var opts: Array=[{"text":"Voltar","action":"close"}]
    if room==OPEN_DAY.expected_room(open_day_step):
        match open_day_step:
            0:
                words="Santa Mortalha merece um dia de portas abertas! Quero uma exposição gratuita sobre as nossas histórias, na recepção da Umbra: maquetes, livros e lembranças do bairro. Ajude-me a reunir um programa com Clotilde e Marcela. Não vamos vender nada nem interromper o expediente. Baltazar já está passando mal com a palavra gratuita!"
                opts.push_front({"text":"Ajudar a organizar a exposição","action":"open_day_accept"})
            1,2:
                var clue: Dictionary=OPEN_DAY.CLUES[open_day_step]
                words=str(clue["body"])
                var answers: Array=clue["options"]
                for i in range(answers.size()-1,-1,-1):
                    opts.push_front({"text":str(answers[i]),"action":"open_day_pick_%d_%d" % [open_day_step,i]})
            3:
                words="Maquetes, leituras, mural e um percurso livre de obstáculos: gostei! O programa está pronto. O evento será uma pequena homenagem às pessoas que fizeram Santa Mortalha crescer."
                opts.push_front({"text":"Entregar o programa da exposição","action":"open_day_finish"})
    elif open_day_step==OPEN_DAY.COMPLETE:
        words="Programa concluído: maquetes e painéis fictícios, leitura e mural comunitário no salão público. Entrada gratuita, sem interromper os atendimentos. Obrigada pela colaboração!"
    game()._show_character(str(person[0]),OPEN_DAY.TITLE+"\n\n"+words,str(person[1]),opts)

func open_day_choice(action: String) -> bool:
    if not action.begins_with("open_day_"):
        return false
    if not OPEN_DAY.PEOPLE.has(room):
        return true
    if room!=OPEN_DAY.expected_room(open_day_step):
        open_day_menu()
        return true
    if action=="open_day_accept" and open_day_step==0:
        open_day_step=1
        game()._save_game()
        open_day_menu()
        return true
    if action.begins_with("open_day_pick_") and open_day_step in [1,2]:
        var args:=action.trim_prefix("open_day_pick_").split("_")
        if args.size()!=2 or not args[0].is_valid_int() or not args[1].is_valid_int() or int(args[0])!=open_day_step:
            return true
        if not OPEN_DAY.correct(open_day_step,int(args[1])):
            game()._show("Vamos rever o programa","O objetivo é uma visita cultural e acolhedora, sem exposição de dados pessoais nem áreas reservadas. Tente outra opção. Nada foi perdido.",[{"text":"Rever o plano","action":"open_day_reopen"},{"text":"Voltar","action":"close"}])
            return true
        var clue: Dictionary=OPEN_DAY.CLUES[open_day_step]
        open_day_step+=1
        game()._save_game()
        var person: Array=OPEN_DAY.PEOPLE[room]
        game()._show_character(str(person[0]),str(clue["reply"]),str(person[1]),[{"text":"Continuar o projeto","action":"close"}])
        return true
    if action=="open_day_finish" and open_day_step==3:
        open_day_step=OPEN_DAY.COMPLETE
        game().money+=OPEN_DAY.REWARD
        game().reputation=mini(100,game().reputation+OPEN_DAY.REPUTATION)
        refresh_open_day_station()
        game()._save_game()
        game()._show("Programa das Portas Abertas concluído","A cidade tem uma nova exposição planejada. Recompensa única: R$ %d fictícios e +%d de reputação." % [OPEN_DAY.REWARD,OPEN_DAY.REPUTATION],[{"text":"Fechar","action":"close"}])
        return true
    open_day_menu()
    return true

func show_board() -> void:
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty():
        game()._show("Livro de ocorrencias", "Todos os 20 casos foram concluidos. Agora cada pasta registra o que foi aprendido, nao so o que foi cobrado.",[{"text":"Fechar","action":"close"}])
        return
    var office_note := ""
    if room == "office":
        match int(item["id"]):
            4:
                office_note = "\n\nBaltazar: Posso atravessar um arquivo, mas não posso alterar um cadastro sem conferir a legitimidade. Vamos agir com cautela."
            11:
                office_note = "\n\nBaltazar: Até quem flutua precisa lembrar que um cemitério está sobre o solo. Consulte as referências ambientais e oriente a estudante."
            17:
                office_note = "\n\nBaltazar: Ser transparente não significa tornar os dados dos clientes públicos. Vamos preservar a confidencialidade."
            _:
                office_note = "\n\nBaltazar: Cada pasta tem uma história, chefe. Vamos cuidar dela com respeito."
    var tier: int = DIALOGUES.tier(case_index)
    var tier_name: String = ["","Acolhimento","Contexto","Investigacao","Responsabilidade"][tier]
    game()._show("Pasta %02d/%02d - %s" % [case_index+1,CASES.total(),tier_name],
        str(item["client"])+" - "+str(item["profile"])+".\nLocal: "+str(CATALOG.ROOMS[item["room"]]["title"])+
        "\nSituacao: "+str(item["context"])+
        "\n\nEtapa da conversa: %d/%d. O humor pode acolher, mas nao substitui informacao ou documentos." % [dialogue_step,DIALOGUES.beat_keys(case_index).size()]+office_note,
        [{"text":"Fechar","action":"close"}])

func show_case() -> void:
    if not pending_burial_id.is_empty():
        game()._show("Sepultamento pendente","O atendimento ainda nao terminou. Organize o velorio na capela antes de procurar Seu Osvaldo.",[{"text":"Voltar","action":"close"}])
        return
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty():
        show_board()
        return
    if not inside() or str(item["room"]) != room:
        game()._show("Sala de espera","O proximo cliente aguarda em "+str(CATALOG.ROOMS[item["room"]]["title"])+".",[{"text":"Fechar","action":"close"}])
        return
    if awaiting_reaction:
        _show_reaction()
    elif dialogue_step >= DIALOGUES.beat_keys(case_index).size():
        _audit()
    else:
        _show_beat()

func _show_beat() -> void:
    var item: Dictionary = CASES.active(case_index)
    var beat: Dictionary = DIALOGUES.scene(case_index,dialogue_step,str(item.get("client","Cliente")))
    if beat.is_empty():
        _audit()
        return
    var responses: Array = []
    for index in range((beat["choices"] as Array).size()):
        var option: Dictionary = beat["choices"][index]
        responses.append({"text":str(option["text"]),"action":"case_pick_"+str(index)})
    responses.append({"text":"Consultar o livro de ocorrencias","action":"case_board"})
    var chapter: String = "Conversa %d/%d" % [dialogue_step+1,int(beat["total"])]
    var spoken_line: String = str(beat["line"])
    if not last_reaction.is_empty():
        spoken_line = "Antes: "+last_reaction+"\n\n"+spoken_line
    var speaking_profile: String = str(beat.get("profile",""))
    if speaking_profile.is_empty():
        speaking_profile = str(item["profile"])
    var emotion_by_mode: Dictionary = {
        "warm":"alegre", "verify":"preocupado",
        "deep":"surpreso", "plan":"ironico", "close":"alegre"
    }
    var emotion: String = str(emotion_by_mode.get(str(beat["mode"]),"alegre"))
    game()._show_character(str(beat["speaker"]),chapter+"\n\n"+spoken_line,speaking_profile,responses,emotion)

func choose_dialogue_option(index: int) -> void:
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty() or not inside() or room != str(item["room"]) or awaiting_reaction:
        return
    var beat: Dictionary = DIALOGUES.scene(case_index,dialogue_step,str(item["client"]))
    if beat.is_empty() or index < 0 or index >= (beat["choices"] as Array).size():
        return
    var reaction: Dictionary = DIALOGUES.reaction(case_index,dialogue_step,index,str(item["client"]))
    if reaction.is_empty():
        return
    last_grade = int(reaction["score"])
    last_reaction = str(reaction["line"])
    if last_grade > 0:
        if dialogue_grades.size() == dialogue_step:
            dialogue_grades.append(last_grade)
        elif dialogue_step < dialogue_grades.size():
            dialogue_grades[dialogue_step] = last_grade
        if str(reaction["tone"]) == "humor":
            humor_used = true
    else:
        # A hypothetical shortcut is blocked before any non-compliant service occurs.
        repairs += 1
        game().reputation = maxi(0,game().reputation-1)
        game().compliance = maxi(0,game().compliance-2)
    # Resposta responsavel ja segue para o proximo dialogo.
    # Atalho inseguro exige reparo antes de qualquer servico.
    if last_grade > 0:
        dialogue_step += 1
        awaiting_reaction = false
        last_grade = -1
        last_reaction = str(reaction["line"])
        game()._save_game()
        show_case()
    else:
        awaiting_reaction = true
        game()._save_game()
        _show_reaction()
    game()._refresh_ui()

func _show_reaction() -> void:
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty():
        return
    var response: Array = [{"text":"Corrigir a resposta","action":"case_retry"}] if last_grade == 0 else [{"text":"Continuar","action":"case_advance"}]
    response.append({"text":"Retomar mais tarde","action":"close"})
    var last: Dictionary = DIALOGUES.scene(case_index,dialogue_step,str(item["client"]))
    var speaking_profile: String = str(last.get("profile",""))
    if speaking_profile.is_empty():
        speaking_profile = str(item["profile"])
    var reaction_expression: String = "preocupado" if last_grade == 0 else "alegre"
    game()._show_character(str(last.get("speaker",item["client"])),last_reaction,speaking_profile,response,reaction_expression)

func advance_dialogue() -> void:
    if not awaiting_reaction:
        return
    awaiting_reaction = false
    if last_grade > 0:
        dialogue_step += 1
    last_grade = -1
    last_reaction = ""
    game()._save_game()
    show_case()

func retry_dialogue() -> void:
    if not awaiting_reaction or last_grade != 0:
        return
    awaiting_reaction = false
    last_grade = -1
    last_reaction = ""
    game()._save_game()
    show_case()

func _audit() -> void:
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty():
        return
    var total_steps: int = DIALOGUES.beat_keys(case_index).size()
    if dialogue_step < total_steps or dialogue_grades.size() < total_steps:
        _show_beat()
        return
    var achieved: int = 0
    for grade in dialogue_grades:
        achieved += int(grade)
    if achieved < DIALOGUES.required_score(case_index):
        game()._show("Revisao do atendimento",
            "Voce ouviu o cliente, mas algumas partes ficaram incompletas. O trabalho profissional exige juntar clareza, procedimento e respeito.\n\nReleia as pistas e retome a conversa; nenhuma contratacao sera executada precipitadamente.",
            [{"text":"Revisar trechos pendentes","action":"case_review"},{"text":"Consultar a referencia","action":"legal_"+str(item["lesson"])},{"text":"Voltar depois","action":"close"}])
        return
    # A ultima decisao responsavel registra o caso, sem confirmacao duplicada.
    finish_case()

func review_dialogue() -> void:
    var first_partial: int = -1
    for idx in range(dialogue_grades.size()):
        if int(dialogue_grades[idx]) < 2:
            first_partial = idx
            break
    dialogue_step = maxi(0,first_partial)
    dialogue_grades.resize(dialogue_step)
    awaiting_reaction = false
    last_grade = -1
    last_reaction = ""
    game()._save_game()
    show_case()

func _reset_dialogue() -> void:
    coffin_selection.clear()
    dialogue_step = 0
    dialogue_grades.clear()
    awaiting_reaction = false
    last_grade = -1
    last_reaction = ""
    humor_used = false
    repairs = 0

func stock_menu() -> void:
    game()._show("Gervasio Caixote - Emporio","Estoque: %d caixões, %d urnas cinerárias. Valores fictícios de suprimentos. Comprar exige conferir procedência, condições e nota fiscal.\n\n%s" % [int(inventory["caixao"]),int(inventory["urna"]),game().practice_note("stock")],
        [{"text":"Estoque dos Mortais — organizar depósito","action":"activity_start_stock"},{"text":"Comprar caixões por modelo","action":"coffin_shop"},{"text":"Folhear revista de compras","action":"magazine_shop"},{"text":"Comprar 2 urnas: R$ 160","action":"stock_urna"},{"text":"Revista de urnas / Violeta","action":"violeta_menu"},{"text":"Voltar","action":"close"}])

func purchase(kind: String) -> void:
    if not inside() or room != "fornecedor" or not inventory.has(kind):
        return
    if kind == "caixao":
        coffin_shop()
        return
    var cost: int = 160
    if game().money < cost:
        game()._show("Saldo insuficiente","Baltazar recomenda planejar as compras antes de autorizar despesas.",[{"text":"Voltar","action":"close"}])
        return
    sync_urn_stock()
    game().money -= cost
    urn_stock[URNS.DEFAULT] = int(urn_stock.get(URNS.DEFAULT,0))+2
    inventory[kind] = int(inventory[kind])+2
    game()._save_game()
    stock_menu()

func sync_urn_stock() -> void:
    urn_stock = URNS.normalize(urn_stock,int(inventory.get("urna",0)))

## Para casos antigos sem escolha de modelo, consumir explicitamente a primeira
## unidade disponível do catálogo; futuras ordens escolhem o SKU aprovado.
func take_urn(id: String) -> bool:
    sync_urn_stock()
    if URNS.item(id).is_empty() or int(urn_stock.get(id,0))<=0:
        return false
    urn_stock[id] = int(urn_stock[id])-1
    inventory["urna"] = int(inventory["urna"])-1
    return true

func take_legacy_urn() -> bool:
    sync_urn_stock()
    for model in URNS.URNS:
        if take_urn(str(model["id"])):
            return true
    return false

func urn_collection(first: int) -> void:
    if room!="fornecedor" or first not in [0,6]: return
    var stock:=URNS.normalize(urn_stock,int(inventory.get("urna",0)))
    var lines: Array[String]=[]
    for i in range(first,first+6):
        var item: Dictionary=URNS.URNS[i]
        var count:=int(stock.get(item["id"],0))
        lines.append("%s — %d em estoque • R$ %d"%[item["name"],count,item["price"]])
    var opts: Array=[{"text":"Consultar a coleção","action":"urn_collection_browse_"+str(first)},{"text":"Comprar para estoque","action":"urn_collection_shop_"+str(first)}]
    if str(cremation_referral.get("status",""))=="referred":
        opts.append({"text":"Apresentar à família de Celeste","action":"urn_collection_offer_"+str(first)})
    opts.append({"text":"Voltar","action":"close"})
    var title:="Sra. Violeta" if case_index>=3 else "Gervásio Caixote"
    game()._show(title+" | Coleção "+("I" if first==0 else "II"),"A exposição é uma amostra. Valores fictícios de venda; disponibilidade real do estoque:\n"+ "\n".join(lines),opts)

func open_urn_magazine(mode: String = "browse", first: int = -1) -> void:
    if room!="fornecedor":
        return
    if mode=="offer" and str(cremation_referral.get("status",""))!="referred":
        return
    sync_urn_stock()
    var title := "Violeta • Catálogo de urnas" if case_index>=3 else "Gervásio • Catálogo de urnas"
    if mode=="offer":
        title = "Família de Celeste • Limite para urna R$ %d" % URNS.FAMILY_BUDGET
    elif mode=="shop":
        title = "Empório • Caixa R$ %d" % int(game().money)
    var page := first if first>=0 else (0 if mode=="browse" else 2)
    game().open_magazine(MAGAZINE.urn_pages(urn_stock,mode,int(game().money)),title,mode,page)

func buy_urn(id: String) -> void:
    if room!="fornecedor" or URNS.item(id).is_empty():
        return
    var price := URNS.cost(id)
    if game().money<price:
        game()._show("Saldo insuficiente","Gervásio: Até as urnas precisam de um orçamento!",[{"text":"Voltar à revista","action":"urn_shop"}])
        return
    sync_urn_stock()
    game().money -= price
    urn_stock[id] = int(urn_stock[id])+1
    inventory["urna"] = int(inventory["urna"])+1
    game()._save_game()
    game()._refresh_ui()
    open_urn_magazine("shop",URNS.page_index(id))

func referral_menu() -> void:
    if room!="funeraria":
        return
    if case_index<3:
        game()._show("Madame Amália Umbra","A Violeta ainda está conhecendo o Empório. Termine o atendimento dela no caso 03; depois teremos uma nova consulta sobre cremação.",[{"text":"Fechar","action":"close"}])
        return
    var status := str(cremation_referral.get("status",""))
    if status=="waiting":
        game()._show("Isadora | Família de Celeste",CREMATION.MEMORY+"\n\nTrouxe a pasta CE-027 para a conferência. Entendemos a proposta da urna "+str(cremation_referral.get("name",""))+" (R$ %d), o serviço fictício separado de R$ %d e que a autorização precisa ser verificada por Baltazar. Escolhemos seguir, sem serviços adicionais." % [int(cremation_referral.get("price",0)),CREMATION.SERVICE_PRICE],[{"text":"Registrar concordância e receber pasta","action":"cremation_packet"},{"text":"Aguardar mais um pouco","action":"close"}])
        return
    if status=="ready_delivery":
        game()._show("Isadora | Família de Celeste","É a lembrança da mamãe. A etiqueta CE-027 confere e a urna é "+str(cremation_referral.get("name",""))+". Vou colocar uma lanterna de papel ao lado dela; a casa vai continuar recebendo luz.\n\nTotal fictício combinado: R$ %d (serviço e urna). Confirme a entrega e registre o atendimento uma única vez." % (CREMATION.SERVICE_PRICE+int(cremation_referral.get("price",0))),[{"text":"Entregar a lembrança e registrar","action":"cremation_deliver"},{"text":"Conferir depois","action":"close"}])
        return
    if not cremation_referral.is_empty():
        game()._show("Madame Amália Umbra",referral_hint(),[{"text":"Fechar","action":"close"}])
        return
    game()._show("Família de Celeste",CREMATION.MEMORY+"\n\nCeleste conversava conosco sobre a vontade de ser cremada. Queremos conhecer as opções, sem contratar nada antes de conferir os documentos.",[{"text":"Família escolhe conhecer a cremação","action":"cremation_refer"},{"text":"Respeitar o tempo da família","action":"close"}])

func referral_hint() -> String:
    return CREMATION.hint(str(cremation_referral.get("status","")))

func refer_cremation() -> void:
    if room!="funeraria" or case_index<3 or not cremation_referral.is_empty():
        return
    cremation_referral = {"id":CREMATION.ID,"customer":CREMATION.FAMILY,"status":"referred"}
    game()._save_game()
    game()._show("Madame Amália Umbra","Encaminhei a família ao Empório. A Violeta conhece urnas como Baltazar conhece planilhas: com entusiasmo preocupante. A escolha não autoriza a cremação.",[{"text":"Ir ao Empório","action":"leave_room"},{"text":"Depois","action":"close"}])

func violet_menu() -> void:
    if room!="fornecedor":
        return
    var title := "Sra. Violeta" if case_index>=3 else "Gervásio Caixote"
    var words := "Voltei ao Empório depois do meu atendimento. Agora ajudo a escolher urnas! Uma abóbora pode guardar memórias, mas nunca substituir documentos." if case_index>=3 else "Violeta ainda é nossa cliente. Por enquanto eu apresento a coleção."
    var opts: Array = [{"text":"Folhear revista de urnas","action":"urn_browse"},{"text":"Comprar urnas por modelo","action":"urn_shop"}]
    if str(cremation_referral.get("status",""))=="referred":
        opts.push_front({"text":"Atender família de Celeste","action":"urn_offer"})
    elif str(cremation_referral.get("status",""))=="quoted":
        opts.push_front({"text":"Rever proposta da família","action":"urn_revise"})
    opts.append({"text":"Fechar","action":"close"})
    game()._show(title,words,opts)

func select_urn(id: String) -> void:
    if room!="fornecedor" or str(cremation_referral.get("status",""))!="referred":
        return
    sync_urn_stock()
    if not URNS.can_offer(id,urn_stock):
        open_urn_magazine("offer")
        return
    var model := URNS.item(id)
    game()._show("Família de Celeste","Gostamos da urna "+str(model["name"])+". O valor de R$ %d cabe no nosso orçamento. Entendemos que esta proposta não é autorização de cremação." % int(model["price"]),[{"text":"Confirmar proposta de urna","action":"urn_confirm_"+id},{"text":"Rever modelos","action":"urn_offer"},{"text":"Depois","action":"close"}])

func confirm_urn(id: String) -> void:
    if room!="fornecedor" or str(cremation_referral.get("status",""))!="referred":
        return
    sync_urn_stock()
    if not URNS.can_offer(id,urn_stock):
        open_urn_magazine("offer")
        return
    var model := URNS.item(id)
    cremation_referral["urn"] = id
    cremation_referral["name"] = model["name"]
    cremation_referral["price"] = model["price"]
    cremation_referral["status"] = "quoted"
    cremation_referral["packet_step"] = 0
    cremation_referral["record_step"] = 0
    cremation_referral["record_mistakes"] = 0
    game()._save_game()
    game()._show("Sra. Violeta","Proposta anotada, sem cobrança nem reserva definitiva. Leve-a ao Baltazar; a urna será separada quando o serviço autorizado estiver pronto para execução.",[{"text":"Ir ao escritório","action":"leave_room"},{"text":"Depois","action":"close"}])

func cremation_office() -> void:
    if room!="office":
        return
    var status := str(cremation_referral.get("status",""))
    if status=="packet_ready":
        cremation_packet_step()
        return
    if status!="quoted":
        game()._show("Baltazar | Cremação",referral_hint(),[{"text":"Fechar","action":"close"}])
        return
    sync_urn_stock()
    if not URNS.can_offer(str(cremation_referral.get("urn","")),urn_stock):
        cremation_referral["status"] = "referred"
        game()._save_game()
        game()._show("Baltazar | Cremação","O estoque mudou. Volte à Violeta para revisar a proposta.",[{"text":"Fechar","action":"close"}])
        return
    game()._show("Baltazar | Cremação","Urna "+str(cremation_referral["name"])+" | R$ %d. Isso é proposta, não licença! Vamos encaminhar o pedido para a triagem de documentos, sem declarar autorização que ainda não existe." % int(cremation_referral["price"]),[{"text":"Registrar encaminhamento para triagem","action":"cremation_review"},{"text":"Depois","action":"close"}])

func cremation_packet_step() -> void:
    if room!="office" or str(cremation_referral.get("status",""))!="packet_ready":
        return
    var step := clampi(int(cremation_referral.get("packet_step",0)),0,CREMATION.PACKET.size())
    if step>=CREMATION.PACKET.size():
        game()._show("Baltazar | Pasta CE-027","Os três registros ficcionais foram conferidos. Não confunda esta simulação com requisitos legais reais. A ordem pode seguir para Cinério.",[{"text":"Liberar ordem autorizada","action":"cremation_authorize"},{"text":"Depois","action":"close"}])
        return
    var item: Dictionary = CREMATION.PACKET[step]
    var opts: Array = []
    for i in item["options"].size():
        opts.append({"text":item["options"][i],"action":"cremation_pick_"+str(i)})
    opts.append({"text":"Guardar e voltar","action":"close"})
    game()._show("Baltazar | "+str(item["title"]),"%d/3 registros conferidos.\n\n%s" % [step,item["clue"]],opts)

func cremation_pick(index: int) -> void:
    if room!="office" or str(cremation_referral.get("status",""))!="packet_ready":
        return
    var step := int(cremation_referral.get("packet_step",0))
    if step<0 or step>=CREMATION.PACKET.size():
        return
    if index!=int(CREMATION.PACKET[step]["correct"]):
        game()._show("Baltazar | Registro divergente","Não podemos avançar com uma pasta que não confere. Leia a pista e tente outra vez. Nenhum serviço foi liberado.",[{"text":"Rever registro","action":"cremation_packet_resume"},{"text":"Depois","action":"close"}])
        return
    cremation_referral["packet_step"]=step+1
    game()._save_game()
    cremation_packet_step()

func cremation_triage() -> void:
    if room!="crematorio":
        return
    var status := str(cremation_referral.get("status",""))
    if status=="reviewed":
        game()._show("Seu Cinério Brasa","Recebi a proposta da família de Celeste. Antes de qualquer serviço, precisamos da documentação e da autorização aplicáveis. Minha fornalha tem paciência; a lei não aceita atalhos.",[{"text":"Registrar pedido e aguardar documentos","action":"cremation_wait"},{"text":"Consultar referência","action":"legal_cremacao"},{"text":"Depois","action":"close"}])
    elif status=="authorized":
        game()._show("Seu Cinério Brasa","A pasta CE-027 foi conferida no escritório. Vamos separar a urna aprovada, confirmar a identificação e concluir o livro de registros fictício. Nenhum procedimento técnico real é representado.",[{"text":"Separar a urna e iniciar registros","action":"cremation_reserve"},{"text":"Depois","action":"close"}])
    elif status=="reserved":
        game()._show("Seu Cinério Brasa","A urna está separada. Confira os registros de Celeste; nenhum outro atendimento pode usar essa unidade.",[{"text":"Retomar livro de rastreabilidade","action":"cremation_records"},{"text":"Depois","action":"close"}])
    else:
        game()._show("Seu Cinério Brasa",referral_hint(),[{"text":"Fechar","action":"close"}])

func cremation_reserve() -> void:
    if room!="crematorio" or str(cremation_referral.get("status",""))!="authorized":
        return
    var id := str(cremation_referral.get("urn",""))
    sync_urn_stock()
    if not URNS.can_offer(id,urn_stock) or not take_urn(id):
        cremation_referral["status"]="referred"
        game()._save_game()
        game()._show("Seu Cinério Brasa","A unidade oferecida não está mais disponível. Volte à Violeta para rever a proposta com a família. Nenhum valor foi cobrado.",[{"text":"Voltar","action":"close"}])
        return
    cremation_referral["status"]="reserved"
    cremation_referral["urn_reserved"]=true
    cremation_referral["record_step"]=0
    cremation_referral["record_mistakes"]=0
    game()._save_game()
    game()._start_cremation_records()

func cremation_record_progress(step: int, mistakes: int) -> void:
    if str(cremation_referral.get("status",""))!="reserved" or not bool(cremation_referral.get("urn_reserved",false)):
        return
    cremation_referral["record_step"]=clampi(step,0,CREMATION.RECORDS.size())
    cremation_referral["record_mistakes"]=maxi(0,mistakes)
    game()._save_game()

func cremation_operation_finished(success: bool, quality: int) -> void:
    if str(cremation_referral.get("status",""))!="reserved" or not bool(cremation_referral.get("urn_reserved",false)):
        game()._close()
        return
    if success and int(cremation_referral.get("record_step",0))==CREMATION.RECORDS.size():
        cremation_referral["status"]="ready_delivery"
        cremation_referral["quality"]=quality
        game()._save_game()
        game()._show("Seu Cinério Brasa","Registros completos. A lembrança está pronta para a entrega à Isadora na Umbra. Qualidade: %d%%. Nada foi cobrado antes do fechamento." % quality,[{"text":"Ver Caderno de Ofícios","action":"practice_caderno"},{"text":"Voltar ao expediente","action":"close"}])
    else:
        game()._save_game()
        game()._show("Seu Cinério Brasa","Progresso guardado. A urna permanece vinculada à ordem CE-027; retome comigo quando quiser.",[{"text":"Voltar","action":"close"}])

func cremation_deliver() -> void:
    if room!="funeraria" or str(cremation_referral.get("status",""))!="ready_delivery" or not bool(cremation_referral.get("urn_reserved",false)):
        return
    var sale := maxi(0,int(cremation_referral.get("price",0)))
    var net := CREMATION.SERVICE_PRICE-CREMATION.DIRECT_COST+sale
    cremation_referral["status"]="completed"
    cremation_referral["urn_reserved"]=false
    game().money+=net
    game().reputation=mini(100,game().reputation+3)
    game().compliance=mini(100,game().compliance+2)
    game()._save_game()
    game()._show("Isadora | Lembranças de Celeste","Obrigada por respeitar nossa escolha e preservar a história dela.\n\nRegistros concluídos. Serviço R$ %d + urna R$ %d − custo direto R$ %d = R$ %d no caixa (valores fictícios, custo de compra da urna registrado anteriormente)." % [CREMATION.SERVICE_PRICE,sale,CREMATION.DIRECT_COST,net],[{"text":"Encerrar atendimento","action":"close"}])

func sync_coffin_stock() -> void:
    coffin_stock = COFFINS.normalize(coffin_stock,int(inventory.get("caixao",0)))

func take_coffin(model: String) -> bool:
    sync_coffin_stock()
    if int(coffin_stock.get(model,0)) <= 0:
        return false
    coffin_stock[model] = int(coffin_stock[model])-1
    inventory["caixao"] = int(inventory["caixao"])-1
    return true

func coffin_shop() -> void:
    if room != "fornecedor":
        return
    sync_coffin_stock()
    var opts: Array = []
    for id in COFFINS.MODELS:
        var model: Dictionary = COFFINS.MODELS[id]
        opts.append({"text":"%s | custo R$ %d | estoque %d" % [model["name"],model["cost"],coffin_stock[id]],"action":"coffin_buy_"+str(id)})
    opts.append({"text":"Voltar","action":"coffin_shop_back"})
    game()._show("Gervásio Caixote | Catálogo de compra","Caixa da empresa: R$ %d. Gervásio: Não compre pelo brilho das alças, chefe! Pense nas encomendas. Compra unitária com nota e procedência conferidas (simulação). Valores fictícios." % game().money,opts)

func buy_coffin(model: String) -> void:
    if room != "fornecedor" or not COFFINS.MODELS.has(model):
        return
    var cost: int = int(COFFINS.MODELS[model]["cost"])
    if game().money < cost:
        game()._show("Saldo insuficiente","Baltazar: Até minha paciência é limitada. Confira o caixa antes de comprar.",[{"text":"Voltar ao catálogo","action":"coffin_shop"}])
        return
    sync_coffin_stock()
    game().money -= cost
    coffin_stock[model] = int(coffin_stock[model])+1
    inventory["caixao"] = int(inventory["caixao"])+1
    game()._save_game()
    game()._refresh_ui()
    coffin_shop()

func magazine_table_menu() -> void:
    if not CATALOG.magazine_table(room).has_area():
        return
    game()._show("Mesa de revistas","Exemplares de consulta livre. Folheie os catálogos quando quiser; nenhuma compra, contratação ou missão será iniciada.",[
        {"text":"A Eternidade em Detalhes — caixões","action":"magazine_read_coffins"},
        {"text":"Memórias que Permanecem — urnas","action":"magazine_read_urns"},
        {"text":"Voltar","action":"close"}
    ])

func read_magazine(urns: bool) -> void:
    if not CATALOG.magazine_table(room).has_area():
        return
    # Consultar exemplares nao muda nem mesmo os mapas de estoque.
    if urns:
        var stock: Dictionary = URNS.normalize(urn_stock,int(inventory.get("urna",0)))
        game().open_magazine(MAGAZINE.urn_pages(stock),"Mesa de revistas • Leitura livre","browse")
    else:
        var stock: Dictionary = COFFINS.normalize(coffin_stock,int(inventory.get("caixao",0)))
        game().open_magazine(MAGAZINE.pages(stock),"Mesa de revistas • Leitura livre","browse")

func coffin_view() -> void:
    if room != "funeraria":
        return
    sync_coffin_stock()
    game().open_magazine(MAGAZINE.pages(coffin_stock),"Madame Amália • Consulte modelos e serviços", "browse")

func coffin_text_view() -> void:
    if room != "funeraria":
        return
    sync_coffin_stock()
    var lines: Array[String] = []
    for id in COFFINS.MODELS:
        var model: Dictionary = COFFINS.MODELS[id]
        lines.append("%s — %s | R$ %d | estoque %d" % [model["name"],model["description"],model["price"],coffin_stock[id]])
    game()._show("Madame Amália Umbra | Catálogo","Preços fictícios de venda. Madame Amália: Uma despedida não é concurso de luxo. A escolha é da família; nenhum modelo mais caro garante atendimento melhor.\n\n"+"\n".join(lines),[{"text":"Fechar","action":"close"}])

func coffin_case_ready() -> bool:
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty() or not pending_burial_id.is_empty() or not int(item["id"]) in BURIAL_CASES or room != str(item["room"]):
        return false
    var steps: int = DIALOGUES.beat_keys(case_index).size()
    if dialogue_step < steps or dialogue_grades.size() < steps or awaiting_reaction:
        return false
    var score := 0
    for grade in dialogue_grades:
        score += int(grade)
    return score >= DIALOGUES.required_score(case_index)

func coffin_case_menu() -> void:
    if not coffin_case_ready():
        return
    sync_coffin_stock()
    var item: Dictionary = CASES.active(case_index)
    var case_id := int(item["id"])
    var opts: Array = []
    var available: Array[String] = []
    for id in COFFINS.MODELS:
        var model: Dictionary = COFFINS.MODELS[id]
        if COFFINS.permitted(case_id,str(id)):
            if int(coffin_stock[id])>0:
                opts.append({"text":"Apresentar %s — R$ %d" % [model["name"],model["price"]],"action":"coffin_select_"+str(id)})
            else:
                available.append(str(model["name"])+" (sem estoque)")
    opts.append({"text":"Ouvir a história da família","action":"coffin_memory"})
    opts.append({"text":"Voltar depois / repor no Empório","action":"close"})
    var note := "\nSem estoque: "+", ".join(available) if not available.is_empty() else ""
    var memory: Dictionary = FUNERAL_LORE.story("case_%d" % case_id)
    opts.push_front({"text":"Abrir revista ilustrada","action":"magazine_offer"})
    game()._show_character(str(item["client"]),str(memory.get("family","Vamos comparar os modelos."))+"\n\nLimite fictício para o caixão: R$ %d. Apresente opções disponíveis e adequadas. A família confirma a escolha." % COFFINS.budget(case_id)+note,str(item["profile"]),opts,"sereno")

func coffin_memory() -> void:
    if not coffin_case_ready():
        return
    var item: Dictionary = CASES.active(case_index)
    var memory: Dictionary = FUNERAL_LORE.story("case_%d" % int(item["id"]))
    game()._show_character(str(item["client"]),str(memory.get("memory",""))+"\n\n"+str(memory.get("family","")),str(item["profile"]),[{"text":"Apresentar os modelos","action":"coffin_case_menu"},{"text":"Conversar depois","action":"close"}])

func coffin_advice() -> void:
    if room!="funeraria":
        return
    game()._show_character("Madame Amália Umbra","Pergunte sobre as lembranças da família, confira o orçamento e a disponibilidade. Um acabamento simples pode ser exatamente o que desejam. Se quiser mudar o modelo, volte à proposta antes de autorizar.","diretora",[{"text":"Consultar catálogo","action":"coffin_view"},{"text":"Fechar","action":"close"}],"alegre")

func coffin_ledger() -> void:
    if room!="office":
        return
    var lines: Array[String] = []
    for order in game().burial_queue.orders:
        var quote: Dictionary = order.get("coffin",COFFINS.legacy_snapshot())
        var label := "Incluído no atendimento anterior" if bool(quote.get("legacy",true)) else "R$ %d | custo de referência R$ %d" % [int(quote.get("price",0)),int(quote.get("cost",0))]
        var status := "Concluído" if bool(order.get("finished",false)) else "Agendado"
        lines.append("%s | %s | %s | %s" % [order["plot"],quote.get("name","Serenidade"),label,status])
    var body := "Chefe, eu sou transparente, mas a receita não pode ser invisível! Aqui estão os modelos autorizados e seus valores. Nenhuma nova cobrança é feita nesta consulta."
    body += "\n\n"+("Nenhuma ordem registrada." if lines.is_empty() else "\n".join(lines))
    game()._show("Baltazar | Livro dos caixões",body,[{"text":"Fechar","action":"close"}])

func select_coffin(model: String) -> void:
    if not coffin_case_ready():
        return
    var item: Dictionary = CASES.active(case_index)
    var case_id := int(item["id"])
    sync_coffin_stock()
    if not COFFINS.permitted(case_id,model) or int(coffin_stock.get(model,0))<=0:
        coffin_case_menu()
        return
    coffin_selection = {"case_id":case_id,"model":model}
    game()._save_game()
    finish_case()

func finish_case() -> void:
    if not pending_burial_id.is_empty():
        show_case()
        return
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty():
        show_board()
        return
    # Completion requires the whole conversation, not a single 'correct' button.
    var steps: int = DIALOGUES.beat_keys(case_index).size()
    if dialogue_step < steps or dialogue_grades.size() < steps or awaiting_reaction:
        show_case()
        return
    var total_grade: int = 0
    for grade in dialogue_grades:
        total_grade += int(grade)
    if total_grade < DIALOGUES.required_score(case_index):
        _audit()
        return
    if not inside() or room != str(item["room"]):
        game()._show("Local incorreto","Encontre a pessoa na sala indicada pelo livro de casos.",[{"text":"Voltar","action":"close"}])
        return
    var burial_required := int(item["id"]) in BURIAL_CASES
    var chosen_plot := ""
    if burial_required:
        chosen_plot = game().burial_queue.next_available_plot(FIELD.north_plots(), ["B-13"])
        if chosen_plot.is_empty():
            game()._show("Sem jazigos livres","Nao ha vaga para este atendimento.",[{"text":"Voltar","action":"close"}])
            return
    var needed: String = str(item["stock"])
    sync_coffin_stock()
    if not needed.is_empty():
        if int(inventory.get(needed,0)) <= 0:
            game()._show("Estoque insuficiente","Precisamos de um(a) "+needed+". Va ao Emporio e compre suprimentos antes de concluir.",[{"text":"Entendi","action":"close"}])
            return
    if burial_required:
        var model := str(coffin_selection.get("model",""))
        if int(coffin_selection.get("case_id",-1))!=int(item["id"]) or not COFFINS.permitted(int(item["id"]),model) or int(coffin_stock.get(model,0))<=0:
            coffin_case_menu()
            return
        var quote: Dictionary = COFFINS.snapshot(model)
        game()._show("Ordem de sepultamento", str(item["client"])+": "+FUNERAL_LORE.response(int(item["id"]),model)+"\n\nJazigo "+chosen_plot+". Modelo apresentado: %s, R$ %d. Confirme a concordância da família, a documentação e a autorização fictícias. O preço será registrado uma única vez após a conclusão." % [quote["name"],quote["price"]],[{"text":"Família confirma / autorizar","action":"case_authorize_burial"},{"text":"Rever modelo","action":"coffin_case_menu"},{"text":"Depois","action":"close"}])
        return
    if needed=="caixao":
        for model in COFFINS.MODELS:
            if take_coffin(str(model)):
                break
    elif needed=="urna":
        if not take_legacy_urn():
            game()._show("Estoque insuficiente","Reponha as urnas no Empório antes de concluir.",[{"text":"Voltar","action":"close"}])
            return
    game().money += int(item["reward"])
    game().reputation = mini(100,game().reputation+3)
    game().compliance = mini(100,game().compliance+2)
    case_index += 1
    _reset_dialogue()
    game()._save_game()
    update_client()
    game()._show("Atendimento concluido",str(item["client"])+" recebeu orientacao responsavel.\nCaixa ficticio: +R$ %d  |  Reputacao +3  |  Conformidade +2.\n\nFonte: %s" % [int(item["reward"]),str(LEGAL.ITEMS[str(item["lesson"])]["source"])],
        [{"text":"Voltar ao jogo","action":"close"},{"text":"Estudar este assunto","action":"legal_"+str(item["lesson"])}])
    game()._refresh_ui()

func authorize_burial() -> void:
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty() or not pending_burial_id.is_empty() or not int(item["id"]) in BURIAL_CASES or not inside() or room!=str(item["room"]):
        return
    var steps: int = DIALOGUES.beat_keys(case_index).size()
    var score := 0
    for grade in dialogue_grades:
        score += int(grade)
    if dialogue_step<steps or dialogue_grades.size()<steps or awaiting_reaction or score<DIALOGUES.required_score(case_index):
        return
    sync_coffin_stock()
    var model := str(coffin_selection.get("model",""))
    if int(coffin_selection.get("case_id",-1))!=int(item["id"]) or not COFFINS.permitted(int(item["id"]),model) or int(coffin_stock.get(model,0))<=0:
        coffin_case_menu()
        return
    var quote: Dictionary = COFFINS.snapshot(model)
    var id: String = game().burial_queue.next_available_plot(FIELD.north_plots(), ["B-13"])
    if id.is_empty():
        game()._show("Sem jazigos livres","Não há vaga para este atendimento.",[{"text":"Voltar","action":"close"}])
        return
    var key := "case_%d" % int(item["id"])
    if game().burial_queue.enqueue(key,str(item["client"]),id,int(game().day),true,true,quote):
        take_coffin(model)
        coffin_selection.clear()
        pending_burial_id = key
        game()._save_game()
        game()._show("Servico agendado","Jazigo "+id+" reservado. "+str(quote["name"])+" separado para a cerimônia. Amália registra a escolha, Gervásio fornece o modelo, Baltazar confere a ordem e Anselmo aguarda na capela. A recompensa será liberada somente após o velório e sepultamento. Visite a capela ao norte.",[{"text":"Ir ao cemitério","action":"leave_room"}])

func complete_burial(service_id: String) -> bool:
    if pending_burial_id.is_empty() or service_id!=pending_burial_id or not game().burial_queue.is_done(service_id):
        return false
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty():
        return false
    var sale := 0
    for order in game().burial_queue.orders:
        if str(order["id"])==service_id:
            var quote: Dictionary = order.get("coffin",COFFINS.legacy_snapshot())
            sale = maxi(0,int(quote.get("price",0)))
            break
    game().money += int(item["reward"])+sale
    game().reputation = mini(100,game().reputation+3)
    game().compliance = mini(100,game().compliance+2)
    pending_burial_id = ""
    case_index += 1
    _reset_dialogue()
    update_client()
    return true

func reject_case() -> void:
    # Legacy API removed: clients are resolved through multi-step conversations.
    show_case()

func handle_choice(action: String) -> bool:
    if ticket_choice(action) or open_day_choice(action):
        return true
    if action.begins_with("cremation_pick_"):
        var choice := action.trim_prefix("cremation_pick_")
        if choice.is_valid_int():
            cremation_pick(int(choice))
        return true
    if action.begins_with("urn_collection_"):
        var parts:=action.trim_prefix("urn_collection_").split("_")
        if room=="fornecedor" and parts.size()==2 and parts[0] in ["browse","shop","offer"] and parts[1] in ["0","6"]:
            open_urn_magazine(parts[0],int(parts[1])+2)
        return true
    if action.begins_with("urn_buy_"):
        buy_urn(action.trim_prefix("urn_buy_"))
        return true
    if action.begins_with("urn_select_"):
        select_urn(action.trim_prefix("urn_select_"))
        return true
    if action.begins_with("urn_confirm_"):
        confirm_urn(action.trim_prefix("urn_confirm_"))
        return true
    match action:
        "magazine_read_coffins":
            read_magazine(false)
            return true
        "magazine_read_urns":
            read_magazine(true)
            return true
        "violeta_menu":
            violet_menu()
            return true
        "urn_showcase_browse":
            if room=="crematorio":
                var stock := URNS.normalize(urn_stock,int(inventory.get("urna",0)))
                game().open_magazine(MAGAZINE.urn_pages(stock),"Cinzas & Cia • Consulta livre","browse",2)
            return true
        "urn_browse":
            open_urn_magazine()
            return true
        "urn_shop":
            open_urn_magazine("shop")
            return true
        "urn_offer":
            open_urn_magazine("offer")
            return true
        "urn_revise":
            if room=="fornecedor" and str(cremation_referral.get("status",""))=="quoted":
                cremation_referral["status"]="referred"
                game()._save_game()
                open_urn_magazine("offer")
            return true
        "cremation_referral_menu":
            referral_menu()
            return true
        "cremation_refer":
            refer_cremation()
            return true
        "cremation_office":
            cremation_office()
            return true
        "cremation_review":
            if room=="office" and str(cremation_referral.get("status",""))=="quoted":
                cremation_referral["status"]="reviewed"
                game()._save_game()
                game()._show("Baltazar","Encaminhamento registrado. Cinério fará a triagem; nenhuma autorização foi emitida.",[{"text":"Ir ao crematório","action":"leave_room"}])
            return true
        "cremation_triage":
            cremation_triage()
            return true
        "cremation_wait":
            if room=="crematorio" and str(cremation_referral.get("status",""))=="reviewed":
                cremation_referral["status"]="waiting"
                game()._save_game()
                game()._show("Seu Cinério Brasa","Pedido registrado. Aguarde a pasta ficcional apresentada pela família na Umbra; não podemos avançar sem a conferência. Nenhum valor foi cobrado.",[{"text":"Voltar ao expediente","action":"close"}])
            return true
        "cremation_packet":
            if room=="funeraria" and str(cremation_referral.get("status",""))=="waiting":
                cremation_referral["status"]="packet_ready"
                cremation_referral["packet_step"]=0
                game()._save_game()
                game()._show("Madame Amália Umbra","A família confirmou a proposta e trouxe os registros fictícios. Leve a pasta CE-027 a Baltazar. Ainda não houve cobrança.",[{"text":"Ir ao escritório","action":"leave_room"}])
            return true
        "cremation_packet_resume":
            cremation_packet_step()
            return true
        "cremation_authorize":
            if room=="office" and str(cremation_referral.get("status",""))=="packet_ready" and int(cremation_referral.get("packet_step",0))==CREMATION.PACKET.size():
                cremation_referral["status"]="authorized"
                game()._save_game()
                game()._show("Baltazar | Ordem CE-027","Ordem fictícia autorizada. Cinério pode separar o modelo aprovado e fazer a conferência de rastreabilidade.",[{"text":"Ir ao crematório","action":"leave_room"}])
            return true
        "cremation_reserve":
            cremation_reserve()
            return true
        "cremation_records":
            if room=="crematorio" and str(cremation_referral.get("status",""))=="reserved":
                game()._start_cremation_records()
            return true
        "cremation_deliver":
            cremation_deliver()
            return true
    if action.begins_with("coffin_buy_"):
        buy_coffin(action.trim_prefix("coffin_buy_"))
        return true
    if action.begins_with("coffin_select_"):
        select_coffin(action.trim_prefix("coffin_select_"))
        return true
    match action:
        "magazine_amalia":
            if room=="funeraria":
                sync_coffin_stock()
                game().open_magazine(MAGAZINE.pages(coffin_stock),"Madame Amália • Atendimento com respeito","browse",1)
            return true
        "magazine_offer":
            if coffin_case_ready():
                sync_coffin_stock()
                var item: Dictionary = CASES.active(case_index)
                var id := int(item["id"])
                game().open_magazine(MAGAZINE.pages(coffin_stock,id,"offer"),str(item["client"])+" • Limite R$ %d" % COFFINS.budget(id),"offer",2)
            return true
        "magazine_shop":
            if room=="fornecedor":
                sync_coffin_stock()
                game().open_magazine(MAGAZINE.pages(coffin_stock,0,"shop",int(game().money)),"Gervásio • Caixa R$ %d" % int(game().money),"shop",2)
            return true
        "coffin_shop":
            coffin_shop()
            return true
        "coffin_shop_back":
            if room=="fornecedor":
                stock_menu()
            return true
        "coffin_view":
            coffin_view()
            return true
        "coffin_case_menu":
            coffin_case_menu()
            return true
        "coffin_memory":
            coffin_memory()
            return true
        "coffin_advice":
            coffin_advice()
            return true
        "coffin_ledger":
            coffin_ledger()
            return true
    if action=="chapel_guide" and room=="chapel":
        game()._show("Anselmo Velario","Confira flores, luz, musica, cadeiras e homenagem. Depois receba a familia, respeite a despedida e encerre a cerimonia junto ao caixao.",[{"text":"Entendi","action":"close"}])
        return true
    if action.begins_with("wake_"):
        return wake_choice(action)
    if action.begins_with("case_pick_"):
        var number: String = action.trim_prefix("case_pick_")
        if number.is_valid_int():
            choose_dialogue_option(int(number))
        return true
    if action.begins_with("enter_"):
        enter(action.trim_prefix("enter_"))
        return true
    if action.begins_with("outside_"):
        skip_entry=true
        game()._interact(action.trim_prefix("outside_"))
        skip_entry=false
        return true
    match action:
        "leave_room":
            leave()
            return true
        "case_board":
            show_board()
            return true
        "case_advance":
            advance_dialogue()
            return true
        "case_retry":
            retry_dialogue()
            return true
        "case_review":
            review_dialogue()
            return true
        "case_authorize_burial":
            authorize_burial()
            return true
        "case_finalize":
            finish_case()
            return true
        "stock_caixao":
            purchase("caixao")
            return true
        "stock_urna":
            purchase("urna")
            return true
    return false

func objective() -> String:
    if not pending_burial_id.is_empty():
        return "Atendimento em andamento: velorio na capela, depois sepultamento com Osvaldo."
    var item: Dictionary = CASES.active(case_index)
    if item.is_empty():
        return "Campanha completa: 20 casos atendidos!"
    return "Caso %02d/%02d | Nivel %d/4: %s.\nLocal: %s" % [case_index+1,CASES.total(),DIALOGUES.tier(case_index),str(item["client"]),str(CATALOG.ROOMS[item["room"]]["title"])]

func apply_ceremony_plan(id: String, choices: Dictionary, baseline: Dictionary) -> bool:
    const PLANS=preload("res://scripts/systems/ceremony_plans.gd")
    if room!="chapel" or changing: return false
    var order: Dictionary=game().burial_queue.pending()
    if not PLANS.editable(order) or str(order.get("id",""))!=id or PLANS.sanitize(choices)!=choices: return false
    var state: Dictionary=WAKE.state(order)
    if state.get("choices",{})!=baseline: return false
    state["choices"]=choices.duplicate(true)
    var progress: Dictionary=order["progress"]
    progress["wake"]=state
    game().burial_queue.update_progress(id,progress)
    _refresh_chapel_layout(true)
    game()._save_game()
    game().get_node("InteriorLayer").queue_redraw()
    return true

func wake_interact(id: String) -> void:
    var order: Dictionary = game().burial_queue.pending()
    if id=="wake_family" and (order.is_empty() or WAKE.done(order)):
        chapel_visitor()
        return
    if order.is_empty():
        game()._show("Capela do Ultimo Adeus","Nenhuma cerimonia agendada. O salao esta aberto para visita.",[{"text":"Voltar","action":"close"}])
        return
    if WAKE.done(order):
        game()._show("Cerimonia encerrada","A despedida terminou. Procure Seu Osvaldo para o jazigo "+str(order["plot"])+".",[{"text":"Voltar","action":"close"}])
        return
    var state: Dictionary = WAKE.state(order)
    if id=="wake_family":
        var choices: Array = [{"text":"Receber a familia","action":"wake_receive"},{"text":"Voltar","action":"close"}] if WAKE.ready(order) and not bool(state["received"]) else [{"text":"Entendi","action":"close"}]
        if not bool(state["received"]):
            choices.push_front({"text":"Planejar visualmente","action":"wake_plan"})
        game()._show(str(order["customer"]),WAKE.requests(order)+"\n\nPreparativos: %d/5." % WAKE.matches(order),choices)
        return
    if id=="wake_coffin":
        if not WAKE.ready(order) or not bool(state["received"]):
            game()._show("Preparativos pendentes","Confira os cinco pedidos e receba a familia antes da despedida.",[{"text":"Voltar","action":"close"}])
        elif not bool(state["farewell"]):
            game()._show(str(order["customer"]),WAKE.farewell_text(order),[{"text":"Respeitar o momento de despedida","action":"wake_farewell"},{"text":"Voltar","action":"close"}])
        else:
            game()._show("O ultimo adeus","A familia esta pronta para seguir ao cemiterio.",[{"text":"Encerrar cerimonia","action":"wake_finish"},{"text":"Voltar","action":"close"}])
        return
    var key := id.trim_prefix("wake_")
    if not WAKE.OPTIONS.has(key):
        return
    if bool(state["received"]):
        game()._show("Cerimonia em andamento","Os preparativos foram aprovados pela familia.",[{"text":"Voltar","action":"close"}])
        return
    var opts: Array = []
    for i in range(WAKE.OPTIONS[key].size()):
        opts.append({"text":str(WAKE.OPTIONS[key][i]),"action":"wake_set_"+key+"_"+str(i)})
    opts.append({"text":"Planejar visualmente","action":"wake_plan"})
    game()._show(str(WAKE.LABELS[key]),"Escolha conforme os pedidos da familia. Pode rever a escolha depois.",opts)

func wake_choice(action: String) -> bool:
    if room!="chapel" or changing:
        return true
    var order: Dictionary = game().burial_queue.pending()
    if order.is_empty() or WAKE.done(order):
        return true
    var state: Dictionary = WAKE.state(order)
    if action.begins_with("wake_set_"):
        var parts := action.trim_prefix("wake_set_").split("_")
        if parts.size()!=2 or not WAKE.OPTIONS.has(parts[0]) or not parts[1].is_valid_int() or bool(state["received"]):
            return true
        var n := int(parts[1])
        if n<0 or n>=WAKE.OPTIONS[parts[0]].size():
            return true
        state["choices"][parts[0]] = n
    elif action=="wake_receive" and WAKE.ready(order):
        state["received"] = true
    elif action=="wake_farewell" and WAKE.ready(order) and bool(state["received"]):
        state["farewell"] = true
    elif action=="wake_finish" and WAKE.ready(order) and bool(state["received"]) and bool(state["farewell"]):
        state["done"] = true
    else:
        return true
    var progress: Dictionary = order["progress"]
    progress["wake"] = state
    game().burial_queue.update_progress(str(order["id"]),progress)
    _refresh_chapel_layout(true)
    game()._save_game()
    game().get_node("InteriorLayer").queue_redraw()
    game()._close()
    if bool(state["done"]):
        game()._notify("Velorio concluido. Sepultamento liberado com Osvaldo.",4.0)
    elif action=="wake_receive":
        game()._notify("Família recebida. Respeite o momento da despedida.",3.0)
    elif action=="wake_farewell":
        game()._notify("Despedida respeitada. Encerre a cerimônia quando estiver pronta.",3.0)
    else:
        game()._notify("Preparação registrada.",1.7)
    return true

func chapel_attendant() -> void:
    var order: Dictionary = game().burial_queue.pending()
    var message := "Uma cadeira desalinhada e o principio do caos civilizacional. Hoje o salao esta aberto para visitas."
    if not order.is_empty():
        if WAKE.done(order):
            message = "A despedida terminou. Osvaldo aguarda para o jazigo "+str(order["plot"])+"."
        else:
            message = "Temos uma cerimônia organizada com "+str(order["customer"])+". O modelo autorizado já está registrado. Vamos preservar a vontade da família.\n"+WAKE.requests(order)+"\nPreparativos: %d/5." % WAKE.matches(order)
    var choices: Array=[{"text":"Como organizar uma cerimônia?","action":"chapel_guide"},{"text":"O Último Adeus — ensaio","action":"activity_start_ceremony"},{"text":"Treinar montagem floral","action":"activity_start_flowers"},{"text":"Até logo","action":"close"}]
    if not order.is_empty() and not bool(WAKE.state(order)["received"]) and not WAKE.done(order):
        choices.push_front({"text":"Planejar visualmente a cerimônia","action":"wake_plan"})
    game()._show("Sr. Anselmo Velario",message,choices)

func chapel_visitor() -> void:
    var lines := ["Meu Astolfo sempre dizia que descansaria quando morresse. Conhecendo aquele homem, deve estar dormindo ate agora.","Se encontrar um fantasma de gravata xadrez, diga que ainda estou esperando meus vinte reais.","Trouxe crisantemos para Astolfo. O jovem Anselmo tem muito bom gosto, so precisa aprender a sorrir."]
    game()._show("Dona Eudoxia Crisantemo",lines[randi_range(0,lines.size()-1)],[{"text":"Ate logo, Dona Eudoxia","action":"close"}])
