extends Control
## Conciliação e planejamento por turno. Dados de treino, nunca
## lançamentos reais, pagamentos ou despesas do save de Santa Mortalha.
signal finished(success: bool, score: int)
signal checkpointed(data: Dictionary)
const DATA=preload("res://scripts/systems/baltazar_shifts.gd")
const UI=preload("res://scripts/minigames/practice_ui.gd")
const PORTRAITS := {
    "normal":preload("res://assets/portraits/expressions/baltazar_ironico.png"),
    "ok":preload("res://assets/portraits/expressions/baltazar_alegre.png"),
    "hold":preload("res://assets/portraits/expressions/baltazar_surpreso.png"),
    "error":preload("res://assets/portraits/expressions/baltazar_preocupado.png")
}
const AUDIO := {
    "ok":preload("res://assets/audio/sfx/patrol/lantern.wav"),
    "hold":preload("res://assets/audio/sfx/patrol/pulse.wav"),
    "done":preload("res://assets/audio/sfx/patrol/gate.wav")
}
const ART := {
    "envelope":preload("res://assets/minigames/finance/envelope.png"),
    "ledger":preload("res://assets/minigames/finance/ledger.png"),
    "receipt":preload("res://assets/minigames/finance/receipt.png"),
    "invoice":preload("res://assets/minigames/finance/invoice.png"),
    "haunted_bill":preload("res://assets/minigames/finance/haunted_bill.png"),
    "quill":preload("res://assets/minigames/finance/quill.png"),
    "coin_pouch":preload("res://assets/minigames/finance/coin_pouch.png"),
    "stamp_ok":preload("res://assets/minigames/finance/stamp_ok.png"),
    "stamp_hold":preload("res://assets/minigames/finance/stamp_hold.png")
}
var level:=0
var phase: String="reconcile"
var actions: Array[Dictionary]=[]
var doc_cursor:=0
var matched: Array[int]=[]
var pending: Array[int]=[]
var held_docs: Array[int]=[]
var selected:=0
var allocations: Array[int]=[]
var reserve:=0
var ended:=false
var sound_enabled:=true
var clock:=0.0
var effect_time:=0.0
var last_stamp: String=""
var title_label: Label
var status: Label
var area: HBoxContainer
var portrait: TextureRect
var doc_art: TextureRect
var stamp_art: TextureRect
var doc_label: Label
var counter: Label
var cash_label: Label
var available_label: Label
var reserve_label: Label
var row_buttons: Array[Button]=[]
var allocation_buttons: Array[Button]=[]
var match_button: Button
var review_button: Button
var pending_button: Button
var undo_button: Button
var close_button: Button
var sound_button: Button
var reserve_minus: Button
var reserve_plus: Button
var audio: AudioStreamPlayer

func shift() -> Dictionary:
    return DATA.SHIFTS[level]

func current_doc() -> Array:
    return shift()["docs"][doc_cursor] if doc_cursor<shift()["docs"].size() else []

func _reset_reconciliation() -> void:
    doc_cursor=0
    matched.clear()
    pending.clear()
    held_docs.clear()
    selected=0

func _reset_shift() -> void:
    phase="reconcile"
    actions.clear()
    _reset_reconciliation()
    allocations.clear()
    reserve=0
    last_stamp=""
    effect_time=0

func setup(saved: Dictionary = {}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.SHIFTS.size()-1)
    _reset_shift()
    var raw: Variant=saved.get("actions",[])
    if raw is Array:
        for item in raw:
            if not item is Dictionary or not _apply_action(item): break
            actions.append(item.duplicate(true))
    var pos: Variant=saved.get("selected",0)
    if pos is int and pos>=0 and pos<shift()["rows"].size(): selected=pos
    if reconciled() and str(saved.get("phase","reconcile")) in ["plan","accepted"]:
        phase="plan"
        var choices: Variant=saved.get("allocations",[])
        if choices is Array:
            for i in choices:
                if i is int and i>=0 and i<shift()["allocations"].size() and not i in allocations:
                    allocations.append(i)
        var planned: Variant=saved.get("reserve",0)
        if planned is int: reserve=clampi(planned,0,1000)
        if str(saved.get("phase",""))=="accepted" and plan_errors().is_empty():
            phase="accepted"
    if is_instance_valid(area): _render()

func snapshot() -> Dictionary:
    return {"level":level,"phase":phase,"actions":actions.duplicate(true),"selected":selected,"allocations":allocations.duplicate(),"reserve":reserve}

