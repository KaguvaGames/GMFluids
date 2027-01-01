// A koi seen from above. v_at: along it from nose to tail, across it from -1 to 1. Its heading comes in the colour.
precision highp float;
varying vec2 v_at;
varying vec4 v_colour;
uniform vec4 u_kind;        // 0 body, 1 fin, 2 shadow; the number of its pattern; how much of it is spots; how clear
uniform vec3 u_base;
uniform vec3 u_spot;
float dice(vec2 p)
{
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float soft(vec2 p)
{
    vec2 c = floor(p);
    vec2 f = p - c;
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(dice(c), dice(c + vec2(1.0, 0.0)), f.x), mix(dice(c + vec2(0.0, 1.0)), dice(c + vec2(1.0, 1.0)), f.x), f.y);
}
void main()
{
    float a = clamp(v_at.y, -1.0, 1.0);
    vec2 way = v_colour.rg * 2.0 - 1.0;
    vec2 side = vec2(-way.y, way.x);
    if (u_kind.x > 1.5)
    {
        float s = (1.0 - smoothstep(0.35, 1.0, abs(a))) * u_kind.w * v_colour.a;
        gl_FragColor = vec4(0.10, 0.16, 0.24, s);
        return;
    }
    if (u_kind.x > 0.5)
    {
        // rays of a fin: it gets clearer to its end
        float ray = 0.55 + 0.45 * sin(a * 34.0 + soft(v_at * vec2(3.0, 9.0)) * 2.0);
        vec3 c = mix(u_base, u_spot, smoothstep(0.35, 0.75, soft(v_at * vec2(2.0, 2.5) + u_kind.y * 7.0)) * 0.8);
        c = mix(c * 0.92, vec3(1.0), 0.05 + 0.16 * ray);
        float out_ = v_at.x;
        float s = (1.0 - 0.45 * out_) * (0.72 + 0.28 * ray) * smoothstep(1.0, 0.86, abs(a)) * smoothstep(1.0, 0.93, out_);
        gl_FragColor = vec4(c, s * u_kind.w);
        return;
    }
    float h = sqrt(max(1.0 - a * a, 0.0));
    vec3 n = normalize(vec3(side * a * 1.05, h + 0.12));
    float bend = asin(a);
    float spots = smoothstep(u_kind.z + 0.03, u_kind.z - 0.03, soft(vec2(v_at.x * 6.5, a * 1.5) + u_kind.y * 13.7) * 0.7 + soft(vec2(v_at.x * 15.0, a * 3.0) + u_kind.y * 3.1) * 0.3);
    vec3 c = mix(u_base, u_spot, spots);
    // scales behind the head
    float body = smoothstep(0.20, 0.27, v_at.x) * smoothstep(0.97, 0.88, v_at.x);
    vec2 q = vec2(v_at.x * 44.0, bend * 5.6);
    q.y += mod(floor(q.x), 2.0) * 0.5;
    vec2 f = fract(q) - vec2(0.0, 0.5);
    float dome = smoothstep(1.02, 0.55, length(f * vec2(0.95, 1.7)));
    c *= mix(1.0, 0.74 + 0.34 * dome, body);
    n = normalize(n + vec3(way * (f.x - 0.5) * -0.22 + side * f.y * 0.25, 0.0) * body);
    vec3 l = normalize(vec3(-0.45, -0.62, 0.80));
    float lit = max(dot(n, l), 0.0);
    vec3 colour = c * (0.42 + 0.72 * lit);
    colour += vec3(1.0, 0.98, 0.92) * (pow(max(dot(n, normalize(l + vec3(0.0, 0.0, 1.0))), 0.0), 50.0) * 0.55 + pow(max(dot(n, normalize(l + vec3(0.0, 0.0, 1.0))), 0.0), 9.0) * 0.10);
    // the line behind its gills, the fin on its back, its eyes
    float gill = abs(v_at.x - 0.205 + 0.05 * a * a);
    colour *= 1.0 - 0.40 * smoothstep(0.012, 0.0, gill) * smoothstep(0.25, 0.55, abs(a));
    float back = smoothstep(0.10, 0.02, abs(a)) * smoothstep(0.34, 0.40, v_at.x) * smoothstep(0.72, 0.60, v_at.x);
    colour = mix(colour, c * 0.55 + 0.25, back * 0.75);
    vec2 e = vec2((v_at.x - 0.088) * 9.0, (abs(a) - 0.72) * 1.35);
    float eye = length(e);
    colour = mix(colour, vec3(0.85, 0.68, 0.30), smoothstep(0.27, 0.22, eye));
    colour = mix(colour, vec3(0.02, 0.02, 0.03), smoothstep(0.21, 0.16, eye));
    colour = mix(colour, vec3(1.0), smoothstep(0.085, 0.045, length(e - vec2(0.05, 0.06))));
    float s = smoothstep(1.0, 0.93, abs(a)) * v_colour.a;
    gl_FragColor = vec4(colour, s);
}
