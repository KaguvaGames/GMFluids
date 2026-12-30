"""Writes the shaders of GMFluids from the parts below: they share how numbers are packed.   python tools/gen_shaders.py

A number between -1 and 1 is kept in two bytes, 32768 is zero. So everything runs on ordinary surfaces, also where float surfaces can't be drawn to.
The grid is staggered: at texel (i, j) lie the speed across the cell's left side (first two bytes) and across its upper side (the other two)."""
import os
ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "source", "GMFluids_gml", "shaders")
VERTEX = """attribute vec3 in_Position;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
varying vec2 v_at;
void main() { v_at = in_TextureCoord; gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0); }
"""
PACK = """precision highp float;
varying vec2 v_at;
uniform vec4 u_size;        // cells, 1 / cells
#define FAST 400.0
#define HARD 4000.0
float two(vec2 c) { c = floor(c * 255.0 + 0.5); return (c.x * 256.0 + c.y - 32768.0) / 32767.0; }
vec2 bytes(float v)
{
    float n = floor(clamp(v, -1.0, 1.0) * 32767.0 + 32768.5);
    float h = floor(n / 256.0);
    return vec2(h, n - h * 256.0) / 255.0;
}
"""
CELL = "vec2 cell(vec2 p) { return (clamp(p, vec2(0.0), u_size.xy - 1.0) + 0.5) * u_size.zw; }\n"
FACES = """vec2 speed(vec2 p) { vec4 c = texture2D(%s, cell(p)); return vec2(two(c.xy), two(c.zw)); }
// the speed at any place, in cells: each part is mixed from the four sides around it
float along(vec2 p)
{
    p.y -= 0.5;
    vec2 i = floor(p);
    vec2 f = p - i;
    return mix(mix(two(texture2D(%s, cell(i)).xy), two(texture2D(%s, cell(i + vec2(1.0, 0.0))).xy), f.x), mix(two(texture2D(%s, cell(i + vec2(0.0, 1.0))).xy), two(texture2D(%s, cell(i + vec2(1.0, 1.0))).xy), f.x), f.y);
}
float down(vec2 p)
{
    p.x -= 0.5;
    vec2 i = floor(p);
    vec2 f = p - i;
    return mix(mix(two(texture2D(%s, cell(i)).zw), two(texture2D(%s, cell(i + vec2(1.0, 0.0))).zw), f.x), mix(two(texture2D(%s, cell(i + vec2(0.0, 1.0))).zw), two(texture2D(%s, cell(i + vec2(1.0, 1.0))).zw), f.x), f.y);
}
"""
def faces(t): return FACES.replace("%s", t)
NOISE = """float dice(vec2 p)
{
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
"""
S = {}
# what each cell is: from the walls that the game drew. Red: 0 free, 0.5 open to the outside, 1 wall
S["cells"] = PACK + """uniform vec4 u_open;        // left, top, right, bottom: 1 open, 0 a wall
uniform float u_have;
void main()
{
    vec2 p = floor(v_at * u_size.xy);
    float kind = u_have > 0.5 && texture2D(gm_BaseTexture, v_at).a > 0.5 ? 1.0 : 0.0;
    if (p.x < 0.5) kind = u_open.x > 0.5 ? 0.5 : 1.0;
    if (p.x > u_size.x - 1.5) kind = u_open.z > 0.5 ? 0.5 : 1.0;
    if (p.y < 0.5) kind = u_open.y > 0.5 && kind < 0.75 ? 0.5 : 1.0;
    if (p.y > u_size.y - 1.5) kind = u_open.w > 0.5 && kind < 0.75 ? 0.5 : 1.0;
    gl_FragColor = vec4(kind, 0.0, 0.0, 1.0);
}
"""
# the speed carries itself along
S["carry"] = PACK + CELL + faces("gm_BaseTexture") + """uniform vec2 u_step;        // seconds, what is left of the speed
void main()
{
    vec2 i = floor(v_at * u_size.xy);
    float t = u_step.x * FAST;
    vec2 a = i + vec2(0.0, 0.5);
    vec2 b = i + vec2(0.5, 0.0);
    float u = along(a - vec2(two(texture2D(gm_BaseTexture, cell(i)).xy), down(a)) * t);
    float v = down(b - vec2(along(b), two(texture2D(gm_BaseTexture, cell(i)).zw)) * t);
    gl_FragColor = vec4(bytes(u * u_step.y), bytes(v * u_step.y));
}
"""
# how fast it turns, at each cell's upper left corner
S["turn"] = PACK + CELL + faces("gm_BaseTexture").split("// the speed")[0] + """void main()
{
    vec2 i = floor(v_at * u_size.xy);
    vec2 c = speed(i);
    float w = c.y - speed(i - vec2(1.0, 0.0)).y - c.x + speed(i - vec2(0.0, 1.0)).x;
    gl_FragColor = vec4(bytes(w * 0.25), 0.0, 1.0);
}
"""
# what pushes: things of the game, heat that rises, whirls that shall stay
S["force"] = PACK + CELL + faces("gm_BaseTexture").split("// the speed")[0] + """uniform sampler2D u_turn_map;
uniform sampler2D u_colour_map;
uniform sampler2D u_fire_map;
uniform vec4 u_force;       // seconds, how strong whirls are kept, how heat lifts, how heavy colour is
uniform vec4 u_wind;        // everywhere: x, y; how rough fire is, time
uniform vec4 u_put[16];     // place, size, how strong
uniform vec4 u_way[16];     // its speed
uniform float u_puts;
""" + NOISE + """float turn(vec2 p) { return two(texture2D(u_turn_map, cell(p)).xy) * 4.0; }
void main()
{
    vec2 i = floor(v_at * u_size.xy);
    vec2 v = speed(i) * FAST;
    float w00 = turn(i);
    float w10 = turn(i + vec2(1.0, 0.0));
    float w01 = turn(i + vec2(0.0, 1.0));
    float w20 = turn(i - vec2(1.0, 0.0));
    float w02 = turn(i - vec2(0.0, 1.0));
    vec2 n = vec2(abs(w01) - abs(w00), abs(w10) - abs(w20));
    v.x += n.x / (length(n) + 0.0002) * (w00 + w01) * 0.5 * u_force.y * FAST * u_force.x;
    n = vec2(abs(w10) - abs(w00), abs(w01) - abs(w02));
    v.y -= n.x / (length(n) + 0.0002) * (w00 + w10) * 0.5 * u_force.y * FAST * u_force.x;
    vec2 up = v_at - vec2(0.0, 0.5 * u_size.w);
    float heat = texture2D(u_fire_map, up).r;
    float amount = texture2D(u_colour_map, up).a;
    v.y += (amount * u_force.w - heat * u_force.z) * u_force.x;
    v += u_wind.xy * u_force.x;
    v.x += (dice(i + floor(u_wind.w * 60.0) * 7.0) - 0.5) * heat * u_wind.z * u_force.x;
    vec2 a = i + vec2(0.0, 0.5);
    vec2 b = i + vec2(0.5, 0.0);
    for (int k = 0; k < 16; k++)
    {
        if (float(k) >= u_puts) break;
        vec4 q = u_put[k];
        vec2 da = (a - q.xy) / q.z;
        vec2 db = (b - q.xy) / q.z;
        v.x += (u_way[k].x - v.x) * exp(-dot(da, da) * 2.0) * q.w;
        v.y += (u_way[k].y - v.y) * exp(-dot(db, db) * 2.0) * q.w;
    }
    gl_FragColor = vec4(bytes(v.x / FAST), bytes(v.y / FAST));
}
"""
# how much too much flows out of a cell; bytes 3 and 4: 0 is a wall, 1 is open
S["gap"] = PACK + CELL + faces("gm_BaseTexture").split("// the speed")[0] + """uniform sampler2D u_cells_map;
uniform sampler2D u_press_map;
uniform float u_keep;
float kind(vec2 p) { return texture2D(u_cells_map, cell(p)).r; }
void main()
{
    vec2 i = floor(v_at * u_size.xy);
    float k = kind(i);
    float p = two(texture2D(u_press_map, cell(i)).xy) * u_keep;
    vec2 code = vec2(0.0);
    if (k > 0.75) p = 0.0;
    else if (k > 0.25) { code = vec2(0.0, 1.0 / 255.0); p = 0.0; }
    else
    {
        vec2 c = speed(i);
        float r = speed(i + vec2(1.0, 0.0)).x;
        float d = speed(i + vec2(0.0, 1.0)).y;
        // nothing goes through a wall
        if (kind(i - vec2(1.0, 0.0)) > 0.75) c.x = 0.0;
        if (kind(i - vec2(0.0, 1.0)) > 0.75) c.y = 0.0;
        if (kind(i + vec2(1.0, 0.0)) > 0.75) r = 0.0;
        if (kind(i + vec2(0.0, 1.0)) > 0.75) d = 0.0;
        code = bytes(max((r - c.x + d - c.y) * 0.25, -0.9999));
    }
    gl_FragColor = vec4(bytes(p), code);
}
"""
# pressure, a little better each time
S["press"] = PACK + CELL + """float at(vec2 p, float own)
{
    vec4 c = texture2D(gm_BaseTexture, cell(p));
    if (c.z < 0.002) return c.w < 0.002 ? own : (c.w < 0.006 ? 0.0 : two(c.xy));
    return two(c.xy);
}
void main()
{
    vec2 i = floor(v_at * u_size.xy);
    vec4 c = texture2D(gm_BaseTexture, cell(i));
    if (c.z < 0.002 && c.w < 0.006) { gl_FragColor = c; return; }
    float p = two(c.xy);
    float gap = two(c.zw) * 4.0 * FAST / HARD;
    float s = at(i - vec2(1.0, 0.0), p) + at(i + vec2(1.0, 0.0), p) + at(i - vec2(0.0, 1.0), p) + at(i + vec2(0.0, 1.0), p);
    gl_FragColor = vec4(bytes((s - gap) * 0.25), c.zw);
}
"""
# what is too much goes away: now as much flows into each cell as out of it
S["even"] = PACK + CELL + faces("gm_BaseTexture").split("// the speed")[0] + """uniform sampler2D u_press_map;
// pressure, and whether it is a wall
vec2 at(vec2 p)
{
    vec4 c = texture2D(u_press_map, cell(p));
    if (c.z < 0.002 && c.w < 0.002) return vec2(0.0, 1.0);
    if (c.z < 0.002 && c.w < 0.006) return vec2(0.0);
    return vec2(two(c.xy), 0.0);
}
void main()
{
    vec2 i = floor(v_at * u_size.xy);
    vec2 v = speed(i);
    vec2 c = at(i);
    vec2 l = at(i - vec2(1.0, 0.0));
    vec2 t = at(i - vec2(0.0, 1.0));
    v.x -= (c.x - l.x) * HARD / FAST;
    v.y -= (c.x - t.x) * HARD / FAST;
    if (c.y + l.y > 0.5) v.x = 0.0;
    if (c.y + t.y > 0.5) v.y = 0.0;
    gl_FragColor = vec4(bytes(v.x), bytes(v.y));
}
"""
# colour and fire are carried along
MOVE = PACK + CELL + "uniform sampler2D u_speed_map;\n" + faces("u_speed_map") + """uniform sampler2D u_cells_map;
uniform vec4 u_dye;         // the picture's size, 1 / size
uniform vec4 u_step;        // seconds, how sharp, how coarse its numbers are, dice
""" + NOISE + """// sharper than the usual mix of four: a curve through the pixels, but never brighter or darker than those around
vec4 fine(vec2 at)
{
    vec4 plain = texture2D(gm_BaseTexture, at);
    if (u_step.y < 0.01) return plain;
    vec2 p = at * u_dye.xy - 0.5;
    vec2 i = floor(p);
    vec2 f = p - i;
    vec2 c = (i + 0.5) * u_dye.zw;
    vec2 e = u_dye.zw;
    vec4 a = texture2D(gm_BaseTexture, c);
    vec4 b = texture2D(gm_BaseTexture, c + vec2(e.x, 0.0));
    vec4 d = texture2D(gm_BaseTexture, c + vec2(0.0, e.y));
    vec4 g = texture2D(gm_BaseTexture, c + e);
    vec2 w0 = f * (-0.5 + f * (1.0 - 0.5 * f));
    vec2 w1 = 1.0 + f * f * (-2.5 + 1.5 * f);
    vec2 w2 = f * (0.5 + f * (2.0 - 1.5 * f));
    vec2 w3 = f * f * (-0.5 + 0.5 * f);
    vec2 w12 = w1 + w2;
    vec2 mid = c + w2 / w12 * e;
    vec4 s = texture2D(gm_BaseTexture, mid) * w12.x * w12.y + texture2D(gm_BaseTexture, vec2(mid.x, c.y - e.y)) * w12.x * w0.y + texture2D(gm_BaseTexture, vec2(mid.x, c.y + e.y * 2.0)) * w12.x * w3.y
        + texture2D(gm_BaseTexture, vec2(c.x - e.x, mid.y)) * w0.x * w12.y + texture2D(gm_BaseTexture, vec2(c.x + e.x * 2.0, mid.y)) * w3.x * w12.y;
    s /= w12.x * w12.y + w12.x * (w0.y + w3.y) + (w0.x + w3.x) * w12.y;
    s = clamp(s, min(min(a, b), min(d, g)), max(max(a, b), max(d, g)));
    return mix(plain, s, u_step.y);
}
vec2 back() { vec2 p = v_at * u_size.xy; return (p - vec2(along(p), down(p)) * u_step.x * FAST) * u_size.zw; }
"""
S["colour"] = MOVE + """uniform sampler2D u_fire_map;
uniform vec4 u_fade;        // what is left of colour, smoke from fire
uniform vec4 u_smoke;       // its colour
void main()
{
    vec4 c = fine(back()) * u_fade.x;
    float heat = texture2D(u_fire_map, v_at).r;
    // fire that cools down turns into smoke
    float more = u_fade.y * smoothstep(0.02, 0.12, heat) * (1.0 - smoothstep(0.18, 0.42, heat)) * u_step.x * (1.0 - c.a);
    c += vec4(u_smoke.rgb, 1.0) * more;
    if (texture2D(u_cells_map, v_at).r > 0.4) c = vec4(0.0);
    // coarse numbers would stop fading: round them by dice
    c += (dice(floor(v_at * u_dye.xy) + u_step.w) - 0.5) * u_step.z * step(0.002, c.a);
    gl_FragColor = max(c, 0.0);
}
"""
S["fire"] = MOVE + """uniform vec4 u_cool;        // how fast it cools, how that grows with heat
void main()
{
    float h = fine(back()).r;
    h -= (u_cool.x * (0.15 + h) + u_cool.y * h * h * h) * u_step.x;
    if (texture2D(u_cells_map, v_at).r > 0.4) h = 0.0;
    h += (dice(floor(v_at * u_dye.xy) + u_step.w) - 0.5) * u_step.z * step(0.002, h);
    gl_FragColor = vec4(max(h, 0.0), 0.0, 0.0, 1.0);
}
"""
# a round soft spot of colour or heat
S["spot"] = """precision highp float;
varying vec2 v_at;
varying vec4 v_colour;
void main()
{
    vec2 p = v_at * 2.0 - 1.0;
    float a = max(0.0, 1.0 - dot(p, p));
    a *= a;
    gl_FragColor = vec4(v_colour.rgb * v_colour.a * a, v_colour.a * a);
}
"""
# to the screen
S["show"] = """precision highp float;
varying vec2 v_at;
varying vec4 v_colour;
uniform sampler2D u_fire_map;
uniform vec4 u_dye;         // 1 / size, how far light looks, how deep smoke's shadows are
uniform vec4 u_light;       // direction to the light, how solid it looks, brightness of fire
uniform vec3 u_light_colour;
uniform vec3 u_dark;        // light from everywhere
uniform vec3 u_hot[4];      // fire's colours from cold to hot
void main()
{
    vec4 c = texture2D(gm_BaseTexture, v_at);
    float heat = texture2D(u_fire_map, v_at).r;
    float a = clamp(c.a, 0.0, 1.0);
    vec3 paint = c.rgb / max(c.a, 0.001);
    vec2 e = u_dye.xy * 1.5;
    vec2 slope = vec2(texture2D(gm_BaseTexture, v_at - vec2(e.x, 0.0)).a - texture2D(gm_BaseTexture, v_at + vec2(e.x, 0.0)).a, texture2D(gm_BaseTexture, v_at - vec2(0.0, e.y)).a - texture2D(gm_BaseTexture, v_at + vec2(0.0, e.y)).a);
    vec3 n = normalize(vec3(slope * u_light.z, 0.35));
    float between = 0.0;
    vec3 glow = vec3(0.0);
    for (int i = 1; i <= 6; i++)
    {
        vec2 p = v_at + u_light.xy * u_dye.xy * u_dye.z * float(i);
        between += texture2D(gm_BaseTexture, p).a;
    }
    // smoke near fire is lit by it
    float near = 0.0;
    vec2 r = u_dye.xy * u_dye.z * 1.6;
    near += texture2D(u_fire_map, v_at + vec2(r.x, r.y)).r + texture2D(u_fire_map, v_at + vec2(-r.x, r.y)).r + texture2D(u_fire_map, v_at + vec2(r.x, -r.y)).r + texture2D(u_fire_map, v_at - r).r;
    near += texture2D(u_fire_map, v_at + vec2(0.0, r.y * 2.4)).r + texture2D(u_fire_map, v_at - vec2(0.0, r.y * 2.4)).r + texture2D(u_fire_map, v_at + vec2(r.x * 2.4, 0.0)).r + texture2D(u_fire_map, v_at - vec2(r.x * 2.4, 0.0)).r;
    float lit = max(dot(n, normalize(vec3(u_light.xy, 0.6))), 0.0) * exp(-between * u_dye.w);
    vec3 light = mix(vec3(1.0), u_dark + u_light_colour * lit, min(1.0, u_light.z));
    vec3 colour = paint * light * a + u_hot[1] * near * 0.10 * a * u_light.w;
    float h = clamp(heat, 0.0, 1.0);
    vec3 f = mix(u_hot[0], u_hot[1], smoothstep(0.05, 0.30, h));
    f = mix(f, u_hot[2], smoothstep(0.25, 0.60, h));
    f = mix(f, u_hot[3], smoothstep(0.55, 0.95, h));
    float burn = smoothstep(0.03, 0.30, h);
    colour = colour * (1.0 - burn * 0.75) + f * burn * u_light.w * (0.55 + 0.9 * h);
    a = max(a, burn * 0.85);
    gl_FragColor = vec4(colour * v_colour.rgb, a) * v_colour.a;
}
"""
# speed, heat and colour for the game: a small picture that can be read
S["sense"] = PACK + CELL + faces("gm_BaseTexture") + """uniform sampler2D u_colour_map;
uniform sampler2D u_fire_map;
void main()
{
    vec2 p = v_at * u_size.xy;
    gl_FragColor = vec4(clamp(along(p) * FAST / 256.0 + 0.5, 0.0, 1.0), clamp(down(p) * FAST / 256.0 + 0.5, 0.0, 1.0), texture2D(u_fire_map, v_at).r, texture2D(u_colour_map, v_at).a);
}
"""
VC = VERTEX.replace("varying vec2 v_at;", "varying vec2 v_at;\nvarying vec4 v_colour;").replace("v_at = in_TextureCoord;", "v_at = in_TextureCoord; v_colour = in_Colour;")
for name, text in S.items():
    d = os.path.join(ROOT, "shd_fluids_" + name)
    os.makedirs(d, exist_ok=True)
    open(os.path.join(d, "shd_fluids_%s.vsh" % name), "w", newline="\n").write(VC if "v_colour" in text else VERTEX)
    open(os.path.join(d, "shd_fluids_%s.fsh" % name), "w", newline="\n").write("// Written by tools/gen_shaders.py: change it there\n" + text)
print("shaders:", len(S))
