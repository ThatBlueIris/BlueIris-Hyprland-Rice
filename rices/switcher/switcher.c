// rice-switcher: the full-screen picker behind `rice pick`.
//
//   rice-switcher --transitions DIR --current NAME --apply CMD RICE...
//
// Each RICE is one argument with tab-separated fields:
//   name, title, font, accent, accent2, ink, focus, transition, preview.png, wallpaper.png
// Choosing one runs `CMD apply NAME TRANSITION` while a transition covers the screen.
// SIGUSR1 closes the picker. Exit status 3 means it could not start.
#define _GNU_SOURCE
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES3/gl3.h>
#include <dirent.h>
#include <math.h>
#include <pango/pangocairo.h>
#include <poll.h>
#include <pthread.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/signalfd.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#include <wayland-client.h>
#include <wayland-egl.h>
#include "cursor-shape-v1.h"
#include "wlr-layer-shell-unstable-v1.h"

#define SLANT  0.22f  // sideways shift per pixel of height
#define WIDE   2.7f   // width of the chosen panel compared to the others
#define SPRING 13.0f  // how fast panels resize
#define SETTLE 0.45   // the bar and windows need this long after `rice` returns
enum { MAX_RICES = 9, MAX_TRANS = 32, MAX_OUTPUTS = 8 };
enum { NAME, TITLE, FONT, ACCENT, ACCENT2, INK, FOCUS, TRANS, SHOT, WALL, FIELDS };

typedef struct { GLuint id; int w, h; float mid; } Tex;
typedef struct { const char *path; cairo_surface_t *img; pthread_t thread; Tex tex; } Pic;
typedef struct {
    char *f[FIELDS];
    Pic shot, wall;
    Tex title, num, note, tlabel;
    int trans, tlabel_for;
    float accent[3], accent2[3], ink[3], focus;
    float weight, speed;          // spring
    float left, right;            // current edges, measured across the slant
} Rice;
typedef struct { char *id, *path, title[48]; float seconds; GLuint prog; bool built; } Trans;
typedef struct {
    struct wl_surface *wl;
    struct zwlr_layer_surface_v1 *layer;
    struct wl_egl_window *win;
    EGLSurface egl;
    struct wl_output *out;
    int w, h, scale;
    bool ready, waiting;
} View;

static Rice rices[MAX_RICES];
static Trans trans[MAX_TRANS];
static View views[MAX_OUTPUTS];           // views[0] is the picker, the rest only cover other monitors
static struct wl_output *outputs[MAX_OUTPUTS];
static int nrices, ntrans, nviews, noutputs, sel, current = -1;
static const char *apply_cmd;
static enum { PICK, CLOSING, APPLY, HOLD, LAND, DONE } state;
// Animations run on their own clock. It never jumps, so a stutter while the desktop reloads pauses them instead of skipping ahead.
static double anim, t_open, t_state, t_demo = -10;
static double t_last, t_applied, t_child;   // real time
static int demo_from;
static float at[2], chosen[2];
static bool dirty = true;

static struct wl_display *dpy;
static struct wl_compositor *compositor;
static struct zwlr_layer_shell_v1 *shell;
static struct wl_seat *seat;
static struct wp_cursor_shape_manager_v1 *shapes;
static EGLDisplay edpy;
static EGLConfig econf;
static EGLContext ectx;
static GLuint p_panel, p_tag, p_copy, fbo, fb_from, fb_demo;
static int fb_w, fb_h;

static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec * 1e-9; }
static float clampf(float x, float a, float b) { return x < a ? a : x > b ? b : x; }
static float mix(float a, float b, float t) { return a + (b - a) * t; }
static float ease_out(float x) { x = 1 - clampf(x, 0, 1); return 1 - x * x * x * x; }
static float ease_in(float x) { x = clampf(x, 0, 1); return x * x * x; }
static float smooth(float x) { x = clampf(x, 0, 1); return x * x * (3 - 2 * x); }
static void fail(const char *why) { fprintf(stderr, "rice-switcher: %s\n", why); exit(3); }

/* ---- shaders ---- */

// Everything is drawn in pixels with y pointing down. "flip" keeps textures we render to the same way up as images.
static const char *VERT =
    "#version 300 es\n"
    "in vec2 v; uniform vec2 size; uniform vec4 box; uniform float flip; out vec2 px;\n"
    "void main() { px = box.xy + v * box.zw; vec2 n = px / size * 2. - 1.; gl_Position = vec4(n.x, -n.y * flip, 0, 1); }";
static const char *HEAD =
    "#version 300 es\n"
    "precision highp float; in vec2 px; out vec4 o; uniform vec2 size; uniform float slant;\n"
    "float along(vec2 q) { return q.x + (q.y - size.y * .5) * slant; }\n";
static const char *PANEL =
    "uniform sampler2D wall, shot; uniform vec4 fit_wall, fit_shot; uniform vec2 edge; uniform vec3 accent, ink;\n"
    "uniform float slide, shift, lit, alive, unit;\n"
    "void main() {\n"
    "  vec2 q = vec2(px.x + slide * slant, px.y - slide);\n"
    "  if (q.y < 0. || q.y > size.y) discard;\n"
    "  float u = along(px), k = inversesqrt(1. + slant * slant);\n"
    "  float d = min(u - edge.x, edge.y - u) * k, a = clamp(d + 1., 0., 1.);\n"
    "  vec2 uv = vec2(q.x - shift, q.y) / size;\n"
    "  vec3 c = mix(texture(wall, uv * fit_wall.xy + fit_wall.zw).rgb, texture(shot, uv * fit_shot.xy + fit_shot.zw).rgb, alive);\n"
    "  c = mix(vec3(dot(c, vec3(.3, .59, .11))), c, mix(.6, 1., lit)) * mix(.4, 1., lit);\n"
    "  float gap = 3. * unit, rim = gap + 4. * unit;\n"
    "  c = mix(mix(c, accent, lit), c, clamp(d - rim + .5, 0., 1.));\n"
    "  c = mix(ink * .5, c, clamp(d - gap + .5, 0., 1.));\n"
    "  o = vec4(c, 1.) * a;\n"
    "}";
