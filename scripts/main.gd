extends Node2D
## Vertical slice 0.1: exploracao, documentacao, finanças e manutencao.
## Os valores sao ficticios; requisitos reais variam conforme municipio e servico.

const MERITS=preload("res://scripts/systems/practice_merits.gd")
const CADERNO=preload("res://scripts/ui/practice_caderno.gd")
const MERIT_FEEDBACK=preload("res://scripts/ui/merit_feedback.gd")
var caderno_layer: CanvasLayer
var caderno_view: Control
var merit_feedback: Control
var last_practice_task: String=""
const ACTIVITY_CATALOG = preload("res://scripts/systems/activity_catalog.gd")
const ACTIVITY_GAME = preload("res://scripts/minigames/district_activity.gd")
const STOCK_WORKSHOP = preload("res://scripts/minigames/stock_workshop.gd")
const ARCHIVE_DESK = preload("res://scripts/minigames/archive_desk.gd")
const NIGHT_PATROL = preload("res://scripts/minigames/night_patrol.gd")
const GARDEN_KEEPERS = preload("res://scripts/minigames/garden_keepers.gd")
const FLORIST_WORKSHOP = preload("res://scripts/minigames/florist_workshop.gd")
const BALTAZAR_LEDGER = preload("res://scripts/minigames/baltazar_ledger.gd")
const FLEET_WORKSHOP = preload("res://scripts/minigames/fleet_workshop.gd")
const CEREMONY_PLANNER = preload("res://scripts/minigames/ceremony_planner.gd")
const MEMORIAL_RESTORATION=preload("res://scripts/minigames/memorial_restoration.gd")
const CRYPT_ADVENTURE=preload("res://scripts/minigames/crypt_adventure.gd")
const HOSPITAL_HANDOFF=preload("res://scripts/minigames/hospital_handoff.gd")
const PREP_BENCH=preload("res://scripts/minigames/prep_bench.gd")
const SPECIAL_PRACTICES := ["stock","archive","patrol","garden","flowers","finance","workshop","ceremony","restore","crypt","handoff","prep_bench"]
var practice_checkpoints: Dictionary = {}
var practice_mastery: Dictionary = {}
var practice_commendation := false
const CREMATION_RECORDS = preload("res://scripts/minigames/cremation_records.gd")
var activity_layer: CanvasLayer
const FUNERAL_MAGAZINE = preload("res://scripts/ui/funeral_magazine.gd")
var magazine_layer: CanvasLayer
var magazine_view: Control
var activity_paid: Dictionary = {}
var expansion_done: Dictionary = {}
var ghost_phase := 0
const GHOST_ADVENTURE = preload("res://scripts/minigames/ghost_adventure.gd")
const WORLD := Vector2(3072.0, 2304.0)
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const BURIAL_FIELD = preload("res://scripts/world/burial_field.gd")
var burial_field: Node2D
const EXPANSION = preload("res://scripts/world/expansion_layout.gd")
const WORLD_COLLISION = preload("res://scripts/world/world_collision.gd")
const BOUNDARY_LAYOUT = preload("res://scripts/world/boundary_art.gd")
const GRAVE_LAYOUT = preload("res://scripts/world/graves_layout.gd")
const TREE_LAYOUT = preload("res://scripts/world/trees_layout.gd")
const DISTRICT_LAYOUT = preload("res://scripts/world/district_layout.gd")
const LEGAL = preload("res://scripts/systems/legal_lessons.gd")
const GUIDANCE=preload("res://scripts/systems/shift_guidance.gd")
const TOWN_MAP=preload("res://scripts/ui/town_map.gd")
const LANDMARKS=preload("res://scripts/world/city_landmarks.gd")
var map_layer: CanvasLayer
var map_view: Control
var navigation_id: String=""
const SHIFT_HUD=preload("res://scripts/ui/shift_hud.gd")
const GUIDE_MARKER=preload("res://scripts/ui/shift_marker.gd")
const MOBILE_HUD = preload("res://scripts/ui/mobile_hud.gd")
const CLIENT_PORTRAIT = preload("res://scripts/ui/client_portrait.gd")
const DIALOGUE_CHARACTERS = preload("res://scripts/ui/dialogue_characters.gd")
const DIALOGUE_FRAME = preload("res://scripts/ui/dialogue_frame.gd")
const DIALOGUE_ART = preload("res://scripts/ui/dialogue_art_lote_01.gd")
const PORTRAIT_EXPRESSIONS = preload("res://scripts/ui/portrait_expressions.gd")
const CEMETERY_CAT = preload("res://scripts/world/cemetery_cat.gd")
const LOBBY_MUSIC = preload("res://scripts/systems/lobby_music.gd")
const CHAPEL_MUSIC = preload("res://scripts/systems/chapel_music.gd")
const BURIAL_QUEUE = preload("res://scripts/systems/burial_service_queue.gd")
const SAVE_STORE = preload("res://scripts/systems/save_store.gd")
const BURIAL_MINIGAME = preload("res://scripts/minigames/oficio_osvaldo.gd")
@onready var rooms: Node = $RoomsRuntime
## Piso e objetos agora vivem em camadas separadas.
const PAPER := Color("#f0e5cb")
const NIGHT := Color("#24192f")
const GOLD := Color("#deb57c")
const BLUE := Color("#8dbddc")
const STATIONS := [
    {"id":"chapel","name":"Capela do Ultimo Adeus","p":Vector2(780,-175)},
    {"id": "osvaldo", "name": "Seu Osvaldo", "p": Vector2(778, 680)},
    {"id": "office", "name": "Escritorio", "p": Vector2(425, 476)},
    {"id": "plot", "name": "Jazigo B-13", "p": Vector2(1125, 630)},
    {"id": "maintenance", "name": "Manutencao", "p": Vector2(1270, 407)},
    {"id": "ghost", "name": "Baltazar", "p": Vector2(572, 540)}
]
const OBJECTIVES := [
    "Fale com Seu Osvaldo, o coveiro.",
    "Confira os documentos no escritorio.",
    "Verifique e reserve o jazigo B-13.",
    "Volte ao escritorio e registre o atendimento.",
    "Autorize a manutencao da quadra leste.",
    "Visite o hospital e descubra quem emite a Declaracao de Obito.",
    "Volte ao escritorio e confira o papel do Registro Civil.",
    "Inspecione a garagem e os carros funerarios.",
    "Converse com Clotilde sobre conservacao e biosseguranca.",
    "Visite o crematorio e confira os requisitos legais.",
    "Procure o posto de fiscalizacao ambiental.",
    "Volte ao escritorio e prepare um orcamento transparente.",
    "Distrito dos Eternos concluido! Explore e consulte o Arquivo Legal no escritorio."
]
@onready var player: CharacterBody2D = $Player
var stage: int = 0
var day: int = 1
var clock_minutes: float = 480.0
var money: int = 3500
var reputation: int = 55
var compliance: int = 65
var reserved_plot: bool = false
var dialogue_open: bool = false
const SPAWN := Vector2(748, 714)
const MAP_SAVE_VERSION := 4
var rescue_notice: String = ""
var location_hint: String = ""
var location_hint_seconds: float = 0.0
var visual_animation_elapsed: float = 0.0
var shift_hud: Control
var status_label: Label
var objective_label: Label
var prompt_label: Label
var dialog_panel: Panel
var dialog_title: Label
var dialog_body: Label
var dialog_portrait: Control
var dialog_frame: Control
var dialog_role: Label
var dialog_nameplate_art: TextureRect
var dialog_portrait_nameplate_text: Label
var dialog_portrait_frame_art: TextureRect
var options_box: VBoxContainer
var mobile_hud: Control
var driving_layer: CanvasLayer
var driving_activity: Control
var driving_best_pace: int=-1
var driving_controlled_arrival: bool=false
var driving_completed: bool = false
var driving_job: bool = false
var burial_queue = BURIAL_QUEUE.new()
var burial_layer: CanvasLayer
var osvaldo_rehearsal: Control
var osvaldo_rehearsal_progress: Dictionary={}
var osvaldo_rehearsal_best: int=-1
var burial_marker: Node2D
var cemetery_cat: Node2D
var lobby_music: AudioStreamPlayer
var chapel_music: AudioStreamPlayer

func _ready() -> void:
    lobby_music = LOBBY_MUSIC.new()
    lobby_music.name = "LobbyMusic"
    add_child(lobby_music)
    chapel_music = CHAPEL_MUSIC.new()
    chapel_music.name = "ChapelMusic"
    add_child(chapel_music)
    cemetery_cat = CEMETERY_CAT.new()
    cemetery_cat.name = "GatoDoCemiterio"
    add_child(cemetery_cat)
    _build_ui()
    _load_game()
    if burial_queue.ensure_initial_order(stage, reserved_plot, day):
        _save_game()
    burial_field = BURIAL_FIELD.new()
    burial_field.name = "BurialField"
    add_child(burial_field)
    burial_field.restore_job()
    _build_burial_marker()
    rooms.apply_room()
    _ensure_valid_player_position()
    _refresh_ui()
    $PropsLayer.queue_redraw()
    if stage == 0:
        _show("Bem-vindo a Santa Mortalha!", "Voce herdou um cemiterio em crise. Um contador fantasma, um coveiro experiente e montanhas de papelada esperam por voce. Fale com Seu Osvaldo!\n\nWASD ou setas: mover | E: interagir | Esc: fechar.", [{"text": "Comecar expediente", "action": "close"}])
    else:
        _notify("Bem-vindo de volta! O expediente continua.",1.8)

func _chapel_music_choice(minigame_active: bool) -> int:
    var order: Dictionary = burial_queue.pending() if rooms.room=="chapel" and not minigame_active else {}
    return CHAPEL_MUSIC.desired_choice(rooms.room,order,minigame_active)

func _process(delta: float) -> void:
    var minigame_active := is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer)
    if is_instance_valid(lobby_music):
        lobby_music.update_context(not rooms.inside(),dialogue_open,minigame_active,delta)
    if is_instance_valid(chapel_music):
        chapel_music.update_context(_chapel_music_choice(minigame_active),dialogue_open,delta)
    location_hint_seconds = maxf(0.0,location_hint_seconds-delta)
    visual_animation_elapsed += delta
    if visual_animation_elapsed >= 0.35:
        visual_animation_elapsed = 0.0
        $PropsLayer.queue_redraw()
    if not dialogue_open:
        clock_minutes += delta * 1.8
        if clock_minutes >= 1080.0:
            _next_day()
    _refresh_ui()

func _unhandled_key_input(event: InputEvent) -> void:
    if is_instance_valid(map_view) or is_instance_valid(caderno_view): return
    if is_instance_valid(magazine_view):
        if event is InputEventKey and event.pressed and not event.echo:
            magazine_view.keyboard(event.keycode)
            get_viewport().set_input_as_handled()
        return
    if is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer):
        return
    if not (event is InputEventKey):
        return
    if not event.pressed or event.echo:
        return
    if dialogue_open and event.keycode >= KEY_1 and event.keycode <= KEY_4:
        var index: int = event.keycode - KEY_1
        var choices: Array = options_box.get_children()
        if index < choices.size():
            (choices[index] as Button).pressed.emit()
        get_viewport().set_input_as_handled()
        return
    if dialogue_open and event.keycode in [KEY_ENTER,KEY_KP_ENTER] and options_box.get_child_count() == 1:
        (options_box.get_child(0) as Button).pressed.emit()
        get_viewport().set_input_as_handled()
        return
    if event.keycode == KEY_C and not dialogue_open:
        _open_caderno()
        get_viewport().set_input_as_handled()
        return
    if event.keycode == KEY_M and not dialogue_open:
        _open_town_map()
        get_viewport().set_input_as_handled()
        return
    if event.keycode == KEY_J and not dialogue_open:
        _open_journal()
        get_viewport().set_input_as_handled()
        return
    if event.keycode == KEY_ESCAPE:
        if dialogue_open:
            _close()
        else:
            _open_pause_menu()
        get_viewport().set_input_as_handled()
    elif event.keycode == KEY_E and not dialogue_open:
        _try_interact()
        get_viewport().set_input_as_handled()
    elif event.keycode == KEY_R:
        _rescue_player()
        get_viewport().set_input_as_handled()

