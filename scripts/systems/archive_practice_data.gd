extends RefCounted
## Cópias de treinamento inspiradas nas histórias; números, destinos e
## vistos internos são exemplos fictícios. Nenhum documento é real.
const FIELDS := ["Referência","Pessoa homenageada","Destino interno","Visto interno"]
const CASES := [
    {"title":"Os ponteiros de Ernesto","note":"Recupere a lembrança do relojoeiro do B-13. Compare as duas cópias com a ficha de referência.",
        "reference":["TRE-013","Ernesto Vale","B-13","Presente"],
        "documents":[["TRE-013","Ernesto Vale","B-13","Presente"],["TRE-013","Ernesto Vale","B-13","Presente"]],
        "lesson":"As referências coincidem neste exercício. Registre a conferência, não uma autorização real."},
    {"title":"Os lírios de Artur","note":"O irmão de Afonso cultivava lírios. Cuidado com uma referência trocada na pasta de treinamento.",
        "reference":["TRE-014","Artur","B-14","Presente"],
        "documents":[["TRE-014","Artur","B-14","Presente"],["TRE-041","Artur","B-14","Presente"]],
        "lesson":"A referência TRE-041 diverge: preserve a pendência em vez de unir duas pastas por semelhança."},
    {"title":"As cartas de Rosa","note":"A costureira guardava cartas da família. Confira nome e destino; um registro pode ter mais de uma diferença.",
        "reference":["TRE-025","Rosa","Jardim 05","Presente"],
        "documents":[["TRE-025","Rosa","Jardim 05","Presente"],["TRE-025","Rosália","Jardim 06","Presente"]],
        "lesson":"Duas divergências exigem revisão; não suponha que nomes parecidos identificam a mesma pessoa."},
    {"title":"Lanternas de Celeste","note":"Uma cópia fictícia da jornada de Celeste. Compare também o visto interno; a escolha da urna não equivale à conferência.",
        "reference":["TRE-027","Celeste Luzia","Umbra","Presente"],
        "documents":[["TRE-027","Celeste Luzia","Umbra","Ausente"],["TRE-027","Celeste Luzia","Umbra","Presente"]],
        "lesson":"Mesmo com identificação coincidente, o visto ausente permanece pendente. O exercício não libera cremação."},
    {"title":"O violino de Augusto","note":"A família de Augusto deseja um registro organizado. Examine os dois documentos até o fim.",
        "reference":["TRE-016","Augusto","Jardim 16","Presente"],
        "documents":[["TRE-016","Augusto","Jardim 16","Presente"],["TRE-016","Augusto","Jardim 16","Presente"]],
        "lesson":"As duas cópias coincidem. Ordem e rastreabilidade preservam a memória, independentemente do preço do serviço."},
    {"title":"Os mesmos números?","note":"Baltazar encontrou um último envelope de teste: as cópias foram misturadas durante a mudança do arquivo.",
        "reference":["TRE-030","Teodoro Lume","Mural","Presente"],
        "documents":[["TRE-031","Teodoro Lume","Mural","Presente"],["TRE-030","Teodoro Lume","Acervo","Ausente"]],
        "lesson":"Não existe conferência parcial para uma pasta com divergências: marque as três pendências antes de arquivar."}
]

static func differences(index: int) -> Array[Vector2i]:
    var result: Array[Vector2i]=[]
    var item: Dictionary=CASES[index]
    for doc in range(2):
        for f in range(FIELDS.size()):
            if item["documents"][doc][f]!=item["reference"][f]:
                result.append(Vector2i(doc,f))
    return result
