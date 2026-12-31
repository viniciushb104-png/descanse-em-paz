extends RefCounted
## Uma única fonte de geometria para desenho e circulação. As opções da
## cerimônia são as mesmas do save; não há estado visual paralelo.
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const OCCLUSION = preload("res://scripts/world/chapel_occlusion.gd")
const COFFIN = preload("res://scripts/world/chapel_coffin_art.gd")
const ARCHITECTURE = preload("res://assets/interiors/chapel/architecture.webp")
const CHAIR = preload("res://assets/interiors/chapel/chair.png")
# A cadeira frontal aprovada permanece no acervo. As fileiras olham para
# o altar, e os dois arcos usam a mesma perspectiva traseira espelhada.
const CHAIR_BACK = preload("res://assets/interiors/chapel/chair_back.png")
const CHAIR_BACK_ANGLE = preload("res://assets/interiors/chapel/chair_back_angle.png")
const LIGHT_ART := [
    preload("res://assets/interiors/chapel/light_candles.png"),
    preload("res://assets/interiors/chapel/light_amber.png"),
    preload("res://assets/interiors/chapel/light_soft.png"),
    preload("res://assets/interiors/chapel/light_natural.png")
]
const ALTAR_LIGHTS := [
    preload("res://assets/interiors/chapel/refined/altar_candles.png"),
    preload("res://assets/interiors/chapel/refined/altar_amber.png"),
    preload("res://assets/interiors/chapel/refined/altar_soft.png"),
    preload("res://assets/interiors/chapel/refined/altar_natural.png")
]
const ALTAR_FLOWERS := [
    preload("res://assets/interiors/chapel/refined/bowl_lily.png"),
    preload("res://assets/interiors/chapel/refined/bowl_rose.png"),
    preload("res://assets/interiors/chapel/refined/bowl_daisy.png"),
    preload("res://assets/interiors/chapel/refined/bowl_violet.png")
]
const ANSELMO_PROFILES := {
    "left":preload("res://assets/interiors/chapel/refined/anselmo_profile_left.png"),
    "right":preload("res://assets/interiors/chapel/refined/anselmo_profile_right.png")
}
const GUEST_BACKS := {
    "guest_woman":preload("res://assets/interiors/chapel/refined/guest_woman_back.png"),
    "guest_man":preload("res://assets/interiors/chapel/refined/guest_man_back.png")
}
static var glow_texture: GradientTexture2D
static var seating_icons: Dictionary={}

const MUSIC_NEUTRAL = preload("res://assets/interiors/chapel/music_neutral.png")
const MUSIC_ART := [
    preload("res://assets/interiors/chapel/music_piano.png"),
    preload("res://assets/interiors/chapel/music_organ.png"),
    preload("res://assets/interiors/chapel/music_violin.png"),
    preload("res://assets/interiors/chapel/music_silence.png")
]
const FLOWER_NEUTRAL = preload("res://assets/interiors/chapel/flowers_vase.png")
const FLOWER_ART := [
    preload("res://assets/interiors/chapel/flowers_lily.png"),
    preload("res://assets/interiors/chapel/flowers_rose.png"),
    preload("res://assets/interiors/chapel/flowers_daisy.png"),
    preload("res://assets/interiors/chapel/flowers_violet.png")
]
const TRIBUTE_TABLE = preload("res://assets/interiors/chapel/tribute_table.png")
const TRIBUTE_LETTER = preload("res://assets/interiors/chapel/tribute_letter.png")
const TRIBUTE_WATCH = preload("res://assets/interiors/chapel/tribute_watch.png")
const PORTRAIT_NEUTRAL = preload("res://assets/interiors/chapel/portraits/neutral.png")
const PORTRAIT_ART := {
    "ernesto_vale":preload("res://assets/interiors/chapel/portraits/ernesto_vale.png"),
    "artur_jardineiro":preload("res://assets/interiors/chapel/portraits/artur_jardineiro.png"),
    "rosa_costureira":preload("res://assets/interiors/chapel/portraits/rosa_costureira.png"),
    "augusto_musico":preload("res://assets/interiors/chapel/portraits/augusto_musico.png")
}
const FLOWERS := [Vector2(275,245),Vector2(460,310),Vector2(690,310)]
const LIGHTS := [Vector2(875,245),Vector2(490,240),Vector2(660,240)]
const TRIBUTE_BASE := Rect2(548,183,54,24)
const MUSIC_BASE := Rect2(927,377,88,37)
const ATTENDANT_FEET := Vector2(155,370)
const VISITOR_FEET := Vector2(800,465)
const GUEST_FEET := [Vector2(470,406),Vector2(680,406)]

