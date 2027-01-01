// A dark studio with long lamps, and the car in it. Kinds: 0 paint, 1 chrome, 2 rubber, 3 dark glass, 4 matt, 5 a wheel, 6 the floor, 7 the back wall, 8 gives light.
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_kind;
varying vec3 v_local;
uniform vec3 u_eye;
uniform vec4 u_wheel;       // the middle of both wheels, their height, the size of the holes in the body
uniform vec4 u_look;        // all light, 1: in the floor's mirror, time, 0
uniform sampler2D u_smoke_map;

float box(vec2 p, vec2 size, float soft)
{
    vec2 d = smoothstep(size + soft, size, abs(p));
    return d.x * d.y;
}
// what a mirror sees
vec3 room(vec3 from, vec3 r)
{
    vec3 c = mix(vec3(0.030, 0.036, 0.050), vec3(0.16, 0.20, 0.27), smoothstep(-0.1, 0.35, r.z) * (1.0 - smoothstep(0.35, 0.95, r.z)));
    if (r.z > 0.04)
    {
        vec2 p = from.xy + r.xy / r.z * (6.5 - from.z);
        c += vec3(2.6, 2.8, 3.1) * box(p - vec2(0.0, 2.4), vec2(8.0, 0.55), 0.35);
        c += vec3(1.5, 1.75, 2.2) * box(p - vec2(0.0, -1.6), vec2(8.0, 0.4), 0.35);
    }
    if (r.y > 0.04)
    {
        vec2 p = from.xz + r.xz / r.y * (10.0 - from.y);
        c += vec3(0.75, 0.80, 0.90) * box(p - vec2(-1.0, 4.6), vec2(7.0, 0.9), 0.8);
    }
    if (r.z < 0.0) c += vec3(0.05, 0.06, 0.08) * exp(r.z * 5.0);
    return c;
}
void main()
{
    vec3 n = normalize(v_normal);
    vec3 look = normalize(v_world - u_eye);
    if (dot(n, look) > 0.0) n = -n;
    float kind = floor(v_kind.x + 0.5);
    vec3 at = v_world;
    if (u_look.y > 0.5) { if (v_world.z > 0.0) discard; at.z = -at.z; n.z = -n.z; look.z = -look.z; }
    vec3 c = v_colour.rgb;
    vec3 key = normalize(vec3(-0.25, 0.55, 0.8));
    float lit = max(dot(n, key), 0.0);
    float facing = max(dot(-look, n), 0.0);
    float edge = pow(1.0 - facing, 4.0);
    vec3 r = reflect(look, n);
    float low = mix(0.35, 1.0, smoothstep(0.05, 0.9, at.z));
    vec3 colour = c * (0.15 + 0.85 * lit) * low;
    if (kind == 0.0)
    {
        // open round the wheels
        vec2 a = vec2(at.x - u_wheel.x, at.z - u_wheel.z);
        vec2 b = vec2(at.x - u_wheel.y, at.z - u_wheel.z);
        float hole = min(length(a), length(b)) - u_wheel.w;
        if (hole < 0.0 && abs(at.y) > 0.66) discard;
        // a light line where the metal is folded
        vec3 paint = c;
        float flat_ = smoothstep(0.25, 0.6, abs(n.y));
        // the number in its white circle
        vec2 q = at.xz - vec2(-0.25, 0.80);
        if (flat_ > 0.0 && abs(at.y) > 0.5)
        {
            float ring = length(q);
            paint = mix(paint, vec3(0.93, 0.92, 0.88), smoothstep(0.405, 0.395, ring));
            if (at.y < 0.0) q.x = -q.x;
            q.x = -q.x;
            float seven = box(q - vec2(0.0, 0.18), vec2(0.15, 0.030), 0.006);
            float t = clamp((0.21 - q.y) / 0.42, 0.0, 1.0);
            seven = max(seven, smoothstep(0.043, 0.036, abs(q.x - mix(-0.135, 0.06, t * (1.3 - 0.3 * t)))) * step(-0.22, q.y) * step(q.y, 0.205));
            paint = mix(paint, vec3(0.03), seven * step(ring, 0.39));
        }
        // doors and lids
        float gap = smoothstep(0.012, 0.004, abs(at.x + 1.05)) + smoothstep(0.012, 0.004, abs(at.x - 0.95));
        if (kind == 0.0) paint *= 1.0 - 0.75 * clamp(gap, 0.0, 1.0) * step(0.45, at.z);
        paint *= mix(0.55, 1.0, smoothstep(0.0, 0.05, hole));
        colour = paint * (0.12 + 0.62 * lit + 0.18 * max(n.z, 0.0)) * low;
        colour += paint * paint * pow(facing, 2.0) * 0.10;
        colour += room(at, r) * (0.055 + 0.75 * edge);
        colour += vec3(1.0) * pow(max(dot(r, key), 0.0), 220.0) * 0.9;
    }
    else if (kind == 1.0) colour = room(at, r) * (c * 0.85 + 0.15) + c * 0.03;
    else if (kind == 2.0) colour = c * (0.25 + 0.7 * lit) * low + room(at, r) * 0.018;
    else if (kind == 3.0) colour = vec3(0.012, 0.018, 0.026) + room(at, r) * (0.10 + 0.9 * edge);
    else if (kind == 5.0)
    {
        // spokes and tyre
        float d = length(v_local.xz);
        float a = atan(v_local.z, v_local.x);
        float spoke = smoothstep(0.35, 0.75, abs(fract(a / 6.28318 * 12.0) - 0.5) * 2.0);
        vec3 metal = room(at, normalize(r + vec3(v_local.x, 0.0, v_local.z) * 0.8)) * 0.8 + vec3(0.20, 0.21, 0.23) * lit;
        colour = d > 0.37 ? vec3(0.022) * (0.4 + lit) + room(at, r) * 0.012 : mix(vec3(0.010), metal, d > 0.32 || d < 0.085 ? 1.0 : spoke);
        colour += vec3(0.25, 0.02, 0.01) * step(abs(d - 0.43), 0.010);
    }
    else if (kind == 6.0)
    {
        vec3 up = vec3(0.0, 0.0, 1.0);
        float spot = exp(-dot(v_world.xy * vec2(0.13, 0.20), v_world.xy * vec2(0.13, 0.20)));
        colour = vec3(0.085, 0.105, 0.145) * (0.30 + 1.9 * spot);
        // the car stands close to it
        vec2 s = (v_world.xy - vec2(0.0, 0.0)) * vec2(0.235, 0.80);
        colour *= 1.0 - 0.86 * smoothstep(1.35, 0.55, length(s));
        vec2 g = abs(fract(v_world.xy / vec2(2.4, 2.4) + vec2(0.5, 0.0)) - 0.5);
        colour *= 1.0 - 0.45 * smoothstep(0.494, 0.497, max(g.x, g.y));
        float clear = 0.30 + 0.5 * pow(1.0 - max(-look.z, 0.0), 4.0);
        gl_FragColor = vec4(colour * u_look.x, 1.0 - clear);
        return;
    }
    else if (kind == 7.0)
    {
        float glow = exp(-dot((v_world.xz - vec2(0.5, 1.6)) * vec2(0.11, 0.26), (v_world.xz - vec2(0.5, 1.6)) * vec2(0.11, 0.26)));
        colour = mix(vec3(0.020, 0.026, 0.040), vec3(0.125, 0.185, 0.285), glow);
        vec2 g = abs(fract(vec2(v_world.x / 3.0, v_world.z / 1.6)) - 0.5);
        colour *= 1.0 - 0.35 * smoothstep(0.490, 0.496, max(g.x, g.y));
    }
    else if (kind == 8.0) colour = c * (v_kind.y > 0.0 ? v_kind.y : 1.2);
    gl_FragColor = vec4(colour * u_look.x, 1.0);
}
