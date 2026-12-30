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
float at(vec2 p, float own)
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
