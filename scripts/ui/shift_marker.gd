extends Node2D
## Marca o ponto interativo somente quando o jogador está perto.
## Não é um mapa de rota nem um ponto de teletransporte.
var phase:=0.0
func _ready() -> void:
    z_index=24
    visible=false
func _process(delta: float) -> void:
    if not visible: return
    phase=fmod(phase+delta,TAU)
    queue_redraw()
func _draw() -> void:
    var alpha:=0.65+sin(phase*3.0)*0.18
    var tone:=Color(0.95,0.76,0.47,alpha)
    draw_arc(Vector2.ZERO,24,0,TAU,28,Color(0.1,0.06,0.15,0.85),4.0)
    draw_arc(Vector2.ZERO,24,0,TAU,28,tone,2.0)
    for p in [Vector2(0,-30),Vector2(30,0),Vector2(0,30),Vector2(-30,0)]:
        draw_circle(p,2.5,tone)
