extends Control
## Percurso de fantasia: privacidade, identificação e encaminhamento.
signal checkpointed(data: Dictionary)
signal finished(success: bool, score: int)
const DATA=preload("res://scripts/systems/service_practice_data.gd")
const UI=preload("res://scripts/minigames/practice_ui.gd")
const POUCH=preload("res://assets/minigames/service_practice/pouch.png")
const ENVELOPE=preload("res://assets/minigames/service_practice/envelope.png")
const TRAY=preload("res://assets/minigames/service_practice/tray.png")
const PLAYER=preload("res://assets/art/characters.png")
var level:=0
var cell:=Vector2i.ZERO
var held:=false
var delivered:=false
var ended:=false
var tiles: Array[Button]=[]
var area: HBoxContainer
var status: Label
var heading: Label
var bag: TextureRect
var bag_label: Label
var advance_button: Button
var atlas: AtlasTexture

func rows() -> Array:
    return DATA.ROUTES[level]["rows"]

func tile(p: Vector2i) -> String:
    if p.x<0 or p.y<0 or p.y>=rows().size() or p.x>=str(rows()[0]).length(): return "#"
    return str(rows()[p.y]).substr(p.x,1)

func start() -> Vector2i:
    for y in range(rows().size()):
        var x:=str(rows()[y]).find("S")
        if x>=0: return Vector2i(x,y)
    return Vector2i.ZERO

func setup(saved: Dictionary={}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.ROUTES.size()-1)
    cell=start()
    held=false
    delivered=false
    var p: Variant=saved.get("cell")
    if p is Vector2i and tile(p) not in ["#","P"]:
        cell=p
        held=bool(saved.get("held",false))
        delivered=held and tile(cell)=="D" and bool(saved.get("delivered",false))

func snapshot() -> Dictionary:
    return {"level":level,"cell":cell,"held":held,"delivered":delivered}

func move_to(p: Vector2i) -> bool:
    if ended or delivered: return false
    if absi(p.x-cell.x)+absi(p.y-cell.y)!=1:
        _message("Escolha uma célula vizinha.",true)
        return false
    var kind:=tile(p)
    if kind in ["#","P"]:
        _message("Acesso fechado no mapa de treino. Procure outra rota.",true)
        return false
    cell=p
    var picked:=kind=="F" and not held
    var words:="Mantenha a ficha fechada e siga até o destino indicado."
    if kind=="F" and not held:
        held=true
        words="Código "+str(DATA.ROUTES[level]["code"])+" conferido. Ficha fictícia recolhida."
    elif kind=="X":
        words="Este envelope pertence a outra ordem. Deixe-o no lugar."
    elif kind=="D":
        if held:
            delivered=true
            words="Ficha encaminhada ao destino da maquete. Identificação preservada."
        else:
            words="O balcão aguarda a ficha correta. Procure a pasta da ordem."
    elif not held: words="Procure a ficha "+str(DATA.ROUTES[level]["code"])+"."
    checkpointed.emit(snapshot())
    _refresh()
    _message(words)
    if (picked or delivered) and not tiles.is_empty():
        UI.pulse(tiles[cell.y*7+cell.x])
        UI.pulse(bag)
    return true

func _message(words: String, warning:=false) -> void:
    if is_instance_valid(status):
        status.text=words
        status.add_theme_color_override("font_color",Color("#f1bd95") if warning else UI.GREEN)
        if warning: UI.pulse(status,false)

func advance() -> void:
    if ended or not delivered: return
    if level==DATA.ROUTES.size()-1:
        ended=true
        finished.emit(true,100)
        return
    level+=1
    cell=start()
    held=false
    delivered=false
    checkpointed.emit(snapshot())
    _refresh()
    _message("Nova ordem de treinamento. Observe a rota diferente.")

