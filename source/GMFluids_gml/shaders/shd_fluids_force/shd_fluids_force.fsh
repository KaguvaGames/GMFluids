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
uniform sampler2D u_turn_map;
uniform sampler2D u_colour_map;
uniform sampler2D u_fire_map;
uniform vec4 u_force;       // seconds, how strong whirls are kept, how heat lifts, how heavy colour is
uniform vec4 u_wind;        // everywhere: x, y; how rough fire is, time
uniform vec4 u_put[16];     // place, size, how strong
uniform vec4 u_way[16];     // its speed
uniform float u_puts;
float dice(vec2 p)
{
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float turn(vec2 p) { return two(texture2D(u_turn_map, cell(p)).xy) * 4.0; }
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
