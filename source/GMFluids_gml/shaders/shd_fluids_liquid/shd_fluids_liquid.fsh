// Many soft drops become one body with a surface
precision highp float;
varying vec2 v_at;
uniform vec4 u_texel;       // 1 / size, pixels for each of the room, how much must come together
uniform vec4 u_light;       // direction, white lights, how clear
uniform vec4 u_deep;        // darker inside, bright rim
float at(vec2 p) { return texture2D(gm_BaseTexture, p).a; }
void main()
{
    vec4 c = texture2D(gm_BaseTexture, v_at);
    vec2 e = u_texel.xy * 2.0 * max(u_texel.z, 0.5);
    vec2 slope = vec2(at(v_at - vec2(e.x, 0.0)) - at(v_at + vec2(e.x, 0.0)), at(v_at - vec2(0.0, e.y)) - at(v_at + vec2(0.0, e.y)));
    float steep = length(slope) / 4.0 + 0.004;
    // an edge about one pixel wide, whatever the slope is
    float body = clamp((c.a - u_texel.w) / steep + 0.5, 0.0, 1.0);
    if (body <= 0.0) discard;
    vec3 paint = c.rgb / max(c.a, 0.001);
    float deep = smoothstep(u_texel.w, 1.0, c.a);
    vec3 n = normalize(vec3(slope * (1.0 - deep * 0.6) * 2.2, 0.55));
    vec3 l = normalize(vec3(u_light.xy, 0.75));
    float lit = max(dot(n, l), 0.0);
    vec3 colour = paint * (0.62 + 0.55 * lit) * (1.0 - u_deep.x * 0.55 * deep);
    float line = 1.0 - smoothstep(0.0, 0.30, (c.a - u_texel.w));
    colour += (paint * 0.6 + 0.25) * line * u_deep.y * (0.35 + 0.65 * max(dot(normalize(slope + 0.0001), u_light.xy), 0.0));
    colour += vec3(1.0) * pow(max(dot(n, normalize(l + vec3(0.0, 0.0, 1.0))), 0.0), 60.0) * 0.55 * u_light.z * (1.0 - deep * 0.7);
    float a = body * (1.0 - u_light.w * (0.4 + 0.6 * deep) * (1.0 - line * 0.6));
    gl_FragColor = vec4(colour * a, a);
}
