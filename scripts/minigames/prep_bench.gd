extends Control
## Organização de maquete cultural, não preparação corporal ou biossegurança real.
signal checkpointed(data: Dictionary)
signal finished(success: bool, score: int)
const DATA=preload("res://scripts/systems/service_practice_data.gd")
const UI=preload("res://scripts/minigames/practice_ui.gd")
const CARD=preload("res://scripts/minigames/prep_bench_card.gd")
const ART={
    "pouch":preload("res://assets/minigames/service_practice/pouch.png"),
    "envelope":preload("res://assets/minigames/service_practice/envelope.png"),
    "tray":preload("res://assets/minigames/service_practice/tray.png"),
    "linen":preload("res://assets/minigames/service_practice/linen.png"),
    "box":preload("res://assets/minigames/service_practice/box.png"),
    "checklist":preload("res://assets/minigames/service_practice/checklist.png")
}
var level:=0
var selected:=-1
var placed: Dictionary={}
var ended:=false
var cards: Array[Button]=[]
var bins: Array[Button]=[]
var area: GridContainer
var status: Label
var heading: Label
var advance_button: Button

func items() -> Array:
    var result:= []
    for i in ([2,0,5,1,4,3] if level==0 else [4,2,1,5,0,3]):
        result.append(DATA.BENCHES[level]["items"][i])
    return result

func setup(saved: Dictionary={}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.BENCHES.size()-1)
    placed.clear()
    selected=-1
    var raw: Variant=saved.get("placed",{})
    if raw is Dictionary:
        for i in raw:
            if i is int and i>=0 and i<items().size() and raw[i] is int and raw[i]==items()[i]["bin"]:
                placed[i]=int(raw[i])

func snapshot() -> Dictionary: return {"level":level,"placed":placed.duplicate(true)}

func select_card(index: int) -> bool:
    if ended or index<0 or index>=items().size() or placed.has(index): return false
    selected=index
    _refresh()
    _message("Objeto selecionado. Escolha um dos três destinos.")
    return true

func valid_drag(data: Variant) -> bool:
    return not ended and data is Dictionary and data.get("owner")==get_instance_id() and data.get("level")==level and data.get("item") is int and data["item"]>=0 and data["item"]<items().size() and not placed.has(data["item"])

func place(bin: int) -> bool:
    if ended or selected<0 or placed.has(selected) or bin<0 or bin>=3: return false
    if items()[selected]["bin"]!=bin:
        _message("Este objeto não pertence a esse destino. "+str(DATA.RULES[bin]),true)
        if bin<bins.size(): UI.pulse(bins[bin],false)
        return false
    placed[selected]=bin
    selected=-1
    checkpointed.emit(snapshot())
    _refresh()
    _message("Destino correto. "+("Bancada conferida!" if placed.size()==items().size() else "Continue organizando a maquete."))
    if bin<bins.size(): UI.pulse(bins[bin])
    return true

func _message(words: String, warning:=false) -> void:
    if is_instance_valid(status):
        status.text=words
        status.add_theme_color_override("font_color",Color("#f1bd95") if warning else UI.GREEN)

func advance() -> void:
    if ended or placed.size()!=items().size(): return
    if level==DATA.BENCHES.size()-1:
        ended=true
        finished.emit(true,100)
        return
    level+=1
    placed.clear()
    selected=-1
    checkpointed.emit(snapshot())
    _refresh()
    _message("A mostra terminou. Organize os objetos para o encerramento.")

func save_exit() -> void:
    if ended: return
    ended=true
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func _card(value: String,index: int,target: bool)->Button:
    var b: Button=CARD.new()
    b.workshop=self
    b.index=index
    b.target=target
    b.text=value
    b.custom_minimum_size=Vector2(0,94)
    b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    b.size_flags_vertical=Control.SIZE_EXPAND_FILL
    b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    b.expand_icon=true
    b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
    b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
    b.add_theme_constant_override("icon_max_width",56)
    b.add_theme_font_size_override("font_size",16)
    for state in ["normal","pressed","hover","focus","disabled"]:
        b.add_theme_stylebox_override(state,UI.style(UI.PANEL if state=="normal" else Color("#584050"),UI.GOLD,4))
    b.pressed.connect(place.bind(index) if target else select_card.bind(index))
    return b