func _near_station() -> Dictionary:
    if rooms.inside():
        return rooms.nearest(player.global_position)
    if is_instance_valid(burial_field):
        var field_station: Dictionary = burial_field.near(player.global_position)
        if not field_station.is_empty():
            return field_station
    # Prioridade para portas e NPCs: o carro sul fica muito perto da
    # Fiscalizacao. Seu raio ampliado nao pode interceptar a entrada do posto.
    var nearest: Dictionary = {}
    var shortest := 98.0
    if is_instance_valid(cemetery_cat) and player.global_position.distance_to(cemetery_cat.global_position) < 76.0:
        shortest = player.global_position.distance_to(cemetery_cat.global_position)
        nearest = {"id":"cemetery_cat","name":"Gato do Cemiterio (carinho)","p":cemetery_cat.global_position}
    for station in STATIONS + DISTRICT_LAYOUT.STATIONS + EXPANSION.STATIONS:
        var distance: float = player.global_position.distance_to(station["p"])
        if distance < shortest:
            shortest = distance
            nearest = station
    if not nearest.is_empty():
        return nearest
    # Fora do alcance de portas e NPCs, ambos os carros continuam acessiveis
    # pelas mesmas areas generosas (incluindo o controle por toque).
    for car_rect in DISTRICT_LAYOUT.HEARSE_AREAS:
        if car_rect.grow(75).has_point(player.global_position):
            return {"id":"carro","name":"Carro funerario - Translado do Alem","p":car_rect.get_center()}
    return {}

func _notify(message: String, duration: float = 1.5) -> void:
    location_hint = message
    location_hint_seconds = maxf(0.2,duration)

func _open_journal() -> void:
    if dialogue_open or rooms.changing:
        return
    var guide: Dictionary=GUIDANCE.describe(self)
    var mission: String = str(guide["action"])+"\nDestino: "+str(guide["cue"])+"\n\nPor que esta etapa importa?\n"+str(guide["learning"])
    if guide.has("case_context"): mission+="\n\nSituação: "+str(guide["case_context"])
    var work_note: String = ""
    var order: Dictionary = burial_queue.pending()
    if not order.is_empty():
        var plot := str(order.get("plot", "B-13"))
        work_note = "\n\nORDEM DE SEPULTAMENTO: %s | %s" % [plot,str(order.get("customer","Família"))]
    elif burial_queue.is_done(BURIAL_QUEUE.INITIAL_ORDER):
        work_note = "\n\nJazigo B-13: servico concluido e registrado."
    var alternative: String = "\n\nMISSÃO ALTERNATIVA — Lanternas de Celeste\n"+rooms.referral_hint() if rooms.case_index>=3 else ""
    alternative += "\n\nMISSÃO ALTERNATIVA — "+rooms.LAST_TICKET.TITLE+"\n"+rooms.LAST_TICKET.hint(rooms.ticket_step)
    alternative += "\n\nMISSÃO ALTERNATIVA — "+rooms.OPEN_DAY.TITLE+"\n"+rooms.OPEN_DAY.hint(rooms.open_day_step)
    _show("DIÁRIO DE SANTA MORTALHA", "Objetivo atual:\n" + mission + "\n\nAtendimentos concluídos: %d/20." % rooms.case_index + work_note + alternative + "\n\nCADERNO DE OFÍCIOS\n"+practice_note("stock")+"\n"+practice_note("archive")+"\n"+practice_note("patrol")+"\n"+practice_note("garden")+"\n"+osvaldo_rehearsal_note()+"\n"+practice_note("flowers")+"\n"+practice_note("finance")+"\n"+practice_note("workshop")+"\n"+practice_note("handoff")+"\n"+practice_note("prep_bench")+"\n"+driving_note()+"\n"+practice_note("ceremony")+"\n"+practice_note("restore")+"\n"+practice_note("crypt")+"\n"+practice_commendation_note()+"\n\nOS MISTÉRIOS DA NECRÓPOLE\n"+_expansion_note()+"\n\nConsulte os atendentes e o Arquivo Legal no escritorio. Os valores sao ficticios.", [{"text":"Abrir Caderno de Ofícios ilustrado","action":"practice_caderno"},{"text":"Atividades de Santa Mortalha","action":"activities"},{"text":"Galeria de retratos (teste)","action":"portrait_gallery"},{"text":"Fechar diário","action":"close"}])
func _portrait_gallery() -> void:
    _show("GALERIA DE RETRATOS","Teste visual das expressoes. O progresso e o dinheiro nao serao alterados.",[
        {"text":"Baltazar — contador fantasma","action":"portrait_select_baltazar"},
        {"text":"Seu Osvaldo — coveiro","action":"portrait_select_osvaldo"},
        {"text":"Madame Amalia — funeraria","action":"portrait_select_amalia"},
        {"text":"Voltar ao jogo","action":"close"}
    ])

func _portrait_preview(identity: String, expression: String) -> void:
    var person: Dictionary = DIALOGUE_CHARACTERS.by_id(identity)
    if person.is_empty() or not PORTRAIT_EXPRESSIONS.has_actor(identity):
        _portrait_gallery()
        return
    var options: Array = []
    for emotion in PORTRAIT_EXPRESSIONS.EMOTIONS:
        options.append({"text":str(emotion).capitalize(),"action":"portrait_emotion_"+identity+"_"+str(emotion)})
    options.append({"text":"Voltar a galeria","action":"portrait_gallery"})
    _show_character(str(person["name"]),"PREVIA DOS RETRATOS\n\nConfira a expressao atual no canto esquerdo. Esta galeria nao altera as missoes.",str(person["profile"]),options,expression)

func _try_interact() -> void:
    if dialogue_open or rooms.changing or (is_instance_valid(burial_field) and burial_field.elapsed>=0.0):
        return
    var station := _near_station()
    if not station.is_empty():
        if rooms.inside():
            rooms.interact(str(station["id"]))
        else:
            _interact(str(station["id"]))

