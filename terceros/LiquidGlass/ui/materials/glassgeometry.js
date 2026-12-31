.pragma library

// Geometry helpers for GlassMaterial. Each returns `current` when nothing changed, so writing the
// result back never dirties the scene graph and idle windows stay at zero frames.

function sameRect(a, b) {
    return a.x === b.x && a.y === b.y && a.width === b.width && a.height === b.height
}

// Region covered by `item` inside backdrop `b`, normalized to 0..1.
function regionIn(item, b, current) {
    if (!b || b.width <= 0 || b.height <= 0)
        return current
    const r = item.mapToItem(b, 0, 0, item.width, item.height)
    const n = Qt.rect(r.x / b.width, r.y / b.height, r.width / b.width, r.height / b.height)
    return sameRect(n, current) ? current : n
}

// Box enclosing the glass and its partner, in the glass's own coordinates.
function unionBox(glass, partner, current) {
    let n = Qt.rect(0, 0, glass.width, glass.height)
    if (partner) {
        const p = partner.mapToItem(glass, 0, 0, partner.width, partner.height)
        const x0 = Math.min(0, p.x), y0 = Math.min(0, p.y)
        n = Qt.rect(x0, y0, Math.max(glass.width, p.x + p.width) - x0, Math.max(glass.height, p.y + p.height) - y0)
    }
    return sameRect(n, current) ? current : n
}

// Partner center relative to the glass center, plus its half size.
function partnerShape(glass, partner, current) {
    if (!partner)
        return current
    const c = partner.mapToItem(glass, partner.width / 2, partner.height / 2)
    const n = Qt.vector4d(c.x - glass.width / 2, c.y - glass.height / 2, partner.width / 2, partner.height / 2)
    return n.x === current.x && n.y === current.y && n.z === current.z && n.w === current.w ? current : n
}

// Smallest rect holding every non-empty rect of `list`; empty rect when none.
function unite(list) {
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity
    for (const r of list) {
        if (!r || r.width <= 0 || r.height <= 0)
            continue
        x0 = Math.min(x0, r.x); y0 = Math.min(y0, r.y)
        x1 = Math.max(x1, r.x + r.width); y1 = Math.max(y1, r.y + r.height)
    }
    return x1 > x0 && y1 > y0 ? Qt.rect(x0, y0, x1 - x0, y1 - y0) : Qt.rect(0, 0, 0, 0)
}

// Grows `r` outward to a `step` grid and clips it to `w` x `h`: small moves keep the same capture.
function snapOut(r, step, w, h) {
    const x0 = Math.max(0, Math.floor(r.x / step) * step), y0 = Math.max(0, Math.floor(r.y / step) * step)
    const x1 = Math.min(w, Math.ceil((r.x + r.width) / step) * step), y1 = Math.min(h, Math.ceil((r.y + r.height) / step) * step)
    return x1 > x0 && y1 > y0 ? Qt.rect(x0, y0, x1 - x0, y1 - y0) : null
}

// True when `item` is `ancestor` or lies inside it: such a surface must not sample that capture.
function within(item, ancestor) {
    for (let p = item; p; p = p.parent)
        if (p === ancestor)
            return true
    return false
}
