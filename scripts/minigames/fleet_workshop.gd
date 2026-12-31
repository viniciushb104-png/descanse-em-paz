extends Control
## Triagem de seis pontos, ferramentas e medidor lúdico. Nenhuma
## operação técnica ou liberação de um veículo real é representada.
signal finished(success: bool, score: int)
signal checkpointed(data: Dictionary)
const DATA=preload("res://scripts/systems/workshop_cases.gd")
const UI=preload("res://scripts/minigames/practice_ui.gd")
const PORTRAIT=preload("res://assets/portraits/arquimedes.png")
const PUMPKIN=preload("res://scripts/systems/pumpkin_motion.gd")
const ART := {
    "classic":preload("res://assets/interiors/garage/parked_hearse.png"),
    "vigia":preload("res://assets/minigames/workshop/vigia.png"),
    "noite":preload("res://assets/minigames/workshop/noite.png"),
    "aurora":preload("res://assets/minigames/workshop/aurora.png"),
    "lamp":preload("res://assets/minigames/workshop/lamp.png"),
    "gauge":preload("res://assets/minigames/workshop/gauge.png"),
    "scanner":preload("res://assets/minigames/workshop/scanner.png"),
    "clipboard":preload("res://assets/minigames/workshop/clipboard.png"),
    "tag_ok":preload("res://assets/minigames/workshop/tag_ok.png"),
    "tag_hold":preload("res://assets/minigames/workshop/tag_hold.png")
}
const BAY=preload("res://assets/interiors/garage/architecture.webp")
const BENCH=preload("res://assets/interiors/garage/workbench.png")
const TOOLBOX=preload("res://assets/interiors/service_refined/garage_toolbox.png")
const SOUNDS := {
    "scan":preload("res://assets/audio/sfx/patrol/pulse.wav"),
    "ok":preload("res://assets/audio/sfx/patrol/lantern.wav"),
    "done":preload("res://assets/audio/sfx/patrol/gate.wav")
}
var level:=0
var zone:=0
var tool: String="lamp"
var observed: Array[int]=[]
var reports: Dictionary={}
var accepted:=false
var ended:=false
var assisted:=false
var sound_enabled:=true
var scanning:=false
var meter_clock:=0.0
var meter_value:=0.0
var clock:=0.0
var redraw_accumulator:=0.0
var area: HBoxContainer
var status: Label
var title_label: Label
var note_label: Label
var zone_label: Label
var clue_label: Label
var count_label: Label
var board: Control
var meter: Control
var meter_label: Label
var tool_buttons: Dictionary={}
var marker_buttons: Array[Button]=[]
var zone_buttons: Array[Button]=[]
var scan_button: Button
var ok_button: Button
var hold_button: Button
var report_row: HBoxContainer
var release_button: Button
var retain_button: Button
var decision_row: HBoxContainer
var next_button: Button
var assist_button: Button
var sound_button: Button
var audio: AudioStreamPlayer

func item() -> Dictionary:
    return DATA.CASES[level]

func _reset_vehicle() -> void:
    zone=0
    tool="lamp"
    observed.clear()
    reports.clear()
    accepted=false
    scanning=false
    meter_clock=0.0
    meter_value=0.0

func setup(saved: Dictionary = {}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.CASES.size()-1)
    _reset_vehicle()
    assisted=bool(saved.get("assisted",false))
    var selected_tool:=str(saved.get("tool","lamp"))
    if DATA.TOOLS.has(selected_tool): tool=selected_tool
    var z: Variant=saved.get("zone",0)
    if z is int and z>=0 and z<DATA.ZONES.size(): zone=z
    var raw: Variant=saved.get("observed",[])
    if raw is Array:
        for i in raw:
            if i is int and i>=0 and i<DATA.ZONES.size() and not i in observed:
                observed.append(i)
    var saved_reports: Variant=saved.get("reports",{})
    if saved_reports is Dictionary:
        for i in saved_reports:
            if i is int and i in observed and saved_reports[i] is bool and saved_reports[i]==bool(item()["clues"][i][1]):
                reports[i]=saved_reports[i]
    accepted=bool(saved.get("accepted",false)) and complete() and bool(saved.get("retained",false))==DATA.needs_review(level)
    if is_instance_valid(status): _refresh()

func snapshot() -> Dictionary:
    return {"level":level,"zone":zone,"tool":tool,"observed":observed.duplicate(),"reports":reports.duplicate(true),"accepted":accepted,"retained":DATA.needs_review(level) if accepted else false,"assisted":assisted}

func complete() -> bool:
    return reports.size()==DATA.ZONES.size()