func _interact(id: String) -> void:
    var expansion_station: Dictionary = EXPANSION.station(id)
    if not expansion_station.is_empty():
        _expansion_offer(str(expansion_station["activity"]))
        return
    if rooms.offer_entry(id):
        return
    match id:
        "field_dig":
            burial_field.strike()
        "cemetery_cat":
            if is_instance_valid(cemetery_cat):
                cemetery_cat.call("meow")
            _show("Gato do Cemiterio", "Miau!", [{"text":"Fazer carinho","action":"cat_pet"}, {"text":"Deixar descansar","action":"close"}])
        "osvaldo":
            if burial_queue.has_pending():
                _start_osvaldo_work()
            elif is_b13_buried():
                _show("Seu Osvaldo","Sem ordens autorizadas agora. O escritorio manda os proximos clientes. Ate o alem tem expediente!",[{"text":"Consultar novas ordens de sepultamento","action":"field_offer"},_osvaldo_rehearsal_option(),{"text":"Memórias de Osvaldo","action":"activity_start_memory"},{"text":"Fantasma fora do lugar","action":"activity_start_ghost"},{"text":"Plantão da Meia-Noite — aventura","action":"activity_start_patrol"},{"text":"Guardiões do Jardim","action":"activity_start_garden"},{"text":"Voltar","action":"close"}])
            elif stage == 0:
                _show("Seu Osvaldo, o coveiro", "Opa, chefe! Antes de um sepultamento, precisamos conferir documentos, disponibilidade de jazigo e registros. O balcao fica no escritorio. E nada de atalhos!", [{"text": "Entendido!", "action": "talk"}])
            else:
                _show("Seu Osvaldo", "O cemiterio nao se administra sozinho! Olhe o estado dos caminhos, os registros e o treinamento da equipe. E nao pise nas flores!", [_osvaldo_rehearsal_option(),{"text":"Guardiões do Jardim","action":"activity_start_garden"},{"text": "Ate mais", "action": "close"}])
        "office":
            if stage == 1:
                _show("Baltazar | Documentação", "Chefe, eu atravesso paredes, mas não atravesso exigências legais! Uma família chegou apenas com a Declaração de Óbito. Como devemos orientá-la?", [{"text": "Conferir os requisitos e orientar a familia", "action": "docs_ok"}, {"text": "Ignorar o problema e prosseguir", "action": "docs_bad"}, {"text": "Voltar", "action": "close"}])
            elif stage == 6:
                _show("Baltazar | Cartório e certidão de óbito", "A Dra. Penélope entregou a Declaração de Óbito. Declaração e certidão não são a mesma coisa, assim como receita e lucro. Já assombrei muita planilha por essa confusão! Qual é o próximo passo?", [{"text":"Orientar o registro civil e conferir certidao", "action":"cartorio_certo"}, {"text":"Tratar a DO como certidao pronta", "action":"distrito_erro"}, {"text":"Voltar", "action":"close"}])
            elif stage == 11:
                _show("Baltazar | Orçamento transparente", "Sou transparente por natureza; nosso orçamento também deve ser. Exemplo fictício: serviço R$ 1.200, custos diretos R$ 800. O que devemos entregar à família?", [{"text":"Detalhar custos e obter concordancia", "action":"orcamento_certo"}, {"text":"Cobrar extras sem explicar", "action":"distrito_erro"}, {"text":"Voltar", "action":"close"}])
            elif stage == 3:
                _show("Baltazar | Registro financeiro", "Documentos conferidos, jazigo reservado. Finalmente uma pasta sem pendências! Valores fictícios: receita R$ 720, custo operacional direto R$ 250. Vamos registrar o atendimento?", [{"text": "Registrar e emitir comprovante", "action": "register"}, {"text": "Voltar", "action": "close"}])
            else:
                _show("Baltazar, o contador fantasma", "Bem-vindo, chefe! Saldo em caixa: R$ %d. Em vida eu fechava balanços; agora nem fechar os olhos eu consigo. Cuido das finanças, contratos e documentos. As famílias merecem respeito, e os números, conferência. Em que posso ajudar?" % money, [{"text":"Organizar as contas","action":"activity_start_finance"},{"text":"Treinar conferência no arquivo","action":"activity_start_archive"},{"text":"Consultar Arquivo Legal","action":"outside_biblioteca"},{"text":"Livro dos caixões","action":"coffin_ledger"},{"text":"Encaminhamentos de cremação","action":"cremation_office"},{"text":"Ver fila de atendimentos","action":"case_board"},{"text": "Ver aviso educativo", "action": "learn"}, {"text": "Fechar", "action": "close"}])
        "plot":
            if stage == 2 and not reserved_plot:
                _show("Quadra B, jazigo B-13", "O cadastro ficticio indica que este jazigo esta disponivel. Em casos reais, conferem-se tambem titularidade, direitos de uso e regras locais.", [{"text": "Reservar jazigo", "action": "reserve"}, {"text": "Voltar", "action": "close"}])
            else:
                var plot_status := "SEPULTAMENTO CONCLUIDO" if is_b13_buried() else ("RESERVADO" if reserved_plot else "LIVRE")
                _show("Quadra B, jazigo B-13", "Estado: %s. A rastreabilidade de cada sepultura e essencial." % plot_status, [{"text": "Fechar", "action": "close"}])
        "maintenance":
            if stage == 4:
                _show("Manutencao preventiva", "Revisar caminhos, vegetacao e drenagem reduz riscos. Investimento didatico: R$ 160. Deseja autorizar?", [{"text": "Autorizar R$ 160", "action": "maintain"}, {"text": "Deixar para depois", "action": "close"}])
            else:
                _show("Area de manutencao", "Visitas e trabalho seguros exigem caminhos, drenagem, sinalizacao e vegetacao bem cuidados.", [{"text":"Cuidar do jardim","action":"activity_start_garden"},{"text":"Treinar inspeção da frota","action":"activity_start_workshop"},{"text": "Fechar", "action": "close"}])
        "hospital":
            if stage == 5:
                _show("Dra. Penelope Alvorada", "A familia precisa entender o que o hospital pode emitir. Eu sou medica, nao cartorio, apesar da minha pilha de papeis parecer um!", [{"text":"Conferir a Declaracao de Obito", "action":"hospital_certo"},{"text":"Ensaiar o caminho da ficha","action":"activity_start_handoff"}, {"text":"Pedir ao hospital que invente certidao", "action":"distrito_erro"}, {"text":"Voltar", "action":"close"}])
            else:
                _show("Dra. Penélope Alvorada", "O hospital presta assistencia em saude. Em contexto apropriado, a Declaracao de Obito e emitida por medico; a certidao e providenciada no Registro Civil.", [{"text":"Ensaiar o caminho da ficha","action":"activity_start_handoff"},{"text":"Ler referencia", "action":"legal_registro"}, {"text":"Voltar", "action":"close"}])
        "garagem":
            if stage == 7:
                _show("Arquimedes Ossario", "A limousine preta esta pronta. Mas antes: registro de rota, condicoes do veiculo, documentacao e normas de transporte. Fantasma sem carteira nao dirige!", [{"text":"Inspecionar frota (R$ 80)", "action":"garagem_certo"},{"text":"Treinar na Oficina da Última Viagem","action":"activity_start_workshop"}, {"text":"Ignorar os requisitos", "action":"distrito_erro"}, {"text":"Voltar", "action":"close"}])
            else:
                _show("Garagem da Ultima Viagem", "Frota com carros funerarios, limpeza, manutencao e rotas. A normativa de transporte depende da jurisdicao.", [{"text":"Oficina da Última Viagem","action":"activity_start_workshop"},{"text":"Treinar direção", "action":"drive_training"}, {"text":"Ler norma de translado", "action":"legal_transporte"}, {"text":"Voltar", "action":"close"}])
        "carro":
            _show("Seu Osvaldo", "Ô chefe! Este é o carro da Última Viagem. Use W ou Acelerar, A/D ou Esquerda/Direita e S, espaço ou Freio. Observe o ritmo sugerido da rota, desvie dos veículos e pare no jardim. O objetivo é chegar bem, não chegar primeiro. Até meu cliente mais atrasado sabe disso!", [{"text":"Treinar sem custos", "action":"drive_training"}, {"text":"Aceitar translado remunerado", "action":"drive_job"}, {"text":"Sobre o translado", "action":"legal_transporte"}, {"text":"Voltar", "action":"close"}])
        "preparo":
            if stage == 8:
                _show("Dona Clotilde Eternelia", "Aqui nao existe formula milagrosa! Conservacao e tanatopraxia exigem condicoes sanitarias, pessoal competente, licencas aplicaveis e residuos sob controle.", [{"text":"Conferir estrutura e equipe (R$ 90)", "action":"preparo_certo"},{"text":"Organizar a bancada de exposição","action":"activity_start_prep_bench"}, {"text":"Trabalhar sem controle sanitario", "action":"distrito_erro"}, {"text":"Voltar", "action":"close"}])
            else:
                _show("Dona Clotilde Eternélia", "Área técnica fictícia e sem procedimentos graficos. Verifique sempre vigilancia sanitaria e profissionais habilitados.", [{"text":"Organizar a bancada de exposição","action":"activity_start_prep_bench"},{"text":"Ler a referencia", "action":"legal_preparo"}, {"text":"Voltar", "action":"close"}])
        "crematorio":
            if stage == 9:
                _show("Seu Cinerio Brasa", "Cremar nao e simplesmente apertar um botao! A Lei 6.015/1973 estabelece requisitos, inclusive vontade e atestado medico especifico.", [{"text":"Validar condicoes legais", "action":"crematorio_certo"}, {"text":"Crema sem verificacao", "action":"distrito_erro"}, {"text":"Voltar", "action":"close"}])
            else:
                _show("Crematorio Cinzas & Cia", "Nosso fornalha esta desligada enquanto a documentacao nao esta em ordem. Uma longa fila de papeis espera por voce.", [{"text":"Estudar lei de cremacao", "action":"legal_cremacao"}, {"text":"Triagem de encaminhamentos","action":"cremation_triage"}, {"text":"Voltar", "action":"close"}])
        "fiscalizacao":
            if stage == 10:
                _show("Marcela Meia-Noite, Fiscal", "Licenciamento ambiental do cemiterio e gerenciamento de residuos nao sao aderecos goticos. Vamos conferir o plano e as exigencias!", [{"text":"Regularizar plano (R$ 140)", "action":"ambiente_certo"}, {"text":"Ignorar o licenciamento", "action":"distrito_erro"}, {"text":"Voltar", "action":"close"}])
            else:
                _show("Marcela Meia-Noite, Fiscal", "O cemiterio tem impactos ambientais; setores tecnicos exigem gerenciamento de residuos. Regras locais variam.", [{"text":"Conferir documentos na mesa","action":"activity_start_archive"},{"text":"Consultar normas", "action":"legal_ambiente"}, {"text":"Voltar", "action":"close"}])
        "biblioteca":
            var archive_choices: Array = [{"text":"Conferir documentos na mesa","action":"activity_start_archive"},{"text":"Documentos e cremacao", "action":"arquivo_p1"}, {"text":"Residuos e ambiente", "action":"arquivo_p2"}, {"text":"Frota e conservacao", "action":"arquivo_p3"}]
            if rooms.room=="office" and _practice_commendation_ready():
                archive_choices.append({"text":"Registrar o Primeiro Caderno de Ofícios","action":"practice_commendation"})
            archive_choices.append({"text":"Fechar","action":"close"})
            _show("Arquivo Legal de Santa Mortalha", "Baltazar: Organizei o Arquivo Legal por assunto. A única coisa que pode ficar sem corpo aqui sou eu; documento precisa de identificação! Escolha a estante.\n\n"+practice_commendation_note(),archive_choices)
        "ghost":
            _show("Baltazar, o contador fantasma", "Achou que eu só trabalhava lá dentro? Sou fantasma, economizo com portas! Caixa positivo não significa lucro: ainda temos salários, materiais, impostos, manutenção e reservas. Morri esperando uma nota fiscal e continuo conferindo todas.\n\nE por falar em assombração: no meu sonho, as sombras apagaram as lanternas do cemitério. Topa uma ronda mágica?", [{"text":"Organizar as contas","action":"activity_start_finance"},{"text":"Entrar no sonho: Plantão da Meia-Noite","action":"activity_start_patrol"},{"text": "Cuidarei das contas", "action": "close"}])

