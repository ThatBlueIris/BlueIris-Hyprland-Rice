// title: ASCII
// seconds: 1.3
// The old picture breaks into characters, space passes over from left to right, and the new one is typed out of it.
float glyph(int n, vec2 c) {   // 5x5 dots in one int, as in: . : + o #
    ivec2 g = ivec2(floor(vec2(c.x, 1. - c.y) * 7.)) - 1;
    if (g.x < 0 || g.x > 4 || g.y < 0 || g.y > 4) return 0.;
    return float((n >> (g.y * 5 + g.x)) & 1);
}
vec3 go(vec2 px) {
    vec2 cell = vec2(9., 15.) * unit, id = floor(px / cell), mid = (id + .5) * cell;
    float t = p * 1.5 - mid.x / size.x * .5 + (hash(id) - .5) * .12;   // each cell's own progress
    vec3 old = A(px), new = B(px);
    if (t <= .12) return old;
    if (t >= .88) return new;
    vec3 c = t < .5 ? A(mid, 3.) : B(mid, 3.);
    float light = dot(c, vec3(.3, .59, .11));
    int n = light < .1 ? 0 : light < .22 ? 4096 : light < .38 ? 131200 : light < .55 ? 145536 : light < .75 ? 476718 : 11512810;
    float on = glyph(n, fract(px / cell));
    vec3 tone = mix(vec3(light), accent, smoothstep(.12, 0., abs(t - .5)));   // amber where old meets new
    vec3 text = mix(vec3(.094), max(tone, light * .6 + .25), on);
    return mix(t < .5 ? old : new, text, smoothstep(.12, .24, t) * smoothstep(.88, .76, t));
}