func _editable() -> bool:
    return not ended and not accepted

func select_zone(i: int) -> void:
    if not _editable() or i<0 or i>=DATA.ZONES.size(): return
    if zone!=i:
        scanning=false
        zone=i
    _refresh()

func select_tool(id: String) -> void:
    if not _editable() or not DATA.TOOLS.has(id): return
    if tool!=id:
        scanning=false
        tool=id
    _refresh()

func target_center() -> float:
    return 0.38+float(level)*0.07 if zone==1 else 0.65-float(level)*0.04

func target_width() -> float:
    return 0.17-float(level)*0.018

func advance_meter(delta: float) -> void:
    if not scanning or not _editable(): return
    meter_clock+=clampf(delta,0.0,0.1)*1.55
    meter_value=1.0-absf(fmod(meter_clock,2.0)-1.0)
    if is_instance_valid(meter): meter.queue_redraw()

func meter_in_zone() -> bool:
    return absf(meter_value-target_center())<=target_width()

func _sound(id: String) -> void:
    if sound_enabled and is_instance_valid(audio) and DisplayServer.get_name()!="headless":
        audio.stream=SOUNDS[id]
        audio.play()

func _message(text: String,warning: bool=false) -> void:
    if not is_instance_valid(status): return
    status.text=text
    status.add_theme_color_override("font_color",Color("#f0aa98") if warning else UI.GREEN)

func _reveal() -> void:
    scanning=false
    if not zone in observed:
        observed.append(zone)
        checkpointed.emit(snapshot())
        _sound("scan")
    _refresh()
    _message("Pista registrada. Leia o resultado e classifique a área.")

func inspect() -> bool:
    if not _editable() or zone in reports: return false
    if zone in observed:
        _refresh()
        return true
    var station: Dictionary=DATA.ZONES[zone]
    if tool!=station["tool"]:
        _message("Nesta estação, use "+str(DATA.TOOLS[station["tool"]]["name"])+". Nenhum item foi alterado.",true)
        return false
    if not bool(station["timed"]) or assisted:
        _reveal()
        return true
    if not scanning:
        scanning=true
        meter_clock=0.0
        meter_value=0.0
        _refresh()
        _message("Capture o marcador quando passar pela faixa dourada. Pode tentar quantas vezes quiser.")
        return false
    if not meter_in_zone():
        _message("Ainda não! Aguarde o marcador entrar na faixa. Sem penalidade.",true)
        return false
    _reveal()
    return true

func classify(hold: bool) -> bool:
    if not _editable() or not zone in observed or zone in reports: return false
    if hold!=bool(item()["clues"][zone][1]):
        _message("Releia a pista: registre a situação observada, não faça reparos improvisados.",true)
        return false
    var old:=zone
    reports[old]=hold
    if not complete():
        for step in range(1,DATA.ZONES.size()+1):
            var next: int=(old+step)%DATA.ZONES.size()
            if not next in reports:
                zone=next
                break
    checkpointed.emit(snapshot())
    _sound("ok")
    _refresh()
    _message(str(DATA.ZONES[old]["name"])+(" encaminhado à revisão." if hold else " conferido.")+(" Decida sobre a liberação simulada." if complete() else " Continue pelos pontos restantes."))
    return true

func close_inspection(retain: bool) -> bool:
    if not _editable() or not complete(): return false
    if retain!=DATA.needs_review(level):
        _message("Há pendências: retenha o veículo no exercício." if DATA.needs_review(level) else "Todos os pontos do exercício foram conferidos. Não há pendência registrada.",true)
        return false
    accepted=true
    scanning=false
    checkpointed.emit(snapshot())
    _sound("done")
    _refresh()
    return true

func next_vehicle() -> void:
    if ended or not accepted: return
    if level==DATA.CASES.size()-1:
        ended=true
        finished.emit(true,100)
        return
    level+=1
    _reset_vehicle()
    checkpointed.emit(snapshot())
    _refresh()

func save_and_exit() -> void:
    if ended: return
    if accepted and level==DATA.CASES.size()-1:
        next_vehicle()
        return
    ended=true
    scanning=false
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func toggle_assist() -> void:
    if not _editable(): return
    assisted=not assisted
    if scanning and assisted: scanning=false
    _refresh()
    _message("Modo assistido: a captura é imediata, as pistas continuam necessárias." if assisted else "Modo manual: capture o marcador na faixa.")

func toggle_sound() -> void:
    sound_enabled=not sound_enabled
    if is_instance_valid(sound_button): sound_button.text="Som ✓" if sound_enabled else "Som ✕"
    if not sound_enabled and is_instance_valid(audio): audio.stop()

