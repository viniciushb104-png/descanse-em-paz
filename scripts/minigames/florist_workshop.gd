extends Control
## Montagem livre em cinco espaços; valida a encomenda, não a estética pessoal.
signal finished(success: bool, score: int)
signal checkpointed(data: Dictionary)
const DRAG_BUTTON=preload("res://scripts/minigames/florist_drag_button.gd")
const DATA=preload("res://scripts/systems/florist_orders.gd")
const UI=preload("res://scripts/minigames/practice_ui.gd")
const PORTRAIT=preload("res://assets/portraits/anselmo.png")
const SOUND=preload("res://assets/audio/sfx/patrol/lantern.wav")
const ART := {
    "lily":preload("res://assets/minigames/florist/lily.png"),
    "rose":preload("res://assets/minigames/florist/rose.png"),
    "daisy":preload("res://assets/minigames/florist/daisy.png"),
    "violet":preload("res://assets/minigames/florist/violet.png"),
    "greenery":preload("res://assets/minigames/florist/greenery.png"),
    "ribbon":preload("res://assets/minigames/florist/ribbon.png"),
    "vase":preload("res://assets/minigames/florist/vase.png"),
    "bowl":preload("res://assets/minigames/florist/bowl.png"),
    "wreath":preload("res://assets/minigames/florist/wreath.png")
}
const STEM_IDS := ["lily","rose","daisy","violet","greenery"]
var level:=0
var base: String="none"
var stems: Array[String]=["","","","",""]
var bow:=false
var selected:=2
var accepted:=false
var ended:=false
var history: Array[Dictionary]=[]
var area: HBoxContainer
var status: Label
var title_label: Label
var story_label: Label
var request_label: Label
var cost_label: Label
var selection_label: Label
var board: Control
var base_button: Button
var bow_button: Button
var review_button: Button
var next_button: Button
var undo_button: Button
var remove_button: Button
var sound_button: Button
var slot_buttons: Array[Button]=[]
var palette: Array[Button]=[]
var audio: AudioStreamPlayer
var sound_enabled:=true
var shimmer:=0.0
var clock:=0.0

func order() -> Dictionary:
    return DATA.ORDERS[level]

func setup(saved: Dictionary = {}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.ORDERS.size()-1)
    _reset()
    var b: String=str(saved.get("base","none"))
    if DATA.BASES.has(b): base=b
    var raw: Variant=saved.get("stems",[])
    if raw is Array and raw.size()==5:
        for i in order()["slots"]:
            if raw[i] is String and DATA.FLOWERS.has(raw[i]):
                stems[i]=raw[i]
    bow=bool(saved.get("bow",false))
    var n:=int(saved.get("selected",selected))
    if n in order()["slots"]: selected=n
    accepted=bool(saved.get("accepted",false)) and checks().is_empty()
    if is_instance_valid(status): _refresh()

func _reset() -> void:
    base="none"
    stems=["","","","",""]
    bow=false
    accepted=false
    selected=2
    history.clear()

func snapshot() -> Dictionary:
    return {"level":level,"base":base,"stems":stems.duplicate(),"bow":bow,"selected":selected,"accepted":accepted}

func checks() -> Array[String]:
    return DATA.errors(level,base,stems,bow)

func total() -> int:
    return DATA.total(base,stems,bow)

func _editable() -> bool:
    return not ended and not accepted

func select_slot(i: int) -> void:
    if _editable() and i in order()["slots"]:
        selected=i
        _refresh()

func _remember() -> void:
    history.append(snapshot())
    if history.size()>60: history.pop_front()

func set_base(id: String) -> void:
    if not _editable() or not DATA.BASES.has(id) or id==base: return
    _remember()
    base=id
    _refresh()

func cycle_base() -> void:
    set_base(DATA.BASE_ORDER[(DATA.BASE_ORDER.find(base)+1)%DATA.BASE_ORDER.size()])

