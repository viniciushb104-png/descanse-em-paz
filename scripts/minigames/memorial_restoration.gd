extends Control
## Oficina visual de identificação. Escolha a inscrição comprovada, não
## a mais bonita; os documentos fictícios não alteram jazigos efetivos.
signal finished(success: bool,score: int)
signal checkpointed(data: Dictionary)
const UI=preload("res://scripts/minigames/practice_ui.gd")
const DATA=preload("res://scripts/systems/memorial_folios.gd")
const ART=preload("res://scripts/minigames/necropole_art.gd")
var level:=0
var field:=0
var choices: Array[int]=[-1,-1,-1]
var accepted:=false
var ended:=false
var area: HBoxContainer
var status: Label
var title_label: Label
var story_label: Label
var sources_label: Label
var inscription_label: Label
var tabs: Array[Button]=[]
var options: Array[Button]=[]
var review_button: Button
var leave_button: Button
var board: Control

func setup(saved: Dictionary={}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.CASES.size()-1)
    field=clampi(int(saved.get("field",0)),0,2)
    choices=DATA.valid_choices(level,saved.get("choices",[]))
    accepted=bool(saved.get("accepted",false)) and DATA.correct(level,choices)
    if is_instance_valid(status): _refresh()

func snapshot() -> Dictionary:
    return {"level":level,"field":field,"choices":choices.duplicate(),"accepted":accepted}

func item() -> Dictionary:
    return DATA.CASES[level]

func select_field(index: int) -> void:
    if ended or accepted or index<0 or index>2: return
    field=index
    _refresh()

func select_option(index: int) -> void:
    if ended or accepted or index<0 or index>=3: return
    choices[field]=index
    _refresh()
    checkpointed.emit(snapshot())

func review() -> bool:
    if ended: return false
    if accepted:
        if level==DATA.CASES.size()-1:
            ended=true
            finished.emit(true,100)
        else:
            level+=1
            field=0
            choices=[-1,-1,-1]
            accepted=false
            _refresh()
            checkpointed.emit(snapshot())
        return true
    var missing:=DATA.missing(level,choices)
    if not missing.is_empty():
        status.text="Confira nas fontes: "+", ".join(missing)+". Não grave informação sem prova."
        status.add_theme_color_override("font_color",UI.GOLD)
        return false
    accepted=true
    _refresh()
    checkpointed.emit(snapshot())
    return true

func save_and_exit() -> void:
    if ended: return
    ended=true
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func _ready() -> void:
    texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    var root:=UI.layout(self)
    title_label=UI.label("",26,UI.GOLD)
    root.add_child(title_label)
    area=HBoxContainer.new()
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    area.add_theme_constant_override("separation",10)
    root.add_child(area)
    var left:=_panel(300,area)
    left.add_child(UI.label("Livro e fontes",21,UI.GOLD))
    left.add_child(UI.picture(ART.ART["folio"],Vector2(0,77)))
    story_label=UI.label("",16)
    left.add_child(story_label)
    sources_label=UI.label("",17,UI.PAPER)
    sources_label.size_flags_vertical=Control.SIZE_EXPAND_FILL
    left.add_child(sources_label)
    var center:=VBoxContainer.new()
    center.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    center.add_theme_constant_override("separation",5)
    area.add_child(center)
    center.add_child(UI.label("Prévia da placa • sem gravar até conferir",15,UI.MUTED))
    board=Control.new()
    board.custom_minimum_size=Vector2(0,240)
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    center.add_child(board)
    board.draw.connect(_paint)
    board.resized.connect(board.queue_redraw)
    var tab_row:=HBoxContainer.new()
    center.add_child(tab_row)
    for i in range(3):
        var b:=UI.button(DATA.FIELDS[i],17)
        b.toggle_mode=true
        b.pressed.connect(select_field.bind(i))
        tab_row.add_child(b)
        tabs.append(b)
    var options_row:=HBoxContainer.new()
    center.add_child(options_row)
    for i in range(3):
        var b:=UI.button("",17,64)
        b.toggle_mode=true
        b.pressed.connect(select_option.bind(i))
        options_row.add_child(b)
        options.append(b)
    var side:=_panel(255,area)
    side.add_child(UI.label("Dona Eudóxia",20,UI.GOLD))
    side.add_child(UI.picture(preload("res://assets/portraits/eudoxia.png"),Vector2(0,112)))
    inscription_label=UI.label("",17,UI.GREEN)
    side.add_child(inscription_label)
    status=UI.label("",16)
    status.size_flags_vertical=Control.SIZE_EXPAND_FILL
    side.add_child(status)
    review_button=UI.button("Conferir inscrição",17,49)
    review_button.pressed.connect(review)
    side.add_child(review_button)
    leave_button=UI.button("Guardar e sair",16)
    leave_button.pressed.connect(save_and_exit)
    side.add_child(leave_button)
    root.add_child(UI.label("Toque para selecionar • 1–3: campo • Q/W/E: opção • Enter: conferir • Esc: guardar",15,UI.MUTED))
    _refresh()

