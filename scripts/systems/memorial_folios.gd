extends RefCounted
## Histórias fictícias de placas históricas (M), não jazigos reserváveis (L), independentes dos 20 atendimentos.
## O campo sem comprovação permanece pendente; nunca inventamos uma inscrição.
const CASES := [
    {"name":"O jardineiro dos sinos","story":"Eudóxia encontrou uma placa no jardim leste. O livro original confirma a identificação e o ano.","sources":["Livro de registros · M-03 · Elias Fontes","Inventário antigo · Elias Fontes · 1978","Foto: uma muda de alecrim ao lado da placa."],"choices":[["M-03","M-08","M-13"],["Elias Fontes","Elisa Fontes","Elias Flores"],["1973","1978","1987"]],"answer":[0,0,1],"note":"Elias cuidava do jardim e consertava o sino da capela. Sua placa voltou a contar sua história."},
    {"name":"A bibliotecária da névoa","story":"Duas fontes se completam. Confira o código e mantenha o nome exatamente como foi registrado.","sources":["Mapa do Memorial · M-14 · Aurora Dias","Livro de visitas · Aurora Dias · 1986","Bilhete de Eudóxia: ela emprestava livros aos vizinhos."],"choices":[["M-04","M-14","M-24"],["Aurora Diniz","Arlinda Dias","Aurora Dias"],["1986","1968","1989"]],"answer":[1,2,0],"note":"Aurora anotava histórias nas margens dos livros. Uma violeta marca sua placa."},
    {"name":"O registro incompleto","story":"A última placa tem uma data ilegível. Nenhum documento confirma o ano. Deixe a data pendente em vez de adivinhar.","sources":["Mapa do Memorial · M-21 · Nilo Braga","Livro de registros · Nilo Braga · ano ilegível","Parte rasgada: ano não recuperado. Não existe segunda fonte."],"choices":[["M-12","M-22","M-21"],["Nilo Braga","Nilo Braza","Nina Braga"],["1990","1991","Pendente"]],"answer":[2,0,2],"note":"Nilo desenhava violetas nos envelopes. A ficha continua sinalizada para pesquisa; a data não foi inventada."}
]
const FIELDS := ["Placa","Nome","Ano"]
static func valid_choices(level: int,raw: Variant) -> Array[int]:
    var result: Array[int]=[-1,-1,-1]
    if raw is Array and raw.size()==3:
        for i in range(3):
            if raw[i] is int and raw[i]>=0 and raw[i]<CASES[level]["choices"][i].size():
                result[i]=raw[i]
    return result

static func correct(level: int,choices: Array) -> bool:
    return choices==CASES[level]["answer"]

static func missing(level: int, choices: Array) -> Array[String]:
    var result: Array[String]=[]
    for i in range(3):
        if choices[i]!=CASES[level]["answer"][i]: result.append(FIELDS[i])
    return result