func place(id: String) -> void:
    if not _editable() or not DATA.FLOWERS.has(id) or not selected in order()["slots"] or stems[selected]==id: return
    _remember()
    stems[selected]=id
    var slots: Array=order()["slots"]
    var index:=slots.find(selected)
    for step in range(1,slots.size()+1):
        var next: int=slots[(index+step)%slots.size()]
        if stems[next].is_empty():
            selected=next
            break
    _refresh()

func can_drop_to(index: int,data: Variant) -> bool:
    if not _editable() or not index in order()["slots"] or not data is Dictionary:
        return false
    match str(data.get("kind","")):
        "palette": return DATA.FLOWERS.has(data.get("flower",""))
        "slot":
            var source: Variant=data.get("slot",-1)
            return source is int and source in order()["slots"] and source!=index and not stems[source].is_empty()
    return false

func drop_on_slot(index: int,data: Variant) -> void:
    if not can_drop_to(index,data): return
    if data["kind"]=="palette":
        select_slot(index)
        place(str(data["flower"]))
    else:
        var source: int=data["slot"]
        _remember()
        var previous:=stems[index]
        stems[index]=stems[source]
        stems[source]=previous
        selected=index
        _refresh()

func toggle_bow() -> void:
    if not _editable(): return
    _remember()
    bow=not bow
    _refresh()

func remove_stem() -> void:
    if not _editable() or not selected in order()["slots"] or stems[selected].is_empty(): return
    _remember()
    stems[selected]=""
    _refresh()

func undo() -> void:
    if not _editable() or history.is_empty(): return
    var previous: Dictionary=history.pop_back()
    base=previous["base"]
    stems.assign(previous["stems"])
    bow=previous["bow"]
    selected=previous["selected"]
    _refresh()

func approve() -> bool:
    if not _editable(): return false
    var errors:=checks()
    if not errors.is_empty():
        # Não cobra, não perde reputação e não consome estoque.
        if is_instance_valid(status):
            status.text=errors[0] + (" "+errors[1] if errors.size()>1 else "")
            status.add_theme_color_override("font_color",Color("#f0b0a1"))
        return false
    accepted=true
    shimmer=1.0
    if sound_enabled and is_instance_valid(audio) and DisplayServer.get_name()!="headless": audio.play()
    checkpointed.emit(snapshot())
    _refresh()
    return true

func next_order() -> void:
    if ended or not accepted: return
    if level==DATA.ORDERS.size()-1:
        ended=true
        finished.emit(true,100)
        return
    level+=1
    _reset()
    checkpointed.emit(snapshot())
    _refresh()

func save_and_exit() -> void:
    if ended: return
    if accepted and level==DATA.ORDERS.size()-1:
        next_order()
        return
    ended=true
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func toggle_sound() -> void:
    sound_enabled=not sound_enabled
    if is_instance_valid(sound_button): sound_button.text="Som ✓" if sound_enabled else "Som ✕"
    if not sound_enabled and is_instance_valid(audio): audio.stop()

