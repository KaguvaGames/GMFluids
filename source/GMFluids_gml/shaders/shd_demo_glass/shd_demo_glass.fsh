// Glasses, a bottle and a table at a party. Kinds: 0 clear glass, 1 the bottle, 2 gold, 3 paper, 4 the table.
precision highp float;
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_kind;
varying vec3 v_local;
uniform vec3 u_eye;
uniform vec4 u_look;        // which half: 1 the front, -1 the back, 0 both; 1: in the table's mirror
uniform vec4 u_place;       // the liquid's left and top, 1 / its size
uniform sampler2D u_near_map;   // the liquid, blurred: its light
float box(vec2 p, vec2 size, float soft)
{
    vec2 d = smoothstep(size + soft, size, abs(p));
    return d.x * d.y;
}
vec3 room(vec3 r)
{
    vec2 p = vec2(atan(r.x, abs(r.y) + 0.001), r.z);
    vec3 c = mix(vec3(0.10, 0.04, 0.07), vec3(0.16, 0.10, 0.20), smoothstep(-0.5, 0.9, r.z));
    c += vec3(2.4, 2.1, 1.7) * box(p - vec2(-0.95, 0.25), vec2(0.13, 0.50), 0.05);
    c += vec3(1.3, 1.0, 1.5) * box(p - vec2(1.05, 0.15), vec2(0.07, 0.55), 0.05);
    c += vec3(0.9, 0.6, 0.3) * box(p - vec2(0.45, 0.72), vec2(0.20, 0.06), 0.05);
    // small lamps
    vec2 q = fract(p * vec2(3.2, 4.0) + 0.3) - 0.5;
    c += vec3(0.9, 0.55, 0.30) * smoothstep(0.16, 0.06, length(q)) * step(0.1, r.z) * 0.8;
    return c;
}
void main()
{
    if (u_look.x * v_world.y < 0.0) discard;
    vec3 n = normalize(v_normal);
    vec3 look = normalize(v_world - u_eye);
    if (dot(n, look) > 0.0) n = -n;
    vec3 at = v_world;
    if (u_look.y > 0.5) { if (v_world.z > 0.0) discard; at.z = -at.z; n.z = -n.z; look.z = -look.z; }
    float kind = floor(v_kind.x + 0.5);
    float facing = max(dot(-look, n), 0.0);
    vec3 r = reflect(look, n);
    vec2 m = clamp(vec2(at.x - u_place.x, u_place.y - at.z) * u_place.zw, 0.002, 0.998);
    vec3 light = texture2D(u_near_map, m).rgb;
    if (kind == 0.0)
    {
        float f = 0.035 + 0.96 * pow(1.0 - facing, 2.6);
        vec3 c = room(r) * f * 1.15 + light * f * 0.9;
        c += vec3(0.75, 0.72, 0.85) * pow(1.0 - facing, 7.0) * 0.45;
        float a = clamp(f * 0.45, 0.0, 0.8);
        gl_FragColor = vec4(c, a);
        return;
    }
    vec3 c = v_colour.rgb;
    vec3 key = normalize(vec3(-0.6, 0.6, 0.5));
    float lit = max(dot(n, key), 0.0);
    vec3 colour = c * (0.22 + 0.8 * lit);
    if (kind == 1.0) colour = c * (0.30 + 0.5 * lit) + room(r) * (0.07 + 0.9 * pow(1.0 - facing, 4.0)) + vec3(0.10, 0.28, 0.08) * pow(1.0 - facing, 1.5) * 0.35;
    if (kind == 2.0) colour = c * (0.15 + 0.35 * lit) + room(r) * c * 1.1;
    if (kind == 4.0)
    {
        float far = smoothstep(9.0, 0.0, length(v_world.xy * vec2(0.55, 1.0)));
        colour = vec3(0.115, 0.045, 0.060) * far + texture2D(u_near_map, clamp(vec2((v_world.x - u_place.x) * u_place.z, 0.90), 0.0, 1.0)).rgb * 0.10 * smoothstep(3.0, 0.0, abs(v_world.y));
        gl_FragColor = vec4(colour, 0.62 - 0.30 * pow(1.0 - abs(look.z), 3.0));
        return;
    }
    gl_FragColor = vec4(colour, 1.0);
}
