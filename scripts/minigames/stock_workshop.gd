extends Control
## Jogo de lógica espacial com três mapas exclusivos. Mercadorias são
## amostras didáticas: nunca consome ou aumenta o estoque contratado.
signal finished(success: bool, score: int)
signal checkpointed(data: Dictionary)
const DATA = preload("res://scripts/systems/stock_puzzles.gd")
const UI = preload("res://scripts/minigames/practice_ui.gd")
const PLAYER = preload("res://assets/art/characters.png")
const PORTRAIT = preload("res://assets/portraits/gervasio.png")
const PALLET = preload("res://assets/minigames/stock/pallet.png")
const CRATES := {
    "C":preload("res://assets/minigames/stock/coffin_crate.png"),
    "U":preload("res://assets/minigames/stock/urn_crate.png"),
    "A":preload("res://assets/minigames/stock/flower_crate.png")
}
const DIRECTIONS := [Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT]
const FRAMES := [Rect2(3,3,52,85),Rect2(227,3,52,85),Rect2(451,3,52,85),Rect2(675,3,52,85)]
var level := 0
var rows: Array = []
var walls: Array[Vector2i] = []
var aisles: Array[Vector2i] = []
var goals: Dictionary = {}
var boxes: Dictionary = {}
var player_cell:=Vector2i.ZERO
var facing:=0
var moves:=0
var pushes:=0
var history: Array[Dictionary]=[]
var ended:=false
var board: Control
var area: HBoxContainer
var status: Label
var title_label: Label
var note_label: Label
var count_label: Label
var next_button: Button
var undo_button: Button

func setup(saved: Dictionary = {}) -> void:
    level=clampi(int(saved.get("level",0)),0,DATA.LEVELS.size()-1)
    _load_level()
    var p: Variant=saved.get("player")
    var b: Variant=saved.get("boxes")
    if p is Vector2i and b is Dictionary and _valid_layout(p,b):
        player_cell=p
        boxes=b.duplicate(true)
        moves=clampi(int(saved.get("moves",0)),0,99999)
        pushes=clampi(int(saved.get("pushes",0)),0,moves)

func _load_level() -> void:
    rows=DATA.LEVELS[level]["rows"]
    walls.clear()
    aisles.clear()
    goals.clear()
    boxes.clear()
    history.clear()
    moves=0
    pushes=0
    facing=0
    for y in range(rows.size()):
        var row: String=rows[y]
        for x in range(row.length()):
            var p:=Vector2i(x,y)
            var ch:=row.substr(x,1)
            match ch:
                "#": walls.append(p)
                "!": aisles.append(p)
                "@":
                    player_cell=p
                    if "!" in row: aisles.append(p)
                "C","U","A": boxes[ch]=p
                "c","u","a": goals[ch.to_upper()]=p

func _inside(p: Vector2i) -> bool:
    return p.x>=0 and p.y>=0 and p.y<rows.size() and p.x<str(rows[0]).length()

func _valid_layout(p: Vector2i,b: Dictionary) -> bool:
    if not _inside(p) or p in walls or b.size()!=goals.size():
        return false
    var used: Array[Vector2i]=[]
    for id in goals:
        var tile: Variant=b.get(id)
        if not tile is Vector2i or not _inside(tile) or tile in walls or tile in aisles or tile==p or tile in used:
            return false
        used.append(tile)
    return true

func snapshot() -> Dictionary:
    return {"level":level,"player":player_cell,"boxes":boxes.duplicate(true),"moves":moves,"pushes":pushes}

func solved() -> bool:
    if boxes.size()!=goals.size():
        return false
    for id in goals:
        if boxes.get(id)!=goals[id]:
            return false
    return true

func move(dir: Vector2i) -> bool:
    if ended or solved() or not dir in DIRECTIONS:
        return false
    var target:=player_cell+dir
    if not _inside(target) or target in walls:
        _message("Parede. Procure outra passagem.")
        return false
    var crate: Variant=boxes.find_key(target)
    if crate!=null:
        var destination:=target+dir
        if not _inside(destination) or destination in walls or destination in boxes.values():
            _message("Não é possível empurrar duas caixas nem atravessar uma parede.")
            return false
        if destination in aisles:
            _message("Corredor reservado: nenhuma caixa pode ocupar esta faixa.")
            return false
    history.append(snapshot())
    if history.size()>180:
        history.pop_front()
    player_cell=target
    moves+=1
    if crate!=null:
        boxes[crate]=target+dir
        pushes+=1
    facing=[Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP].find(dir)
    facing=maxi(0,facing)
    _refresh("Lote organizado! Confira a entrega." if solved() else "Planeje o próximo movimento. Você pode desfazer.")
    return true

