extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const MAP=preload("res://scripts/ui/town_map.gd")
const DATA=preload("res://scripts/world/city_landmarks.gd")
const GUIDE=preload("res://scripts/systems/shift_guidance.gd")
const BEAUTY=preload("res://scripts/world/lobby_beauty.gd")
const DISTRICT=preload("res://scripts/world/district_layout.gd")
const EXPANSION=preload("res://scripts/world/expansion_layout.gd")
const DISTRICT_ART=preload("res://scripts/world/district_layer.gd")
func _initialize()->void:
    call_deferred("_run")
func fail(message: String)->void:
    push_error(message)
    quit(240)
func _run()->void:
    var hashes: Dictionary={}
    for tex in DATA.ICONS.values()+BEAUTY.WAYFINDING.values():
        var img: Image=tex.get_image()
        if img.get_width()<64 or img.get_height()<64 or img.get_pixel(0,0).a>0.01 or hashes.has(hash(img.get_data())):
            fail("Sprite inválido "+tex.resource_path)
            return
        hashes[hash(img.get_data())]=true
    var image:=MAP.terrain_image()
    if image.get_size()!=Vector2i(96,126) or hashes.size()!=12:
        fail("Dimensões do lote/atlas")
        return
    var game:=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game.stage=0
    game.mobile_hud.set_touch_preview(false)
    var position_before: Vector2=game.player.global_position
    var state: Array=[game.stage,game.money,game.reputation,game.compliance,game.rooms.case_index,game.burial_queue.orders.duplicate(true)]
    var guide: Dictionary=GUIDE.describe(game)
    game._open_town_map()
    await process_frame
    await process_frame
    var map: Control=game.map_view
    if not is_instance_valid(map) or not game.dialogue_open or game.player.is_physics_processing():
        fail("Atlas não pausou o movimento")
        return
    var clock: float=game.clock_minutes
    await process_frame
    if game.clock_minutes!=clock or map.stations.size()!=18 or map.mission_id!=guide["world_id"]:
        fail("Atlas avançou o relógio ou perdeu destinos")
        return
    for station in game.STATIONS+DISTRICT.STATIONS+EXPANSION.STATIONS:
        var item:=DATA.by_id(map.stations,station["id"])
        if item.is_empty() or item["p"]!=station["p"] or not map.map_rect().has_point(map.to_map(item["p"])):
            fail("Entrada ausente "+str(station["id"]))
            return
    for i in range(DATA.REGIONS.size()):
        map.set_region(i)
        await process_frame
        await process_frame
        for button in map.station_grid.get_children()+map.tabs+[map.pin_button,map.clear_button]:
            if button.size.y<40 or not Rect2(0,0,1152,648).encloses(button.get_global_rect()):
                fail("Botão do atlas fora do viewport "+str(button.text)+" "+str(button.get_global_rect()))
                return
    var click:=InputEventMouseButton.new()
    click.button_index=MOUSE_BUTTON_LEFT
    click.pressed=true
    click.position=map.to_map(DATA.by_id(map.stations,"hospital")["p"])
    map._map_input(click)
    if map.selected_id!="hospital" or map.region!=1 or not map.detail_label.text.contains("Caminho da Ficha"):
        fail("Seleção cartográfica incorreta")
        return
    map._pin()
    game._refresh_ui()
    if game.navigation_id!="hospital" or is_instance_valid(game.map_view) or not game.shift_hud.navigation_card.visible or game.player.global_position!=position_before or not game.player.is_physics_processing():
        fail("Marcação alterou posição ou não apareceu")
        return
    if GUIDE.describe(game)["world_id"]!=guide["world_id"] or [game.stage,game.money,game.reputation,game.compliance,game.rooms.case_index,game.burial_queue.orders]!=state:
        fail("Atlas alterou progresso")
        return
    game._clear_navigation()
    game.mobile_hud.set_touch_preview(true)
    game._refresh_ui()
    game.mobile_hud.get_node("Mapa").pressed.emit()
    await process_frame
    if not is_instance_valid(game.map_view) or game.mobile_hud.visible:
        fail("Atlas não responde ao toque")
        return
    var close:=InputEventKey.new()
    close.keycode=KEY_ESCAPE
    close.pressed=true
    game.map_view._input(close)
    game._refresh_ui()
    if is_instance_valid(game.map_view) or not game.mobile_hud.visible:
        fail("Fechar mapa não restaurou controles")
        return
    game.rooms.enter("hospital")
    if not game.get_node("DoorTransition").last_destination.to_lower().contains("hospital"):
        fail("Transição sem destino")
        return
    game._open_town_map()
    await process_frame
    if game.map_view.position_world!=game.rooms.return_point or game.map_view.current_room!="hospital":
        fail("Atlas interior não usa ponto de retorno")
        return
    game._close()
    game.rooms.leave()
    if game.get_node("DoorTransition").last_destination!="Santa Mortalha":
        fail("Transição de saída sem destino")
        return
    var beauty: Node=game.get_node("LobbyBeauty")
    if beauty.lantern_points().size()!=36 or beauty.ambient_pose(35,5)!="feliz" or beauty.ambient_pose(300,5)!="voo":
        fail("Iluminação ou movimento ambiental")
        return
    print("TOWN MAP OK: 12 PNGs, 18 destinos, 4 regiões, 36 luzes, seleção, toque, transições e preservação do expediente.")
    game.queue_free()
    await process_frame
    quit(0)