func _panel(width: int,parent: Control) -> VBoxContainer:
    var panel:=PanelContainer.new()
    panel.custom_minimum_size=Vector2(width,0)
    panel.add_theme_stylebox_override("panel",UI.style(UI.PANEL,Color("#775769"),10))
    parent.add_child(panel)
    var column:=VBoxContainer.new()
    column.add_theme_constant_override("separation",8)
    panel.add_child(column)
    return column

func _refresh() -> void:
    if not is_instance_valid(status): return
    title_label.text="O Memorial sem Nome  •  %d/%d — %s" % [level+1,DATA.CASES.size(),item()["name"]]
    story_label.text=item()["story"]
    sources_label.text="\n\n".join(item()["sources"])
    var count:=0
    for i in range(3):
        tabs[i].set_pressed_no_signal(i==field)
        tabs[i].disabled=accepted
        options[i].text=item()["choices"][field][i]
        options[i].disabled=accepted
        options[i].set_pressed_no_signal(choices[field]==i)
        if choices[i]>=0: count+=1
    inscription_label.text="%d/3 campos montados" % count
    status.add_theme_color_override("font_color",UI.PAPER)
    status.text=item()["note"] if accepted else "Cruze as fontes do livro. Se a informação não foi comprovada, deixe-a pendente."
    review_button.text=("Concluir memorial" if level==DATA.CASES.size()-1 else "Próxima placa") if accepted else "Conferir inscrição"
    board.queue_redraw()

func _paint() -> void:
    var size:=board.size
    board.draw_rect(Rect2(Vector2.ZERO,size),Color("#151220"))
    for i in range(7):
        board.draw_circle(size*0.5,110.0+float(i)*15.0,Color(0.37,0.20,0.40,0.025))
    var width:=minf(size.x-30,size.y-8)
    var plate:=Rect2((size-Vector2(width,width))*0.5,Vector2(width,width))
    ART.place(board,"plaque",plate)
    var font:=ThemeDB.fallback_font
    var text_lines: Array[String]=[]
    for i in range(3):
        text_lines.append(str(item()["choices"][i][choices[i]]) if choices[i]>=0 else "—")
    var font_size:=clampi(int(width*0.052),12,19)
    for i in range(3):
        var value:=text_lines[i]
        var text_width:=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
        var p:=plate.get_center()+Vector2(-text_width*0.5,width*(0.10+0.057*i))
        board.draw_string(font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("#f5dca9") if choices[i]>=0 else Color("#aa91a5"))
    ART.place(board,"violet",Rect2(plate.position+Vector2(width*0.73,width*0.65),Vector2(width*0.24,width*0.28)))

func _input(event: InputEvent) -> void:
    if ended or not event is InputEventKey or not event.pressed or event.echo: return
    var key: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
    if key in [KEY_1,KEY_2,KEY_3]: select_field(key-KEY_1)
    elif key in [KEY_Q,KEY_W,KEY_E]: select_option([KEY_Q,KEY_W,KEY_E].find(key))
    elif key in [KEY_ENTER,KEY_KP_ENTER]: review()
    elif key==KEY_ESCAPE: save_and_exit()
    else: return
    get_viewport().set_input_as_handled()
