extends Control
## Faixa curta após o resultado; sem captura de entrada, piscadas ou efeitos
## sobre o relógio da cidade. Desaparece ao trocar de painel.
const UI=preload("res://scripts/minigames/practice_ui.gd")
const ART=preload("res://scripts/ui/merit_art.gd")
var badge_icon: TextureRect
var heading: Label
var detail: Label
var animation: Tween
var current: Dictionary={}

func _ready()->void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    position=Vector2(674,10)
    size=Vector2(466,118)
    var panel:=PanelContainer.new()
    panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
    panel.add_theme_stylebox_override("panel",UI.style(Color("#2a2034f4"),UI.GOLD,8))
    add_child(panel)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var row:=HBoxContainer.new()
    row.mouse_filter=Control.MOUSE_FILTER_IGNORE
    panel.add_child(row)
    badge_icon=UI.picture(ART.ICONS["admin"],Vector2(96,96))
    row.add_child(badge_icon)
    var words:=VBoxContainer.new()
    words.mouse_filter=Control.MOUSE_FILTER_IGNORE
    words.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    words.alignment=BoxContainer.ALIGNMENT_CENTER
    row.add_child(words)
    heading=UI.label("",22,UI.GOLD)
    heading.mouse_filter=Control.MOUSE_FILTER_IGNORE
    words.add_child(heading)
    detail=UI.label("",16,UI.PAPER)
    detail.mouse_filter=Control.MOUSE_FILTER_IGNORE
    words.add_child(detail)
    hide()

func present(result: Dictionary)->void:
    reset()
    if result.is_empty(): return
    current=result.duplicate(true)
    badge_icon.texture=ART.ICONS[result["group"]]
    heading.text=str(result["title"])
    detail.text=str(result["detail"])
    show()
    modulate.a=0.0
    animation=create_tween()
    animation.tween_property(self,"modulate:a",1.0,0.20)
    animation.tween_interval(4.2)
    animation.tween_property(self,"modulate:a",0.0,0.35)
    animation.tween_callback(hide)

func reset()->void:
    if is_instance_valid(animation): animation.kill()
    current.clear()
    hide()