func _on_choice(action: String) -> void:
    if action=="practice_caderno":
        _close()
        _open_caderno()
        return
    if action=="town_map":
        _close()
        _open_town_map()
        return
    if action=="rescue":
        _rescue_player()
        return
    if action=="osvaldo_rehearsal":
        _start_osvaldo_rehearsal()
        return
    if action == "practice_commendation":
        _register_practice_commendation()
        return
    if action == "wake_plan":
        _start_ceremony_plan()
        return
    if action == "activities":
        _activity_menu()
        return
    if action=="service_hospital_return" and rooms.room=="hospital":
        _interact("hospital")
        return
    if action=="service_prep_return" and rooms.room=="preparo":
        _interact("preparo")
        return
    if action.begins_with("activity_start_"):
        _start_activity(action.trim_prefix("activity_start_"))
        return
    if action == "field_begin":
        if not WAKE.done(burial_queue.pending()):
            _close()
            _notify("Conclua o velorio na capela primeiro.",3.0)
            return
        _close()
        burial_field.begin()
        _notify("Siga ao jazigo marcado. E ou INTERAGIR para cavar.",4.0)
        return
    if action == "field_offer":
        _offer_field_job()
        return
    if action == "field_next":
        _create_field_job()
        return
    if action == "field_finish":
        var order: Dictionary = burial_queue.pending()
        if not order.is_empty() and WAKE.done(order) and burial_field.count_for(str(order["plot"]))>=6 and burial_field.near(player.global_position).get("id","")=="field_dig":
            _close()
            _burial_finished(true,100,str(order["id"]))
            burial_field.active = false
            burial_field.queue_redraw()
        return
    if action == "portrait_gallery":
        _portrait_gallery()
        return
    if action.begins_with("portrait_select_"):
        _portrait_preview(action.trim_prefix("portrait_select_"),"alegre")
        return
    if action.begins_with("portrait_emotion_"):
        var info: String = action.trim_prefix("portrait_emotion_")
        var separator: int = info.find("_")
        if separator > 0:
            _portrait_preview(info.substr(0,separator),info.substr(separator+1))
        return
    if action == "cat_pet":
        if is_instance_valid(cemetery_cat):
            cemetery_cat.call("pet")
        _close()
        _notify("Prrrr... Miau! O gatinho adorou o carinho.", 2.7)
        return
    if action in ["drive_training","drive_job"]:
        driving_job = action == "drive_job"
        _start_driving()
        return
    if rooms.handle_choice(action):
        _refresh_ui()
        return
    if action.begins_with("legal_"):
        var key: String = action.trim_prefix("legal_")
        var item: Dictionary = LEGAL.ITEMS.get(key,{})
        _show(str(item.get("title","Arquivo Legal")), LEGAL.info(key), [{"text":"Fechar", "action":"close"}])
        return
    if action == "menu_return":
        _save_game()
        get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
        return
    match action:
        "close":
            _close()
        "talk":
            stage = 1
            _close()
        "docs_ok":
            stage = 2
            compliance = mini(100, compliance + 7)
            _show("Procedimento responsavel", "Baltazar: Muito bem, chefe. A Declaração de Óbito apoia o registro do óbito; o sepultamento exige a documentação legal aplicável, com as exceções previstas em lei. Confira a Lei 6.015/1973 e as normas locais. Uma pendência a menos para assombrar minha mesa.", [{"text": "Localizar jazigo", "action": "close"}])
        "docs_bad":
            compliance = maxi(0, compliance - 10)
            reputation = maxi(0, reputation - 5)
            _show("Nao conformidade!", "Baltazar: Nem um fantasma tem licença para passar por cima das regras. Você perdeu reputação e conformidade. Volte ao balcão e confira a documentação; a família merece segurança.", [{"text": "Tentar de novo", "action": "close"}])
        "reserve":
            reserved_plot = true
            stage = 3
            $PropsLayer.queue_redraw()
            _show("Reserva registrada", "Jazigo B-13 reservado. Agora retorne ao escritorio e registre o atendimento.", [{"text": "Continuar", "action": "close"}])
        "register":
            if not reserved_plot:
                _show("Cadastro incompleto", "Baltazar: Até meu livro-caixa precisa de endereço! Reserve o jazigo antes de registrar o atendimento.", [{"text": "Fechar", "action": "close"}])
                return
            money += 720 - 250
            reputation = mini(100, reputation + 10)
            stage = 4
            burial_queue.ensure_initial_order(stage, reserved_plot, day)
            _show("Registro concluido", "Baltazar: Receita +R$ 720; custo direto -R$ 250. Margem didática: R$ 470 antes das despesas fixas. Ainda não é lucro líquido, chefe! Até minha calculadora sabe disso.\n\nA ordem B-13 foi agendada: primeiro prepare o velório na Capela do Último Adeus. Após a despedida, procure Seu Osvaldo para o sepultamento.", [{"text": "Continuar expediente", "action": "close"}])
        "maintain":
            if money < 160:
                _show("Saldo insuficiente", "Planeje o caixa antes de gastar.", [{"text": "Fechar", "action": "close"}])
                return
            money -= 160
            compliance = mini(100, compliance + 5)
            reputation = mini(100, reputation + 5)
            stage = 5
            _show("Parabens, administrador!", "Voce concluiu a primeira missao! Conferiu documentos, reservou um jazigo, registrou receitas e custos e autorizou manutencao. Santa Mortalha ainda tem muito trabalho!", [{"text": "Explorar", "action": "close"}])
        "arquivo_p1":
            _show("Estante do Cartorio", "Baltazar: Nesta estante estão duas questões importantes para orientar as famílias. A papelada é grande, mas a explicação não precisa ser.", [{"text":"Declaracao e certidao", "action":"legal_registro"}, {"text":"Requisitos de cremacao", "action":"legal_cremacao"}, {"text":"Voltar", "action":"close"}])
        "arquivo_p2":
            _show("Estante da Vigilancia", "Baltazar: Saúde e ambiente exigem cuidados. Eu não respiro, mas nossos funcionários respiram! Consulte as referências.", [{"text":"Residuos e biosseguranca", "action":"legal_residuos"}, {"text":"Licenciamento ambiental", "action":"legal_ambiente"}, {"text":"Voltar", "action":"close"}])
        "arquivo_p3":
            _show("Estante de Operacoes", "Baltazar: Antes de acionar a frota ou a sala técnica, confira as regras. Eu posso flutuar; os serviços precisam de planejamento.", [{"text":"Transporte e translado", "action":"legal_transporte"}, {"text":"Conservacao e preparo", "action":"legal_preparo"}, {"text":"Voltar", "action":"close"}])
        "distrito_erro":
            compliance = maxi(0, compliance - 8)
            reputation = maxi(0, reputation - 3)
            _show("Atalho reprovado!", "A familia precisa de informacao e seguranca, nao improviso. Conformidade -8 e reputacao -3. Confira a fonte e tente outra vez.", [{"text":"Entendi", "action":"close"}])
        "hospital_certo":
            if stage != 5:
                return
            stage = 6
            compliance = mini(100, compliance+4)
            _show("Licao: papel do hospital", "A Declaracao de Obito e documento do ambito da saude, enquanto a Certidao de Obito e expedida pelo registro civil. Fonte: Ministerio da Saude, SIM e Lei 6.015/1973.", [{"text":"Voltar ao escritorio", "action":"close"}])
        "cartorio_certo":
            if stage != 6:
                return
            stage = 7
            compliance = mini(100, compliance+4)
            _show("Licao: registro civil", "Baltazar: A pasta ficou em ordem! A Lei 6.015/1973, art. 77, trata da documentação para sepultamento, com as exceções previstas em lei. Agora a frota precisa de cuidados. Eu flutuo, mas o carro precisa de revisão.", [{"text":"Visitar garagem", "action":"close"}])
        "garagem_certo":
            if stage != 7:
                return
            if money < 80:
                _show("Caixa insuficiente", "Reserve recursos antes de autorizar a revisao da frota.", [{"text":"Voltar", "action":"close"}])
                return
            money -= 80
            stage = 8
            reputation = mini(100,reputation+3)
            _show("Frota revisada", "Custo ficticio: R$ 80. Confira autorizacoes e regras locais. A RDC 33/2011 aborda controle sanitario em portos, aeroportos e fronteiras em hipoteses especificas.", [{"text":"Ir para conservacao", "action":"close"}])
        "preparo_certo":
            if stage != 8:
                return
            if money < 90:
                _show("Caixa insuficiente", "A sala tecnica precisa de orcamento para adequacoes.", [{"text":"Voltar", "action":"close"}])
                return
            money -= 90
            stage = 9
            compliance = mini(100,compliance+5)
            _show("Equipe habilitada", "Simulacao sem tecnicas clinicas: confira licencas, competencia profissional, biosseguranca e PGRSS, conforme a atividade e a jurisdicao.", [{"text":"Ir ao crematorio", "action":"close"}])
        "crematorio_certo":
            if stage != 9:
                return
            stage = 10
            compliance = mini(100,compliance+5)
            _show("Licao: requisitos da cremacao", "Art. 77, paragrafo 2: vontade manifestada ou interesse de saude publica, assinaturas medicas exigidas e, em morte violenta, autorizacao judicial. Nenhuma cremacao foi executada nesta missao.", [{"text":"Conferir ambiente", "action":"close"}])
        "ambiente_certo":
            if stage != 10:
                return
            if money < 140:
                _show("Caixa insuficiente", "O plano ambiental exige recursos e planejamento financeiro.", [{"text":"Voltar", "action":"close"}])
                return
            money -= 140
            compliance = mini(100,compliance+6)
            stage = 11
            _show("Gestao ambiental", "Despesa ficticia R$ 140. CONAMA 335/2003 aborda licenciamento ambiental de cemiterios; RDC 222/2018 aborda residuos dos servicos incluidos em seu alcance.", [{"text":"Preparar orcamento", "action":"close"}])
        "orcamento_certo":
            if stage != 11:
                return
            stage = 12
            money += 400
            reputation = mini(100,reputation+10)
            compliance = mini(100,compliance+4)
            _show("Distrito em funcionamento!", "Baltazar: Orçamento fictício detalhado: receita R$ 1.200 e custo direto R$ 800, margem R$ 400 antes dos custos fixos. A família aceitou o serviço sem adicionais impostos. Missão concluída! Transparência nas contas: finalmente uma qualidade que não é só minha.", [{"text":"Continuar explorando", "action":"close"}])
        "learn":
            _show("Nota educativa", "Simulacao inspirada em procedimentos brasileiros. Normas variam por municipio, tipo de cemiterio e servico. Nao use esta demo como manual juridico ou sanitario.", [{"text": "Fechar", "action": "close"}])
    _save_game()
    _refresh_ui()

func _next_day() -> void:
    day += 1
    clock_minutes = 480.0
    money -= 95
    _save_game()
    _show("Dia %d — novo expediente" % day, "Despesas fixas didaticas do dia anterior: R$ 95. Nem mesmo os mortos escapam da contabilidade.", [{"text": "Abrir o portao", "action": "close"}])

func _save_game() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("save", "schema_version",SAVE_STORE.SCHEMA_VERSION)
    cfg.set_value("save", "ghost_phase",ghost_phase)
    cfg.set_value("save", "activity_paid", activity_paid)
    cfg.set_value("save","practice_checkpoints",practice_checkpoints)
    cfg.set_value("save","practice_mastery",practice_mastery)
    cfg.set_value("save","practice_commendation",practice_commendation)
    cfg.set_value("save", "expansion_done", expansion_done)
    cfg.set_value("save", "driving_completed", driving_completed)
    cfg.set_value("save","driving_best_pace",driving_best_pace)
    cfg.set_value("save","driving_controlled_arrival",driving_controlled_arrival)
    cfg.set_value("save","osvaldo_rehearsal_progress",osvaldo_rehearsal_progress)
    cfg.set_value("save","osvaldo_rehearsal_best",osvaldo_rehearsal_best)
    cfg.set_value("save", "stage", stage)
    cfg.set_value("save", "day", day)
    cfg.set_value("save", "money", money)
    cfg.set_value("save", "reputation", reputation)
    cfg.set_value("save", "compliance", compliance)
    cfg.set_value("save", "reserved_plot", reserved_plot)
    cfg.set_value("save", "position", player.global_position)
    cfg.set_value("save", "clock", clock_minutes)
    cfg.set_value("save", "map_version", MAP_SAVE_VERSION)
    rooms.save_state(cfg)
    burial_queue.save_state(cfg)
    var result: Error = SAVE_STORE.write(cfg)
    if result != OK:
        push_warning("Falha ao salvar expediente: "+error_string(result))
        _notify("Não foi possível salvar agora. O último arquivo válido foi preservado.", 5.0)

func _load_game() -> void:
    var restored: Dictionary = SAVE_STORE.read()
    if restored.is_empty():
        return
    var cfg: ConfigFile = restored["config"]
    if bool(restored["recovered"]):
        rescue_notice = "Salvamento anterior recuperado com segurança."
    ghost_phase=clampi(int(cfg.get_value("save","ghost_phase",0)),0,5)
    activity_paid = cfg.get_value("save","activity_paid",{})
    var saved_checkpoints: Variant=cfg.get_value("save","practice_checkpoints",{})
    practice_checkpoints=saved_checkpoints if saved_checkpoints is Dictionary else {}
    var saved_mastery: Variant=cfg.get_value("save","practice_mastery",{})
    practice_mastery=saved_mastery if saved_mastery is Dictionary else {}
    practice_commendation=bool(cfg.get_value("save","practice_commendation",false))
    expansion_done = cfg.get_value("save","expansion_done",{})
    driving_completed = bool(cfg.get_value("save", "driving_completed", false))
    driving_best_pace=clampi(int(cfg.get_value("save","driving_best_pace",-1)),-1,100)
    driving_controlled_arrival=bool(cfg.get_value("save","driving_controlled_arrival",false))
    var saved_rehearsal: Variant=cfg.get_value("save","osvaldo_rehearsal_progress",{})
    osvaldo_rehearsal_progress=saved_rehearsal if saved_rehearsal is Dictionary else {}
    osvaldo_rehearsal_best=clampi(int(cfg.get_value("save","osvaldo_rehearsal_best",-1)),-1,100)
    stage = clampi(int(cfg.get_value("save", "stage", 0)), 0, 12)
    day = maxi(1, int(cfg.get_value("save", "day", 1)))
    money = int(cfg.get_value("save", "money", 3500))
    reputation = clampi(int(cfg.get_value("save", "reputation", 55)), 0, 100)
    compliance = clampi(int(cfg.get_value("save", "compliance", 65)), 0, 100)
    reserved_plot = bool(cfg.get_value("save", "reserved_plot", false))
    clock_minutes = float(cfg.get_value("save", "clock", 480.0))
    rooms.load_state(cfg)
    burial_queue.load_state(cfg)
    var saved_map_version: int = int(cfg.get_value("save", "map_version", 0))
    if str(cfg.get_value("save", "current_room", "")) == "biblioteca":
        player.global_position = rooms.safe_spawn()
        rescue_notice = "O Arquivo Legal mudou para o escritorio. Seu progresso foi mantido."
    elif saved_map_version != MAP_SAVE_VERSION:
        # Preserva a missao, os indicadores e o caixa, mas nao uma posicao
        # que poderia estar presa dentro de um novo edificio.
        player.global_position = SPAWN
        rescue_notice = "Mapa reorganizado! Posicao restaurada; seu progresso foi mantido."
    else:
        player.global_position = cfg.get_value("save", "position", SPAWN)
    _save_game()

func _ensure_valid_player_position() -> void:
    if not can_player_stand(player.global_position):
        player.global_position = nearest_safe_position(player.global_position)
        rescue_notice = "Personagem reposicionado em uma area segura."
        _save_game()

func _open_pause_menu() -> void:
    if dialogue_open or rooms.changing:
        return
    var menu_options: Array = [{"text":"Retomar expediente","action":"close"}]
    if rooms.inside():
        menu_options.append({"text":"Sair do predio","action":"leave_room"})
    menu_options.append({"text":"Consultar atlas municipal","action":"town_map"})
    menu_options.append({"text":"Caderno de Ofícios","action":"practice_caderno"})
    menu_options.append({"text":"Resgatar personagem","action":"rescue"})
    menu_options.append({"text":"Salvar e ir ao menu inicial","action":"menu_return"})
    _show("PAUSAR EXPEDIENTE","Os mortos podem esperar, mas Baltazar continua de olho nas contas.",menu_options)

func _rescue_player() -> void:
    # Resgate seguro: nao altera missao, dinheiro ou reputacao.
    if rooms.changing:
        return
    if dialogue_open:
        _close()
    player.virtual_direction = Vector2.ZERO
    player.velocity = Vector2.ZERO
    player.global_position = rooms.safe_spawn()
    _notify("Posição restaurada. Continue explorando!",2.5)
    _save_game()
    _refresh_ui()

