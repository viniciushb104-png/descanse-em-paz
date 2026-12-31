extends SceneTree
const ART=preload("res://scripts/systems/halloween_pumpkins.gd")
const MAP=preload("res://scripts/map_art.gd")
const PATROL=preload("res://scripts/minigames/night_patrol.gd")
const ARCADE=preload("res://scripts/minigames/translado.gd")
const FIELD=preload("res://scripts/world/burial_field.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(message: String) -> void:
    push_error(message)
    quit(220)

func _run() -> void:
    var manifest: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/halloween/pumpkins/manifest.json"))
    if not manifest is Dictionary or manifest.get("sprites",[]).size()!=12 or ART.TEXTURES.size()!=12:
        _fail("Catálogo PNG/manifesto não contém 12 abóboras.")
        return
    var used: Dictionary={}
    for item in manifest["sprites"]:
        var id: String=item["id"]
        if used.has(id) or not ART.TEXTURES.has(id):
            _fail("ID repetido ou não integrado: "+id)
            return
        used[id]=true
        var tex: Texture2D=ART.texture(id)
        if tex==null or tex.get_width()!=int(item["largura"]) or tex.get_height()!=int(item["altura"]):
            _fail("Dimensão inconsistente no manifesto: "+id)
            return
        var img:=tex.get_image()
        var rect:=img.get_used_rect()
        if img==null or not img.detect_alpha() or rect.size.x<100 or rect.size.y<100 or rect.position.x<4 or rect.position.y<4 or rect.end.x>img.get_width()-4 or rect.end.y>img.get_height()-4:
            _fail("Transparência ou recorte inválido: "+id)
            return
        var box:=Rect2(100,100,40,46)
        var fit:=ART.fit(id,box)
        if not box.grow(0.01).encloses(fit) or not is_equal_approx(fit.end.y,box.end.y) or not is_equal_approx(fit.size.x/fit.size.y,float(tex.get_width())/tex.get_height()):
            _fail("Sprite distorceu ou excedeu o envelope: "+id)
            return
    # Todos os sprites aparecem em alguma posição dos ornamentos.
    var placed: Dictionary={}
    for item in ART.LOBBY: placed[item["id"]]=true
    for id in ART.SOUTH_MEMORIALS+ART.SOUTH_BORDER: placed[id]=true
    if placed.size()!=12 or MAP.PUMPKINS!=ART or FIELD.PUMPKINS!=ART or PATROL.PUMPKINS!=ART:
        _fail("Coleção não tem os doze IDs nas integrações previstas.")
        return
    var ride=ARCADE.new()
    root.add_child(ride)
    ride.set_physics_process(false)
    await process_frame
    if ride.roadside.size()!=8 or ride._roadside_texture(2,1,-1)!=ride.roadside[2]:
        _fail("Arte anterior da estrada não foi preservada.")
        return
    var variants: Dictionary={}
    for slot in range(1,19):
        for side in [-1,1]:
            var tex: Texture2D=ride._roadside_texture(2,slot,side)
            variants[tex.resource_path]=true
            if ride._roadside_texture(0,slot,side)!=ride.roadside[0]:
                _fail("Outros adornos da estrada foram modificados.")
                return
    if variants.size()!=4:
        _fail("Variações do translado incompletas.")
        return
    ride.queue_free()
    await process_frame
    print("HALLOWEEN OK: 12 PNGs RGBA, catálogo, proporção, pivô, decorações e variações da estrada.")
    quit(0)
