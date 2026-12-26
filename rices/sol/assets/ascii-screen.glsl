#version 300 es
// Super+A: redraws the whole screen in characters, 6 by 8 pixels each, picked by brightness and kept in their color.
precision highp float;
precision highp int;
in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;
// " .:-=+*#%@" as 5 by 6 dots, one bit per dot
const int GLYPH[10] = int[10](0, 4194304, 4194432, 14336, 459200, 145536, 22493856, 368389098, 866259315, 1008654254);
void main() {
    vec2 size = vec2(textureSize(tex, 0)), px = floor(v_texcoord * size), cell = vec2(6., 8.), id = floor(px / cell);
    vec3 c = vec3(0.);
    for (int y = 0; y < 3; y++) for (int x = 0; x < 3; x++) c += texture(tex, (id * cell + vec2(1. + 2. * float(x), 1.5 + 2.5 * float(y))) / size).rgb;
    c /= 9.;
    float light = dot(c, vec3(.3, .59, .11));
    int n = int(clamp(pow(max(light - .07, 0.), .75) * 1.1, 0., .999) * 10.);   // the ground grey stays empty
    ivec2 dot_at = ivec2(px - id * cell) - ivec2(0, 1);
    float ink = dot_at.x < 5 && dot_at.y >= 0 && dot_at.y < 6 ? float((GLYPH[n] >> (dot_at.y * 5 + dot_at.x)) & 1) : 0.;
    vec3 tone = c * max(1., .62 / max(light, .01));
    fragColor = vec4(mix(vec3(.094), min(tone, 1.), ink), 1.);
}