func _notification(what: int) -> void:
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
        if scanning:
            scanning=false
            _refresh()
            _message("Leitura pausada. Retome a inspeção quando voltar.")

func _button(text: String,parent: Node,callback: Callable,height: int=44) -> Button:
    var b:=UI.button(text,15,height)
    b.focus_mode=Control.FOCUS_NONE
    b.pressed.connect(callback)
    parent.add_child(b)
    return b

func _ready() -> void:
    var box:=UI.layout(self)
    title_label=UI.label("",24,UI.GOLD)
    box.add_child(title_label)
    area=HBoxContainer.new()
    area.add_theme_constant_override("separation",10)
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    box.add_child(area)
    var left:=VBoxContainer.new()
    left.custom_minimum_size=Vector2(205,0)
    left.add_theme_constant_override("separation",5)
    area.add_child(left)
    left.add_child(UI.label("FERRAMENTAS",17,UI.GOLD))
    for id in DATA.TOOL_ORDER:
        var b:=_button(str(DATA.TOOLS[id]["name"])+" · "+str(DATA.TOOLS[id]["key"]),left,select_tool.bind(id),58)
        b.icon=ART[id]
        b.expand_icon=true
        b.add_theme_constant_override("icon_max_width",43)
        tool_buttons[id]=b
    assist_button=_button("",left,toggle_assist,45)
    left.add_child(UI.label("O medidor é um desafio de fantasia. O modo assistido elimina a precisão de tempo.",13,UI.MUTED))
    var space:=Control.new()
    space.size_flags_vertical=Control.SIZE_EXPAND_FILL
    left.add_child(space)
    var bottom:=HBoxContainer.new()
    left.add_child(bottom)
    _button("Guardar e sair",bottom,save_and_exit)
    sound_button=_button("Som ✓",bottom,toggle_sound)
    sound_button.custom_minimum_size.x=70
    var center_box:=VBoxContainer.new()
    center_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    center_box.add_theme_constant_override("separation",5)
    area.add_child(center_box)
    count_label=UI.label("",15,UI.GOLD)
    center_box.add_child(count_label)
    board=Control.new()
    board.name="VehicleInspectionBoard"
    board.custom_minimum_size=Vector2(0,310)
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.clip_contents=true
    board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    board.mouse_filter=Control.MOUSE_FILTER_PASS
    center_box.add_child(board)
    board.draw.connect(_paint)
    board.resized.connect(_layout_marks)
    for i in range(DATA.ZONES.size()):
        var b:=_button(str(i+1),board,select_zone.bind(i),44)
        b.custom_minimum_size=Vector2(44,44)
        b.size=Vector2(44,44)
        b.tooltip_text=str(DATA.ZONES[i]["name"])
        marker_buttons.append(b)
    var grid:=GridContainer.new()
    grid.columns=3
    grid.add_theme_constant_override("h_separation",4)
    grid.add_theme_constant_override("v_separation",4)
    center_box.add_child(grid)
    for i in range(DATA.ZONES.size()):
        var b:=_button("",grid,select_zone.bind(i),45)
        zone_buttons.append(b)
    var right:=VBoxContainer.new()
    right.custom_minimum_size=Vector2(298,0)
    right.add_theme_constant_override("separation",5)
    area.add_child(right)
    var mentor:=HBoxContainer.new()
    mentor.add_child(UI.picture(PORTRAIT,Vector2(50,62)))
    note_label=UI.label("",15,UI.PAPER)
    note_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    mentor.add_child(note_label)
    right.add_child(mentor)
    right.add_child(HSeparator.new())
    zone_label=UI.label("",18,UI.GOLD)
    right.add_child(zone_label)
    clue_label=UI.label("",15,UI.PAPER)
    right.add_child(clue_label)
    meter_label=UI.label("",14,UI.MUTED)
    right.add_child(meter_label)
    meter=Control.new()
    meter.custom_minimum_size=Vector2(0,34)
    meter.mouse_filter=Control.MOUSE_FILTER_IGNORE
    right.add_child(meter)
    meter.draw.connect(_paint_meter)
    scan_button=_button("Inspecionar · Espaço",right,inspect,46)
    report_row=HBoxContainer.new()
    right.add_child(report_row)
    ok_button=_button("Conferido · C",report_row,classify.bind(false))
    hold_button=_button("Revisão · V",report_row,classify.bind(true))
    var spacer:=Control.new()
    spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
    right.add_child(spacer)
    decision_row=HBoxContainer.new()
    right.add_child(decision_row)
    release_button=_button("Liberar (treino)",decision_row,close_inspection.bind(false),48)
    retain_button=_button("Reter (treino)",decision_row,close_inspection.bind(true),48)
    next_button=_button("Próximo veículo",right,next_vehicle,46)
    status=UI.label("",15,UI.GREEN)
    status.custom_minimum_size.y=42
    box.add_child(status)
    audio=AudioStreamPlayer.new()
    audio.volume_db=-12
    add_child(audio)
    _refresh()
    _layout_marks()

