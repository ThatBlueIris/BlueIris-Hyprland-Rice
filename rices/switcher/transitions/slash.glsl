// title: Slash
// seconds: 1.1
// One cut along the slant of the panels, then the two halves slide apart.
vec3 go(vec2 px) {
    float cut = along(at), side = along(px) - cut;
    float t = clamp((p - .2) / .8, 0., 1.), open = t * t * t * (size.x + size.y * slant);
    vec2 move = vec2(1., -.12) * open;
    vec3 c = B((px - at) / mix(1.12, 1., smoothstep(0., 1., t)) + at) * mix(.35, 1., smoothstep(.1, 1., t));
    float shade = 0.;
    for (float s = -1.; s < 2.; s += 2.) {                           // left half, right half
        vec2 q = px - move * s;
        float in_half = (along(q) - cut) * s;
        bool inside = q.y > 0. && q.y < size.y && q.x > -size.x && q.x < 2. * size.x;
        shade = max(shade, inside ? 1. - clamp(-in_half / (70. * unit), 0., 1.) : 0.);
        if (in_half > 0. && inside && q.x > 0. && q.x < size.x) return mix(accent, A(q), smoothstep(1., 5., in_half / unit + 9. * step(p, .001)));
    }
    float tip = smoothstep(0., .16, p) * size.y * 1.1;
    float line = clamp(3. * unit - abs(side) + .5, 0., 1.) * step(px.y, tip) * (1. - smoothstep(.2, .3, p));
    return mix(c * (1. - .6 * shade * step(.001, t)), vec3(1), line);
}
