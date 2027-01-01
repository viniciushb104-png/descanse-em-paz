extends RefCounted
## Reconhecimentos internos do jogo. Derivados dos registros existentes;
## não há moedas, desbloqueios, certificação profissional ou novo save paralelo.
const CATALOG=preload("res://scripts/systems/activity_catalog.gd")
const GROUPS := [
    {"id":"admin","name":"Guardião dos Registros","tasks":["stock","archive","finance"],"lesson":"Organização, conferência e transparência protegem as famílias."},
    {"id":"garden","name":"Guardião do Jardim","tasks":["memory","garden","osvaldo_rehearsal"],"lesson":"Identificação dos jazigos, acesso bem cuidado e trabalho respeitoso."},
    {"id":"fleet","name":"Guardião da Última Viagem","tasks":["workshop","translado"],"lesson":"Planejar, inspecionar e conduzir com cuidado são habilidades diferentes."},
    {"id":"care","name":"Guardião do Último Adeus","tasks":["handoff","flowers","ceremony"],"lesson":"Escuta, privacidade e preferências de cada família vêm primeiro."},
    {"id":"memory","name":"Guardião das Lembranças","tasks":["prep_bench","restore","nursery","memorial_records","cremation_records"],"lesson":"Preservar evidências, registros, acervo e memória sem inventar informações."},
    {"id":"fantasy","name":"Guardião da Meia-Noite","tasks":["ghost","patrol","crypt"],"lesson":"Exploração, referências espaciais e magia pertencem à fantasia de Santa Mortalha."}
]
const DESTINATIONS := {"stock":"fornecedor","archive":"office","finance":"office","memory":"osvaldo","garden":"maintenance","osvaldo_rehearsal":"osvaldo","workshop":"garagem","translado":"carro","handoff":"hospital","flowers":"funeraria","ceremony":"chapel","prep_bench":"preparo","restore":"exp_memorial","nursery":"exp_nursery","memorial_records":"exp_registry","cremation_records":"crematorio","ghost":"osvaldo","patrol":"ghost","crypt":"exp_crypt"}
const EXTRA := {
    "osvaldo_rehearsal":{"title":"Ofício de Osvaldo — maquete","place":"Cemitério · Seu Osvaldo","lesson":"Ensaio simbólico; nenhuma ordem ou jazigo é alterado."},
    "translado":{"title":"Translado do Além","place":"Garagem · carro funerário","lesson":"Respeito à rota e à chegada cuidadosa, em condições de arcade."},
    "cremation_records":{"title":"Lanternas de Celeste — conferência","place":"Crematório · missão alternativa","lesson":"Rastreabilidade documental e vínculo com a urna reservada."}
}
static func task_info(id: String)->Dictionary:
    return EXTRA.get(id,CATALOG.ACTIVITIES.get(id,{}))

static func quality_saved(record: Variant)->int:
    if record is Dictionary and record.has("best") and (record["best"] is int or record["best"] is float):
        return clampi(int(record["best"]),-1,100)
    return -1

static func task_status(game: Object,id: String)->Dictionary:
    var best:=quality_saved(game.practice_mastery.get(id,{}))
    var done:=best>=0
    var working: bool=game.practice_checkpoints.has(id)
    var metric: String="Melhor qualidade"
    var prior: Variant=game.activity_paid.get(id,-1)
    if (prior is int or prior is float) and int(prior)>=1:
        done=true  # Saves antigos registravam pagamento, mas nem sempre a nota.
    if bool(game.expansion_done.get(id,false)): done=true
    match id:
        "osvaldo_rehearsal":
            best=clampi(int(game.osvaldo_rehearsal_best),-1,100)
            done=best>=0
            working=not game.osvaldo_rehearsal_progress.is_empty()
        "translado":
            best=clampi(int(game.driving_best_pace),-1,100)
            done=bool(game.driving_completed) or best>=0
            metric="Melhor ritmo"
        "cremation_records":
            var referral: Dictionary=game.rooms.cremation_referral
            var status:=str(referral.get("status",""))
            done=status in ["ready_delivery","completed"]
            working=status=="reserved"
            best=clampi(int(referral.get("quality",-1)),-1,100) if done else -1
        "ghost":
            working=int(game.ghost_phase)>0
    var text_value: String="Concluído · "+metric.to_lower()+" %d%%" % best if done and best>=0 else ("Concluído · registro anterior" if done else ("Em andamento" if working else "A descobrir"))
    return {"done":done,"working":working and not done,"best":best,"status":text_value}

static func snapshot(game: Object)->Dictionary:
    var outcomes: Dictionary={}
    for group in GROUPS:
        for id in group["tasks"]:
            outcomes[id]=task_status(game,id)
    return outcomes

static func group_for(task: String)->Dictionary:
    for group in GROUPS:
        if task in group["tasks"]: return group
    return {}

static func group_count(group: Dictionary,state: Dictionary)->int:
    var result:=0
    for id in group["tasks"]:
        if bool(state.get(id,{}).get("done",false)): result+=1
    return result

static func overview(state: Dictionary)->Dictionary:
    var count:=0
    var total:=0
    var medals:=0
    for group in GROUPS:
        var completed:=group_count(group,state)
        count+=completed
        total+=group["tasks"].size()
        if completed==group["tasks"].size(): medals+=1
    return {"count":count,"total":total,"medals":medals,"all":GROUPS.size()}

static func notice(id: String,before: Dictionary,after: Dictionary)->Dictionary:
    var group:=group_for(id)
    if group.is_empty() or not bool(after.get(id,{}).get("done",false)): return {}
    var old: Dictionary=before.get(id,{})
    var now: Dictionary=after[id]
    var count:=group_count(group,after)
    var total: int=group["tasks"].size()
    var title: String
    var detail: String
    var earned:=false
    if not bool(old.get("done",false)):
        earned=count==total and group_count(group,before)<total
        title="Medalhão conquistado!" if earned else "Ofício registrado!"
        detail=str(group["name"])+" · %d/%d" % [count,total]
    elif int(now["best"])>int(old.get("best",-1)):
        title="Novo melhor registro!"
        detail=str(task_info(id)["title"])+" · %d%%" % int(now["best"])
    else:
        return {}
    return {"group":group["id"],"title":title,"detail":detail,"earned":earned}
