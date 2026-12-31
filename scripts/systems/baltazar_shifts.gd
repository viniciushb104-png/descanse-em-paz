extends RefCounted
## Movimentos e planos exclusivamente fictícios. As linhas são [ref, descrição, valor].
## Comprovantes: [ref, descrição, valor, prova disponível, arte, observação].
## Compromissos: [descrição, valor, autorizado no exercício, obrigatório].
const SHIFTS := [
    {"title":"O primeiro expediente","intro":"Baltazar: Nem todo boleto que volta é uma assombração. Às vezes é uma segunda via!",
        "opening":120,
        "rows":[["A-01","Recebimento B-13",180],["A-02","Fornecedor de flores",-60],["A-03","Conta de água",-40]],
        "docs":[["A-02","Nota + comprovante",-60,true,"invoice","Pagamento ao fornecedor registrado."],
            ["A-01","Comprovante de recebimento",180,true,"receipt","Valor recebido na conta."],
            ["A-02","Segunda via",-60,true,"haunted_bill","Mesmo número e valor de uma via anterior."],
            ["A-03","Comprovante de água",-40,true,"receipt","Pagamento efetuado."],
            ["A-04","Previsão de recebimento",100,false,"envelope","Ainda não recebido. Não é entrada de caixa."]],
        "reserve":50,"plan_note":"Separe a manutenção e a reserva combinada. As lâmpadas foram autorizadas, mas a decoração de luxo não.",
        "allocations":[["Manutenção dos caminhos",70,true,true],["Lâmpadas de reposição",30,true,false],["Enfeite luxuoso",65,false,false]],
        "reply":"Baltazar: Uma segunda via não é um segundo pagamento. Nem no além cobramos duas vezes!"},

    {"title":"A fatura que mudou de valor","intro":"Gervásio enviou documentos do Empório. Compare a referência E O VALOR; aparência não comprova pagamento.",
        "opening":150,
        "rows":[["B-01","Recebimento do atendimento",220],["B-02","Reposição de caixões",-70],["B-03","Energia do Empório",-55],["B-04","Recebimento de adorno",45]],
        "docs":[["B-01","Comprovante divergente",210,true,"receipt","O valor da via precisa conferir com o extrato."],
            ["B-02","Nota de reposição",-70,true,"invoice","Referência e valor registrados."],
            ["B-01","Comprovante corrigido",220,true,"receipt","Nova via recebida após a divergência."],
            ["B-03","Conta de energia",-55,true,"invoice","Quitação registrada."],
            ["B-04","Comprovante de recebimento",45,true,"receipt","Crédito confirmado."],
            ["B-02","Cópia do comprovante",-70,true,"haunted_bill","Já existe uma via do mesmo lançamento."]],
        "reserve":60,"plan_note":"Salários e estoque são compromissos assumidos. Escolha se cabe uma melhoria autorizada; não estoure o caixa.",
        "allocations":[["Salários da equipe",110,true,true],["Reposição contratada",50,true,true],["Lâmpadas adicionais",35,true,false],["Pintura futura",65,true,false],["Adorno não autorizado",20,false,false]],
        "reply":"Baltazar: Conferir o número sem conferir o valor é como fechar um caixão sem conferir a tampa."},

    {"title":"O crédito da névoa","intro":"Apareceu um crédito sem comprovante. O extrato reflete o dinheiro; a origem ainda precisa ser apurada.",
        "opening":100,
        "rows":[["C-01","Recebimento confirmado",160],["C-02","Compra de velas",-45],["C-03","Abastecimento",-30],["C-99","Crédito não identificado",90]],
        "docs":[["C-04","Receita prevista",120,false,"envelope","Uma promessa ainda não é recebimento."],
            ["C-01","Comprovante de entrada",160,true,"receipt","Recebimento confirmado."],
            ["C-02","Nota + comprovante",-45,true,"invoice","Materiais da capela."],
            ["C-03","Comprovante de combustível",-30,true,"receipt","Abastecimento efetuado."],
            ["C-77","Cobrança sem comprovação",-50,false,"haunted_bill","Não há documento correspondente ao pagamento."]],
        "reserve":50,"plan_note":"Use apenas o limite prudente deste exercício, sem o crédito de origem desconhecida. Priorize equipe e frota.",
        "allocations":[["Equipe",75,true,true],["Combustível contratado",40,true,true],["Enfeites do salão",25,true,false],["Pagamento sem autorização",10,false,false]],
        "reply":"Baltazar: Um crédito misterioso não é um presente do além. Fica separado até esclarecermos a origem."},

    {"title":"O festival dos boletos malditos","intro":"O Festival das Lanternas se aproxima. Há um débito não identificado e cópias tentando entrar no livro.",
        "opening":210,
        "rows":[["D-01","Serviços recebidos",240],["D-02","Fornecedor Umbra",-90],["D-03","Energia e manutenção",-60],["D-04","Recebimento da frota",80],["D-99","Débito não identificado",-35]],
        "docs":[["D-02","Nota do fornecedor",-90,true,"invoice","Pagamento registrado."],
            ["D-01","Comprovante de serviços",240,true,"receipt","Entrada confirmada."],
            ["D-03","Comprovante de manutenção",-60,true,"receipt","Saída registrada."],
            ["D-02","Boleto ressuscitado",-90,true,"haunted_bill","A referência já apareceu neste turno."],
            ["D-04","Comprovante da frota",80,true,"receipt","Recebimento confirmado."],
            ["D-77","Via com referência diversa",-60,true,"haunted_bill","Mesmo valor que outro papel, mas referência diferente."],
            ["D-05","Previsão de venda",100,false,"envelope","Não entrou na conta."]],
        "reserve":80,"plan_note":"O débito desconhecido já reduziu o saldo do banco. Preserve a reserva combinada e compromissos; só inclua melhorias se couberem.",
        "allocations":[["Equipe do festival",120,true,true],["Energia e água contratadas",65,true,true],["Iluminação autorizada",50,true,false],["Pintura autorizada",45,true,false],["Compra não contratada",30,false,false]],
        "reply":"Baltazar: Fechamos o turno! O dinheiro não se multiplicou, mas os boletos aparentemente têm vida após a morte."}
]

static func balance(shift: int) -> int:
    var item: Dictionary=SHIFTS[shift]
    var value:=int(item["opening"])
    for row in item["rows"]: value+=int(row[2])
    return value
