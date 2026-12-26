// title: Lights on
// seconds: 1.5
// Goes dark, then the lamps and signs of the new wallpaper light up first and the shadows follow.
vec3 go(vec2 px) {
    vec3 old = A(px) * (1. - smoothstep(0., .2, p)), new = B(px);
    float t = clamp((p - .17) / .83, 0., 1.);
    vec2 cell = floor(px / (4. * unit)) * 4. * unit + 2. * unit;     // same pixel size as the art
    vec3 c = B(cell);
    float bright = max(c.r, max(c.g, c.b));                          // lamps are saturated, so take the strongest channel
    float late = hash(floor(px / (150. * unit))) * .12;              // neighbouring lamps do not all switch at once
    float when = mix(.8, 0., smoothstep(.12, 1., bright)) + late * bright;
    float on = smoothstep(when, when + .1, t);
    float flash = on * exp(-(t - when) * 9.) * (1. - t);
    vec3 glow = B(px, 6.);
    glow *= glow * smoothstep(0., .25, t) * (1. - smoothstep(.45, 1., t)) * 1.3;
    return old + new * on * (1. + .7 * flash) + glow * (1. - on * .6);
}