func _candidate() -> int:
    var doc:=current_doc()
    if doc.is_empty() or not bool(doc[3]): return -1
    var rows: Array=shift()["rows"]
    for i in range(rows.size()):
        if not i in matched and not i in pending and doc[0]==rows[i][0] and doc[2]==rows[i][2]:
            return i
    return -1

func _apply_action(action: Dictionary) -> bool:
    # As mesmas verificações servem para jogar e para reconstruir um save.
    var kind:=str(action.get("kind",""))
    var row: Variant=action.get("row",-1)
    if not row is int: return false
    match kind:
        "match":
            if row<0 or row!=_candidate(): return false
            matched.append(row)
            doc_cursor+=1
        "review":
            if current_doc().is_empty() or _candidate()>=0: return false
            held_docs.append(doc_cursor)
            doc_cursor+=1
        "pending":
            if not current_doc().is_empty() or row<0 or row>=shift()["rows"].size() or row in matched or row in pending:
                return false
            pending.append(row)
        _: return false
    return true

func reconciled() -> bool:
    return doc_cursor==shift()["docs"].size() and matched.size()+pending.size()==shift()["rows"].size()

func verified_balance() -> int:
    var value:=int(shift()["opening"])
    for i in matched: value+=int(shift()["rows"][i][2])
    return value

func bank_balance() -> int:
    return DATA.balance(level)

func usable_limit() -> int:
    # Regra conservadora deste exercício: exclui TODOS os créditos ainda
    # não conciliados, mesmo se houver débitos desconhecidos ao mesmo tempo.
    # Os débitos já reduzem o saldo do banco.
    var value:=bank_balance()
    for i in range(shift()["rows"].size()):
        var amount:=int(shift()["rows"][i][2])
        if amount>0 and not i in matched: value-=amount
    return maxi(0,value)

func planned_cost() -> int:
    var value:=reserve
    for i in allocations: value+=int(shift()["allocations"][i][1])
    return value

func plan_errors() -> Array[String]:
    var issues: Array[String]=[]
    if reserve!=int(shift()["reserve"]): issues.append("Separe exatamente a reserva combinada.")
    for i in range(shift()["allocations"].size()):
        var item: Array=shift()["allocations"][i]
        if bool(item[3]) and not i in allocations:
            issues.append("Inclua o compromisso: "+str(item[0])+".")
        if not bool(item[2]) and i in allocations:
            issues.append("Retire a despesa sem autorização: "+str(item[0])+".")
    if planned_cost()>usable_limit(): issues.append("O plano ultrapassa o limite disponível do exercício.")
    return issues

func select_row(i: int) -> void:
    if phase!="reconcile" or ended or i<0 or i>=shift()["rows"].size(): return
    selected=i
    _refresh()

func _feedback(message: String,mood: String="normal") -> void:
    if not is_instance_valid(status): return
    status.text=message
    status.add_theme_color_override("font_color",Color("#f0aa98") if mood=="error" else (Color("#f0c987") if mood=="hold" else UI.GREEN))
    if is_instance_valid(portrait): portrait.texture=PORTRAITS[mood]

func _sound(id: String) -> void:
    if sound_enabled and is_instance_valid(audio) and DisplayServer.get_name()!="headless":
        audio.stream=AUDIO[id]
        audio.play()

func _act(action: Dictionary,message: String,mood: String) -> bool:
    if ended or phase!="reconcile": return false
    if not _apply_action(action): return false
    actions.append(action)
    last_stamp="stamp_ok" if mood=="ok" else "stamp_hold"
    effect_time=0.8
    _sound(mood)
    checkpointed.emit(snapshot())
    _refresh()
    _feedback(message,mood)
    return true

func link_selected() -> bool:
    if ended or phase!="reconcile": return false
    if _act({"kind":"match","row":selected},"Conferido! A referência e o valor coincidem com o extrato.","ok"):
        return true
    if current_doc().is_empty():
        _feedback("Não há mais comprovantes. Marque movimentos restantes para revisão.","error")
    elif selected in matched:
        _feedback("Este lançamento já foi conciliado. Não o conte duas vezes!","error")
    else:
        _feedback("Não confere. Compare referência, valor e comprovação antes de vincular.","error")
    return false

func review_document() -> bool:
    if ended or phase!="reconcile": return false
    if current_doc().is_empty():
        _feedback("Todos os papéis já foram tratados. Confira as linhas abertas.","error")
        return false
    if _act({"kind":"review"},"Papel separado para revisão. Não foi lançado nem pago de novo.","hold"): return true
    _feedback("Existe um lançamento correspondente com prova; vincule-o ao extrato.","error")
    return false