func save_exit() -> void:
    if ended: return
    ended=true
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func _ready() -> void:
    var shell:=UI.layout(self)
    shell.add_child(UI.label("HOSPITAL SANTA ÚLTIMA HORA  •  CAMINHO DA FICHA",25,UI.GOLD))
    heading=UI.label("",19)
    shell.add_child(heading)
    var content:=HBoxContainer.new()
    area=content
    content.add_theme_constant_override("separation",16)
    content.size_flags_vertical=Control.SIZE_EXPAND_FILL
    shell.add_child(content)
    var grid:=GridContainer.new()
    grid.columns=7
    grid.add_theme_constant_override("h_separation",4)
    grid.add_theme_constant_override("v_separation",4)
    grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    content.add_child(grid)
    atlas=AtlasTexture.new()
    atlas.atlas=PLAYER
    atlas.region=Rect2(3,3,52,85)
    for y in range(5):
        for x in range(7):
            var b:=UI.button("",14,65)
            b.custom_minimum_size.x=55
            b.size_flags_vertical=Control.SIZE_EXPAND_FILL
            b.expand_icon=true
            b.add_theme_constant_override("icon_max_width",42)
            b.focus_mode=Control.FOCUS_NONE
            grid.add_child(b)
            tiles.append(b)
            b.pressed.connect(move_to.bind(Vector2i(x,y)))
    var side:=VBoxContainer.new()
    side.custom_minimum_size.x=280
    content.add_child(side)
    side.add_child(UI.picture(preload("res://assets/portraits/penelope.png"),Vector2(100,103)))
    side.add_child(UI.label("Penélope: Uma ficha só viaja quando sabemos de quem é e para onde vai.",17))
    bag=UI.picture(POUCH,Vector2(70,70))
    side.add_child(bag)
    bag_label=UI.label("",17,UI.GOLD)
    side.add_child(bag_label)
    side.add_child(UI.label("Pasta • recolher\nEnvelope • outra ordem\nBalcão • destino\nPortas escuras • inacessíveis",15,UI.MUTED))
    var actions:=HBoxContainer.new()
    shell.add_child(actions)
    for pair in [["↑",Vector2i.UP],["←",Vector2i.LEFT],["↓",Vector2i.DOWN],["→",Vector2i.RIGHT]]:
        var b:=UI.button(pair[0],23,48)
        b.focus_mode=Control.FOCUS_NONE
        actions.add_child(b)
        b.pressed.connect(_move_direction.bind(pair[1]))
    advance_button=UI.button("Próxima ficha",17,48)
    actions.add_child(advance_button)
    advance_button.pressed.connect(advance)
    var exit:=UI.button("Guardar e sair",17,48)
    actions.add_child(exit)
    exit.pressed.connect(save_exit)
    status=UI.label("",17,UI.GREEN)
    status.custom_minimum_size.y=42
    shell.add_child(status)
    shell.add_child(UI.label("Treino de fantasia • toque na célula vizinha ou use as setas/WASD. Não é um fluxo hospitalar real.",14,UI.MUTED))
    _refresh()
    _message("Encontre a ficha certa. Evite áreas inacessíveis.")

func _move_direction(dir: Vector2i) -> void:
    move_to(cell+dir)

func _refresh() -> void:
    if not is_instance_valid(heading): return
    heading.text="Percurso %d/%d  •  %s  •  %s"%[level+1,DATA.ROUTES.size(),DATA.ROUTES[level]["code"],DATA.ROUTES[level]["name"]]
    for i in range(tiles.size()):
        var p:=Vector2i(i%7,i/7)
        var b:=tiles[i]
        var kind:=tile(p)
        b.disabled=delivered or kind in ["#","P"]
        b.icon=null
        b.text=""
        if kind=="F" and not held:
            b.icon=POUCH
            b.text="Ficha"
        elif kind=="X":
            b.icon=ENVELOPE
            b.text="Outra"
        elif kind=="D":
            b.icon=TRAY
            b.text="Destino"
        elif kind=="P": b.text="Restrito"
        if p==cell:
            b.icon=atlas
            b.text="Você"
        var bg:=Color("#1b1820") if kind in ["#","P"] else Color("#3e5150") if p==cell else Color("#49515b") if kind=="D" else Color("#392d43")
        var border:=UI.GREEN if p==cell else UI.GOLD if kind in ["F","D"] else Color("#655669")
        b.add_theme_stylebox_override("normal",UI.style(bg,border,3))
        b.add_theme_stylebox_override("disabled",UI.style(bg,border,3))
    bag.modulate=Color.WHITE if held else Color("#66566d")
    bag_label.text="Ficha no destino ✓" if delivered else ("Ficha em mãos ✓" if held else "Ficha ainda não recolhida")
    advance_button.disabled=not delivered
    advance_button.text="Encerrar treino" if level==DATA.ROUTES.size()-1 else "Próxima ficha"

func _input(event: InputEvent) -> void:
    if not event is InputEventKey or not event.pressed or event.echo or ended: return
    var k: int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
    match k:
        KEY_UP,KEY_W: _move_direction(Vector2i.UP)
        KEY_LEFT,KEY_A: _move_direction(Vector2i.LEFT)
        KEY_DOWN,KEY_S: _move_direction(Vector2i.DOWN)
        KEY_RIGHT,KEY_D: _move_direction(Vector2i.RIGHT)
        KEY_ENTER,KEY_KP_ENTER: advance()
        KEY_ESCAPE: save_exit()
        _: return
    get_viewport().set_input_as_handled()
