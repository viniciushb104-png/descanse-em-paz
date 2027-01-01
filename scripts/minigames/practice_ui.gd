extends RefCounted
## Interface compartilhada pelos ofícios; texto sempre nativo e legível.
const GOLD := Color("#e6bd7b")
const PAPER := Color("#f3e5ce")
const MUTED := Color("#beaebd")
const DARK := Color("#201627")
const PANEL := Color("#33263b")
const GREEN := Color("#93d4b2")

static func style(bg: Color, border: Color, margin: int = 8) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color=bg
    box.border_color=border
    box.set_border_width_all(1)
    box.set_corner_radius_all(7)
    box.content_margin_left=margin
    box.content_margin_right=margin
    box.content_margin_top=margin
    box.content_margin_bottom=margin
    return box

static func label(value: String, pixels: int = 18, color: Color = PAPER) -> Label:
    var node := Label.new()
    node.text=value
    node.add_theme_font_size_override("font_size",pixels)
    node.add_theme_color_override("font_color",color)
    node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    return node

static func button(value: String, pixels: int = 17, height: int = 44) -> Button:
    var node := Button.new()
    node.text=value
    node.custom_minimum_size=Vector2(0,height)
    node.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    node.add_theme_font_size_override("font_size",pixels)
    node.add_theme_color_override("font_color",PAPER)
    node.add_theme_color_override("font_hover_color",Color.WHITE)
    node.add_theme_color_override("font_pressed_color",PAPER)
    for state in ["normal","hover","pressed","focus","disabled"]:
        var bg := PANEL if state=="normal" else Color("#594052")
        if state=="disabled":
            bg=Color("#29222d")
        node.add_theme_stylebox_override(state,style(bg,GOLD if state!="disabled" else Color("#75636d"),7))
    return node

static func picture(tex: Texture2D, minimum: Vector2) -> TextureRect:
    var node := TextureRect.new()
    node.texture=tex
    node.custom_minimum_size=minimum
    node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    node.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    return node

static func layout(parent: Control) -> VBoxContainer:
    parent.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.color=DARK
    parent.add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var margins := MarginContainer.new()
    parent.add_child(margins)
    margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for edge in ["left","right","top","bottom"]:
        margins.add_theme_constant_override("margin_"+edge,16)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation",7)
    margins.add_child(box)
    return box

## Confirmação visual curta, sem alterar layout/estado ou capturar o toque.
## O texto continua sendo a fonte do diagnóstico, não apenas a cor.
static func pulse(target: Control,accepted: bool=true)->void:
    if not is_instance_valid(target) or not target.is_inside_tree(): return
    var prior:=target.get_node_or_null("PracticePulse")
    if is_instance_valid(prior):
        target.remove_child(prior)
        prior.queue_free()
    var accent:=GREEN if accepted else Color("#e8ad79")
    var ring:=Panel.new()
    ring.name="PracticePulse"
    ring.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var frame:=style(Color(accent,0.08),accent,0)
    frame.set_border_width_all(3)
    ring.add_theme_stylebox_override("panel",frame)
    target.add_child(ring)
    ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var fade:=ring.create_tween()
    fade.tween_property(ring,"modulate:a",0.0,0.52).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    fade.tween_callback(ring.queue_free)