func undo() -> void:
    if ended or history.is_empty():
        return
    var previous: Dictionary=history.pop_back()
    player_cell=previous["player"]
    boxes=previous["boxes"].duplicate(true)
    moves=int(previous["moves"])
    pushes=int(previous["pushes"])
    _refresh("Movimento desfeito. Nenhuma penalidade.")

func reset_stage() -> void:
    if ended:
        return
    _load_level()
    _refresh("Fase reiniciada. Tente um novo percurso.")

func next_stage() -> void:
    if ended or not solved():
        return
    if level==DATA.LEVELS.size()-1:
        ended=true
        finished.emit(true,100)
        return
    level+=1
    _load_level()
    checkpointed.emit(snapshot())
    _refresh("Novo lote recebido.")

func save_and_exit() -> void:
    if ended:
        return
    ended=true
    checkpointed.emit(snapshot())
    finished.emit(false,0)

func _ready() -> void:
    if rows.is_empty():
        setup()
    var root:=UI.layout(self)
    root.add_child(UI.label("EMPÓRIO DAS ÚLTIMAS COISAS  •  ESTOQUE DOS MORTAIS",26,UI.GOLD))
    title_label=UI.label("",21)
    root.add_child(title_label)
    area=HBoxContainer.new()
    area.add_theme_constant_override("separation",14)
    area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    root.add_child(area)
    var panel:=PanelContainer.new()
    panel.add_theme_stylebox_override("panel",UI.style(Color("#231a29"),UI.GOLD,9))
    panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    area.add_child(panel)
    board=Control.new()
    board.name="WarehouseBoard"
    board.custom_minimum_size=Vector2(480,360)
    board.size_flags_vertical=Control.SIZE_EXPAND_FILL
    board.mouse_filter=Control.MOUSE_FILTER_STOP
    panel.add_child(board)
    board.draw.connect(_draw_board)
    board.gui_input.connect(_board_input)
    board.resized.connect(board.queue_redraw)
    var side:=VBoxContainer.new()
    side.custom_minimum_size=Vector2(340,0)
    side.add_theme_constant_override("separation",4)
    area.add_child(side)
    var mentor:=HBoxContainer.new()
    side.add_child(mentor)
    mentor.add_child(UI.picture(PORTRAIT,Vector2(66,66)))
    var mentor_text:=UI.label("Gervásio\n“Uma caixa fora do lugar dá mais trabalho do que um fantasma!”",16)
    mentor_text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    mentor.add_child(mentor_text)
    note_label=UI.label("",16)
    side.add_child(note_label)
    count_label=UI.label("",15,UI.GOLD)
    side.add_child(count_label)
    var legends:=HBoxContainer.new()
    side.add_child(legends)
    for id in ["C","U","A"]:
        var col:=VBoxContainer.new()
        col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        legends.add_child(col)
        col.add_child(UI.picture(CRATES[id],Vector2(38,38)))
        var label:=UI.label(id+" · "+str(DATA.NAMES[id]),14,DATA.COLORS[id])
        label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
        col.add_child(label)
    var arrows:=HBoxContainer.new()
    side.add_child(arrows)
    for i in range(DIRECTIONS.size()):
        var b:=UI.button(["↑","←","↓","→"][i],24,44)
        b.focus_mode=Control.FOCUS_NONE
        arrows.add_child(b)
        b.pressed.connect(move.bind(DIRECTIONS[i]))
    var edit:=HBoxContainer.new()
    side.add_child(edit)
    undo_button=UI.button("Desfazer",16,41)
    edit.add_child(undo_button)
    undo_button.pressed.connect(undo)
    var reset:=UI.button("Reiniciar fase",16,41)
    edit.add_child(reset)
    reset.pressed.connect(reset_stage)
    status=UI.label("",16,UI.GREEN)
    status.custom_minimum_size=Vector2(0,42)
    side.add_child(status)
    next_button=UI.button("Próximo lote",18,44)
    side.add_child(next_button)
    next_button.pressed.connect(next_stage)
    var footer:=HBoxContainer.new()
    root.add_child(footer)
    var help:=UI.label("WASD/setas ou toque em uma célula vizinha. Empurre apenas uma caixa. Proteja o corredor.",16,UI.MUTED)
    help.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    footer.add_child(help)
    var exit:=UI.button("Guardar e voltar",17,44)
    exit.custom_minimum_size=Vector2(195,44)
    exit.size_flags_horizontal=Control.SIZE_SHRINK_END
    footer.add_child(exit)
    exit.pressed.connect(save_and_exit)
    _refresh("Empurre as caixas até as bases com a mesma letra.")

func _message(words: String) -> void:
    if is_instance_valid(status):
        status.text=words

