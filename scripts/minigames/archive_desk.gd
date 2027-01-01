extends Control
## Conferência por comparação de campos e carimbo, sem perguntas avulsas.
## Fichas inteiramente fictícias, sem alterar ordens, autorizações ou estoque.
signal finished(success: bool, score: int)
signal checkpointed(data: Dictionary)
const DATA = preload("res://scripts/systems/archive_practice_data.gd")
const UI = preload("res://scripts/minigames/practice_ui.gd")
const FOLDER = preload("res://assets/minigames/archive/folder.png")
const PAPER_ART = preload("res://assets/minigames/archive/paper.png")
const OK_STAMP = preload("res://assets/minigames/archive/stamp_ok.png")
const HOLD_STAMP = preload("res://assets/minigames/archive/stamp_hold.png")
const BALT = preload("res://assets/portraits/expressions/baltazar_ironico.png")
var dossier:=0
var mistakes:=0
var marked: Array[Vector2i]=[]
var resolved:=false
var ended:=false
var area: HBoxContainer
var status: Label
var case_title: Label
var note: Label
var count: Label
var field_buttons: Array[Button]=[]
var ok_button: Button
var hold_button: Button
var next_button: Button
var cards: Array[VBoxContainer]=[]

func setup(saved: Dictionary = {}) -> void:
    dossier=clampi(int(saved.get("dossier",0)),0,DATA.CASES.size()-1)
    mistakes=clampi(int(saved.get("mistakes",0)),0,999)
    marked.clear()
    var raw: Variant=saved.get("marked",[])
    if raw is Array:
        for p in raw:
            if p is Vector2i and p.x>=0 and p.x<2 and p.y>=0 and p.y<DATA.FIELDS.size() and not p in marked:
                marked.append(p)
    resolved=bool(saved.get("resolved",false)) and _marks_match()

func snapshot() -> Dictionary:
    return {"dossier":dossier,"mistakes":mistakes,"marked":marked.duplicate(),"resolved":resolved}

func _marks_match() -> bool:
    var expected:=DATA.differences(dossier)
    if expected.size()!=marked.size():
        return false
    for p in expected:
        if not p in marked:
            return false
    return true

func mark(doc: int,field: int) -> void:
    if ended or resolved or doc<0 or doc>=2 or field<0 or field>=DATA.FIELDS.size():
        return
    var p:=Vector2i(doc,field)
    if p in marked:
        marked.erase(p)
    else:
        marked.append(p)
    _refresh_marks()
    _message("Marcados: %d. Compare cada valor com a ficha de referência." % marked.size())

func stamp(hold: bool) -> bool:
    if ended or resolved:
        return false
    var expected:=DATA.differences(dossier)
    if not _marks_match() or hold!=(not expected.is_empty()):
        mistakes+=1
        _message("Ainda não confere. Marque somente os campos divergentes e use o carimbo correspondente. Tente novamente.")
        UI.pulse(hold_button if hold else ok_button,false)
        if is_instance_valid(count):
            count.text=_counter()
        return false
    resolved=true
    _refresh_marks()
    _message(str(DATA.CASES[dossier]["lesson"]))
    UI.pulse(hold_button if hold else ok_button)
    return true

func next_dossier() -> void:
    if ended or not resolved:
        return
    if dossier==DATA.CASES.size()-1:
        ended=true
        finished.emit(true,clampi(100-mistakes*5,60,100))
        return
    dossier+=1
    marked.clear()
    resolved=false
    checkpointed.emit(snapshot())
    if is_instance_valid(area):
        _render()

func save_and_exit() -> void:
    if ended:
        return
    ended=true
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func _ready() -> void:
    var root:=UI.layout(self)
    root.add_child(UI.label("ARQUIVO LEGAL  •  O ARQUIVO DOS ESQUECIDOS",26,UI.GOLD))
    var mentor:=HBoxContainer.new()
    root.add_child(mentor)
    mentor.add_child(UI.picture(BALT,Vector2(60,60)))
    var context:=VBoxContainer.new()
    context.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    mentor.add_child(context)
    case_title=UI.label("",22,UI.GOLD)
    context.add_child(case_title)
    note=UI.label("",16)
    context.add_child(note)
    count=UI.label("",15,UI.MUTED)
    context.add_child(count)
    area=HBoxContainer.new()
    area.add_theme_constant_override("separation",12)
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    root.add_child(area)
    status=UI.label("",16,UI.GREEN)
    status.custom_minimum_size=Vector2(0,40)
    root.add_child(status)
    var toolbar:=HBoxContainer.new()
    toolbar.add_theme_constant_override("separation",8)
    root.add_child(toolbar)
    ok_button=UI.button("CONFERIDO [C]",18,48)
    ok_button.icon=OK_STAMP
    ok_button.expand_icon=true
    ok_button.add_theme_constant_override("icon_max_width",40)
    toolbar.add_child(ok_button)
    ok_button.pressed.connect(stamp.bind(false))
    hold_button=UI.button("PENDÊNCIA [P]",18,48)
    hold_button.icon=HOLD_STAMP
    hold_button.expand_icon=true
    hold_button.add_theme_constant_override("icon_max_width",40)
    toolbar.add_child(hold_button)
    hold_button.pressed.connect(stamp.bind(true))
    next_button=UI.button("Próximo dossiê",18,48)
    toolbar.add_child(next_button)
    next_button.pressed.connect(next_dossier)
    var exit:=UI.button("Guardar e voltar",16,48)
    toolbar.add_child(exit)
    exit.pressed.connect(save_and_exit)
    root.add_child(UI.label("Toque nos campos que não coincidem com a referência. Teclado: 1–4 na cópia A, 5–8 na cópia B, C/P para carimbar. Cópias didáticas, não procedimentos legais.",14,UI.MUTED))
    _render()

