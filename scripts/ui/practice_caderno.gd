extends Control
## Caderno consultivo: nenhuma seleção inicia atividade, concede acesso ou muda o save.
signal close_requested
signal locate_requested(station: String)
const UI=preload("res://scripts/minigames/practice_ui.gd")
const MERITS=preload("res://scripts/systems/practice_merits.gd")
const ART=preload("res://scripts/ui/merit_art.gd")
var state: Dictionary={}
var commendation: bool=false
var selected:=0
var group_buttons: Array[Button]=[]
var group_icon: TextureRect
var group_title: Label
var group_progress: Label
var group_lesson: Label
var tasks: VBoxContainer
var bar: ProgressBar
var total_label: Label

func setup(records: Dictionary,recognized: bool,focus_task: String="")->void:
    state=records.duplicate(true)
    commendation=recognized
    for i in range(MERITS.GROUPS.size()):
        if focus_task in MERITS.GROUPS[i]["tasks"]: selected=i

func _ready()->void:
    var content:=UI.layout(self)
    var header:=HBoxContainer.new()
    content.add_child(header)
    var title:=UI.label("CADERNO DE OFÍCIOS",28,UI.GOLD)
    title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    header.add_child(title)
    var exit:=UI.button("Voltar ao expediente · C",17,48)
    exit.custom_minimum_size.x=265
    exit.size_flags_horizontal=Control.SIZE_SHRINK_END
    exit.pressed.connect(func(): close_requested.emit())
    header.add_child(exit)
    var overview:=MERITS.overview(state)
    total_label=UI.label("%d/%d ofícios registrados  •  %d/%d medalhões" % [overview["count"],overview["total"],overview["medals"],overview["all"]],19,UI.PAPER)
    content.add_child(total_label)
    var body:=HBoxContainer.new()
    body.size_flags_vertical=Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation",16)
    content.add_child(body)
    var list:=VBoxContainer.new()
    list.custom_minimum_size.x=330
    list.add_theme_constant_override("separation",5)
    body.add_child(list)
    for i in range(MERITS.GROUPS.size()):
        var group: Dictionary=MERITS.GROUPS[i]
        var count:=MERITS.group_count(group,state)
        var total: int=group["tasks"].size()
        var button:=UI.button(str(group["name"])+"\n%d/%d • %s" % [count,total,"Conquistado" if count==total else "A completar"],16,70)
        button.icon=ART.ICONS[group["id"]]
        button.expand_icon=true
        button.add_theme_constant_override("icon_max_width",54)
        button.alignment=HORIZONTAL_ALIGNMENT_LEFT
        button.pressed.connect(select_group.bind(i))
        list.add_child(button)
        group_buttons.append(button)
    var panel:=PanelContainer.new()
    panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    panel.add_theme_stylebox_override("panel",UI.style(Color("#2d2035"),Color("#a88864"),12))
    body.add_child(panel)
    var detail:=VBoxContainer.new()
    detail.add_theme_constant_override("separation",6)
    panel.add_child(detail)
    var group_header:=HBoxContainer.new()
    detail.add_child(group_header)
    group_icon=UI.picture(ART.ICONS["admin"],Vector2(100,100))
    group_header.add_child(group_icon)
    var words:=VBoxContainer.new()
    words.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    group_header.add_child(words)
    group_title=UI.label("",22,UI.GOLD)
    words.add_child(group_title)
    group_progress=UI.label("",17,UI.GREEN)
    words.add_child(group_progress)
    bar=ProgressBar.new()
    bar.custom_minimum_size=Vector2(0,12)
    bar.show_percentage=false
    bar.add_theme_stylebox_override("background",UI.style(Color("#201627"),Color("#655469"),1))
    bar.add_theme_stylebox_override("fill",UI.style(Color("#8ac2a0"),Color("#b9dfc0"),1))
    words.add_child(bar)
    group_lesson=UI.label("",16,UI.PAPER)
    words.add_child(group_lesson)
    tasks=VBoxContainer.new()
    tasks.size_flags_vertical=Control.SIZE_EXPAND_FILL
    tasks.add_theme_constant_override("separation",5)
    detail.add_child(tasks)
    var foot:=UI.label("Medalhões de fantasia: não são habilitações nem liberam serviços. "+("Primeiro Caderno reconhecido por Baltazar." if commendation else "Baltazar reconhece o primeiro Caderno após os treinos de estoque e arquivo."),14,UI.MUTED)
    content.add_child(foot)
    select_group(selected)

func select_group(index: int)->void:
    if index<0 or index>=MERITS.GROUPS.size(): return
    selected=index
    if not is_instance_valid(tasks): return
    var group: Dictionary=MERITS.GROUPS[index]
    var count:=MERITS.group_count(group,state)
    var total: int=group["tasks"].size()
    for i in range(group_buttons.size()):
        group_buttons[i].add_theme_stylebox_override("normal",UI.style(Color("#4b3b4d") if i==index else UI.PANEL,UI.GOLD if i==index else Color("#8e766c"),7))
    group_icon.texture=ART.ICONS[group["id"]]
    group_icon.modulate=Color.WHITE if count==total else Color(0.60,0.60,0.65)
    group_title.text=str(group["name"])
    group_progress.text="%d/%d · %s" % [count,total,"Medalhão conquistado" if count==total else "Medalhão a completar"]
    bar.max_value=total
    bar.value=count
    group_lesson.text=str(group["lesson"])
    for child in tasks.get_children():
        tasks.remove_child(child)
        child.queue_free()
    for id in group["tasks"]:
        var data:=MERITS.task_info(id)
        var result: Dictionary=state.get(id,{})
        var wrap:=PanelContainer.new()
        wrap.custom_minimum_size.y=59
        wrap.add_theme_stylebox_override("panel",UI.style(Color("#392b40"),Color("#739c83") if bool(result.get("done",false)) else Color("#756078"),5))
        tasks.add_child(wrap)
        var row:=HBoxContainer.new()
        wrap.add_child(row)
        var info:=VBoxContainer.new()
        info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        info.add_theme_constant_override("separation",1)
        row.add_child(info)
        info.add_child(UI.label(str(data["title"]),16,UI.PAPER))
        info.add_child(UI.label(str(result.get("status","A descobrir"))+" · "+str(data["place"]),13,UI.GREEN if bool(result.get("done",false)) else UI.MUTED))
        var locate:=UI.button("Localizar",15,43)
        locate.custom_minimum_size.x=118
        locate.size_flags_horizontal=Control.SIZE_SHRINK_END
        locate.tooltip_text=str(data["lesson"])
        locate.pressed.connect(_locate.bind(str(MERITS.DESTINATIONS[id])))
        row.add_child(locate)

func _locate(station: String)->void:
    locate_requested.emit(station)

func _input(event: InputEvent)->void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_C,KEY_ESCAPE]:
        get_viewport().set_input_as_handled()
        close_requested.emit()
