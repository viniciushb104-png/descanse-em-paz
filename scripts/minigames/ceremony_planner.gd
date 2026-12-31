extends Control
## O mesmo planejador atende ensaios (Caderno de Ofícios) e rascunhos de
## ordens de serviço. Registrar decoração jamais recebe a família.
signal finished(success: bool, score: int)
signal checkpointed(data: Dictionary)
signal order_closed(save: bool, id: String, choices: Dictionary, baseline: Dictionary)
const UI=preload("res://scripts/minigames/practice_ui.gd")
const DATA=preload("res://scripts/systems/ceremony_plans.gd")
const WAKE=preload("res://scripts/systems/wake_ceremony.gd")
const DECOR=preload("res://scripts/world/chapel_decor.gd")
const PREVIEW=preload("res://scripts/minigames/ceremony_preview.gd")
const MUSIC=preload("res://scripts/systems/chapel_music.gd")
const LABELS := ["Flores","Iluminação","Música","Cadeiras","Homenagem"]
const NAMES := {
    "flowers":["Lírios","Rosas","Margaridas","Violetas"],
    "light":["Velas","Âmbar","Suave","Natural"],
    "music":["Piano","Órgão","Violino","Silêncio"],
    "chairs":["Fileiras","Semicírculo","Intimista"],
    "tribute":["Retrato","Carta","Objeto pessoal","Sem homenagem"]
}
var practice:=true
var level:=0
var order: Dictionary={}
var choices: Dictionary={}
var baseline: Dictionary={}
var category:=0
var accepted:=false
var ended:=false
var audition_on:=false
var zoomed:=false
var zoom_button: Button
const FOCUS_POINTS := [Vector2(575,263),Vector2(700,230),Vector2(960,350),Vector2(575,420),Vector2(575,187)]
const CATEGORY_TIPS := [
    "Respeite a preferência floral da família, não o preço do arranjo.",
    "A luz deve combinar com o ambiente solicitado e preservar a circulação.",
    "Música ou silêncio: a preferência da família orienta a escolha.",
    "Mantenha a circulação livre e os assentos voltados à despedida.",
    "A homenagem representa a história da pessoa, não uma obrigação."
]
var area: HBoxContainer
var status: Label
var title_label: Label
var story_label: Label
var coffin_label: Label
var progress_label: Label
var request_labels: Array[Label]=[]
var tabs: Array[Button]=[]
var option_buttons: Array[Button]=[]
var board: Control
var preview: Node2D
var review_button: Button
var clear_button: Button
var save_button: Button
var exit_button: Button
var listen_button: Button
var audio: AudioStreamPlayer

func setup(saved: Dictionary={}) -> void:
    practice=true
    level=clampi(int(saved.get("level",0)),0,DATA.REHEARSALS.size()-1)
    order=DATA.fixture(level)
    choices=DATA.sanitize(saved.get("choices",{}))
    category=clampi(int(saved.get("category",0)),0,4)
    accepted=bool(saved.get("accepted",false)) and checks().is_empty()
    if is_instance_valid(status): _refresh()

func setup_order(value: Dictionary) -> void:
    practice=false
    order=value.duplicate(true)
    baseline=WAKE.state(order).get("choices",{}).duplicate(true)
    choices=DATA.sanitize(baseline)
    category=0
    accepted=false
    if is_instance_valid(status): _refresh()

func snapshot() -> Dictionary:
    return {"level":level,"choices":choices.duplicate(true),"category":category,"accepted":accepted}

func checks() -> Array[String]:
    return DATA.missing(order,choices)

func select_category(index: int) -> void:
    if ended or index<0 or index>4: return
    category=index
    _refresh()

func select_option(index: int) -> void:
    if ended or accepted: return
    var key: String=WAKE.KEYS[category]
    if index<0 or index>=WAKE.OPTIONS[key].size(): return
    choices[key]=index
    if key=="music": _sync_audio()
    _refresh()
    if practice: checkpointed.emit(snapshot())

