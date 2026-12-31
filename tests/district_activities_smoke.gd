extends SceneTree
const CATALOG = preload("res://scripts/systems/activity_catalog.gd")
const ACTIVITY = preload("res://scripts/minigames/district_activity.gd")
const STOCK = preload("res://scripts/minigames/stock_workshop.gd")
const ARCHIVE = preload("res://scripts/minigames/archive_desk.gd")
const RESTORE=preload("res://scripts/minigames/memorial_restoration.gd")
const CRYPT=preload("res://scripts/minigames/crypt_adventure.gd")
const CEREMONY=preload("res://scripts/minigames/ceremony_planner.gd")
const FLEET=preload("res://scripts/minigames/fleet_workshop.gd")
const FINANCE=preload("res://scripts/minigames/baltazar_ledger.gd")
const FLORIST=preload("res://scripts/minigames/florist_workshop.gd")
const GARDEN=preload("res://scripts/minigames/garden_keepers.gd")
const PATROL=preload("res://scripts/minigames/night_patrol.gd")
const HANDOFF=preload("res://scripts/minigames/hospital_handoff.gd")
const PREP=preload("res://scripts/minigames/prep_bench.gd")
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    if CATALOG.ACTIVITIES.size()!=16:
        quit(1)
        return
    for id in CATALOG.ACTIVITIES:
        var activity: Control
        if id=="patrol":
            activity=PATROL.new()
            activity.setup()
        elif id=="garden":
            activity=GARDEN.new()
            activity.setup()
        elif id=="flowers":
            activity=FLORIST.new()
            activity.setup()
        elif id=="finance":
            activity=FINANCE.new()
            activity.setup()
        elif id=="restore":
            activity=RESTORE.new()
            activity.setup()
        elif id=="crypt":
            activity=CRYPT.new()
            activity.setup()
        elif id=="ceremony":
            activity=CEREMONY.new()
            activity.setup()
        elif id=="workshop":
            activity=FLEET.new()
            activity.setup()
        elif id=="stock":
            activity=STOCK.new()
            activity.setup()
        elif id=="handoff":
            activity=HANDOFF.new()
            activity.setup()
        elif id=="prep_bench":
            activity=PREP.new()
            activity.setup()
        elif id=="archive":
            activity=ARCHIVE.new()
            activity.setup()
        else:
            activity=ACTIVITY.new()
            activity.setup(id)
        root.add_child(activity)
        await process_frame
        if activity.status==null or activity.area.get_child_count()==0:
            push_error("Atividade sem interface: "+id)
            quit(2)
            return
        activity.queue_free()
        await process_frame
    print("Dezesseis atividades carregadas.")
    quit(0)