func _refresh(words: String) -> void:
    if not is_instance_valid(board):
        return
    title_label.text=str(DATA.LEVELS[level]["title"])+"   |   Lote %d/%d" % [level+1,DATA.LEVELS.size()]
    note_label.text=str(DATA.LEVELS[level]["note"])
    var correct:=0
    for id in goals:
        if boxes.get(id)==goals[id]:
            correct+=1
    count_label.text="Guardadas: %d/%d  •  Passos: %d  •  Empurrões: %d" % [correct,goals.size(),moves,pushes]
    status.text=words
    next_button.disabled=not solved()
    next_button.text="Concluir organização" if level==DATA.LEVELS.size()-1 else "Próximo lote"
    undo_button.disabled=history.is_empty()
    board.queue_redraw()

func _cell() -> float:
    return floorf(minf(board.size.x/float(str(rows[0]).length()),board.size.y/float(rows.size())))

func _origin() -> Vector2:
    return (board.size-Vector2(str(rows[0]).length(),rows.size())*_cell())*0.5

func _rect(p: Vector2i) -> Rect2:
    return Rect2(_origin()+Vector2(p)*_cell(),Vector2.ONE*_cell())

func _draw_board() -> void:
    if rows.is_empty() or _cell()<4.0:
        return
    var font:=ThemeDB.fallback_font
    var cell:=_cell()
    var small:=maxi(13,int(cell*0.28))
    for y in range(rows.size()):
        for x in range(str(rows[0]).length()):
            var p:=Vector2i(x,y)
            var r:=_rect(p).grow(-1.0)
            if p in walls:
                board.draw_rect(r,Color("#4c384b"))
                board.draw_rect(r.grow(-3.0),Color("#6b4c57"),false,2)
                board.draw_line(r.position+Vector2(3,4),Vector2(r.end.x-3,r.position.y+4),Color("#9c765b"),2)
            else:
                board.draw_rect(r,Color("#4c3a43") if (x+y)%2==0 else Color("#55414a"))
                if p in aisles:
                    board.draw_rect(r,Color("#224a49"))
                    board.draw_rect(r.grow(-3.0),Color("#76b1a0"),false,1)
                    board.draw_string(font,r.position+Vector2(5,cell*0.64),"LIVRE",HORIZONTAL_ALIGNMENT_CENTER,r.size.x-10,maxi(10,int(cell*.19)),Color("#c3e2c6"))
    for id in goals:
        var r:=_rect(goals[id]).grow(-3)
        board.draw_texture_rect(PALLET,r,false)
        board.draw_rect(r,DATA.COLORS[id],false,3)
        board.draw_string(font,r.position+Vector2(2,r.size.y*0.57),id,HORIZONTAL_ALIGNMENT_CENTER,r.size.x-4,small+3,DATA.COLORS[id])
    for id in boxes:
        var r:=_rect(boxes[id]).grow(-4)
        var tex:Texture2D=CRATES[id]
        var factor:=minf(r.size.x/tex.get_width(),r.size.y/tex.get_height())
        var fit:=tex.get_size()*factor
        board.draw_texture_rect(tex,Rect2(r.get_center()-fit*0.5,fit),false)
        board.draw_rect(Rect2(r.position,Vector2(18,18)),Color("#251928"))
        board.draw_string(font,r.position+Vector2(3,15),id,HORIZONTAL_ALIGNMENT_LEFT,-1,13,DATA.COLORS[id])
        if boxes[id]==goals[id]:
            board.draw_rect(r,Color("#9bd6aa"),false,3)
    var pr:=_rect(player_cell).grow(-4)
    board.draw_circle(pr.get_center()+Vector2(0,pr.size.y*.32),pr.size.x*0.35,Color("#8ad8c0"),false,2)
    var ps:=Vector2(52.0,85.0)*minf(pr.size.x/52.0,pr.size.y/85.0)
    board.draw_texture_rect_region(PLAYER,Rect2(pr.get_center()-ps*0.5,ps),FRAMES[facing])

func _board_input(event: InputEvent) -> void:
    var p:=Vector2.ZERO
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
        p=event.position
    elif event is InputEventScreenTouch and event.pressed:
        p=event.position
        # Apenas o mouse emulado, quando habilitado, deve processar o toque.
        if ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch",true):
            return
    else:
        return
    if _cell()<1.0:
        return
    var local:Vector2=(p-_origin())/_cell()
    var target:=Vector2i(floori(local.x),floori(local.y))
    var delta:=target-player_cell
    if delta in DIRECTIONS:
        move(delta)
    board.accept_event()

func _input(event: InputEvent) -> void:
    if ended or not event is InputEventKey or not event.pressed or event.echo:
        return
    match event.keycode:
        KEY_UP,KEY_W: move(Vector2i.UP)
        KEY_DOWN,KEY_S: move(Vector2i.DOWN)
        KEY_LEFT,KEY_A: move(Vector2i.LEFT)
        KEY_RIGHT,KEY_D: move(Vector2i.RIGHT)
        KEY_Z: undo()
        KEY_R: reset_stage()
        KEY_ESCAPE: save_and_exit()
        _: return
    get_viewport().set_input_as_handled()
