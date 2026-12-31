extends Button
## Arraste e toque usam a mesma conferência; nenhum dado de ordem é mutado aqui.
var workshop: Control
var index := -1
var is_target := false

func _get_drag_data(_at: Vector2) -> Variant:
    if is_target or not is_instance_valid(workshop) or workshop.ended or index<0:
        return null
    workshop.select_option(index)
    var preview := Button.new()
    preview.text=text
    preview.icon=icon
    preview.expand_icon=true
    preview.custom_minimum_size=Vector2(200,90)
    preview.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    set_drag_preview(preview)
    return {"kind":"cremation_record","owner":workshop.get_instance_id(),"step":workshop.step,"index":index}

func _can_drop_data(_at: Vector2, data: Variant) -> bool:
    return is_target and is_instance_valid(workshop) and workshop.can_drop_record(data)

func _drop_data(_at: Vector2, data: Variant) -> void:
    if _can_drop_data(_at,data):
        workshop.drop_record(data)