func flag_statement() -> bool:
    if ended or phase!="reconcile": return false
    if _act({"kind":"pending","row":selected},"Movimento sem comprovante separado. O saldo do banco continua incluindo esse valor.","hold"): return true
    _feedback("Confira primeiro todos os comprovantes; depois sinalize somente lançamentos sem par.","error")
    return false

func undo() -> void:
    if ended or phase!="reconcile" or actions.is_empty(): return
    actions.pop_back()
    _reset_reconciliation()
    for action in actions: _apply_action(action)
    last_stamp=""
    effect_time=0
    checkpointed.emit(snapshot())
    _refresh()
    _feedback("Último lançamento desfeito. Nenhuma penalidade.")

func open_plan() -> void:
    if ended or phase!="reconcile" or not reconciled(): return
    phase="plan"
    checkpointed.emit(snapshot())
    _render()

func toggle_allocation(i: int) -> void:
    if ended or phase!="plan" or i<0 or i>=shift()["allocations"].size(): return
    if i in allocations: allocations.erase(i)
    else: allocations.append(i)
    checkpointed.emit(snapshot())
    _refresh()

func change_reserve(delta: int) -> void:
    if ended or phase!="plan": return
    reserve=clampi(reserve+delta,0,1000)
    checkpointed.emit(snapshot())
    _refresh()

func approve_plan() -> bool:
    if ended or phase!="plan": return false
    var issues:=plan_errors()
    if not issues.is_empty():
        _feedback(issues[0]+(" "+issues[1] if issues.size()>1 else ""),"error")
        return false
    phase="accepted"
    _sound("done")
    checkpointed.emit(snapshot())
    _refresh()
    _feedback(str(shift()["reply"]),"ok")
    return true

func next_shift() -> void:
    if ended or phase!="accepted": return
    if level==DATA.SHIFTS.size()-1:
        ended=true
        finished.emit(true,100)
        return
    level+=1
    _reset_shift()
    checkpointed.emit(snapshot())
    _render()

func save_and_exit() -> void:
    if ended: return
    if phase=="accepted" and level==DATA.SHIFTS.size()-1:
        next_shift()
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
    title_label=UI.label("",24,UI.GOLD)
    box.add_child(title_label)
    area=HBoxContainer.new()
    area.add_theme_constant_override("separation",10)
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    box.add_child(area)
    status=UI.label("",15,UI.GREEN)
    status.custom_minimum_size.y=42
    box.add_child(status)
    audio=AudioStreamPlayer.new()
    audio.volume_db=-12
    add_child(audio)
    _render()

func _button(text: String,parent: Node,callback: Callable,height: int=44) -> Button:
    var b:=UI.button(text,15,height)
    b.focus_mode=Control.FOCUS_NONE
    b.pressed.connect(callback)
    parent.add_child(b)
    return b

func _column(width: int,expand: bool=false) -> VBoxContainer:
    var panel:=PanelContainer.new()
    panel.add_theme_stylebox_override("panel",UI.style(Color("#281d30"),Color("#8c6b58"),8))
    panel.custom_minimum_size.x=width
    if expand: panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    area.add_child(panel)
    var col:=VBoxContainer.new()
    col.add_theme_constant_override("separation",5)
    panel.add_child(col)
    return col

func _mentor(col: VBoxContainer,text: String) -> void:
    var line:=HBoxContainer.new()
    portrait=UI.picture(PORTRAITS["normal"],Vector2(58,65))
    line.add_child(portrait)
    var label:=UI.label(text,15,UI.PAPER)
    label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    line.add_child(label)
    col.add_child(line)

func _footer(col: VBoxContainer) -> void:
    var bottom:=HBoxContainer.new()
    col.add_child(bottom)
    _button("Guardar e sair",bottom,save_and_exit)
    sound_button=_button("Som ✓" if sound_enabled else "Som ✕",bottom,toggle_sound)
    sound_button.custom_minimum_size.x=78

func _spacer(col: VBoxContainer) -> void:
    var spacer:=Control.new()
    spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL
    col.add_child(spacer)

func _picture(id: String,extent: Vector2) -> TextureRect:
    var image:=UI.picture(ART[id],extent)
    image.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    return image

func _render() -> void:
    if not is_instance_valid(area): return
    row_buttons.clear()
    allocation_buttons.clear()
    for child in area.get_children():
        area.remove_child(child)
        child.queue_free()
    doc_art=null
    stamp_art=null
    if phase=="reconcile": _reconcile_ui()
    else: _plan_ui()
    _refresh()