static const char *TAG =
    "uniform sampler2D glyphs; uniform vec4 span, text; uniform vec2 clip; uniform vec3 c1, c2, ct; uniform float slide, alpha;\n"
    "void main() {\n"
    "  float y = px.y - slide, u = along(px), k = inversesqrt(1. + slant * slant);\n"
    "  float a = clamp(min(u - span.x, span.y - u) * k + .5, 0., 1.) * clamp(min(u - clip.x, clip.y - u) * k + .5, 0., 1.);\n"
    "  a *= clamp(min(y - span.z, span.w - y) + .5, 0., 1.) * alpha;\n"
    "  vec3 c = mix(c1, c2, clamp((u - span.x) / (span.y - span.x), 0., 1.));\n"
    "  vec2 t = (vec2(u, y) - text.xy) / text.zw;\n"
    "  if (t.x > 0. && t.x < 1. && t.y > 0. && t.y < 1.) c = mix(c, ct, texture(glyphs, t).r);\n"
    "  o = vec4(c, 1.) * a;\n"
    "}";
static const char *COPY =
    "uniform sampler2D wall; uniform vec4 fit_wall; uniform float alpha;\n"
    "void main() { o = vec4(texture(wall, px / size * fit_wall.xy + fit_wall.zw).rgb, 1.) * alpha; }";
// What a transition file can use. It defines go(px), the colour at that pixel.
static const char *TRANSITION =
    "uniform sampler2D ta, tb; uniform vec4 fit_a, fit_b;\n"
    "uniform float p;       // progress, 0 to 1\n"
    "uniform vec2 at;       // centre of the chosen panel\n"
    "uniform vec2 panel;    // its left and right edge, compare with along(px)\n"
    "uniform vec3 accent;   // its accent colour\n"
    "#define unit (size.y / 1080.)\n"
    "const float TAU = 6.2831853;\n"
    "vec3 A(vec2 q) { return texture(ta, q / size * fit_a.xy + fit_a.zw).rgb; }                       // old picture\n"
    "vec3 B(vec2 q) { return texture(tb, q / size * fit_b.xy + fit_b.zw).rgb; }                       // new picture\n"
    "vec3 A(vec2 q, float blur) { return textureLod(ta, q / size * fit_a.xy + fit_a.zw, blur).rgb; }  // blurred\n"
    "vec3 B(vec2 q, float blur) { return textureLod(tb, q / size * fit_b.xy + fit_b.zw, blur).rgb; }\n"
    "float hash(vec2 q) { return fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453); }\n"
    "#line 1\n";
static const char *FADE = "vec3 go(vec2 px) { return mix(A(px), B(px), smoothstep(0., 1., p)); }";

static GLuint program(const char *name, const char *lib, const char *body, const char *tail) {
    GLuint prog = glCreateProgram(), sh[2] = {glCreateShader(GL_VERTEX_SHADER), glCreateShader(GL_FRAGMENT_SHADER)};
    const char *frag[] = {HEAD, lib, body, tail};
    glShaderSource(sh[0], 1, &VERT, NULL);
    glShaderSource(sh[1], 4, frag, NULL);
    for (int i = 0; i < 2; i++) { glCompileShader(sh[i]); glAttachShader(prog, sh[i]); }
    glBindAttribLocation(prog, 0, "v");
    glLinkProgram(prog);
    GLint ok;
    glGetProgramiv(prog, GL_LINK_STATUS, &ok);
    if (!ok) {
        char log[2048] = "";
        glGetShaderInfoLog(sh[1], sizeof log, NULL, log);
        fprintf(stderr, "rice-switcher: %s does not compile:\n%s\n", name, log);
        glDeleteProgram(prog);
        return 0;
    }
    return prog;
}
static GLint loc(GLuint p, const char *n) { return glGetUniformLocation(p, n); }
static void u1(GLuint p, const char *n, float a) { glUniform1f(loc(p, n), a); }
static void u2(GLuint p, const char *n, float a, float b) { glUniform2f(loc(p, n), a, b); }
static void u3(GLuint p, const char *n, const float *c) { glUniform3fv(loc(p, n), 1, c); }
static void u4(GLuint p, const char *n, float a, float b, float c, float d) { glUniform4f(loc(p, n), a, b, c, d); }
static void bind_tex(GLuint p, const char *n, int unit, GLuint id) {
    glActiveTexture(GL_TEXTURE0 + unit); glBindTexture(GL_TEXTURE_2D, id); glUniform1i(loc(p, n), unit);
}
// Same crop as hyprpaper's "cover"
static void fit(GLuint p, const char *n, const Tex *t, int w, int h) {
    float sx = 1, sy = 1, r = ((float)t->w / t->h) / ((float)w / h);
    if (r > 1) sx = 1 / r; else sy = r;
    u4(p, n, sx, sy, (1 - sx) / 2, (1 - sy) / 2);
}
static void quad(GLuint p, int w, int h, float flip, float x, float y, float bw, float bh) {
    u2(p, "size", w, h); u1(p, "slant", SLANT); u1(p, "flip", flip); u4(p, "box", x, y, bw, bh);
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);
}