func clear_selection() -> void:
    if ended or accepted: return
    var key: String=WAKE.KEYS[category]
    choices.erase(key)
    if key=="music": _sync_audio()
    _refresh()
    if practice: checkpointed.emit(snapshot())

func review() -> bool:
    if ended: return false
    var missing: Array[String]=checks()
    if not missing.is_empty():
        var labels: Array[String]=[]
        for key in WAKE.KEYS:
            if str(WAKE.LABELS[key]) in missing: labels.append(LABELS[WAKE.KEYS.find(key)])
        status.text="Reveja: "+", ".join(labels)+"."
        status.add_theme_color_override("font_color",UI.GOLD)
        return false
    if not practice:
        _close_order(true)
        return true
    if not accepted:
        accepted=true
        _stop_audio()
        _refresh()
        if accepted: checkpointed.emit(snapshot())
        return true
    if level==DATA.REHEARSALS.size()-1:
        ended=true
        _stop_audio()
        finished.emit(true,100)
    else:
        level+=1
        order=DATA.fixture(level)
        choices.clear()
        category=0
        accepted=false
        _refresh()
        checkpointed.emit(snapshot())
    return true

func save_and_exit() -> void:
    if ended: return
    if not practice:
        _close_order(true)
        return
    ended=true
    _stop_audio()
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func cancel() -> void:
    if ended: return
    if practice: save_and_exit()
    else: _close_order(false)

func _close_order(save: bool) -> void:
    if ended: return
    ended=true
    _stop_audio()
    order_closed.emit(save,str(order.get("id","")),choices.duplicate(true),baseline.duplicate(true))

func _stop_audio() -> void:
    audition_on=false
    if is_instance_valid(audio):
        audio.stop()
        audio.stream=null

func _sync_audio() -> void:
    if not is_instance_valid(audio): return
    audio.stop()
    audio.stream=null
    var index:=int(choices.get("music",-1))
    if index<0 or index>=MUSIC.TRACKS.size():
        audition_on=false
        return
    if audition_on and DisplayServer.get_name()!="headless":
        audio.stream=MUSIC.TRACKS[index]
        audio.play()

func toggle_audition() -> void:
    if ended or accepted: return
    var index:=int(choices.get("music",-1))
    if index<0 or index>=MUSIC.TRACKS.size():
        _stop_audio()
    else:
        audition_on=not audition_on
        _sync_audio()
    _refresh()

func _notification(what: int) -> void:
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
        _stop_audio()
        if is_instance_valid(listen_button): _refresh()
    elif what==NOTIFICATION_EXIT_TREE:
        _stop_audio()

