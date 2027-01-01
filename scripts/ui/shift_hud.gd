extends Control
## HUD discreto em 1152x648: texto nativo, ícones separados, não captura
## movimento/cliques fora dos botões. Mantém o diário como orientação longa.
const ICONS := {
    "clock":preload("res://assets/hud/expediente/clock.png"),
    "money":preload("res://assets/hud/expediente/money.png"),
    "trust":preload("res://assets/hud/expediente/trust.png"),
    "compliance":preload("res://assets/hud/expediente/compliance.png"),
    "map":preload("res://assets/hud/expediente/map.png"),
    "diary":preload("res://assets/hud/expediente/diary.png")
}
const PAPER:=Color("#f5e8d5")
const GOLD:=Color("#e8bd81")
const MUTED:=Color("#d0bdcf")
var status_card: Panel
var mission_card: Panel
var prompt_card: Panel
var actions: Control
var status_label: Label
var objective_label: Label
var prompt_label: Label
var location_label: Label
var title_label: Label
var cue_label: Label
var cash_label: Label
var trust_label: Label
var compliance_label: Label
var navigation_card: Panel
var navigation_label: Label
signal map_requested
signal caderno_requested
signal navigation_clear_requested
signal diary_requested
signal menu_requested
signal rescue_requested

func _box(bg: Color,border: Color,radius: int=9) -> StyleBoxFlat:
    var style:=StyleBoxFlat.new()
    style.bg_color=bg
    style.border_color=border
    style.set_border_width_all(1)
    style.set_corner_radius_all(radius)
    style.shadow_color=Color("#100c18aa")
    style.shadow_size=3
    style.shadow_offset=Vector2(0,2)
    return style

func _panel(rect: Rect2, title: String) -> Panel:
    var node:=Panel.new()
    node.name=title
    node.position=rect.position
    node.size=rect.size
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    node.add_theme_stylebox_override("panel",_box(Color("#24192feF"),Color("#9b7658")))
    add_child(node)
    return node

func _text(parent: Control,rect: Rect2, font_size: int,color: Color=PAPER,wrap: bool=false) -> Label:
    var node:=Label.new()
    node.position=rect.position
    node.size=rect.size
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    node.add_theme_font_size_override("font_size",font_size)
    node.add_theme_color_override("font_color",color)
    node.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    if wrap: node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    else: node.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
    parent.add_child(node)
    return node

func _icon(parent: Control,key: String,rect: Rect2) -> void:
    var node:=TextureRect.new()
    node.position=rect.position
    node.size=rect.size
    node.texture=ICONS[key]
    node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    node.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(node)

func _button(label: String,x: float,w: float,action: Signal,icon_key: String="") -> void:
    var node:=Button.new()
    node.text=label
    node.position=Vector2(x,0)
    node.size=Vector2(w,44)
    node.add_theme_stylebox_override("normal",_box(Color("#2d2038"),Color("#967858")))
    node.add_theme_stylebox_override("hover",_box(Color("#54364e"),GOLD))
    node.add_theme_stylebox_override("pressed",_box(Color("#6a4361"),GOLD))
    node.add_theme_font_size_override("font_size",15)
    node.add_theme_color_override("font_color",PAPER)
    if not icon_key.is_empty():
        node.icon=ICONS[icon_key]
        node.add_theme_constant_override("icon_max_width",23)
    node.pressed.connect(func() -> void: action.emit())
    actions.add_child(node)

func _ready() -> void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    status_card=_panel(Rect2(12,10,638,88),"Expediente")
    _icon(status_card,"clock",Rect2(10,6,31,32))
    status_label=_text(status_card,Rect2(48,5,240,32),17,GOLD)
    location_label=_text(status_card,Rect2(291,5,335,32),15,MUTED)
    location_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    var line:=ColorRect.new()
    line.position=Vector2(12,40)
    line.size=Vector2(614,1)
    line.color=Color("#a8876266")
    line.mouse_filter=Control.MOUSE_FILTER_IGNORE
    status_card.add_child(line)
    _icon(status_card,"money",Rect2(10,47,31,31))
    cash_label=_text(status_card,Rect2(47,45,155,36),16)
    _icon(status_card,"trust",Rect2(207,47,30,31))
    trust_label=_text(status_card,Rect2(243,45,151,36),15)
    _icon(status_card,"compliance",Rect2(398,47,30,31))
    compliance_label=_text(status_card,Rect2(434,45,192,36),15)
    mission_card=_panel(Rect2(685,10,455,112),"ProximaEtapa")
    title_label=_text(mission_card,Rect2(13,5,428,23),16,GOLD)
    objective_label=_text(mission_card,Rect2(13,29,428,46),17,PAPER,true)
    _icon(mission_card,"map",Rect2(12,77,32,29))
    cue_label=_text(mission_card,Rect2(50,77,392,29),15,MUTED)
    prompt_card=_panel(Rect2(257,590,609,44),"Interacao")
    prompt_label=_text(prompt_card,Rect2(10,3,589,38),16,PAPER,true)
    prompt_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    actions=Control.new()
    actions.name="AtalhosDesktop"
    actions.position=Vector2(12,106)
    actions.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(actions)
    _button("Diário · J",0,129,diary_requested,"diary")
    _button("Menu",137,90,menu_requested)
    _button("Resgatar · R",235,134,rescue_requested)
    _button("Atlas · M",377,112,map_requested,"map")
    _button("Caderno · C",497,142,caderno_requested,"diary")
    navigation_card=_panel(Rect2(12,158,370,48),"DestinoMarcado")
    _icon(navigation_card,"map",Rect2(6,9,30,30))
    navigation_label=_text(navigation_card,Rect2(42,5,278,38),15,Color("#bdebd8"),true)
    var clear:=Button.new()
    clear.text="×"
    clear.tooltip_text="Limpar destino do atlas"
    clear.position=Vector2(322,2)
    clear.size=Vector2(46,44)
    clear.add_theme_stylebox_override("normal",_box(Color("#2d2038"),Color("#967858")))
    clear.add_theme_font_size_override("font_size",20)
    clear.pressed.connect(func(): navigation_clear_requested.emit())
    navigation_card.add_child(clear)
    navigation_card.hide()

func present_navigation(cue: String,mobile: bool,busy: bool)->void:
    navigation_card.position.y=106 if mobile else 158
    navigation_label.text=cue
    navigation_card.visible=not busy and not cue.is_empty()

func present(game: Node,guide: Dictionary,prompt: String,mobile: bool,busy: bool,dialogue: bool) -> void:
    var minute:=int(game.clock_minutes)
    status_label.text="Dia %d  ·  %02d:%02d" % [game.day,int(minute/60.0),minute%60]
    location_label.text=guide["location"]
    cash_label.text="Caixa R$ %d" % game.money
    trust_label.text="Reputação %d/100" % game.reputation
    compliance_label.text="Conformidade %d/100" % game.compliance
    title_label.text=guide["title"]
    objective_label.text=guide["action"]
    cue_label.text=guide["cue"]
    prompt_label.text=prompt
    status_card.visible=not busy
    mission_card.visible=not busy and not dialogue
    prompt_card.visible=not busy and not dialogue and not prompt.is_empty()
    actions.visible=not busy and not dialogue and not mobile
