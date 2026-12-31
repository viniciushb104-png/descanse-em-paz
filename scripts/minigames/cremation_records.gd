extends Control
## Atividade de rastreabilidade inteiramente ficcional. Não representa
## operações de equipamento, temperatura, tempos ou procedimentos técnicos.
signal progressed(step: int, mistakes: int)
signal finished(success: bool, score: int)
const STORY = preload("res://scripts/systems/cremation_story.gd")
const URNS = preload("res://scripts/systems/urn_catalog.gd")
const PORTRAIT_PATH := "res://assets/portraits/cinerio.png"
const CELESTE_MEMORIAL = preload("res://assets/interiors/chapel/portraits/celeste_luzia.png")
const CARD = preload("res://scripts/minigames/cremation_record_card.gd")
const ART = "res://assets/minigames/cremation/"
const ICONS = [preload("res://assets/minigames/cremation/identity_card.png"),preload("res://assets/minigames/cremation/tag.png"),preload("res://assets/minigames/cremation/envelope.png")]
const GOLD := Color("d7ad73")
const PAPER := Color("f5e6cf")
var step: int = 0
var mistakes: int = 0
var model_name: String = ""
var model_id: String = ""
var ended := false
var task_title: Label
var clue_label: Label
var feedback: Label
var count_label: Label
var cards: HBoxContainer
var target: Button
var stage_label: Label
var selected := -1
var buttons: Array[Button] = []

func setup(saved_step: int, saved_mistakes: int, urn_name: String, urn_id: String = "") -> void:
    step = clampi(saved_step,0,STORY.RECORDS.size())
    mistakes = maxi(0,saved_mistakes)
    model_name = urn_name
    model_id = urn_id

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.color=Color("1e1625")
    add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var margins := MarginContainer.new()
    add_child(margins)
    margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for edge in ["left","right","top","bottom"]:
        margins.add_theme_constant_override("margin_"+edge,22)
    var shell := VBoxContainer.new()
    shell.add_theme_constant_override("separation",8)
    margins.add_child(shell)
    var title := _label("CINZAS & CIA   •   LIVRO DE RASTREABILIDADE",26,GOLD)
    shell.add_child(title)
    count_label = _label("",18,PAPER)
    var docket := HBoxContainer.new()
    shell.add_child(docket)
    var folder := TextureRect.new()
    folder.texture=preload("res://assets/minigames/cremation/folder.png")
    folder.custom_minimum_size=Vector2(30,38)
    folder.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    folder.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    docket.add_child(folder)
    count_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    count_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    docket.add_child(count_label)
    var divider := HSeparator.new()
    shell.add_child(divider)
    var content := HBoxContainer.new()
    content.add_theme_constant_override("separation",22)
    content.size_flags_vertical=Control.SIZE_EXPAND_FILL
    shell.add_child(content)
    var sidebar := VBoxContainer.new()
    sidebar.custom_minimum_size=Vector2(262,0)
    content.add_child(sidebar)
    var portraits := HBoxContainer.new()
    portraits.name="Identidades"
    portraits.add_theme_constant_override("separation",8)
    sidebar.add_child(portraits)
    var cinerio: Texture2D = load(PORTRAIT_PATH) as Texture2D if ResourceLoader.exists(PORTRAIT_PATH) else null
    _portrait_card(portraits,"CinerioPortrait",cinerio,"SEU CINÉRIO")
    _portrait_card(portraits,"CelesteMemorial",CELESTE_MEMORIAL,"CELESTE LUZIA")
    var memory := HBoxContainer.new()
    sidebar.add_child(memory)
    var lamp := TextureRect.new()
    lamp.texture=preload("res://assets/interiors/crematory/refined/paper_lantern.png")
    lamp.custom_minimum_size=Vector2(45,64)
    lamp.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    lamp.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    memory.add_child(lamp)
    var note := _label("Celeste fazia lanternas de papel. Isadora ajudava a acendê-las na janela.",17,PAPER)
    note.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    memory.add_child(note)
    var urn_path := URNS.product_art(model_id)
    if not urn_path.is_empty() and ResourceLoader.exists(urn_path,"Texture2D"):
        var reserved := HBoxContainer.new()
        reserved.add_theme_constant_override("separation",8)
        sidebar.add_child(reserved)
        var urn := TextureRect.new()
        urn.name="ReservedUrn"
        urn.custom_minimum_size=Vector2(86,86)
        urn.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
        urn.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        urn.texture=load(urn_path) as Texture2D
        urn.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
        urn.mouse_filter=Control.MOUSE_FILTER_IGNORE
        reserved.add_child(urn)
        var urn_label := _label("URNA RESERVADA\n"+model_name,15,GOLD)
        urn_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        urn_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
        reserved.add_child(urn_label)
    var details := VBoxContainer.new()
    details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    details.add_theme_constant_override("separation",9)
    content.add_child(details)
    stage_label = _label("",16,GOLD)
    details.add_child(stage_label)
    task_title = _label("",25,GOLD)
    details.add_child(task_title)
    clue_label = _label("",19,PAPER)
    details.add_child(clue_label)
    cards = HBoxContainer.new()
    cards.size_flags_vertical=Control.SIZE_EXPAND_FILL
    cards.add_theme_constant_override("separation",10)
    details.add_child(cards)
    target = _button("ARQUIVAR E CONFERIR",true)
    target.name="LedgerTarget"
    target.icon=preload("res://assets/minigames/cremation/ledger.png")
    target.expand_icon=true
    target.add_theme_constant_override("icon_max_width",90)
    target.custom_minimum_size=Vector2(0,70)
    target.pressed.connect(confirm_selection)
    details.add_child(target)
    feedback = _label("Arraste uma ficha até o livro ou toque nela e depois em Conferir.",17,Color("e7bd8a"))
    feedback.custom_minimum_size=Vector2(0,48)
    details.add_child(feedback)
    var exit := _button("GUARDAR E VOLTAR AO EXPEDIENTE")
    shell.add_child(exit)
    exit.pressed.connect(func(): _finish(false))
    shell.add_child(_label("Simulação narrativa de identificação e registro • não representa procedimentos técnicos.",14,Color("bdadbd")))
    _refresh()