func _ready() -> void:
    var box:=UI.layout(self)
    title_label=UI.label("",25,UI.GOLD)
    box.add_child(title_label)
    area=HBoxContainer.new()
    area.add_theme_constant_override("separation",10)
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    box.add_child(area)
    var left:=VBoxContainer.new()
    left.custom_minimum_size=Vector2(218,0)
    left.add_theme_constant_override("separation",5)
    area.add_child(left)
    left.add_child(UI.label("FLORES E MATERIAIS",16,UI.GOLD))
    for i in range(STEM_IDS.size()):
        var id: String=STEM_IDS[i]
        var b:=UI.button("%s · R$ %d" % [DATA.FLOWERS[id]["name"],DATA.FLOWERS[id]["cost"]],15,55)
        b.set_script(DRAG_BUTTON)
        b.configure(self,"palette",id)
        b.icon=ART[id]
        b.expand_icon=true
        b.add_theme_constant_override("icon_max_width",37)
        b.focus_mode=Control.FOCUS_NONE
        b.tooltip_text="Tecla "+["Q","W","E","R","T"][i]
        left.add_child(b)
        b.pressed.connect(place.bind(id))
        palette.append(b)
    base_button=UI.button("",15,48)
    base_button.focus_mode=Control.FOCUS_NONE
    base_button.pressed.connect(cycle_base)
    left.add_child(base_button)
    bow_button=UI.button("",15,44)
    bow_button.icon=ART["ribbon"]
    bow_button.expand_icon=true
    bow_button.add_theme_constant_override("icon_max_width",32)
    bow_button.focus_mode=Control.FOCUS_NONE
    bow_button.pressed.connect(toggle_bow)
    left.add_child(bow_button)
    var center_box:=VBoxContainer.new()
    center_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    center_box.add_theme_constant_override("separation",5)
    area.add_child(center_box)
    selection_label=UI.label("",15,UI.PAPER)
    center_box.add_child(selection_label)
    board=Control.new()
    board.name="CompositionBoard"
    board.custom_minimum_size=Vector2(0,318)
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    board.clip_contents=true
    board.mouse_filter=Control.MOUSE_FILTER_IGNORE
    center_box.add_child(board)
    board.draw.connect(_paint)
    board.resized.connect(board.queue_redraw)
    var slots:=HBoxContainer.new()
    slots.add_theme_constant_override("separation",4)
    center_box.add_child(slots)
    for i in range(5):
        var b:=UI.button(str(i+1),15,52)
        b.set_script(DRAG_BUTTON)
        b.configure(self,"slot","",i)
        b.focus_mode=Control.FOCUS_NONE
        b.pressed.connect(select_slot.bind(i))
        b.expand_icon=true
        b.add_theme_constant_override("icon_max_width",22)
        slot_buttons.append(b)
        slots.add_child(b)
    var edits:=HBoxContainer.new()
    center_box.add_child(edits)
    remove_button=UI.button("Retirar haste · Del",14,44)
    undo_button=UI.button("Desfazer · Z",14,44)
    for b in [remove_button,undo_button]:
        b.focus_mode=Control.FOCUS_NONE
        edits.add_child(b)
    remove_button.pressed.connect(remove_stem)
    undo_button.pressed.connect(undo)
    var side:=VBoxContainer.new()
    side.custom_minimum_size=Vector2(294,0)
    side.add_theme_constant_override("separation",6)
    area.add_child(side)
    var panel:=HBoxContainer.new()
    panel.add_child(UI.picture(PORTRAIT,Vector2(48,58)))
    var text:=UI.label("Anselmo\n“Escute antes de escolher.”",15,UI.GOLD)
    text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    panel.add_child(text)
    side.add_child(panel)
    story_label=UI.label("",15,UI.PAPER)
    side.add_child(story_label)
    request_label=UI.label("",15,UI.GOLD)
    side.add_child(request_label)
    side.add_child(HSeparator.new())
    cost_label=UI.label("",18,UI.GREEN)
    side.add_child(cost_label)
    var spacer:=Control.new()
    spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
    side.add_child(spacer)
    review_button=UI.button("Conferir encomenda",16,46)
    next_button=UI.button("Próxima encomenda",16,46)
    for b in [review_button,next_button]:
        b.focus_mode=Control.FOCUS_NONE
        side.add_child(b)
    review_button.pressed.connect(approve)
    next_button.pressed.connect(next_order)
    var bottom:=HBoxContainer.new()
    side.add_child(bottom)
    var exit_button:=UI.button("Guardar e sair",14,44)
    sound_button=UI.button("Som ✓",14,44)
    sound_button.custom_minimum_size.x=79
    for b in [exit_button,sound_button]:
        b.focus_mode=Control.FOCUS_NONE
        bottom.add_child(b)
    exit_button.pressed.connect(save_and_exit)
    sound_button.pressed.connect(toggle_sound)
    status=UI.label("",15,UI.GREEN)
    status.custom_minimum_size.y=43
    box.add_child(status)
    audio=AudioStreamPlayer.new()
    audio.stream=SOUND
    audio.volume_db=-12
    add_child(audio)
    _refresh()

