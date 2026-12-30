// Written by tools/gen_shaders.py: change it there
precision highp float;
varying vec2 v_at;
varying vec4 v_colour;
uniform sampler2D u_fire_map;
uniform vec4 u_dye;         // 1 / size, how far light looks, how deep smoke's shadows are
uniform vec4 u_light;       // direction to the light, how solid it looks, brightness of fire
uniform vec3 u_light_colour;
uniform vec3 u_dark;        // light from everywhere
uniform vec3 u_hot[4];      // fire's colours from cold to hot
void main()
{
    vec4 c = texture2D(gm_BaseTexture, v_at);
    float heat = texture2D(u_fire_map, v_at).r;
    float a = clamp(c.a, 0.0, 1.0);
    vec3 paint = c.rgb / max(c.a, 0.001);
    vec2 e = u_dye.xy * 1.5;
    vec2 slope = vec2(texture2D(gm_BaseTexture, v_at - vec2(e.x, 0.0)).a - texture2D(gm_BaseTexture, v_at + vec2(e.x, 0.0)).a, texture2D(gm_BaseTexture, v_at - vec2(0.0, e.y)).a - texture2D(gm_BaseTexture, v_at + vec2(0.0, e.y)).a);
    vec3 n = normalize(vec3(slope * u_light.z, 0.35));
    float between = 0.0;
    vec3 glow = vec3(0.0);
    for (int i = 1; i <= 6; i++)
    {
        vec2 p = v_at + u_light.xy * u_dye.xy * u_dye.z * float(i);
        between += texture2D(gm_BaseTexture, p).a;
    }
    // smoke near fire is lit by it
    float near = 0.0;
    vec2 r = u_dye.xy * u_dye.z * 1.6;
    near += texture2D(u_fire_map, v_at + vec2(r.x, r.y)).r + texture2D(u_fire_map, v_at + vec2(-r.x, r.y)).r + texture2D(u_fire_map, v_at + vec2(r.x, -r.y)).r + texture2D(u_fire_map, v_at - r).r;
    near += texture2D(u_fire_map, v_at + vec2(0.0, r.y * 2.4)).r + texture2D(u_fire_map, v_at - vec2(0.0, r.y * 2.4)).r + texture2D(u_fire_map, v_at + vec2(r.x * 2.4, 0.0)).r + texture2D(u_fire_map, v_at - vec2(r.x * 2.4, 0.0)).r;
    float lit = max(dot(n, normalize(vec3(u_light.xy, 0.6))), 0.0) * exp(-between * u_dye.w);
    vec3 light = mix(vec3(1.0), u_dark + u_light_colour * lit, min(1.0, u_light.z));
    vec3 colour = paint * light * a + u_hot[1] * near * 0.10 * a * u_light.w;
    float h = clamp(heat, 0.0, 1.0);
    vec3 f = mix(u_hot[0], u_hot[1], smoothstep(0.05, 0.30, h));
    f = mix(f, u_hot[2], smoothstep(0.25, 0.60, h));
    f = mix(f, u_hot[3], smoothstep(0.55, 0.95, h));
    float burn = smoothstep(0.03, 0.30, h);
    colour = colour * (1.0 - burn * 0.75) + f * burn * u_light.w * (0.55 + 0.9 * h);
    a = max(a, burn * 0.85);
    gl_FragColor = vec4(colour * v_colour.rgb, a) * v_colour.a;
}
