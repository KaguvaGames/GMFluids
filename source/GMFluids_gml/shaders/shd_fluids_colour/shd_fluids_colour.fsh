// Written by tools/gen_shaders.py: change it there
precision highp float;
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
vec2 cell(vec2 p) { return (clamp(p, vec2(0.0), u_size.xy - 1.0) + 0.5) * u_size.zw; }
uniform sampler2D u_speed_map;
vec2 speed(vec2 p) { vec4 c = texture2D(u_speed_map, cell(p)); return vec2(two(c.xy), two(c.zw)); }
// the speed at any place, in cells: each part is mixed from the four sides around it
float along(vec2 p)
{
    p.y -= 0.5;
    vec2 i = floor(p);
    vec2 f = p - i;
    return mix(mix(two(texture2D(u_speed_map, cell(i)).xy), two(texture2D(u_speed_map, cell(i + vec2(1.0, 0.0))).xy), f.x), mix(two(texture2D(u_speed_map, cell(i + vec2(0.0, 1.0))).xy), two(texture2D(u_speed_map, cell(i + vec2(1.0, 1.0))).xy), f.x), f.y);
}
float down(vec2 p)
{
    p.x -= 0.5;
    vec2 i = floor(p);
    vec2 f = p - i;
    return mix(mix(two(texture2D(u_speed_map, cell(i)).zw), two(texture2D(u_speed_map, cell(i + vec2(1.0, 0.0))).zw), f.x), mix(two(texture2D(u_speed_map, cell(i + vec2(0.0, 1.0))).zw), two(texture2D(u_speed_map, cell(i + vec2(1.0, 1.0))).zw), f.x), f.y);
}
uniform sampler2D u_cells_map;
uniform vec4 u_dye;         // the picture's size, 1 / size
uniform vec4 u_step;        // seconds, how sharp, how coarse its numbers are, dice
float dice(vec2 p)
{
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
// sharper than the usual mix of four: a curve through the pixels, but never brighter or darker than those around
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
uniform sampler2D u_fire_map;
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