func _input(event: InputEvent) -> void:
    if ended or not is_instance_valid(board): return
    if event is InputEventKey and event.pressed and not event.echo:
        var k: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
        if k>=KEY_1 and k<=KEY_5:
            select_slot(k-KEY_1)
        elif k in [KEY_Q,KEY_W,KEY_E,KEY_R,KEY_T]:
            place(STEM_IDS[[KEY_Q,KEY_W,KEY_E,KEY_R,KEY_T].find(k)])
        else:
            match k:
                KEY_B: cycle_base()
                KEY_F: toggle_bow()
                KEY_DELETE,KEY_BACKSPACE: remove_stem()
                KEY_Z: undo()
                KEY_ENTER,KEY_KP_ENTER:
                    if accepted: next_order()
                    else: approve()
                KEY_ESCAPE: save_and_exit()
                KEY_M: toggle_sound()
                _: return
        get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
    if shimmer<=0 or not is_instance_valid(board): return
    shimmer=maxf(0.0,shimmer-delta)
    clock+=delta
    board.queue_redraw()

func _refresh() -> void:
    if not is_instance_valid(status): return
    var item:=order()
    title_label.text="FLORES PARA A ETERNIDADE  •  %d/%d — %s" % [level+1,DATA.ORDERS.size(),item["title"]]
    story_label.text=str(item["speaker"])+": "+str(item["story"])
    request_label.text="PEDIDO\n"+str(item["request"])
    cost_label.text="Simulação: R$ %d / R$ %d\n%s" % [total(),item["budget"],"Acima do limite" if total()>int(item["budget"]) else "Dentro do limite"]
    cost_label.add_theme_color_override("font_color",Color("#f0a393") if total()>int(item["budget"]) else UI.GREEN)
    selection_label.text="Espaço %d selecionado · toque nas flores" % (selected+1) if not item["slots"].is_empty() else "Nenhuma composição solicitada"
    base_button.text="Base: %s · R$ %d  (B)" % [DATA.BASES[base]["name"],DATA.BASES[base]["cost"]]
    bow_button.text="Laço: "+("sim · R$ 3" if bow else "não · R$ 0")+" (F)"
    base_button.icon=ART.get(base,null)
    base_button.expand_icon=true
    base_button.add_theme_constant_override("icon_max_width",30)
    base_button.disabled=accepted
    bow_button.disabled=accepted
    for b in palette: b.disabled=accepted or item["slots"].is_empty()
    for i in range(slot_buttons.size()):
        var b:=slot_buttons[i]
        b.disabled=accepted or not i in item["slots"]
        b.text=("%s %d" % ["●" if selected==i and not accepted else "○",i+1]) if i in item["slots"] else "—"
        b.icon=ART.get(stems[i],null)
        b.tooltip_text=DATA.FLOWERS[stems[i]]["name"] if not stems[i].is_empty() else "Espaço vazio"
        b.add_theme_stylebox_override("normal",UI.style(Color("#634557") if selected==i and not accepted else UI.PANEL,UI.GOLD if selected==i else Color("#78637c"),5))
    remove_button.disabled=accepted or not selected in item["slots"] or stems[selected].is_empty()
    undo_button.disabled=accepted or history.is_empty()
    review_button.disabled=accepted
    next_button.disabled=not accepted
    next_button.text="Concluir jornada" if level==DATA.ORDERS.size()-1 else "Próxima encomenda"
    status.add_theme_color_override("font_color",UI.GREEN)
    status.text=str(item["reply"]) if accepted else "Toque no espaço e na haste, ou arraste. Teclado: 1–5, Q–T, B (base), F (laço). Revise antes de entregar."
    board.queue_redraw()

func _fit(id: String,box: Vector2) -> Vector2:
    var tex: Texture2D=ART[id]
    var size:=tex.get_size()
    return size*minf(box.x/size.x,box.y/size.y)