func _ready() -> void:
    texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    if order.is_empty(): setup()
    var layout:=UI.layout(self)
    title_label=UI.label("",27,UI.GOLD)
    layout.add_child(title_label)
    area=HBoxContainer.new()
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    area.add_theme_constant_override("separation",10)
    layout.add_child(area)
    var left:=_panel(Vector2(255,0))
    area.add_child(left)
    var info:=_column(left)
    info.add_child(UI.label("Pedido da família",21,UI.GOLD))
    story_label=UI.label("",16)
    info.add_child(story_label)
    coffin_label=UI.label("",16,UI.GOLD)
    info.add_child(coffin_label)
    info.add_child(HSeparator.new())
    for i in range(5):
        var line:=UI.label("",15)
        request_labels.append(line)
        info.add_child(line)
    var center:=VBoxContainer.new()
    center.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    center.add_theme_constant_override("separation",7)
    area.add_child(center)
    var header:=HBoxContainer.new()
    center.add_child(header)
    var caption:=UI.label("Maquete do salão",15,UI.MUTED)
    caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    header.add_child(caption)
    zoom_button=UI.button("Ampliar · Z",14,40)
    zoom_button.size_flags_horizontal=Control.SIZE_SHRINK_END
    zoom_button.custom_minimum_size.x=152
    zoom_button.pressed.connect(toggle_zoom)
    header.add_child(zoom_button)
    board=Control.new()
    board.custom_minimum_size=Vector2(0,280)
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.clip_contents=true
    center.add_child(board)
    var backdrop:=ColorRect.new()
    backdrop.color=Color("#110e19")
    board.add_child(backdrop)
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    preview=PREVIEW.new()
    board.add_child(preview)
    board.resized.connect(_fit_preview)
    var row:=HBoxContainer.new()
    row.add_theme_constant_override("separation",4)
    center.add_child(row)
    for i in range(5):
        var button:=UI.button(LABELS[i],14,44)
        button.toggle_mode=true
        button.pressed.connect(select_category.bind(i))
        row.add_child(button)
        tabs.append(button)
    var palette:=HBoxContainer.new()
    palette.add_theme_constant_override("separation",5)
    center.add_child(palette)
    for i in range(4):
        var option:=UI.button("",15,83)
        option.toggle_mode=true
        option.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
        option.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
        option.expand_icon=true
        option.add_theme_constant_override("icon_max_width",46)
        option.pressed.connect(select_option.bind(i))
        palette.add_child(option)
        option_buttons.append(option)
    var side:=_panel(Vector2(232,0))
    area.add_child(side)
    var actions:=_column(side)
    actions.add_child(UI.label("Anselmo Velário",20,UI.GOLD))
    actions.add_child(UI.picture(preload("res://assets/portraits/anselmo.png"),Vector2(0,60)))
    progress_label=UI.label("",18,UI.GREEN)
    actions.add_child(progress_label)
    status=UI.label("",16)
    status.size_flags_vertical=Control.SIZE_EXPAND_FILL
    actions.add_child(status)
    listen_button=UI.button("Ouvir música",16)
    listen_button.pressed.connect(toggle_audition)
    actions.add_child(listen_button)
    clear_button=UI.button("Limpar escolha",16)
    clear_button.pressed.connect(clear_selection)
    actions.add_child(clear_button)
    review_button=UI.button("Conferir",17)
    review_button.pressed.connect(review)
    actions.add_child(review_button)
    save_button=UI.button("Guardar e sair",16)
    save_button.pressed.connect(save_and_exit)
    actions.add_child(save_button)
    exit_button=UI.button("Sair sem salvar",16)
    exit_button.pressed.connect(cancel)
    actions.add_child(exit_button)
    layout.add_child(UI.label("Toque para escolher • 1–5: categoria • Q/W/E/R: opções • Z: ampliar • Enter: conferir • Esc: voltar",14,UI.MUTED))
    audio=AudioStreamPlayer.new()
    audio.volume_db=-15.0
    add_child(audio)
    _refresh()
    _fit_preview()

func _panel(min_size: Vector2) -> PanelContainer:
    var panel:=PanelContainer.new()
    panel.custom_minimum_size=min_size
    panel.add_theme_stylebox_override("panel",UI.style(UI.PANEL,Color("#775769"),10))
    return panel

func _column(panel: PanelContainer) -> VBoxContainer:
    var box:=VBoxContainer.new()
    box.add_theme_constant_override("separation",6)
    panel.add_child(box)
    return box

func toggle_zoom() -> void:
    if ended: return
    zoomed=not zoomed
    _fit_preview()

func _fit_preview() -> void:
    if not is_instance_valid(preview): return
    var factor:=minf(board.size.x/1152.0,board.size.y/648.0)
    if zoomed:
        factor*=1.65
        var extent:=Vector2(1152,648)*factor
        var position: Vector2=board.size*0.5-FOCUS_POINTS[category]*factor
        position.x=clampf(position.x,minf(0.0,board.size.x-extent.x),maxf(0.0,(board.size.x-extent.x)*0.5))
        position.y=clampf(position.y,minf(0.0,board.size.y-extent.y),maxf(0.0,(board.size.y-extent.y)*0.5))
        preview.position=position
    else:
        preview.position=(board.size-Vector2(1152,648)*factor)*0.5
    preview.scale=Vector2.ONE*factor
    zoom_button.text="Visão geral · Z" if zoomed else "Ampliar · Z"

