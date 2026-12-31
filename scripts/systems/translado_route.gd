extends RefCounted
## Parâmetros de jogo, não limites legais ou instruções de condução real.
## Cada região continua com seu panorama e extensão já aprovados.
const LENGTH:=3000.0
const SPAN:=500.0
const ARRIVAL_START:=2700.0
const PARK_SPEED:=6.0
const KM_FACTOR:=0.68
const ZONES: Array[Dictionary]=[
    {"label":"Bairro gótico","pace":82,"hint":"Antecipe as próximas curvas."},
    {"label":"Centro de Santa Mortalha","pace":66,"hint":"Piso de pedras e trânsito: modere o ritmo."},
    {"label":"Montanhas da Névoa","pace":90,"hint":"Mantenha distância e observe a faixa."},
    {"label":"Castelo das Almas","pace":78,"hint":"Curvas exigem uma aproximação tranquila."},
    {"label":"Floresta dos Esquecidos","pace":84,"hint":"A atenção vale mais que a pressa."},
    {"label":"Jardim do Último Suspiro","pace":58,"hint":"Reduza para respeitar a chegada ao jardim."}
]
static func zone_index(z: float) -> int:
    return clampi(floori(z/SPAN),0,ZONES.size()-1)
static func advisable_kmh(z: float) -> int:
    return 32 if z>=ARRIVAL_START else int(ZONES[zone_index(z)]["pace"])
static func safe_pace(speed: float,lateral: float,z: float) -> bool:
    return speed*KM_FACTOR<=float(advisable_kmh(z))+2.0 and absf(lateral)<=0.98
static func controlled_entry(speed: float,lateral: float) -> bool:
    return speed*KM_FACTOR<=float(advisable_kmh(LENGTH))+2.0 and absf(lateral)<=0.82
static func instruction(z: float) -> String:
    if z>=ARRIVAL_START: return "Prepare a chegada: reduza e pare na linha."
    return str(ZONES[zone_index(z)]["hint"])
