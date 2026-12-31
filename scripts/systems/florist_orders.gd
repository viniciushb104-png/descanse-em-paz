extends RefCounted
## Encomendas de treinamento fictícias. Referências às histórias existentes
## são exercícios de composição, não novos pedidos das ordens autorizadas.
const FLOWERS := {
    "lily":{"name":"Lírio branco","cost":10},
    "rose":{"name":"Rosa vinho","cost":12},
    "daisy":{"name":"Margarida","cost":7},
    "violet":{"name":"Violeta","cost":8},
    "greenery":{"name":"Folhagem","cost":4}
}
const BASES := {
    "none":{"name":"Sem arranjo","cost":0},
    "vase":{"name":"Vaso alto","cost":8},
    "bowl":{"name":"Taça baixa","cost":6},
    "wreath":{"name":"Coroa vegetal","cost":10}
}
const BASE_ORDER := ["none","vase","bowl","wreath"]
const BOW_PRICE := 3
const ORDERS := [
    {"title":"Lírios de Artur","case":"case_1","speaker":"Sr. Afonso",
        "story":"Meu irmão dividia mudas com os vizinhos. Quero algo simples, com dois lírios e um ramo verde.",
        "request":"Vaso alto • 2 lírios e 1 folhagem\nLírio no centro • sem laço",
        "slots":[1,2,3],"base":"vase","counts":{"lily":2,"greenery":1},"center":"lily","mirror":false,"outer":"","bow":0,"budget":34,
        "reply":"Afonso: É como os lírios do jardim dele. A simplicidade também pode ser bonita."},
    {"title":"As cartas de Rosa","case":"case_5","speaker":"Sr. Gil",
        "story":"Tia Rosa não precisava de luxo. Vamos usar margaridas, equilibradas com folhas nas pontas.",
        "request":"Taça baixa • 3 margaridas e 2 folhagens\nFolhagens nas pontas • sem laço",
        "slots":[0,1,2,3,4],"base":"bowl","counts":{"daisy":3,"greenery":2},"center":"daisy","mirror":true,"outer":"greenery","bow":0,"budget":35,
        "reply":"Gil: Obrigado por respeitar o limite. A carta e as flores já dizem o necessário."},
    {"title":"A melodia de Augusto","case":"case_16","speaker":"Sr. Benício",
        "story":"O violino do meu tio tinha uma beleza equilibrada. Quero três rosas, dois ramos verdes e um laço aprovado.",
        "request":"Vaso alto • 3 rosas e 2 folhagens\nRosa central • lados em espelho • com laço",
        "slots":[0,1,2,3,4],"base":"vase","counts":{"rose":3,"greenery":2},"center":"rose","mirror":true,"outer":"","bow":1,"budget":55,
        "reply":"Benício: O acabamento está cuidadoso e o valor foi conferido antes de confirmar."},
    {"title":"Vigília das Violetas","case":"","speaker":"Anselmo Velário",
        "story":"Para o memorial comunitário: uma coroa colorida, sem impor símbolos de uma crença aos visitantes.",
        "request":"Coroa • 2 violetas, 1 lírio, 1 margarida, 1 folhagem\nVioleta no centro • laço opcional",
        "slots":[0,1,2,3,4],"base":"wreath","counts":{"violet":2,"lily":1,"daisy":1,"greenery":1},"center":"violet","mirror":false,"outer":"","bow":-1,"budget":50,
        "reply":"Anselmo: Ficou acolhedor. Cada pessoa pode recordar à sua maneira."},
    {"title":"A escolha de não encomendar","case":"","speaker":"Família fictícia",
        "story":"Preferimos uma despedida sem flores nem adornos. Não precisamos de um arranjo de cortesia.",
        "request":"Sem arranjo • sem itens • sem laço\nNenhuma cobrança",
        "slots":[],"base":"none","counts":{},"center":"","mirror":false,"outer":"","bow":0,"budget":0,
        "reply":"Madame Amália: Respeitar um não também faz parte do nosso ofício. Carinho não se mede pela venda."}
]

static func total(base: String,stems: Array,bow: bool) -> int:
    var cost:=int(BASES.get(base,BASES["none"])["cost"])+(BOW_PRICE if bow else 0)
    for stem in stems:
        if FLOWERS.has(stem): cost+=int(FLOWERS[stem]["cost"])
    return cost

static func errors(index: int,base: String,stems: Array,bow: bool) -> Array[String]:
    var order: Dictionary=ORDERS[clampi(index,0,ORDERS.size()-1)]
    var issues: Array[String]=[]
    if base!=order["base"]: issues.append("Confira o recipiente solicitado.")
    if stems.size()!=5: return ["Confira os cinco espaços da bancada."]
    var actual: Dictionary={}
    for i in range(stems.size()):
        var stem: Variant=stems[i]
        if str(stem).is_empty(): continue
        if not i in order["slots"] or not FLOWERS.has(stem):
            issues.append("Há um item fora da encomenda.")
            continue
        actual[stem]=int(actual.get(stem,0))+1
    if actual!=order["counts"]: issues.append("Confira tipos e quantidades de flores e folhagens.")
    if not str(order["center"]).is_empty() and stems[2]!=order["center"]:
        issues.append("Confira a flor pedida para o centro.")
    if bool(order["mirror"]) and (stems[0]!=stems[4] or stems[1]!=stems[3]):
        issues.append("Equilibre os dois lados em espelho.")
    if not str(order["outer"]).is_empty() and (stems[0]!=order["outer"] or stems[4]!=order["outer"]):
        issues.append("A família pediu folhagem nas duas pontas.")
    if int(order["bow"])>=0 and bow!=(int(order["bow"])==1):
        issues.append("Confira se o laço foi autorizado.")
    if total(base,stems,bow)>int(order["budget"]): issues.append("O total ultrapassa o orçamento.")
    return issues
