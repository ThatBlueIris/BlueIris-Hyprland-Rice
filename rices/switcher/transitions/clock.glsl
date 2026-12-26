// title: Strike twelve
// seconds: 2.2
// Time stops. Hands of light tick three times, heating from the accent to gold, then spin into a disc.
// At twelve the disc falls flat into a horizon, and the new picture opens out of it.
const vec3 GOLD = vec3(1., .74, .36), NIGHT = vec3(.012, .012, .035);
const float LEN = 350., RING = 212.;                                 // minute hand and ring, at 1080p
const float SPIN = .39, STRIKE = .61, OPEN = .675;                   // when each part starts

float seg(vec2 q, vec2 a, vec2 b) { q -= a; b -= a; return length(q - b * clamp(dot(q, b) / dot(b, b), 0., 1.)); }
float arc(vec2 q, vec2 c, float r, float from, float to) {           // degrees, anticlockwise
    q -= c;
    from = radians(from); to = radians(to);
    float off = abs(mod(atan(q.y, q.x) - (from + to) * .5 + TAU * .5, TAU) - TAU * .5);
    if (off < (to - from) * .5) return abs(length(q) - r);
    return min(length(q - r * vec2(cos(from), sin(from))), length(q - r * vec2(cos(to), sin(to))));
}
// Distance to a scrolled hand of length 1 that points along +y, after the ones in Kronii's wallpaper
float hand(vec2 q) {
    q.x = abs(q.x);
    float d = abs(length(q) - .052) - .012;                          // ring at the hub
    float line = seg(q, vec2(0., .07), vec2(0., .16));
    line = min(line, arc(q, vec2(.088, .285), .098, -128., 118.));   // heart
    line = min(line, seg(q, vec2(0., .16), vec2(.028, .208)));
    line = min(line, arc(q, vec2(.062, .325), .044, 60., 290.));     // curl inside it
    line = min(line, arc(q, vec2(.050, .165), .030, 150., 330.));    // thorn below
    line = min(line, arc(q, vec2(.075, .432), .034, 170., 300.));    // thorn above
    line = min(line, seg(q, vec2(.042, .372), vec2(0., .43)));
    d = min(d, line - .008);
    float s = clamp((q.y - .42) / .58, 0., 1.);                      // blade
    float wide = .058 * pow(1. - s, 1.7) * smoothstep(-.02, .07, s) + .001;
    vec2 out_ = vec2((q.x - wide) * .93, max(.42 - q.y, q.y - 1.));   // round corners, so the glow has no creases
    return min(d, length(max(out_, 0.)) + min(max(out_.x, out_.y), 0.));
}
float tick(float t) { return t < 0. ? 0. : 1. - exp(-t * 70.) * cos(t * 110.); }       // jumps, overshoots, settles
float ticks(float t) { return tick(t - .14) + tick(t - .22) + tick(t - .30); }
float run(float t) { t = clamp((t - SPIN) / (STRIKE - SPIN), 0., 1.); return t * t * t; }
float minute(float t) { return ticks(t) * TAU / 12. + run(t) * 2.75 * TAU; }           // three whole turns in all
float hour(float t) { return (run(t) * 13. - 1.) * TAU / 12.; }                        // from eleven to twelve
vec2 turn(vec2 d, float a) { return vec2(d.x * cos(a) + d.y * sin(a), d.x * sin(a) - d.y * cos(a)); }   // x across, y along a hand at angle a

// Height of the opening at x (0 centre, 1 side of the screen). It rolls in from both sides and meets in the middle.
float wave(float x, float o, float w) { float e = mix(1.02, -.78 * w, o); return 640. * smoothstep(e, e + w, x); }
float edge(vec2 d, float side, float o, float w) {                   // distance to its rim, negative inside
    float x = abs(d.x) / side, h = wave(x, o, w), slope = (wave(x + .004, o, w) - h) / (.004 * side);
    return (abs(d.y) - h) / sqrt(1. + slope * slope);
}
vec3 warm(vec3 ice, float t) { vec3 white = vec3(1., .93, .86); return t < .5 ? mix(ice, white, t * 2.) : mix(white, GOLD, t * 2. - 1.); }
float ease(float t) { t = clamp(t, 0., 1.); return mix(t, t * t * (3. - 2. * t), .6); }

