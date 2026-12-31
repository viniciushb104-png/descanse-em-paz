extends RefCounted
## Maquetes de Santa Mortalha, sem formulários ou procedimentos reais.
const ROUTES := [
    {"code":"SM-041","name":"Pasta de Teodoro (amostra)","rows":["#######","#S..#D#","#.#...#","#F.P.X#","#######"]},
    {"code":"SM-052","name":"Pasta de Luzia (amostra)","rows":["#######","#DP..S#","#...#.#","#X#F..#","#######"]}
]
const DESTINATIONS := ["Exposição pública","Armário de amostras","Mesa de conferência"]
const RULES := ["Maquetes e objetos culturais sem dados pessoais.","Materiais fictícios conferidos que ficam guardados.","Itens sem identificação ou com registro pendente."]
const BENCHES := [
    {"title":"Montagem da mostra de Clotilde","items":[
        {"text":"Tecidos decorativos conferidos","art":"linen","bin":0},
        {"text":"Caixa vazia da maquete","art":"box","bin":0},
        {"text":"Pasta de amostras organizada","art":"pouch","bin":1},
        {"text":"Kit de tecidos de reserva","art":"linen","bin":1},
        {"text":"Envelope sem identificação","art":"envelope","bin":2},
        {"text":"Lista sem conferência","art":"checklist","bin":2}
    ]},
    {"title":"Encerramento da exposição","items":[
        {"text":"Cartão público de agradecimento","art":"tray","bin":0},
        {"text":"Caixa da maquete para o mural","art":"box","bin":0},
        {"text":"Tecidos limpos da maquete guardados","art":"linen","bin":1},
        {"text":"Lista de acervo conferida","art":"checklist","bin":1},
        {"text":"Pasta sem código de acervo","art":"pouch","bin":2},
        {"text":"Envelope de origem desconhecida","art":"envelope","bin":2}
    ]}
]