func _open_caderno()->void:
    if dialogue_open or rooms.changing or is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer) or is_instance_valid(map_layer) or is_instance_valid(magazine_layer) or is_instance_valid(caderno_layer): return
    if is_instance_valid(burial_field) and burial_field.elapsed>=0.0: return
    dialogue_open=true
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    player.set_physics_process(false)
    caderno_layer=CanvasLayer.new()
    caderno_layer.name="PracticeCadernoLayer"
    caderno_layer.layer=91
    add_child(caderno_layer)
    caderno_view=CADERNO.new()
    caderno_view.name="PracticeCaderno"
    caderno_view.setup(MERITS.snapshot(self),practice_commendation,last_practice_task)
    caderno_layer.add_child(caderno_view)
    caderno_view.close_requested.connect(_close)
    caderno_view.locate_requested.connect(_caderno_locate)
    _refresh_ui()

func _caderno_locate(station: String)->void:
    if not is_instance_valid(caderno_view): return
    _close()
    _open_town_map()
    if is_instance_valid(map_view):
        map_view.select_station(station)

func _dismiss_caderno()->void:
    if not is_instance_valid(caderno_layer): return
    remove_child(caderno_layer)
    caderno_layer.queue_free()
    caderno_layer=null
    caderno_view=null
    player.set_physics_process(true)
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO

func _merit_result(id: String,before: Dictionary)->void:
    last_practice_task=id
    if is_instance_valid(merit_feedback):
        merit_feedback.present(MERITS.notice(id,before,MERITS.snapshot(self)))

func _open_town_map() -> void:
    if dialogue_open or rooms.changing or is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer) or is_instance_valid(magazine_layer) or is_instance_valid(map_layer):
        return
    if is_instance_valid(burial_field) and burial_field.elapsed>=0.0: return
    var guide: Dictionary=GUIDANCE.describe(self)
    var entries:=LANDMARKS.all(self,guide)
    dialogue_open=true
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    player.set_physics_process(false)
    map_layer=CanvasLayer.new()
    map_layer.name="MunicipalAtlasLayer"
    map_layer.layer=91
    add_child(map_layer)
    map_view=TOWN_MAP.new()
    map_view.name="TownMap"
    map_view.setup(entries,rooms.return_point if rooms.inside() else player.global_position,str(guide["world_id"]),rooms.room,navigation_id,burial_field.chapel_body_rect())
    map_layer.add_child(map_view)
    map_view.close_requested.connect(_close)
    map_view.pin_requested.connect(_set_navigation)
    _refresh_ui()

func _dismiss_town_map() -> void:
    if not is_instance_valid(map_layer): return
    remove_child(map_layer)
    map_layer.queue_free()
    map_layer=null
    map_view=null
    player.set_physics_process(true)
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO

func _set_navigation(id: String)->void:
    if not is_instance_valid(map_view): return
    if not id.is_empty() and LANDMARKS.by_id(LANDMARKS.all(self,GUIDANCE.describe(self)),id).is_empty(): return
    navigation_id=id
    _close()
    _refresh_ui()

func _clear_navigation()->void:
    navigation_id=""
    _refresh_ui()

func navigation_cue(guide: Dictionary)->String:
    var item:=LANDMARKS.by_id(LANDMARKS.all(self,guide),navigation_id)
    if item.is_empty(): return ""
    var name_value:=str(item["name"])
    if rooms.inside():
        return name_value+" · saia do interior"
    var offset:=Vector2(item["p"])-player.global_position
    return name_value+(" · próximo" if offset.length()<98.0 else " · "+GUIDANCE.direction(offset))

func _dismiss_magazine() -> void:
    if is_instance_valid(magazine_layer):
        remove_child(magazine_layer)
        magazine_layer.queue_free()
    magazine_layer = null
    magazine_view = null

func open_magazine(pages: Array, header: String, mode: String, first: int = 0) -> void:
    _close()
    dialogue_open = true
    player.virtual_direction = Vector2.ZERO
    player.velocity = Vector2.ZERO
    magazine_layer = CanvasLayer.new()
    magazine_layer.layer = 90
    add_child(magazine_layer)
    magazine_view = FUNERAL_MAGAZINE.new()
    magazine_view.setup(pages,header,mode,first)
    magazine_layer.add_child(magazine_view)
    magazine_view.action_requested.connect(_magazine_action)
    magazine_view.close_requested.connect(_close)
    _refresh_ui()

func _magazine_action(action: String) -> void:
    _close()
    _on_choice(action)

func _close() -> void:
    if is_instance_valid(merit_feedback): merit_feedback.reset()
    _dismiss_caderno()
    _dismiss_town_map()
    _dismiss_magazine()
    dialogue_open = false
    dialog_panel.visible = false

func _show(heading: String, body: String, choices: Array) -> void:
    if is_instance_valid(merit_feedback): merit_feedback.reset()
    _dismiss_caderno()
    _dismiss_town_map()
    _dismiss_magazine()
    dialogue_open = true
    dialog_panel.visible = true
    dialog_title.text = heading
    dialog_body.text = body
    _apply_dialogue_identity(DIALOGUE_CHARACTERS.resolve(heading),heading,"",PORTRAIT_EXPRESSIONS.infer(body))
    var body_scroll := dialog_panel.get_node("BodyScroll") as ScrollContainer
    var choice_scroll := dialog_panel.get_node("ChoicesScroll") as ScrollContainer
    body_scroll.scroll_vertical = 0
    choice_scroll.scroll_vertical = 0
    for child in options_box.get_children():
        options_box.remove_child(child)
        child.queue_free()
    var character: Dictionary = DIALOGUE_CHARACTERS.resolve(heading)
    var accent := Color(str(character.get("accent","#d8b882")))
    var illustrated: bool = DIALOGUE_ART.supports(str(character.get("id","")))
    for choice in choices:
        var btn := Button.new()
        btn.text = "%d · %s" % [options_box.get_child_count()+1,str(choice["text"])]
        btn.custom_minimum_size = Vector2(0, 51)
        btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        btn.add_theme_font_size_override("font_size", 17)
        btn.add_theme_color_override("font_color",Color("#f8e9d5"))
        btn.add_theme_color_override("font_hover_color",Color("#ffffff"))
        var normal := StyleBoxFlat.new()
        normal.bg_color = Color("#35283c")
        normal.border_color = accent.darkened(0.37)
        normal.set_border_width_all(2)
        normal.set_corner_radius_all(5)
        btn.add_theme_stylebox_override("normal",normal)
        var selected := normal.duplicate() as StyleBoxFlat
        selected.bg_color = accent.darkened(0.70)
        selected.border_color = accent
        btn.add_theme_stylebox_override("hover",selected)
        btn.add_theme_stylebox_override("pressed",selected)
        btn.add_theme_stylebox_override("focus",selected)
        if illustrated:
            # Texto permanece nativo: evita corte, permite teclado e toque.
            btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
            btn.add_theme_stylebox_override("normal",DIALOGUE_ART.answer_style())
            btn.add_theme_stylebox_override("hover",DIALOGUE_ART.answer_style(Color("#d7c8de")))
            btn.add_theme_stylebox_override("pressed",DIALOGUE_ART.answer_style(Color("#bda7d1")))
            btn.add_theme_stylebox_override("focus",DIALOGUE_ART.answer_style(Color("#eee0b8")))
        btn.pressed.connect(_on_choice.bind(str(choice["action"])))
        options_box.add_child(btn)

func _apply_dialogue_identity(actor: Dictionary, speaker: String, mood: String = "", expression: String = "") -> void:
    var has_actor: bool = not actor.is_empty()
    var identity: String = str(actor.get("id",""))
    var illustrated: bool = DIALOGUE_ART.supports(identity)
    dialog_frame.call("set_identity",actor)
    dialog_portrait.visible = has_actor
    dialog_role.visible = has_actor
    var new_frame: bool = DIALOGUE_ART.has_integrated_nameplate(identity)
    dialog_nameplate_art.visible = illustrated and not new_frame
    dialog_portrait_frame_art.visible = illustrated
    dialog_portrait_nameplate_text.visible = new_frame
    if new_frame:
        dialog_portrait_nameplate_text.text = str(actor.get("name",speaker))
    var speech_scroll := dialog_panel.get_node("BodyScroll") as ScrollContainer
    var choices_scroll := dialog_panel.get_node("ChoicesScroll") as ScrollContainer
    if has_actor:
        dialog_portrait.call("set_actor",speaker,mood,expression)
        dialog_title.add_theme_font_size_override("font_size",23)
        dialog_title.add_theme_color_override("font_color",Color(str(actor["accent"])).lightened(0.16))
        dialog_role.text = str(actor["role"]).to_upper()
        dialog_role.add_theme_color_override("font_color",Color(str(actor["accent"])))
    else:
        dialog_title.add_theme_font_size_override("font_size",23)
        dialog_title.add_theme_color_override("font_color",Color("#dfbd87"))
    if illustrated:
        dialog_portrait_frame_art.texture = DIALOGUE_ART.portrait(identity)
        dialog_nameplate_art.texture = DIALOGUE_ART.nameplate(identity)
        # Baltazar e Osvaldo ja possuem molduras no proprio retrato.
        # A arte antiga fica oculta apenas nesses dois casos.
        var integrated_frame: bool = bool(dialog_portrait.get("embedded_frame"))
        dialog_portrait_frame_art.visible = not integrated_frame
        # Madame Amalia: a moldura ilustrada pode cobrir o centro do busto.
        # Desenhar o retrato acima dela garante o rosto legivel, sem interferir
        # nos botoes e nas outras identidades.
        # O retrato fica ATRAS da moldura ornamental para nao tapar as rosas.
        dialog_portrait.z_index = 1
        if integrated_frame:
            dialog_portrait.position = Vector2(34,78)
            dialog_portrait.size = Vector2(204,204)
        else:
            dialog_portrait.position = Vector2(79,108)
            dialog_portrait.size = Vector2(117,119)
            if identity == "amalia":
                # Apenas a abertura interna da moldura, sem cobrir ornamentos.
                dialog_portrait.position = Vector2(79,105)
                dialog_portrait.size = Vector2(117,124)
        dialog_title.position = Vector2(344,25)
        dialog_title.size = Vector2(236,32)
        dialog_title.add_theme_font_size_override("font_size",19)
        dialog_title.add_theme_color_override("font_color",Color("#f8e8ca"))
        dialog_role.position = Vector2(611,51)
        dialog_role.size = Vector2(213,23)
        speech_scroll.position = Vector2(295,105)
        speech_scroll.size = Vector2(535,108)
        dialog_body.custom_minimum_size.x = 501.0
        choices_scroll.position = Vector2(294,234)
        choices_scroll.size = Vector2(561,123)
        options_box.custom_minimum_size.x = 531.0
    elif has_actor:
        dialog_portrait.z_index = 1
        dialog_portrait.position = Vector2(34,85)
        dialog_portrait.size = Vector2(118,132)
        dialog_title.position = Vector2(194,21)
        dialog_title.size = Vector2(502,35)
        dialog_role.position = Vector2(694,25)
        dialog_role.size = Vector2(156,27)
        speech_scroll.position = Vector2(191,92)
        speech_scroll.size = Vector2(667,125)
        dialog_body.custom_minimum_size.x = 625.0
        choices_scroll.position = Vector2(33,248)
        choices_scroll.size = Vector2(825,140)
        options_box.custom_minimum_size.x = 790.0
    else:
        dialog_title.position = Vector2(48,21)
        dialog_title.size = Vector2(755,35)
        speech_scroll.position = Vector2(33,92)
        speech_scroll.size = Vector2(825,125)
        dialog_body.custom_minimum_size.x = 782.0
        choices_scroll.position = Vector2(33,248)
        choices_scroll.size = Vector2(825,140)
        options_box.custom_minimum_size.x = 790.0
    speech_scroll.scroll_vertical = 0
    choices_scroll.scroll_vertical = 0

func _show_character(speaker: String, words: String, mood: String, choices: Array, expression: String = "") -> void:
    _show(speaker, words, choices)
    var actor: Dictionary = DIALOGUE_CHARACTERS.resolve(speaker)
    var chosen: String = expression if not expression.is_empty() else PORTRAIT_EXPRESSIONS.infer(words)
    _apply_dialogue_identity(actor,speaker,mood,chosen)

