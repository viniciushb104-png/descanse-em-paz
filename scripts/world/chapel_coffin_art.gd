extends RefCounted
## Arte modular: base aberta, homenageado, tampa fechada e borda frontal opcional.
## Mantem proporcoes dos sprites e um encaixe comum para os doze modelos.
const OCCLUSION = preload("res://scripts/world/chapel_occlusion.gd")
const COFFINS = preload("res://scripts/systems/coffin_catalog.gd")
const LORE = preload("res://scripts/systems/funeral_lore.gd")
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const DIR := "res://assets/sprites/coffins/"
const OPEN = preload("res://assets/sprites/coffins/serenidade/aberto.png")
const LID = preload("res://assets/sprites/coffins/serenidade/tampa.png")
const OPEN_RECT := Rect2(528,235,94,184)
const BODY_RECT := Rect2(547,259,56,133)
const SOLID_RECT := Rect2(541,251,68,164)
const LID_BASE := Rect2(707,180,61,27)
const INTERACT_POINT := Vector2(575,435)

## Áreas internas em coordenadas normalizadas da textura ORIGINAL (incluindo
## a margem transparente). Os sprites dos modelos têm proporções distintas.
## Mantêm rosto, ombros, mãos e pés afastados da madeira e dos ornamentos.
const BODY_SLOTS := {
    "serenidade":Rect2(0.21,0.13,0.58,0.74),
    "ultimo_suspiro":Rect2(0.32,0.17,0.36,0.61),
    "descanso_eterno":Rect2(0.32,0.11,0.36,0.72),
    "lirio_branco":Rect2(0.31,0.10,0.38,0.73),
    "rosa_da_saudade":Rect2(0.30,0.13,0.40,0.67),
    "memorias":Rect2(0.29,0.13,0.42,0.65),
    "vesper":Rect2(0.28,0.11,0.44,0.72),
    "jardim_celestial":Rect2(0.30,0.13,0.40,0.65),
    "nocturne":Rect2(0.29,0.13,0.42,0.65),
    "requiem":Rect2(0.28,0.14,0.44,0.65),
    "eternum":Rect2(0.31,0.14,0.38,0.66),
    "legado":Rect2(0.29,0.14,0.42,0.64),
}
const PEOPLE_DIR := "res://assets/sprites/funeral_people/"


static func model_id(order: Dictionary) -> String:
    var quote: Dictionary = order.get("coffin",{})
    var id := str(quote.get("model",COFFINS.DEFAULT))
    return id if COFFINS.MODELS.has(id) else COFFINS.DEFAULT

static func optional_texture(path: String) -> Texture2D:
    if ResourceLoader.exists(path,"Texture2D"):
        return load(path) as Texture2D
    return null

static func model_texture(id: String, part: String) -> Texture2D:
    if id == COFFINS.DEFAULT:
        if part == "aberto":
            return OPEN
        if part == "tampa":
            return LID
    return optional_texture(DIR+id+"/"+part+".png")

static func fit(tex: Texture2D, area: Rect2) -> Rect2:
    var size := tex.get_size()
    var factor := minf(area.size.x/maxf(1.0,size.x),area.size.y/maxf(1.0,size.y))
    var fitted := size*factor
    return Rect2(area.get_center()-fitted*0.5,fitted)

## A tampa passa a cobrir o caixão depois da despedida, inclusive em saves
## antigos concluídos. O vazio da capela continua como demonstração do modelo.
static func closed(order: Dictionary) -> bool:
    return not order.is_empty() and (WAKE.done(order) or bool(WAKE.state(order).get("farewell",false)))

static func person_texture(order: Dictionary) -> Texture2D:
    if order.is_empty() or closed(order):
        return null
    var story: Dictionary = LORE.story(str(order.get("id","")))
    var id := str(story.get("sprite",""))
    return optional_texture(PEOPLE_DIR+id+".png") if not id.is_empty() else null

static func person_area(id: String, base_tex: Texture2D) -> Rect2:
    var base_area := fit(base_tex,OPEN_RECT)
    var normalized: Rect2 = BODY_SLOTS.get(id,BODY_SLOTS[COFFINS.DEFAULT])
    return Rect2(base_area.position+normalized.position*base_area.size,normalized.size*base_area.size)

static func paint(ctx: Node2D, order: Dictionary, foot: Vector2 = Vector2(INF,INF), foreground: bool = false) -> void:
    var id := model_id(order)
    var base_tex := model_texture(id,"aberto")
    var lid_tex := model_texture(id,"tampa")
    var provisional := base_tex == null or lid_tex == null
    if base_tex == null:
        base_tex = OPEN
    if lid_tex == null:
        lid_tex = LID
    var draw_coffin := OCCLUSION.draws_in_pass(OPEN_RECT,SOLID_RECT.end.y,foot,foreground)
    if closed(order) and draw_coffin:
        # O modelo autorizado é preservado; a tampa não aparece duplicada
        # junto à parede e nenhum sprite da pessoa permanece visível.
        var closed_tex := model_texture(id,"fechado")
        if closed_tex == null:
            closed_tex = lid_tex
        ctx.draw_texture_rect(closed_tex,fit(closed_tex,OPEN_RECT),false)
    elif not closed(order):
        # Margem inclui a pequena rotação da tampa apoiada.
        if OCCLUSION.draws_in_pass(Rect2(698,78,78,141),LID_BASE.end.y,foot,foreground):
            ctx.draw_set_transform(Vector2(737,148),-0.10)
            ctx.draw_texture_rect(lid_tex,fit(lid_tex,Rect2(-32,-66,64,132)),false)
            ctx.draw_set_transform(Vector2.ZERO)
        if not draw_coffin:
            return
        ctx.draw_texture_rect(base_tex,fit(base_tex,OPEN_RECT),false)
        var body := person_texture(order)
        if body != null:
            ctx.draw_texture_rect(body,fit(body,person_area(id,base_tex)),false)
        var rim := model_texture(id,"borda_frontal")
        if rim != null:
            ctx.draw_texture_rect(rim,fit(base_tex,OPEN_RECT),false)
    if draw_coffin and provisional and not order.is_empty():
        ctx.draw_string(ThemeDB.fallback_font,Vector2(641,220),"Arte provisoria: "+str(COFFINS.MODELS[id]["name"]),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#eadfd0"))
