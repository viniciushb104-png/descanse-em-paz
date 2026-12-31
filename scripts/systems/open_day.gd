extends RefCounted
## A aventura é uma organização fictícia de exposição cultural, não uma
## autorização real de funcionamento nem um procedimento técnico.
const TITLE := "O Dia das Portas Abertas"
const REWARD := 150
const REPUTATION := 3
const COMPLETE := 4
const ROUTE := ["funeraria","preparo","fiscalizacao","funeraria"]
const PEOPLE := {
    "funeraria":["Madame Amália Umbra","diretora"],
    "preparo":["Dona Clotilde Eternélia","tecnica"],
    "fiscalizacao":["Marcela Meia-Noite","fiscal"],
}
const HINTS := [
    "Na mesa do projeto da Casa Funerária Umbra, Madame Amália tem uma ideia para uma exposição cultural gratuita.",
    "Converse com Clotilde na mesa do projeto da Sala de Conservação, para escolher o conteúdo da mostra.",
    "Leve o plano à mesa do projeto no Posto de Fiscalização. Marcela ajuda a desenhar o percurso da mostra.",
    "Retorne à mesa do projeto da Umbra e entregue o programa da exposição a Madame Amália.",
    "A exposição de Santa Mortalha foi planejada! O programa está na mesa do projeto da Umbra."
]
const CLUES := [
    {},
    {"body":"Amália propôs uma exposição gratuita. Meu setor trabalha com atividades reservadas da equipe, não com atrações para visitantes. Para mostrar a história do nosso ofício sem invadir a privacidade de ninguém, qual material podemos preparar para a mostra na Umbra?",
        "options":["Exibir prontuários de clientes","Fazer uma maquete e painéis ilustrados fictícios","Levar visitantes às áreas técnicas em funcionamento"],"correct":1,
        "reply":"Uma maquete, perfeito! Vou separar réplicas ilustrativas e pequenas curiosidades históricas. Sem dados pessoais, sem procedimentos. Marcela pode ajudar no percurso da exposição."},
    {"body":"O programa prevê maquetes na Umbra, leitura na sala de recepção e um mural comunitário. Quero que todo mundo consiga circular e que ninguém interrompa os atendimentos. Como organizar a visita?",
        "options":["Bloquear as portas para encher o salão","Passar a visita pelas áreas reservadas","Usar o salão público, com percurso livre e pausas"],"correct":2,
        "reply":"Excelente. Um roteiro de visita acolhedor, com espaço livre e sem atrapalhar o expediente. Leve o programa para Amália; quero ver a cara do Baltazar quando descobrir que a entrada é gratuita."}
]
static func hint(step: int) -> String:
    return HINTS[clampi(step,0,COMPLETE)]

static func expected_room(step: int) -> String:
    return str(ROUTE[step]) if step>=0 and step<COMPLETE else ""

static func correct(step: int, answer: int) -> bool:
    return step in [1,2] and answer==int(CLUES[step]["correct"])
