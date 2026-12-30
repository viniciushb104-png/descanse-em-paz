extends RefCounted
## Classifica cada objeto em exatamente uma das duas passagens de desenho.
## O controlador usa coordenadas locais e o mesmo ponto de pés das colisões.
static func in_front(area: Rect2, ground_y: float, foot: Vector2) -> bool:
    # O sprite do jogador tem 52×85 e está deslocado 33 px para cima.
    if not foot.is_finite() or foot.y>=ground_y:
        return false
    return area.intersects(Rect2(foot-Vector2(26,76),Vector2(52,86)))

static func draws_in_pass(area: Rect2, ground_y: float, foot: Vector2, foreground: bool) -> bool:
    return in_front(area,ground_y,foot)==foreground