func _art(id: String,foot: Vector2,box: Vector2,angle: float=0.0) -> void:
    var size:=_fit(id,box)
    # Cada haste tem pivô inferior; a rotação acontece no ponto de encaixe.
    board.draw_set_transform(foot,angle)
    board.draw_texture_rect(ART[id],Rect2(-Vector2(size.x/2,size.y),size),false)
    board.draw_set_transform(Vector2.ZERO)

func _paint() -> void:
    var sz:=board.size
    if sz.x<2 or sz.y<2: return
    board.draw_rect(Rect2(Vector2.ZERO,sz),Color("#21172a"))
    board.draw_rect(Rect2(Vector2(4,4),sz-Vector2(8,8)),Color("#8d6b58"),false,2)
    var horizon:=sz.y*0.79
    board.draw_rect(Rect2(8,horizon,sz.x-16,sz.y-horizon-8),Color("#463039"))
    board.draw_line(Vector2(8,horizon),Vector2(sz.x-8,horizon),Color("#b68c63"),3)
    for i in range(6):
        var x:=sz.x*(float(i)+0.5)/6.0
        board.draw_line(Vector2(x,12),Vector2(x,horizon),Color(0.35,0.24,0.39,0.2),2)
    var center:=Vector2(sz.x*0.5,horizon+sz.y*0.07)
    var scale_factor:=minf(sz.x/480.0,sz.y/340.0)
    # Sombra discreta e mesa sempre abaixo dos recipientes.
    board.draw_set_transform(center,0,Vector2(1,0.24))
    board.draw_circle(Vector2.ZERO,96*scale_factor,Color(0.08,0.04,0.12,0.65))
    board.draw_set_transform(Vector2.ZERO)
    if base=="wreath":
        _art("wreath",center,Vector2(224,226)*scale_factor)
        var wreath_center:=center-Vector2(0,111)*scale_factor
        var angles: Array[float]=[-2.7,-2.15,-PI/2.0,-0.99,-0.44]
        for i in range(5):
            var angle: float=angles[i]
            var p:=wreath_center+Vector2.from_angle(angle)*75*scale_factor
            if not stems[i].is_empty():
                _art(stems[i],p,Vector2(57,84)*scale_factor,angle+PI/2.0)
            if selected==i and not accepted and i in order()["slots"]:
                board.draw_arc(p,11*scale_factor,0,TAU,24,UI.GOLD,2,true)
        if bow: _art("ribbon",center-Vector2(0,5)*scale_factor,Vector2(67,67)*scale_factor)
    else:
        var vessel_height:=112.0 if base=="vase" else (67.0 if base=="bowl" else 12.0)
        var mouth:=center-Vector2(0,vessel_height-9)*scale_factor
        for i in [0,4,1,3,2]:
            var offset:=float(i-2)
            var p:=mouth+Vector2(offset*(14 if base=="bowl" else 7),4)*scale_factor
            var tilt:=offset*0.27
            var height:=154.0-absf(offset)*25.0
            if not stems[i].is_empty():
                _art(stems[i],p,Vector2(100,height)*scale_factor,tilt)
            if selected==i and not accepted and i in order()["slots"]:
                var marker:=p+Vector2(sin(tilt),-cos(tilt))*height*scale_factor
                board.draw_arc(marker,8*scale_factor,0,TAU,24,UI.GOLD,2,true)
        if base!="none":
            _art(base,center,Vector2(142,vessel_height)*scale_factor)
        if bow: _art("ribbon",center-Vector2(0,vessel_height*0.26)*scale_factor,Vector2(60,60)*scale_factor)
    if shimmer>0:
        for i in range(9):
            var p:=center+Vector2.from_angle(float(i)*TAU/9.0+clock*0.8)*125*scale_factor-Vector2(0,90)*scale_factor
            board.draw_circle(p,2.5,Color(0.94,0.77,0.42,shimmer))
