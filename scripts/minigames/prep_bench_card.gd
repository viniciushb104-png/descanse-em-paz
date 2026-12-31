extends Button
var workshop: Control
var index:=0
var target:=false
func _get_drag_data(_p: Vector2) -> Variant:
    if target or not is_instance_valid(workshop) or not workshop.select_card(index): return null
    var preview:=Button.new()
    preview.text=text
    preview.icon=icon
    preview.expand_icon=true
    preview.custom_minimum_size=Vector2(200,90)
    set_drag_preview(preview)
    return {"owner":workshop.get_instance_id(),"level":workshop.level,"item":index}
func _can_drop_data(_p: Vector2,data: Variant) -> bool:
    return target and is_instance_valid(workshop) and workshop.valid_drag(data)
func _drop_data(_p: Vector2,data: Variant) -> void:
    if _can_drop_data(_p,data):
        workshop.select_card(int(data["item"]))
        workshop.place(index)