func _style(bg: Color, edge: Color) -> StyleBoxFlat:
    var st := StyleBoxFlat.new()
    st.bg_color = bg
    st.border_color = edge
    st.set_border_width_all(3)
    st.set_corner_radius_all(9)
    return st

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root := Control.new()
    layer.add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE

    shift_hud=SHIFT_HUD.new()
    shift_hud.name="ShiftHud"
    root.add_child(shift_hud)
    shift_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shift_hud.diary_requested.connect(_open_journal)
    shift_hud.map_requested.connect(_open_town_map)
    shift_hud.caderno_requested.connect(_open_caderno)
    shift_hud.navigation_clear_requested.connect(_clear_navigation)
    shift_hud.menu_requested.connect(_open_pause_menu)
    shift_hud.rescue_requested.connect(_rescue_player)
    status_label=shift_hud.status_label
    objective_label=shift_hud.objective_label
    prompt_label=shift_hud.prompt_label
    merit_feedback=MERIT_FEEDBACK.new()
    merit_feedback.name="MeritFeedback"
    root.add_child(merit_feedback)

    # Caixa ornamental como a de Jack: retrato, placa do nome, fala e escolhas.
    # O painel fica na base da tela; a parte superior do mundo continua visivel.
    dialog_panel = Panel.new()
    dialog_panel.name = "DialoguePanel"
    dialog_panel.anchor_left = 0.5
    dialog_panel.anchor_right = 0.5
    dialog_panel.anchor_top = 1.0
    dialog_panel.anchor_bottom = 1.0
    dialog_panel.offset_left = -447.0
    dialog_panel.offset_right = 447.0
    dialog_panel.offset_top = -425.0
    dialog_panel.offset_bottom = -15.0
    dialog_panel.visible = false
    dialog_panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
    root.add_child(dialog_panel)

    dialog_frame = DIALOGUE_FRAME.new()
    dialog_frame.name = "DialogueFrame"
    dialog_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dialog_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dialog_panel.add_child(dialog_frame)

    dialog_title = Label.new()
    dialog_title.name = "CharacterName"
    dialog_title.position = Vector2(194,21)
    dialog_title.size = Vector2(502,35)
    dialog_title.add_theme_font_size_override("font_size",23)
    dialog_title.add_theme_color_override("font_color",Color("#e1c392"))
    dialog_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dialog_panel.add_child(dialog_title)

    dialog_role = Label.new()
    dialog_role.name = "CharacterRole"
    dialog_role.position = Vector2(694,25)
    dialog_role.size = Vector2(156,27)
    dialog_role.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    dialog_role.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    dialog_role.add_theme_font_size_override("font_size",12)
    dialog_role.add_theme_color_override("font_color",Color("#d6b98a"))
    dialog_role.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dialog_panel.add_child(dialog_role)

    var body_scroll := ScrollContainer.new()
    body_scroll.name = "BodyScroll"
    body_scroll.position = Vector2(191,92)
    body_scroll.size = Vector2(667,125)
    body_scroll.follow_focus = true
    dialog_panel.add_child(body_scroll)
    dialog_body = Label.new()
    dialog_body.name = "DialogText"
    dialog_body.custom_minimum_size = Vector2(625,0)
    dialog_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    dialog_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialog_body.add_theme_font_size_override("font_size",18)
    dialog_body.add_theme_color_override("font_color",Color("#f3e4ce"))
    body_scroll.add_child(dialog_body)

    dialog_portrait = CLIENT_PORTRAIT.new()
    dialog_portrait.name = "ClientPortrait"
    dialog_portrait.position = Vector2(34,85)
    dialog_portrait.size = Vector2(118,132)
    dialog_portrait.visible = false
    dialog_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dialog_panel.add_child(dialog_portrait)
    dialog_portrait.z_index = 1

    # Ornamentos PNG acima do busto, sem capturar mouse ou toque.
    dialog_portrait_frame_art = TextureRect.new()
    dialog_portrait_frame_art.name = "PortraitFrameArt"
    dialog_portrait_frame_art.position = Vector2(22,60)
    dialog_portrait_frame_art.size = Vector2(224,235)
    dialog_portrait_frame_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    dialog_portrait_frame_art.stretch_mode = TextureRect.STRETCH_SCALE
    dialog_portrait_frame_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    dialog_portrait_frame_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dialog_portrait_frame_art.z_index = 2
    dialog_portrait_frame_art.visible = false
    dialog_panel.add_child(dialog_portrait_frame_art)

    dialog_nameplate_art = TextureRect.new()
    dialog_nameplate_art.name = "NameplateArt"
    dialog_nameplate_art.position = Vector2(298,0)
    dialog_nameplate_art.size = Vector2(272,100)
    dialog_nameplate_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    dialog_nameplate_art.stretch_mode = TextureRect.STRETCH_SCALE
    dialog_nameplate_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
    dialog_nameplate_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dialog_nameplate_art.z_index = 2
    dialog_nameplate_art.visible = false
    dialog_panel.add_child(dialog_nameplate_art)

    # Lote 2: nomes aplicados por codigo, sobre a placa vazia do proprio PNG.
    # Sem desenhar texto no arquivo de arte e sem bloquear mouse/toque.
    dialog_portrait_nameplate_text = Label.new()
    dialog_portrait_nameplate_text.name = "PortraitNameplateText"
    dialog_portrait_nameplate_text.position = Vector2(48, 245)
    dialog_portrait_nameplate_text.size = Vector2(171, 27)
    dialog_portrait_nameplate_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    dialog_portrait_nameplate_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    dialog_portrait_nameplate_text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    dialog_portrait_nameplate_text.clip_text = true
    dialog_portrait_nameplate_text.add_theme_font_size_override("font_size",12)
    dialog_portrait_nameplate_text.add_theme_color_override("font_color",Color("#34212d"))
    dialog_portrait_nameplate_text.add_theme_color_override("font_shadow_color",Color("#f8e7cb"))
    dialog_portrait_nameplate_text.add_theme_constant_override("shadow_offset_x",1)
    dialog_portrait_nameplate_text.add_theme_constant_override("shadow_offset_y",1)
    dialog_portrait_nameplate_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dialog_portrait_nameplate_text.z_index = 3
    dialog_portrait_nameplate_text.visible = false
    dialog_panel.add_child(dialog_portrait_nameplate_text)

    dialog_title.z_index = 3
    dialog_role.z_index = 3
    body_scroll.z_index = 3

    var choices_scroll := ScrollContainer.new()
    choices_scroll.name = "ChoicesScroll"
    choices_scroll.position = Vector2(33,248)
    choices_scroll.size = Vector2(825,140)
    choices_scroll.follow_focus = true
    dialog_panel.add_child(choices_scroll)
    choices_scroll.z_index = 3
    options_box = VBoxContainer.new()
    options_box.name = "OptionsBox"
    options_box.custom_minimum_size = Vector2(790,0)
    options_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    options_box.add_theme_constant_override("separation",5)
    choices_scroll.add_child(options_box)

    var touch_layer := CanvasLayer.new()
    touch_layer.name = "MobileControlsLayer"
    touch_layer.layer = 8
    add_child(touch_layer)
    mobile_hud = MOBILE_HUD.new()
    mobile_hud.name = "MobileHud"
    touch_layer.add_child(mobile_hud)
    mobile_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mobile_hud.connect("direction_changed",func(value: Vector2) -> void: player.virtual_direction = value)
    mobile_hud.connect("interact_requested",_try_interact)
    mobile_hud.connect("menu_requested",_open_pause_menu)
    mobile_hud.connect("journal_requested",_open_journal)
    mobile_hud.connect("map_requested",_open_town_map)
    mobile_hud.call("set_playable",not dialogue_open and not rooms.changing)

func _refresh_ui() -> void:
    if not is_instance_valid(shift_hud): return
    rooms.refresh_urn_display()
    var guide: Dictionary=GUIDANCE.describe(self)
    var mobile: bool=is_instance_valid(mobile_hud) and mobile_hud.touch_enabled
    var busy: bool=rooms.changing or is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer) or is_instance_valid(magazine_layer) or is_instance_valid(map_layer) or is_instance_valid(caderno_layer)
    var playable: bool=not dialogue_open and not busy and (not is_instance_valid(burial_field) or burial_field.elapsed<0.0)
    if is_instance_valid(mobile_hud): mobile_hud.set_playable(playable)
    var prompt: String=""
    if not dialogue_open and not busy:
        if location_hint_seconds>0.0:
            prompt=location_hint
        else:
            var near:=_near_station()
            var target: String=str(near.get("name",""))
            if str(near.get("id",""))=="osvaldo" and burial_queue.has_pending():
                target="Seu Osvaldo · serviço agendado" if WAKE.done(burial_queue.pending()) else "Seu Osvaldo · velório primeiro"
            if not near.is_empty() and not rooms.inside() and rooms.CATALOG.ROOMS.has(str(near["id"])):
                target="Entrar: "+target
            prompt=(("Interagir · " if mobile else "E · ")+target) if not near.is_empty() else ("Joystick · caminhar    Diário · próximo passo" if mobile else "WASD / setas · caminhar    E · interagir    M · atlas")
    shift_hud.present(self,guide,prompt,mobile,busy,dialogue_open)
    shift_hud.present_navigation(navigation_cue(guide) if not navigation_id.is_empty() else "",mobile,busy or dialogue_open)
    if is_instance_valid(burial_marker):
        burial_marker.visible=playable and bool(guide["has_target"]) and player.global_position.distance_to(guide.get("point",Vector2.INF))<=300.0
        if burial_marker.visible: burial_marker.position=guide["point"]


func is_walkable(world_position: Vector2) -> bool:
    if rooms.inside():
        return rooms.walkable(world_position)
    # Sem barreiras invisiveis nas areas transitaveis. Os blocos abrangem
    # somente o corpo da administracao e do galpao, nao suas entradas.
    if world_position.x < 58.0 or world_position.x > 3025.0:
        return false
    if world_position.y < -1660.0 or world_position.y > 2245.0:
        return false
    if world_position.x<1536.0 and world_position.y<92.0 and (world_position.x<650.0 or world_position.x>925.0) and world_position.y>=-100.0:
        return false
    if not is_instance_valid(burial_field) and Rect2(665,-335,230,135).has_point(world_position):
        return false
    if Rect2(196, 150, 418, 280).has_point(world_position):
        return false
    if Rect2(1138, 168, 286, 203).has_point(world_position):
        return false
    if is_instance_valid(burial_field) and burial_field.blocked(world_position):
        return false
    if WORLD_COLLISION.blocked(world_position):
        return false
    if EXPANSION.is_blocked(world_position):
        return false
    if BOUNDARY_LAYOUT.is_blocked(world_position):
        return false
    if GRAVE_LAYOUT.is_blocked(world_position):
        return false
    if DISTRICT_LAYOUT.is_blocked(world_position):
        return false
    if TREE_LAYOUT.is_blocked(world_position):
        return false
    return true




## Um pequeno disco nos pes, separado do sprite de 85 px.
func can_player_stand(p: Vector2) -> bool:
    if not is_walkable(p):
        return false
    for offset in [Vector2(9,0),Vector2(-9,0),Vector2(0,9),Vector2(0,-9),Vector2(6,6),Vector2(-6,6),Vector2(6,-6),Vector2(-6,-6)]:
        if not is_walkable(p+offset):
            return false
    if not rooms.inside() and is_instance_valid(cemetery_cat) and p.distance_to(cemetery_cat.global_position)<24.0:
        return false
    return true

func nearest_safe_position(p: Vector2) -> Vector2:
    if can_player_stand(p):
        return p
    for distance in [16.0,32.0,48.0,64.0,96.0,128.0]:
        for i in range(16):
            var candidate: Vector2 = p+Vector2.from_angle(float(i)*TAU/16.0)*distance
            if can_player_stand(candidate):
                return candidate
    return rooms.safe_spawn()

