#version 440
// Redraws a picture in characters: one per cell, picked by brightness, in the cell's own color
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; vec2 cells; float steps; float lift; };
layout(binding = 1) uniform sampler2D picture;
layout(binding = 2) uniform sampler2D glyphs;
void main() {
    vec2 at = qt_TexCoord0 * cells, id = floor(at), f = at - id;
    vec4 c = vec4(0.);
    for (int y = 0; y < 3; y++) for (int x = 0; x < 3; x++) c += texture(picture, (id + (vec2(x, y) + .5) / 3.) / cells);
    c /= 9.;
    float light = dot(c.rgb, vec3(.3, .59, .11));
    float n = floor(clamp(max(light, c.a * lift) * 1.15, 0., 1.) * (steps - 1.) + .5);
    float ink = texture(glyphs, vec2((n + f.x) / steps, f.y)).a;
    vec3 tone = c.a > .01 ? c.rgb / c.a : vec3(0.);
    tone = mix(tone, vec3(.84), .12);
    tone *= max(1., .55 / max(dot(tone, vec3(.3, .59, .11)), .01));   // dark logos still have to show on the dark ground
    fragColor = vec4(min(tone, 1.) * ink, ink) * qt_Opacity;
}