/* ---- pictures and text ---- */

static void *decode(void *arg) { Pic *p = arg; p->img = cairo_image_surface_create_from_png(p->path); return NULL; }
static void params(bool mips) {
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, mips ? GL_LINEAR_MIPMAP_LINEAR : GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
}
static void upload(Pic *p, const float *plain) {
    pthread_join(p->thread, NULL);
    glGenTextures(1, &p->tex.id);
    glBindTexture(GL_TEXTURE_2D, p->tex.id);
    if (cairo_surface_status(p->img) == CAIRO_STATUS_SUCCESS) {
        p->tex.w = cairo_image_surface_get_width(p->img); p->tex.h = cairo_image_surface_get_height(p->img);
        glPixelStorei(GL_UNPACK_ROW_LENGTH, cairo_image_surface_get_stride(p->img) / 4);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, p->tex.w, p->tex.h, 0, GL_RGBA, GL_UNSIGNED_BYTE, cairo_image_surface_get_data(p->img));
        glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_SWIZZLE_R, GL_BLUE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_SWIZZLE_B, GL_RED);
    } else {
        fprintf(stderr, "rice-switcher: cannot read %s\n", p->path);
        unsigned char c[4] = {plain[0] * 255, plain[1] * 255, plain[2] * 255, 255};
        p->tex.w = 16; p->tex.h = 9;
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 1, 1, 0, GL_RGBA, GL_UNSIGNED_BYTE, c);
    }
    params(true);
    glGenerateMipmap(GL_TEXTURE_2D);
    cairo_surface_destroy(p->img);
}
static Tex text(const char *font, float px, const char *str) {
    cairo_surface_t *s = cairo_image_surface_create(CAIRO_FORMAT_A8, 1, 1);
    cairo_t *c = cairo_create(s);
    PangoLayout *l = pango_cairo_create_layout(c);
    PangoFontDescription *d = pango_font_description_from_string(font);
    PangoRectangle ink, box;
    pango_font_description_set_absolute_size(d, px * PANGO_SCALE);
    pango_layout_set_font_description(l, d);
    // Latin text is centred on its capitals so descenders do not push it up; kanji on its own shape
    pango_layout_set_text(l, (unsigned char)str[0] < 0xe4 ? "H" : str, -1);
    pango_layout_get_pixel_extents(l, &ink, NULL);
    pango_layout_set_text(l, str, -1);
    pango_layout_get_pixel_extents(l, NULL, &box);
    Tex t = {.w = box.width + 2, .h = box.height + 2, .mid = ink.y + ink.height / 2.f};
    cairo_destroy(c); cairo_surface_destroy(s);
    s = cairo_image_surface_create(CAIRO_FORMAT_A8, t.w, t.h);
    c = cairo_create(s);
    pango_cairo_show_layout(c, l);
    cairo_surface_flush(s);
    glGenTextures(1, &t.id);
    glBindTexture(GL_TEXTURE_2D, t.id);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glPixelStorei(GL_UNPACK_ROW_LENGTH, cairo_image_surface_get_stride(s));
    glTexImage2D(GL_TEXTURE_2D, 0, GL_R8, t.w, t.h, 0, GL_RED, GL_UNSIGNED_BYTE, cairo_image_surface_get_data(s));
    glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
    params(true);
    glGenerateMipmap(GL_TEXTURE_2D);
    pango_font_description_free(d); g_object_unref(l); cairo_destroy(c); cairo_surface_destroy(s);
    return t;
}
static void color(const char *hex, float *c) {
    unsigned v = strtoul(hex + (*hex == '#'), NULL, 16);
    for (int i = 0; i < 3; i++) c[i] = (v >> (16 - 8 * i) & 255) / 255.f;
}

/* ---- transitions ---- */

static int by_id(const void *a, const void *b) { return strcmp(((const Trans *)a)->id, ((const Trans *)b)->id); }
static char *slurp(const char *path) {
    FILE *f = fopen(path, "r"); char *s = NULL; size_t n = 0;
    if (!f) return NULL;
    if (getdelim(&s, &n, 0, f) < 0) { free(s); s = NULL; }
    fclose(f);
    return s;
}
static void find_transitions(const char *dir) {
    DIR *d = opendir(dir);
    for (struct dirent *e; d && (e = readdir(d)) && ntrans < MAX_TRANS;) {
        char *dot = strrchr(e->d_name, '.');
        if (e->d_name[0] == '.' || !dot || strcmp(dot, ".glsl")) continue;
        Trans *t = &trans[ntrans];
        if (asprintf(&t->path, "%s/%s", dir, e->d_name) < 0) continue;
        t->id = strndup(e->d_name, dot - e->d_name);
        char *src = slurp(t->path), *m;
        if (!src) continue;
        t->seconds = 1.1f;
        snprintf(t->title, sizeof t->title, "%s", t->id);
        if ((m = strstr(src, "// title: "))) sscanf(m, "// title: %47[^\n]", t->title);
        if ((m = strstr(src, "// seconds: "))) sscanf(m, "// seconds: %f", &t->seconds);
        free(src);
        ntrans++;
    }
    if (d) closedir(d);
    qsort(trans, ntrans, sizeof *trans, by_id);
    if (!ntrans) trans[ntrans++] = (Trans){.id = "fade", .title = "Fade", .seconds = .6f};
}
static GLuint transition(int i) {
    Trans *t = &trans[i];
    if (!t->built) {
        char *src = t->path ? slurp(t->path) : NULL;
        const char *tail = "\nvoid main() { o = vec4(go(px), 1.); }";
        if (src) t->prog = program(t->path, TRANSITION, src, tail);
        if (!t->prog) t->prog = program("fade", TRANSITION, FADE, tail);
        t->built = true;
        free(src);
    }
    return t->prog;
}
static void run_transition(int i, float p, const Rice *to, const Tex *a, const Tex *b, int w, int h, float flip) {
    GLuint g = transition(i);
    glUseProgram(g);
    bind_tex(g, "ta", 0, a->id); fit(g, "fit_a", a, w, h);
    bind_tex(g, "tb", 1, b->id); fit(g, "fit_b", b, w, h);
    u1(g, "p", clampf(p, 0, 1)); u3(g, "accent", to->accent);
    u2(g, "at", at[0], at[1]); u2(g, "panel", chosen[0], chosen[1]);
    quad(g, w, h, flip, 0, 0, w, h);
}

