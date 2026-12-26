// title: Widen
// seconds: 0.9
// The panel you chose pushes the others off the screen.
vec3 go(vec2 px) {
    float t = p * p * (3. - 2. * p), reach = size.x + size.y * slant;
    float l = mix(panel.x, -reach * .5, t), r = mix(panel.y, reach * 1.5, t), u = along(px);
    vec2 push = vec2(u < l ? panel.x - l : u > r ? panel.y - r : 0., 0.);
    float edge = min(u - l, r - u);
    vec3 c = edge > 0. ? mix(A(px), B(px), smoothstep(.0, .55, p)) : A(px + push);
    return mix(c, accent, clamp(3. * unit - abs(edge) + .5, 0., 1.) * (1. - smoothstep(.8, 1., p)));
}