func _build_burial_marker() -> void:
    burial_marker=GUIDE_MARKER.new()
    burial_marker.name="IndicadorDeExpediente"
    add_child(burial_marker)

func is_b13_buried() -> bool:
    return burial_queue.is_done(BURIAL_QUEUE.INITIAL_ORDER)

func _start_osvaldo_work() -> void:
    var service: Dictionary = burial_queue.pending()
    if service.is_empty() or rooms.inside():
        return
    if not WAKE.done(service):
        _show("Seu Osvaldo","Primeiro o ultimo adeus. A capela fica atras do escritorio e da oficina, pelo portao norte.",[{"text":"Entendi","action":"close"},_osvaldo_rehearsal_option()])
        return
    _show("Seu Osvaldo","Chefe, nada de telinha! Pegue a pa e siga ao jazigo %s. Seis pazadas e um servico digno. O defunto nao tem pressa, mas o Baltazar tem planilha." % str(service["plot"]),[{"text":"Pegar a pa e trabalhar","action":"field_begin"},_osvaldo_rehearsal_option(),{"text":"Depois","action":"close"}])

func _osvaldo_rehearsal_option() -> Dictionary:
    return {"text":"Ofício de Osvaldo — "+("retomar ensaio" if not osvaldo_rehearsal_progress.is_empty() else "ensaiar na maquete"),"action":"osvaldo_rehearsal"}

func osvaldo_rehearsal_note() -> String:
    if osvaldo_rehearsal_best>=0:
        return "Ofício de Osvaldo: melhor ensaio %d%%." % osvaldo_rehearsal_best
    if not osvaldo_rehearsal_progress.is_empty():
        return "Ofício de Osvaldo: ensaio guardado."
    return "Ofício de Osvaldo: maquete de treinamento disponível com o coveiro."

func _start_osvaldo_rehearsal() -> void:
    if stage<1 or rooms.inside() or rooms.changing or is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer) or burial_field.elapsed>=0.0:
        return
    _close()
    dialogue_open=true
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    player.set_physics_process(false)
    burial_layer=CanvasLayer.new()
    burial_layer.layer=100
    add_child(burial_layer)
    osvaldo_rehearsal=BURIAL_MINIGAME.new()
    # Uma ordem fictícia isolada. Não entra na fila de sepultamentos.
    osvaldo_rehearsal.configure({"id":"rehearsal_osvaldo","plot":"MAQUETE","rehearsal":true,"progress":osvaldo_rehearsal_progress})
    burial_layer.add_child(osvaldo_rehearsal)
    osvaldo_rehearsal.progress_changed.connect(_save_osvaldo_rehearsal)
    osvaldo_rehearsal.finished.connect(_finish_osvaldo_rehearsal)
    _refresh_ui()

func _save_osvaldo_rehearsal(progress: Dictionary) -> void:
    osvaldo_rehearsal_progress=progress.duplicate(true)
    _save_game()

func _finish_osvaldo_rehearsal(success: bool,quality: int) -> void:
    if not is_instance_valid(osvaldo_rehearsal) or not is_instance_valid(burial_layer): return
    var merits_before:=MERITS.snapshot(self)
    if success:
        osvaldo_rehearsal_best=maxi(osvaldo_rehearsal_best,clampi(quality,0,100))
        osvaldo_rehearsal_progress.clear()
    else:
        osvaldo_rehearsal_progress=osvaldo_rehearsal.snapshot()
    burial_layer.queue_free()
    burial_layer=null
    osvaldo_rehearsal=null
    player.set_physics_process(true)
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    _save_game()
    var note: String="Ensaio guardado. A maquete estará pronta quando você voltar."
    if success:
        note="Ofício ensaiado: %d%%. Muito bem, chefe! Preparação, cuidado com o espaço e respeito à memória andam juntos." % quality
    note+="\n\nÉ uma representação simbólica do ofício, não um procedimento profissional. Nenhum jazigo, ordem, caixa ou atendimento foi alterado."
    var choices: Array=[_osvaldo_rehearsal_option(),{"text":"Voltar ao expediente","action":"close"}]
    if success: choices.append({"text":"Ver Caderno de Ofícios","action":"practice_caderno"})
    _show("Seu Osvaldo",note,choices)
    if success: _merit_result("osvaldo_rehearsal",merits_before)
    _refresh_ui()

func _offer_field_job() -> void:
    if burial_queue.has_pending() or not is_b13_buried():
        _close()
        return
    var id: String = burial_queue.next_available_plot(BURIAL_FIELD.plots(), ["B-13"])
    if not id.is_empty():
        _show("Seu Osvaldo","Temos outro atendimento fictício conferido pelo escritório: jazigo "+id+". Documentação e autorização registradas. Confira o código do jazigo e as placas dos jardins. Bora trabalhar antes que a terra cobre aluguel!",[{"text":"Aceitar ordem de serviço","action":"field_next"},{"text":"Depois","action":"close"}])
        return
    _show("Seu Osvaldo","Todos os jazigos disponíveis estão reservados ou ocupados! Até o além tem limite de lotação.",[{"text":"Voltar","action":"close"}])

func _create_field_job() -> void:
    if burial_queue.has_pending() or not is_b13_buried():
        _close()
        return
    var id: String = burial_queue.next_available_plot(BURIAL_FIELD.plots(), ["B-13"])
    if id.is_empty():
        _offer_field_job()
        return
    if burial_queue.enqueue("field_"+id,"Atendimento autorizado "+id,id,day,true,true):
        _save_game()
        _start_osvaldo_work()

func _burial_progress(progress: Dictionary, service_id: String) -> void:
    burial_queue.update_progress(service_id, progress)
    _save_game()

func _burial_finished(success: bool, quality: int, service_id: String) -> void:
    if is_instance_valid(burial_layer):
        burial_layer.queue_free()
    burial_layer = null
    player.set_physics_process(true)
    player.virtual_direction = Vector2.ZERO
    dialogue_open = false
    var registered: bool = false
    if success:
        registered = burial_queue.complete(service_id)
        if registered:
            reputation = mini(100, reputation + (5 if quality >= 90 else 2))
            compliance = mini(100, compliance + 2)
            if service_id.begins_with("field_"):
                money += 180
            if service_id.begins_with("case_"):
                rooms.complete_burial(service_id)
    _save_game()
    if registered:
        _notify("Sepultamento registrado! Seu Osvaldo aprovou o servico. Qualidade: %d%%" % quality, 4.0)
        $GravesLayer.queue_redraw()
    else:
        _notify("Servico guardado. Seu Osvaldo pode retomar as etapas depois.", 3.5)
    _refresh_ui()

func _start_driving() -> void:
    if is_instance_valid(driving_layer):
        return
    _close()
    dialogue_open = true
    player.set_physics_process(false)
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    driving_layer = CanvasLayer.new()
    driving_layer.layer = 100
    add_child(driving_layer)
    var backdrop := ColorRect.new()
    backdrop.color = NIGHT
    driving_layer.add_child(backdrop)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    driving_activity=preload("res://scripts/minigames/translado.gd").new()
    driving_activity.service_mode=driving_job
    backdrop.add_child(driving_activity)
    driving_activity.finished.connect(_driving_finished)

func _driving_finished(success: bool, bumps: int) -> void:
    if not is_instance_valid(driving_layer): return
    var merits_before:=MERITS.snapshot(self)
    var report: Dictionary=driving_activity.report(success) if is_instance_valid(driving_activity) else {}
    driving_layer.queue_free()
    driving_layer=null
    driving_activity=null
    player.set_physics_process(true)
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    if success and bool(report.get("arrived",false)):
        driving_best_pace=maxi(driving_best_pace,int(report.get("pace_percent",0)))
        driving_controlled_arrival=driving_controlled_arrival or bool(report.get("controlled_arrival",false))
    var balance: int = 0
    var trust: int = 0
    var comment: String = "Treino encerrado. Até o fantasma precisa praticar!"
    if driving_job:
        balance = (150 - mini(bumps, 8)*25) if success else -30
        trust = (5 if bumps == 0 else (2 if bumps == 1 else -4)) if success else -3
        money += balance
        reputation = clampi(reputation + trust,0,100)
        comment = "Bonito, chefe! Nem o Baltazar reclamou da viagem." if success and bumps < 2 else "Rapaz, desse jeito o próximo enterro será o da nossa reputação!"
    elif success:
        driving_completed = true
        comment = "Muito bem! O para-lama agradece. Agora tente um serviço de verdade."
    var evaluation: String=""
    if not report.is_empty():
        evaluation="\n\nPercurso: %d%% · ritmo cuidadoso: %d%%\nCombustível restante: %d%%" % [int(report["distance_percent"]),int(report["pace_percent"]),int(report["fuel"])]
        if success and bool(report["arrived"]):
            evaluation+="\nChegada: "+("controlada." if bool(report["controlled_arrival"]) else "reduza a velocidade antes da linha na próxima viagem.")
        evaluation+="\n\nAprendizado: atenção à rota e uma chegada tranquila ajudam a respeitar o serviço e a família. Os ritmos são parâmetros fictícios do arcade, não limites legais."
    _save_game()
    var choices: Array=[{"text":"Voltar ao expediente","action":"close"}]
    if not driving_job: choices.push_front({"text":"Repetir treino sem custos","action":"drive_training"})
    if success: choices.append({"text":"Ver Caderno de Ofícios","action":"practice_caderno"})
    _show("Seu Osvaldo",comment+"\nImpactos: %d | Caixa: R$ %d | Confiança: %+d" % [bumps,balance,trust]+evaluation,choices)
    if success: _merit_result("translado",merits_before)

func driving_note() -> String:
    if driving_best_pace < 0: return "Translado do Além: "+("treino anterior registrado." if driving_completed else "treine na garagem para conhecer a rota.")
    return "Translado do Além: melhor ritmo cuidadoso %d%% · chegada controlada %s." % [driving_best_pace,"registrada" if driving_controlled_arrival else "a praticar"]


func _expansion_note() -> String:
    for i in range(EXPANSION.ORDER.size()):
        var id: String=EXPANSION.ORDER[i]
        if not bool(expansion_done.get(id,false)):
            return "%d/4 • Próxima pista: %s — %s." % [i,ACTIVITY_CATALOG.ACTIVITIES[id]["title"],ACTIVITY_CATALOG.ACTIVITIES[id]["place"]]
    return "4/4 • Os registros retornaram à Casa da Memória."

func _expansion_offer(id: String) -> void:
    var item: Dictionary = ACTIVITY_CATALOG.ACTIVITIES[id]
    if not EXPANSION.available(id,expansion_done):
        var previous: String = EXPANSION.ORDER[EXPANSION.ORDER.find(id)-1]
        _show(str(item["title"]),"Primeiro conclua: "+str(ACTIVITY_CATALOG.ACTIVITIES[previous]["title"]),[{"text":"Voltar","action":"close"}])
        return
    var lead: String="Retomar" if practice_checkpoints.has(id) else ("Revisitar" if expansion_done.get(id,false) else "Aceitar missão")
    _show(str(item["title"]),str(item["intro"]),[{"text":lead,"action":"activity_start_"+id},{"text":"Depois","action":"close"}])

func _activity_menu() -> void:
    var options: Array = []
    for id in ACTIVITY_CATALOG.ACTIVITIES:
        var item: Dictionary = ACTIVITY_CATALOG.ACTIVITIES[id]
        var recorded:=MERITS.task_status(self,id)
        var suffix := " — ofício registrado" if bool(recorded["done"]) else (" — retomar" if bool(recorded["working"]) else "")
        options.append({"text":str(item["title"])+" | "+str(item["place"])+suffix,"action":"activity_start_"+id})
    options.push_front({"text":"Abrir Caderno de Ofícios","action":"practice_caderno"})
    options.append({"text":"Voltar","action":"close"})
    _show("Atividades de Santa Mortalha","Treine os desafios livremente. Uma recompensa por atividade remunerada por dia; maquetes de hospital e conservação são gratuitas. As missões principais e a capela continuam independentes.",options)