func _portrait_card(parent: HBoxContainer, node_name: String, tex: Texture2D, title: String) -> void:
    var card := VBoxContainer.new()
    card.add_theme_constant_override("separation",4)
    card.custom_minimum_size=Vector2(126,0)
    parent.add_child(card)
    var portrait := TextureRect.new()
    portrait.name=node_name
    portrait.custom_minimum_size=Vector2(126,135)
    portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    portrait.texture=tex
    portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
    card.add_child(portrait)
    var label := _label(title,15,GOLD)
    label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    card.add_child(label)

func _label(words: String, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text=words
    label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_font_size_override("font_size",font_size)
    label.add_theme_color_override("font_color",color)
    return label

func _button(words: String, drop_target := false, option := -1) -> Button:
    var button: Button = CARD.new() if drop_target or option>=0 else Button.new()
    if button is CARD:
        button.workshop=self
        button.index=option
        button.is_target=drop_target
    button.text=words
    button.custom_minimum_size=Vector2(0,56)
    button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    button.add_theme_font_size_override("font_size",18)
    for state in ["normal","hover","pressed","focus"]:
        var style := StyleBoxFlat.new()
        style.bg_color=Color("3b2a40") if state=="normal" else Color("5f414b")
        style.border_color=GOLD
        style.set_border_width_all(2 if state!="normal" else 1)
        style.set_corner_radius_all(8)
        style.content_margin_left=14
        style.content_margin_right=14
        button.add_theme_stylebox_override(state,style)
    return button

func _refresh() -> void:
    selected=-1
    var stages: Array[String]=[]
    for i in range(3):
        stages.append(("✓ " if i<step else "● " if i==step else "○ ")+["Identificação","Guarda","Destino"][i])
    stage_label.text="     ".join(stages)
    target.visible=step<STORY.RECORDS.size()
    count_label.text="Ordem CE-027   •   Celeste Luzia   •   Urna: "+model_name+"   •   Registros %d/%d" % [step,STORY.RECORDS.size()]
    for child in cards.get_children():
        cards.remove_child(child)
        child.queue_free()
    buttons.clear()
    if step>=STORY.RECORDS.size():
        task_title.text="CONFERÊNCIA CONCLUÍDA"
        clue_label.text="Os três registros estão vinculados à ordem. A lembrança está pronta para retornar à Umbra; nenhuma cobrança foi registrada nesta atividade."
        var finish := _button("ENCERRAR CONFERÊNCIA")
        finish.icon=preload("res://assets/minigames/cremation/stamp.png")
        finish.expand_icon=true
        finish.add_theme_constant_override("icon_max_width",104)
        cards.add_child(finish)
        buttons.append(finish)
        finish.pressed.connect(func(): _finish(true))
        finish.grab_focus()
        return
    var item: Dictionary = STORY.RECORDS[step]
    task_title.text=str(item["title"])
    clue_label.text=str(item["clue"])
    for i in item["options"].size():
        var button := _button("%d  •  %s" % [i+1,item["options"][i]],false,i)
        button.custom_minimum_size=Vector2(0,142)
        button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        button.icon=ICONS[step]
        button.expand_icon=true
        button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
        button.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
        button.add_theme_constant_override("icon_max_width",78)
        button.toggle_mode=true
        cards.add_child(button)
        buttons.append(button)
        button.pressed.connect(select_option.bind(i))

func select_option(index: int) -> void:
    if ended or step>=STORY.RECORDS.size() or index<0 or index>=buttons.size():
        return
    selected=index
    for i in buttons.size():
        buttons[i].set_pressed_no_signal(i==selected)
    feedback.text="Ficha selecionada. Confira no livro para validar o vínculo."

func confirm_selection() -> void:
    if selected<0:
        feedback.text="Escolha uma ficha ou arraste-a para o livro."
        return
    pick(selected)

func can_drop_record(data: Variant) -> bool:
    return not ended and step<STORY.RECORDS.size() and data is Dictionary and data.get("kind")=="cremation_record" and data.get("owner")==get_instance_id() and data.get("step")==step and data.get("index") is int and data["index"]>=0 and data["index"]<buttons.size()

func drop_record(data: Variant) -> void:
    if can_drop_record(data):
        select_option(int(data["index"]))
        confirm_selection()

func pick(option: int) -> void:
    if ended or step>=STORY.RECORDS.size():
        return
    var item: Dictionary=STORY.RECORDS[step]
    if option<0 or option>=item["options"].size():
        return
    if option!=int(item["correct"]):
        mistakes+=1
        progressed.emit(step,mistakes)
        feedback.text=["Compare o nome E o código da ordem.","Confira o vínculo da etiqueta com CE-027.","Verifique o destinatário e o local da entrega."][step]+" Tente outra vez."
        return
    step+=1
    progressed.emit(step,mistakes)
    feedback.text="Registro confirmado. A história permanece vinculada à sua identificação."
    _refresh()

func _finish(success: bool) -> void:
    if ended or (success and step!=STORY.RECORDS.size()):
        return
    ended=true
    finished.emit(success,clampi(100-mistakes*8,60,100) if success else 0)

func _unhandled_key_input(event: InputEvent) -> void:
    if not (event is InputEventKey) or not event.pressed or event.echo:
        return
    if event.keycode==KEY_ESCAPE:
        _finish(false)
    elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
        if step>=STORY.RECORDS.size(): _finish(true)
        else: confirm_selection()
    elif event.keycode>=KEY_1 and event.keycode<=KEY_3:
        var index: int=event.keycode-KEY_1
        if index<buttons.size() and step<STORY.RECORDS.size():
            select_option(index)
    else:
        return
    get_viewport().set_input_as_handled()
