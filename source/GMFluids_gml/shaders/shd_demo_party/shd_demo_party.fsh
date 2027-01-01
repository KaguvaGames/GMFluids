// Lamps far behind, out of focus.
precision highp float;
varying vec2 v_at;
varying vec4 v_colour;
uniform vec4 u_how;         // time, where the camera is, 0
vec3 dice(vec2 p)
{
    vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    q += dot(q, q.yxz + 33.33);
    return fract((q.xxy + q.yzz) * q.zyx);
}
vec3 lamps(vec2 p, float size, float seed)
{
    vec3 c = vec3(0.0);
    vec2 g = floor(p);
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++)
    {
        vec2 o = g + vec2(float(i), float(j));
        vec3 h = dice(o + seed);
        float d = length(p - o - 0.15 - h.xy * 0.7);
        float r = size * (0.55 + 0.45 * h.z);
        float disc = smoothstep(r, r * 0.90, d) * (0.55 + 0.45 * smoothstep(r * 0.55, r, d));
        vec3 tint = h.x < 0.45 ? vec3(1.0, 0.62, 0.26) : (h.x < 0.68 ? vec3(1.0, 0.30, 0.48) : (h.x < 0.86 ? vec3(0.48, 0.38, 1.0) : vec3(0.28, 0.80, 0.90)));
        c += tint * disc * (0.35 + 0.65 * h.y) * (0.75 + 0.25 * sin(u_how.x * (0.6 + h.z * 1.5) + h.x * 40.0)) * step(h.z, 0.72);
    }
    return c;
}
void main()
{
    vec2 p = v_at * vec2(1.7778, 1.0);
    vec3 c = mix(vec3(0.240, 0.085, 0.140), vec3(0.040, 0.018, 0.060), smoothstep(0.1, 1.0, length(p - vec2(0.889, 0.50))));
    float low = smoothstep(0.95, 0.55, v_at.y);
    c += lamps(p * 4.2 + vec2(u_how.y * 0.50, 0.0), 0.42, 3.0) * 0.34 * low;
    c += lamps(p * 7.5 + vec2(u_how.y * 0.32, 0.4), 0.36, 17.0) * 0.44 * low;
    gl_FragColor = vec4(c, 1.0);
}
