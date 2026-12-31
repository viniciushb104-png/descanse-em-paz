extends RefCounted
## Situações de triagem fictícias, não um procedimento técnico de inspeção
## automotiva, reparo ou certificação. O medidor é uma mecânica de fantasia.
const TOOLS := {
    "lamp":{"name":"Lanterna","key":"Q"},
    "gauge":{"name":"Medidor","key":"W"},
    "scanner":{"name":"Scanner mágico","key":"E"},
    "clipboard":{"name":"Prancheta","key":"R"}
}
const TOOL_ORDER := ["lamp","gauge","scanner","clipboard"]
const ZONES := [
    {"name":"Faróis","tool":"lamp","point":Vector2(0.14,0.56),"timed":false},
    {"name":"Rodas","tool":"gauge","point":Vector2(0.34,0.82),"timed":true},
    {"name":"Painel de alerta","tool":"scanner","point":Vector2(0.43,0.34),"timed":true},
    {"name":"Compartimento","tool":"lamp","point":Vector2(0.76,0.39),"timed":false},
    {"name":"Registros","tool":"clipboard","point":Vector2(0.27,0.89),"timed":false},
    {"name":"Kit de serviço","tool":"clipboard","point":Vector2(0.73,0.89),"timed":false}
]
## Cada pista contém [observação, encaminhar à revisão?].
const CASES := [
    {"title":"Limousine da Última Viagem","art":"classic","intro":"Arquimedes: Começamos pelo carro conhecido. Confira os seis pontos antes de decidir sobre a rota de treino.",
        "clues":[["No cenário, as luzes respondem ao teste visual.",false],
            ["O mostrador fictício não apresenta alerta nas rodas.",false],
            ["O painel de treino informa que não há alerta pendente.",false],
            ["O cartão do compartimento indica limpeza e itens conferidos.",false],
            ["A ficha simulada está completa e corresponde a esta limousine.",false],
            ["Todos os itens previstos no kit fictício estão presentes.",false]],
        "reply":"Arquimedes: Conferência completa, sem pendências neste exercício. Agora sim, até o fantasma pode pegar a estrada!"},
    {"title":"Vigia Verde","art":"vigia","intro":"Osvaldo: Esta veio do Jardim do Último Suspiro. O pessoal quer colocá-la na rota, mas vamos conferir tudo.",
        "clues":[["Uma luz dianteira não responde no cenário de treino.",true],
            ["O mostrador fictício das rodas está sem aviso.",false],
            ["Nenhum alerta aparece no painel simulado.",false],
            ["A ficha de inspeção indica um item solto no compartimento.",true],
            ["Os registros simulados correspondem ao veículo.",false],
            ["O kit fictício está completo.",false]],
        "reply":"Osvaldo: Boa! A Vigia fica na garagem para revisão. Um atraso resolvido com cuidado é melhor que um problema na estrada."},
    {"title":"Noite Azul","art":"noite","intro":"Arquimedes: A limousine azul está escalada para uma longa viagem. Não confunda aparência elegante com condição conferida.",
        "clues":[["As luzes respondem na demonstração.",false],
            ["O visor de treino assinala uma pendência nas rodas.",true],
            ["O scanner de fantasia indica alerta de frenagem na ficha.",true],
            ["O compartimento está registrado como conferido.",false],
            ["A identificação da ficha não é a deste carro.",true],
            ["O cartão do kit indica que os itens estão presentes.",false]],
        "reply":"Arquimedes: Muito bem. Três pendências registradas, nenhuma improvisação. A Noite Azul aguarda profissionais habilitados."},
    {"title":"Aurora Vinho","art":"aurora","intro":"Osvaldo: O carro de reserva chegou antes do Festival das Lanternas. Faça a conferência final com atenção.",
        "clues":[["As luzes do cenário respondem sem divergência.",false],
            ["O mostrador fictício não aponta alerta.",false],
            ["O painel simulado não apresenta aviso pendente.",false],
            ["A ficha do compartimento confirma os itens de treino em ordem.",false],
            ["Identificação e registros fictícios correspondem à Aurora.",false],
            ["O cartão do kit de serviço está completo.",false]],
        "reply":"Osvaldo: A Aurora terminou o exercício sem pendências. Guardião da Frota, agora você pode experimentar a pista de treino!"}
]

static func needs_review(level: int) -> bool:
    for clue in CASES[level]["clues"]:
        if bool(clue[1]): return true
    return false