/* ---- the picker ---- */

static GLuint target(int w, int h, bool mips) {
    GLuint id;
    glGenTextures(1, &id);
    glBindTexture(GL_TEXTURE_2D, id);
    glTexStorage2D(GL_TEXTURE_2D, mips ? 1 + (int)log2f(w > h ? w : h) : 1, GL_RGBA8, w, h);
    params(mips);
    return id;
}
static void layout(int w, int h) {
    float reach = h * SLANT / 2, sum = 0, x = -reach - 2;
    for (int i = 0; i < nrices; i++) sum += rices[i].weight;
    for (int i = 0; i < nrices; i++) {
        rices[i].left = x;
        rices[i].right = x += (w + 2 * reach + 4) * rices[i].weight / sum;
    }
}
static void tag(int w, int h, float flip, float slide, const float clip[2], float left, float width, float top, float height,
                const float *c1, const float *c2, const float *ct, const Tex *t, float tx, float scale, float alpha) {
    float bottom = top + height, ty = top + height / 2 - t->mid * scale;
    glUseProgram(p_tag);
    bind_tex(p_tag, "glyphs", 0, t->id);
    u4(p_tag, "span", left, left + width, top, bottom); u2(p_tag, "clip", clip[0], clip[1]);
    u4(p_tag, "text", tx, ty, t->w * scale, t->h * scale);
    u3(p_tag, "c1", c1); u3(p_tag, "c2", c2); u3(p_tag, "ct", ct); u1(p_tag, "slide", slide); u1(p_tag, "alpha", alpha);
    float x0 = left - (bottom + slide - h / 2.f) * SLANT - 2, x1 = left + width - (top + slide - h / 2.f) * SLANT + 2;
    quad(p_tag, w, h, flip, x0, top + slide - 2, x1 - x0, height + 4);
}
static void draw_picker(int w, int h, float flip, double t) {
    float unit = h / 1080.f;
    bool demo = t - t_demo < trans[rices[sel].trans].seconds;
    if (demo) {
        GLint back;
        glGetIntegerv(GL_FRAMEBUFFER_BINDING, &back);
        glBindFramebuffer(GL_FRAMEBUFFER, fbo);
        glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, fb_demo, 0);
        glDisable(GL_BLEND);
        at[0] = w / 2.f; at[1] = h / 2.f; chosen[0] = w * .35f; chosen[1] = w * .65f;
        run_transition(rices[sel].trans, (t - t_demo) / trans[rices[sel].trans].seconds, &rices[sel],
                       &rices[demo_from].shot.tex, &rices[sel].shot.tex, w, h, -1);
        glBindFramebuffer(GL_FRAMEBUFFER, back);
        glEnable(GL_BLEND);
    }
    layout(w, h);
    float slide[MAX_RICES];
    for (int i = 0; i < nrices; i++) {
        Rice *r = &rices[i];
        float in = ease_out((t - t_open - i * .06) / .55), out = state == CLOSING ? ease_in((t - t_state - i * .03) / .3) : 0;
        slide[i] = (i % 2 ? 1 : -1) * (h + 8) * (1 - in + out);
        float lit = clampf((r->weight - 1) / (WIDE - 1), 0, 1), reach = h * SLANT / 2;
        float l = fmaxf(r->left, 0), rt = fminf(r->right, w);
        float shift = (l + rt) / 2 - mix(r->focus, .5f, lit) * w;
        shift = clampf(shift, fminf(w, r->right + reach) - w, fmaxf(0, r->left - reach));
        glUseProgram(p_panel);
        Tex shot = demo && i == sel ? (Tex){.id = fb_demo, .w = w, .h = h} : r->shot.tex;
        bind_tex(p_panel, "wall", 0, r->wall.tex.id); fit(p_panel, "fit_wall", &r->wall.tex, w, h);
        bind_tex(p_panel, "shot", 1, shot.id); fit(p_panel, "fit_shot", &shot, w, h);
        u2(p_panel, "edge", r->left, r->right); u3(p_panel, "accent", r->accent); u3(p_panel, "ink", r->ink);
        u1(p_panel, "slide", slide[i]); u1(p_panel, "shift", shift); u1(p_panel, "lit", lit);
        u1(p_panel, "alive", smooth((lit - .45f) / .5f)); u1(p_panel, "unit", unit);
        quad(p_panel, w, h, flip, 0, 0, w, h);
    }
    for (int i = 0; i < nrices; i++) {
        Rice *r = &rices[i];
        float lit = clampf((r->weight - 1) / (WIDE - 1), 0, 1), size = mix(.46f, 1, lit);
        float mid = h * .8f, clip[2] = {r->left + 3 * unit, r->right - 3 * unit};
        float left = fmaxf(clip[0], (mid - h / 2.f) * SLANT), room = clip[1] - left;
        float th = 104 * unit * size, pad = 30 * unit * size, tw = r->title.w * size + 2 * pad;
        if (th + tw > room - 12 * unit) { float k = fmaxf(.3f, (room - 12 * unit) / (th + tw)); size *= k; th *= k; pad *= k; tw *= k; }
        float top = mid - th / 2, c1[3], c2[3], ct[3];
        for (int k = 0; k < 3; k++) {
            c1[k] = mix(r->ink[k], r->accent[k], lit); c2[k] = mix(r->ink[k], r->accent2[k], lit); ct[k] = mix(r->accent[k], r->ink[k], lit);
        }
        tag(w, h, flip, slide[i], clip, left, th, top, th, r->ink, r->ink, r->accent, &r->num, left + (th - r->num.w * size) / 2, size, 1);
        tag(w, h, flip, slide[i], clip, left + th, tw, top, th, c1, c2, ct, &r->title, left + th + pad, size, 1);
        if (i == current) {
            float nh = mix(30, 42, lit) * unit, ns = nh / (42 * unit);
            tag(w, h, flip, slide[i], clip, left + th, r->note.w * ns + 32 * unit * ns, top - nh, nh, r->ink, r->ink, r->accent,
                &r->note, left + th + 16 * unit * ns, ns, 1);
        }
        float show = smooth((lit - .55f) / .4f);
        if (show > 0) {
            if (r->tlabel_for != r->trans) {
                char s[64];
                if (r->tlabel.id) glDeleteTextures(1, &r->tlabel.id);
                snprintf(s, sizeof s, "↑↓ %s", trans[r->trans].title);
                r->tlabel = text(r->f[FONT], 22 * unit, s);
                r->tlabel_for = r->trans;
            }
            tag(w, h, flip, slide[i], clip, left + th, r->tlabel.w + 40 * unit, top + th, 46 * unit * show, r->ink, r->ink, r->accent,
                &r->tlabel, left + th + 20 * unit, 1, 1);
        }
    }
}

