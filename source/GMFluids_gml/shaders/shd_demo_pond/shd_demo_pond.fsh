// Clear water over a light ground, seen from above or from the side: soft light that moves.
precision highp float;
varying vec2 v_at;
varying vec4 v_colour;
uniform vec3 u_light;       // where it is bright
uniform vec3 u_dark;        // where it is not
uniform vec4 u_how;         // time, how strong the light's net is, the middle of the light
float net(vec2 p, float t)
{
    // lines of light on the ground of a pool
    vec2 i = p;
    float c = 1.0;
    for (int n = 0; n < 4; n++)
    {
        float k = t * (1.0 - 3.5 / float(n + 1));
        i = p + vec2(cos(k - i.x) + sin(k + i.y), sin(k - i.y) + cos(k + i.x));
        c += 1.0 / length(vec2(p.x / (sin(i.x + k) / 0.005), p.y / (cos(i.y + k) / 0.005)));
    }
    c = 1.17 - pow(c / 4.0, 1.4);
    return pow(abs(c), 8.0);
}
void main()
{
    vec2 p = (v_at - u_how.zw) * vec2(1.7778, 1.0);
    float d = length(p);
    vec3 c = mix(u_light, u_dark, smoothstep(0.10, 1.15, d));
    if (u_how.y > 0.0) c += u_how.y * clamp(net(mod(v_at * vec2(1.7778, 1.0) * 7.5, 6.28318) - 250.0, u_how.x * 0.45), 0.0, 1.0) * (1.0 - 0.5 * d);
    gl_FragColor = vec4(c, 1.0);
}