func _reconcile_ui() -> void:
    var left:=_column(300)
    left.add_child(UI.label("COMPROVANTES",17,UI.GOLD))
    _mentor(left,str(shift()["intro"]))
    var art_line:=HBoxContainer.new()
    doc_art=_picture("envelope",Vector2(130,103))
    doc_art.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    art_line.add_child(doc_art)
    stamp_art=_picture("stamp_ok",Vector2(70,65))
    art_line.add_child(stamp_art)
    left.add_child(art_line)
    counter=UI.label("",15,UI.GOLD)
    left.add_child(counter)
    doc_label=UI.label("",16,UI.PAPER)
    left.add_child(doc_label)
    _spacer(left)
    review_button=_button("Separar papel para revisão · R",left,review_document)
    var middle:=_column(388,true)
    middle.add_child(UI.label("EXTRATO BANCÁRIO SIMULADO",17,UI.GOLD))
    middle.add_child(UI.label("Selecione a linha que corresponde ao comprovante.",14,UI.MUTED))
    for i in range(shift()["rows"].size()):
        var b:=_button("",middle,select_row.bind(i),53)
        row_buttons.append(b)
    _spacer(middle)
    match_button=_button("Vincular comprovante · A",middle,link_selected,46)
    pending_button=_button("Sinalizar linha sem prova · P",middle,flag_statement,46)
    var right:=_column(258)
    right.add_child(UI.label("LIVRO DE CAIXA",17,UI.GOLD))
    right.add_child(_picture("ledger",Vector2(160,105)))
    cash_label=UI.label("",17,UI.PAPER)
    right.add_child(cash_label)
    available_label=UI.label("",15,UI.GOLD)
    right.add_child(available_label)
    right.add_child(UI.label("Saldo não é lucro. Uma previsão não é dinheiro recebido.",14,UI.MUTED))
    _spacer(right)
    undo_button=_button("Desfazer último passo · Z",right,undo)
    close_button=_button("Planejar compromissos · Enter",right,open_plan,46)
    _footer(right)

func _plan_ui() -> void:
    var left:=_column(300)
    left.add_child(UI.label("FECHAMENTO DO TURNO",17,UI.GOLD))
    _mentor(left,str(shift()["plan_note"]))
    left.add_child(_picture("coin_pouch",Vector2(130,117)))
    cash_label=UI.label("",17,UI.PAPER)
    left.add_child(cash_label)
    left.add_child(UI.label("Valores apenas de treino. Planejar não efetua compras ou pagamentos.",14,UI.MUTED))
    var middle:=_column(388,true)
    middle.add_child(UI.label("COMPROMISSOS DO PRÓXIMO EXPEDIENTE",16,UI.GOLD))
    middle.add_child(UI.label("Inclua os obrigatórios e somente opções autorizadas que caibam no limite.",14,UI.MUTED))
    for i in range(shift()["allocations"].size()):
        var button:=_button("",middle,toggle_allocation.bind(i),58)
        allocation_buttons.append(button)
    _spacer(middle)
    var right:=_column(258)
    var strip:=HBoxContainer.new()
    strip.add_child(_picture("quill",Vector2(48,48)))
    var reserve_title:=UI.label("RESERVA COMBINADA",16,UI.GOLD)
    reserve_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    strip.add_child(reserve_title)
    right.add_child(strip)
    reserve_label=UI.label("",18,UI.PAPER)
    right.add_child(reserve_label)
    var reserve_pad:=HBoxContainer.new()
    right.add_child(reserve_pad)
    reserve_minus=_button("− R$ 10",reserve_pad,change_reserve.bind(-10))
    reserve_plus=_button("+ R$ 10",reserve_pad,change_reserve.bind(10))
    available_label=UI.label("",17,UI.GREEN)
    right.add_child(available_label)
    _spacer(right)
    close_button=_button("Conferir plano · Enter" if phase=="plan" else "Próximo turno",right,_close_action,46)
    _footer(right)

func _close_action() -> void:
    if phase=="accepted": next_shift()
    elif phase=="plan": approve_plan()