/* ---- windows ---- */

static void frame_done(void *data, struct wl_callback *cb, uint32_t t) { wl_callback_destroy(cb); ((View *)data)->waiting = false; }
static const struct wl_callback_listener frame_listener = {frame_done};

static void draw(View *v, double t) {
    int w = v->w * v->scale, h = v->h * v->scale;
    eglMakeCurrent(edpy, v->egl, v->egl, ectx);
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    glViewport(0, 0, w, h);
    glClearColor(0, 0, 0, 0);
    glClear(GL_COLOR_BUFFER_BIT);
    Rice *r = &rices[sel];
    float p = (t - t_state) / trans[r->trans].seconds;
    if (state == PICK || state == CLOSING) {
        if (v == views) draw_picker(w, h, 1, t);
    } else if (state == APPLY && v == views) {
        Tex from = {.id = fb_from, .w = fb_w, .h = fb_h};
        run_transition(r->trans, p, r, &from, &r->wall.tex, w, h, 1);
    } else {
        float a = state == APPLY ? smooth((t - t_state) / .3) : state == LAND ? 1 - smooth((t - t_state) / .35) : 1;
        glUseProgram(p_copy);
        bind_tex(p_copy, "wall", 0, r->wall.tex.id); fit(p_copy, "fit_wall", &r->wall.tex, w, h);
        u1(p_copy, "alpha", a);
        quad(p_copy, w, h, 1, 0, 0, w, h);
    }
    struct wl_callback *cb = wl_surface_frame(v->wl);
    wl_callback_add_listener(cb, &frame_listener, v);
    v->waiting = true;
    eglSwapBuffers(edpy, v->egl);
}
static void configure(void *data, struct zwlr_layer_surface_v1 *l, uint32_t serial, uint32_t w, uint32_t h) {
    View *v = data;
    zwlr_layer_surface_v1_ack_configure(l, serial);
    v->w = w; v->h = h;
    if (!v->win) {
        v->win = wl_egl_window_create(v->wl, w * v->scale, h * v->scale);
        v->egl = eglCreatePlatformWindowSurface(edpy, econf, v->win, NULL);
    } else wl_egl_window_resize(v->win, w * v->scale, h * v->scale, 0, 0);
    v->ready = v->egl != EGL_NO_SURFACE;
    dirty = true;
}
static void closed(void *data, struct zwlr_layer_surface_v1 *l) { if (data == views) state = DONE; else ((View *)data)->ready = false; }
static const struct zwlr_layer_surface_v1_listener layer_listener = {configure, closed};

static void entered(void *data, struct wl_surface *s, struct wl_output *o) { ((View *)data)->out = o; }
static void left_output(void *data, struct wl_surface *s, struct wl_output *o) {}
static void set_scale(void *data, struct wl_surface *s, int32_t scale) {
    View *v = data;
    // the picker's text and buffers are made once, for the first size
    if (scale == v->scale || (v == views && fbo)) return;
    v->scale = scale;
    wl_surface_set_buffer_scale(s, scale);
    if (v->win) wl_egl_window_resize(v->win, v->w * scale, v->h * scale, 0, 0);
}
static void set_transform(void *data, struct wl_surface *s, uint32_t t) {}
static const struct wl_surface_listener surface_listener = {entered, left_output, set_scale, set_transform};

