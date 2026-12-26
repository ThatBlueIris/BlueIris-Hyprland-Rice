#version 440
// Flares off Sol's rim, in characters. Bass at the equator, treble at the poles, mirrored.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float radius; float span; float reach; mat4 low; mat4 high; vec4 tint; vec2 area; vec2 cell; vec2 centre; float steps; };
layout(binding = 1) uniform sampler2D glyphs;
float bar(int i) { return i < 16 ? low[i % 4][i / 4] : high[i % 4][(i - 16) / 4]; }
void main() {
    vec2 p = qt_TexCoord0 * area, id = floor(p / cell), f = p / cell - id, v = (id + .5) * cell - centre;
    float d = length(v) - radius, t = abs(atan(v.y, v.x)) / span;
    fragColor = vec4(0.);
    if (d < 0. || t > 1.) return;
    float at = t * 31.;
    int i = int(at);
    float loud = 0., sum = 0.;
    for (int k = max(i - 2, 0); k <= min(i + 3, 31); k++) { float w = exp(-.7 * (at - float(k)) * (at - float(k))); loud += bar(k) * w; sum += w; }
    loud = pow(loud / sum, .75);   // neighbours flow together, and quiet parts still show
    float grain = fract(sin(dot(id, vec2(12.9898, 78.233))) * 43758.5453);
    float tall = loud * reach * (.8 + .4 * grain);
    float light = tall > 3. ? 1. - d / tall : 0.;
    if (light <= 0.) return;
    float n = 1. + floor(clamp(light * .95, 0., .999) * (steps - 1.));
    float ink = texture(glyphs, vec2((n + f.x) / steps, f.y)).a;
    fragColor = vec4(tint.rgb, 1.) * ink * tint.a * mix(.55, 1., light) * qt_Opacity;
}