static func chairs(arrangement: int) -> Array[Vector2]:
    var result: Array[Vector2] = []
    if arrangement==1:
        # Dois arcos, com corredor central e pontos de atendimento livres.
        var left := [Vector2(265,325),Vector2(325,355),Vector2(420,380),Vector2(435,456),Vector2(385,507),Vector2(275,463)]
        for p in left:
            result.append(p)
            result.append(Vector2(1150.0-p.x,p.y))
    else:
        for row in range(1 if arrangement==2 else 2):
            for x in [300.0,362.0,424.0,726.0,788.0,850.0]:
                result.append(Vector2(x,392.0+68.0*row))
    result.sort_custom(func(a:Vector2,b:Vector2) -> bool: return a.y<b.y)
    return result

static func chair_base(p: Vector2) -> Rect2:
    return Rect2(p-Vector2(18,7),Vector2(36,17))

static func npc_base(feet: Vector2) -> Rect2:
    return Rect2(feet-Vector2(15,8),Vector2(30,13))

## A presença de cada pessoa é compartilhada pela arte e pelas colisões.
## Visitantes anônimos não recebem a identidade do cliente ou homenageado.
static func people(order: Dictionary) -> Array[Dictionary]:
    var state := WAKE.state(order)
    var entries: Array[Dictionary] = [{"id":"anselmo","feet":ATTENDANT_FEET,"label":"ANSELMO"}]
    if order.is_empty() or bool(state["done"]):
        entries.append({"id":"eudoxia","feet":VISITOR_FEET,"label":"EUDÓXIA"})
    else:
        entries.append({"id":"family","feet":VISITOR_FEET,"label":"FAMÍLIA"})
    if bool(state["received"]) and not bool(state["done"]):
        entries.append({"id":"guest_woman","feet":GUEST_FEET[0],"label":""})
        entries.append({"id":"guest_man","feet":GUEST_FEET[1],"label":""})
    return entries

static func solid_rects(order: Dictionary) -> Array[Rect2]:
    var state := WAKE.state(order)
    var choices: Dictionary = state["choices"]
    var solids: Array[Rect2] = [COFFIN.SOLID_RECT,TRIBUTE_BASE,MUSIC_BASE]
    for person in people(order):
        solids.append(npc_base(person["feet"]))
    if not COFFIN.closed(order):
        solids.append(COFFIN.LID_BASE)
    for p in chairs(int(choices.get("chairs",0))):
        solids.append(chair_base(p))
    for p in FLOWERS:
        solids.append(Rect2(p+Vector2(-11,12),Vector2(22,15)))
    for p in LIGHTS:
        solids.append(Rect2(p+Vector2(-7,12),Vector2(14,16)))
    return solids

static func paint_architecture(ctx: Node2D) -> void:
    # A imagem gerada tem parede de 29% e piso até 94%. Remapeamos apenas
    # as três faixas verticais, mantendo a antiga área lógica y=164..575.
    var size := ARCHITECTURE.get_size()
    var split_top := size.y*0.294
    var split_bottom := size.y*0.940
    ctx.draw_texture_rect_region(ARCHITECTURE,Rect2(0,0,1152,164),Rect2(0,0,size.x,split_top))
    ctx.draw_texture_rect_region(ARCHITECTURE,Rect2(0,164,1152,411),Rect2(0,split_top,size.x,split_bottom-split_top))
    ctx.draw_texture_rect_region(ARCHITECTURE,Rect2(0,575,1152,73),Rect2(0,split_bottom,size.x,size.y-split_bottom))

