extends RefCounted
## Mapa V0.4: as artes reais (PNG atlases) em blocos coerentes.
## Renderizacao separada em terreno, caminhos, predios e decoracao.
## Camera inicial exibe todo o terreno, para evitar cortes de edificios.
const PROPS = preload("res://scripts/world/municipal_props.gd")
const LAMP_AREAS := [Rect2(622,532,29,73),Rect2(851,536,29,73),Rect2(1080,534,29,73),Rect2(1240,537,29,73)]
const BOUNDARIES = preload("res://scripts/world/boundary_art.gd")
const PUMPKINS = preload("res://scripts/systems/halloween_pumpkins.gd")
const ATLAS: Texture2D = preload("res://assets/art/world.png")
const CHARACTERS: Texture2D = preload("res://assets/art/characters.png")
const SPRITES = {
    "grass": Rect2(3, 3, 40, 40),
    "flowers_grass": Rect2(47, 3, 40, 40),
    "stone_path": Rect2(91, 3, 40, 40),
    "earth": Rect2(135, 3, 40, 40),
    "wall": Rect2(179, 3, 137, 80),
    "gate": Rect2(320, 3, 198, 100),
    "fence": Rect2(522, 3, 112, 87),
    "grave_a": Rect2(638, 3, 48, 65),
    "grave_b": Rect2(690, 3, 52, 65),
    "grave_c": Rect2(746, 3, 46, 65),
    "plot": Rect2(796, 3, 57, 65),
    "family_plot": Rect2(3, 107, 150, 70),
    "bush": Rect2(157, 107, 52, 52),
    "flowerbed": Rect2(213, 107, 62, 46),
    "hedge": Rect2(279, 107, 54, 52),
    "tree": Rect2(337, 107, 174, 187),
    "lantern": Rect2(515, 107, 38, 92),
    "bench": Rect2(557, 107, 86, 64),
    "pumpkin": Rect2(647, 107, 35, 45),
    "statue": Rect2(686, 107, 138, 138),
    "fountain": Rect2(3, 298, 207, 137),
    "office": Rect2(214, 298, 300, 223),
    "shed": Rect2(518, 298, 250, 188)
}
const NPC_RECTS = {
    "osvaldo_down_0": Rect2(3, 92, 52, 65),
    "osvaldo_down_1": Rect2(59, 92, 52, 65),
    "baltazar_down_0": Rect2(3, 161, 53, 70),
    "baltazar_down_1": Rect2(60, 161, 53, 70)
}
const GREEN := Color("#34473b")
const STONE := Color("#79697b")
const LIGHT := Color("#f6e3be")

static func stamp(ctx: Node2D, key: String, x: float, y: float, w: float, h: float, opacity: float = 1.0) -> void:
    if PROPS.TEXTURES.has(key):
        PROPS.draw_in(ctx,key,Rect2(x,y,w,h),Color(1,1,1,opacity))
        return
    if ctx.has_method("accept_stamp") and not bool(ctx.call("accept_stamp",Rect2(x,y,w,h))):
        return
    var is_npc: bool = NPC_RECTS.has(key)
    var area: Dictionary = NPC_RECTS if is_npc else SPRITES
    if not area.has(key):
        return
    var texture: Texture2D = CHARACTERS if is_npc else ATLAS
    ctx.draw_texture_rect_region(texture, Rect2(x, y, w, h), area[key], Color(1, 1, 1, opacity), false, true)

# Piso em GroundLayer; este modulo renderiza apenas objetos e NPCs.
static func paint(ctx: Node2D, reserved: bool, time_minute: float) -> void:
    paint_buildings(ctx)
    paint_plots(ctx, reserved)
    paint_decoration(ctx)
    paint_characters(ctx, time_minute)
    if time_minute > 1020.0:
        var alpha: float = clampf((time_minute - 1020.0) / 120.0, 0.0, 0.12)
        ctx.draw_rect(Rect2(0, 0, 1536, 960), Color(0.03, 0.03, 0.12, alpha), true)

static func paint_buildings(ctx: Node2D) -> void:
    # Topo inteiro da capela e do galpao fica dentro do mundo.
    stamp(ctx, "office", 168, 116, 466, 315)
    stamp(ctx, "shed", 1101, 132, 340, 226)
    BOUNDARIES.paint_cemetery(ctx)

static func paint_plots(ctx: Node2D, _reserved: bool) -> void:
    # As 10 covas/tumulos vao agora em GravesLayer, com PNG individual.
    # Restam aqui apenas os cercados familiares da composicao anterior.
    stamp(ctx, "family_plot", 132, 672, 180, 118)
    stamp(ctx, "family_plot_alt", 333, 687, 159, 99)

static func paint_decoration(ctx: Node2D) -> void:
    stamp(ctx, "statue", 89, 305, 137, 143)
    stamp(ctx, "fountain", 466, 730, 160, 112)
    stamp(ctx, "bench", 260, 465, 104, 62)
    for area in LAMP_AREAS:
        PROPS.draw_in(ctx,"lantern",area)
    for item in PUMPKINS.LOBBY:
        # O mascote alado é desenhado na camada animada LobbyBeauty.
        if item["id"]!="asas_do_medo":
            PUMPKINS.draw_in(ctx,item["id"],item["bounds"])
    for p in [Vector2(600, 445), Vector2(985, 342), Vector2(930, 862), Vector2(192, 827)]:
        stamp(ctx, "flowerbed", p.x, p.y, 66, 46)
    for p in [Vector2(80, 452), Vector2(475, 480), Vector2(1342, 624)]:
        stamp(ctx, "hedge", p.x, p.y, 62, 57)

static func paint_characters(ctx: Node2D, time_minute: float) -> void:
    stamp(ctx, "osvaldo_down_0" if int(time_minute / 3.0) % 2 == 0 else "osvaldo_down_1", 746, 556, 65, 89)
    stamp(ctx, "baltazar_down_0" if int(time_minute / 3.0) % 2 == 0 else "baltazar_down_1", 537, 412 + sin(time_minute * 0.12) * 4.0, 70, 93)
