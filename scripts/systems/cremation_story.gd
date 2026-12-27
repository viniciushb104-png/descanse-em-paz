extends RefCounted
## Jornada autoral de Celeste. Todos os códigos, valores, autorizações e
## atividades são ficcionais: identificação e registros, sem técnicas reais.
const ID := "celeste_027"
const CODE := "CE-027"
const SERVICE_PRICE := 620
const DIRECT_COST := 280
const FAMILY := "Família de Celeste"
const MEMORY := "Celeste Luzia fabricava lanternas de papel para as festas de Santa Mortalha. À noite, sua filha Isadora ajudava a acendê-las na janela. Ela gostava de reunir os vizinhos, não de ser o centro das atenções. A família prefere uma lembrança discreta."
const PACKET := [
    {"title":"Identificação da ordem","clue":"O pedido aprovado é de Celeste Luzia, código CE-027. Confira o registro ficcional que pertence a ela.","options":["CE-027 • Celeste Luzia","CE-072 • Celeste Luzia","JE-027 • Joaquim Esteves"],"correct":0},
    {"title":"Vontade da família","clue":"Isadora confirmou o pedido e o orçamento no atendimento. Encontre a ficha que registra essa concordância, não apenas a proposta.","options":["Proposta em branco — sem aceite","Ficha CE-027 — concordância registrada","Catálogo de urnas — sem vínculo"],"correct":1},
    {"title":"Autorização no mundo do jogo","clue":"A pasta fictícia de Celeste chegou conferida pelo setor responsável. Só a ficha com autorização expressa libera a próxima etapa.","options":["CE-027 — aguardando autorização","CE-027 — comprovante de compra","CE-027 — autorização simulada válida"],"correct":2}
]
const RECORDS := [
    {"title":"Identificar a ordem","clue":"O livro de ordens indica CE-027 / Celeste Luzia. Selecione o cartão que corresponde à pasta aprovada.","options":["CE-072 • Celeste Luzia","CE-027 • Celeste Luzia","JE-027 • Joaquim Esteves"],"correct":1},
    {"title":"Vincular a lembrança","clue":"A urna guardada para Celeste está vinculada à ordem CE-027. Confira o lacre de rastreabilidade fictício antes de registrar a guarda.","options":["Sem código vinculado","JE-027 • outra família","CE-027 • etiqueta confirmada"],"correct":2},
    {"title":"Registrar o encaminhamento","clue":"Isadora é o contato autorizado neste caso fictício. A entrega ainda precisa ser confirmada por ela na Casa Funerária Umbra.","options":["CE-027 • retornar à Umbra / Isadora","CE-027 • retirar sem conferência","Encerrar sem registrar destinatário"],"correct":0}
]
static func hint(status: String) -> String:
    match status:
        "referred": return "Procure Violeta no Empório para escolher a urna."
        "quoted": return "Leve a proposta ao escritório de Baltazar."
        "reviewed": return "Procure Cinério no crematório para a triagem."
        "waiting": return "Aguarde a família na Casa Funerária Umbra; Amália receberá a pasta ficcional."
        "packet_ready": return "Leve a pasta CE-027 ao escritório para verificar os três registros."
        "authorized": return "Procure Cinério para separar a urna e iniciar a conferência simbólica."
        "reserved": return "Retome a atividade de identificação e registros com Cinério."
        "ready_delivery": return "Volte à Casa Funerária Umbra para entregar a lembrança à família."
        "completed": return "Celeste: lembrança entregue à família e atendimento registrado."
    return "Após o caso 03, procure Madame Amália na Casa Funerária Umbra."