func _input(event: InputEvent) -> void:
    if ended or not is_instance_valid(board): return
    if event is InputEventKey and event.pressed and not event.echo:
        var k: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
        if k>=KEY_1 and k<=KEY_6: select_zone(k-KEY_1)
        elif k in [KEY_Q,KEY_W,KEY_E,KEY_R]:
            select_tool(DATA.TOOL_ORDER[[KEY_Q,KEY_W,KEY_E,KEY_R].find(k)])
        else:
            match k:
                KEY_SPACE: inspect()
                KEY_C: classify(false)
                KEY_V: classify(true)
                KEY_L: close_inspection(false)
                KEY_H: close_inspection(true)
                KEY_ENTER,KEY_KP_ENTER: next_vehicle()
                KEY_A: toggle_assist()
                KEY_M: toggle_sound()
                KEY_ESCAPE: save_and_exit()
                _: return
        get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
    clock+=minf(delta,0.05)
    if scanning: advance_meter(delta)
    redraw_accumulator+=delta
    if redraw_accumulator>=0.08 and is_instance_valid(board):
        redraw_accumulator=0.0
        board.queue_redraw()

func _refresh() -> void:
    if not is_instance_valid(status): return
    title_label.text="OFICINA DA ÚLTIMA VIAGEM  •  %d/%d — %s" % [level+1,DATA.CASES.size(),item()["title"]]
    note_label.text=str(item()["intro"])
    count_label.text="Pontos registrados %d/%d   •   Pendências %d" % [reports.size(),DATA.ZONES.size(),reports.values().count(true)]
    zone_label.text="%d · %s" % [zone+1,DATA.ZONES[zone]["name"]]
    var read:=zone in observed
    clue_label.text=str(item()["clues"][zone][0]) if read else "Selecione a ferramenta e faça a leitura desta área."
    if zone in reports: clue_label.text+="\n"+("! Encaminhado à revisão." if reports[zone] else "✓ Conferido no treino.")
    for id in tool_buttons:
        var b: Button=tool_buttons[id]
        b.disabled=accepted
        b.add_theme_stylebox_override("normal",UI.style(Color("#634557") if tool==id else UI.PANEL,UI.GOLD if tool==id else Color("#776278"),6))
    for i in range(marker_buttons.size()):
        var state: String="!" if i in reports and reports[i] else ("✓" if i in reports else ("●" if i==zone else "○"))
        var color:=Color("#f5b96d") if i in reports and reports[i] else (UI.GREEN if i in reports else UI.GOLD)
        for b in [marker_buttons[i],zone_buttons[i]]:
            b.disabled=accepted
            b.add_theme_stylebox_override("normal",UI.style(Color("#584660") if i==zone else UI.PANEL,color,5))
        marker_buttons[i].text="%d%s" % [i+1,state]
        zone_buttons[i].text="%d %s %s" % [i+1,DATA.ZONES[i]["name"],state]
    assist_button.text="Captura assistida: "+("SIM" if assisted else "NÃO")+" · A"
    assist_button.disabled=accepted
    scan_button.disabled=accepted or read
    scan_button.text="Capturar leitura · Espaço" if scanning else "Inspecionar · Espaço"
    report_row.visible=not accepted and not complete()
    ok_button.disabled=not read or zone in reports
    hold_button.disabled=not read or zone in reports
    meter.visible=bool(DATA.ZONES[zone]["timed"]) and not read and not assisted and not accepted
    meter_label.visible=meter.visible
    meter_label.text="Faixa dourada: janela da captura fictícia"
    decision_row.visible=complete() and not accepted
    next_button.visible=accepted
    next_button.text="Concluir oficina" if level==DATA.CASES.size()-1 else "Próximo veículo · Enter"
    if accepted:
        _message(str(item()["reply"]))
    elif complete():
        _message("Todos os pontos registrados. Decida se o veículo do exercício fica retido.")
    else:
        _message("Toque nos pontos da frota (1–6), escolha a ferramenta e inspecione. Não é inspeção real.")
    board.queue_redraw()
    meter.queue_redraw()
    _layout_marks()

