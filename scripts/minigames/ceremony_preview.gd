extends Node2D
## Maquete do salão real, sem pessoas. Mesma arte, disposição e escala dos
## objetos do mundo; nenhuma alteração no cenário ou na ordem durante a edição.
const DECOR=preload("res://scripts/world/chapel_decor.gd")
const COFFIN=preload("res://scripts/world/chapel_coffin_art.gd")
var order: Dictionary={}
var choices: Dictionary={}

func setup(value: Dictionary, decorations: Dictionary) -> void:
    order=value.duplicate(true)
    choices=decorations.duplicate(true)
    queue_redraw()

func _draw() -> void:
    DECOR.paint_architecture(self)
    DECOR.paint_ambient(self,int(choices.get("light",-1)))
    COFFIN.paint(self,{"coffin":order.get("coffin",{}),"progress":{}})
    DECOR.paint_flowers(self,int(choices.get("flowers",-1)))
    DECOR.paint_lights(self,int(choices.get("light",-1)))
    DECOR.paint_chairs(self,int(choices.get("chairs",0)))
    DECOR.paint_music(self,int(choices.get("music",-1)))
    DECOR.paint_memorial(self,order,int(choices.get("tribute",-1)))
