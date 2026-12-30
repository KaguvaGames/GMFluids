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
vec2 speed(vec2 p) { vec4 c = texture2D(gm_BaseTexture, cell(p)); return vec2(two(c.xy), two(c.zw)); }
uniform sampler2D u_press_map;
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
