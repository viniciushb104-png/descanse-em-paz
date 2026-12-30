extends RefCounted
## Missão paralela autoral de memória comunitária, sem registros clínicos,
## valores reais ou operações funerárias. Não depende dos 20 casos.
const TITLE := "O Último Bilhete de Teodoro"
const REWARD := 120
const REPUTATION := 2
const COMPLETE := 4
const ROUTE := ["hospital","garagem","crematorio","hospital"]
const PEOPLE := {
    "hospital":["Dra. Penélope Alvorada","medica"],
    "garagem":["Arquimedes Ossário","motorista"],
    "crematorio":["Seu Cinério Brasa","crematorio"]
}
const HINTS := [
    "Na mesa de recados do Hospital Santa Última Hora, Penélope encontrou um bilhete antigo.",
    "Leve a lembrança à mesa de recados da Garagem da Última Viagem. Arquimedes conhece as antigas rotas da cidade.",
    "Procure Cinério na mesa de recados do Crematório Cinzas & Cia. Ele guarda um álbum de fotografias da antiga linha de bonde.",
    "Volte à mesa de recados do hospital para completar o mural de memórias.",
    "O último bilhete de Teodoro está no mural de memórias de Santa Mortalha."
]
const CLUES := [
    {},
    {"body":"Quando eu era garoto, Teodoro Lume vendia passagens do bonde. Guardava um desenho da ponte de ferro, que tinha um relógio dourado no alto. Nesse bilhete ele escreveu: ‘Nosso primeiro passeio acabou onde o relógio vê o rio’. Qual era o lugar?", "options":["Portão do Jardim","Ponte do Relógio","Empório das Últimas Coisas"],"correct":1,"reply":"É isso! A Ponte do Relógio. Vou acrescentar ao bilhete uma cópia da antiga rota. Cinério tem o álbum da linha de bonde."},
    {"body":"Teodoro colecionava lembranças dos passeios, especialmente os bilhetes azuis da linha 7. Eis três cartões do velho álbum: um bilhete verde da linha 2, um azul da linha 7 e um roxo da linha 3. Qual corresponde à recordação?", "options":["Linha 2 — verde","Linha 3 — roxo","Linha 7 — azul"],"correct":2,"reply":"Exatamente. Agora o mural terá a recordação certa. Leve a cópia do bilhete e da rota de volta a Penélope."}
]

static func hint(step: int) -> String:
    return HINTS[clampi(step,0,COMPLETE)]

static func expected_room(step: int) -> String:
    return str(ROUTE[step]) if step>=0 and step<COMPLETE else ""

static func correct(step: int, choice: int) -> bool:
    return step in [1,2] and choice==int(CLUES[step]["correct"])
