extends Node2D
## Camada acima do jogador (15 + 1), exclusiva da capela.
func _ready() -> void:
    z_index = 18
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
    var layer: Node2D = get_parent()
    if layer.room=="chapel":
        layer.paint_chapel_foreground(self)