func _icon(key: String,index: int) -> Texture2D:
    match key:
        "flowers": return DECOR.flower_texture(index)
        "light": return DECOR.light_texture(index)
        "music": return DECOR.music_texture(index)
        "chairs": return DECOR.seating_icon(index)
        "tribute":
            var tex:=DECOR.memorial_item_texture(order,index)
            return tex if tex!=null else DECOR.TRIBUTE_TABLE
    return null

func _refresh() -> void:
    if not is_instance_valid(status): return
    var id:=str(order.get("id",""))
    var memory: Dictionary=WAKE.FUNERAL_LORE.story(id)
    title_label.text="O Último Adeus  •  "+("Ensaio %d/%d" % [level+1,DATA.REHEARSALS.size()] if practice else "Ordem de serviço")
    story_label.text=str(order.get("customer","Família"))+"\n"+str(memory.get("memory",WAKE.profile(id)["story"]))
    coffin_label.text="Modelo registrado: "+str(order.get("coffin",{}).get("name","Serenidade"))
    var wanted: Array=WAKE.profile(id)["values"]
    for i in range(5):
        var key: String=WAKE.KEYS[i]
        var actual:=int(choices.get(key,-1))
        request_labels[i].text=LABELS[i]+": "+str(NAMES[key][wanted[i]])+"\n"+("Escolhido: "+str(NAMES[key][actual]) if actual>=0 else "A escolher")
        request_labels[i].add_theme_color_override("font_color",UI.GREEN if actual==wanted[i] else (UI.GOLD if actual>=0 else UI.MUTED))
        tabs[i].set_pressed_no_signal(i==category)
    var selected_key: String=WAKE.KEYS[category]
    for i in range(option_buttons.size()):
        var b:=option_buttons[i]
        b.visible=i<NAMES[selected_key].size()
        if not b.visible: continue
        b.text=NAMES[selected_key][i]
        b.icon=_icon(selected_key,i)
        b.disabled=accepted
        b.set_pressed_no_signal(choices.get(selected_key,-1)==i)
    preview.setup(order,choices)
    _fit_preview()
    progress_label.text="%d/5 escolhas" % choices.size()
    status.add_theme_color_override("font_color",UI.PAPER)
    status.text="Confira as preferências. A maquete só altera o salão após o registro." if not accepted else "Pedidos atendidos. "+WAKE.farewell_text(order)
    if not accepted: status.text=CATEGORY_TIPS[category]+("\nEnsaio sem custos." if practice else "\nRegistre para aplicar.")
    review_button.text=("Concluir ensaios" if level==DATA.REHEARSALS.size()-1 else "Próximo ensaio") if accepted else ("Conferir" if practice else "Conferir e registrar")
    save_button.text="Guardar e sair" if practice else "Guardar rascunho"
    exit_button.visible=not practice
    clear_button.visible=not accepted
    listen_button.visible=not accepted
    clear_button.disabled=accepted or not choices.has(selected_key)
    var index:=int(choices.get("music",-1))
    listen_button.disabled=accepted or index<0 or index>=MUSIC.TRACKS.size()
    listen_button.text="Parar música" if audition_on else "Ouvir música"

func _input(event: InputEvent) -> void:
    if ended or not event is InputEventKey or not event.pressed or event.echo: return
    var k: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
    if k>=KEY_1 and k<=KEY_5: select_category(k-KEY_1)
    elif k in [KEY_Q,KEY_W,KEY_E,KEY_R]: select_option([KEY_Q,KEY_W,KEY_E,KEY_R].find(k))
    elif k==KEY_Z: toggle_zoom()
    elif k==KEY_ENTER or k==KEY_KP_ENTER: review()
    elif k==KEY_ESCAPE: cancel()
    else: return
    get_viewport().set_input_as_handled()