static void open_view(struct wl_output *out) {
    View *v = &views[nviews++];
    *v = (View){.scale = 1, .out = out, .egl = EGL_NO_SURFACE};
    v->wl = wl_compositor_create_surface(compositor);
    wl_surface_add_listener(v->wl, &surface_listener, v);
    v->layer = zwlr_layer_shell_v1_get_layer_surface(shell, v->wl, out, ZWLR_LAYER_SHELL_V1_LAYER_OVERLAY, "rice-switcher");
    zwlr_layer_surface_v1_set_anchor(v->layer, 15);
    zwlr_layer_surface_v1_set_exclusive_zone(v->layer, -1);
    zwlr_layer_surface_v1_set_keyboard_interactivity(v->layer, v == views);
    zwlr_layer_surface_v1_add_listener(v->layer, &layer_listener, v);
    wl_surface_commit(v->wl);
}

/* ---- actions ---- */

static void go_to(int next) { t_state = anim; state = next; dirty = true; }
static void close_picker(void) { if (state == PICK) go_to(CLOSING); }
static void choose(int i) { if (state == PICK && i >= 0 && i < nrices && i != sel) { sel = i; t_demo = -10; dirty = true; } }
static void change_transition(int step) {
    if (state != PICK) return;
    Rice *r = &rices[sel];
    r->trans = (r->trans + step + ntrans) % ntrans;
    // show it once inside the panel, coming from another rice so there is something to see
    demo_from = sel != current && current >= 0 ? current : (sel + 1) % nrices;
    t_demo = anim;
    dirty = true;
}
static void apply(void) {
    if (state != PICK) return;
    Rice *r = &rices[sel];
    View *v = views;
    int w = v->w * v->scale, h = v->h * v->scale;
    eglMakeCurrent(edpy, v->egl, v->egl, ectx);
    glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, fb_from, 0);
    glViewport(0, 0, w, h);
    glClear(GL_COLOR_BUFFER_BIT);
    t_demo = -10;
    draw_picker(w, h, -1, anim);
    glBindTexture(GL_TEXTURE_2D, fb_from);
    glGenerateMipmap(GL_TEXTURE_2D);
    chosen[0] = r->left; chosen[1] = r->right;
    at[0] = (fmaxf(r->left, 0) + fminf(r->right, w)) / 2; at[1] = h / 2.f;
    transition(r->trans);

    pid_t pid = fork();
    if (pid == 0) {
        sigset_t none;
        sigemptyset(&none);
        sigprocmask(SIG_SETMASK, &none, NULL);
        execlp(apply_cmd, apply_cmd, "apply", r->f[NAME], trans[r->trans].id, NULL);
        _exit(127);
    }
    for (int i = 0; i < noutputs && nviews < MAX_OUTPUTS; i++) if (outputs[i] != v->out) open_view(outputs[i]);
    t_applied = now();
    go_to(APPLY);
}
static void tick(double t) {
    float dt = clampf(t - t_last, 0, .034f);
    t_last = t;
    anim += dt;
    for (int i = 0; i < nrices; i++) {   // critically damped spring
        Rice *r = &rices[i];
        float goal = i == sel ? WIDE : 1, f = 1 + 2 * dt * SPRING, o = SPRING * SPRING, d = 1 / (f + dt * dt * o);
        float x = (f * r->weight + dt * r->speed + dt * dt * o * goal) * d;
        r->speed = (r->speed + dt * o * (goal - r->weight)) * d;
        r->weight = x;
        if (fabsf(goal - x) > .002f || fabsf(r->speed) > .01f) dirty = true; else { r->weight = goal; r->speed = 0; }
    }
    double s = anim - t_state;
    float seconds = trans[rices[sel].trans].seconds;
    if (state == CLOSING && s > .3 + .03 * nrices) go_to(DONE);
    else if (state == APPLY && s > seconds) go_to(HOLD);
    else if (state == HOLD && ((t_child && t - t_child > SETTLE) || t - t_applied > 6)) {
        zwlr_layer_surface_v1_set_keyboard_interactivity(views[0].layer, 0);
        go_to(LAND);
    } else if (state == LAND && s > .35) go_to(DONE);
    if (state != PICK || anim - t_open < .6 + .06 * nrices || anim - t_demo < seconds + .1) dirty = true;
}

/* ---- input ---- */

static void key(void *d, struct wl_keyboard *k, uint32_t serial, uint32_t time, uint32_t code, uint32_t pressed) {
    if (!pressed) return;
    switch (code) {
    case 105: case 35: choose(sel - 1); break;                             // left, h
    case 106: case 38: choose(sel + 1); break;                             // right, l
    case 15: choose((sel + 1) % nrices); break;                            // tab
    case 103: case 37: change_transition(-1); break;                       // up, k
    case 108: case 36: change_transition(1); break;                        // down, j
    case 28: case 96: case 57: apply(); break;                             // enter, keypad enter, space
    case 1: case 16: close_picker(); break;                                // escape, q
    default: if (code >= 2 && code <= 10) choose(code - 2);                // 1 to 9
    }
}
static void keymap(void *d, struct wl_keyboard *k, uint32_t f, int32_t fd, uint32_t size) { close(fd); }
static void kb_enter(void *d, struct wl_keyboard *k, uint32_t s, struct wl_surface *w, struct wl_array *a) {}
static void kb_leave(void *d, struct wl_keyboard *k, uint32_t s, struct wl_surface *w) {}
static void kb_mods(void *d, struct wl_keyboard *k, uint32_t s, uint32_t a, uint32_t b, uint32_t c, uint32_t e) {}
static void kb_repeat(void *d, struct wl_keyboard *k, int32_t rate, int32_t delay) {}
static const struct wl_keyboard_listener kb_listener = {keymap, kb_enter, kb_leave, key, kb_mods, kb_repeat};