func _vehicle_rect() -> Rect2:
    var sz:=board.size
    var texture: Texture2D=ART[item()["art"]]
    var dims:=texture.get_size()
    var box_size:=Vector2(sz.x*0.9,sz.y*0.65)
    var fit:=dims*minf(box_size.x/dims.x,box_size.y/dims.y)
    return Rect2(Vector2((sz.x-fit.x)/2.0,sz.y*0.73-fit.y),fit)

func _mark_center(i: int) -> Vector2:
    var p: Vector2=DATA.ZONES[i]["point"]
    if i>=4: return board.size*p
    var r:=_vehicle_rect()
    return r.position+r.size*p

func _layout_marks() -> void:
    if not is_instance_valid(board) or board.size.x<50: return
    for i in range(marker_buttons.size()):
        var b:=marker_buttons[i]
        b.position=_mark_center(i)-Vector2(22,22)
        b.size=Vector2(44,44)
    board.queue_redraw()

func _paint() -> void:
    var sz:=board.size
    if sz.x<2 or sz.y<2: return
    board.draw_texture_rect(BAY,Rect2(Vector2.ZERO,sz),false)
    board.draw_rect(Rect2(Vector2.ZERO,sz),Color(0.08,0.04,0.13,0.18))
    board.draw_rect(Rect2(Vector2(3,3),sz-Vector2(6,6)),Color("#bc9b71"),false,2)
    var r:=_vehicle_rect()
    var foot:=Vector2(r.get_center().x,r.end.y-4)
    board.draw_set_transform(foot,0,Vector2(1,0.15))
    board.draw_circle(Vector2.ZERO,r.size.x*0.47,Color(0.06,0.04,0.1,0.65))
    board.draw_set_transform(Vector2.ZERO)
    board.draw_texture_rect(ART[item()["art"]],r,false)
    var bench:=Rect2(Vector2(15,sz.y*0.8),Vector2(sz.x-30,sz.y*0.16))
    board.draw_texture_rect(BENCH,bench,false)
    var clipboard_box:=Rect2(Vector2(sz.x*0.10,bench.position.y+3),Vector2(42,bench.size.y-7))
    board.draw_texture_rect(ART["clipboard"],clipboard_box,false)
    var toolkit_box:=Rect2(Vector2(sz.x*0.49,bench.position.y-5),Vector2(58,bench.size.y+5))
    board.draw_texture_rect(TOOLBOX,toolkit_box,false)
    var lamp_box:=Rect2(Vector2(sz.x*0.62,bench.position.y+8),Vector2(43,bench.size.y-16))
    board.draw_texture_rect(ART["lamp"],lamp_box,false)
    # Mascote original da Asas do Medo.
    PUMPKIN.draw_at(board,"asas_do_medo",Vector2(sz.x*0.9,bench.position.y+2),34,"voo",clock)
    if not accepted:
        var point:=_mark_center(zone)
        var tool_tex: Texture2D=ART[tool]
        var tool_size:=tool_tex.get_size()*minf(38.0/tool_tex.get_width(),38.0/tool_tex.get_height())
        var tool_pos:=Vector2(clampf(point.x+28,2,sz.x-tool_size.x-2),clampf(point.y-40,2,sz.y-tool_size.y-2))
        board.draw_texture_rect(tool_tex,Rect2(tool_pos,tool_size),false)
    if accepted:
        var id: String="tag_hold" if DATA.needs_review(level) else "tag_ok"
        var tex: Texture2D=ART[id]
        var dim:=tex.get_size()
        var size:=dim*(76.0/dim.y)
        board.draw_texture_rect(tex,Rect2(Vector2(r.end.x-size.x,r.position.y-4),size),false)
    elif scanning:
        var p:=_mark_center(zone)
        board.draw_arc(p,28.0+sin(clock*7)*3.0,0,TAU,40,Color("#e3be80"),2.0,true)

func _paint_meter() -> void:
    if not is_instance_valid(meter): return
    var rect:=Rect2(Vector2(3,7),Vector2(maxf(1,meter.size.x-6),21))
    meter.draw_rect(rect,Color("#362941"))
    meter.draw_rect(rect,Color("#93735e"),false,1.5)
    var left:=target_center()-target_width()
    var right:=target_center()+target_width()
    meter.draw_rect(Rect2(rect.position+Vector2(rect.size.x*left,0),Vector2(rect.size.x*(right-left),rect.size.y)),Color("#ac8850"))
    var x:=rect.position.x+rect.size.x*meter_value
    meter.draw_line(Vector2(x,rect.position.y-3),Vector2(x,rect.end.y+3),Color("#f8eed4"),4,true)
