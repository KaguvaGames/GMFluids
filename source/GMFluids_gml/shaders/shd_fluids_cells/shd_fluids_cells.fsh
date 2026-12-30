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
uniform vec4 u_open;        // left, top, right, bottom: 1 open, 0 a wall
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