func _refresh() -> void:
    if not is_instance_valid(status): return
    title_label.text="BALTAZAR E OS BOLETOS MALDITOS  •  %d/%d — %s" % [level+1,DATA.SHIFTS.size(),shift()["title"]]
    cash_label.text="Inicial: R$ %d\nExtrato: R$ %d\nConferido: R$ %d" % [shift()["opening"],bank_balance(),verified_balance()]
    if phase=="reconcile":
        var docs: Array=shift()["docs"]
        var doc:=current_doc()
        counter.text="Papéis %d/%d • revisão %d" % [doc_cursor,docs.size(),held_docs.size()]
        if doc.is_empty():
            doc_art.texture=ART["envelope"]
            doc_label.text="Todos os papéis foram tratados. Confira se ainda há uma linha de extrato sem comprovante."
        else:
            doc_art.texture=ART[doc[4]]
            doc_label.text="%s\nRef. %s  |  R$ %+d\n%s\n%s" % [doc[1],doc[0],doc[2],"Prova apresentada" if doc[3] else "Sem prova de pagamento",doc[5]]
        stamp_art.texture=ART.get(last_stamp,ART["stamp_ok"])
        stamp_art.modulate.a=effect_time/0.8
        for i in range(row_buttons.size()):
            var row: Array=shift()["rows"][i]
            var badge: String="✓ Conferido" if i in matched else ("! Revisão" if i in pending else "○ Aberto")
            var b:=row_buttons[i]
            b.text="%d  |  %s  R$ %+d\n%s  ·  %s" % [i+1,row[0],row[2],row[1],badge]
            b.add_theme_stylebox_override("normal",UI.style(Color("#634a5c") if selected==i else UI.PANEL,UI.GOLD if selected==i else Color("#776278"),6))
        available_label.text="Linhas %d/%d resolvidas\nPendências do extrato: %d" % [matched.size()+pending.size(),shift()["rows"].size(),pending.size()]
        match_button.disabled=doc.is_empty()
        review_button.disabled=doc.is_empty()
        pending_button.disabled=not doc.is_empty() or selected in matched or selected in pending
        undo_button.disabled=actions.is_empty()
        close_button.disabled=not reconciled()
        _feedback("Turno conciliado: avance ao planejamento." if reconciled() else "Compare referências e valores. Use 1–5 para selecionar a linha; A vincula, R revisa.")
    else:
        for i in range(allocation_buttons.size()):
            var item: Array=shift()["allocations"][i]
            var b:=allocation_buttons[i]
            b.text="%s %s  ·  R$ %d\n%s" % ["✓" if i in allocations else "○",item[0],item[1],"Obrigatório" if item[3] else ("Autorizado, opcional" if item[2] else "Sem autorização")]
            b.disabled=phase=="accepted"
            b.add_theme_stylebox_override("normal",UI.style(Color("#496052") if i in allocations else UI.PANEL,UI.GOLD if i in allocations else Color("#776278"),6))
        reserve_label.text="R$ %d / R$ %d" % [reserve,shift()["reserve"]]
        var rest:=usable_limit()-planned_cost()
        available_label.text="Limite do treino: R$ %d\nPlanejado: R$ %d\nLivre: R$ %d" % [usable_limit(),planned_cost(),rest]
        available_label.add_theme_color_override("font_color",UI.GREEN if rest>=0 else Color("#f0a393"))
        reserve_minus.disabled=phase=="accepted" or reserve<=0
        reserve_plus.disabled=phase=="accepted" or reserve>=1000
        close_button.text=("Concluir expediente" if level==DATA.SHIFTS.size()-1 else "Próximo turno · Enter") if phase=="accepted" else "Conferir plano · Enter"
        _feedback(str(shift()["reply"]) if phase=="accepted" else "Selecione os compromissos e ajuste a reserva. Teclas 1–5 e +/−. Não comprometemos dinheiro desconhecido.")

func _input(event: InputEvent) -> void:
    if ended or not is_instance_valid(area): return
    if event is InputEventKey and event.pressed and not event.echo:
        var k: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
        if k>=KEY_1 and k<=KEY_5:
            if phase=="reconcile": select_row(k-KEY_1)
            elif phase=="plan": toggle_allocation(k-KEY_1)
        else:
            match k:
                KEY_A: link_selected()
                KEY_R: review_document()
                KEY_P: flag_statement()
                KEY_Z: undo()
                KEY_EQUAL,KEY_PLUS,KEY_KP_ADD: change_reserve(10)
                KEY_MINUS,KEY_KP_SUBTRACT: change_reserve(-10)
                KEY_ENTER,KEY_KP_ENTER:
                    if phase=="reconcile": open_plan()
                    else: _close_action()
                KEY_ESCAPE: save_and_exit()
                KEY_M: toggle_sound()
                _: return
        get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
    clock+=delta
    if phase!="reconcile" or not is_instance_valid(doc_art): return
    var doc:=current_doc()
    doc_art.pivot_offset=doc_art.size/2.0
    doc_art.rotation=sin(clock*5.0)*0.045 if not doc.is_empty() and doc[4]=="haunted_bill" else 0.0
    if effect_time>0:
        effect_time=maxf(0,effect_time-delta)
        if is_instance_valid(stamp_art):
            stamp_art.modulate.a=effect_time/0.8
            stamp_art.pivot_offset=stamp_art.size/2.0
            stamp_art.scale=Vector2.ONE*(1.0+effect_time*0.18)