vec3 go(vec2 px) {
    vec2 mid = size * .5, d = (px - mid) / unit;
    float side = mid.x / unit, r = length(d);
    float dark = smoothstep(0., .1, p), heat = clamp(ticks(p) / 3., 0., 1.), spin = run(p);
    float fall = clamp((p - STRIKE) / (OPEN - STRIKE), 0., 1.), open = clamp((p - OPEN) / (.985 - OPEN), 0., 1.);
    fall *= fall;
    vec3 ice = mix(accent, vec3(1), .12), hue = warm(ice, heat);

    // The old picture goes dark, lit only by the clock and by the pulse of each tick
    vec3 old = A(px), still = mix(old, vec3(dot(old, vec3(.3, .59, .11))), .7);
    vec3 c = mix(old, NIGHT + still * .07, dark);
    c += still * hue * exp(-r / 300.) * (.25 + .5 * heat + .5 * spin) * dark * (1. - fall);
    for (int i = 0; i < 3; i++) {
        float age = p - .14 - .08 * float(i);
        if (age < 0.) continue;
        float front = r - 1300. * (1. - exp(-age * 9.));
        c += (still * 1.3 + .05) * warm(ice, float(i + 1) / 3.) * exp(-abs(front) / (front > 0. ? 14. : 90.)) * exp(-age * 13.);
    }

    // Dust in the light, near and far, drawn in as the hands speed up
    for (int i = 0; i < 2; i++) {
        float grid = i == 0 ? 74. : 168., big = i == 0 ? .8 : 1.5;
        vec2 q = turn(d, (1.6 * spin * 300. / (r + 300.) + .12 * p) * big + float(i)) * (1. + (.9 * spin + fall) * big), cell = floor(q / grid) + float(i) * 31.;
        vec2 rnd = vec2(hash(cell), hash(cell + 7.3)), f = q - (floor(q / grid) + .5) * grid, round_ = normalize(vec2(-q.y, q.x) + .001);
        float rare = hash(cell + 3.1), rim = smoothstep(.5, .3, max(abs(f.x), abs(f.y)) / grid);
        f -= (rnd - .5) * grid * .5 + 6. * sin(p * 5. + rnd.yx * TAU);
        float across = f.x * round_.y - f.y * round_.x, fleck = exp(-length(vec2(across, dot(f, round_) / (1.4 + 9. * spin))) / (big * (.6 + rnd.x)));
        c += mix(vec3(.75, .85, 1.), hue, .5) * fleck * rim * smoothstep(.72, 1., rare) * dark * (1. - open) * (.35 + exp(-r / 420.)) * 1.5;
    }

    // The clock. It is squashed flat at the strike
    vec2 s = vec2(d.x / (1. + 2.2 * fall), d.y / max(1. - fall, .015));
    float sr = length(s), on = 1. - fall * fall;
    if (sr < LEN * 1.6 && fall < 1.) {
        float grow = smoothstep(.02, .13, p), a = atan(s.x, -s.y);
        if (a < 0.) a += TAU;
        // Ring: draws itself in, then turns gold behind the minute hand
        float ring = abs(sr - RING), drawn = smoothstep(0., .06, grow * 1.06 * TAU - a);
        vec3 metal = mix(ice, GOLD, max(smoothstep(-.03, .03, minute(p) - a), spin));
        c += metal * (exp(-ring / 1.3) + .22 * exp(-ring / 12.)) * drawn * on;
        // Hands: white hot inside, coloured light outside. Blurred along the arc they cover in one frame
        float swept = 0.;
        for (int i = 0; i < 2; i++) {
            float len = i == 0 ? 225. : LEN, at_ = i == 0 ? hour(p) : minute(p);
            float blur = clamp(at_ - (i == 0 ? hour(p - .007) : minute(p - .007)), 0., 1.6) * step(SPIN, p);
            swept = max(swept, smoothstep(.15, .9, blur));
            float keep = (1. - smoothstep(.45, 1.1, blur)) * on * smoothstep(.02, .06, p);
            if (keep <= 0.) continue;
            int n = blur > .02 ? 5 : 1;
            float hot = 0., halo = 0.;
            for (int k = 0; k < n; k++) {
                vec2 l = turn(s, at_ - blur * (float(k) + hash(px) * step(2., float(n))) / float(n)) / len;
                float room = min(.26 * len + 110. - abs(l.x) * len, len * 1.55 - sr);   // to where the glow is cut off
                if (room <= 0.) continue;
                room = smoothstep(0., 70., room);
                float reach = max(l.y - grow * 1.04, -l.y - .3);
                float dist = max(hand(vec2(i == 0 ? l.x * .74 : l.x, l.y)), reach) * len;
                hot += clamp(.5 - dist * unit, 0., 1.) * (.55 + .45 * clamp(-dist / 3., 0., 1.));
                halo += .7 * exp(-max(dist, 0.) / 4.5) + .26 * exp(-max(dist, 0.) / 30.) * room;
                float tip = l.y - grow;                              // a ray carries on from the tip
                halo += exp(-abs(l.x) * len / 1.2) * exp(-max(tip, 0.) * 5.) * step(.95, l.y / max(grow, .01)) * .8;
            }
            c += hue * halo / float(n) * keep;
            c = mix(c, mix(hue, vec3(1), .78), hot / float(n) * keep);
        }
        // A thin second hand of plain light, until the spin swallows it
        vec2 l = turn(s, TAU * .62 + p * 2. + run(p) * 4. * TAU);
        c += hue * exp(-abs(l.x) / 1.1) * smoothstep(-70., -40., l.y) * smoothstep(300. * grow, 240. * grow, l.y) * (1. - swept) * on * grow * .8;
        // The disc the hands blur into: scrolls become bands, and a brighter sweep shows which way it turns
        float lead = mod(minute(p) - a, TAU) / TAU, bands = exp(-pow((sr - LEN * .19) / 9., 2.)) + exp(-pow((sr - LEN * .38) / 12., 2.));
        float disc = .13 + .34 * exp(-sr / 120.) + .15 * bands + .35 * exp(-abs(sr - LEN) / 5.);
        c += hue * swept * on * smoothstep(LEN * 1.05, LEN * .98, sr) * disc * (.55 + 1.1 * exp(-lead * 3.5) * smoothstep(0., .05, lead));
    }

    // The burning centre and the horizon it throws out
    float burn = dark * (1. - open) * (.35 + .65 * heat + .5 * spin);
    c += mix(hue, vec3(1), .6) * exp(-r / (7. + 9. * heat)) * burn * 1.5 + hue * exp(-r / 75.) * burn * .42;
    float far = mix(60. + 260. * heat, side * 1.5, max(spin * .45, fall)), high = 1.1 + 2.2 * fall;
    float beam = exp(-abs(d.y) / high) + .30 * exp(-abs(d.y) / (high * 9.));
    c += mix(hue, vec3(1), .35 * fall) * beam * exp(-pow(abs(d.x) / far, 2.) * 2.) * (.35 * heat + .5 * spin + .5 * fall) * dark * pow(1. - open, 1.5);
    if (open <= 0.) return c;

    // It opens: a deep wave, a bright wave, then the new picture
    float o = ease(open), out1 = edge(d, side, ease(open * 1.45), .95), out2 = edge(d, side, ease(open * 1.2), .85), in_ = edge(d, side, o, .75);
    float left = 1. - open;
    vec3 deep = mix(accent, vec3(dot(accent, vec3(.3, .59, .11))), -.25);
    float low = exp(-abs(d.y) / 190.);
    c = mix(c, NIGHT + deep * (.10 + .22 * low + .28 * exp(out1 / 45.)), clamp(.5 - out1 * unit, 0., 1.) * .8);
    c = mix(c, NIGHT + deep * (.24 + .40 * low + .50 * exp(out2 / 60.)), clamp(.5 - out2 * unit, 0., 1.) * .9);
    vec3 new = B(px - d * unit * .09 * (1. - o) * (1. - o));
    new += (GOLD * .5 * exp(-abs(d.y) / 40.) + accent * .35 * exp(in_ / 60.)) * left * left;
    c = mix(c, new, clamp(.5 - in_ * unit, 0., 1.));
    float shine = min(1., left * 2.5) * min(1., open * 12.);
    c += GOLD * (exp(-abs(in_) / 1.5) + .35 * exp(-abs(in_) / 14.)) * shine;
    c += mix(accent, vec3(1), .3) * (exp(-abs(out1) / 1.) * .45 + exp(-abs(out2) / 1.2) * .6 + .12 * exp(-abs(out2) / 16.)) * shine;
    return c;
}
