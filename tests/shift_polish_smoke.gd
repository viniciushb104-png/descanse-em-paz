extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const GUIDE=preload("res://scripts/systems/shift_guidance.gd")
const PROPS=preload("res://scripts/world/municipal_props.gd")
const HUD=preload("res://scripts/ui/shift_hud.gd")
const WAKE=preload("res://scripts/systems/wake_ceremony.gd")
const CASES=preload("res://scripts/systems/customer_cases.gd")
const FIELD=preload("res://scripts/world/burial_field.gd")
func _initialize() -> void:
    call_deferred("_run")
func _fail(message: String) -> void:
    push_error(message)
    quit(240)
func _label_fits(label: Label) -> bool:
    if not Rect2(0,0,1152,648).encloses(label.get_global_rect()): return false
    var font:=label.get_theme_font("font")
    var point_size:=label.get_theme_font_size("font_size")
    if label.autowrap_mode==TextServer.AUTOWRAP_OFF:
        return font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size).x<=label.size.x+0.1
    return label.get_minimum_size().y<=label.size.y+0.1
func _run() -> void:
    var seen: Dictionary={}
    for tex in PROPS.TEXTURES.values()+HUD.ICONS.values():
        var img: Image=tex.get_image()
        if img.get_width()<60 or img.get_height()<60 or img.get_pixel(0,0).a>0.01 or seen.has(tex.resource_path):
            _fail("Sprite inválido: "+tex.resource_path)
            return
        seen[tex.resource_path]=true
        var area:=Rect2(100,100,150,110)
        var fitted:=PROPS.fit(tex,area)
        if not area.grow(0.01).encloses(fitted) or absf(fitted.end.y-area.end.y)>0.01 or absf(fitted.get_center().x-area.get_center().x)>0.01:
            _fail("Ancoragem inconsistente")
            return
    if seen.size()!=15:
        _fail("Lote incompleto")
        return
    var game:=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game.mobile_hud.set_touch_preview(false)
    game.burial_queue.orders.clear()
    var ids:=["osvaldo","office","plot","office","maintenance","hospital","office","garagem","preparo","crematorio","fiscalizacao","office"]
    for i in range(12):
        game.stage=i
        game._refresh_ui()
        var g: Dictionary=GUIDE.describe(game)
        if g["world_id"]!=ids[i] or not g["has_target"] or str(g["learning"]).is_empty():
            _fail("Expediente sem indicação correta: "+str(i))
            return
    game.stage=1
    game.rooms.room="garagem"
    if GUIDE.describe(game).get("next_id")!="exit":
        _fail("Destino fora do interior não orienta saída")
        return
    game.rooms.room="office"
    if GUIDE.describe(game).get("next_id")!="agent":
        _fail("Destino dentro do interior não indica NPC")
        return
    game.rooms.room=""
    game.stage=12
    game.money=999999
    game.reputation=100
    game.compliance=100
    for i in range(CASES.total()):
        game.rooms.case_index=i
        game.rooms.awaiting_reaction=true
        var g: Dictionary=GUIDE.describe(game)
        if g["world_id"]!=CASES.active(i)["room"] or not g.has("case_context"):
            _fail("Atendimento sem destino declarativo "+str(i))
            return
        game._refresh_ui()
        await process_frame
        for label in [game.shift_hud.title_label,game.shift_hud.status_label,game.shift_hud.location_label,game.shift_hud.cash_label,game.shift_hud.trust_label,game.shift_hud.compliance_label,game.shift_hud.objective_label,game.shift_hud.cue_label]:
            if not _label_fits(label):
                _fail("Texto não cabe no HUD: "+label.text+" "+str(label.size))
                return
    game.rooms.awaiting_reaction=false
    game.rooms.case_index=0
    game.burial_queue.enqueue("tutorial_b13","Primeiro atendimento","B-13",1,true,true)
    game.rooms.room="chapel"
    var order: Dictionary=game.burial_queue.pending()
    var progress: Dictionary=order["progress"]
    var wake:=WAKE.new_state()
    if GUIDE.describe(game).get("next_id")!="chapel_attendant":
        _fail("Velório inicial não aponta Anselmo")
        return
    for key in WAKE.KEYS: wake["choices"][key]=0
    progress["wake"]=wake
    game.burial_queue.update_progress("tutorial_b13",progress)
    if GUIDE.describe(game).get("next_id")!="wake_family":
        _fail("Recepção não aponta família")
        return
    wake["received"]=true
    progress["wake"]=wake
    game.burial_queue.update_progress("tutorial_b13",progress)
    if GUIDE.describe(game).get("next_id")!="wake_coffin":
        _fail("Despedida não aponta caixão")
        return
    wake["farewell"]=true
    wake["done"]=true
    progress["wake"]=wake
    game.burial_queue.update_progress("tutorial_b13",progress)
    if GUIDE.describe(game).get("next_id")!="exit":
        _fail("Após cerimônia deve orientar saída")
        return
    game.rooms.room=""
    game.rooms.apply_room()
    if GUIDE.describe(game).get("next_id")!="osvaldo":
        _fail("Após velório não aponta Osvaldo")
        return
    game.burial_field.active=true
    game.player.global_position=FIELD.position_for("B-13")
    game.location_hint_seconds=0
    game._refresh_ui()
    if not game.burial_marker.visible or game.burial_marker.position!=FIELD.position_for("B-13"):
        _fail("Jazigo ativo sem marcador")
        return
    game.player.global_position=Vector2(748,714)
    game._refresh_ui()
    if game.burial_marker.visible:
        _fail("Marcador longe do destino")
        return
    game.mobile_hud.set_touch_preview(true)
    game._refresh_ui()
    if game.shift_hud.actions.visible or game.prompt_label.text.begins_with("E ·"):
        _fail("HUD touch ainda exibe atalhos de teclado")
        return
    if game.shift_hud.prompt_card.get_global_rect().intersects(game.mobile_hud.get_node("Diario").get_global_rect()):
        _fail("HUD sobrepõe diário touch")
        return
    var state_before: Dictionary=game.burial_queue.pending()
    game._open_journal()
    game._refresh_ui()
    if not game.dialog_body.text.contains("Por que esta etapa importa?") or game.shift_hud.mission_card.visible or game.mobile_hud.visible or game.burial_marker.visible:
        _fail("Diário sem aprendizagem ou HUD sobre diálogo")
        return
    if game.burial_queue.pending()!=state_before:
        _fail("Orientação alterou a ordem")
        return
    print("SHIFT POLISH OK: 15 PNGs, 12 passos, 20 casos, velório/jazigo, HUD e diário sem alterar progresso.")
    game.queue_free()
    await process_frame
    quit(0)
