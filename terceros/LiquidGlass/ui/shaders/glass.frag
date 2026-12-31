#version 440
// One pass per glass surface: ambient shadow, convex-bevel lens over the backdrop (edges
// compress what lies beyond them, the center magnifies slightly), chromatic split at the rim,
// frost, tint, two-sided rim light and sheen. The item exceeds the glass by `margin` for the shadow.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 sourceRect;    // ambient backdrop region under this item, normalized
    vec4 layerRect;     // same region in the content layer's own coordinates
    vec4 tint;          // rgb tint, a = tint strength
    vec4 rimColor;      // rgb light, a = rim intensity
    vec2 itemSize;      // logical size, shadow margin included
    vec2 shapeCenter;   // glass center from the item center (non-zero when a partner widens the item)
    vec2 shapeHalf;     // half size of the glass
    vec4 partner;       // liquid merge: partner center from the glass center (xy) and half size (zw)
    float partnerRadius;
    float blend;        // smooth-union distance in px; 0 = single shape
    vec2 lightDir;      // normalized, toward the virtual light
    float radius;
    float borderWidth;
    float highlight;
    float refraction;   // rim displacement in logical px (approximate lens, not physical optics)
    float bevel;        // width of the curved rim in logical px
    float magnify;      // center magnification, 0 = none
    float dispersion;   // chromatic split at the rim, 0..1
    float frost;        // 0 = clear glass, 1 = fully blurred
    float layerMix;     // 1 = composite a content layer over the ambient backdrop
    float saturation;   // vibrancy of what shows through, 1 = unchanged
    float dim;          // darkens what shows through (Apple suggests 0.35 for clear glass over bright media)
    float edgeFade;     // scroll edge effect: 1 = alpha fades out toward the bottom edge
    vec2 pointer;       // hover position from the glass center, logical px
    float pointerGlow;  // intensity of the light that follows the pointer
    float shadowOpacity;
    float shadowBlur;
    float shadowOffset;
    float backdropMix;  // 0 = flat translucent fallback, no texture reads
    float fillOpacity;
};
layout(binding = 1) uniform sampler2D ambientBlur;
layout(binding = 2) uniform sampler2D ambientSharp;
layout(binding = 3) uniform sampler2D layerBlur;
layout(binding = 4) uniform sampler2D layerSharp;

float roundedBoxSdf(vec2 p, vec2 b, float r)
{
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec2 roundedBoxNormal(vec2 p, vec2 b, float r)
{
    vec2 q = abs(p) - b + r;
    vec2 n = max(q.x, q.y) > 0.0 ? normalize(max(q, 0.0)) : (q.x > q.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0));
    return n * sign(p);
}

// Distance to the glass, or to the smooth union with its partner: nearby glass melts together.
float glassSdf(vec2 q, float r)
{
    float d = roundedBoxSdf(q, shapeHalf, r);
    if (blend <= 0.0)
        return d;
    float dB = roundedBoxSdf(q - partner.xy, partner.zw, min(partnerRadius, min(partner.z, partner.w)));
    float h = clamp(0.5 + 0.5 * (dB - d) / blend, 0.0, 1.0);
    return mix(dB, d, h) - blend * h * (1.0 - h);
}

vec2 glassNormal(vec2 q, float r)
{
    if (blend <= 0.0)
        return roundedBoxNormal(q, shapeHalf, r);
    const vec2 e = vec2(0.75, 0.0);   // central differences: correct normals along the merge neck
    vec2 g = vec2(glassSdf(q + e.xy, r) - glassSdf(q - e.xy, r), glassSdf(q + e.yx, r) - glassSdf(q - e.yx, r));
    return g / max(length(g), 1e-5);
}

// Explicit LOD everywhere: the backdrops have no mipmaps, and reads sit in per-pixel branches
// (outside the glass, flat center, no dispersion) where implicit derivatives are undefined.
vec4 scene(sampler2D ambient, sampler2D layer, vec2 c)
{
    vec4 a = textureLod(ambient, sourceRect.xy + c * sourceRect.zw, 0.0);
    vec2 lu = layerRect.xy + c * layerRect.zw;
    if (layerMix > 0.0 && all(greaterThanEqual(lu, vec2(0.0))) && all(lessThanEqual(lu, vec2(1.0)))) {
        vec4 l = textureLod(layer, lu, 0.0);
        a = l + a * (1.0 - l.a);
    }
    return a;
}