# Caderno opcional: progresso próprio, sem liberar automaticamente uma
# autorização, comprar produto ou alterar a campanha dos atendimentos.
func practice_note(id: String) -> String:
    var title: String=str(ACTIVITY_CATALOG.ACTIVITIES.get(id,{}).get("title",id))
    var record: Variant=practice_mastery.get(id)
    if record is Dictionary:
        var badge_text: String="Guardião das Lanternas." if id=="patrol" else ("Guardião dos Jardins." if id=="garden" else ("Florista das Memórias." if id=="flowers" else ("Mestre do Caixa Sombrio." if id=="finance" else ("Guardião da Frota." if id=="workshop" else "Ofício treinado."))))
        if id=="ceremony": badge_text="Guardião das Memórias."
        if id=="restore": badge_text="Restaurador das Lembranças."
        if id=="crypt": badge_text="Explorador da Necrópole."
        return title+" — melhor qualidade %d%%. " % clampi(int(record.get("best",0)),0,100)+badge_text
    if practice_checkpoints.has(id):
        return title+" — em andamento; retome pelo atendente."
    return title+" — disponível para treinar."

func _practice_commendation_ready() -> bool:
    return not practice_commendation and practice_mastery.has("stock") and practice_mastery.has("archive")

func practice_commendation_note() -> String:
    if practice_commendation:
        return "Primeiro Caderno de Ofícios — reconhecido por Baltazar."
    if _practice_commendation_ready():
        return "Primeiro Caderno de Ofícios — visite o Arquivo Legal do escritório para receber o reconhecimento."
    return "Primeiro Caderno de Ofícios — conclua os treinos de depósito e arquivo."

func _register_practice_commendation() -> void:
    if rooms.room!="office" or not _practice_commendation_ready():
        return
    practice_commendation=true
    reputation=mini(100,reputation+2)
    _save_game()
    _show("Baltazar — Primeiro Caderno de Ofícios","Gervásio confirmou que o depósito está organizado, e você aprendeu a reconhecer divergências no arquivo. Uma família não deveria ter de esperar por um corredor bloqueado ou um papel perdido! Santa Mortalha agradece.\n\nReconhecimento interno: +2 de reputação. Não substitui habilitações ou autorizações.",[{"text":"Voltar ao expediente","action":"close"}])

func _saved_practice(id: String) -> Dictionary:
    var state: Variant=practice_checkpoints.get(id,{})
    return state.duplicate(true) if state is Dictionary else {}

func _practice_checkpointed(data: Dictionary, id: String) -> void:
    if not id in SPECIAL_PRACTICES or not is_instance_valid(activity_layer):
        return
    practice_checkpoints[id]=data.duplicate(true)
    _save_game()

func _start_cremation_records() -> void:
    if rooms.room!="crematorio" or str(rooms.cremation_referral.get("status",""))!="reserved" or not bool(rooms.cremation_referral.get("urn_reserved",false)):
        return
    if is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer):
        return
    _close()
    dialogue_open=true
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    player.set_physics_process(false)
    activity_layer=CanvasLayer.new()
    activity_layer.layer=101
    add_child(activity_layer)
    var records := CREMATION_RECORDS.new()
    records.name="CremationRecords"
    records.setup(int(rooms.cremation_referral.get("record_step",0)),int(rooms.cremation_referral.get("record_mistakes",0)),str(rooms.cremation_referral.get("name","")),str(rooms.cremation_referral.get("urn","")))
    activity_layer.add_child(records)
    records.progressed.connect(rooms.cremation_record_progress)
    records.finished.connect(_cremation_records_finished)
    _refresh_ui()

func _cremation_records_finished(success: bool, quality: int) -> void:
    if not is_instance_valid(activity_layer):
        return
    var merits_before:=MERITS.snapshot(self)
    activity_layer.queue_free()
    activity_layer=null
    player.set_physics_process(true)
    rooms.cremation_operation_finished(success,quality)
    if success and bool(MERITS.task_status(self,"cremation_records")["done"]): _merit_result("cremation_records",merits_before)
    _refresh_ui()

func _start_ceremony_plan() -> void:
    if rooms.room!="chapel" or rooms.changing or is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer):
        return
    var order: Dictionary=burial_queue.pending()
    if not CEREMONY_PLANNER.DATA.editable(order): return
    _close()
    dialogue_open=true
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    player.set_physics_process(false)
    activity_layer=CanvasLayer.new()
    activity_layer.layer=101
    add_child(activity_layer)
    var planner: Control=CEREMONY_PLANNER.new()
    planner.name="CeremonyPlanner"
    planner.setup_order(order)
    planner.order_closed.connect(_ceremony_plan_closed)
    activity_layer.add_child(planner)
    _refresh_ui()

func _ceremony_plan_closed(save: bool,id: String,choices: Dictionary,baseline: Dictionary) -> void:
    if not is_instance_valid(activity_layer): return
    activity_layer.queue_free()
    activity_layer=null
    player.set_physics_process(true)
    if not save:
        _close()
        _notify("Rascunho descartado.",2.0)
    elif rooms.apply_ceremony_plan(id,choices,baseline):
        var ready: bool=WAKE.ready(burial_queue.pending())
        _show("Anselmo Velário","Preparativos registrados. "+("Agora receba a família pessoalmente." if ready else "Ainda faltam pedidos para conferir."),[{"text":"Voltar à capela","action":"close"}])
    else:
        _show("Anselmo Velário","A ordem mudou. Nenhum preparativo foi sobrescrito.",[{"text":"Voltar à capela","action":"close"}])
    _refresh_ui()

func _start_activity(id: String) -> void:
    if not ACTIVITY_CATALOG.ACTIVITIES.has(id) or is_instance_valid(activity_layer) or is_instance_valid(driving_layer) or is_instance_valid(burial_layer):
        return
    if id in EXPANSION.ORDER and not EXPANSION.available(id,expansion_done):
        _expansion_offer(id)
        return
    _close()
    dialogue_open = true
    player.virtual_direction=Vector2.ZERO
    player.velocity=Vector2.ZERO
    player.set_physics_process(false)
    activity_layer=CanvasLayer.new()
    activity_layer.layer=101
    add_child(activity_layer)
    var activity: Control
    if id=="ghost":
        activity=GHOST_ADVENTURE.new()
        activity.setup(ghost_phase)
        activity.phase_saved.connect(_ghost_phase_saved)
    elif id=="patrol":
        activity=NIGHT_PATROL.new()
        activity.name="NightPatrol"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="garden":
        activity=GARDEN_KEEPERS.new()
        activity.name="GardenKeepers"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="flowers":
        activity=FLORIST_WORKSHOP.new()
        activity.name="FloristWorkshop"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="finance":
        activity=BALTAZAR_LEDGER.new()
        activity.name="BaltazarLedger"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="restore":
        activity=MEMORIAL_RESTORATION.new()
        activity.name="MemorialRestoration"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="crypt":
        activity=CRYPT_ADVENTURE.new()
        activity.name="CryptAdventure"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="ceremony":
        activity=CEREMONY_PLANNER.new()
        activity.name="CeremonyPlanner"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="workshop":
        activity=FLEET_WORKSHOP.new()
        activity.name="FleetWorkshop"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="stock":
        activity=STOCK_WORKSHOP.new()
        activity.name="StockWorkshop"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="handoff":
        activity=HOSPITAL_HANDOFF.new()
        activity.name="HospitalHandoff"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="prep_bench":
        activity=PREP_BENCH.new()
        activity.name="PrepBench"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    elif id=="archive":
        activity=ARCHIVE_DESK.new()
        activity.name="ArchiveDesk"
        activity.setup(_saved_practice(id))
        activity.checkpointed.connect(_practice_checkpointed.bind(id))
    else:
        activity=ACTIVITY_GAME.new()
        activity.setup(id)
    activity_layer.add_child(activity)
    activity.finished.connect(_activity_finished.bind(id))
    if mobile_hud!=null:
        mobile_hud.call("set_playable",false)

func _activity_finished(success: bool, quality: int, id: String) -> void:
    if not is_instance_valid(activity_layer):
        return
    var merits_before:=MERITS.snapshot(self)
    activity_layer.queue_free()
    activity_layer=null
    player.set_physics_process(true)
    if success and id in EXPANSION.ORDER:
        expansion_done[id] = true
    if success and id=="ghost":
        ghost_phase=0
    if success:
        var previous:=MERITS.quality_saved(practice_mastery.get(id,{}))
        practice_mastery[id]={"best":maxi(clampi(quality,0,100),previous)}
        if id in SPECIAL_PRACTICES: practice_checkpoints.erase(id)
    var item: Dictionary=ACTIVITY_CATALOG.ACTIVITIES[id]
    var reward := 0
    if success and not bool(item.get("practice_only",false)) and int(activity_paid.get(id,-1))!=day:
        reward=int(round(float(item["reward"])*maxf(0.4,float(quality)/100.0)))
        activity_paid[id]=day
        money+=reward
        reputation=mini(100,reputation+1)
    _save_game()
    var summary := "Concluído! Qualidade %d%% | R$ %d" % [quality,reward] if success else ("Treino guardado. Retome pelo atendente ou diário." if id in SPECIAL_PRACTICES else "Treino encerrado.")
    if success and bool(item.get("practice_only",false)):
        summary="Treino concluído! Qualidade %d%% • sem cobrança ou recompensa financeira." % quality
    if success and id=="patrol":
        summary+="\nBaltazar: As luzes voltaram! Agora você é nosso Guardião das Lanternas. A escuridão que pague hora extra!"
    if success and id=="garden":
        summary+="\nOsvaldo: Caminhos livres, flores vivas e abóboras em casa. Você é nosso Guardião dos Jardins! Até o Baltazar veio admirar."
    if success and id=="flowers":
        summary+="\nMadame Amália: Você aprendeu a cuidar das memórias, não a empurrar adornos. Santa Mortalha reconhece sua habilidade: Florista das Memórias."
    if success and id=="finance":
        summary+="\nBaltazar: Você é o Mestre do Caixa Sombrio. Nem a morte justifica pagar um boleto duas vezes! O exercício foi encerrado sem alterar contratos."
    if success and id=="workshop":
        summary+="\nArquimedes: Você é o Guardião da Frota! A próxima aventura pode ser a pista de treino. Nenhum veículo ou serviço real foi liberado."
    if success and id=="restore":
        summary+="\nEudóxia: As três placas estão identificadas; a data de Nilo continua pendente. O símbolo das violetas aparece também na cripta a leste do Memorial. Você é nosso Restaurador das Lembranças."
    if success and id=="crypt":
        summary+="\nEudóxia: As lanternas revelaram a pista das violetas. Siga para o Viveiro, no jardim sudeste. Você é nosso Explorador da Necrópole!"
    if success and id=="ceremony":
        summary+="\nAnselmo: Guardião das Memórias! O carinho está em ouvir cada família. Nenhum atendimento foi alterado."
    if success:
        summary+="\nCaderno de ofícios atualizado. Nenhuma ordem de serviço foi liberada automaticamente."
    var choices: Array=[{"text":"Voltar ao expediente","action":"close"}]
    if success and id=="handoff" and rooms.room=="hospital":
        choices.push_front({"text":"Conversar com Penélope","action":"service_hospital_return"})
    if success and id=="prep_bench" and rooms.room=="preparo":
        choices.push_front({"text":"Conversar com Clotilde","action":"service_prep_return"})
    if success and id=="workshop":
        choices.push_front({"text":"Treinar translado (opcional)","action":"drive_training"})
    if success: choices.append({"text":"Ver Caderno de Ofícios","action":"practice_caderno"})
    _show(str(item["title"]),summary+"\n\n"+str(item["lesson"]),choices)
    if success: _merit_result(id,merits_before)

func _ghost_phase_saved(next_phase: int) -> void:
    ghost_phase=next_phase
    _save_game()
