// title: Glitch
// seconds: 1.0
// Bad signal: rows jump sideways, the colours split, and each row lands on the new picture.
vec3 go(vec2 px) {
    float beat = floor(p * 16.), amount = sin(p * TAU * .5);
    float row = floor(px.y / (mix(16., 90., hash(vec2(beat, 2.))) * unit));
    float jump = (hash(vec2(row, beat)) - .5) * 420. * unit * amount * step(.6, hash(vec2(beat, row + 9.)));
    vec2 q = px + vec2(jump, 0.), s = vec2(16. * unit * amount, 0.);
    float swap = step(hash(vec2(floor(px.y / (36. * unit)), 5.)) * .6 + .2, p);
    vec3 a = vec3(A(q + s).r, A(q).g, A(q - s).b), b = vec3(B(q + s).r, B(q).g, B(q - s).b);
    vec3 c = mix(a, b, swap);
    vec2 block = floor(px / (vec2(160., 24.) * unit));
    c = mix(c, accent, .8 * step(.985 - .02 * amount, hash(block + beat)) * step(.1, amount));
    return c * (1. - .22 * amount * step(.5, fract(px.y / (4. * unit))));
}
