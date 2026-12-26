// title: Mosaic
// seconds: 1.0
// The old console trick: pixels grow until the picture is unreadable, then shrink back into the new one.
vec3 go(vec2 px) {
    float up = 1. - abs(p * 2. - 1.), cell = exp2(floor(up * 7.99));  // whole steps: 1, 2, 4 ... 128
    if (cell < 2.) return p < .5 ? A(px) : B(px);
    cell *= max(1., floor(unit + .5));
    vec2 mid = size * .5, id = floor((px - mid) / cell), q = (id + .5) * cell + mid;
    float swap = step(hash(id) * .16 + .42, p);
    return mix(A(q, log2(cell)), B(q, log2(cell)), swap);
}