## +1: assento voltado para cima/direita, -1: cima/esquerda, 0: altar.
static func chair_orientation(p: Vector2, arrangement: int) -> int:
    if arrangement!=1:
        return 0
    return 1 if p.x<575.0 else -1

static func chair_texture(arrangement: int) -> Texture2D:
    return CHAIR_BACK_ANGLE if arrangement==1 else CHAIR_BACK

## O ícone representa as posições reais do salão, não um modelo de cadeira.
static func seating_icon(arrangement: int) -> Texture2D:
    var value:=clampi(arrangement,0,2)
    if seating_icons.has(value): return seating_icons[value]
    var image:=Image.create(96,76,false,Image.FORMAT_RGBA8)
    image.fill(Color.TRANSPARENT)
    image.fill_rect(Rect2i(35,3,26,7),Color("#d8b882"))
    image.fill_rect(Rect2i(46,15,4,57),Color("#6c475e"))
    for p in chairs(value):
        var x:=clampi(roundi((p.x-230.0)/690.0*86.0)+5,4,88)
        var y:=clampi(roundi((p.y-300.0)/240.0*56.0)+14,14,67)
        image.fill_rect(Rect2i(x-3,y-3,7,9),Color("#d6ac77"))
        image.fill_rect(Rect2i(x-2,y-2,5,7),Color("#8f3e60"))
    var texture:=ImageTexture.create_from_image(image)
    seating_icons[value]=texture
    return texture

static func anselmo_direction(delta: Vector2) -> String:
    if delta.length()>=160.0: return "front"
    if absf(delta.x)>absf(delta.y): return "left" if delta.x<0.0 else "right"
    return "back" if delta.y<0.0 else "front"

static func paint_chairs(ctx: Node2D, arrangement: int, foot: Vector2 = Vector2(INF,INF), foreground: bool = false) -> void:
    var tex := chair_texture(arrangement)
    for p in chairs(arrangement):
        var area := Rect2(p-Vector2(23,52),Vector2(46,62))
        if not foreground:
            paint_pool(ctx,Rect2(p-Vector2(23,9),Vector2(46,22)),Color(0.08,0.035,0.09,0.42))
        if not OCCLUSION.draws_in_pass(area,chair_base(p).end.y,foot,foreground):
            continue
        if chair_orientation(p,arrangement)==-1:
            ctx.draw_set_transform(Vector2(p.x,0),0.0,Vector2(-1,1))
            ctx.draw_texture_rect(tex,COFFIN.fit(tex,Rect2(-23,area.position.y,46,62)),false)
            ctx.draw_set_transform(Vector2.ZERO)
        else:
            ctx.draw_texture_rect(tex,COFFIN.fit(tex,area),false)

## Sem escolha, a lanterna apagada mantém a estação identificável.
static func light_texture(choice: int) -> Texture2D:
    return LIGHT_ART[choice] if choice>=0 and choice<LIGHT_ART.size() else LIGHT_ART[3]

## Gradiente reutilizado em vez de círculos concêntricos ou sombras retangulares.
static func gradient() -> GradientTexture2D:
    if glow_texture==null:
        var colors:=Gradient.new()
        colors.offsets=PackedFloat32Array([0.0,0.35,0.72,1.0])
        colors.colors=PackedColorArray([Color(1,1,1,0.95),Color(1,1,1,0.60),Color(1,1,1,0.15),Color(1,1,1,0)])
        glow_texture=GradientTexture2D.new()
        glow_texture.width=128
        glow_texture.height=128
        glow_texture.gradient=colors
        glow_texture.fill=GradientTexture2D.FILL_RADIAL
        glow_texture.fill_from=Vector2(0.5,0.5)
        glow_texture.fill_to=Vector2(1,0.5)
    return glow_texture

