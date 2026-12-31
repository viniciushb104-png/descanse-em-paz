extends AudioStreamPlayer
## Três trilhas instrumentais originais. A escolha vem da ordem de velório,
## por isso saves antigos não precisam de campos adicionais.
const WAKE = preload("res://scripts/systems/wake_ceremony.gd")
const TRACKS := [
    preload("res://assets/audio/chapel/piano.ogg"),
    preload("res://assets/audio/chapel/organ.ogg"),
    preload("res://assets/audio/chapel/violin.ogg")
]
const BASE_VOLUME_DB := -5.0
const DIALOGUE_VOLUME_DB := -18.0
const MUTED_VOLUME_DB := -60.0
const FADE_SPEED_DB := 75.0
var active_choice := -1
var requested_volume_db := MUTED_VOLUME_DB

static func desired_choice(room: String, order: Dictionary, minigame: bool) -> int:
    if room!="chapel" or minigame or order.is_empty() or WAKE.done(order):
        return -1
    var value := int(WAKE.state(order)["choices"].get("music",-1))
    # O estado neutro e a escolha "Silêncio" não reproduzem faixa.
    return value if value>=0 and value<TRACKS.size() else -1

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    volume_db = MUTED_VOLUME_DB

func update_context(choice: int, dialogue: bool, delta: float) -> void:
    var wanted := choice if choice>=0 and choice<TRACKS.size() else -1
    if wanted!=active_choice:
        # Uma única voz: a anterior sai suavemente antes de trocar o stream.
        requested_volume_db = MUTED_VOLUME_DB
        volume_db=move_toward(volume_db,MUTED_VOLUME_DB,FADE_SPEED_DB*delta)
        if playing and volume_db>MUTED_VOLUME_DB+0.1:
            return
        stop()
        stream = null
        active_choice = wanted
        if active_choice<0:
            return
        var track: AudioStreamOggVorbis = TRACKS[active_choice]
        track.loop = true
        stream = track
        volume_db = MUTED_VOLUME_DB
        if DisplayServer.get_name()!="headless": play()
    if active_choice<0:
        requested_volume_db=MUTED_VOLUME_DB
        return
    if not playing and DisplayServer.get_name()!="headless":
        play()
    requested_volume_db=DIALOGUE_VOLUME_DB if dialogue else BASE_VOLUME_DB
    volume_db=move_toward(volume_db,requested_volume_db,FADE_SPEED_DB*delta)

func _exit_tree() -> void:
    stop()
    stream=null
    active_choice=-1
