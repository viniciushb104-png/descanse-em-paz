extends RefCounted
## Animação compartilhada, ancorada pelo pé; não interfere nas colisões.
const PUMPKINS=preload("res://scripts/systems/halloween_pumpkins.gd")

const POSES := {
    "repouso":preload("res://assets/sprites/halloween/animation/repouso.png"),
    "asas_altas":preload("res://assets/sprites/halloween/animation/asas_altas.png"),
    "asas_baixas":preload("res://assets/sprites/halloween/animation/asas_baixas.png"),
    "feliz":preload("res://assets/sprites/halloween/animation/feliz.png"),
    "surpresa":preload("res://assets/sprites/halloween/animation/surpresa.png"),
    "determinado":preload("res://assets/sprites/halloween/animation/determinado.png"),
    "pouso":preload("res://assets/sprites/halloween/animation/pouso.png"),
    "salto":preload("res://assets/sprites/halloween/animation/salto.png"),
    "magia":preload("res://assets/sprites/halloween/animation/magia.png")
}
const SEQUENCES := {
    "repouso":["repouso","repouso","feliz","repouso"],
    "voo":["asas_altas","repouso","asas_baixas","repouso"],
    "salto":["pouso","salto","repouso","pouso"],
    "feliz":["feliz","feliz","repouso"],
    "surpresa":["surpresa","surpresa","repouso"],
    "determinado":["determinado"],
    "magia":["magia","feliz","magia"]
}

static func frame_name(pose: String,time: float) -> String:
    var sequence: Array=SEQUENCES.get(pose,SEQUENCES["repouso"])
    return sequence[posmod(floori(time*8.0),sequence.size())]

static func draw_at(ctx: CanvasItem,id: String,foot: Vector2,extent: float,pose: String,time: float) -> void:
    var jump:=0.0
    var scale_x:=1.0
    var scale_y:=1.0
    match pose:
        "voo":
            jump=7.0+sin(time*5.0)*4.0
            scale_x=1.0+sin(time*9.0)*0.05
            scale_y=1.0+cos(time*9.0)*0.07
        "salto":
            jump=absf(sin(time*4.0))*12.0
            scale_x=1.08-jump*0.008
            scale_y=0.92+jump*0.012
        "feliz":
            jump=absf(sin(time*6.0))*5.0
            scale_y=1.03+sin(time*6.0)*0.04
        "magia":
            jump=5.0+sin(time*4.0)*3.0
            scale_x=1.0+sin(time*5.0)*0.04
        _:
            scale_y=1.0+sin(time*3.0)*0.025
    var actual:=Vector2(extent*scale_x,extent*scale_y)
    if pose=="magia":
        for i in range(4):
            var p:=foot+Vector2.from_angle(time*2.1+float(i)*PI/2.0)*extent*0.47-Vector2(0,extent*0.4)
            ctx.draw_circle(p,2.0,Color("#d5a3ff"))
    if id=="asas_do_medo":
        var texture: Texture2D=POSES[frame_name(pose,time)]
        var size:=actual*1.15
        ctx.draw_texture_rect(texture,Rect2(foot-Vector2(size.x/2.0,size.y+jump),size),false)
    else:
        ctx.draw_texture_rect(PUMPKINS.texture(id),PUMPKINS.fit(id,Rect2(foot-Vector2(actual.x/2.0,actual.y+jump),actual)),false)
