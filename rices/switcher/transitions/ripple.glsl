// title: Ripple
// seconds: 1.3
// A drop falls on the panel you chose and the wave carries the new picture outwards.
vec3 go(vec2 px) {
    vec2 d = px - at;
    float r = length(d), far = length(max(at, size - at));
    float t = 1. - pow(1. - p, 2.2), front = t * (far + 260. * unit), back = front - r;
    float wave = sin(back / (34. * unit)) * exp(-abs(back) / (150. * unit)) * (1. - p);
    vec2 q = px - d / max(r, 1.) * wave * 42. * unit;
    vec3 c = mix(A(q), B(q), smoothstep(-1., 1., back));
    float ring = exp(-abs(back) / (5. * unit)) * (1. - p);
    return c * (1. + .35 * wave) + accent * ring;
}
