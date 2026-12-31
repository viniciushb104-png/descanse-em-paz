extends RefCounted
## Biblioteca única de objetos municipais. O pé permanece na mesma posição
## mesmo quando a arte tem outra proporção; não altera colisões nem interações.
const TEXTURES := {
    "statue":preload("res://assets/props/municipal/statue.png"),
    "fountain":preload("res://assets/props/municipal/fountain.png"),
    "bench":preload("res://assets/props/municipal/bench.png"),
    "lantern":preload("res://assets/props/municipal/lantern.png"),
    "hedge":preload("res://assets/props/municipal/hedge.png"),
    "flowerbed":preload("res://assets/props/municipal/flowerbed.png"),
    "family_plot":preload("res://assets/props/municipal/family_plot.png"),
    "family_plot_alt":preload("res://assets/props/municipal/family_plot_alt.png"),
    "hearse":preload("res://assets/props/municipal/hearse.png")
}
static func fit(tex: Texture2D,area: Rect2) -> Rect2:
    var natural:=tex.get_size()
    var factor:=minf(area.size.x/natural.x,area.size.y/natural.y)
    var size:=natural*factor
    return Rect2(area.get_center().x-size.x*0.5,area.end.y-size.y,size.x,size.y)
static func draw_texture_in(ctx: Node2D,tex: Texture2D,area: Rect2,tint: Color=Color.WHITE) -> void:
    var rect:=fit(tex,area)
    if ctx.has_method("accept_stamp") and not bool(ctx.call("accept_stamp",rect)): return
    ctx.draw_texture_rect(tex,rect,false,tint)
static func draw_in(ctx: Node2D,key: String,area: Rect2,tint: Color=Color.WHITE) -> void:
    if TEXTURES.has(key): draw_texture_in(ctx,TEXTURES[key],area,tint)
static func draw_at(ctx: Node2D,tex: Texture2D,p: Vector2,h: float,max_width: float=160.0) -> void:
    draw_texture_in(ctx,tex,Rect2(p.x-max_width/2.0,p.y-h,max_width,h))
