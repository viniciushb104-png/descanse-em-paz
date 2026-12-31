extends RefCounted
## Ensaios fictícios independentes da fila real de sepultamentos.
const WAKE=preload("res://scripts/systems/wake_ceremony.gd")
const COFFINS=preload("res://scripts/systems/coffin_catalog.gd")
const REHEARSALS := [
    ["tutorial_b13","Família de Ernesto","serenidade"],
    ["case_1","Sr. Afonso","ultimo_suspiro"],
    ["case_5","Sr. Gil","serenidade"],
    ["case_16","Sr. Benício","vesper"]
]

static func fixture(level: int) -> Dictionary:
    var entry: Array=REHEARSALS[clampi(level,0,REHEARSALS.size()-1)]
    return {"id":entry[0],"customer":entry[1],"coffin":COFFINS.snapshot(entry[2]),"progress":{"wake":WAKE.new_state()}}

static func sanitize(raw: Variant) -> Dictionary:
    var result: Dictionary={}
    if raw is Dictionary:
        for key in WAKE.KEYS:
            if raw.get(key) is int and int(raw[key])>=0 and int(raw[key])<WAKE.OPTIONS[key].size():
                result[key]=raw[key]
    return result

static func editable(order: Dictionary) -> bool:
    if order.is_empty(): return false
    var state: Dictionary=WAKE.state(order)
    return not (bool(state.get("received",false)) or bool(state.get("farewell",false)) or bool(state.get("done",false)))

static func missing(order: Dictionary, choices: Dictionary) -> Array[String]:
    var result: Array[String]=[]
    var wanted: Array=WAKE.profile(str(order.get("id","")))["values"]
    for i in range(WAKE.KEYS.size()):
        var key: String=WAKE.KEYS[i]
        if choices.get(key,-1)!=wanted[i]: result.append(str(WAKE.LABELS[key]))
    return result
