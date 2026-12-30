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
uniform sampler2D u_cells_map;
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