static float mx, my, wheel;
static int under_pointer(void) {
    float u = mx + (my - views[0].h / 2.f) * SLANT;
    for (int i = 0; i < nrices; i++) if (u * views[0].scale < rices[i].right) return i;
    return nrices - 1;
}
static void pt_enter(void *d, struct wl_pointer *p, uint32_t serial, struct wl_surface *s, wl_fixed_t x, wl_fixed_t y) {
    mx = wl_fixed_to_double(x); my = wl_fixed_to_double(y);
    if (!shapes) return;
    struct wp_cursor_shape_device_v1 *c = wp_cursor_shape_manager_v1_get_pointer(shapes, p);
    wp_cursor_shape_device_v1_set_shape(c, serial, WP_CURSOR_SHAPE_DEVICE_V1_SHAPE_POINTER);
    wp_cursor_shape_device_v1_destroy(c);
}
static void pt_leave(void *d, struct wl_pointer *p, uint32_t s, struct wl_surface *w) {}
static void pt_motion(void *d, struct wl_pointer *p, uint32_t t, wl_fixed_t x, wl_fixed_t y) {
    mx = wl_fixed_to_double(x); my = wl_fixed_to_double(y);
    if (anim - t_open > .5) choose(under_pointer());
}
static void pt_button(void *d, struct wl_pointer *p, uint32_t s, uint32_t t, uint32_t b, uint32_t down) {
    if (!down || anim - t_open < .3) return;
    if (b == 0x110) { choose(under_pointer()); apply(); } else close_picker();
}
static void pt_axis(void *d, struct wl_pointer *p, uint32_t t, uint32_t axis, wl_fixed_t v) {
    wheel += wl_fixed_to_double(v);
    if (fabsf(wheel) < 14) return;
    choose(sel + (wheel > 0 ? 1 : -1));
    wheel = 0;
}
static void pt_frame(void *d, struct wl_pointer *p) {}
static void pt_source(void *d, struct wl_pointer *p, uint32_t s) {}
static void pt_stop(void *d, struct wl_pointer *p, uint32_t t, uint32_t a) { wheel = 0; }
static void pt_discrete(void *d, struct wl_pointer *p, uint32_t a, int32_t v) {}
static const struct wl_pointer_listener pt_listener = {
    .enter = pt_enter, .leave = pt_leave, .motion = pt_motion, .button = pt_button, .axis = pt_axis,
    .frame = pt_frame, .axis_source = pt_source, .axis_stop = pt_stop, .axis_discrete = pt_discrete};

static void global(void *d, struct wl_registry *r, uint32_t id, const char *i, uint32_t ver) {
    if (!strcmp(i, wl_compositor_interface.name)) compositor = wl_registry_bind(r, id, &wl_compositor_interface, ver < 6 ? ver : 6);
    else if (!strcmp(i, zwlr_layer_shell_v1_interface.name)) shell = wl_registry_bind(r, id, &zwlr_layer_shell_v1_interface, 1);
    else if (!strcmp(i, wl_seat_interface.name) && !seat) seat = wl_registry_bind(r, id, &wl_seat_interface, ver < 5 ? ver : 5);
    else if (!strcmp(i, wp_cursor_shape_manager_v1_interface.name)) shapes = wl_registry_bind(r, id, &wp_cursor_shape_manager_v1_interface, 1);
    else if (!strcmp(i, wl_output_interface.name) && noutputs < MAX_OUTPUTS) outputs[noutputs++] = wl_registry_bind(r, id, &wl_output_interface, 1);
}
static void global_gone(void *d, struct wl_registry *r, uint32_t id) {}
static const struct wl_registry_listener reg_listener = {global, global_gone};

/* ---- start ---- */

