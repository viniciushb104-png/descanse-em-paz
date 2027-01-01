extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const MERITS=preload("res://scripts/systems/practice_merits.gd")
const STORE=preload("res://scripts/systems/save_store.gd")
const GUIDE=preload("res://scripts/systems/shift_guidance.gd")
const LANDMARKS=preload("res://scripts/world/city_landmarks.gd")
func _initialize()->void: call_deferred("_run")
func fail(reason: String)->void:
    push_error(reason)
    quit(242)
func _run()->void:
    STORE.clear()
    var game:=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    var initial_cash: int=game.money
    var initial_trust: int=game.reputation
    var stage: int=game.stage
    var orders: Array=game.burial_queue.orders.duplicate(true)
    var referral: Dictionary=game.rooms.cremation_referral.duplicate(true)
    var case_index: int=game.rooms.case_index
    var destination: String=GUIDE.describe(game)["world_id"]
    for id in MERITS.DESTINATIONS.values():
        if LANDMARKS.by_id(LANDMARKS.all(game,GUIDE.describe(game)),id).is_empty():
            fail("Destino ausente: "+id)
            return
    game._start_activity("handoff")
    game._activity_finished(false,75,"handoff")
    if game.practice_mastery.has("handoff") or game.merit_feedback.visible:
        fail("Abandono concedeu reconhecimento")
        return
    game._close()
    await process_frame
    game._start_activity("handoff")
    game._activity_finished(true,83,"handoff")
    if game.money!=initial_cash or game.reputation!=initial_trust or game.practice_mastery["handoff"]["best"]!=83 or not game.merit_feedback.visible:
        fail("Treino gratuito alterou economia ou não registrou")
        return
    game._close()
    await process_frame
    game._start_activity("memory")
    game._activity_finished(true,80,"memory")
    var cash: int=game.money
    var trust: int=game.reputation
    if cash!=initial_cash+28 or trust!=mini(100,initial_trust+1) or game.practice_mastery["memory"]["best"]!=80:
        fail("Recompensa antiga mudou")
        return
    game._close()
    await process_frame
    game._start_activity("memory")
    game._activity_finished(true,90,"memory")
    if game.money!=cash or trust!=game.reputation or game.practice_mastery["memory"]["best"]!=90 or game.merit_feedback.current.get("title")!="Novo melhor registro!":
        fail("Repetição pagou novamente ou perdeu melhor resultado")
        return
    game._close()
    await process_frame
    game.practice_mastery["archive"]={"best":88}
    game.practice_mastery["finance"]={"best":92}
    game._start_activity("stock")
    game._activity_finished(true,90,"stock")
    if game.merit_feedback.current.get("earned")!=true or MERITS.overview(MERITS.snapshot(game))["medals"]!=1:
        fail("Última atividade não revelou medalhão")
        return
    game._on_choice("practice_caderno")
    await process_frame
    await process_frame
    if not is_instance_valid(game.caderno_view) or game.player.is_physics_processing() or game.merit_feedback.visible:
        fail("Caderno não abriu a partir do resultado")
        return
    var clock: float=game.clock_minutes
    var pos: Vector2=game.player.global_position
    var saved: Dictionary=game.practice_mastery.duplicate(true)
    var cash_before: int=game.money
    var trust_before: int=game.reputation
    await process_frame
    if game.clock_minutes!=clock or game.caderno_view.selected!=0:
        fail("Caderno avançou o expediente ou perdeu foco")
        return
    game.caderno_view._locate("garagem")
    await process_frame
    if not is_instance_valid(game.map_view) or is_instance_valid(game.caderno_view) or game.map_view.selected_id!="garagem" or game.player.global_position!=pos or game.navigation_id!="":
        fail("Atalho não abriu o atlas consultivo")
        return
    game._close()
    game.mobile_hud.set_touch_preview(true)
    game._refresh_ui()
    game.mobile_hud.get_node("Diario").pressed.emit()
    game._on_choice("practice_caderno")
    await process_frame
    if not is_instance_valid(game.caderno_view) or game.mobile_hud.visible:
        fail("Acesso mobile pelo diário")
        return
    var key:=InputEventKey.new()
    key.keycode=KEY_ESCAPE
    key.pressed=true
    game.caderno_view._input(key)
    game._refresh_ui()
    var cfg: ConfigFile=STORE.read()["config"]
    if is_instance_valid(game.caderno_view) or not game.mobile_hud.visible or not game.player.is_physics_processing() or game.player.global_position!=pos or game.money!=cash_before or game.reputation!=trust_before or game.practice_mastery!=saved or cfg.get_value("save","practice_mastery")!=saved or game.stage!=stage or game.burial_queue.orders!=orders or game.rooms.cremation_referral!=referral or game.rooms.case_index!=case_index or GUIDE.describe(game)["world_id"]!=destination:
        fail("Consulta alterou estado, posição ou save")
        return
    game.queue_free()
    await process_frame
    game=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    if game.practice_mastery!=saved or MERITS.overview(MERITS.snapshot(game))["medals"]!=1:
        fail("Medalhão não sobreviveu ao save")
        return
    game.queue_free()
    await process_frame
    print("MERITS INTEGRATION OK: resultados, pagamento original, save, medalhão, atlas, toque e campanha.")
    quit(0)
