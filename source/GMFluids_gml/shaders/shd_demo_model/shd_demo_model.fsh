// The hall and those in it. Kinds: 0 painted, 2 scales, 3 gives light, 6 steel, 7 stone, 8 the back wall, 9 the floor, 10 wood. The light comes from the fluid's picture, blurred.
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_kind;
varying vec3 v_local;
uniform vec3 u_eye;
uniform vec4 u_place;       // the fluid's left and top, 1 / its size
uniform vec4 u_glow;        // how hot this thing is, all light, time, 0
uniform vec3 u_tint;
uniform sampler2D u_near_map;
uniform sampler2D u_wide_map;
uniform sampler2D u_fire_map;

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
vec2 place(vec2 p) { return clamp(vec2(p.x - u_place.x, u_place.y - p.y) * u_place.zw, 0.004, 0.996); }
float grey(vec3 c) { return dot(c, vec3(0.4, 0.4, 0.2)); }
void main()
{
    vec3 n = normalize(v_normal);
    vec3 look = normalize(v_world - u_eye);
    if (dot(n, look) > 0.0) n = -n;
    float kind = floor(v_kind.x + 0.5);
    vec3 paint = v_colour.rgb * u_tint;
    float shine = 0.15;
    float tight = 24.0;
    float window = 0.0;
    if (kind == 2.0)
    {
        // scales in rows, each a small dome
        vec2 q = vec2(v_local.x * v_kind.y, atan(v_local.y, v_local.z) * 5.0);
        q.y += mod(floor(q.x), 2.0) * 0.5;
        vec2 f = fract(q) - 0.5;
        float d = clamp(1.0 - length(f * vec2(1.0, 1.1)) * 1.5, 0.0, 1.0);
        paint *= (0.45 + 0.75 * d) * (0.8 + 0.4 * dice(floor(q)));
        n = normalize(n + vec3(f.x, 0.0, f.y) * 0.5);
        shine = 0.5;
        tight = 18.0;
    }
    if (kind == 10.0)
    {
        // boards with grain; the number turns them
        vec2 q = v_kind.y > 1.5 ? vec2(v_local.y, v_local.z + v_local.x) : (v_kind.y > 0.5 ? vec2(v_local.z, v_local.x + v_local.y) : vec2(v_local.x + v_local.y, v_local.z));
        float grain = soft(vec2(q.x * 3.0, q.y * 46.0)) * 0.6 + soft(vec2(q.x * 9.0 + 4.0, q.y * 130.0)) * 0.4;
        paint *= 0.62 + 0.62 * grain;
        n = normalize(n + vec3(grain - 0.5, 0.0, grain - 0.5) * 0.25);
        shine = 0.22 * u_tint.r;
        tight = 14.0;
    }
    if (kind == 6.0) { shine = 1.6; tight = 30.0; paint *= 0.75 + 0.35 * soft(v_local.xz * 9.0); }
    if (kind == 7.0 || kind == 8.0)
    {
        vec2 q = kind == 8.0 ? v_world.xz : vec2(atan(v_local.y, v_local.x) * 1.2, v_world.z);
        q *= vec2(0.85, 1.5);
        q.x += mod(floor(q.y), 2.0) * 0.5;
        vec2 f = fract(q);
        vec2 e = smoothstep(vec2(0.0), vec2(0.045, 0.07), f) * smoothstep(vec2(0.0), vec2(0.045, 0.07), 1.0 - f);
        float grain = soft(v_world.xz * 5.0 + v_world.y) * 0.5 + soft(v_world.xz * 17.0) * 0.3 + soft(v_world.xz * 1.1) * 0.4;
        paint *= (0.35 + 0.65 * e.x * e.y) * (0.55 + 0.6 * grain) * (0.8 + 0.4 * dice(floor(q)));
        n = normalize(n + vec3((f.x - 0.5) * (1.0 - e.x), 0.0, (f.y - 0.5) * (1.0 - e.y)) * 0.8 + vec3(soft(v_world.xz * 7.0) - 0.5, 0.0, soft(v_world.zx * 7.0 + 30.0) - 0.5) * 0.35);
        shine = 0.08;
        if (kind == 8.0)
        {
            // high windows with a pointed top
            vec2 w = vec2(mod(v_world.x, 6.8) - 3.4, v_world.z - 4.4);
            float side = w.y > 1.6 ? length(vec2(abs(w.x) + 0.75, w.y - 1.6)) - 1.55 : abs(w.x) - 0.8;
            float open = max(side, -w.y);
            if (open < 0.22) paint *= 1.5;
            window = smoothstep(0.02, -0.02, open) * step(0.05, abs(w.x)) * step(0.05, abs(mod(w.y, 0.8) - 0.4));
        }
    }
    vec2 at = place(v_world.xz);
    vec3 wide = texture2D(u_wide_map, at).rgb;
    vec3 near = texture2D(u_near_map, at).rgb;
    vec2 e2 = vec2(0.035, 0.06);
    vec2 slope = vec2(grey(texture2D(u_wide_map, at + vec2(e2.x, 0.0)).rgb) - grey(texture2D(u_wide_map, at - vec2(e2.x, 0.0)).rgb), grey(texture2D(u_wide_map, at - vec2(0.0, e2.y)).rgb) - grey(texture2D(u_wide_map, at + vec2(0.0, e2.y)).rgb));
    float strong = grey(wide) + 0.02;
    float depth = abs(v_world.y);
    vec3 way = normalize(vec3(slope.x / strong * 2.0, -v_world.y * 0.45 + n.y * 0.25, slope.y / strong * 2.0) + 0.0001);
    vec3 fire = mix(near * 1.3 + wide, wide * 1.7, clamp(depth * 0.4, 0.0, 1.0)) / (1.0 + depth * depth * 0.02);
    float lit = 0.22 + 0.95 * max(dot(n, way), 0.0);
    vec3 moon = normalize(vec3(0.35, 0.45, 0.8));
    vec3 around = vec3(0.11, 0.14, 0.23) * (0.7 + 0.5 * n.z) + vec3(0.24, 0.33, 0.55) * max(dot(n, moon), 0.0);
    vec3 colour = paint * (around * u_glow.y + fire * lit * 6.5);
    vec3 h = normalize(way - look);
    colour += fire * pow(max(dot(n, h), 0.0), tight) * shine * 1.6;
    h = normalize(moon - look);
    colour += vec3(0.4, 0.55, 0.9) * pow(max(dot(n, h), 0.0), tight) * shine * 0.5;
    float rim = pow(1.0 - abs(dot(n, look)), 3.0);
    if (kind != 9.0 && kind != 8.0) colour += (vec3(0.10, 0.16, 0.30) + fire * 0.5) * rim * (kind == 6.0 ? 1.0 : 0.6);
    if (kind == 9.0)
    {
        vec2 q = v_world.xy * vec2(0.62, 0.62);
        q.x += mod(floor(q.y), 2.0) * 0.5;
        vec2 f = fract(q);
        vec2 s = smoothstep(vec2(0.0), vec2(0.025), f) * smoothstep(vec2(0.0), vec2(0.025), 1.0 - f);
        float grain = soft(v_world.xy * 3.0) * 0.6 + soft(v_world.xy * 11.0) * 0.4;
        colour *= (0.4 + 0.6 * s.x * s.y) * (0.6 + 0.6 * grain) * (0.8 + 0.4 * dice(floor(q)));
        // the fire in the wet floor
        vec3 up = normalize(vec3((soft(v_world.xy * 4.0) - 0.5) * 0.10 + (dice(floor(q) + 5.0) - 0.5) * 0.05, (soft(v_world.xy * 4.0 + 20.0) - 0.5) * 0.10, 1.0));
        vec3 r = reflect(look, up);
        float t = -v_world.y / min(r.y, -0.02);
        if (v_world.y > 0.0)
        {
            vec3 hit = v_world + r * t;
            float wet = (0.10 + 0.9 * pow(1.0 - max(dot(-look, up), 0.0), 3.0)) * (0.35 + 0.65 * smoothstep(0.35, 0.7, soft(v_world.xy * 0.8 + 7.0))) * s.x * s.y;
            colour += (texture2D(u_fire_map, place(hit.xz)).rgb + texture2D(u_near_map, place(hit.xz)).rgb * 0.6) * wet * 1.6;
        }
    }
    if (kind == 3.0) colour = v_colour.rgb * u_glow.w;
    if (kind != 10.0) colour += vec3(1.5, 0.30, 0.05) * u_glow.x * u_glow.x * (0.5 + 0.5 * soft(v_local.zy * 5.0));
    // burnt wood glows in its cracks
    if (kind == 10.0)
    {
        vec2 e = abs(fract(vec2(v_local.x + v_local.y + soft(v_local.xz * 7.0) * 0.25, v_local.z + soft(v_local.zx * 7.0) * 0.25) * 5.5) - 0.5);
        colour += vec3(2.2, 0.55, 0.08) * u_glow.x * smoothstep(0.40, 0.50, max(e.x, e.y)) * (0.5 + 0.5 * soft(v_local.xz * 4.0 + u_glow.z));
    }
    if (kind == 8.0) colour = mix(colour, vec3(0.42, 0.62, 1.05) * (0.75 + 0.5 * soft(v_world.xz * 0.9)), window);
    gl_FragColor = vec4(colour, 1.0);
}