static func paint_pool(ctx: Node2D, rect: Rect2, tint: Color) -> void:
    ctx.draw_texture_rect(gradient(),rect,false,tint)

static func light_tone(choice: int) -> Color:
    return [Color("#ffdb93"),Color("#ffb05f"),Color("#c3a8fa")][clampi(choice,0,2)]

static func flicker(choice: int, elapsed: float, index: int=0) -> float:
    if choice!=0 and choice!=1: return 1.0
    return 0.92+0.055*sin(elapsed*3.5+index*1.4)+0.025*sin(elapsed*6.7+index*0.7)

static func paint_ambient(ctx: Node2D, choice: int, elapsed: float=0.0) -> void:
    if choice==3:
        # A claridade acompanha os três vitrais, sem polígonos opacos sobre o piso.
        for i in range(3):
            var x: float=[432.0,575.0,713.0][i]
            ctx.draw_set_transform(Vector2(x+30,255),-0.27,Vector2.ONE)
            paint_pool(ctx,Rect2(-75,-100,150,200),Color(0.94,0.80,1.0,0.23))
            ctx.draw_set_transform(Vector2.ZERO)
    elif choice>=0 and choice<3:
        for i in range(LIGHTS.size()):
            var p: Vector2=LIGHTS[i]
            var radius: float=[75.0,92.0,80.0][choice]
            var tint:=light_tone(choice)
            tint.a=0.27*flicker(choice,elapsed,i)
            paint_pool(ctx,Rect2(p-Vector2(radius,18),Vector2(radius*2,84)),tint)

static func fixture_texture(choice: int, index: int) -> Texture2D:
    if index==0: return light_texture(choice)
    return ALTAR_LIGHTS[choice] if choice>=0 and choice<ALTAR_LIGHTS.size() else ALTAR_LIGHTS[3]

static func paint_lights(ctx: Node2D, choice: int, foot: Vector2=Vector2(INF,INF), foreground: bool=false, elapsed: float=0.0) -> void:
    for i in range(LIGHTS.size()):
        var p: Vector2=LIGHTS[i]
        var tex:=fixture_texture(choice,i)
        var base:=Rect2(p+Vector2(-7,12),Vector2(14,16))
        if not foreground:
            paint_pool(ctx,Rect2(p+Vector2(-16,16),Vector2(32,18)),Color(0.08,0.035,0.09,0.50))
        var height:=73.0 if i==0 else 49.0
        var area:=Rect2(p.x-25,p.y+28-height,50,height)
        var fitted:=COFFIN.fit(tex,area)
        fitted.position.y=area.end.y-fitted.size.y
        if OCCLUSION.draws_in_pass(fitted,base.end.y,foot,foreground):
            if choice>=0 and choice<3:
                var glow:=light_tone(choice)
                glow.a=0.30*flicker(choice,elapsed,i)
                paint_pool(ctx,Rect2(fitted.get_center().x-34,fitted.position.y-23,68,66),glow)
            ctx.draw_texture_rect(tex,fitted,false)


## A estação aparece sempre, inclusive sem ordem ou escolha de música.
## "Silêncio" é uma escolha explícita, diferente do estado neutro (-1).
static func music_texture(choice: int) -> Texture2D:
    return MUSIC_ART[choice] if choice>=0 and choice<MUSIC_ART.size() else MUSIC_NEUTRAL

static func paint_music(ctx: Node2D, choice: int, foot: Vector2 = Vector2(INF,INF), foreground: bool = false) -> void:
    var tex := music_texture(choice)
    var area := Rect2(MUSIC_BASE.position.x,MUSIC_BASE.end.y-104,MUSIC_BASE.size.x,104)
    var fitted := COFFIN.fit(tex,area)
    fitted.position.y=area.end.y-fitted.size.y
    if not foreground:
        paint_pool(ctx,MUSIC_BASE.grow(8),Color(0.08,0.035,0.09,0.42))
    if OCCLUSION.draws_in_pass(fitted,MUSIC_BASE.end.y,foot,foreground):
        ctx.draw_texture_rect(tex,fitted,false)