func _ready()->void:
    var shell:=UI.layout(self)
    shell.add_child(UI.label("SALA DE CONSERVAÇÃO  •  A BANCADA DE CLOTILDE",25,UI.GOLD))
    heading=UI.label("",19)
    shell.add_child(heading)
    var mentor:=HBoxContainer.new()
    shell.add_child(mentor)
    mentor.add_child(UI.picture(preload("res://assets/portraits/clotilde.png"),Vector2(56,60)))
    var words:=UI.label("Clotilde: A exposição cultural usa somente maquetes e objetos fictícios. Separe os materiais pelo destino e reserve o que precisa de conferência.",17)
    words.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    mentor.add_child(words)
    var grid:=GridContainer.new()
    area=grid
    grid.columns=3
    grid.size_flags_vertical=Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation",6)
    grid.add_theme_constant_override("v_separation",6)
    shell.add_child(grid)
    for i in range(6):
        var b:=_card("",i,false)
        grid.add_child(b)
        cards.append(b)
    var destinations:=HBoxContainer.new()
    shell.add_child(destinations)
    for i in range(3):
        var b:=_card("",i,true)
        b.icon=ART[["tray","box","checklist"][i]]
        b.custom_minimum_size.y=114
        destinations.add_child(b)
        bins.append(b)
    status=UI.label("",16,UI.GREEN)
    status.custom_minimum_size.y=38
    shell.add_child(status)
    var actions:=HBoxContainer.new()
    shell.add_child(actions)
    advance_button=UI.button("Conferir bancada",17,46)
    actions.add_child(advance_button)
    advance_button.pressed.connect(advance)
    var exit:=UI.button("Guardar e sair",17,46)
    actions.add_child(exit)
    exit.pressed.connect(save_exit)
    shell.add_child(UI.label("Arraste ou toque no objeto e depois no destino. Teclado: 1–6 escolhe, Q/W/E deposita. Apenas objetos da mostra.",14,UI.MUTED))
    _refresh()
    _message("Organize os seis objetos sem misturar acervo, exposição e conferência.")

func _refresh()->void:
    if not is_instance_valid(heading): return
    heading.text="%d/%d  •  %s  •  %d/6 objetos"%[level+1,DATA.BENCHES.size(),DATA.BENCHES[level]["title"],placed.size()]
    for i in range(6):
        var item: Dictionary=items()[i]
        var b:=cards[i]
        b.icon=ART[item["art"]]
        b.disabled=placed.has(i)
        b.text=("%d · "%(i+1))+str(item["text"])+(" ✓" if placed.has(i) else "")
        b.add_theme_stylebox_override("normal",UI.style(Color("#5a475c") if i==selected else UI.PANEL,UI.GREEN if i==selected else UI.GOLD,4))
        b.add_theme_stylebox_override("disabled",UI.style(Color("#252f32"),UI.GREEN,4))
    for i in range(3):
        bins[i].text="%s · %d/2\n%s"%[DATA.DESTINATIONS[i],placed.values().count(i),DATA.RULES[i]]
    advance_button.disabled=placed.size()!=items().size()
    advance_button.text="Encerrar treino" if level==DATA.BENCHES.size()-1 else "Conferir bancada"

func _input(event: InputEvent) -> void:
    if not event is InputEventKey or not event.pressed or event.echo or ended: return
    var k: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
    if k>=KEY_1 and k<=KEY_6: select_card(k-KEY_1)
    elif k in [KEY_Q,KEY_W,KEY_E]: place([KEY_Q,KEY_W,KEY_E].find(k))
    elif k in [KEY_ENTER,KEY_KP_ENTER]: advance()
    elif k==KEY_ESCAPE: save_exit()
    else: return
    get_viewport().set_input_as_handled()