func _counter() -> String:
    return "Dossiê %d/%d  •  Revisões: %d  •  Cópias de treinamento" % [dossier+1,DATA.CASES.size(),mistakes]

func _message(words: String) -> void:
    if is_instance_valid(status):
        status.text=words

func _render() -> void:
    var item: Dictionary=DATA.CASES[dossier]
    case_title.text=str(item["title"])
    note.text="Baltazar: "+str(item["note"])
    count.text=_counter()
    for child in area.get_children():
        area.remove_child(child)
        child.queue_free()
    cards.clear()
    field_buttons.clear()
    _card("FICHA DE REFERÊNCIA",item["reference"],-1)
    _card("CÓPIA A",item["documents"][0],0)
    _card("CÓPIA B",item["documents"][1],1)
    _refresh_marks()
    _message(str(item["lesson"]) if resolved else "Marque os campos divergentes das cópias. Se todos coincidirem, não marque nada; carimbe Conferido.")

func _card(header: String,values: Array,doc: int) -> void:
    var panel:=PanelContainer.new()
    panel.add_theme_stylebox_override("panel",UI.style(Color("#4a3542") if doc<0 else Color("#31263a"),UI.GOLD,10))
    panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    panel.size_flags_stretch_ratio=1.0
    area.add_child(panel)
    var col:=VBoxContainer.new()
    col.add_theme_constant_override("separation",3)
    panel.add_child(col)
    cards.append(col)
    var head:=HBoxContainer.new()
    col.add_child(head)
    head.add_child(UI.picture(FOLDER if doc<0 else PAPER_ART,Vector2(36,36)))
    var lab:=UI.label(header,19,UI.GOLD)
    lab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    lab.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    head.add_child(lab)
    for i in range(DATA.FIELDS.size()):
        var field:=UI.label(str(DATA.FIELDS[i]),14,UI.MUTED)
        col.add_child(field)
        if doc<0:
            var block:=PanelContainer.new()
            block.add_theme_stylebox_override("panel",UI.style(Color("#f0dfbd"),Color("#b89b74"),7))
            block.custom_minimum_size=Vector2(0,42)
            col.add_child(block)
            var value:=UI.label(str(values[i]),18,Color("#3e2636"))
            value.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
            block.add_child(value)
        else:
            var button:=UI.button("",18,42)
            button.name="Doc%d_Field%d" % [doc,i]
            button.alignment=HORIZONTAL_ALIGNMENT_LEFT
            col.add_child(button)
            field_buttons.append(button)
            button.pressed.connect(mark.bind(doc,i))

func _refresh_marks() -> void:
    if not is_instance_valid(area):
        return
    var item: Dictionary=DATA.CASES[dossier]
    for doc in range(2):
        for f in range(DATA.FIELDS.size()):
            var id:=doc*DATA.FIELDS.size()+f
            if id>=field_buttons.size():
                continue
            var button:=field_buttons[id]
            var selected:=Vector2i(doc,f) in marked
            button.text=("◆  " if selected else "◇  ")+str(item["documents"][doc][f])
            button.add_theme_stylebox_override("normal",UI.style(Color("#71503e") if selected else UI.PANEL,Color("#f0c471") if selected else Color("#967454"),7))
            button.add_theme_stylebox_override("disabled",UI.style(Color("#71503e") if selected else Color("#2b342f"),Color("#e7bf79") if selected else Color("#93b6a1"),7))
            button.disabled=resolved
    ok_button.disabled=resolved
    hold_button.disabled=resolved
    next_button.disabled=not resolved
    next_button.text="Encerrar expediente" if dossier==DATA.CASES.size()-1 else "Próximo dossiê"

func _input(event: InputEvent) -> void:
    if ended or not event is InputEventKey or not event.pressed or event.echo:
        return
    if event.keycode>=KEY_1 and event.keycode<=KEY_8:
        var n:int=event.keycode-KEY_1
        mark(int(n/4),n%4)
    elif event.keycode==KEY_C:
        stamp(false)
    elif event.keycode==KEY_P:
        stamp(true)
    elif event.keycode==KEY_ESCAPE:
        save_and_exit()
    else:
        return
    get_viewport().set_input_as_handled()