void main()
{
    vec2 p = (qt_TexCoord0 - 0.5) * itemSize - shapeCenter;
    vec2 halfSize = shapeHalf;
    float r = min(radius, min(halfSize.x, halfSize.y));
    float d = glassSdf(p, r);
    float aa = max(fwidth(d), 1e-3);
    float inside = 1.0 - smoothstep(-0.5 * aa, 0.5 * aa, d);
    // Two layers, as under a lifted sheet of glass: a wide penumbra thrown downwards and a tight
    // contact shadow hugging the edge, which keeps the outline crisp on any background.
    float key = 1.0 - smoothstep(-0.5 * shadowBlur, shadowBlur, glassSdf(p - vec2(0.0, shadowOffset), r));
    float contactBlur = max(2.0, 0.15 * shadowBlur);
    float contact = 1.0 - smoothstep(-0.5 * contactBlur, contactBlur, glassSdf(p - vec2(0.0, 0.12 * shadowOffset), r));
    float shadow = shadowOpacity * (1.0 - (1.0 - 0.85 * key * key) * (1.0 - 0.5 * contact)) * (1.0 - inside);
    // The shadow margin is often half the item: there only the shadow is drawn, with no texture reads.
    if (inside <= 0.0) {
        fragColor = vec4(0.0, 0.0, 0.0, shadow) * qt_Opacity;
        return;
    }

    vec2 n = glassNormal(p, r);
    float depth = max(-d, 0.0);
    float t = 1.0 - clamp(depth / max(min(bevel, min(halfSize.x, halfSize.y)), 1.0), 0.0, 1.0);
    float edge = 1.0 - sqrt(max(1.0 - t * t, 0.0));   // circular bevel: 1 at the rim, 0 on the flat top

    vec3 col = tint.rgb;
    float alpha = fillOpacity;
    if (backdropMix > 0.0) {
        vec2 lens = n * refraction * edge / itemSize;   // rim samples outward: the magnifier edge
        vec2 c = 0.5 + (qt_TexCoord0 - 0.5) * (1.0 - magnify) + lens;
        // Rim stays sharp so the lens reads; the flat center frosts so labels stay legible.
        // Each read is skipped where its weight is zero: 1 or 2 reads on the flat top, 3 or 4 on the rim.
        float frostMix = frost * (1.0 - 0.8 * edge);
        vec3 behind = vec3(0.0);
        if (frostMix != 1.0) {
            vec4 g = scene(ambientSharp, layerSharp, c);
            vec3 sharp = g.rgb;
            if (dispersion > 0.0 && edge > 0.0) {
                vec2 split = lens * dispersion;
                sharp = vec3(scene(ambientSharp, layerSharp, c + split).r, g.g,
                             scene(ambientSharp, layerSharp, c - split).b);
            }
            behind = sharp * (1.0 - frostMix);
        }
        if (frostMix != 0.0)
            behind += scene(ambientBlur, layerBlur, c).rgb * frostMix;
        behind = mix(vec3(dot(behind, vec3(0.2126, 0.7152, 0.0722))), behind, saturation) * (1.0 - dim);
        col = mix(behind, tint.rgb, tint.a);
        alpha = 1.0;
    }

    float lit = clamp(dot(n, lightDir), 0.0, 1.0);
    float shade = clamp(-dot(n, lightDir), 0.0, 1.0);
    float rimBand = 1.0 - smoothstep(0.0, borderWidth + aa, depth);
    float facing = clamp(dot(p / max(halfSize, vec2(1.0)), lightDir) * 0.5 + 0.5, 0.0, 1.0);
    // Light enters on the lit side and reflects inside the glass to the opposite rim.
    float rim = rimBand * (0.25 + 0.75 * lit + 0.45 * shade) + 0.12 * edge * edge * (lit + 0.4 * shade);
    // Glossy reflection: a soft bright arc inside the bevel that follows the corner, as on polished slabs.
    float bevelW = max(min(bevel, min(halfSize.x, halfSize.y)), 1.0);
    float arc = (depth - 0.3 * bevelW) / (0.12 * bevelW);
    float gloss = 2.5 * highlight * exp(-arc * arc) * (lit + 0.25 * shade);
    col += rimColor.rgb * gloss;
    vec2 toPointer = (p - pointer) / max(min(halfSize.x, halfSize.y), 1.0);
    float glow = pointerGlow * exp(-1.6 * dot(toPointer, toPointer));
    col += rimColor.rgb * (highlight * facing * facing * facing + rimColor.a * rim + glow);
    alpha *= 1.0 - edgeFade * smoothstep(-halfSize.y, halfSize.y, p.y);

    float a = inside * alpha;
    fragColor = (vec4(clamp(col, 0.0, 1.0) * a, a) + vec4(0.0, 0.0, 0.0, shadow) * (1.0 - a)) * qt_Opacity;
}
