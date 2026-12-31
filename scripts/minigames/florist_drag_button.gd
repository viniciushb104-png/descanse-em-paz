extends Button
## A montagem também funciona por toque/clique, sem exigir arrastar.
var workshop: Control
var kind: String
var flower_id: String
var slot_index: int=-1

func configure(owner_workshop: Control,source_kind: String,id: String="",index: int=-1) -> void:
    workshop=owner_workshop
    kind=source_kind
    flower_id=id
    slot_index=index

func _get_drag_data(_at_position: Vector2) -> Variant:
    if disabled or not is_instance_valid(workshop): return null
    var id:=flower_id if kind=="palette" else str(workshop.stems[slot_index])
    if id.is_empty() or not workshop.ART.has(id): return null
    var preview:=TextureRect.new()
    preview.texture=workshop.ART[id]
    preview.custom_minimum_size=Vector2(70,88)
    preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    preview.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
    set_drag_preview(preview)
    return {"kind":kind,"flower":id,"slot":slot_index}

func _can_drop_data(_at_position: Vector2,data: Variant) -> bool:
    return kind=="slot" and is_instance_valid(workshop) and workshop.can_drop_to(slot_index,data)

func _drop_data(_at_position: Vector2,data: Variant) -> void:
    if _can_drop_data(_at_position,data): workshop.drop_on_slot(slot_index,data)