static void start_gl(void) {
    static const float corners[] = {0, 0, 1, 0, 0, 1, 1, 1};
    static const char *numerals[] = {"一", "二", "三", "四", "五", "六", "七", "八", "九"};
    View *v = views;
    GLuint vbo;
    if (!eglMakeCurrent(edpy, v->egl, v->egl, ectx)) fail("no GL context");
    eglSwapInterval(edpy, 0);
    glGenBuffers(1, &vbo);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof corners, corners, GL_STATIC_DRAW);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, 0);
    glEnable(GL_BLEND);
    glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
    p_panel = program("panel", "", PANEL, ""); p_tag = program("tag", "", TAG, ""); p_copy = program("copy", "", COPY, "");
    if (!p_panel || !p_tag || !p_copy) fail("shaders do not compile");
    fb_w = v->w * v->scale; fb_h = v->h * v->scale;
    float unit = fb_h / 1080.f;
    glGenFramebuffers(1, &fbo);
    fb_from = target(fb_w, fb_h, true); fb_demo = target(fb_w, fb_h, false);
    for (int i = 0; i < nrices; i++) {
        Rice *r = &rices[i];
        r->title = text(r->f[FONT], 66 * unit, r->f[TITLE]);
        r->num = text(r->f[FONT], 56 * unit, numerals[i]);
        if (i == current) r->note = text(r->f[FONT], 22 * unit, "in use");
        r->tlabel_for = -1;
        upload(&r->wall, r->ink); upload(&r->shot, r->ink);
    }
}
static void read_rice(char *arg, const char *cur) {
    Rice *r = &rices[nrices];
    int n = 0;
    for (char *s; n < FIELDS && (s = strsep(&arg, "\t"));) r->f[n++] = s;
    if (n < FIELDS) fail("a rice needs 10 tab-separated fields");
    color(r->f[ACCENT], r->accent); color(r->f[ACCENT2], r->accent2); color(r->f[INK], r->ink);
    r->focus = clampf(strtof(r->f[FOCUS], NULL), 0, 1);
    for (int i = 0; i < ntrans; i++) if (!strcmp(trans[i].id, r->f[TRANS])) r->trans = i;
    if (!strcmp(r->f[NAME], cur)) current = sel = nrices;
    r->weight = 1;
    r->shot.path = r->f[SHOT]; r->wall.path = r->f[WALL];
    pthread_create(&r->shot.thread, NULL, decode, &r->shot);
    pthread_create(&r->wall.thread, NULL, decode, &r->wall);
    nrices++;
}
int main(int argc, char **argv) {
    const char *cur = "", *dir = "";
    int i = 1;
    for (; i + 1 < argc && !strncmp(argv[i], "--", 2); i += 2) {
        if (!strcmp(argv[i], "--current")) cur = argv[i + 1];
        else if (!strcmp(argv[i], "--transitions")) dir = argv[i + 1];
        else if (!strcmp(argv[i], "--apply")) apply_cmd = argv[i + 1];
    }
    if (!apply_cmd || i >= argc) fail("usage: rice-switcher --transitions DIR --current NAME --apply CMD RICE...");
    sigset_t sigs;
    sigemptyset(&sigs); sigaddset(&sigs, SIGUSR1); sigaddset(&sigs, SIGCHLD);
    sigprocmask(SIG_BLOCK, &sigs, NULL);
    int sfd = signalfd(-1, &sigs, SFD_CLOEXEC | SFD_NONBLOCK);
    alarm(10);   // never keep the keyboard if something below hangs

    find_transitions(dir);
    for (; i < argc && nrices < MAX_RICES; i++) read_rice(argv[i], cur);

    if (!(dpy = wl_display_connect(NULL))) fail("no Wayland display");
    wl_registry_add_listener(wl_display_get_registry(dpy), &reg_listener, NULL);
    wl_display_roundtrip(dpy);
    if (!compositor || !shell || !seat) fail("the compositor has no layer-shell");
    EGLint n, attr[] = {EGL_SURFACE_TYPE, EGL_WINDOW_BIT, EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT,
                        EGL_RED_SIZE, 8, EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_ALPHA_SIZE, 8, EGL_NONE};
    EGLint cattr[] = {EGL_CONTEXT_MAJOR_VERSION, 3, EGL_NONE};
    edpy = eglGetPlatformDisplay(EGL_PLATFORM_WAYLAND_KHR, dpy, NULL);
    if (!eglInitialize(edpy, NULL, NULL) || !eglChooseConfig(edpy, attr, &econf, 1, &n) || n < 1) fail("no usable EGL");
    eglBindAPI(EGL_OPENGL_ES_API);
    if (!(ectx = eglCreateContext(edpy, econf, EGL_NO_CONTEXT, cattr))) fail("no OpenGL ES 3");
    open_view(NULL);
    while (!views[0].ready) if (wl_display_dispatch(dpy) < 0) fail("the compositor refused the overlay");
    start_gl();
    wl_keyboard_add_listener(wl_seat_get_keyboard(seat), &kb_listener, NULL);
    wl_pointer_add_listener(wl_seat_get_pointer(seat), &pt_listener, NULL);
    t_last = now();

    int warm = 0;
    while (state != DONE) {
        alarm(10);
        double t = now();
        tick(t);
        if (state == DONE) break;   // the last frame is already empty, do not draw another
        bool drawn = false, busy = dirty;
        if (dirty) {
            bool all = true;
            for (int k = 0; k < nviews; k++) {
                if (!views[k].ready) continue;
                if (views[k].waiting) { all = false; continue; }
                draw(&views[k], anim); drawn = true;
            }
            if (all) dirty = false;
        }
        // compile the transitions while nothing moves, so choosing one never stutters
        if (!busy && state == PICK && warm < ntrans) { transition(warm++); continue; }
        while (wl_display_prepare_read(dpy) != 0) wl_display_dispatch_pending(dpy);
        wl_display_flush(dpy);
        struct pollfd fds[] = {{wl_display_get_fd(dpy), POLLIN, 0}, {sfd, POLLIN, 0}};
        poll(fds, 2, busy || drawn ? 30 : 2000);
        if (fds[0].revents) { if (wl_display_read_events(dpy) < 0) return 1; } else wl_display_cancel_read(dpy);
        if (wl_display_dispatch_pending(dpy) < 0) return 1;
        struct signalfd_siginfo si;
        while (read(sfd, &si, sizeof si) == sizeof si) {
            if (si.ssi_signo == SIGUSR1) close_picker();
            else while (waitpid(-1, NULL, WNOHANG) > 0) t_child = now();
        }
    }
    return 0;
}
