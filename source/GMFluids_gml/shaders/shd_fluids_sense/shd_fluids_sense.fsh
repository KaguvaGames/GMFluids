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
// the speed at any place, in cells: each part is mixed from the four sides around it
float along(vec2 p)
{
    p.y -= 0.5;
    vec2 i = floor(p);
    vec2 f = p - i;
    return mix(mix(two(texture2D(gm_BaseTexture, cell(i)).xy), two(texture2D(gm_BaseTexture, cell(i + vec2(1.0, 0.0))).xy), f.x), mix(two(texture2D(gm_BaseTexture, cell(i + vec2(0.0, 1.0))).xy), two(texture2D(gm_BaseTexture, cell(i + vec2(1.0, 1.0))).xy), f.x), f.y);
}
float down(vec2 p)
{
    p.x -= 0.5;
    vec2 i = floor(p);
    vec2 f = p - i;
    return mix(mix(two(texture2D(gm_BaseTexture, cell(i)).zw), two(texture2D(gm_BaseTexture, cell(i + vec2(1.0, 0.0))).zw), f.x), mix(two(texture2D(gm_BaseTexture, cell(i + vec2(0.0, 1.0))).zw), two(texture2D(gm_BaseTexture, cell(i + vec2(1.0, 1.0))).zw), f.x), f.y);
}
uniform sampler2D u_colour_map;
uniform sampler2D u_fire_map;
void main()
{
    vec2 p = v_at * u_size.xy;
    gl_FragColor = vec4(clamp(along(p) * FAST / 256.0 + 0.5, 0.0, 1.0), clamp(down(p) * FAST / 256.0 + 0.5, 0.0, 1.0), texture2D(u_fire_map, v_at).r, texture2D(u_colour_map, v_at).a);
}