static func flower_texture(choice: int) -> Texture2D:
    return FLOWER_ART[choice] if choice>=0 and choice<FLOWER_ART.size() else FLOWER_NEUTRAL

static func arrangement_texture(choice: int,index: int) -> Texture2D:
    if index==0 or choice<0 or choice>=ALTAR_FLOWERS.size(): return flower_texture(choice)
    return ALTAR_FLOWERS[choice]

static func paint_flowers(ctx: Node2D, choice: int, foot: Vector2 = Vector2(INF,INF), foreground: bool = false) -> void:
    for i in range(FLOWERS.size()):
        var p: Vector2=FLOWERS[i]
        var tex:=arrangement_texture(choice,i)
        var base := Rect2(p+Vector2(-11,12),Vector2(22,15))
        if not foreground:
            paint_pool(ctx,base.grow(5),Color(0.08,0.035,0.09,0.42))
        # O vaso neutro mantém a altura da parte inferior do arranjo,
        # sem aumentar de tamanho artificialmente quando não há flores.
        var height := 38.0 if tex==FLOWER_NEUTRAL else (70.0 if i==0 else 52.0)
        var area := Rect2(p.x-30,p.y+27-height,60,height)
        var fitted := COFFIN.fit(tex,area)
        fitted.position.y=area.end.y-fitted.size.y
        if OCCLUSION.draws_in_pass(fitted,base.end.y,foot,foreground):
            ctx.draw_texture_rect(tex,fitted,false)


## O retrato utiliza a mesma identidade ficcional do sprite no caixão.
## Não usa o nome do cliente e não inventa rosto para ordens genéricas.
static func portrait_texture(order: Dictionary) -> Texture2D:
    var memory: Dictionary = COFFIN.LORE.story(str(order.get("id","")))
    return PORTRAIT_ART.get(str(memory.get("sprite","")),PORTRAIT_NEUTRAL) as Texture2D

static func memorial_portrait(order: Dictionary, choice: int) -> Texture2D:
    if choice<0:
        return PORTRAIT_NEUTRAL
    if choice==0:
        return portrait_texture(order)
    return null

## O item pessoal é um relógio de bolso, conforme a história de Augusto.
## O modelo neutro não atribui um rosto à família.
static func memorial_item_texture(order: Dictionary, choice: int) -> Texture2D:
    match choice:
        1: return TRIBUTE_LETTER
        2: return TRIBUTE_WATCH
        3: return null
    return memorial_portrait(order,choice)

static func paint_memorial(ctx: Node2D, order: Dictionary, choice: int, foot: Vector2 = Vector2(INF,INF), foreground: bool = false) -> void:
    var area := Rect2(TRIBUTE_BASE.position.x,TRIBUTE_BASE.end.y-32,TRIBUTE_BASE.size.x,32)
    var table := COFFIN.fit(TRIBUTE_TABLE,area)
    table.position.y=area.end.y-table.size.y
    var tex := memorial_item_texture(order,choice)
    if tex==null:
        if OCCLUSION.draws_in_pass(table,TRIBUTE_BASE.end.y,foot,foreground):
            ctx.draw_texture_rect(TRIBUTE_TABLE,table,false)
        return
    # Todos os objetos descansam sobre o tampo, e não no chão.
    var item_height := 65.0 if choice<=0 else 34.0
    var item_width := 47.0 if choice<=0 else 42.0
    var item_area := Rect2(Vector2(table.get_center().x-item_width*0.5,table.position.y+6-item_height),Vector2(item_width,item_height))
    var fitted := COFFIN.fit(tex,item_area)
    fitted.position.y=item_area.end.y-fitted.size.y
    if OCCLUSION.draws_in_pass(table.merge(fitted),TRIBUTE_BASE.end.y,foot,foreground):
        ctx.draw_texture_rect(TRIBUTE_TABLE,table,false)
        ctx.draw_texture_rect(tex,fitted,false)
