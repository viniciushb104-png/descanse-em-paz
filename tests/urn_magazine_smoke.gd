extends SceneTree
const MAIN=preload("res://scenes/main.tscn")
const URNS=preload("res://scripts/systems/urn_catalog.gd")
const MAGAZINE=preload("res://scripts/systems/funeral_magazine_data.gd")
const STORE=preload("res://scripts/systems/save_store.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error(reason)
    quit(204)

func _run() -> void:
    STORE.clear()
    var expected_prices := [180,240,280,260,320,380,200,420,460,480,550,650]
    var stock := {}
    for model in URNS.URNS:
        stock[str(model["id"])]=1
    var browse: Array=MAGAZINE.urn_pages(stock,"browse")
    var shop: Array=MAGAZINE.urn_pages(stock,"shop",9999)
    var offer: Array=MAGAZINE.urn_pages(stock,"offer")
    var no_cash: Array=MAGAZINE.urn_pages(stock,"shop",0)
    var no_stock: Array=MAGAZINE.urn_pages({},"offer")
    if browse.size()!=16 or URNS.URNS.size()!=12 or URNS.FAMILY_BUDGET!=380:
        _fail("Contagem de páginas, modelos ou orçamento mudou.")
        return
    var seen := {}
    for i in range(URNS.URNS.size()):
        var model: Dictionary=URNS.URNS[i]
        var id: String=str(model["id"])
        var index: int=URNS.page_index(id)
        var path: String=URNS.product_art(id)
        if index!=i+2 or int(model["price"])!=expected_prices[i] or seen.has(path) or not ResourceLoader.exists(path,"Texture2D"):
            _fail("Recurso ou preço incorreto: "+id)
            return
        seen[path]=true
        var tex := load(path) as Texture2D
        var image: Image=tex.get_image()
        if tex.get_size()!=Vector2(512,512) or image==null or image.detect_alpha()==Image.ALPHA_NONE or not Rect2i(15,15,482,482).encloses(image.get_used_rect()):
            _fail("Sprite inválido ou corte de margem: "+id)
            return
        for page in [browse[index],shop[index],offer[index]]:
            if page.get("art")!=path or bool(page.get("preview",true)):
                _fail("Arte definitiva não aparece em todos os modos: "+id)
                return
        var expected_offer := "urn_select_"+id if expected_prices[i]<=380 else ""
        if not str(browse[index].get("action","")).is_empty() or shop[index].get("action")!="urn_buy_"+id or str(offer[index].get("action",""))!=expected_offer or not str(no_cash[index].get("action","")).is_empty() or not str(no_stock[index].get("action","")).is_empty():
            _fail("Regras de transação alteradas: "+id)
            return
        if not str(shop[index]["transaction_line"]).contains("Aquisição: R$ %d" % URNS.cost(id)) or not str(offer[index]["transaction_line"]).contains("Venda: R$ %d" % expected_prices[i]):
            _fail("Aquisição/venda não estão diferenciadas: "+id)
            return
    for idx in [0,1,14,15]:
        for page in [browse[idx],shop[idx],offer[idx]]:
            if not str(page.get("action","")).is_empty() or not str(page.get("transaction_line","")).is_empty():
                _fail("Página editorial não pode realizar transação.")
                return
    var game: Node2D=MAIN.instantiate()
    root.add_child(game)
    await process_frame
    game._close()
    game.rooms.enter("fornecedor")
    game.rooms.case_index=3
    game._close()
    var cash: int=game.money
    var initial: int=int(game.rooms.inventory["urna"])
    game.rooms.open_urn_magazine("browse")
    await process_frame
    var view: Control=game.magazine_view
    if view==null or not view.urn_book or view.index!=0:
        _fail("Revista do Empório não abriu pela capa.")
        return
    for idx in [1,14,15]:
        view.go(idx)
        if view.art.texture==null or not view.body.visible or view.spread.visible or not view.editorial_button.visible or view.select_button.visible:
            _fail("Editorial sem arte, texto nativo ou ampliação.")
            return
        view._open_editorial()
        if not is_instance_valid(view.editorial_overlay):
            _fail("Ampliação editorial não abriu.")
            return
        view._close_editorial()
    view.go(1)
    view._toggle_back()
    if not view.back_visible or view.select_button.visible or view.art.texture==null or not view.art.texture.resource_path.ends_with("/urn_editorial/contracapa.png"):
        _fail("Contracapa não é leitura independente.")
        return
    view._toggle_back()
    if view.index!=1 or view.back_visible:
        _fail("Contracapa não retornou à página correta.")
        return
    view.go(URNS.page_index("memoria_da_lua"))
    if view.art.texture==null or not view.art.texture.resource_path.ends_with("/memoria_da_lua/produto.png") or not view.body.visible or view.spread.visible or view.select_button.visible or view.notice.visible:
        _fail("Página de consulta não usa sprite e texto nativos.")
        return
    game._close()
    if game.money!=cash or int(game.rooms.inventory["urna"])!=initial:
        _fail("Folhear revista alterou saldo ou estoque.")
        return
    game.rooms.open_urn_magazine("shop")
    view=game.magazine_view
    view.go(URNS.page_index("memoria_da_lua"))
    if view.select_button.disabled or not view.select_button.visible:
        _fail("Compra válida bloqueada.")
        return
    view.select_button.pressed.emit()
    await process_frame
    view=game.magazine_view
    if view==null or view.index!=URNS.page_index("memoria_da_lua") or int(game.rooms.inventory["urna"])!=initial+1 or int(game.rooms.urn_stock.get("memoria_da_lua",0))!=1 or game.money!=cash-URNS.cost("memoria_da_lua"):
        _fail("Compra não retornou ao produto atual ou alterou SKU/caixa incorretamente.")
        return
    game._close()
    game.rooms.cremation_referral={"id":"CE-027","status":"referred"}
    game.rooms.open_urn_magazine("offer")
    view=game.magazine_view
    view.go(URNS.page_index("legado"))
    if not view.select_button.disabled or not view.notice.text.contains("orçamento"):
        _fail("Oferta acima do orçamento não foi bloqueada.")
        return
    view.go(URNS.page_index("jardim_de_estrelas"))
    if not view.select_button.disabled or not view.notice.text.contains("estoque"):
        _fail("Oferta sem estoque não foi bloqueada.")
        return
    view.go(URNS.page_index("memoria_da_lua"))
    if view.select_button.disabled:
        _fail("Oferta do modelo adquirido não foi habilitada.")
        return
    view.select_button.pressed.emit()
    game._on_choice("urn_confirm_memoria_da_lua")
    if game.rooms.cremation_referral.get("urn")!="memoria_da_lua" or game.rooms.cremation_referral.get("status")!="quoted" or int(game.rooms.inventory["urna"])!=initial+1 or game.money!=cash-URNS.cost("memoria_da_lua"):
        _fail("Oferta não preservou o modelo ou cobrou/reservou antes de autorização.")
        return
    game.queue_free()
    await process_frame
    STORE.clear()
    print("MEMÓRIAS QUE PERMANECEM OK: 12 sprites, 16 páginas, consulta, compra, orçamento, estoque e proposta sem cobrança.")
    quit(0)
